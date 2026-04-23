import 'disk_model.dart';

class CartModel {
  final List<String> itemsIds;
  final DiskModel? selectedDisk;

  CartModel({required this.itemsIds, this.selectedDisk});
}
