-- Made-up data for a local database. Loaded by `supabase db reset`.

insert into public.global (id, data) values
  (1, '{"pricePerGiGa": 50, "priceForDelivery": 50, "discountPercentage": 0.2}');

insert into public.items
  (title, description, images, category, sub_category, size, quality, rate,
   year, number_of_sessions, number_of_episodes)
values
  ('Sample Movie One', 'A made-up movie.', '{https://picsum.photos/seed/1/400/600}',
   'englishMovie', 'action', 2.5, 'q1080Hd', 8.1, '2021', null, null),
  ('Sample Movie Two', 'Another made-up movie.', '{https://picsum.photos/seed/2/400/600}',
   'englishMovie', 'comedy,drama', 1.4, 'q720Hd', 6.7, '2019', null, null),
  ('فيلم تجريبي', 'فيلم غير حقيقي.', '{https://picsum.photos/seed/3/400/600}',
   'arabicMovies', 'comedy', 1.8, 'q1080Hd', 7.2, '2020', null, null),
  ('مسلسل تجريبي', 'مسلسل غير حقيقي.', '{https://picsum.photos/seed/4/400/600}',
   'arabicSeries', 'drama', 24, 'q720Hd', 7.9, '2022', 1, 30);

insert into public.frequent_items (id)
select id from public.items where rate > 7.5;
