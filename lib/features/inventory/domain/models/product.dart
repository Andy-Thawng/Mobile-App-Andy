class Product {
  final String id;
  final String name;
  final String? category;
  final double price;
  final int stockQuantity;
  final String? supplierId;
  final DateTime? createdAt; // ✅ now nullable

  const Product({
    required this.id,
    required this.name,
    this.category,
    required this.price,
    required this.stockQuantity,
    this.supplierId,
    this.createdAt, // ✅ no longer required
  });

  Product copyWith({
    String? id,
    String? name,
    String? category,
    double? price,
    int? stockQuantity,
    String? supplierId,
    DateTime? createdAt,
  }) =>
      Product(
        id: id ?? this.id,
        name: name ?? this.name,
        category: category ?? this.category,
        price: price ?? this.price,
        stockQuantity: stockQuantity ?? this.stockQuantity,
        supplierId: supplierId ?? this.supplierId,
        createdAt: createdAt ?? this.createdAt,
      );
}
