import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../utils/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameCtrl = TextEditingController();
  final _targetCtrl = TextEditingController();
  bool _editingName = false;
  bool _editingTarget = false;
  bool _savingName = false;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    _nameCtrl.text = auth.userName;
    _targetCtrl.text = auth.dailyTarget > 0
        ? auth.dailyTarget.toStringAsFixed(0)
        : '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _targetCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    setState(() => _savingName = true);
    final error = await context.read<AuthProvider>().updateProfile(name);
    if (!mounted) return;
    setState(() {
      _savingName = false;
      _editingName = false;
    });
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(error),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
    }
  }

  Future<void> _saveTarget() async {
    final val = double.tryParse(_targetCtrl.text.trim()) ?? 0;
    await context.read<AuthProvider>().setDailyTarget(val);
    if (!mounted) return;
    setState(() => _editingTarget = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: const Text('Daily target updated'),
      backgroundColor: AppColors.success,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Sign out?',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text('You will be signed out of MediQuick.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.textMedium)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Sign out',
                style: TextStyle(
                    color: AppColors.error, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    context.read<OrderProvider>().clearLocalState();
    await context.read<AuthProvider>().logout();
    // _AppRoot watches AuthProvider and navigates to LoginScreen automatically
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final orders = context.watch<OrderProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader(auth, orders)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildSection(
                    title: 'Account',
                    children: [
                      _buildNameRow(auth),
                      const Divider(color: AppColors.dividerLight, height: 1),
                      _buildInfoRow(
                        icon: Icons.mail_outline_rounded,
                        label: 'Email',
                        value: auth.userEmail,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildSection(
                    title: 'Daily Target',
                    children: [_buildTargetRow(auth)],
                  ),
                  const SizedBox(height: 16),
                  _buildSection(
                    title: 'Today\'s Performance',
                    children: [
                      _buildInfoRow(
                        icon: Icons.receipt_long_rounded,
                        label: 'Orders',
                        value: orders.dailyOrders.length.toString(),
                      ),
                      const Divider(color: AppColors.dividerLight, height: 1),
                      _buildInfoRow(
                        icon: Icons.store_rounded,
                        label: 'Stores visited',
                        value: orders.dailyStoreCount.toString(),
                      ),
                      const Divider(color: AppColors.dividerLight, height: 1),
                      _buildInfoRow(
                        icon: Icons.payments_rounded,
                        label: 'Total sales',
                        value: 'Rs. ${orders.dailyTotal.toStringAsFixed(0)}',
                        valueColor: AppColors.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: _logout,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: const Text('Sign Out',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(AuthProvider auth, OrderProvider orders) {
    final target = auth.dailyTarget;
    final progress =
        target > 0 ? (orders.dailyTotal / target).clamp(0.0, 1.0) : 0.0;

    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.headerGradient),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.4),
                          width: 2),
                    ),
                    child: Center(
                      child: Text(
                        auth.userInitials,
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    auth.userName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    auth.userEmail,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
            if (target > 0) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Daily Target',
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.75),
                                fontSize: 12,
                                fontWeight: FontWeight.w500)),
                        Text(
                          '${(progress * 100).toStringAsFixed(0)}%  of  Rs. ${target.toStringAsFixed(0)}',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 12,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor:
                            Colors.white.withValues(alpha: 0.2),
                        valueColor: const AlwaysStoppedAnimation(Colors.white),
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            Container(
              height: 28,
              margin: const EdgeInsets.only(top: 20),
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

  Widget _buildSection(
      {required String title, required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Text(
              title,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textLight,
                  letterSpacing: 0.5),
            ),
          ),
          ...children,
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textLight),
          const SizedBox(width: 12),
          Text(label,
              style: const TextStyle(
                  fontSize: 14, color: AppColors.textMedium)),
          const Spacer(),
          Text(value,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? AppColors.textDark)),
        ],
      ),
    );
  }

  Widget _buildNameRow(AuthProvider auth) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const Icon(Icons.person_outline_rounded,
              size: 18, color: AppColors.textLight),
          const SizedBox(width: 12),
          const Text('Name',
              style: TextStyle(fontSize: 14, color: AppColors.textMedium)),
          const Spacer(),
          if (_editingName) ...[
            SizedBox(
              width: 140,
              child: TextField(
                controller: _nameCtrl,
                autofocus: true,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w600),
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  filled: true,
                  fillColor: AppColors.primarySurface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                    borderSide:
                        BorderSide(color: AppColors.primaryBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                    borderSide:
                        BorderSide(color: AppColors.primaryBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                    borderSide: BorderSide(color: AppColors.primary),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _savingName ? null : _saveName,
              child: _savingName
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation(AppColors.primary)))
                  : const Icon(Icons.check_rounded,
                      color: AppColors.success, size: 20),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => setState(() => _editingName = false),
              child: const Icon(Icons.close_rounded,
                  color: AppColors.textLight, size: 20),
            ),
          ] else ...[
            Text(auth.userName,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => setState(() => _editingName = true),
              child: const Icon(Icons.edit_outlined,
                  color: AppColors.primary, size: 16),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTargetRow(AuthProvider auth) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const Icon(Icons.track_changes_rounded,
              size: 18, color: AppColors.textLight),
          const SizedBox(width: 12),
          const Text('Daily target (Rs.)',
              style: TextStyle(fontSize: 14, color: AppColors.textMedium)),
          const Spacer(),
          if (_editingTarget) ...[
            SizedBox(
              width: 120,
              child: TextField(
                controller: _targetCtrl,
                autofocus: true,
                keyboardType: TextInputType.number,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w600),
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  filled: true,
                  fillColor: AppColors.primarySurface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                    borderSide:
                        BorderSide(color: AppColors.primaryBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                    borderSide:
                        BorderSide(color: AppColors.primaryBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                    borderSide: BorderSide(color: AppColors.primary),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _saveTarget,
              child: const Icon(Icons.check_rounded,
                  color: AppColors.success, size: 20),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => setState(() => _editingTarget = false),
              child: const Icon(Icons.close_rounded,
                  color: AppColors.textLight, size: 20),
            ),
          ] else ...[
            Text(
              auth.dailyTarget > 0
                  ? 'Rs. ${auth.dailyTarget.toStringAsFixed(0)}'
                  : 'Not set',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: auth.dailyTarget > 0
                      ? AppColors.textDark
                      : AppColors.textLight),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => setState(() => _editingTarget = true),
              child: const Icon(Icons.edit_outlined,
                  color: AppColors.primary, size: 16),
            ),
          ],
        ],
      ),
    );
  }
}
