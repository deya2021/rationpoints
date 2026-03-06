import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../generated/app_localizations.dart';
import '../../../catalog/data/models/product_model.dart';
import '../../../catalog/presentation/providers/product_providers.dart';

/// Admin Product Management Screen
/// Allows admins to view, create, edit, and toggle product status
class AdminProductsScreen extends ConsumerStatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  ConsumerState<AdminProductsScreen> createState() =>
      _AdminProductsScreenState();
}

class _AdminProductsScreenState extends ConsumerState<AdminProductsScreen> {
  bool _showInactiveProducts = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final productsAsync = ref.watch(allProductsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.productManagement ?? 'Product Management'),
        elevation: 2,
        actions: [
          // Toggle show inactive
          IconButton(
            icon: Icon(
              _showInactiveProducts
                  ? Icons.visibility
                  : Icons.visibility_off,
            ),
            tooltip: _showInactiveProducts
                ? (l10n.hideInactive ?? 'Hide inactive')
                : (l10n.showInactive ?? 'Show inactive'),
            onPressed: () {
              setState(() {
                _showInactiveProducts = !_showInactiveProducts;
              });
            },
          ),
        ],
      ),
      body: productsAsync.when(
        data: (products) {
          // Filter products based on toggle
          final filteredProducts = _showInactiveProducts
              ? products
              : products.where((p) => p.isActive).toList();

          if (filteredProducts.isEmpty) {
            return _buildEmptyState(context, theme, l10n);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filteredProducts.length,
            itemBuilder: (context, index) {
              final product = filteredProducts[index];
              return _buildProductCard(context, theme, l10n, product);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
              const SizedBox(height: 16),
              Text('${l10n.error}: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  ref.invalidate(allProductsStreamProvider);
                },
                child: Text(l10n.retry),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showProductDialog(context, theme, l10n, null),
        icon: const Icon(Icons.add),
        label: Text(l10n.addProduct ?? 'Add Product'),
      ),
    );
  }

  /// Build empty state
  Widget _buildEmptyState(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 96,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 24),
            Text(
              l10n.noProducts ?? 'No products found',
              style: theme.textTheme.titleLarge?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.addFirstProduct ?? 'Add your first product',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build product card
  Widget _buildProductCard(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    ProductModel product,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product header
            Row(
              children: [
                // Product image (placeholder)
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: product.imageUrl != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            product.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(
                              Icons.image,
                              color: Colors.grey[400],
                            ),
                          ),
                        )
                      : Icon(
                          Icons.image,
                          color: Colors.grey[400],
                        ),
                ),
                const SizedBox(width: 12),
                
                // Product info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.nameEn,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        product.descriptionEn ?? '',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                
                // Active toggle
                Switch(
                  value: product.isActive,
                  onChanged: (value) => _toggleProductStatus(product, value),
                ),
              ],
            ),
            const Divider(height: 16),
            
            // Product details
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildDetailChip(
                  l10n.price,
                  '${(product.priceCents / 100).toStringAsFixed(2)}',
                  Icons.attach_money,
                  Colors.green,
                ),
                _buildDetailChip(
                  l10n.points,
                  '${product.pointsPerUnit}',
                  Icons.stars,
                  Colors.orange,
                ),
                _buildDetailChip(
                  l10n.stock ?? 'Stock',
                  '${product.stockQuantity}',
                  Icons.inventory,
                  Colors.blue,
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _showProductDialog(
                    context,
                    theme,
                    l10n,
                    product,
                  ),
                  icon: const Icon(Icons.edit, size: 18),
                  label: Text(l10n.edit),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _confirmDeleteProduct(
                    context,
                    theme,
                    l10n,
                    product,
                  ),
                  icon: const Icon(Icons.delete, size: 18),
                  label: Text(l10n.delete ?? 'Delete'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Build detail chip
  Widget _buildDetailChip(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Toggle product active status
  Future<void> _toggleProductStatus(ProductModel product, bool isActive) async {
    try {
      await FirebaseFirestore.instance
          .collection('products')
          .doc(product.id)
          .update({
        'isActive': isActive,
        'updated_at': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isActive
                  ? 'Product activated'
                  : 'Product deactivated',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Show product creation/edit dialog
  void _showProductDialog(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    ProductModel? product,
  ) {
    final nameController = TextEditingController(text: product?.nameEn ?? '');
    final nameArController = TextEditingController(text: product?.nameAr ?? '');
    final nameFrController = TextEditingController(text: product?.nameFr ?? '');
    final descController = TextEditingController(text: product?.descriptionEn ?? '');
    final descArController = TextEditingController(text: product?.descriptionAr ?? '');
    final descFrController = TextEditingController(text: product?.descriptionFr ?? '');
    final priceController = TextEditingController(
      text: product != null ? (product.priceCents / 100).toString() : '',
    );
    final pointsController = TextEditingController(
      text: product?.pointsPerUnit.toString() ?? '',
    );
    final stockController = TextEditingController(
      text: product?.stockQuantity.toString() ?? '0',
    );
    final unitController = TextEditingController(text: product?.unitLabelEn ?? 'kg');
    final imageController = TextEditingController(text: product?.imageUrl ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          product == null
              ? (l10n.addProduct ?? 'Add Product')
              : (l10n.editProduct ?? 'Edit Product'),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: '${l10n.productName ?? 'Product Name'} (EN)',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameArController,
                decoration: InputDecoration(
                  labelText: '${l10n.productName ?? 'Product Name'} (AR)',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameFrController,
                decoration: InputDecoration(
                  labelText: '${l10n.productName ?? 'Product Name'} (FR)',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                decoration: InputDecoration(
                  labelText: '${l10n.description ?? 'Description'} (EN)',
                  border: const OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: priceController,
                      decoration: InputDecoration(
                        labelText: l10n.price,
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.attach_money),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: pointsController,
                      decoration: InputDecoration(
                        labelText: l10n.points,
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.stars),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: stockController,
                decoration: InputDecoration(
                  labelText: l10n.stock ?? 'Stock Quantity',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.inventory),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: unitController,
                decoration: InputDecoration(
                  labelText: l10n.unit ?? 'Unit',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: imageController,
                decoration: InputDecoration(
                  labelText: l10n.imageUrl ?? 'Image URL',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.image),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              _saveProduct(
                context,
                l10n,
                product,
                nameController.text,
                nameArController.text,
                nameFrController.text,
                descController.text,
                descArController.text,
                descFrController.text,
                priceController.text,
                pointsController.text,
                stockController.text,
                unitController.text,
                imageController.text,
              );
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  /// Save product (create or update)
  Future<void> _saveProduct(
    BuildContext context,
    AppLocalizations l10n,
    ProductModel? product,
    String nameEn,
    String nameAr,
    String nameFr,
    String descEn,
    String descAr,
    String descFr,
    String price,
    String points,
    String stock,
    String unit,
    String imageUrl,
  ) async {
    // Validation
    if (nameEn.isEmpty || price.isEmpty || points.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.fillRequiredFields ?? 'Fill required fields'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final priceCents = (double.parse(price) * 100).toInt();
      final pointsPerUnit = int.parse(points);
      final stockQuantity = int.parse(stock);

      final data = {
        'name_en': nameEn,
        'name_ar': nameAr.isNotEmpty ? nameAr : nameEn,
        'name_fr': nameFr.isNotEmpty ? nameFr : nameEn,
        'description_en': descEn,
        'description_ar': descAr.isNotEmpty ? descAr : descEn,
        'description_fr': descFr.isNotEmpty ? descFr : descEn,
        'price_cents': priceCents,
        'points_per_unit': pointsPerUnit,
        'stock_quantity': stockQuantity,
        'unit_label_en': unit,
        'unit_label_ar': unit,
        'unit_label_fr': unit,
        'image_url': imageUrl.isNotEmpty ? imageUrl : null,
        'isActive': product?.isActive ?? true,
        'updated_at': FieldValue.serverTimestamp(),
      };

      if (product == null) {
        // Create new product
        data['created_at'] = FieldValue.serverTimestamp();
        await FirebaseFirestore.instance.collection('products').add(data);
      } else {
        // Update existing product
        await FirebaseFirestore.instance
            .collection('products')
            .doc(product.id)
            .update(data);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              product == null
                  ? (l10n.productAdded ?? 'Product added')
                  : (l10n.productUpdated ?? 'Product updated'),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Confirm product deletion
  void _confirmDeleteProduct(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    ProductModel product,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.confirmDelete ?? 'Confirm Delete'),
        content: Text(
          '${l10n.deleteProductConfirm ?? 'Delete product'}: ${product.nameEn}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deleteProduct(context, l10n, product);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: Text(l10n.delete ?? 'Delete'),
          ),
        ],
      ),
    );
  }

  /// Delete product
  Future<void> _deleteProduct(
    BuildContext context,
    AppLocalizations l10n,
    ProductModel product,
  ) async {
    try {
      await FirebaseFirestore.instance
          .collection('products')
          .doc(product.id)
          .delete();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.productDeleted ?? 'Product deleted'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
