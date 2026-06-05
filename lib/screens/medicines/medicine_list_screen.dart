import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../models/medicine.dart';
import '../../providers/medicine_provider.dart';
import '../../providers/order_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/skeleton_card.dart';
import '../order_summary_screen.dart';
import 'medicine_form_screen.dart';

class MedicineListScreen extends StatefulWidget {
  final bool isOrderMode;
  const MedicineListScreen({super.key, this.isOrderMode = false});

  @override
  State<MedicineListScreen> createState() => _MedicineListScreenState();
}

class _MedicineListScreenState extends State<MedicineListScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedCategory = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MedicineProvider>().load(refresh: true);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearch(String q) =>
      context.read<MedicineProvider>().setSearch(q);

  void _onCategory(String cat) {
    setState(() => _selectedCategory = cat);
    context.read<MedicineProvider>().setCategory(cat);
  }

  Future<void> _deleteMedicine(Medicine m) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Medicine'),
        content: Text('Delete "${m.name}"? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      final ok = await context.read<MedicineProvider>().deleteMedicine(m.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(ok ? '${m.name} deleted' : 'Failed to delete'),
          backgroundColor: ok ? AppColors.success : AppColors.error,
          behavior: SnackBarBehavior.floating,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<MedicineProvider>();
    final orderProv = context.watch<OrderProvider>();
    final meds = prov.medicines;
    final cats = ['', ...prov.categories];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (ctx, inner) => [
          SliverAppBar(
            expandedHeight: widget.isOrderMode ? 120 : 160,
            floating: true,
            snap: true,
            pinned: true,
            automaticallyImplyLeading: false,
            backgroundColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: AppTheme.headerGradient),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (widget.isOrderMode)
                              IconButton(
                                onPressed: () => Navigator.pop(context),
                                icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 20),
                              ),
                            const Text('Medicines',
                                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white)),
                            const Spacer(),
                            if (!widget.isOrderMode)
                              _AddButton(onTap: () async {
                                await Navigator.push(context,
                                    MaterialPageRoute(builder: (_) => const MedicineFormScreen()));
                              }),
                          ],
                        ),
                        if (!widget.isOrderMode) ...[
                          const SizedBox(height: 4),
                          Text('${meds.length} products',
                              style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13)),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(56),
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: _onSearch,
                  decoration: InputDecoration(
                    hintText: 'Search medicines…',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () { _searchCtrl.clear(); _onSearch(''); },
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.background,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
              ),
            ),
          ),
        ],
        body: Column(
          children: [
            // Category chips
            SizedBox(
              height: 52,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                itemCount: cats.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final cat = cats[i];
                  final selected = cat == _selectedCategory;
                  return GestureDetector(
                    onTap: () => _onCategory(cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: selected ? AppColors.primary : AppColors.divider),
                      ),
                      child: Text(
                        cat.isEmpty ? 'All' : cat,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : AppColors.textMedium,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            // List
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => prov.load(refresh: true),
                color: AppColors.primary,
                child: prov.isLoading && meds.isEmpty
                    ? _LoadingSkeleton()
                    : prov.error.isNotEmpty
                        ? _ErrorState(message: prov.error, onRetry: () => prov.load(refresh: true))
                        : meds.isEmpty
                            ? _EmptyState(isOrderMode: widget.isOrderMode)
                            : ListView.separated(
                                padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                                itemCount: meds.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 8),
                                itemBuilder: (ctx, i) => _MedicineCard(
                                  medicine: meds[i],
                                  isOrderMode: widget.isOrderMode,
                                  qtyInOrder: orderProv.getQuantityInOrder(meds[i].id ?? 0),
                                  onEdit: () => Navigator.push(ctx,
                                      MaterialPageRoute(builder: (_) => MedicineFormScreen(medicine: meds[i]))),
                                  onDelete: () => _deleteMedicine(meds[i]),
                                  onAdd: (qty) => orderProv.addToOrder(meds[i], qty),
                                ).animate().fadeIn(delay: Duration(milliseconds: i * 30)),
                              ),
              ),
            ),
          ],
        ),
      ),
      // Order mode FAB showing cart summary
      floatingActionButton: widget.isOrderMode && orderProv.currentOrderItemCount > 0
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const OrderSummaryScreen())),
              backgroundColor: AppColors.primary,
              icon: const Icon(Icons.shopping_cart_rounded, color: Colors.white),
              label: Text(
                '${orderProv.currentOrderItemCount} items · Rs. ${orderProv.currentOrderTotal.toStringAsFixed(0)}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
              ),
            )
          : null,
    );
  }
}

// ── Medicine Card ─────────────────────────────────────────────────────────────

class _MedicineCard extends StatefulWidget {
  final Medicine medicine;
  final bool isOrderMode;
  final int qtyInOrder;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<int> onAdd;

  const _MedicineCard({
    required this.medicine,
    required this.isOrderMode,
    required this.qtyInOrder,
    required this.onEdit,
    required this.onDelete,
    required this.onAdd,
  });

  @override
  State<_MedicineCard> createState() => _MedicineCardState();
}

class _MedicineCardState extends State<_MedicineCard> {
  late int _qty;

