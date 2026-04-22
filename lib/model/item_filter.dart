class ItemFilter {
  final String search;
  final String? category;
  final String? quality;
  final double? minRate;
  final double? maxRate;
  final String sortBy;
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
    String? category,
    String? quality,
    double? minRate,
    double? maxRate,
    String? sortBy,
    bool? sortAsc,
  }) {
    return ItemFilter(
      search: search ?? this.search,
      category: category ?? this.category,
      quality: quality ?? this.quality,
      minRate: minRate ?? this.minRate,
      maxRate: maxRate ?? this.maxRate,
      sortBy: sortBy ?? this.sortBy,
      sortAsc: sortAsc ?? this.sortAsc,
    );
  }
}