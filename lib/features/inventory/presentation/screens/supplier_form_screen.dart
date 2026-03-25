import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../inventory/data/supplier_repository_impl.dart';
import '../../../inventory/domain/models/supplier.dart';

final _repoProvider = Provider((ref) => SupplierRepositoryImpl());
const _uuid = Uuid();

class SupplierFormScreen extends ConsumerStatefulWidget {
  final Supplier? supplier;
  const SupplierFormScreen({super.key, this.supplier});

  @override
  ConsumerState<SupplierFormScreen> createState() => _SupplierFormScreenState();
}

class _SupplierFormScreenState extends ConsumerState<SupplierFormScreen> {
  final _nameCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final s = widget.supplier;
    if (s != null) {
      _nameCtrl.text = s.name;
      _contactCtrl.text = s.contactInfo ?? '';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _contactCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.supplier != null;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const FaIcon(FontAwesomeIcons.arrowLeft,
              color: Colors.blueAccent),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(isEdit ? 'Edit Supplier' : 'New Supplier'),
        actions: [
          IconButton(
            onPressed: _onSubmit,
            icon: const FaIcon(
              FontAwesomeIcons.floppyDisk,
              color: Colors.blueAccent,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Header(
            icon: FontAwesomeIcons.truckFast,
            title: isEdit ? 'Update Supplier' : 'Create a Supplier',
            subtitle: 'Keep vendor contacts up-to-date.',
          ),
          const SizedBox(height: 16),
          _Field(
            label: 'Supplier Name',
            icon: FontAwesomeIcons.userTie,
            child: TextField(
              controller: _nameCtrl,
              inputFormatters: [
                // ❌ Deny digits in name
                FilteringTextInputFormatter.deny(RegExp(r'[0-9]')),
              ],
              decoration: const InputDecoration(
                hintText: "e.g. John Supplies",
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _Field(
            label: 'Contact Info',
            icon: FontAwesomeIcons.phone,
            child: TextField(
              controller: _contactCtrl,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                // ✅ Only digits allowed
                FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
              ],
              decoration: const InputDecoration(
                hintText: "e.g. 09123456789",
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _onSubmit,
            icon: const FaIcon(
              FontAwesomeIcons.circleCheck,
              color: Colors.white,
            ),
            label: Text(isEdit ? 'Save Changes' : 'Create Supplier'),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const FaIcon(
              FontAwesomeIcons.arrowLeft,
              color: Colors.blueAccent,
            ),
            label: const Text('Cancel'),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'Tip: Add email/phone in contact info.',
              style: TextStyle(color: cs.outline),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onSubmit() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      _toast('Please enter supplier name.');
      return;
    }
    final supplier = Supplier(
      id: widget.supplier?.id ?? _uuid.v4(),
      name: name,
      contactInfo:
          _contactCtrl.text.trim().isEmpty ? null : _contactCtrl.text.trim(),
    );

    try {
      final repo = ref.read(_repoProvider);
      if (widget.supplier != null) {
        await repo.updateSupplier(supplier);
        _toast('Supplier updated!');
      } else {
        await repo.addSupplier(supplier);
        _toast('Supplier created!');
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      _toast('Error: $e');
    }
  }

  void _toast(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
}

class _Header extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _Header({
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
            colors: [cs.secondaryContainer, cs.primaryContainer]),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: cs.onPrimaryContainer.withOpacity(.08),
            child: FaIcon(
              icon,
              color: Colors.blueAccent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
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

class _Field extends StatelessWidget {
  final String label;
  final IconData icon;
  final Widget child;

  const _Field({
    required this.label,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surfaceVariant.withOpacity(.35),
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
                Text(
                  label,
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(color: cs.onSurfaceVariant),
                ),
                child,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