  @override
  void initState() {
    super.initState();
    _qty = widget.qtyInOrder > 0 ? widget.qtyInOrder : 1;
  }

  @override
  void didUpdateWidget(_MedicineCard old) {
    super.didUpdateWidget(old);
    if (old.qtyInOrder != widget.qtyInOrder && widget.qtyInOrder > 0) {
      _qty = widget.qtyInOrder;
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.medicine;
    final catColor = AppTheme.getCategoryColor(m.category);
    final inOrder = widget.qtyInOrder > 0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: inOrder ? AppColors.primary.withValues(alpha: 0.4) : AppColors.divider,
          width: inOrder ? 1.5 : 1,
        ),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category icon
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: catColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(AppTheme.getCategoryIcon(m.category), color: catColor, size: 22),
                ),
                const SizedBox(width: 12),
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(m.name,
                                style: const TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                          ),
                          if (m.isLowStock)
                            Container(
                              margin: const EdgeInsets.only(left: 6),
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.warningLight,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text('Low Stock',
                                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.warning)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          _Chip(m.category, catColor),
                          const SizedBox(width: 6),
                          if (m.strength.isNotEmpty) _Chip(m.strength, AppColors.textLight),
                          if (m.manufacturer.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            _Chip(m.manufacturer, AppColors.textLight),
                          ],
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          if (m.discountPercent > 0) ...[
                            Text('Rs. ${m.price.toStringAsFixed(0)}',
                                style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textLight,
                                    decoration: TextDecoration.lineThrough)),
                            const SizedBox(width: 4),
                            Text('Rs. ${m.discountedPrice.toStringAsFixed(0)}',
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.primary)),
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                              decoration: BoxDecoration(
                                  color: AppColors.successLight, borderRadius: BorderRadius.circular(4)),
                              child: Text('${m.discountPercent.toStringAsFixed(0)}% off',
                                  style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.success)),
                            ),
                          ] else
                            Text('Rs. ${m.price.toStringAsFixed(0)}',
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.primary)),
                          const Spacer(),
                          Text('Stock: ${m.stockQty}',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: m.isLowStock ? AppColors.warning : AppColors.textLight,
                                  fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Actions row
          Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.dividerLight)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: widget.isOrderMode
                ? Row(
                    children: [
                      // Qty stepper
                      _QtyStepper(
                        qty: _qty,
                        onDecrement: () => setState(() { if (_qty > 1) _qty--; }),
                        onIncrement: () => setState(() => _qty++),
                      ),
                      const Spacer(),
                      // Add / Added button
                      inOrder
                          ? OutlinedButton.icon(
                              onPressed: () { widget.onAdd(_qty); },
                              icon: const Icon(Icons.check_rounded, size: 16),
                              label: Text('Update (${ widget.qtyInOrder})'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.success,
                                side: const BorderSide(color: AppColors.success),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                            )
                          : FilledButton.icon(
                              onPressed: () { widget.onAdd(_qty); },
                              icon: const Icon(Icons.add_shopping_cart_rounded, size: 16),
                              label: const Text('Add'),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                            ),
                    ],
                  )
                : Row(
                    children: [
                      Text(m.unit,
                          style: const TextStyle(fontSize: 12, color: AppColors.textLight, fontWeight: FontWeight.w500)),
                      if (m.packSize > 1) ...[
                        const SizedBox(width: 6),
                        Text('× ${m.packSize}',
                            style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
                      ],
                      const Spacer(),
                      _IconBtn(icon: Icons.edit_rounded, color: AppColors.primary, onTap: widget.onEdit),
                      const SizedBox(width: 8),
                      _IconBtn(icon: Icons.delete_outline_rounded, color: AppColors.error, onTap: widget.onDelete),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  const _Chip(this.label, this.color);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(label,
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
      );
}

class _QtyStepper extends StatelessWidget {
  final int qty;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  const _QtyStepper({required this.qty, required this.onDecrement, required this.onIncrement});

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _StepBtn(icon: Icons.remove, onTap: onDecrement),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('$qty',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark)),
            ),
            _StepBtn(icon: Icons.add, onTap: onIncrement),
          ],
        ),
      );
}

class _StepBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _StepBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: AppColors.primarySurface,
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
          child: Icon(icon, size: 16, color: AppColors.primary),
        ),
      );
}

class _AddButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AddButton({required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add_rounded, color: Colors.white, size: 16),
              SizedBox(width: 4),
              Text('Add New', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      );
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _IconBtn({required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
      );
}

class _LoadingSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: 6,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, __) => const SkeletonCard(height: 100),
      );
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off_rounded, size: 56, color: AppColors.error.withValues(alpha: 0.6)),
              const SizedBox(height: 16),
              Text(message, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMedium)),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
}

class _EmptyState extends StatelessWidget {
  final bool isOrderMode;
  const _EmptyState({required this.isOrderMode});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.medication_rounded, size: 64, color: AppColors.primaryLight.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            const Text('No medicines found',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textDark)),
            const SizedBox(height: 8),
            Text(isOrderMode ? 'Try a different search' : 'Tap "Add New" to create your first medicine',
                style: const TextStyle(color: AppColors.textMedium)),
          ],
        ),
      );
}
