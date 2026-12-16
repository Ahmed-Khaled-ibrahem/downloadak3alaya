-- Makes the search fast. It looks for text anywhere in a title or a
-- description (ilike '%text%'), which a normal index cannot help with. A
-- trigram index can, for searches of 3 letters or more.
--
-- Unlike the first migration, this one is safe for the live project: it only
-- adds indexes, and can run more than once. Paste it in the SQL editor. The
-- items table cannot be changed while the indexes are built, which takes
-- seconds for some thousands of items.

create extension if not exists pg_trgm with schema extensions;

create index if not exists items_normalized_title_trgm_idx
  on public.items using gin (normalized_title extensions.gin_trgm_ops);

-- Both are needed: the search is "title or description", and Postgres reads
-- the whole table if one side has no index.
create index if not exists items_description_trgm_idx
  on public.items using gin (description extensions.gin_trgm_ops);

create index if not exists items_sub_category_trgm_idx
  on public.items using gin (sub_category extensions.gin_trgm_ops);
