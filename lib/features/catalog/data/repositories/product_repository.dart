import '../models/product_model.dart';

/// Product repository interface (clean architecture)
abstract class ProductRepository {
  /// Fetch all active products
  Future<List<ProductModel>> getAllProducts();

  /// Get product by ID
  Future<ProductModel?> getProductById(String productId);

  /// Get products by category
  Future<List<ProductModel>> getProductsByCategory(String category);

  /// Search products by query
  Future<List<ProductModel>> searchProducts(String query, String languageCode);

  /// Stream all active products (real-time)
  Stream<List<ProductModel>> streamAllProducts();

  /// Stream product by ID (real-time)
  Stream<ProductModel?> streamProductById(String productId);
}
