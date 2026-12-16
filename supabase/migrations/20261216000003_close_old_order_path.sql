-- Closes the two old ways to create an order. Both accept any price from the
-- caller, and the function even accepts another customer's id.
--
-- For the live project: run it AFTER the app that calls place_order is
-- deployed. The old app cannot place orders any more once this has run.

revoke execute on function public.create_order_with_items
  from public, anon, authenticated;

drop policy if exists "Users create own orders" on public.orders;
