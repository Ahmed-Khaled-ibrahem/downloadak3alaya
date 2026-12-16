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
    this.sortBy = 'title',
    this.sortAsc = true,
    this.page = 1,
    this.pageSize = 30,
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

  Map<String, String> toQueryParams() {
    final params = <String, String>{};
    if (search.isNotEmpty) params['search'] = search;
    if (category != null) params['category'] = category!;
    if (subCategory != null) params['subCategory'] = subCategory!;
    if (quality != null) params['quality'] = quality!;
    if (minRate != null) params['minRate'] = minRate!.toString();
    if (maxRate != null) params['maxRate'] = maxRate!.toString();
    if (sortBy != 'title') params['sortBy'] = sortBy;
    if (!sortAsc) params['sortAsc'] = 'false';
    if (page > 1) params['page'] = page.toString();
    return params;
  }

  static ItemFilter fromQueryParams(Map<String, String> params) {
    return ItemFilter(
      search: params['search'] ?? '',
      category: params['category'],
      subCategory: params['subCategory'],
      quality: params['quality'],
      minRate: params['minRate'] != null
          ? double.tryParse(params['minRate']!)
          : null,
      maxRate: params['maxRate'] != null
          ? double.tryParse(params['maxRate']!)
          : null,
      sortBy: params['sortBy'] ?? 'title',
      sortAsc: params['sortAsc'] != 'false',
      page: params['page'] != null ? int.tryParse(params['page']!) ?? 1 : 1,
    );
  }

  static ItemFilter fromUri(Uri uri) {
    return fromQueryParams(uri.queryParameters);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ItemFilter &&
        other.search == search &&
        other.category == category &&
        other.subCategory == subCategory &&
        other.quality == quality &&
        other.minRate == minRate &&
        other.maxRate == maxRate &&
        other.sortBy == sortBy &&
        other.sortAsc == sortAsc &&
        other.page == page &&
        other.pageSize == pageSize;
  }

  @override
  int get hashCode {
    return Object.hash(
      search,
      category,
      subCategory,
      quality,
      minRate,
      maxRate,
      sortBy,
      sortAsc,
      page,
      pageSize,
    );
  }
}
