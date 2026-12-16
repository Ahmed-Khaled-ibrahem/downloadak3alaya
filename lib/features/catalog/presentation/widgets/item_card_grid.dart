import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';
import 'package:downloadak3alaya/features/catalog/presentation/widgets/item_card.dart';
import 'package:material_ui/material_ui.dart';

/// The grid of shop cards, used by the search page and the favourites.
class SliverItemCardGrid extends StatelessWidget {
  const SliverItemCardGrid({super.key, required this.items});

  final List<ItemModel> items;

  @override
  Widget build(BuildContext context) {
    final columns = switch (MediaQuery.of(context).size.width) {
      < 700 => 2,
      <= 1200 => 4,
      _ => 6,
    };

    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 16,
        mainAxisSpacing: 24,
        childAspectRatio: 0.7,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) =>
            RepaintBoundary(child: ItemCard(item: items[index])),
        childCount: items.length,
        addAutomaticKeepAlives: false,
      ),
    );
  }
}
