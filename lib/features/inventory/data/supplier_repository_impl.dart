import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/models/supplier.dart';
import '../domain/repositories/i_supplier_repository.dart';
import 'mappers.dart';

class SupplierRepositoryImpl implements ISupplierRepository {
  final _suppliers = FirebaseFirestore.instance.collection('suppliers');

  @override
  Future<void> addSupplier(Supplier supplier) async {
    await _suppliers.doc(supplier.id).set({
      ...supplier.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<Supplier?> getSupplier(String id) async {
    final doc = await _suppliers.doc(id).get();
    if (!doc.exists) return null;

    final data = doc.data();
    if (data == null) return null;

    return SupplierDb.fromMap(_fixTimestamp(data));
  }

  // -----------------------------
  // REAL-TIME SUPPLIER STREAM
  // -----------------------------
  @override
  Stream<List<Supplier>> watchAllSuppliers({String? search}) {
    Query<Map<String, dynamic>> query =
        _suppliers.orderBy('createdAt', descending: true);

    if (search != null && search.isNotEmpty) {
      final end = '$search\uf8ff';
      query = query
          .where('name', isGreaterThanOrEqualTo: search)
          .where('name', isLessThanOrEqualTo: end);
    }

    return query.snapshots().map(
      (snap) => snap.docs
          .map((d) => SupplierDb.fromMap(_fixTimestamp(d.data())))
          .toList(),
    );
  }

  @override
  Future<List<Supplier>> getAllSuppliers({
    int page = 0,
    int pageSize = 50,
    String? search,
  }) async {
    Query<Map<String, dynamic>> query =
        _suppliers.orderBy('createdAt', descending: true);

    if (search != null && search.isNotEmpty) {
      final end = '$search\uf8ff';
      query = query
          .where('name', isGreaterThanOrEqualTo: search)
          .where('name', isLessThanOrEqualTo: end);
    }

    final snapshot = await query.limit((page + 1) * pageSize).get();
    final docs = snapshot.docs.skip(page * pageSize).take(pageSize);

    return docs
        .map((d) => SupplierDb.fromMap(_fixTimestamp(d.data())))
        .toList();
  }

  @override
  Future<void> updateSupplier(Supplier supplier) async {
    await _suppliers.doc(supplier.id).update({
      ...supplier.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deleteSupplier(String id) async {
    await _suppliers.doc(id).delete();
  }

  // -----------------------------
  // TIMESTAMP FIXER (Firestore → int)
  // -----------------------------
  Map<String, dynamic> _fixTimestamp(Map<String, dynamic> data) {
    final createdAt = data['createdAt'];
    if (createdAt is Timestamp) {
      data['createdAt'] = createdAt.millisecondsSinceEpoch;
    } else if (createdAt == null) {
      data['createdAt'] = 0;
    }

    final updatedAt = data['updatedAt'];
    if (updatedAt is Timestamp) {
      data['updatedAt'] = updatedAt.millisecondsSinceEpoch;
    }

    return data;
  }
}
