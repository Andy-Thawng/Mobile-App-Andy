import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/models/product.dart';
import '../domain/repositories/i_product_repository.dart';
import 'mappers.dart';

class ProductRepositoryImpl implements IProductRepository {
  final _products = FirebaseFirestore.instance.collection('products');

  @override
  Future<void> addRawMap(Map<String, dynamic> map) async {
    final id = map["id"];
    await _products.doc(id).set(map);
  }

  @override
  Future<Product?> getProduct(String id) async {
    final doc = await _products.doc(id).get();
    if (!doc.exists) return null;

    final data = doc.data();
    if (data == null) return null;

    return ProductDb.fromMap(_fixTimestamp(data));
  }

  @override
  Stream<List<Product>> watchAllProducts({String? search}) {
    Query<Map<String, dynamic>> query;

    if (search != null && search.isNotEmpty) {
      final end = '$search\uf8ff';

      query = _products
          .orderBy('name') // search must sort by name only
          .startAt([search]).endAt([end]);
    } else {
      query = _products.orderBy('updatedAt', descending: true);
    }

    return query.snapshots().map(
          (snap) => snap.docs
              .map((d) => ProductDb.fromMap(_fixTimestamp(d.data())))
              .toList(),
        );
  }

  @override
  Future<List<Product>> getAllProducts({
    int page = 0,
    int pageSize = 50,
    String? search,
  }) async {
    Query<Map<String, dynamic>> query;

    if (search != null && search.isNotEmpty) {
      final end = '$search\uf8ff';

      query = _products.orderBy('name').startAt([search]).endAt([end]);
    } else {
      query = _products.orderBy('updatedAt', descending: true);
    }

    final snapshot = await query.limit((page + 1) * pageSize).get();

    return snapshot.docs
        .skip(page * pageSize)
        .take(pageSize)
        .map((d) => ProductDb.fromMap(_fixTimestamp(d.data())))
        .toList();
  }

  @override
  Future<void> updateProduct(Product product) async {
    await _products.doc(product.id).update({
      ...product.toMap(),
      "updatedAt": FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> updateRawMap(String id, Map<String, dynamic> map) async {
    await _products.doc(id).update({
      ...map,
      "updatedAt": FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deleteProduct(String id) async {
    final batch = FirebaseFirestore.instance.batch();

    batch.delete(_products.doc(id));

    final salesSnap = await FirebaseFirestore.instance
        .collection('sales')
        .where('productId', isEqualTo: id)
        .get();

    for (var doc in salesSnap.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
  }

  @override
  Future<List<Product>> lowStockProducts(
    int threshold, {
    int limit = 50,
  }) async {
    final snapshot = await _products
        .where('stockQuantity', isLessThanOrEqualTo: threshold)
        .orderBy('stockQuantity')
        .get();

    return snapshot.docs
        .map((d) => ProductDb.fromMap(_fixTimestamp(d.data())))
        .toList();
  }

  Map<String, dynamic> _fixTimestamp(Map<String, dynamic> data) {
    final createdAt = data['createdAt'];
    if (createdAt is Timestamp) {
      data['createdAt'] = createdAt.millisecondsSinceEpoch;
    }

    final updatedAt = data['updatedAt'];
    if (updatedAt is Timestamp) {
      data['updatedAt'] = updatedAt.millisecondsSinceEpoch;
    }

    return data;
  }
}
