import 'package:cloud_firestore/cloud_firestore.dart';

/// Seed initial products into Firestore (run once)
class ProductSeeder {
  static Future<void> seedProducts() async {
    final firestore = FirebaseFirestore.instance;
    final productsRef = firestore.collection('products');

    // Check if products already exist
    final existing = await productsRef.limit(1).get();
    if (existing.docs.isNotEmpty) {
      return; // Products already seeded
    }

    final now = Timestamp.now();

    final products = [
      {
        'name_ar': 'أرز بسمتي',
        'name_fr': 'Riz Basmati',
        'description_ar': 'أرز بسمتي عالي الجودة 5 كغ',
        'description_fr': 'Riz Basmati haute qualité 5kg',
        'price_cents': 250000,
        'unit_label_ar': 'كيس 5 كغ',
        'unit_label_fr': 'Sac 5kg',
        'points_per_unit': 25,
        'category': 'grains',
        'isActive': true,
        'stock': 100,
        'createdAt': now,
        'updatedAt': now,
      },
      {
        'name_ar': 'سكر أبيض',
        'name_fr': 'Sucre Blanc',
        'description_ar': 'سكر أبيض مكرر 1 كغ',
        'description_fr': 'Sucre blanc raffiné 1kg',
        'price_cents': 80000,
        'unit_label_ar': 'كيس 1 كغ',
        'unit_label_fr': 'Sachet 1kg',
        'points_per_unit': 8,
        'category': 'essentials',
        'isActive': true,
        'stock': 200,
        'createdAt': now,
        'updatedAt': now,
      },
      {
        'name_ar': 'زيت نباتي',
        'name_fr': 'Huile Végétale',
        'description_ar': 'زيت نباتي للطبخ 1 لتر',
        'description_fr': 'Huile végétale de cuisson 1L',
        'price_cents': 120000,
        'unit_label_ar': 'قارورة 1 لتر',
        'unit_label_fr': 'Bouteille 1L',
        'points_per_unit': 12,
        'category': 'oils',
        'isActive': true,
        'stock': 150,
        'createdAt': now,
        'updatedAt': now,
      },
      {
        'name_ar': 'حليب بودرة',
        'name_fr': 'Lait en Poudre',
        'description_ar': 'حليب بودرة كامل الدسم 400غ',
        'description_fr': 'Lait en poudre entier 400g',
        'price_cents': 180000,
        'unit_label_ar': 'علبة 400غ',
        'unit_label_fr': 'Boîte 400g',
        'points_per_unit': 18,
        'category': 'dairy',
        'isActive': true,
        'stock': 80,
        'createdAt': now,
        'updatedAt': now,
      },
      {
        'name_ar': 'شاي أخضر',
        'name_fr': 'Thé Vert',
        'description_ar': 'شاي أخضر صيني 250غ',
        'description_fr': 'Thé vert chinois 250g',
        'price_cents': 150000,
        'unit_label_ar': 'علبة 250غ',
        'unit_label_fr': 'Boîte 250g',
        'points_per_unit': 15,
        'category': 'beverages',
        'isActive': true,
        'stock': 120,
        'createdAt': now,
        'updatedAt': now,
      },
      {
        'name_ar': 'دقيق قمح',
        'name_fr': 'Farine de Blé',
        'description_ar': 'دقيق قمح أبيض 2 كغ',
        'description_fr': 'Farine de blé blanche 2kg',
        'price_cents': 100000,
        'unit_label_ar': 'كيس 2 كغ',
        'unit_label_fr': 'Sac 2kg',
        'points_per_unit': 10,
        'category': 'grains',
        'isActive': true,
        'stock': 90,
        'createdAt': now,
        'updatedAt': now,
      },
    ];

    // Add all products
    final batch = firestore.batch();
    for (final product in products) {
      batch.set(productsRef.doc(), product);
    }
    await batch.commit();
  }
}
