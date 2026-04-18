import '../item_model.dart';

final List<ItemModel> mockItems = [
  ItemModel(
    id: '1',
    title: 'Inception',
    description:
        'A skilled thief is given a chance at redemption if he can successfully perform inception.',
    images: [
      'https://image.tmdb.org/t/p/w500/inception1.jpg',
      'https://image.tmdb.org/t/p/w500/inception2.jpg',
    ],
    category: 'Movies',
    subCategory: 'Sci-Fi',
    size: 1500,
    quality: '1080p',
    rate: 8.8,
    addedAt: DateTime.now(),
    itemDate: DateTime(2010, 7, 16),
  ),

  ItemModel(
    id: '2',
    title: 'Breaking Bad',
    description:
        'A chemistry teacher turned meth producer navigates the dangers of the criminal world.',
    images: [
      'https://image.tmdb.org/t/p/w500/bb1.jpg',
      'https://image.tmdb.org/t/p/w500/bb2.jpg',
    ],
    category: 'Series',
    subCategory: 'Drama',
    size: 5000,
    quality: '1080p',
    rate: 9.5,
    addedAt: DateTime.now(),
    itemDate: DateTime(2008, 1, 20),
  ),

  ItemModel(
    id: '3',
    title: 'Interstellar',
    description:
        'A team travels through a wormhole in space in an attempt to ensure humanity’s survival.',
    images: [
      'https://image.tmdb.org/t/p/w500/interstellar1.jpg',
      'https://image.tmdb.org/t/p/w500/interstellar2.jpg',
    ],
    category: 'Movies',
    subCategory: 'Adventure',
    size: 2000,
    quality: '4K',
    rate: 8.6,
    addedAt: DateTime.now(),
    itemDate: DateTime(2014, 11, 7),
  ),

  ItemModel(
    id: '4',
    title: 'Game of Thrones',
    description: 'Noble families fight for control over the lands of Westeros.',
    images: [
      'https://image.tmdb.org/t/p/w500/got1.jpg',
      'https://image.tmdb.org/t/p/w500/got2.jpg',
    ],
    category: 'Series',
    subCategory: 'Fantasy',
    size: 8000,
    quality: '1080p',
    rate: 9.2,
    addedAt: DateTime.now(),
    itemDate: DateTime(2011, 4, 17),
  ),

  ItemModel(
    id: '5',
    title: 'The Dark Knight',
    description:
        'Batman faces the Joker, a criminal mastermind who plunges Gotham into chaos.',
    images: [
      'https://image.tmdb.org/t/p/w500/darkknight1.jpg',
      'https://image.tmdb.org/t/p/w500/darkknight2.jpg',
    ],
    category: 'Movies',
    subCategory: 'Action',
    size: 1800,
    quality: '1080p',
    rate: 9.0,
    addedAt: DateTime.now(),
    itemDate: DateTime(2008, 7, 18),
  ),

  ItemModel(
    id: '6',
    title: 'Stranger Things',
    description:
        'A group of kids uncover supernatural mysteries in their small town.',
    images: [
      'https://image.tmdb.org/t/p/w500/st1.jpg',
      'https://image.tmdb.org/t/p/w500/st2.jpg',
    ],
    category: 'Series',
    subCategory: 'Horror',
    size: 4500,
    quality: '4K',
    rate: 8.7,
    addedAt: DateTime.now(),
    itemDate: DateTime(2016, 7, 15),
  ),
];
