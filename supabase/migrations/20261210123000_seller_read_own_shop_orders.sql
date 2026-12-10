-- Restrict seller order visibility to orders containing an item from that seller's shop.
-- Use a private SECURITY DEFINER predicate to avoid recursive RLS evaluation:
-- order_items' participant policy itself reads orders.
CREATE OR REPLACE FUNCTION private.nx_seller_owns_order(p_order_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $function$
  SELECT EXISTS (
    SELECT 1
    FROM public.order_items AS oi
    JOIN public.shops AS s ON s.id = oi.shop_id
    WHERE oi.order_id = p_order_id
      AND s.owner_id = (SELECT auth.uid())
  );
$function$;

REVOKE ALL ON FUNCTION private.nx_seller_owns_order(uuid) FROM PUBLIC;
REVOKE ALL ON FUNCTION private.nx_seller_owns_order(uuid) FROM anon;
GRANT EXECUTE ON FUNCTION private.nx_seller_owns_order(uuid) TO authenticated;

DROP POLICY IF EXISTS orders_seller_read_own_shop_orders ON public.orders;
CREATE POLICY orders_seller_read_own_shop_orders
ON public.orders
FOR SELECT
TO authenticated
USING ((SELECT private.nx_seller_owns_order(orders.id)));
