enum ItemSubCategory {
  comedy,
  action,
  crime,
  horror,
  scienceFiction,
  fantasy,
  adventure,
  mystery,
  excitement,
  war,
  romance,
  drama,
  survival,
  medical,
  prison,
  dubbedInArabic,
  dubbedInEgyptian,
}

extension ItemsSubCategoryToString on ItemSubCategory {
  String localizedName({required bool isArabic}) => isArabic ? nameAr : nameEn;

  String get nameEn {
    switch (this) {
      case ItemSubCategory.drama:
        return 'Drama';
      case ItemSubCategory.excitement:
        return 'Excitement';
      case ItemSubCategory.action:
        return 'Action';
      case ItemSubCategory.crime:
        return 'Crime';
      case ItemSubCategory.war:
        return 'War';
      case ItemSubCategory.scienceFiction:
        return 'Science Fiction';
      case ItemSubCategory.horror:
        return 'Horror';
      case ItemSubCategory.romance:
        return 'Romance';
      case ItemSubCategory.adventure:
        return 'Adventure';
      case ItemSubCategory.comedy:
        return 'Comedy';
      case ItemSubCategory.mystery:
        return 'Mystery';
      case ItemSubCategory.dubbedInArabic:
        return 'Dubbed in Arabic';
      case ItemSubCategory.dubbedInEgyptian:
        return 'Dubbed in Egyptian';
      case ItemSubCategory.survival:
        return 'Survival';
      case ItemSubCategory.medical:
        return 'Medical';
      case ItemSubCategory.prison:
        return 'Prison';
      case ItemSubCategory.fantasy:
        return 'Fantasy';
    }
  }

  String get nameAr {
    switch (this) {
      case ItemSubCategory.drama:
        return 'دراما';
      case ItemSubCategory.excitement:
        return 'تشويق و اثاره';
      case ItemSubCategory.action:
        return 'اكشن';
      case ItemSubCategory.crime:
        return 'جريمه';
      case ItemSubCategory.war:
        return 'حرب';
      case ItemSubCategory.scienceFiction:
        return 'خيال علمي';
      case ItemSubCategory.horror:
        return 'رعب';
      case ItemSubCategory.romance:
        return 'رومانسي';
      case ItemSubCategory.adventure:
        return 'مغامره ';
      case ItemSubCategory.comedy:
        return 'كوميدي';
      case ItemSubCategory.mystery:
        return 'غموض';
      case ItemSubCategory.dubbedInArabic:
        return 'مدبلج فصحى';
      case ItemSubCategory.dubbedInEgyptian:
        return 'مدبلج مصري';
      case ItemSubCategory.survival:
        return 'نجاة';
      case ItemSubCategory.medical:
        return 'طبي';
      case ItemSubCategory.prison:
        return 'سجن';
      case ItemSubCategory.fantasy:
        return 'فانتازيا';
    }
  }
}

/// The labels of a stored value, which can list several sub-categories
/// separated by commas, written as names or as labels of either language.
String subCategoryLabel(String names, {required bool isArabic}) {
  return names
      .split(',')
      .map((part) {
        final text = part.trim();
        for (final value in ItemSubCategory.values) {
          if ([
            value.name,
            value.nameEn,
            value.nameAr,
          ].any((name) => name.trim().toLowerCase() == text.toLowerCase())) {
            return value.localizedName(isArabic: isArabic);
          }
        }
        return text;
      })
      .join(', ');
}
