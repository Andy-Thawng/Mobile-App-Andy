import '../models/supplier.dart';
import '../repositories/i_supplier_repository.dart';

class SupplierService {
  final ISupplierRepository supplierRepo;

  SupplierService(this.supplierRepo);

  Future<List<Supplier>> getAllSuppliers() => supplierRepo.getAllSuppliers();
  Future<void> addSupplier(Supplier supplier) => supplierRepo.addSupplier(supplier);
  Future<void> deleteSupplier(String id) => supplierRepo.deleteSupplier(id);
}
