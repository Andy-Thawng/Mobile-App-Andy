import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/models/sale.dart';
import '../domain/repositories/i_sale_repository.dart';
import 'mappers.dart';

class SaleRepositoryImpl implements ISaleRepository {
  final _sales = FirebaseFirestore.instance.collection('sales');
  // final _products = FirebaseFirestore.instance.collection('products');

  @override
  Future<void> addSale(Sale sale) async {
    await _sales.doc(sale.id).set(sale.toMap());
  }

  @override
  Future<List<Sale>> getAllSales({int page = 0, int pageSize = 50}) async {
    final snap = await _sales
        .orderBy('date', descending: true)
        .limit((page + 1) * pageSize)
        .get();

    final docs = snap.docs.skip(page * pageSize).take(pageSize);

    return docs.map((d) => SaleDb.fromMap(d.data())).toList();
  }

  @override
  Future<List<Sale>> getSalesByProduct(String productId) async {
    final snap = await _sales
        .where('productId', isEqualTo: productId)
        .orderBy('date', descending: true)
        .get();

    return snap.docs.map((d) => SaleDb.fromMap(d.data())).toList();
  }

  @override
  Future<Map<String, int>> getTopSellingProducts(int limit) async {
    final snap = await _sales.get();

    final totals = <String, int>{};

    for (var d in snap.docs) {
      final sale = SaleDb.fromMap(d.data());
      totals[sale.productId] = (totals[sale.productId] ?? 0) + sale.quantity;
    }

    final sorted = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Map.fromEntries(sorted.take(limit));
  }
}
