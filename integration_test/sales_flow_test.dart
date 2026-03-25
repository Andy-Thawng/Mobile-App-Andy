// integration_test/sales_flow_test.dart
import 'package:assignment_pjt/features/inventory/domain/models/product.dart';
import 'package:assignment_pjt/features/inventory/domain/models/sale.dart';
import 'package:assignment_pjt/features/inventory/domain/repositories/i_product_repository.dart';
import 'package:assignment_pjt/features/inventory/domain/repositories/i_sale_repository.dart';
import 'package:assignment_pjt/features/inventory/domain/services/inventory_service.dart';
import 'package:assignment_pjt/features/inventory/presentation/screens/sales_screen.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

// ---- Fake repos (product = in memory, sale = FakeFirestore) ----

class ITFakeProductRepo implements IProductRepository {
  final Map<String, Product> _store = {};

  void seed(Product p) => _store[p.id] = p;

  @override
  Future<Product?> getProduct(String id) async => _store[id];

  @override
  Future<List<Product>> getAllProducts({
    int page = 0,
    int pageSize = 50,
    String? search,
  }) async =>
      _store.values.toList();

  @override
  Future<void> updateProduct(Product product) async {
    _store[product.id] = product;
  }

  @override
  Future<void> deleteProduct(String id) async => _store.remove(id);

  // unused here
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
  Future<List<Product>> lowStockProducts(int threshold, {int limit = 50}) async =>
      _store.values
          .where((p) => p.stockQuantity <= threshold)
          .take(limit)
          .toList();
}

class ITFakeSaleRepo implements ISaleRepository {
  final FakeFirebaseFirestore firestore;

  ITFakeSaleRepo(this.firestore);

  @override
  Future<void> addSale(Sale sale) async {
    await firestore.collection('sales').doc(sale.id).set({
      'id': sale.id,
      'productId': sale.productId,
      'quantity': sale.quantity,
      'date': sale.date.millisecondsSinceEpoch,
    });
  }

  // minimal implementations
  @override
  Future<List<Sale>> getAllSales({int page = 0, int pageSize = 50}) async {
    final snap = await firestore.collection('sales').get();
    return snap.docs
        .map((d) => Sale(
              id: d['id'] as String,
              productId: d['productId'] as String,
              quantity: d['quantity'] as int,
              date: DateTime.fromMillisecondsSinceEpoch(d['date'] as int),
            ))
        .toList();
  }

  @override
  Future<List<Sale>> getSalesByProduct(String productId) async =>
      (await getAllSales())
          .where((s) => s.productId == productId)
          .toList();

  @override
  Future<Map<String, int>> getTopSellingProducts(int limit) async {
    final all = await getAllSales();
    final map = <String, int>{};
    for (final s in all) {
      map[s.productId] = (map[s.productId] ?? 0) + s.quantity;
    }
    return map;
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('full sales flow saves sale in FakeFirestore',
      (tester) async {
    final fakeDb = FakeFirebaseFirestore();
    final productRepo = ITFakeProductRepo();
    final saleRepo = ITFakeSaleRepo(fakeDb);

    final product = Product(
      id: 'p1',
      name: 'Sprite 1L',
      category: 'Drinks',
      price: 2.0,
      stockQuantity: 20,
      supplierId: null,
      createdAt: DateTime.now(),
    );
    productRepo.seed(product);

    final service =
        InventoryService(productRepo: productRepo, saleRepo: saleRepo);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          productRepoProvider.overrideWithValue(productRepo),
          saleRepoProvider.overrideWithValue(saleRepo),
          inventoryServiceProvider.overrideWithValue(service),
        ],
        child: const MaterialApp(home: SalesScreen()),
      ),
    );

    await tester.pumpAndSettle();

    // choose product
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sprite 1L  •  Stock 20').last);
    await tester.pumpAndSettle();

    // enter quantity 5
    await tester.enterText(find.byType(TextField).first, '5');
    await tester.pump();

    // submit
    await tester.tap(find.text('Submit Sale'));
    await tester.pumpAndSettle();

    // check firestore has one sale
    final snap = await fakeDb.collection('sales').get();
    expect(snap.docs.length, 1);
    expect(snap.docs.first.data()['quantity'], 5);

    // stock updated in repo
    final updated = await productRepo.getProduct('p1');
    expect(updated!.stockQuantity, 15);
  });
}
