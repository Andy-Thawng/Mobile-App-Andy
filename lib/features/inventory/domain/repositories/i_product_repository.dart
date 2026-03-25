import '../models/product.dart';

abstract class IProductRepository {
  // Future<void> addProduct(Product product);

  // ONLY MAP — no id argument!
  Future<void> addRawMap(Map<String, dynamic> map);

  Future<Product?> getProduct(String id);

  Stream<List<Product>> watchAllProducts({String? search});

  Future<List<Product>> getAllProducts({
    int page,
    int pageSize,
    String? search,
  });

  Future<void> updateProduct(Product product);

  // update still needs id
  Future<void> updateRawMap(String id, Map<String, dynamic> map);

  Future<void> deleteProduct(String id);

  Future<List<Product>> lowStockProducts(
    int threshold, {
    int limit,
  });
}






