enum ItemCategory {
  collections,
  arabicSeries,
  englishSeries,
  turkishSeries,
  englishMovies, // english series collection
  englishMovie, // english movie
  arabicMovies,
  cartoonMovies,
  hindiMovies,
  plays,
}

extension ItemCategoryToString on ItemCategory {
  String localizedName({required bool isArabic}) => isArabic ? nameAr : nameEn;

  String get nameEn {
    switch (this) {
      case ItemCategory.arabicMovies:
        return 'Arabic Movies';
      case ItemCategory.englishMovies:
        return 'English Movies Collection';
      case ItemCategory.englishMovie:
        return 'English Movies';
      case ItemCategory.arabicSeries:
        return 'Arabic Series';
      case ItemCategory.englishSeries:
        return 'English Series';
      case ItemCategory.turkishSeries:
        return 'Turkish Series';
      case ItemCategory.cartoonMovies:
        return 'Cartoon Movies';
      case ItemCategory.collections:
        return 'Collections';
      case ItemCategory.hindiMovies:
        return 'Hindi Movies';
      case ItemCategory.plays:
        return 'Plays';
    }
  }

  String get nameAr {
    switch (this) {
      case ItemCategory.arabicMovies:
        return 'أفلام عربي';
      case ItemCategory.englishMovies:
        return 'سلاسل أفلام اجنبي';
      case ItemCategory.englishMovie:
        return 'أفلام اجنبي';
      case ItemCategory.arabicSeries:
        return 'مسلسلات عربي';
      case ItemCategory.englishSeries:
        return 'مسلسلات اجنبي';
      case ItemCategory.turkishSeries:
        return 'مسلسلات تركي';
      case ItemCategory.cartoonMovies:
        return 'أفلام كرتون';
      case ItemCategory.collections:
        return 'مكتبات';
      case ItemCategory.hindiMovies:
        return 'أفلام هندي';
      case ItemCategory.plays:
        return 'مسرحيات';
    }
  }
}

/// The label of a stored value. A value this version of the app does not know
/// is shown as it is.
String categoryLabel(String name, {required bool isArabic}) {
  final value = ItemCategory.values.asNameMap()[name];
  return value?.localizedName(isArabic: isArabic) ?? name;
}
