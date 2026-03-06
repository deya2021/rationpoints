import 'package:cloud_firestore/cloud_firestore.dart';

/// Product data model matching Firestore schema
/// Contains bilingual fields (AR/FR) for name, description, and unit labels
class ProductModel {
  final String id;
  final String nameAr;
  final String nameFr;
  final String descriptionAr;
  final String descriptionFr;
  final int priceCents; // Price in cents (e.g., 45000 = 450.00 DZD)
  final String unitLabelAr;
  final String unitLabelFr;
  final int pointsPerUnit;
  final String imageUrl;
  final bool isActive;
  final String? category; // Optional category for filtering
  final DateTime createdAt;
  final DateTime updatedAt;

  ProductModel({
    required this.id,
    required this.nameAr,
    required this.nameFr,
    required this.descriptionAr,
    required this.descriptionFr,
    required this.priceCents,
    required this.unitLabelAr,
    required this.unitLabelFr,
    required this.pointsPerUnit,
    required this.imageUrl,
    required this.isActive,
    this.category,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Get localized name based on language code
  String getLocalizedName(String languageCode) {
    switch (languageCode) {
      case 'ar':
        return nameAr;
      case 'fr':
        return nameFr;
      default:
        return nameFr; // Default to French
    }
  }

  /// Get localized description based on language code
  String getLocalizedDescription(String languageCode) {
    switch (languageCode) {
      case 'ar':
        return descriptionAr;
      case 'fr':
        return descriptionFr;
      default:
        return descriptionFr; // Default to French
    }
  }

  /// Get localized unit label based on language code
  String getLocalizedUnitLabel(String languageCode) {
    switch (languageCode) {
      case 'ar':
        return unitLabelAr;
      case 'fr':
        return unitLabelFr;
      default:
        return unitLabelFr; // Default to French
    }
  }

  /// Convert price in cents to decimal format (e.g., 45000 → 450.00)
  double get priceDecimal => priceCents / 100.0;

  /// Format price with currency symbol (e.g., "450.00 د.ج")
  String formatPrice({String currencySymbol = 'د.ج'}) {
    return '${priceDecimal.toStringAsFixed(2)} $currencySymbol';
  }

  /// Alias getters for English (returns French as fallback)
  String get nameEn => nameFr;
  String get descriptionEn => descriptionFr;
  String get unitLabelEn => unitLabelFr;

  /// Stock quantity placeholder (always returns 999 for demo)
  int get stockQuantity => 999;

  /// Create ProductModel from Firestore document
  factory ProductModel.fromFirestore(Map<String, dynamic> data, String id) {
    return ProductModel(
      id: id,
      nameAr: data['name_ar'] as String? ?? '',
      nameFr: data['name_fr'] as String? ?? '',
      descriptionAr: data['description_ar'] as String? ?? '',
      descriptionFr: data['description_fr'] as String? ?? '',
      priceCents: data['price_cents'] as int? ?? 0,
      unitLabelAr: data['unitLabel_ar'] as String? ?? '',
      unitLabelFr: data['unitLabel_fr'] as String? ?? '',
      pointsPerUnit: data['points_per_unit'] as int? ?? 0,
      imageUrl: data['imageUrl'] as String? ?? '',
      isActive: data['isActive'] as bool? ?? true,
      category: data['category'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert ProductModel to Firestore-compatible map
  Map<String, dynamic> toFirestore() {
    return {
      'name_ar': nameAr,
      'name_fr': nameFr,
      'description_ar': descriptionAr,
      'description_fr': descriptionFr,
      'price_cents': priceCents,
      'unitLabel_ar': unitLabelAr,
      'unitLabel_fr': unitLabelFr,
      'points_per_unit': pointsPerUnit,
      'imageUrl': imageUrl,
      'isActive': isActive,
      if (category != null) 'category': category,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// Create a copy with updated fields
  ProductModel copyWith({
    String? id,
    String? nameAr,
    String? nameFr,
    String? descriptionAr,
    String? descriptionFr,
    int? priceCents,
    String? unitLabelAr,
    String? unitLabelFr,
    int? pointsPerUnit,
    String? imageUrl,
    bool? isActive,
    String? category,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      nameAr: nameAr ?? this.nameAr,
      nameFr: nameFr ?? this.nameFr,
      descriptionAr: descriptionAr ?? this.descriptionAr,
      descriptionFr: descriptionFr ?? this.descriptionFr,
      priceCents: priceCents ?? this.priceCents,
      unitLabelAr: unitLabelAr ?? this.unitLabelAr,
      unitLabelFr: unitLabelFr ?? this.unitLabelFr,
      pointsPerUnit: pointsPerUnit ?? this.pointsPerUnit,
      imageUrl: imageUrl ?? this.imageUrl,
      isActive: isActive ?? this.isActive,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'ProductModel(id: $id, nameAr: $nameAr, nameFr: $nameFr, priceCents: $priceCents, pointsPerUnit: $pointsPerUnit)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ProductModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
