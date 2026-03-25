import 'package:assignment_pjt/features/inventory/domain/repositories/i_product_repository.dart';
import 'package:assignment_pjt/features/inventory/domain/repositories/i_sale_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../inventory/data/product_repository_impl.dart';
import '../../../inventory/data/sale_repository_impl.dart';
import '../../domain/services/inventory_service.dart';
import '../../domain/models/product.dart';

final productRepoProvider = Provider<IProductRepository>((_) => ProductRepositoryImpl());
final saleRepoProvider = Provider<ISaleRepository>((_) => SaleRepositoryImpl());
final inventoryServiceProvider = Provider((ref) => InventoryService(
      productRepo: ref.read(productRepoProvider),
      saleRepo: ref.read(saleRepoProvider),
    ));

class SalesScreen extends ConsumerStatefulWidget {
  const SalesScreen({super.key});

  @override
  ConsumerState<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends ConsumerState<SalesScreen> {
  List<Product> _products = [];
  String? _selectedId; // <-- use product ID instead of full Product
  final _qtyCtrl = TextEditingController(text: '1');
  String? _message;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    final list = await ref
        .read(productRepoProvider)
        .getAllProducts(page: 0, pageSize: 200);
    setState(() => _products = list);
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Record Sale'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SaleCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Product',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedId,
                  icon: const FaIcon(
                    FontAwesomeIcons.chevronDown,
                    color: Colors.blueAccent,
                    size: 16,
                  ),
                  items: _products
                      .map(
                        (p) => DropdownMenuItem(
                          value: p.id,
                          child: Text(
                            '${p.name}  •  Stock ${p.stockQuantity}',
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _selectedId = v),
                  decoration: const InputDecoration(
                    prefixIcon: FaIcon(
                      FontAwesomeIcons.boxOpen,
                      color: Colors.blueAccent,
                    ),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Quantity',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    prefixIcon: FaIcon(
                      FontAwesomeIcons.hashtag,
                      color: Colors.blueAccent,
                    ),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _submitSale,
                  icon: const FaIcon(
                    FontAwesomeIcons.cashRegister,
                    color: Colors.blueAccent,
                  ),
                  label: const Text('Submit Sale'),
                ),
                if (_message != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      _message!,
                      style: TextStyle(
                        color: _message!.startsWith('Error')
                            ? Colors.red
                            : Colors.green,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              'Sales autosave and update product stock.',
              style: TextStyle(color: cs.outline),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitSale() async {
    setState(() => _message = null);

    if (_selectedId == null) {
      setState(() => _message = 'Error: Please choose a product.');
      return;
    }

    final qty = int.tryParse(_qtyCtrl.text) ?? 1;

    try {
      await ref
          .read(inventoryServiceProvider)
          .sellProduct(productId: _selectedId!, qty: qty);

      await _loadProducts();

      setState(() {
        _message = 'Sale recorded and stock updated.';
        _selectedId = null;
        _qtyCtrl.text = '1';
      });
    } catch (e) {
      setState(() => _message = 'Error: $e');
    }
  }
}

class _SaleCard extends StatelessWidget {
  final Widget child;
  const _SaleCard({required this.child});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withOpacity(.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: child,
    );
  }
}
