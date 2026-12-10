-- Sellers may read only orders that contain items from their own approved shop.
-- The EXISTS scope prevents sellers from reading unrelated customer orders.
DROP POLICY IF EXISTS orders_seller_read_own_shop_orders ON public.orders;
CREATE POLICY orders_seller_read_own_shop_orders
ON public.orders
FOR SELECT
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.order_items AS oi
    JOIN public.shops AS s ON s.id = oi.shop_id
    WHERE oi.order_id = orders.id
      AND s.owner_id = (SELECT auth.uid())
  )
);
