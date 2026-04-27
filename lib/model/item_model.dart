class ItemModel {
  final String id;
  final String title;
  final String description;
  final List<String> images;
  final String category;
  final String subCategory;
  final double size;
  final String quality;
  final double rate;
  final DateTime addedAt;
  final String year;
  final int? numberOfSessions;
  final int? numberOfEpisodes;


  ItemModel({
    required this.id,
    required this.title,
    required this.description,
    required this.images,
    required this.category,
    required this.subCategory,
    required this.size,
    required this.quality,
    required this.addedAt,
    required this.year,
    required this.rate,
    this.numberOfSessions,
    this.numberOfEpisodes,
  });

  String get image => images.isEmpty || images.first.isEmpty
      ? "https://img.freepik.com/premium-vector/movie-poster-template_6237-428.jpg"
      : images.first;

  factory ItemModel.fromJson(Map<String, dynamic> j) => ItemModel(
    id: j['id'] as String,
    title: j['title'] as String? ?? '',
    description: j['description'] as String? ?? '',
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
    numberOfSessions: (j['number_of_sessions'] as num?)?.toInt(),
    numberOfEpisodes: (j['number_of_episodes'] as num?)?.toInt(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'images': images,
    'category': category,
    'sub_category': subCategory,
    'size': size,
    'quality': quality,
    'rate': rate,
    'added_at': addedAt.toIso8601String(),
    'year': year,
    'number_of_sessions': numberOfSessions,
    'number_of_episodes': numberOfEpisodes,
  };

  Map<String, dynamic> toInsert() => {
    'title': title,
    'description': description,
    'images': images,
    'category': category,
    'sub_category': subCategory,
    'size': size,
    'quality': quality,
    'rate': rate,
    'year': year,
    'number_of_sessions': numberOfSessions,
    'number_of_episodes': numberOfEpisodes,
  };

  Map<String, dynamic> toUpdate() => {
    'title': title,
    'description': description,
    'images': images,
    'category': category,
    'sub_category': subCategory,
    'size': size,
    'quality': quality,
    'rate': rate,
    'year': year,
    'number_of_sessions': numberOfSessions,
    'number_of_episodes': numberOfEpisodes,
  };

  ItemModel copyWith({
    String? id,
    String? title,
    String? description,
    List<String>? images,
    String? category,
    String? subCategory,
    double? size,
    String? quality,
    double? rate,
    DateTime? addedAt,
    String? year,
    int? numberOfSessions,
    int? numberOfEpisodes,
  }) => ItemModel(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    images: images ?? this.images,
    category: category ?? this.category,
    subCategory: subCategory ?? this.subCategory,
    size: size ?? this.size,
    quality: quality ?? this.quality,
    rate: rate ?? this.rate,
    addedAt: addedAt ?? this.addedAt,
    year: year ?? this.year,
    numberOfSessions: numberOfSessions ?? this.numberOfSessions,
    numberOfEpisodes: numberOfEpisodes ?? this.numberOfEpisodes,
  );
}
