-- Keep variant selections on order lines and derive shop trust scores from published reviews.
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
  IF TG_OP IN ('UPDATE','DELETE') THEN
    v_old_shop_id := OLD.shop_id;
  END IF;
  IF TG_OP IN ('INSERT','UPDATE') THEN
    v_new_shop_id := NEW.shop_id;
  END IF;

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

REVOKE ALL ON FUNCTION public.create_cod_order(jsonb,text,text,text,text,text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_cod_order(jsonb,text,text,text,text,text) TO authenticated;
