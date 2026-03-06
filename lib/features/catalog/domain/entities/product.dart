import 'package:freezed_annotation/freezed_annotation.dart';

part 'product.freezed.dart';

/// Product domain entity
/// Represents an essential food item available for purchase
@freezed
class Product with _$Product {
  const factory Product({
    required String id,
    required String nameAr,
    required String nameFr,
    required String descriptionAr,
    required String descriptionFr,
    required int priceCents, // Integer to avoid float precision issues
    required String unitLabelAr,
    required String unitLabelFr,
    required int pointsPerUnit,
    required String imageUrl,
    @Default(true) bool isActive,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) = _Product;

  const Product._();

  /// Get localized product name
  String getLocalizedName(String languageCode) {
    switch (languageCode) {
      case 'ar':
        return nameAr;
      case 'fr':
        return nameFr;
      case 'en':
        return nameFr; // Fallback to French for English
      default:
        return nameAr;
    }
  }

  /// Get localized product description
  String getLocalizedDescription(String languageCode) {
    switch (languageCode) {
      case 'ar':
        return descriptionAr;
      case 'fr':
        return descriptionFr;
      case 'en':
        return descriptionFr; // Fallback to French for English
      default:
        return descriptionAr;
    }
  }

  /// Get localized unit label
  String getLocalizedUnitLabel(String languageCode) {
    switch (languageCode) {
      case 'ar':
        return unitLabelAr;
      case 'fr':
        return unitLabelFr;
      case 'en':
        return unitLabelFr; // Fallback to French for English
      default:
        return unitLabelAr;
    }
  }

  /// Convert price from cents to currency units
  double get priceInCurrency {
    return priceCents / 100.0;
  }
}
