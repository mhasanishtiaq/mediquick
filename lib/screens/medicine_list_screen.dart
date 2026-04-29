// lib/screens/medicine_list_screen.dart
// Displays the full medicine catalogue with real-time search & filtering

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/medicines_data.dart';
import '../models/medicine.dart';
import '../providers/order_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/medicine_card.dart';
import 'product_detail_screen.dart';
import 'order_summary_screen.dart';

class MedicineListScreen extends StatefulWidget {
  const MedicineListScreen({super.key});

  @override
  State<MedicineListScreen> createState() => _MedicineListScreenState();
}

class _MedicineListScreenState extends State<MedicineListScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Medicine> get _filteredMedicines {
    if (_searchQuery.isEmpty) return kMedicineList;
    final q = _searchQuery.toLowerCase();
    return kMedicineList.where((m) {
      return m.name.toLowerCase().contains(q) ||
          m.category.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OrderProvider>();
    final filtered = _filteredMedicines;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select Medicines'),
            Text(
              provider.currentStoreName,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          // Cart badge button
          GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const OrderSummaryScreen()),
            ),
            child: Container(
              margin: const EdgeInsets.only(right: AppTheme.spacingMD),
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: provider.currentOrderItemCount > 0
                    ? AppTheme.primary
                    : AppTheme.divider,
                borderRadius:
                    BorderRadius.circular(AppTheme.radiusCircle),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.shopping_cart_rounded,
                    size: 16,
                    color: provider.currentOrderItemCount > 0
                        ? Colors.white
                        : AppTheme.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${provider.currentOrderItemCount}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: provider.currentOrderItemCount > 0
                          ? Colors.white
                          : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Search Bar ──────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.spacingMD,
              AppTheme.spacingMD,
              AppTheme.spacingMD,
              AppTheme.spacingXS,
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Search medicines or category...',
                prefixIcon: const Icon(Icons.search_rounded,
                    color: AppTheme.textSecondary, size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded,
                            size: 18, color: AppTheme.textSecondary),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
            ),
          ),

          // ── Results count ───────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingMD,
              vertical: AppTheme.spacingXS,
            ),
            child: Row(
              children: [
                Text(
                  '${filtered.length} medicines',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // ── Medicine List ───────────────────────────────────────────────
          Expanded(
            child: filtered.isEmpty
                ? _EmptySearch(query: _searchQuery)
                : ListView.builder(
                    padding: const EdgeInsets.only(
                        bottom: 100, top: AppTheme.spacingXS),
                    itemCount: filtered.length,
                    itemBuilder: (ctx, i) {
                      final medicine = filtered[i];
                      return MedicineCard(
                        medicine: medicine,
                        isInOrder: provider.isInOrder(medicine.id),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                ProductDetailScreen(medicine: medicine),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),

      // ── Floating Order Summary Button ─────────────────────────────────
      floatingActionButton: provider.currentOrderItemCount > 0
          ? Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: AppTheme.spacingMD),
              child: GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => const OrderSummaryScreen()),
                ),
                child: Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius:
                        BorderRadius.circular(AppTheme.radiusMD),
                    boxShadow: AppTheme.buttonShadow,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.spacingMD),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.shopping_cart_rounded,
                                color: Colors.white, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              '${provider.currentOrderItemCount} items',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              'Rs. ${provider.currentOrderTotal.toStringAsFixed(0)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_ios_rounded,
                                color: Colors.white, size: 14),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

// Empty search state
class _EmptySearch extends StatelessWidget {
  final String query;
  const _EmptySearch({required this.query});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search_off_rounded,
              size: 56, color: AppTheme.textHint),
          const SizedBox(height: AppTheme.spacingMD),
          Text(
            'No results for "$query"',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: AppTheme.spacingXS),
          const Text(
            'Try a different name or category',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
