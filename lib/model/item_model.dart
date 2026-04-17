class ItemModel {
  final String id;
  final String title;
  final String description;
  final List<String> images;
  final String category;
  final String subCategory;
  final int size;
  final String quality;
  final DateTime addedAt;
  final DateTime itemDate;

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
    required this.itemDate,
  });
}
