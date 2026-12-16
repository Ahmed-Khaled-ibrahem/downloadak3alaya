-- Closes two holes that any signed-in customer could use without the app.
--
-- For the live project: safe to run right away, also with the old app, which
-- only changes the name and the phone number. Can run more than once.

-- 1. Customers could change every column of their own profile, also the role,
--    and so make themselves admin. Roles are now changed only in the Supabase
--    dashboard or the SQL editor.
revoke update on public.profiles from public, anon, authenticated;
grant update (name, phone) on public.profiles to authenticated;

-- 2. Customers could add items to an order after it was placed and priced.
--    Orders get their items from a database function, which does not need this.
drop policy if exists "Users insert items into own orders"
  on public.order_items;
