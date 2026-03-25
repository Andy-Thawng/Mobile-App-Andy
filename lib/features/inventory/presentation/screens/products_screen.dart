import 'package:assignment_pjt/features/inventory/data/supplier_repository_impl.dart';
import 'package:assignment_pjt/features/inventory/domain/models/supplier.dart';
import 'package:assignment_pjt/features/inventory/domain/repositories/i_product_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../inventory/data/product_repository_impl.dart';
import '../../../inventory/domain/models/product.dart';
import 'product_form_screen.dart';

final repoProvider =
    Provider<IProductRepository>((ref) => ProductRepositoryImpl());

final _supplierRepoProvider = Provider((ref) => SupplierRepositoryImpl());

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  final _searchCtrl = TextEditingController();

  List<Supplier> _suppliers = [];
  bool _loadingSuppliers = true;

  @override
  void initState() {
    super.initState();
    _loadSuppliers();
  }

  Future<void> _loadSuppliers() async {
    final repo = ref.read(_supplierRepoProvider);
    final list = await repo.getAllSuppliers(page: 0, pageSize: 200);

    setState(() {
      _suppliers = list;
      _loadingSuppliers = false;
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(repoProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: _SearchField(
              controller: _searchCtrl,
              onSearchChanged: () => setState(() {}),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(builder: (_) => const ProductFormScreen()),
          );
        },
        icon: const FaIcon(FontAwesomeIcons.plus, color: Colors.white),
        label: const Text('Create'),
      ),
      body: StreamBuilder<List<Product>>(
        stream: repo.watchAllProducts(search: _searchCtrl.text.trim()),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = snapshot.data!;
          if (items.isEmpty) {
            return const Center(child: Text('No products found.'));
          }

          return RefreshIndicator(
            onRefresh: () async => setState(() {}),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final p = items[i];
                return _AnimatedProductCard(
                  key: ValueKey(p.id),
                  color: i.isEven ? cs.secondaryContainer : cs.primaryContainer,
                  product: p,
                  suppliers: _suppliers,
                  onTap: () async {
                    await Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute(
                        builder: (_) => ProductFormScreen(product: p),
                      ),
                    );
                  },
                  onDelete: () async {
                    await repo.deleteProduct(p.id);
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSearchChanged;

  const _SearchField({
    required this.controller,
    required this.onSearchChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return TextField(
      controller: controller,
      onChanged: (_) => onSearchChanged(),
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search by name…',
        prefixIcon: const Padding(
          padding: EdgeInsets.only(left: 14, right: 10, top: 12, bottom: 12),
          child: FaIcon(
            FontAwesomeIcons.magnifyingGlass,
            color: Colors.blueAccent,
            size: 18,
          ),
        ),
        filled: true,
        fillColor: cs.surfaceVariant.withOpacity(.45),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        suffixIcon: IconButton(
          tooltip: 'Clear',
          icon: const FaIcon(
            FontAwesomeIcons.xmark,
            color: Colors.blueAccent,
          ),
          onPressed: () {
            controller.clear();
            onSearchChanged();
          },
        ),
      ),
    );
  }
}

class _AnimatedProductCard extends StatefulWidget {
  final Product product;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final List<Supplier> suppliers;

  const _AnimatedProductCard({
    super.key,
    required this.product,
    required this.color,
    required this.onTap,
    required this.onDelete,
    required this.suppliers,
  });

  @override
  State<_AnimatedProductCard> createState() => _AnimatedProductCardState();
}

class _AnimatedProductCardState extends State<_AnimatedProductCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final p = widget.product;

    // Safe supplier lookup
    Supplier? supplier;
    if (p.supplierId != null) {
      supplier = widget.suppliers.firstWhere(
        (s) => s.id == p.supplierId,
        orElse: () => Supplier(id: '', name: 'Unknown'),
      );
    }

    final double price = (p.price).toDouble();
    final int stock = p.stockQuantity;

    return InkWell(
      onTap: widget.onTap,
      onHover: (h) => setState(() => _hover = h),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: widget.color.withOpacity(_hover ? 0.92 : 1),
          borderRadius: BorderRadius.circular(20),
          boxShadow: _hover
              ? [
                  BoxShadow(
                    color: cs.shadow.withOpacity(.18),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  )
                ]
              : [
                  BoxShadow(
                    color: cs.shadow.withOpacity(.08),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  )
                ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          p.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                      IconButton(
                        tooltip: 'View Supplier',
                        icon: const FaIcon(FontAwesomeIcons.circleInfo,
                            size: 16, color: Colors.blueAccent),
                        onPressed: () {
                          _showSupplierDialog(
                            context,
                            supplier?.name ?? "Unknown",
                            supplier?.contactInfo ?? "N/A",
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // 🔥 FIXED: WRAPS CHIPS TO PREVENT OVERFLOW
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      Chip(
                        avatar: const FaIcon(FontAwesomeIcons.tags,
                            size: 14, color: Colors.blueAccent),
                        label: Text(p.category ?? ''),
                        visualDensity: VisualDensity.compact,
                      ),
                      Chip(
                        avatar: const FaIcon(FontAwesomeIcons.dollarSign,
                            size: 14, color: Colors.blueAccent),
                        label: Text("\$${price.toStringAsFixed(2)}"),
                        visualDensity: VisualDensity.compact,
                      ),
                      Chip(
                        backgroundColor: stock <= 5
                            ? Colors.red.withOpacity(.20)
                            : Colors.green.withOpacity(.20),
                        label: Text("Stock: $stock"),
                        labelStyle: TextStyle(
                          color: stock <= 5 ? Colors.red : Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            IconButton(
              tooltip: 'Delete',
              onPressed: widget.onDelete,
              icon: const FaIcon(FontAwesomeIcons.trashCan,
                  color: Colors.blueAccent),
            ),
          ],
        ),
      ),
    );
  }

  void _showSupplierDialog(
    BuildContext context,
    String name,
    String contact,
  ) {
    final cs = Theme.of(context).colorScheme;

    showDialog(
      context: Navigator.of(context, rootNavigator: true).context,
      builder: (_) => AlertDialog(
        backgroundColor: cs.surfaceVariant.withOpacity(.95),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            FaIcon(FontAwesomeIcons.truck, color: Colors.blueAccent, size: 20),
            SizedBox(width: 8),
            Text('Supplier Details'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Name: $name',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Contact: $contact'),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop();
            },
            icon: const FaIcon(FontAwesomeIcons.circleCheck,
                size: 14, color: Colors.blueAccent),
            label: const Text('OK', style: TextStyle(color: Colors.blueAccent)),
          ),
        ],
      ),
    );
  }
}
