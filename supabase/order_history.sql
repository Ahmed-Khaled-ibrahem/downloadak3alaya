-- Every order keeps its own copy of the items it contains, so that editing or
-- deleting an item later does not change old orders.
--
-- Run once in the Supabase SQL Editor, BEFORE uploading the app version that
-- reads these columns. Everything happens or nothing does.

begin;

alter table public.order_items
  add column title text,
  add column images text[],
  add column category text,
  add column size real,
  add column quality text,
  add column year text;

-- Orders made before today get the items as they are now.
update public.order_items
set title = items.title,
    images = coalesce(items.images, '{}'),
    category = coalesce(items.category, ''),
    size = coalesce(items.size, 0),
    quality = items.quality,
    year = items.year
from public.items
where items.id = order_items.item_id;

alter table public.order_items
  alter column title set not null,
  alter column images set not null,
  alter column category set not null,
  alter column size set not null;

-- New orders get their copy here, whichever function creates them.
create function public.copy_item_to_order()
returns trigger
language plpgsql
set search_path to ''
as $function$
begin
  select items.title, coalesce(items.images, '{}'),
         coalesce(items.category, ''), coalesce(items.size, 0),
         items.quality, items.year
  into new.title, new.images, new.category, new.size, new.quality, new.year
  from public.items
  where items.id = new.item_id;

  return new;
end;
$function$;

revoke execute on function public.copy_item_to_order()
  from public, anon, authenticated;

create trigger copy_item_to_order
before insert on public.order_items
for each row execute function public.copy_item_to_order();

-- Deleting an item now only empties item_id. That column was part of the
-- primary key, which cannot be empty, so the rows get an id of their own.
alter table public.order_items
  drop constraint order_items_pkey,
  add column id bigint generated always as identity primary key,
  add constraint order_items_unique unique (order_id, item_id),
  alter column item_id drop not null,
  drop constraint order_items_item_id_fkey,
  add constraint order_items_item_id_fkey
    foreign key (item_id) references public.items (id) on delete set null;

notify pgrst, 'reload schema';

commit;
