import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/order.dart';
import '../../providers/order_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/skeleton_card.dart';
import 'order_detail_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  DateTime _selectedDate = DateTime.now();
  List<Order> _orders = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  bool get _isToday {
    final now = DateTime.now();
    return _selectedDate.year == now.year &&
        _selectedDate.month == now.month &&
        _selectedDate.day == now.day;
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final prov = context.read<OrderProvider>();
    final orders = _isToday
        ? prov.dailyOrders.toList()
        : await prov.loadOrdersByDate(_dateKey(_selectedDate));
    if (mounted) setState(() { _orders = orders; _loading = false; });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
      _load();
    }
  }

  Future<void> _delete(Order o) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Order'),
        content: Text('Delete order ${o.invoiceNo.isNotEmpty ? o.invoiceNo : o.storeName}?'),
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
      final ok = await context.read<OrderProvider>().deleteOrder(o.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(ok ? 'Order deleted' : 'Failed to delete order'),
          backgroundColor: ok ? AppColors.success : AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ));
        if (ok) _load();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalSales = _orders.fold(0.0, (s, o) => s + o.totalAmount);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (ctx, _) => [
          SliverAppBar(
            expandedHeight: 160,
            floating: true,
            snap: true,
            pinned: true,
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
                            const Text('Orders',
                                style: TextStyle(
                                    fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white)),
                            const Spacer(),
                            _DateBtn(
                              label: _isToday
                                  ? 'Today'
                                  : DateFormat('d MMM').format(_selectedDate),
                              onTap: _pickDate,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            _StatPill(
                              icon: Icons.receipt_long_rounded,
                              value: '${_orders.length}',
                              label: 'Orders',
                            ),
                            const SizedBox(width: 10),
                            _StatPill(
                              icon: Icons.payments_rounded,
                              value: 'Rs. ${totalSales.toStringAsFixed(0)}',
                              label: 'Revenue',
                              flex: 2,
                            ),
                            const SizedBox(width: 10),
                            _StatPill(
                              icon: Icons.store_rounded,
                              value: _orders.map((o) => o.storeName).toSet().length.toString(),
                              label: 'Stores',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
        body: RefreshIndicator(
          onRefresh: _load,
          color: AppColors.primary,
          child: _loading
              ? _Skeleton()
              : _orders.isEmpty
                  ? _EmptyView(date: _selectedDate, isToday: _isToday)
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                      itemCount: _orders.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (ctx, i) => _OrderCard(
                        order: _orders[i],
                        onTap: () async {
                          await Navigator.push(ctx,
                              MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: _orders[i].id!)));
                          _load();
                        },
                        onDelete: () => _delete(_orders[i]),
                      ).animate().fadeIn(delay: Duration(milliseconds: i * 40)).slideY(begin: 0.08, end: 0),
                    ),
        ),
      ),
    );
  }
}

// ── Order Card ────────────────────────────────────────────────────────────────

class _OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _OrderCard({required this.order, required this.onTap, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final o = order;
    final statusColor = _statusColor(o.status);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
          boxShadow: AppTheme.cardShadow,
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.store_rounded, color: AppColors.primary, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(o.storeName,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Text(
                        o.invoiceNo.isNotEmpty ? o.invoiceNo : DateFormat('hh:mm a').format(o.date),
                        style: const TextStyle(fontSize: 12, color: AppColors.textLight),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Rs. ${o.totalAmount.toStringAsFixed(0)}',
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.primary)),
                    const SizedBox(height: 4),
                    _StatusBadge(status: o.status, color: statusColor),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              height: 1,
              color: AppColors.dividerLight,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.medication_rounded, size: 13, color: AppColors.textLight),
                const SizedBox(width: 4),
                Text('${o.items.isNotEmpty ? o.items.length : "?"} medicines',
                    style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
                if (o.customerName != null) ...[
                  const SizedBox(width: 10),
                  const Icon(Icons.person_rounded, size: 13, color: AppColors.textLight),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(o.customerName!,
                        style: const TextStyle(fontSize: 12, color: AppColors.textLight),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ] else
                  const Spacer(),
                GestureDetector(
                  onTap: onDelete,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: AppColors.errorLight,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: const Icon(Icons.delete_outline_rounded, size: 15, color: AppColors.error),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(OrderStatus s) {
    switch (s) {
      case OrderStatus.delivered:  return AppColors.success;
      case OrderStatus.cancelled:  return AppColors.error;
      case OrderStatus.dispatched: return AppColors.accent;
      case OrderStatus.confirmed:  return AppColors.primary;
      default:                     return AppColors.warning;
    }
  }
}

class _StatusBadge extends StatelessWidget {
  final OrderStatus status;
  final Color color;
  const _StatusBadge({required this.status, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Text(status.label,
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
      );
}

// ── Widgets ───────────────────────────────────────────────────────────────────

class _DateBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _DateBtn({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.calendar_today_rounded, color: Colors.white, size: 14),
            const SizedBox(width: 6),
            Text(label,
                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
          ]),
        ),
      );
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final int flex;
  const _StatPill({required this.icon, required this.value, required this.label, this.flex = 1});

  @override
  Widget build(BuildContext context) => Expanded(
        flex: flex,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
          ),
          child: Row(children: [
            Icon(icon, color: Colors.white, size: 13),
            const SizedBox(width: 6),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(value,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(label,
                    style: TextStyle(fontSize: 9, color: Colors.white.withValues(alpha: 0.7))),
              ]),
            ),
          ]),
        ),
      );
}

class _Skeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 5,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, __) => const SkeletonCard(height: 100),
      );
}

class _EmptyView extends StatelessWidget {
  final DateTime date;
  final bool isToday;
  const _EmptyView({required this.date, required this.isToday});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.receipt_long_rounded,
              size: 64, color: AppColors.primaryLight.withValues(alpha: 0.4)),
          const SizedBox(height: 16),
          const Text('No orders',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textDark)),
          const SizedBox(height: 8),
          Text(
            isToday ? 'Start an order from the Home tab' : 'No orders on ${DateFormat('d MMM yyyy').format(date)}',
            style: const TextStyle(color: AppColors.textMedium),
            textAlign: TextAlign.center,
          ),
        ]),
      );
}
