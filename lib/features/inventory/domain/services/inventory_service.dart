import '../models/product.dart';
import '../models/sale.dart';
import '../repositories/i_product_repository.dart';
import '../repositories/i_sale_repository.dart';

class InventoryService {
  final IProductRepository productRepo;
  final ISaleRepository saleRepo;

  InventoryService({
    required this.productRepo,
    required this.saleRepo,
  });

  /// ✅ Sell product using repository abstraction
  Future<void> sellProduct({
    required String productId,
    required int qty,
  }) async {
    if (qty <= 0) {
      throw ArgumentError('Quantity must be positive');
    }

    // 🔹 Fetch product from repo
    final product = await productRepo.getProduct(productId);
    if (product == null) {
      throw StateError('Product not found');
    }

    if (product.stockQuantity < qty) {
      throw StateError('Insufficient stock');
    }

    // 🔹 Update product stock
    // 🔹 Update product stock
    final updated = Product(
      id: product.id,
      name: product.name,
      price: product.price,
      stockQuantity: product.stockQuantity - qty,
      category: product.category,
      supplierId: product.supplierId,
      createdAt: product.createdAt,
    );

    await productRepo.updateProduct(updated);

    // 🔹 Record sale
    final sale = Sale(
      id: _uuid(),
      productId: product.id,
      quantity: qty,
      date: DateTime.now(),
    );
    await saleRepo.addSale(sale);
  }

  /// Get low stock products
  Future<List<Product>> lowStockProducts(int threshold) =>
      productRepo.lowStockProducts(threshold, limit: 100);

  /// Get top selling products
  Future<Map<String, int>> topSellingProducts({int limit = 10}) =>
      saleRepo.getTopSellingProducts(limit);

  String _uuid() => DateTime.now().microsecondsSinceEpoch.toString();
}
