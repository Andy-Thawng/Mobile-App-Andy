import '../models/supplier.dart';

abstract class ISupplierRepository {
  Future<void> addSupplier(Supplier supplier);
  Future<Supplier?> getSupplier(String id);

  Future<List<Supplier>> getAllSuppliers({
    int page,
    int pageSize,
    String? search,
  });

  Stream<List<Supplier>> watchAllSuppliers({
    String? search,
  });

  Future<void> updateSupplier(Supplier supplier);
  Future<void> deleteSupplier(String id);
}

