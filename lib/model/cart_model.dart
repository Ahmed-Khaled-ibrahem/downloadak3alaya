import 'disk_model.dart';
import 'item_model.dart';

class CartModel {
  final List<ItemModel> items;
  final DiskModel? selectedDisk;

  CartModel({required this.items, this.selectedDisk});
}
