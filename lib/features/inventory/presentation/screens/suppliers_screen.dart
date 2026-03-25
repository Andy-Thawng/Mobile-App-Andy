import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../inventory/data/supplier_repository_impl.dart';
import '../../../inventory/domain/models/supplier.dart';
import 'supplier_form_screen.dart';

final _repoProvider = Provider((ref) => SupplierRepositoryImpl());

// -----------------------------
// Real-time Riverpod Stream Provider
// -----------------------------
final suppliersStreamProvider = StreamProvider.autoDispose<List<Supplier>>((ref) {
  final repo = ref.read(_repoProvider);
  return repo.watchAllSuppliers(); // 🔥 Firestore stream
});

class SuppliersScreen extends ConsumerWidget {
  const SuppliersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;

    final suppliersAsync = ref.watch(suppliersStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Suppliers'),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SupplierFormScreen()),
          );
        },
        icon: const FaIcon(
          FontAwesomeIcons.truckFast,
          color: Colors.white,
        ),
        label: const Text('Add Supplier'),
      ),

      body: suppliersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),

        error: (err, _) => Center(child: Text('Error: $err')),

        data: (suppliers) {
          if (suppliers.isEmpty) {
            return const Center(
              child: Text('No suppliers found.'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemCount: suppliers.length,
            itemBuilder: (context, i) {
              final s = suppliers[i];
              return ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                tileColor: i.isEven
                    ? cs.secondaryContainer
                    : cs.primaryContainer,
                leading: CircleAvatar(
                  backgroundColor:
                      cs.onPrimaryContainer.withOpacity(.08),
                  child: const FaIcon(
                    FontAwesomeIcons.truckField,
                    color: Colors.blueAccent,
                  ),
                ),
                title: Text(
                  s.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(s.contactInfo ?? 'No contact info'),
                trailing: IconButton(
                  icon: const FaIcon(
                    FontAwesomeIcons.trashCan,
                    color: Colors.blueAccent,
                  ),
                  onPressed: () async {
                    await ref.read(_repoProvider).deleteSupplier(s.id);
                  },
                ),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SupplierFormScreen(supplier: s),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
