import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

/// Remote data source for product operations with Firestore
class ProductRemoteDataSource {
  final FirebaseFirestore _firestore;

  ProductRemoteDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Fetch all active products from Firestore
  /// Returns products sorted by createdAt descending
  Future<List<ProductModel>> getAllProducts() async {
    try {
      final querySnapshot = await _firestore
          .collection('products')
          .where('isActive', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch products: $e');
    }
  }

  /// Get product by ID
  Future<ProductModel?> getProductById(String productId) async {
    try {
      final docSnapshot =
          await _firestore.collection('products').doc(productId).get();

      if (!docSnapshot.exists) {
        return null;
      }

      return ProductModel.fromFirestore(
          docSnapshot.data() as Map<String, dynamic>, docSnapshot.id);
    } catch (e) {
      throw Exception('Failed to fetch product: $e');
    }
  }

  /// Get products by category
  /// Useful for future category filtering feature
  Future<List<ProductModel>> getProductsByCategory(String category) async {
    try {
      final querySnapshot = await _firestore
          .collection('products')
          .where('isActive', isEqualTo: true)
          .where('category', isEqualTo: category)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch products by category: $e');
    }
  }

  /// Search products by name (client-side filtering after fetch)
  /// This is a simple implementation - for production, consider Algolia or similar
  Future<List<ProductModel>> searchProducts(
      String query, String languageCode) async {
    try {
      // Fetch all products first
      final allProducts = await getAllProducts();

      // Filter by search query in localized name
      final lowercaseQuery = query.toLowerCase();
      return allProducts.where((product) {
        final localizedName =
            product.getLocalizedName(languageCode).toLowerCase();
        return localizedName.contains(lowercaseQuery);
      }).toList();
    } catch (e) {
      throw Exception('Failed to search products: $e');
    }
  }

  /// Stream of all active products (real-time updates)
  Stream<List<ProductModel>> streamAllProducts() {
    return _firestore
        .collection('products')
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ProductModel.fromFirestore(doc.data(), doc.id))
            .toList());
  }

  /// Stream product by ID (real-time updates)
  Stream<ProductModel?> streamProductById(String productId) {
    return _firestore
        .collection('products')
        .doc(productId)
        .snapshots()
        .map((docSnapshot) {
      if (!docSnapshot.exists) return null;
      return ProductModel.fromFirestore(
          docSnapshot.data() as Map<String, dynamic>, docSnapshot.id);
    });
  }
}
