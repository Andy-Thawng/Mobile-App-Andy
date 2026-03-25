import 'package:assignment_pjt/features/inventory/domain/repositories/i_product_repository.dart';
import 'package:assignment_pjt/features/inventory/domain/repositories/i_sale_repository.dart';
import 'package:assignment_pjt/features/inventory/presentation/screens/top_selling_bar_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../data/product_repository_impl.dart';
import '../../data/sale_repository_impl.dart';
import '../../domain/services/inventory_service.dart';
// import '../providers/report_providers.dart';

final productRepoProvider = Provider<IProductRepository>((_) => ProductRepositoryImpl());
final saleRepoProvider = Provider<ISaleRepository>((_) => SaleRepositoryImpl());

final inventoryServiceProvider = Provider(
  (ref) => InventoryService(
    productRepo: ref.read(productRepoProvider),
    saleRepo: ref.read(saleRepoProvider),
  ),
);

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  List<MapEntry<String, int>> _top = [];
  int _threshold = 5;
  List<Map<String, dynamic>> _low = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);

    final svc = ref.read(inventoryServiceProvider);

    // get data
    final top = await svc.topSellingProducts(limit: 10);
    final lowList = await svc.lowStockProducts(_threshold);

    // load product names once
    final allProducts = await ref.read(productRepoProvider).getAllProducts();
    final productMap = {for (var p in allProducts) p.id: p.name};

    if (!mounted) return;

    setState(() {
      // map productId -> readable name
      _top = top.entries
          .where(
              (e) => productMap.containsKey(e.key)) // ⬅ hide deleted products
          .map((e) => MapEntry(productMap[e.key]!, e.value))
          .toList();

      // prepare low stock list
      _low = lowList
          .map((p) => {
                'id': p.id,
                'name': p.name,
                'stock': p.stockQuantity,
              })
          .toList();

      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        actions: [
          IconButton(
            icon: const FaIcon(FontAwesomeIcons.rotateRight,
                color: Colors.blueAccent),
            onPressed: _load,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  _SectionHeader(
                    icon: FontAwesomeIcons.chartColumn,
                    title: 'Top Selling Products',
                    subtitle: 'Highest total quantity sold',
                    gradientA: cs.primaryContainer,
                    gradientB: cs.secondaryContainer,
                  ),
                  const SizedBox(height: 10),

                  // 🔥 Added Bar Chart Here
                  TopSellingBarChart(data: _top),
                  const SizedBox(height: 20),

                  _top.isEmpty
                      ? const _EmptyCard(message: 'No sales yet.')
                      : Column(
                          children: _top.asMap().entries.map((entry) {
                            final rank = entry.key + 1;
                            final e = entry.value;

                            return _MetricCard(
                              color: rank == 1
                                  ? Colors.blue.shade200
                                  : rank == 2
                                      ? Colors.blue.shade100
                                      : Colors.blue.shade50,
                              leading: CircleAvatar(
                                backgroundColor: Colors.black.withOpacity(.06),
                                child: Text('$rank'),
                              ),
                              title: e.key,
                              subtitle: 'Total sold: ${e.value}',
                              trailingIcon: FontAwesomeIcons.arrowTrendUp,
                            );
                          }).toList(),
                        ),

                  const SizedBox(height: 20),

                  Row(
                    children: [
                      const FaIcon(FontAwesomeIcons.triangleExclamation,
                          color: Colors.blueAccent),
                      const SizedBox(width: 8),
                      Text(
                        'Low Stock Threshold',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const Spacer(),
                      DropdownButton<int>(
                        value: _threshold,
                        icon: const FaIcon(FontAwesomeIcons.chevronDown,
                            color: Colors.blueAccent, size: 14),
                        items: const [3, 5, 10, 20]
                            .map((v) =>
                                DropdownMenuItem(value: v, child: Text('$v')))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            setState(() => _threshold = v);
                            _load();
                          }
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  _SectionHeader(
                    icon: FontAwesomeIcons.boxOpen,
                    title: 'Low Stock Alerts',
                    subtitle: 'Items at or below $_threshold',
                    gradientA: cs.tertiaryContainer,
                    gradientB: cs.secondaryContainer,
                  ),
                  const SizedBox(height: 10),

                  _low.isEmpty
                      ? const _EmptyCard(message: 'No low stock items 🎉')
                      : Column(
                          children: _low
                              .map(
                                (p) => _MetricCard(
                                  color: Colors.red.withOpacity(.12),
                                  leading: const FaIcon(
                                      FontAwesomeIcons.boxOpen,
                                      color: Colors.blueAccent),
                                  title: p['name'],
                                  subtitle: 'Stock: ${p['stock']}',
                                  trailingIcon: FontAwesomeIcons.exclamation,
                                ),
                              )
                              .toList(),
                        ),
                ],
              ),
            ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color gradientA;
  final Color gradientB;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradientA,
    required this.gradientB,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [gradientA, gradientB]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.white.withOpacity(.15),
            child: FaIcon(icon, color: Colors.blueAccent, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(subtitle),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final Color color;
  final Widget leading;
  final String title;
  final String subtitle;
  final IconData trailingIcon;

  const _MetricCard({
    required this.color,
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.trailingIcon,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withOpacity(.06),
            blurRadius: 6,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(subtitle),
              ],
            ),
          ),
          FaIcon(trailingIcon, color: Colors.blueAccent),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final String message;

  const _EmptyCard({required this.message});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surfaceVariant.withOpacity(.45),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const FaIcon(FontAwesomeIcons.circleInfo, color: Colors.blueAccent),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
    );
  }
}
