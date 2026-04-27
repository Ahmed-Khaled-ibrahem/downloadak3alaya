class DiskModel {
  final int id;
  final String arabicName;
  final String englishName;
  final double maximumSize; // in GB
  final double realSize; // in GB
  final String image;
  final double price;
  final String description;
  final String status; // used, new, old
  final String condition; // good, fair, poor

  DiskModel({
    required this.id,
    required this.arabicName,
    required this.englishName,
    required this.maximumSize,
    required this.realSize,
    required this.image,
    required this.price,
    required this.description,
    required this.status,
    required this.condition,
  });

  factory DiskModel.fromJson(Map<String, dynamic> json) {
    return DiskModel(
      id: (json['id'] as num).toInt(),
      arabicName: json['arabicName'] as String? ?? '',
      englishName: json['englishName'] as String? ?? '',
      maximumSize: (json['maximumSize'] as num?)?.toDouble() ?? 0.0,
      realSize: (json['realSize'] as num?)?.toDouble() ?? 0.0,
      image: json['image'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] as String? ?? '',
      status: json['status'] as String? ?? 'new',
      condition: json['condition'] as String? ?? 'good',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'arabicName': arabicName,
        'englishName': englishName,
        'maximumSize': maximumSize,
        'realSize': realSize,
        'image': image,
        'price': price,
        'description': description,
        'status': status,
        'condition': condition,
      };

  DiskModel copyWith({
    int? id,
    String? arabicName,
    String? englishName,
    double? maximumSize,
    double? realSize,
    String? image,
    double? price,
    String? description,
    String? status,
    String? condition,
  }) {
    return DiskModel(
      id: id ?? this.id,
      arabicName: arabicName ?? this.arabicName,
      englishName: englishName ?? this.englishName,
      maximumSize: maximumSize ?? this.maximumSize,
      realSize: realSize ?? this.realSize,
      image: image ?? this.image,
      price: price ?? this.price,
      description: description ?? this.description,
      status: status ?? this.status,
      condition: condition ?? this.condition,
    );
  }

  bool isSuitableForCart(double cartTotalSizeGB) {
    return realSize >= cartTotalSizeGB;
  }
}
