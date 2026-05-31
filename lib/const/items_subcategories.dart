enum ItemsSubCategories {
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


extension ItemsSubCategoryToString on ItemsSubCategories {
  String get nameEn {
    switch (this) {
      case ItemsSubCategories.drama:
        return 'Drama';
      case ItemsSubCategories.excitement:
        return 'Excitement';
      case ItemsSubCategories.action:
        return 'Action';
      case ItemsSubCategories.crime:
        return 'Crime';
      case ItemsSubCategories.war:
        return 'War';
      case ItemsSubCategories.scienceFiction:
        return 'Science Fiction';
      case ItemsSubCategories.horror:
        return 'Horror';
      case ItemsSubCategories.romance:
        return 'Romance';
      case ItemsSubCategories.adventure:
        return 'Adventure';
      case ItemsSubCategories.comedy:
        return 'Comedy';
      case ItemsSubCategories.mystery:
        return 'Mystery';
      case ItemsSubCategories.dubbedInArabic:
        return 'Dubbed in Arabic';
      case ItemsSubCategories.dubbedInEgyptian:
        return 'Dubbed in Egyptian';
      case ItemsSubCategories.survival:
        return 'Survival';
      case ItemsSubCategories.medical:
        return 'Medical';
      case ItemsSubCategories.prison:
        return 'Prison';
      case ItemsSubCategories.fantasy:
        return 'Fantasy';
    }
  }

  String get nameAr {
    switch (this) {
      case ItemsSubCategories.drama:
        return 'دراما';
      case ItemsSubCategories.excitement:
        return 'تشويق و اثاره';
      case ItemsSubCategories.action:
        return 'اكشن';
      case ItemsSubCategories.crime:
        return 'جريمه';
      case ItemsSubCategories.war:
        return 'حرب';
      case ItemsSubCategories.scienceFiction:
        return  'خيال علمي';
      case ItemsSubCategories.horror:
        return 'رعب';
      case ItemsSubCategories.romance:
        return 'رومانسي';
      case ItemsSubCategories.adventure:
        return 'مغامره ';
      case ItemsSubCategories.comedy:
        return 'كوميدي';
      case ItemsSubCategories.mystery:
        return 'غموض';
      case ItemsSubCategories.dubbedInArabic:
        return 'مدبلج فصحى';
      case ItemsSubCategories.dubbedInEgyptian:
        return 'مدبلج مصري';
      case ItemsSubCategories.survival:
        return 'نجاة';
      case ItemsSubCategories.medical:
        return 'طبي';
      case ItemsSubCategories.prison:
        return 'سجن';
      case ItemsSubCategories.fantasy:
        return 'فانتازيا';
    }
  }
}
