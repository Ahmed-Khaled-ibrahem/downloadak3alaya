class DiskModel {
  final String id;
  final String arabicName;
  final String englishName;
  final int maximumSize;
  final int realSize;
  final String image;
  final String price;

  DiskModel({
    required this.id,
    required this.arabicName,
    required this.englishName,
    required this.maximumSize,
    required this.realSize,
    required this.image,
    required this.price,
  });

  factory DiskModel.fromJson(Map<String, dynamic> json) {
    return DiskModel(
      id: json['id'] as String,
      arabicName: json['arabicName'] as String,
      englishName: json['englishName'] as String,
      maximumSize: json['maximumSize'] as int,
      realSize: json['realSize'] as int,
      image: json['image'] as String,
      price: json['price'] as String,
    );
  }
}
