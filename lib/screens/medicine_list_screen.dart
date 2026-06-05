import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/medicine_provider.dart';
import '../models/medicine.dart';
import '../providers/order_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/medicine_card.dart';
import '../widgets/skeleton_card.dart';
import 'order_summary_screen.dart';
import 'product_detail_screen.dart';

class MedicineListScreen extends StatefulWidget {
  const MedicineListScreen({super.key});

  @override
  State<MedicineListScreen> createState() => _MedicineListScreenState();
}

class _MedicineListScreenState extends State<MedicineListScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    context.read<MedicineProvider>().load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<String> _categories(List<Medicine> medicines) {
    final cats = medicines.map((m) => m.category).toSet().toList()..sort();
    return ['All', ...cats];
  }

  List<Medicine> _filtered(List<Medicine> all) {
    var list = all.toList();
    if (_selectedCategory != 'All') {
      list = list.where((m) => m.category == _selectedCategory).toList();
    }
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      list = list
          .where((m) =>
              m.name.toLowerCase().contains(q) ||
              m.category.toLowerCase().contains(q))
          .toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OrderProvider>();
    final medProv = context.watch<MedicineProvider>();
    final categories = _categories(medProv.medicines);
    final filtered = _filtered(medProv.medicines);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _AppBar(
            storeName: provider.currentStoreName,
            cartCount: provider.currentOrderItemCount,
            totalUnits: provider.currentOrderTotalUnits,
            onCartTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const OrderSummaryScreen()),
            ),
          ),

          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w400),
              decoration: InputDecoration(
                hintText: 'Search medicines or category...',
                prefixIcon: const Icon(Icons.search_rounded,
                    size: 20, color: AppColors.textLight),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded,
                            size: 18, color: AppColors.textLight),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: AppColors.surface,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: AppColors.divider)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: AppColors.divider)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                        color: AppColors.primary, width: 2)),
              ),
            ),
          ),

          // Category chips
          if (!medProv.isLoading)
            SizedBox(
              height: 52,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final cat = categories[i];
                  final selected = cat == _selectedCategory;
                  final color = cat == 'All'
                      ? AppColors.primary
                      : AppTheme.getCategoryColor(cat);
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: selected ? color : AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: selected ? color : AppColors.divider,
                            width: 1.5),
                      ),
                      child: Text(cat,
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? Colors.white
                                  : AppColors.textMedium)),
                    ),
                  );
                },
              ),
            ),

          // Results count
          if (!medProv.isLoading)
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  Text(
                    '${filtered.length} medicine${filtered.length == 1 ? '' : 's'}',
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textLight),
                  ),
                  if (_query.isNotEmpty || _selectedCategory != 'All') ...[
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        _searchCtrl.clear();
                        setState(() {
                          _query = '';
                          _selectedCategory = 'All';
                        });
                      },
                      child: const Text('Clear filters',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary)),
                    ),
                  ],
                ],
              ),
            ),

          // List
          Expanded(
            child: medProv.isLoading
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Column(
                      children: List.generate(
                        6,
                        (_) => const Padding(
                          padding: EdgeInsets.only(bottom: 10),
                          child: SkeletonCard(height: 78),
                        ),
                      ),
                    ),
                  )
                : filtered.isEmpty
                    ? _EmptyState(
                        query: _query, category: _selectedCategory)
                    : ListView.builder(
                        padding: EdgeInsets.only(
                          left: 16,
                          right: 16,
                          bottom: provider.currentOrderItemCount > 0
                              ? 100
                              : 20,
                          top: 4,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (_, i) {
                          final med = filtered[i];
                          return Padding(
                            padding:
                                const EdgeInsets.only(bottom: 10),
                            child: MedicineCard(
                              medicine: med,
                              isInOrder: provider.isInOrder(med.id ?? 0),
                              quantityInOrder:
                                  provider.getQuantityInOrder(med.id ?? 0),
                              onTap: () {
                                HapticFeedback.selectionClick();
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ProductDetailScreen(
                                            medicine: med),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),

      floatingActionButton: provider.currentOrderItemCount > 0
          ? _CartBar(
              medicineCount: provider.currentOrderItemCount,
              unitCount: provider.currentOrderTotalUnits,
              total: provider.currentOrderTotal,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const OrderSummaryScreen()),
              ),
            )
          : null,
      floatingActionButtonLocation:
          FloatingActionButtonLocation.centerFloat,
    );
  }
}

// ── App bar ───────────────────────────────────────────────────────────────────

class _AppBar extends StatelessWidget {
  final String storeName;
  final int cartCount;
  final int totalUnits;
  final VoidCallback onCartTap;

  const _AppBar({
    required this.storeName,
    required this.cartCount,
    required this.totalUnits,
    required this.onCartTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.headerGradient),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 16),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: Colors.white, size: 20),
                onPressed: () => Navigator.of(context).pop(),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Select Medicines',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                    Text(storeName,
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.7)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onCartTap,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: cartCount > 0
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.shopping_cart_rounded,
                          size: 16,
                          color: cartCount > 0
                              ? AppColors.primary
                              : Colors.white),
                      const SizedBox(width: 5),
                      Text(
                        cartCount > 0
                            ? '$cartCount'
                            : '0',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: cartCount > 0
                                ? AppColors.primary
                                : Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Floating cart bar ─────────────────────────────────────────────────────────

class _CartBar extends StatelessWidget {
  final int medicineCount;
  final int unitCount;
  final double total;
  final VoidCallback onTap;

  const _CartBar({
    required this.medicineCount,
    required this.unitCount,
    required this.total,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 58,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppTheme.floatingShadow,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$medicineCount med${medicineCount == 1 ? '' : 's'}  ·  $unitCount unit${unitCount == 1 ? '' : 's'}',
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white),
                ),
              ),
              const Spacer(),
              const Text('Review Order',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white)),
              const SizedBox(width: 8),
              Text('Rs. ${total.toStringAsFixed(0)}',
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Colors.white)),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward_ios_rounded,
                  color: Colors.white, size: 13),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final String query;
  final String category;

  const _EmptyState({required this.query, required this.category});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
                color: AppColors.primarySurface, shape: BoxShape.circle),
            child: const Icon(Icons.search_off_rounded,
                size: 34, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          Text(
            query.isNotEmpty
                ? 'No results for "$query"'
                : 'No medicines found',
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark),
          ),
          const SizedBox(height: 6),
          const Text(
            'Try a different name or select another category',
            style: TextStyle(fontSize: 13, color: AppColors.textLight),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
