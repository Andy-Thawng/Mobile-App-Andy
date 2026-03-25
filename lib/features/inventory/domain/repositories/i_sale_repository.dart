import '../models/sale.dart';

abstract class ISaleRepository {
  Future<void> addSale(Sale sale);
  Future<List<Sale>> getAllSales({int page = 0, int pageSize = 50});
  Future<List<Sale>> getSalesByProduct(String productId);
  Future<Map<String, int>> getTopSellingProducts(int limit);
}
