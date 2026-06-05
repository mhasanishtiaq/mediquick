import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/customer.dart';
import '../../models/order.dart';
import '../../providers/order_provider.dart';
import '../../utils/app_theme.dart';
import 'customer_form_screen.dart';

class CustomerDetailScreen extends StatefulWidget {
  final Customer customer;
  const CustomerDetailScreen({super.key, required this.customer});

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  List<Order> _orders = [];
  bool _loadingOrders = true;

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    setState(() => _loadingOrders = true);
    // Load last 30 days of orders for this customer
    final prov = context.read<OrderProvider>();
    final now = DateTime.now();
    final orders = <Order>[];
    for (int i = 0; i < 30; i++) {
      final d = now.subtract(Duration(days: i));
      final key = '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';
      final dayOrders = await prov.loadOrdersByDate(key);
      orders.addAll(dayOrders.where((o) => o.customerId == widget.customer.id));
      if (i > 7 && orders.isNotEmpty) break;
    }
    if (mounted) setState(() { _orders = orders; _loadingOrders = false; });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.customer;
    final initials = c.name.trim().split(' ')
        .take(2).map((w) => w.isNotEmpty ? w[0].toUpperCase() : '').join();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: AppTheme.headerGradient),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
                    child: Row(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 2),
                          ),
                          child: Center(
                            child: Text(initials,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(c.name,
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                                  maxLines: 1, overflow: TextOverflow.ellipsis),
                              if (c.city.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Row(children: [
                                    Icon(Icons.location_on_rounded,
                                        color: Colors.white.withValues(alpha: 0.7), size: 13),
                                    const SizedBox(width: 3),
                                    Text(c.city,
                                        style: TextStyle(
                                            color: Colors.white.withValues(alpha: 0.8), fontSize: 13)),
                                  ]),
                                ),
                              if (c.phone.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 3),
                                  child: Row(children: [
                                    Icon(Icons.phone_rounded,
                                        color: Colors.white.withValues(alpha: 0.7), size: 13),
                                    const SizedBox(width: 3),
                                    Text(c.phone,
                                        style: TextStyle(
                                            color: Colors.white.withValues(alpha: 0.8), fontSize: 13)),
                                  ]),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => CustomerFormScreen(customer: c))),
                          icon: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.edit_rounded, color: Colors.white, size: 18),
                          ),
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
                children: [
                  // Stats row
                  Row(
                    children: [
                      _StatCard(
                        icon: Icons.receipt_long_rounded,
                        label: 'Total Orders',
                        value: _orders.length.toString(),
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 10),
                      _StatCard(
                        icon: Icons.payments_rounded,
                        label: 'Total Value',
                        value: 'Rs. ${_orders.fold(0.0, (s, o) => s + o.totalAmount).toStringAsFixed(0)}',
                        color: AppColors.success,
                      ),
                      const SizedBox(width: 10),
                      _StatCard(
                        icon: Icons.account_balance_wallet_rounded,
                        label: 'Balance Due',
                        value: 'Rs. ${c.balance.toStringAsFixed(0)}',
                        color: c.hasOverdue ? AppColors.error : AppColors.warning,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Info card
                  if (c.address.isNotEmpty || c.contactPerson.isNotEmpty || c.notes.isNotEmpty)
                    _InfoCard(customer: c),

                  if (c.address.isNotEmpty || c.contactPerson.isNotEmpty) const SizedBox(height: 16),

                  // Order history
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Order History',
                        style: TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                  ),
                  const SizedBox(height: 10),
                  if (_loadingOrders)
                    const Center(child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(color: AppColors.primary),
                    ))
                  else if (_orders.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: const Center(
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.receipt_long_rounded, size: 40, color: AppColors.textHint),
                          SizedBox(height: 8),
                          Text('No orders yet for this customer',
                              style: TextStyle(color: AppColors.textLight)),
                        ]),
                      ),
                    )
                  else
                    ...List.generate(_orders.length, (i) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _OrderRow(order: _orders[i]),
                    )),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _StatCard({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider),
            boxShadow: AppTheme.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: color),
              ),
              const SizedBox(height: 8),
              Text(value,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: color),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(label,
                  style: const TextStyle(fontSize: 10, color: AppColors.textLight, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      );
}

class _InfoCard extends StatelessWidget {
  final Customer customer;
  const _InfoCard({required this.customer});

  @override
  Widget build(BuildContext context) {
    final c = customer;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          if (c.contactPerson.isNotEmpty) _Row(Icons.person_rounded, 'Contact Person', c.contactPerson),
          if (c.address.isNotEmpty)       _Row(Icons.location_on_rounded, 'Address', c.address),
          if (c.creditLimit > 0)
            _Row(Icons.credit_card_rounded, 'Credit Limit', 'Rs. ${c.creditLimit.toStringAsFixed(0)}'),
          if (c.notes.isNotEmpty) _Row(Icons.notes_rounded, 'Notes', c.notes),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _Row(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 16, color: AppColors.primary),
            const SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textLight, fontWeight: FontWeight.w500)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 13, color: AppColors.textDark, fontWeight: FontWeight.w600)),
            ]),
          ],
        ),
      );
}

class _OrderRow extends StatelessWidget {
  final Order order;
  const _OrderRow({required this.order});

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(order.status);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.receipt_rounded, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.invoiceNo.isNotEmpty ? order.invoiceNo : order.storeName,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                const SizedBox(height: 2),
                Text(DateFormat('dd MMM yyyy').format(order.date),
                    style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('Rs. ${order.totalAmount.toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.primary)),
              const SizedBox(height: 3),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(order.status.label,
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: statusColor)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _statusColor(OrderStatus s) {
    switch (s) {
      case OrderStatus.delivered: return AppColors.success;
      case OrderStatus.cancelled: return AppColors.error;
      case OrderStatus.dispatched: return AppColors.accent;
      case OrderStatus.confirmed: return AppColors.primary;
      default: return AppColors.warning;
    }
  }
}
