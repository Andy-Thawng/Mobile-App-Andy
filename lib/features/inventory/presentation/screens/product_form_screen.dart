import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../inventory/data/product_repository_impl.dart';
import '../../../inventory/data/supplier_repository_impl.dart';
import '../../../inventory/domain/models/product.dart';
import '../../../inventory/domain/models/supplier.dart';

final _productRepoProvider = Provider((ref) => ProductRepositoryImpl());
final _supplierRepoProvider = Provider((ref) => SupplierRepositoryImpl());

const _uuid = Uuid();

class ProductFormScreen extends ConsumerStatefulWidget {
  final Product? product;
  const ProductFormScreen({super.key, this.product});

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  final _name = TextEditingController();
  final _category = TextEditingController();
  final _price = TextEditingController();
  final _stock = TextEditingController();

  List<Supplier> _suppliers = [];
  Supplier? _selectedSupplier;

  bool _loadingSuppliers = true;

  @override
  void initState() {
    super.initState();
    _loadSuppliers();

    final p = widget.product;
    if (p != null) {
      _name.text = p.name;
      _category.text = p.category ?? '';
      _price.text = p.price.toString();
      _stock.text = p.stockQuantity.toString();
    }
  }

  Future<void> _loadSuppliers() async {
    final list = await ref
        .read(_supplierRepoProvider)
        .getAllSuppliers(page: 0, pageSize: 100);

    setState(() {
      _suppliers = list;
      _loadingSuppliers = false;
    });

    // auto-select supplier when editing
    if (widget.product?.supplierId != null) {
      final match = list.firstWhere(
        (s) => s.id == widget.product!.supplierId,
        orElse: () =>
            list.isNotEmpty ? list.first : Supplier(id: '', name: 'Unknown'),
      );
      _selectedSupplier = match;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _category.dispose();
    _price.dispose();
    _stock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const FaIcon(FontAwesomeIcons.arrowLeft,
              color: Colors.blueAccent),
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
        ),
        title: Text(isEdit ? "Edit Product" : "New Product"),
        actions: [
          IconButton(
            onPressed: _onSubmit,
            icon: const FaIcon(FontAwesomeIcons.floppyDisk,
                color: Colors.blueAccent),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _HeaderCard(
            icon: FontAwesomeIcons.box,
            title: isEdit ? "Update product details" : "Create a new product",
            subtitle: "Keep your inventory accurate.",
          ),
          const SizedBox(height: 16),
          _LabeledField(
            icon: FontAwesomeIcons.idBadge,
            label: 'Name',
            child: TextField(
              controller: _name,
              keyboardType: TextInputType.name,
              inputFormatters: [
                // ❌ Don’t allow digits in the name
                FilteringTextInputFormatter.deny(RegExp(r'[0-9]')),
              ],
              decoration: const InputDecoration(hintText: "e.g. Coke 1L"),
            ),
          ),
          const SizedBox(height: 12),
          _LabeledField(
            icon: FontAwesomeIcons.layerGroup,
            label: 'Category',
            child: TextField(
              controller: _category,
              keyboardType: TextInputType.text,
              inputFormatters: [
                // ❌ Don’t allow digits in the category
                FilteringTextInputFormatter.deny(RegExp(r'[0-9]')),
              ],
              decoration: const InputDecoration(hintText: "e.g. Drinks"),
            ),
          ),
          const SizedBox(height: 12),
          _LabeledField(
            icon: FontAwesomeIcons.truck,
            label: "Supplier",
            child: _loadingSuppliers
                ? const Text("Loading suppliers...")
                : _suppliers.isEmpty
                    ? const Text("No suppliers available")
                    : DropdownButtonFormField<Supplier>(
                        value: _selectedSupplier,
                        items: _suppliers.map((s) {
                          return DropdownMenuItem(
                            value: s,
                            child: Text(s.name),
                          );
                        }).toList(),
                        onChanged: (s) => setState(() => _selectedSupplier = s),
                        decoration: const InputDecoration(
                          hintText: "Select supplier",
                          border: OutlineInputBorder(),
                        ),
                        icon: const FaIcon(FontAwesomeIcons.chevronDown,
                            color: Colors.blueAccent),
                      ),
          ),
          const SizedBox(height: 12),
          _LabeledField(
            icon: FontAwesomeIcons.dollarSign,
            label: 'Price',
            child: TextField(
              controller: _price,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))
              ],
              decoration: const InputDecoration(hintText: 'e.g. 2.50'),
            ),
          ),
          const SizedBox(height: 12),
          _LabeledField(
            icon: FontAwesomeIcons.boxesStacked,
            label: 'Stock Quantity',
            child: TextField(
              controller: _stock,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(hintText: 'e.g. 50'),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _onSubmit,
            icon:
                const FaIcon(FontAwesomeIcons.circleCheck, color: Colors.white),
            label: Text(isEdit ? "Save Changes" : "Create Product"),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
            icon: const FaIcon(FontAwesomeIcons.arrowLeft,
                color: Colors.blueAccent),
            label: const Text("Cancel"),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Future<void> _onSubmit() async {
    print("SUBMIT STARTED");

    final name = _name.text.trim();
    final category = _category.text.trim();
    final price = double.tryParse(_price.text.trim());
    final stock = int.tryParse(_stock.text.trim());

    if (name.isEmpty) return _toast("Please enter a product name.");
    if (price == null) return _toast("Price must be a number.");
    if (stock == null) return _toast("Stock must be whole number.");

    final repo = ref.read(_productRepoProvider);

    final id = widget.product?.id ?? _uuid.v4();

    final now = FieldValue.serverTimestamp();

    final map = {
      "id": id,
      "name": name,
      "category": category.isEmpty ? null : category,
      "price": price,
      "stockQuantity": stock,
      "supplierId": _selectedSupplier?.id,
      "updatedAt": now,
      "createdAt": widget.product?.createdAt ?? now,
    };

    try {
      if (widget.product == null) {
        // FIXED: only pass map
        await repo.addRawMap(map);
        _toast("Product created!");
      } else {
        await repo.updateRawMap(id, map);
        _toast("Product updated!");
      }
      print("SUBMIT SUCCESS, popping now...");

      if (mounted) Navigator.of(context, rootNavigator: true).pop();
    } catch (e) {
      _toast("Error: $e");
      print("ERROR ON SUBMIT: $e");
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}

class _HeaderCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _HeaderCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [cs.primaryContainer, cs.secondaryContainer],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: cs.onPrimaryContainer.withOpacity(.1),
            child: FaIcon(icon, color: Colors.blueAccent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(subtitle),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget child;

  const _LabeledField({
    required this.icon,
    required this.label,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surfaceVariant.withOpacity(.3),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          FaIcon(icon, color: Colors.blueAccent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                      color: cs.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    )),
                child,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
