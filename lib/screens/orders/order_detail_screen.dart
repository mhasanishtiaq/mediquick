import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/order.dart';
import '../../providers/order_provider.dart';
import '../../utils/app_theme.dart';

class OrderDetailScreen extends StatefulWidget {
  final int orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  Order? _order;
  bool _loading = true;
  bool _updatingStatus = false;

  static const _statuses = [
    OrderStatus.pending,
    OrderStatus.confirmed,
    OrderStatus.dispatched,
    OrderStatus.delivered,
    OrderStatus.cancelled,
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final order = await context.read<OrderProvider>().getOrderDetail(widget.orderId);
    if (mounted) setState(() { _order = order; _loading = false; });
  }

  Future<void> _updateStatus(OrderStatus status) async {
    setState(() => _updatingStatus = true);
    final ok = await context.read<OrderProvider>()
        .updateOrderStatus(widget.orderId, status.value);
    if (mounted) {
      setState(() {
        _updatingStatus = false;
        if (ok && _order != null) {
          _order = Order.fromJson({
            'id': _order!.id,
            'user_id': _order!.userId,
            'customer_id': _order!.customerId,
            'store_name': _order!.storeName,
            'invoice_no': _order!.invoiceNo,
            'status': status.value,
            'total_amount': _order!.totalAmount,
            'discount_total': _order!.discountTotal,
            'notes': _order!.notes,
            'created_at': _order!.date.toIso8601String(),
            'date_key': _order!.dateKey,
            'customer_name': _order!.customerName,
          }, _order!.items);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok ? 'Status updated to ${status.label}' : 'Failed to update status'),
        backgroundColor: ok ? AppColors.success : AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _loading
          ? _LoadingView()
          : _order == null
              ? _NotFound(onBack: () => Navigator.pop(context))
              : _DetailView(
                  order: _order!,
                  statuses: _statuses,
                  updatingStatus: _updatingStatus,
                  onStatusChange: _updateStatus,
                ),
    );
  }
}

// ── Detail View ───────────────────────────────────────────────────────────────

class _DetailView extends StatelessWidget {
  final Order order;
  final List<OrderStatus> statuses;
  final bool updatingStatus;
  final ValueChanged<OrderStatus> onStatusChange;

  const _DetailView({
    required this.order,
    required this.statuses,
    required this.updatingStatus,
    required this.onStatusChange,
  });

  Color _statusColor(OrderStatus s) {
    switch (s) {
      case OrderStatus.delivered:  return AppColors.success;
      case OrderStatus.cancelled:  return AppColors.error;
      case OrderStatus.dispatched: return AppColors.accent;
      case OrderStatus.confirmed:  return AppColors.primary;
      default:                     return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = order;
    final sc = _statusColor(o.status);

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 160,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(gradient: AppTheme.headerGradient),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 56, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        o.invoiceNo.isNotEmpty ? o.invoiceNo : 'Order Detail',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${o.storeName}  ·  ${DateFormat('d MMM yyyy, hh:mm a').format(o.date)}',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status stepper
                _StatusCard(
                  currentStatus: o.status,
                  statuses: statuses,
                  updating: updatingStatus,
                  statusColor: _statusColor,
                  onTap: onStatusChange,
                ),
                const SizedBox(height: 14),

                // Summary card
                _SummaryCard(order: o, statusColor: sc),
                const SizedBox(height: 14),

                // Items
                const Text('Items',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                const SizedBox(height: 8),
                ...o.items.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _ItemRow(item: item),
                    )),

                // Total
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Amount',
                          style: TextStyle(
                              color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                      Text('Rs. ${o.totalAmount.toStringAsFixed(2)}',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),

                if (o.notes.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _NotesCard(notes: o.notes),
                ],
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ── Status Card ───────────────────────────────────────────────────────────────

class _StatusCard extends StatelessWidget {
  final OrderStatus currentStatus;
  final List<OrderStatus> statuses;
  final bool updating;
  final Color Function(OrderStatus) statusColor;
  final ValueChanged<OrderStatus> onTap;

  const _StatusCard({
    required this.currentStatus,
    required this.statuses,
    required this.updating,
    required this.statusColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Order Status',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textMedium)),
              const Spacer(),
              if (updating)
                const SizedBox(width: 16, height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: statuses.map((s) {
              final selected = s == currentStatus;
              final color = statusColor(s);
              return GestureDetector(
                onTap: updating ? null : () => onTap(s),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected ? color : color.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: selected ? color : color.withValues(alpha: 0.2)),
                  ),
                  child: Text(
                    s.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : color,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// ── Summary Card ──────────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  final Order order;
  final Color statusColor;
  const _SummaryCard({required this.order, required this.statusColor});

  @override
  Widget build(BuildContext context) {
    final o = order;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          _InfoRow(icon: Icons.store_rounded,     label: 'Store',    value: o.storeName),
          _InfoRow(icon: Icons.receipt_rounded,   label: 'Invoice',  value: o.invoiceNo.isNotEmpty ? o.invoiceNo : '—'),
          _InfoRow(icon: Icons.calendar_today_rounded, label: 'Date', value: DateFormat('d MMM yyyy').format(o.date)),
          if (o.customerName != null)
            _InfoRow(icon: Icons.person_rounded,  label: 'Customer', value: o.customerName!),
          _InfoRow(
            icon: Icons.local_shipping_rounded,
            label: 'Status',
            value: o.status.label,
            valueColor: statusColor,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  const _InfoRow({required this.icon, required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Icon(icon, size: 16, color: AppColors.primary),
            const SizedBox(width: 10),
            Text(label,
                style: const TextStyle(fontSize: 12, color: AppColors.textLight, fontWeight: FontWeight.w500)),
            const Spacer(),
            Text(value,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: valueColor ?? AppColors.textDark)),
          ],
        ),
      );
}

// ── Item Row ──────────────────────────────────────────────────────────────────

class _ItemRow extends StatelessWidget {
  final dynamic item;
  const _ItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final name = item.medicine?.name ?? item.medicineName ?? 'Medicine';
    final qty  = item.quantity as int;
    final price = item.unitPrice as double;
    final sub  = item.subtotal as double;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.medication_rounded, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDark),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                Text('Rs. ${price.toStringAsFixed(0)} × $qty',
                    style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
              ],
            ),
          ),
          Text('Rs. ${sub.toStringAsFixed(0)}',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.primary)),
        ],
      ),
    );
  }
}

// ── Notes Card ────────────────────────────────────────────────────────────────

class _NotesCard extends StatelessWidget {
  final String notes;
  const _NotesCard({required this.notes});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.warningLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.notes_rounded, size: 16, color: AppColors.warning),
            const SizedBox(width: 8),
            Expanded(
              child: Text(notes,
                  style: const TextStyle(fontSize: 13, color: AppColors.textDark, height: 1.4)),
            ),
          ],
        ),
      );
}

// ── Loading / Not Found ───────────────────────────────────────────────────────

class _LoadingView extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
}

class _NotFound extends StatelessWidget {
  final VoidCallback onBack;
  const _NotFound({required this.onBack});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.receipt_long_rounded, size: 64, color: AppColors.textHint),
            const SizedBox(height: 16),
            const Text('Order not found',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textDark)),
            const SizedBox(height: 20),
            FilledButton(onPressed: onBack, child: const Text('Go Back')),
          ]),
        ),
      );
}
