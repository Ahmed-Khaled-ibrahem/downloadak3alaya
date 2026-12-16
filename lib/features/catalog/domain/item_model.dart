class ItemModel {
  final String id;
  final String title;

  /// Null when the item comes from a list, which does not load it.
  final String? description;
  final List<String> images;
  final String category;
  final String subCategory;
  final double size;
  final String quality;
  final double rate;
  final DateTime addedAt;
  final String year;
  final int? numberOfSeasons;
  final int? numberOfEpisodes;

  const ItemModel({
    required this.id,
    required this.title,
    this.description,
    required this.images,
    required this.category,
    required this.subCategory,
    required this.size,
    required this.quality,
    required this.addedAt,
    required this.year,
    required this.rate,
    this.numberOfSeasons,
    this.numberOfEpisodes,
  });

  String get image => images.isEmpty || images.first.isEmpty
      ? "https://img.freepik.com/premium-vector/movie-poster-template_6237-428.jpg"
      : images.first;

  factory ItemModel.fromJson(Map<String, dynamic> j) => ItemModel(
    id: j['id'] as String,
    title: j['title'] as String? ?? '',
    description: j.containsKey('description')
        ? j['description'] as String? ?? ''
        : null,
    images: List<String>.from(j['images'] ?? []),
    category: j['category'] as String? ?? '',
    subCategory: j['sub_category'] as String? ?? '',
    size: (j['size'] as num?)?.toDouble() ?? 0.0,
    quality: j['quality'] as String? ?? '',
    rate: (j['rate'] as num?)?.toDouble() ?? 0.0,
    addedAt: DateTime.parse(
      j['added_at'] as String? ?? DateTime.now().toIso8601String(),
    ),
    year: j['year'] as String? ?? '',
    numberOfSeasons: (j['number_of_sessions'] as num?)?.toInt(),
    numberOfEpisodes: (j['number_of_episodes'] as num?)?.toInt(),
  );

  /// The columns an admin can write. The id and the date come from the
  /// database.
  Map<String, dynamic> toRow() => {
    'title': title,
    // Never overwrites a description that was not loaded.
    'description': ?description,
    'images': images,
    'category': category,
    'sub_category': subCategory,
    'size': size,
    'quality': quality,
    'rate': rate,
    'year': year,
    // The column keeps its old name. It holds the number of seasons.
    'number_of_sessions': numberOfSeasons,
    'number_of_episodes': numberOfEpisodes,
  };
}
