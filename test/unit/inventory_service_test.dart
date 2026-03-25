// test/unit/inventory_service_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:assignment_pjt/features/inventory/domain/models/product.dart';
import 'package:assignment_pjt/features/inventory/domain/models/sale.dart';
import 'package:assignment_pjt/features/inventory/domain/repositories/i_product_repository.dart';
import 'package:assignment_pjt/features/inventory/domain/repositories/i_sale_repository.dart';
import 'package:assignment_pjt/features/inventory/domain/services/inventory_service.dart';

class MockProductRepo extends Mock implements IProductRepository {}

class MockSaleRepo extends Mock implements ISaleRepository {}

class FakeProduct extends Fake implements Product {}

class FakeSale extends Fake implements Sale {}

void main() {
  late MockProductRepo productRepo;
  late MockSaleRepo saleRepo;
  late InventoryService service;

  setUpAll(() {
    registerFallbackValue(FakeProduct());
    registerFallbackValue(FakeSale());
  });

  setUp(() {
    productRepo = MockProductRepo();
    saleRepo = MockSaleRepo();
    service = InventoryService(productRepo: productRepo, saleRepo: saleRepo);
  });

  test('throws when quantity <= 0', () async {
    expect(
      () => service.sellProduct(productId: 'p1', qty: 0),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('throws when product not found', () async {
    when(() => productRepo.getProduct('missing'))
        .thenAnswer((_) async => null);

    expect(
      () => service.sellProduct(productId: 'missing', qty: 1),
      throwsA(isA<StateError>()),
    );
  });

  test('throws when insufficient stock', () async {
    final product = Product(
      id: 'p1',
      name: 'Coke',
      category: 'Drinks',
      price: 2.5,
      stockQuantity: 3,
      supplierId: null,
      createdAt: DateTime.now(),
    );

    when(() => productRepo.getProduct('p1')).thenAnswer((_) async => product);

    expect(
      () => service.sellProduct(productId: 'p1', qty: 5),
      throwsA(isA<StateError>()),
    );
  });

  test('updates stock and records sale when ok', () async {
    final product = Product(
      id: 'p1',
      name: 'Coke',
      category: 'Drinks',
      price: 2.5,
      stockQuantity: 10,
      supplierId: null,
      createdAt: DateTime.now(),
    );

    when(() => productRepo.getProduct('p1')).thenAnswer((_) async => product);
    when(() => productRepo.updateProduct(any())).thenAnswer((_) async {});
    when(() => saleRepo.addSale(any())).thenAnswer((_) async {});

    await service.sellProduct(productId: 'p1', qty: 3);

    verify(() => productRepo.updateProduct(any(
          that: isA<Product>().having(
            (p) => p.stockQuantity,
            'stockQuantity',
            7,
          ),
        ))).called(1);

    verify(() => saleRepo.addSale(any(
          that: isA<Sale>()
              .having((s) => s.productId, 'productId', 'p1')
              .having((s) => s.quantity, 'quantity', 3),
        ))).called(1);
  });
}
