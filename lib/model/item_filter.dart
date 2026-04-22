class ItemFilter {
  final String search;
  final String? category;
  final String? subCategory;
  final String? quality;
  final double? minRate;
  final double? maxRate;
  final String sortBy;
  final bool sortAsc;
  final int page;
  final int pageSize;

  const ItemFilter({
    this.search = '',
    this.category,
    this.subCategory,
    this.quality,
    this.minRate,
    this.maxRate,
    this.sortBy = 'added_at',
    this.sortAsc = false,
    this.page = 1,
    this.pageSize = 12,
  });

  ItemFilter copyWith({
    String? search,
    String? category,
    String? subCategory,
    String? quality,
    double? minRate,
    double? maxRate,
    String? sortBy,
    bool? sortAsc,
    int? page,
    int? pageSize,
  }) {
    return ItemFilter(
      search: search ?? this.search,
      category: category ?? this.category,
      subCategory: subCategory ?? this.subCategory,
      quality: quality ?? this.quality,
      minRate: minRate ?? this.minRate,
      maxRate: maxRate ?? this.maxRate,
      sortBy: sortBy ?? this.sortBy,
      sortAsc: sortAsc ?? this.sortAsc,
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
    );
  }
}