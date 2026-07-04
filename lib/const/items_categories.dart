enum ItemsCategories {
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

extension ItemCategoryToString on ItemsCategories {
  String get nameEn {
    switch (this) {
      case ItemsCategories.arabicMovies:
        return 'Arabic Movies';
      case ItemsCategories.englishMovies:
        return 'English Movies Collection';
      case ItemsCategories.englishMovie:
        return 'English Movies';
      case ItemsCategories.arabicSeries:
        return 'Arabic Series';
      case ItemsCategories.englishSeries:
        return 'English Series';
      case ItemsCategories.turkishSeries:
        return 'Turkish Series';
      case ItemsCategories.cartoonMovies:
        return 'Cartoon Movies';
      case ItemsCategories.collections:
        return 'Collections';
      case ItemsCategories.hindiMovies:
        return 'Hindi Movies';
      case ItemsCategories.plays:
        return 'Plays';
    }
  }

  String get nameAr {
    switch (this) {
      case ItemsCategories.arabicMovies:
        return 'أفلام عربي';
      case ItemsCategories.englishMovies:
        return 'سلاسل أفلام اجنبي';
      case ItemsCategories.englishMovie:
        return 'أفلام اجنبي';
      case ItemsCategories.arabicSeries:
        return 'مسلسلات عربي';
      case ItemsCategories.englishSeries:
        return 'مسلسلات اجنبي';
      case ItemsCategories.turkishSeries:
        return 'مسلسلات تركي';
      case ItemsCategories.cartoonMovies:
        return 'أفلام كرتون';
      case ItemsCategories.collections:
        return 'مكتبات';
      case ItemsCategories.hindiMovies:
        return 'أفلام هندي';
      case ItemsCategories.plays:
        return 'مسرحيات';
    }
  }
}
