-- Source-of-truth migration for variant-aware COD checkout, stock, shop ratings and delivery fees.
ALTER TABLE public.order_items
  ADD COLUMN IF NOT EXISTS variant_id uuid REFERENCES public.product_variants(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS variant_label text;

CREATE OR REPLACE FUNCTION private.nx_refresh_shop_rating()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_old_shop_id uuid;
  v_new_shop_id uuid;
BEGIN
  IF TG_OP IN ('UPDATE','DELETE') THEN v_old_shop_id := OLD.shop_id; END IF;
  IF TG_OP IN ('INSERT','UPDATE') THEN v_new_shop_id := NEW.shop_id; END IF;

  IF v_old_shop_id IS NOT NULL THEN
    UPDATE public.shops AS s
    SET rating = coalesce((
      SELECT round(avg(r.rating)::numeric,2)
      FROM public.reviews AS r
      WHERE r.shop_id = v_old_shop_id AND r.is_published = true
    ),0)
    WHERE s.id = v_old_shop_id;
  END IF;

  IF v_new_shop_id IS NOT NULL AND v_new_shop_id IS DISTINCT FROM v_old_shop_id THEN
    UPDATE public.shops AS s
    SET rating = coalesce((
      SELECT round(avg(r.rating)::numeric,2)
      FROM public.reviews AS r
      WHERE r.shop_id = v_new_shop_id AND r.is_published = true
    ),0)
    WHERE s.id = v_new_shop_id;
  END IF;
  RETURN NULL;
END;
$function$;

REVOKE ALL ON FUNCTION private.nx_refresh_shop_rating() FROM PUBLIC, anon, authenticated;
DROP TRIGGER IF EXISTS nx_refresh_shop_rating_after_review ON public.reviews;
CREATE TRIGGER nx_refresh_shop_rating_after_review
AFTER INSERT OR UPDATE OF rating, is_published, shop_id OR DELETE
ON public.reviews
FOR EACH ROW EXECUTE FUNCTION private.nx_refresh_shop_rating();

UPDATE public.shops AS s
SET rating = coalesce((
  SELECT round(avg(r.rating)::numeric,2)
  FROM public.reviews AS r
  WHERE r.shop_id = s.id AND r.is_published = true
),0);

CREATE OR REPLACE FUNCTION public.create_cod_order(p_items jsonb, p_recipient_name text, p_recipient_phone text, p_delivery_address text, p_delivery_area text, p_customer_note text DEFAULT NULL::text)
 RETURNS TABLE(order_id uuid, order_number text, subtotal numeric)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE
  v_customer_id uuid := auth.uid();
  v_item jsonb;
  v_product_id uuid;
  v_variant_id uuid;
  v_quantity integer;
  v_product public.products%rowtype;
  v_variant public.product_variants%rowtype;
  v_regular_price numeric(12,2);
  v_unit_price numeric(12,2);
  v_discount numeric(12,2);
  v_subtotal numeric(12,2) := 0;
  v_discount_total numeric(12,2) := 0;
  v_delivery_fee numeric(12,2) := 0;
  v_order_id uuid;
  v_order_number text;
  v_order_lines jsonb := '[]'::jsonb;
BEGIN
  IF v_customer_id IS NULL THEN
    RAISE EXCEPTION 'Please sign in before placing an order';
  END IF;

  IF p_items IS NULL OR jsonb_typeof(p_items) <> 'array'
     OR jsonb_array_length(p_items) = 0 OR jsonb_array_length(p_items) > 50 THEN
    RAISE EXCEPTION 'Cart is empty or contains too many items';
  END IF;

  IF EXISTS (
    SELECT 1
    FROM jsonb_array_elements(p_items) AS e(value)
    GROUP BY e.value->>'product_id', coalesce(e.value->>'variant_id','')
    HAVING count(*) > 1
  ) THEN
    RAISE EXCEPTION 'Duplicate product variants are not allowed in the cart';
  END IF;

  IF nullif(trim(p_recipient_name),'') IS NULL
     OR nullif(trim(p_recipient_phone),'') IS NULL
     OR length(trim(p_recipient_phone)) < 8
     OR nullif(trim(p_delivery_address),'') IS NULL
     OR nullif(trim(p_delivery_area),'') IS NULL THEN
    RAISE EXCEPTION 'Please complete the delivery details';
  END IF;

  SELECT coalesce(nullif(zone.value->>'fee','')::numeric,0)
  INTO v_delivery_fee
  FROM public.nx_site_settings AS ns
  CROSS JOIN LATERAL jsonb_array_elements(
    case when jsonb_typeof(ns.settings->'delivery_zones')='array' then ns.settings->'delivery_zones' when jsonb_typeof(ns.settings->'delivery_zones')='string' then (ns.settings->>'delivery_zones')::jsonb else '[]'::jsonb end
  ) AS zone(value)
  WHERE ns.id = 'global'
    AND zone.value->>'name' = trim(p_delivery_area)
  LIMIT 1;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Please select a valid delivery area';
  END IF;

  IF v_delivery_fee < 0 THEN
    RAISE EXCEPTION 'Invalid delivery fee configuration';
  END IF;

  FOR v_item IN
    SELECT e.value
    FROM jsonb_array_elements(p_items) AS e(value)
    ORDER BY e.value->>'product_id', coalesce(e.value->>'variant_id','')
  LOOP
    IF nullif(v_item->>'product_id','') IS NULL THEN
      RAISE EXCEPTION 'Invalid product in cart';
    END IF;

    v_product_id := (v_item->>'product_id')::uuid;
    v_variant_id := nullif(v_item->>'variant_id','')::uuid;
    v_quantity := (v_item->>'quantity')::integer;

    IF v_quantity IS NULL OR v_quantity < 1 OR v_quantity > 99 THEN
      RAISE EXCEPTION 'Invalid product quantity';
    END IF;

    SELECT p.* INTO v_product
    FROM public.products AS p
    JOIN public.shops AS s ON s.id = p.shop_id
    WHERE p.id = v_product_id
      AND p.moderation_status = 'approved'
      AND p.is_active = true
      AND s.approval_status = 'approved'
    FOR UPDATE OF p;

    IF NOT FOUND THEN
      RAISE EXCEPTION 'A product is unavailable or its shop is not approved';
    END IF;

    IF v_variant_id IS NOT NULL THEN
      SELECT pv.* INTO v_variant
      FROM public.product_variants AS pv
      WHERE pv.id = v_variant_id
        AND pv.product_id = v_product_id
        AND pv.is_active = true
      FOR UPDATE;

      IF NOT FOUND THEN
        RAISE EXCEPTION 'A selected product option is unavailable';
      END IF;

      IF v_variant.stock_quantity < v_quantity THEN
        RAISE EXCEPTION 'A selected product option has insufficient stock';
      END IF;

      v_regular_price := coalesce(v_variant.price_override, v_product.price);
      v_discount := CASE
        WHEN v_variant.discount_enabled THEN
          CASE
            WHEN v_variant.discount_type = 'fixed' THEN least(v_regular_price,greatest(coalesce(v_variant.discount_value,0),0))
            ELSE v_regular_price * least(greatest(coalesce(v_variant.discount_value,0),0),100) / 100
          END
        ELSE 0
      END;
      v_unit_price := greatest(0, v_regular_price - least(v_regular_price, v_discount));
      v_discount_total := v_discount_total + ((v_regular_price - v_unit_price) * v_quantity);

      UPDATE public.product_variants
      SET stock_quantity = stock_quantity - v_quantity,
          updated_at = now()
      WHERE id = v_variant_id;

      UPDATE public.products AS p
      SET stock_quantity = coalesce((
            SELECT sum(pv.stock_quantity)::integer
            FROM public.product_variants AS pv
            WHERE pv.product_id = p.id AND pv.is_active = true
          ),0),
          updated_at = now()
      WHERE p.id = v_product_id;

      v_order_lines := v_order_lines || jsonb_build_array(jsonb_build_object(
        'product_id', v_product_id,
        'variant_id', v_variant_id,
        'variant_label', v_variant.variant_label,
        'product_title', v_product.title_bn,
        'quantity', v_quantity,
        'unit_price', v_unit_price
      ));
    ELSE
      IF EXISTS (
        SELECT 1 FROM public.product_variants AS pv
        WHERE pv.product_id = v_product_id AND pv.is_active = true
      ) THEN
        RAISE EXCEPTION 'Please select a product option before checkout';
      END IF;

      IF v_product.stock_quantity < v_quantity THEN
        RAISE EXCEPTION 'A product is unavailable or has insufficient stock';
      END IF;

      v_regular_price := v_product.price;
      v_unit_price := v_regular_price;

      UPDATE public.products
      SET stock_quantity = stock_quantity - v_quantity,
          updated_at = now()
      WHERE id = v_product_id;

      v_order_lines := v_order_lines || jsonb_build_array(jsonb_build_object(
        'product_id', v_product_id,
        'variant_id', null,
        'variant_label', null,
        'product_title', v_product.title_bn,
        'quantity', v_quantity,
        'unit_price', v_unit_price
      ));
    END IF;

    v_subtotal := v_subtotal + (v_regular_price * v_quantity);
  END LOOP;

  INSERT INTO public.orders AS o(
    customer_id, status, payment_method, payment_status,
    subtotal, delivery_fee, discount_total, grand_total,
    recipient_name, recipient_phone, delivery_address, delivery_area, customer_note
  ) VALUES (
    v_customer_id, 'pending', 'cod', 'unpaid',
    v_subtotal, v_delivery_fee, v_discount_total, v_subtotal - v_discount_total + v_delivery_fee,
    trim(p_recipient_name), trim(p_recipient_phone), trim(p_delivery_address),
    trim(p_delivery_area), nullif(trim(coalesce(p_customer_note,'')),'')
  )
  RETURNING o.id, o.order_number INTO v_order_id, v_order_number;

  FOR v_item IN
    SELECT e.value FROM jsonb_array_elements(v_order_lines) AS e(value)
  LOOP
    INSERT INTO public.order_items(
      order_id, product_id, variant_id, variant_label, shop_id,
      product_title, unit_price, quantity, line_total
    )
    SELECT
      v_order_id,
      (v_item->>'product_id')::uuid,
      nullif(v_item->>'variant_id','')::uuid,
      nullif(v_item->>'variant_label',''),
      p.shop_id,
      v_item->>'product_title',
      (v_item->>'unit_price')::numeric,
      (v_item->>'quantity')::integer,
      (v_item->>'unit_price')::numeric * (v_item->>'quantity')::integer
    FROM public.products AS p
    WHERE p.id = (v_item->>'product_id')::uuid;
  END LOOP;

  RETURN QUERY SELECT v_order_id, v_order_number, v_subtotal;
END;
$function$;

REVOKE ALL ON FUNCTION public.create_cod_order(jsonb,text,text,text,text,text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_cod_order(jsonb,text,text,text,text,text) TO authenticated;
