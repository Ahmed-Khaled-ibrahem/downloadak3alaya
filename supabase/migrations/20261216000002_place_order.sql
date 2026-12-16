-- Makes ordering reliable: an order is created and its items leave the cart
-- together or not at all, and the price is calculated here, not in the app.
--
-- For the live project: run it in the SQL editor BEFORE deploying the app that
-- calls place_order. The old app keeps working. Can run more than once.

-- This index refused a second order while the first was still pending. The old
-- app showed "success" anyway and emptied the cart, so those orders were lost.
drop index if exists public.orders_one_pending_per_client;

-- The first version of this file.
drop function if exists
  public.place_order(uuid[], double precision, double precision);

-- p_expected_total is the price the customer agreed to. It is only compared.
create or replace function public.place_order(
  p_item_ids uuid[],
  p_expected_total double precision
)
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_item_ids uuid[] := array(select distinct unnest(p_item_ids));
  v_prices jsonb;
  v_size numeric;
  v_subtotal numeric;
  v_discount numeric;
  v_total numeric;
  v_order_id bigint;
begin
  if v_user_id is null then
    raise exception 'sign in to order' using errcode = '42501';
  end if;

  -- Two orders of one customer run one after the other, so that the second
  -- sees the cart that the first has emptied.
  perform pg_advisory_xact_lock(hashtextextended(v_user_id::text, 0));

  -- Taking the items out of the cart also proves that they were in it. Any
  -- error below puts them back.
  with taken as (
    delete from public.cart_items
    where user_id = v_user_id and item_id = any (v_item_ids)
    returning item_id
  )
  select sum(items.size::numeric) into v_size
  from taken join public.items on items.id = taken.item_id
  having count(*) = cardinality(v_item_ids);

  if not found then
    -- The app knows this code and PRIC1, see lib/data/guard.dart.
    raise exception 'the cart has changed' using errcode = 'CART1';
  end if;

  -- The same formula as PricingSettings.quoteFor in the app.
  select data into v_prices from public.global order by id limit 1;
  v_subtotal := v_size * (v_prices ->> 'pricePerGiGa')::numeric / 100;
  v_discount := round(
    v_subtotal * coalesce((v_prices ->> 'discountPercentage')::numeric, 0), 2
  );
  v_total := round(v_subtotal, 2) - v_discount;

  if v_total is null or v_total <= 0 then
    raise exception 'the order has no price';
  end if;

  -- Sizes are stored with limited precision, so a small difference is normal.
  if p_expected_total is null
    or abs(v_total - p_expected_total::numeric) > greatest(1, v_total * 0.005)
  then
    raise exception 'the price has changed' using errcode = 'PRIC1';
  end if;

  insert into public.orders (client_id, total, discount, status)
  values (v_user_id, v_total, v_discount, 'pending')
  returning id into v_order_id;

  insert into public.order_items (order_id, item_id)
  select v_order_id, unnest(v_item_ids);

  return v_order_id;
end;
$$;

revoke execute on function public.place_order from public, anon;
grant execute on function public.place_order to authenticated;

-- Makes the function available to the app at once.
notify pgrst, 'reload schema';
