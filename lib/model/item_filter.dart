class ItemFilter {
  final String search;
  final String? category;
  final String? quality;
  final double? minRate;
  final double? maxRate;
  final String sortBy; // 'added_at' | 'rate' | 'size' | 'title'
  final bool sortAsc;

  const ItemFilter({
    this.search = '',
    this.category,
    this.quality,
    this.minRate,
    this.maxRate,
    this.sortBy = 'added_at',
    this.sortAsc = false,
  });

  ItemFilter copyWith({
    String? search,
    Object? category ,
    Object? quality ,
    Object? minRate ,
    Object? maxRate ,
    String? sortBy,
    bool? sortAsc,

  }) => ItemFilter(

  );
}