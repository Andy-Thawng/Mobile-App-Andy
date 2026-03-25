import 'package:cloud_firestore/cloud_firestore.dart';
import '../../inventory/domain/models/product.dart';
import '../../inventory/domain/models/sale.dart';
import '../../inventory/domain/models/supplier.dart';

extension ProductDb on Product {
  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'category': category,
        'price': price,
        'stockQuantity': stockQuantity,
        'supplierId': supplierId,
        // ✅ only write createdAt if we actually have it
        if (createdAt != null) 'createdAt': createdAt!.millisecondsSinceEpoch,
      };

  static Product fromMap(Map<String, dynamic> m) {
    DateTime? createdAt;

    final raw = m['createdAt'];
    if (raw is int) {
      createdAt = DateTime.fromMillisecondsSinceEpoch(raw);
    } else if (raw is Timestamp) {
      createdAt = raw.toDate();
    }

    return Product(
      id: m['id'],
      name: m['name'],
      category: m['category'],
      price: (m['price'] as num).toDouble(),
      stockQuantity: m['stockQuantity'],
      supplierId: m['supplierId'],
      createdAt: createdAt,
    );
  }
}

extension SupplierDb on Supplier {
  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'contactInfo': contactInfo,
      };

  static Supplier fromMap(Map<String, dynamic> m) => Supplier(
        id: m['id'] as String,
        name: m['name'] as String,
        contactInfo: m['contactInfo'] as String?,
      );
}

extension SaleDb on Sale {
  Map<String, dynamic> toMap() => {
        'id': id,
        'productId': productId,
        'quantity': quantity,
        'date': date.millisecondsSinceEpoch,
      };

  static Sale fromMap(Map<String, dynamic> m) {
    final raw = m['date'];

    DateTime date;
    if (raw is int) {
      date = DateTime.fromMillisecondsSinceEpoch(raw);
    } else if (raw is Timestamp) {
      date = raw.toDate();
    } else {
      date = DateTime.now();
    }

    return Sale(
      id: m['id'],
      productId: m['productId'],
      quantity: m['quantity'],
      date: date,
    );
  }
}
