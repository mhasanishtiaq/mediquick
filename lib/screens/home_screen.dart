import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/customer.dart';
import '../models/order.dart';
import '../providers/auth_provider.dart';
import '../providers/customer_provider.dart';
import '../providers/order_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/skeleton_card.dart';
import 'medicines/medicine_list_screen.dart';
import 'orders/order_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().initialize();
    });
  }

  void _startOrder(Customer customer) {
    context.read<OrderProvider>().startOrder(customer.name, customerId: customer.id);
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => const MedicineListScreen(isOrderMode: true)));
  }

  @override
  Widget build(BuildContext context) {
    final auth   = context.watch<AuthProvider>();
    final orders = context.watch<OrderProvider>();
    final now    = DateTime.now();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: orders.initialize,
        color: AppColors.primary,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _Header(
                greeting: _greeting(now.hour),
                userName: auth.userName,
                userInitials: auth.userInitials,
                date: DateFormat('EEEE, d MMM').format(now),
                ordersToday: orders.dailyOrders.length,
                totalSales: orders.dailyTotal,
                storeCount: orders.dailyStoreCount,
                isLoading: orders.isLoading,
                dailyTarget: auth.dailyTarget,
              ).animate().fadeIn(duration: 400.ms),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: _NewOrderCard(
                  onStart: _startOrder,
                ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1, end: 0),
              ),
            ),
            if (orders.isLoading)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, __) => const Padding(
                        padding: EdgeInsets.only(bottom: 10), child: SkeletonCard(height: 80)),
                    childCount: 3,
                  ),
                ),
              )
            else if (orders.dailyOrders.isNotEmpty) ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Today\'s Orders',
                          style: TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                      Text('${orders.dailyOrders.length} order${orders.dailyOrders.length != 1 ? 's' : ''}',
                          style: const TextStyle(fontSize: 13, color: AppColors.textLight)),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) {
                      final o = orders.dailyOrders.reversed.toList()[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _OrderCard(
                          order: o,
                          onTap: () => Navigator.push(ctx,
                              MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: o.id!))),
                        ).animate().fadeIn(delay: Duration(milliseconds: 150 + i * 50)),
                      );
                    },
                    childCount: orders.dailyOrders.length,
                  ),
                ),
              ),
            ] else
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                  child: _EmptyState()
                      .animate().fadeIn(delay: 200.ms),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _greeting(int hour) {
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final String greeting, userName, userInitials, date;
  final int ordersToday, storeCount;
  final double totalSales, dailyTarget;
  final bool isLoading;

  const _Header({
    required this.greeting,
    required this.userName,
    required this.userInitials,
    required this.date,
    required this.ordersToday,
    required this.totalSales,
    required this.storeCount,
    required this.isLoading,
    required this.dailyTarget,
  });

  @override
  Widget build(BuildContext context) {
    final progress = dailyTarget > 0
        ? (totalSales / dailyTarget).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.headerGradient),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                    ),
                    child: const Icon(Icons.local_pharmacy_rounded, color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 10),
                  const Text('MediQuick',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                  const Spacer(),
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1.5),
                    ),
                    child: Center(
                      child: Text(userInitials,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$greeting,',
                      style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.75))),
                  const SizedBox(height: 2),
                  Text(userName.isNotEmpty ? userName : 'Salesman',
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -0.5)),
                  const SizedBox(height: 4),
                  Text(date,
                      style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.65))),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: isLoading
                  ? const SkeletonStatRow()
                  : Row(
                      children: [
                        _StatPill(icon: Icons.receipt_long_rounded,
                            value: ordersToday.toString(), label: 'Orders'),
                        const SizedBox(width: 10),
                        _StatPill(icon: Icons.store_rounded,
                            value: storeCount.toString(), label: 'Stores'),
                        const SizedBox(width: 10),
                        _StatPill(icon: Icons.payments_rounded,
                            value: 'Rs. ${totalSales.toStringAsFixed(0)}',
                            label: 'Total', flex: 2),
                      ],
                    ),
            ),
            if (dailyTarget > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Daily Target',
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.75),
                                fontSize: 11, fontWeight: FontWeight.w500)),
                        Text(
                          '${(progress * 100).toStringAsFixed(0)}%  ·  Rs. ${dailyTarget.toStringAsFixed(0)}',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        valueColor: const AlwaysStoppedAnimation(Colors.white),
                        minHeight: 7,
                      ),
                    ),
                  ],
                ),
              ),
            Container(
              height: 28,
              margin: const EdgeInsets.only(top: 18),
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final String value, label;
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
          child: Row(
            children: [
              Icon(icon, color: Colors.white, size: 13),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(value,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(label,
                        style: TextStyle(fontSize: 9, color: Colors.white.withValues(alpha: 0.7))),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

// ── New Order Card ────────────────────────────────────────────────────────────

class _NewOrderCard extends StatefulWidget {
  final void Function(Customer) onStart;
  const _NewOrderCard({required this.onStart});

  @override
  State<_NewOrderCard> createState() => _NewOrderCardState();
}

class _NewOrderCardState extends State<_NewOrderCard> {
  final _searchCtrl = TextEditingController();
  Customer? _selected;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Customer> _filtered(List<Customer> all) {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return [];
    return all.where((c) => c.name.toLowerCase().contains(q)).take(5).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.cardShadow,
        border: Border.all(color: AppColors.divider),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42, height: 42,
                decoration: BoxDecoration(
                  gradient: AppTheme.accentGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.add_business_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('New Order',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                  Text('Search and select a customer',
                      style: TextStyle(fontSize: 12, color: AppColors.textLight)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: AppColors.dividerLight, height: 1),
          const SizedBox(height: 16),

          if (_selected != null) ...[
            // ── Selected customer chip ──
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.store_rounded, size: 18, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_selected!.name,
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark),
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        if (_selected!.city.isNotEmpty)
                          Text(_selected!.city,
                              style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() { _selected = null; _searchCtrl.clear(); }),
                    icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.textLight),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
          ] else ...[
            // ── Search field ──
            TextField(
              controller: _searchCtrl,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.search,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Search customer name…',
                prefixIcon: Icon(Icons.search_rounded, size: 20),
              ),
            ),
            Consumer<CustomerProvider>(
              builder: (_, prov, __) {
                final results = _filtered(prov.customers);
                final query = _searchCtrl.text.trim();

                if (query.isEmpty) return const SizedBox.shrink();

                if (results.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline_rounded, size: 16, color: AppColors.textLight),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'No customers found. Add one in the Customers tab.',
                            style: TextStyle(fontSize: 12, color: AppColors.textLight),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return Container(
                  margin: const EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.divider),
                    boxShadow: AppTheme.cardShadow,
                  ),
                  child: Column(
                    children: results.map((c) {
                      final isLast = c == results.last;
                      return InkWell(
                        onTap: () => setState(() { _selected = c; _searchCtrl.clear(); }),
                        borderRadius: BorderRadius.vertical(
                          top: c == results.first ? const Radius.circular(12) : Radius.zero,
                          bottom: isLast ? const Radius.circular(12) : Radius.zero,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                          decoration: BoxDecoration(
                            border: isLast ? null : const Border(
                                bottom: BorderSide(color: AppColors.dividerLight)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.store_outlined, size: 16, color: AppColors.textLight),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(c.name,
                                    style: const TextStyle(
                                        fontSize: 14, fontWeight: FontWeight.w600,
                                        color: AppColors.textDark)),
                              ),
                              if (c.city.isNotEmpty)
                                Text(c.city,
                                    style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                );
              },
            ),
          ],

          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: _selected != null
                    ? AppTheme.primaryGradient
                    : const LinearGradient(colors: [AppColors.divider, AppColors.divider]),
                borderRadius: BorderRadius.circular(14),
                boxShadow: _selected != null ? AppTheme.buttonShadow : [],
              ),
              child: ElevatedButton.icon(
                onPressed: _selected != null ? () => widget.onStart(_selected!) : null,
                icon: const Icon(Icons.arrow_forward_rounded, size: 18, color: Colors.white),
                label: const Text('Start Order',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  disabledBackgroundColor: Colors.transparent,
                  disabledForegroundColor: Colors.white54,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Order Card ────────────────────────────────────────────────────────────────

class _OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback onTap;
  const _OrderCard({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final o = order;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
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
                  const SizedBox(height: 3),
                  Text(
                    o.invoiceNo.isNotEmpty
                        ? o.invoiceNo
                        : '${o.items.length} item${o.items.length != 1 ? 's' : ''}',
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
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.successLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(o.status.label,
                      style: const TextStyle(
                          fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.success)),
                ),
              ],
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textLight, size: 18),
          ],
        ),
      ),
    );
  }
}

// ── Empty State ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.primarySurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primaryBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.lightbulb_outline_rounded, color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('No orders yet today',
                      style: TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary)),
                  SizedBox(height: 2),
                  Text('Enter a store name above to start your first order.',
                      style: TextStyle(fontSize: 12, color: AppColors.textMedium, height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      );
}
