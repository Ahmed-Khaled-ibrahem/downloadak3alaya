import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';

/// What has to be known about every favourite to group and count them. The
/// rest of the item is loaded with the page that shows it.
class Favourite {
  const Favourite({
    required this.itemId,
    required this.category,
    required this.size,
  });

  Favourite.of(ItemModel item)
    : this(itemId: item.id, category: item.category, size: item.size);

  final String itemId;
  final String category;
  final double size;
}
