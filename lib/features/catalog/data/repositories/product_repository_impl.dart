import '../datasources/product_remote_datasource.dart';
import '../models/product_model.dart';
import 'product_repository.dart';

/// Implementation of ProductRepository using Firestore datasource
class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource _remoteDataSource;

  ProductRepositoryImpl({required ProductRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  @override
  Future<List<ProductModel>> getAllProducts() async {
    try {
      return await _remoteDataSource.getAllProducts();
    } catch (e) {
      throw Exception('Repository: Failed to get all products - $e');
    }
  }

  @override
  Future<ProductModel?> getProductById(String productId) async {
    try {
      return await _remoteDataSource.getProductById(productId);
    } catch (e) {
      throw Exception('Repository: Failed to get product by ID - $e');
    }
  }

  @override
  Future<List<ProductModel>> getProductsByCategory(String category) async {
    try {
      return await _remoteDataSource.getProductsByCategory(category);
    } catch (e) {
      throw Exception('Repository: Failed to get products by category - $e');
    }
  }

  @override
  Future<List<ProductModel>> searchProducts(
      String query, String languageCode) async {
    try {
      return await _remoteDataSource.searchProducts(query, languageCode);
    } catch (e) {
      throw Exception('Repository: Failed to search products - $e');
    }
  }

  @override
  Stream<List<ProductModel>> streamAllProducts() {
    return _remoteDataSource.streamAllProducts();
  }

  @override
  Stream<ProductModel?> streamProductById(String productId) {
    return _remoteDataSource.streamProductById(productId);
  }
}
