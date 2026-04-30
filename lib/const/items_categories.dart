enum ItemsCategories {
  arabicMovies,
  englishMovies,
  arabicSeries,
  englishSeries,
  turkishSeries,
  cartoonMovies,
  collections,
  hindiMovies,
  plays,
}

extension ItemCategoryToString on ItemsCategories {
  String get nameEn {
    switch (this) {
      case ItemsCategories.arabicMovies:
        return 'Arabic Movies';
      case ItemsCategories.englishMovies:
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

  String get nameAr{
    switch (this) {
      case ItemsCategories.arabicMovies:
        return 'أفلام عربية';
      case ItemsCategories.englishMovies:
        return 'أفلام إنجليزية';
      case ItemsCategories.arabicSeries:
        return 'مسلسلات عربية';
      case ItemsCategories.englishSeries:
        return 'مسلسلات إنجليزية';
      case ItemsCategories.turkishSeries:
        return 'مسلسلات تركية';
      case ItemsCategories.cartoonMovies:
        return 'أفلام كرتون';
      case ItemsCategories.collections:
        return 'مكتبات وسلاسل';
      case ItemsCategories.hindiMovies:
        return 'أفلام هندية';
      case ItemsCategories.plays:
        return 'مسرحيات';
    }
  }
}