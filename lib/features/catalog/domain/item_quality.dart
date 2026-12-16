enum ItemQuality {
  q1080BluRay,
  q720BluRay,
  q1080WebDl,
  q720WebDl,
  q1080Hd,
  q720Hd,
  q480,
  q360,
}

extension ItemQualityToString on ItemQuality {
  String localizedName({required bool isArabic}) => isArabic ? nameAr : nameEn;

  String get nameEn {
    switch (this) {
      case ItemQuality.q1080BluRay:
        return '1080 BluRay';
      case ItemQuality.q720BluRay:
        return '720 BluRay';
      case ItemQuality.q1080WebDl:
        return '1080 Web-Dl';
      case ItemQuality.q720WebDl:
        return '720 Web-Dl';
      case ItemQuality.q1080Hd:
        return '1080 HD';
      case ItemQuality.q720Hd:
        return '720 HD';
      case ItemQuality.q480:
        return '480';
      case ItemQuality.q360:
        return '360';
    }
  }

  String get nameAr {
    switch (this) {
      case ItemQuality.q1080BluRay:
        return '١٠٨٠ بلوراي';
      case ItemQuality.q720BluRay:
        return '٧٢٠ بلوراي';
      case ItemQuality.q1080WebDl:
        return '١٠٨٠ ويب دل';
      case ItemQuality.q720WebDl:
        return '٧٢٠ ويب دل';
      case ItemQuality.q1080Hd:
        return '١٠٨٠';
      case ItemQuality.q720Hd:
        return '٧٢٠';
      case ItemQuality.q480:
        return '٤٨٠';
      case ItemQuality.q360:
        return '٣٦٠';
    }
  }
}

/// The label of a stored value. A value this version of the app does not know
/// is shown as it is.
String qualityLabel(String name, {required bool isArabic}) {
  final value = ItemQuality.values.asNameMap()[name];
  return value?.localizedName(isArabic: isArabic) ?? name;
}
