// test/widget/sales_screen_test.dart
import 'package:assignment_pjt/features/inventory/domain/models/product.dart';
import 'package:assignment_pjt/features/inventory/domain/models/sale.dart';
import 'package:assignment_pjt/features/inventory/domain/repositories/i_product_repository.dart';
import 'package:assignment_pjt/features/inventory/domain/repositories/i_sale_repository.dart';
import 'package:assignment_pjt/features/inventory/domain/services/inventory_service.dart';
import 'package:assignment_pjt/features/inventory/presentation/screens/sales_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// ---------- FAKE REPOS (in-memory, no Firestore) ----------

class FakeProductRepo implements IProductRepository {
  final Map<String, Product> _store = {};

  void seed(Product p) {
    _store[p.id] = p;
  }

  @override
  Future<Product?> getProduct(String id) async => _store[id];

  @override
  Future<List<Product>> getAllProducts({
    int page = 0,
    int pageSize = 50,
    String? search,
  }) async {
    final list = _store.values.toList();
    if (search == null || search.isEmpty) return list;
    final s = search.toLowerCase();
    return list.where((p) => p.name.toLowerCase().contains(s)).toList();
  }

  @override
  Future<void> updateProduct(Product product) async {
    _store[product.id] = product;
  }

  // not needed in this test
  @override
  Future<void> addRawMap(Map<String, dynamic> map) async =>
      throw UnimplementedError();
  @override
  Stream<List<Product>> watchAllProducts({String? search}) =>
      const Stream.empty();
  @override
  Future<void> updateRawMap(String id, Map<String, dynamic> map) async =>
      throw UnimplementedError();
  @override
  Future<void> deleteProduct(String id) async => _store.remove(id);
  @override
  Future<List<Product>> lowStockProducts(int threshold,
          {int limit = 50}) async =>
      _store.values
          .where((p) => p.stockQuantity <= threshold)
          .take(limit)
          .toList();
}

class FakeSaleRepo implements ISaleRepository {
  final List<Sale> sales = [];

  @override
  Future<void> addSale(Sale sale) async {
    sales.add(sale);
  }

  // unused in this specific widget test
  @override
  Future<List<Sale>> getAllSales({int page = 0, int pageSize = 50}) async =>
      sales;
  @override
  Future<List<Sale>> getSalesByProduct(String productId) async =>
      sales.where((s) => s.productId == productId).toList();
  @override
  Future<Map<String, int>> getTopSellingProducts(int limit) async =>
      <String, int>{};
}

void main() {
  testWidgets('SalesScreen records a sale and updates stock', (tester) async {
    // seed data
    final fakeProductRepo = FakeProductRepo();
    final fakeSaleRepo = FakeSaleRepo();

    final product = Product(
      id: 'p1',
      name: 'Coke 1L',
      category: 'Drinks',
      price: 2.5,
      stockQuantity: 10,
      supplierId: null,
      createdAt: DateTime.now(),
    );
    fakeProductRepo.seed(product);

    final inventoryService = InventoryService(
      productRepo: fakeProductRepo,
      saleRepo: fakeSaleRepo,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          productRepoProvider.overrideWithValue(fakeProductRepo),
          saleRepoProvider.overrideWithValue(fakeSaleRepo),
          inventoryServiceProvider.overrideWithValue(inventoryService),
        ],
        child: const MaterialApp(home: SalesScreen()),
      ),
    );

    await tester.pumpAndSettle();

    // select product from dropdown
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Coke 1L  •  Stock 10').last);
    await tester.pumpAndSettle();

    // enter quantity "3"
    await tester.enterText(find.byType(TextField).first, '3');
    await tester.pump();

    // tap "Submit Sale"
    await tester.tap(find.text('Submit Sale'));
    await tester.pumpAndSettle();

    // assert sale recorded
    expect(fakeSaleRepo.sales.length, 1);
    expect(fakeSaleRepo.sales.first.quantity, 3);

    // assert product stock updated
    final updated = await fakeProductRepo.getProduct('p1');
    expect(updated!.stockQuantity, 7);
  });
}
