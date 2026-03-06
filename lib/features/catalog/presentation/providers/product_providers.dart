import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/datasources/product_remote_datasource.dart';
import '../../data/repositories/product_repository.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../data/models/product_model.dart';

// ============================================================================
// DATA SOURCES & REPOSITORIES
// ============================================================================

/// Provider for ProductRemoteDataSource
final productRemoteDataSourceProvider = Provider<ProductRemoteDataSource>((ref) {
  return ProductRemoteDataSource(firestore: FirebaseFirestore.instance);
});

/// Provider for ProductRepository
final productRepositoryProvider = Provider<ProductRepository>((ref) {
  final remoteDataSource = ref.watch(productRemoteDataSourceProvider);
  return ProductRepositoryImpl(remoteDataSource: remoteDataSource);
});

// ============================================================================
// PRODUCT LIST PROVIDERS
// ============================================================================

/// Stream provider for all active products (real-time updates)
final productsStreamProvider = StreamProvider<List<ProductModel>>((ref) {
  final repository = ref.watch(productRepositoryProvider);
  return repository.streamAllProducts();
});

/// Admin: Stream provider for ALL products (including inactive, real-time updates)
final allProductsStreamProvider = StreamProvider<List<ProductModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('products')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) {
    return snapshot.docs.map((doc) {
      return ProductModel.fromFirestore(
        doc.data() as Map<String, dynamic>,
        doc.id,
      );
    }).toList();
  });
});

/// Future provider for all active products (one-time fetch)
final productsFutureProvider = FutureProvider<List<ProductModel>>((ref) async {
  final repository = ref.watch(productRepositoryProvider);
  return await repository.getAllProducts();
});

// ============================================================================
// PRODUCT DETAIL PROVIDER
// ============================================================================

/// Family provider for fetching a single product by ID
final productByIdProvider =
    FutureProvider.family<ProductModel?, String>((ref, productId) async {
  final repository = ref.watch(productRepositoryProvider);
  return await repository.getProductById(productId);
});

/// Stream family provider for real-time product updates
final productStreamByIdProvider =
    StreamProvider.family<ProductModel?, String>((ref, productId) {
  final repository = ref.watch(productRepositoryProvider);
  return repository.streamProductById(productId);
});

// ============================================================================
// SEARCH & FILTER PROVIDERS
// ============================================================================

/// State provider for search query
final searchQueryProvider = StateProvider<String>((ref) => '');

/// State provider for selected language (for search)
final searchLanguageProvider = StateProvider<String>((ref) => 'ar');

/// Computed provider for filtered/searched products
final filteredProductsProvider = Provider<AsyncValue<List<ProductModel>>>((ref) {
  // Watch the products stream
  final productsAsync = ref.watch(productsStreamProvider);
  
  // Watch search query
  final searchQuery = ref.watch(searchQueryProvider);
  
  // Watch language
  final language = ref.watch(searchLanguageProvider);

  // Return loading/error states as-is
  if (productsAsync.isLoading) {
    return const AsyncValue.loading();
  }

  if (productsAsync.hasError) {
    return AsyncValue.error(productsAsync.error!, StackTrace.current);
  }

  // Get products
  final products = productsAsync.value ?? [];

  // If no search query, return all products
  if (searchQuery.isEmpty) {
    return AsyncValue.data(products);
  }

  // Filter products by search query (case-insensitive)
  final lowercaseQuery = searchQuery.toLowerCase();
  final filtered = products.where((product) {
    final localizedName = product.getLocalizedName(language).toLowerCase();
    return localizedName.contains(lowercaseQuery);
  }).toList();

  return AsyncValue.data(filtered);
});

// ============================================================================
// CATEGORY FILTER PROVIDER (Future Feature)
// ============================================================================

/// State provider for selected category filter
final selectedCategoryProvider = StateProvider<String?>((ref) => null);

/// Provider for filtering products by category
final productsByCategoryProvider =
    FutureProvider.family<List<ProductModel>, String>((ref, category) async {
  final repository = ref.watch(productRepositoryProvider);
  return await repository.getProductsByCategory(category);
});
