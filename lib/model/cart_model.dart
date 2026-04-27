import 'item_model.dart';
import 'disk_model.dart';

class CartModel {
  final List<ItemModel> items;
  final DiskModel? selectedDisk;
  final bool deliveryNeeded;
  final bool diskOrdered;
  final String paymentMethod; // 'cash', 'wallet', 'instaPay'
  CartModel({
    required this.items,
    this.selectedDisk,
    this.deliveryNeeded = false,
    this.diskOrdered = false,
    this.paymentMethod = 'cash',
  });

  CartModel copyWith({
    List<ItemModel>? items,
    DiskModel? selectedDisk,
    bool? deliveryNeeded,
    bool? diskOrdered,
    String? paymentMethod,
  }) {
    return CartModel(
      items: items ?? this.items,
      selectedDisk: selectedDisk,
      deliveryNeeded: deliveryNeeded ?? this.deliveryNeeded,
      diskOrdered: diskOrdered ?? this.diskOrdered,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }

  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      items: (json['items'] as List? ?? [])
          .map((item) => ItemModel.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
      selectedDisk: json['selectedDisk'] != null
          ? DiskModel.fromJson(Map<String, dynamic>.from(json['selectedDisk']))
          : null,
      deliveryNeeded: json['deliveryNeeded'] as bool? ?? false,
      diskOrdered: json['diskOrdered'] as bool? ?? false,
      paymentMethod: json['paymentMethod'] as String? ?? 'cash',
    );
  }

  Map<String, dynamic> toJson() => {
        'items': items.map((item) => item.toJson()).toList(),
        'selectedDisk': selectedDisk?.toJson(),
        'deliveryNeeded': deliveryNeeded,
        'diskOrdered': diskOrdered,
        'paymentMethod': paymentMethod,
      };

  double get totalSize => items.fold(0.0, (sum, item) => sum + item.size);
  int get itemCount => items.length;

  Map<String, double> get categorySizes {
    final Map<String, double> sizes = {};
    for (final item in items) {
      sizes[item.category] = (sizes[item.category] ?? 0.0) + item.size;
    }
    return sizes;
  }

  List<String> get itemsIds => items.map((item) => item.id).toList();
}
