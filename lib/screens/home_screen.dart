
// lib/screens/home_screen.dart
// Home Screen: enter store name and start a new order

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/order_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/primary_button.dart';
import 'medicine_list_screen.dart';
import 'daily_summary_screen.dart';

class HomeScreen extends StatefulWidget {
const HomeScreen({super.key});

@override
State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
final _storeController = TextEditingController();
final _formKey = GlobalKey<FormState>();

@override
void dispose() {
_storeController.dispose();
super.dispose();
}

void _startOrder() {
if (!_formKey.currentState!.validate()) return;

final provider = context.read<OrderProvider>();
provider.startOrder(_storeController.text);

Navigator.of(context).push(
MaterialPageRoute(builder: (_) => const MedicineListScreen()),
);
}

@override
Widget build(BuildContext context) {
final dailyOrders = context.watch<OrderProvider>().dailyOrders;

return Scaffold(
backgroundColor: AppTheme.surface,
body: SafeArea(
child: SingleChildScrollView(
padding: const EdgeInsets.symmetric(
horizontal: AppTheme.spacingLG,
vertical: AppTheme.spacingMD,
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
// Top bar
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Row(
children: [
Container(
width: 38,
height: 38,
decoration: BoxDecoration(
gradient: const LinearGradient(
colors: [AppTheme.primary, Color(0xFF00C9A7)],
),
borderRadius: BorderRadius.circular(10),
),
child: const Icon(
Icons.local_pharmacy_rounded,
color: Colors.white,
size: 20,
),
),
const SizedBox(width: 10),
const Text(
'MediQuick',
style: TextStyle(
fontSize: 18,
fontWeight: FontWeight.w800,
color: AppTheme.textPrimary,
),
),
],
),

GestureDetector(
onTap: () => Navigator.of(context).push(
MaterialPageRoute(
builder: (_) => const DailySummaryScreen()),
),
child: Container(
padding: const EdgeInsets.symmetric(
horizontal: 12, vertical: 8),
decoration: BoxDecoration(
color: AppTheme.primaryLight,
borderRadius:
BorderRadius.circular(AppTheme.radiusCircle),
),
child: Row(
children: [
const Icon(Icons.bar_chart_rounded,
color: AppTheme.primary, size: 18),
const SizedBox(width: 6),
Text(
'Daily (${dailyOrders.length})',
style: const TextStyle(
fontSize: 13,
fontWeight: FontWeight.w600,
color: AppTheme.primary,
),
),
],
),
),
),
],
),

const SizedBox(height: AppTheme.spacingXXL),

Text(
'New Order',
style: Theme.of(context).textTheme.displayLarge,
),
const SizedBox(height: AppTheme.spacingXS),
const Text(
'Enter the medical store name to get started',
style: TextStyle(
fontSize: 15,
color: AppTheme.textSecondary,
height: 1.4),
),

const SizedBox(height: AppTheme.spacingXL),

// Order Card
Container(
padding: const EdgeInsets.all(AppTheme.spacingLG),
decoration: BoxDecoration(
color: AppTheme.cardBg,
borderRadius: BorderRadius.circular(AppTheme.radiusXL),
boxShadow: AppTheme.cardShadow,
),
child: Form(
key: _formKey,
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const Text(
'Medical Store Name',
style: TextStyle(
fontSize: 13,
fontWeight: FontWeight.w600,
color: AppTheme.textPrimary,
),
),
const SizedBox(height: AppTheme.spacingXS),
TextFormField(
controller: _storeController,
textCapitalization: TextCapitalization.words,
textInputAction: TextInputAction.done,
onFieldSubmitted: (_) => _startOrder(),
decoration: const InputDecoration(
hintText: 'e.g. Al-Shifa Pharmacy',
prefixIcon:
Icon(Icons.store_rounded, size: 20),
),
validator: (val) {
if (val == null || val.trim().isEmpty) {
return 'Please enter a store name';
}
return null;
},
),
const SizedBox(height: AppTheme.spacingLG),
PrimaryButton(
label: 'Start Order',
icon: Icons.arrow_forward_rounded,
onPressed: _startOrder,
),
],
),
),
),

const SizedBox(height: AppTheme.spacingXL),

_StatsRow(ordersToday: dailyOrders.length),

const SizedBox(height: AppTheme.spacingXL),

if (dailyOrders.isNotEmpty) ...[
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
const Text(
'Recent Orders',
style: TextStyle(
fontSize: 16,
fontWeight: FontWeight.w700,
color: AppTheme.textPrimary,
),
),
GestureDetector(
onTap: () => Navigator.of(context).push(
MaterialPageRoute(
builder: (_) => const DailySummaryScreen()),
),
child: const Text(
'View all',
style: TextStyle(
fontSize: 13,
color: AppTheme.primary,
fontWeight: FontWeight.w600,
),
),
),
],
),

const SizedBox(height: AppTheme.spacingMD),

...dailyOrders.reversed.take(3).map(
(order) => _RecentOrderCard(
storeName: order.storeName,
itemCount: order.totalItems,
total: order.totalPrice,
),
),
],

const SizedBox(height: 32),
],
),
),
),
);
}
}

// Stats Row
class _StatsRow extends StatelessWidget {
final int ordersToday;
const _StatsRow({required this.ordersToday});

@override
Widget build(BuildContext context) {
final dailyTotal = context.watch<OrderProvider>().dailyTotal;

return Row(
children: [
Expanded(
child: _StatCard(
icon: Icons.receipt_long_rounded,
label: 'Orders Today',
value: ordersToday.toString(),
color: AppTheme.primary,
),
),
const SizedBox(width: AppTheme.spacingMD),
Expanded(
child: _StatCard(
icon: Icons.payments_rounded,
label: 'Total Sales',
value: 'Rs. ${dailyTotal.toStringAsFixed(0)}',
color: AppTheme.accent,
),
),
],
);
}
}

class _StatCard extends StatelessWidget {
final IconData icon;
final String label;
final String value;
final Color color;

const _StatCard({
required this.icon,
required this.label,
required this.value,
required this.color,
});

@override
Widget build(BuildContext context) {
return Container(
padding: const EdgeInsets.all(AppTheme.spacingMD),
decoration: BoxDecoration(
color: AppTheme.cardBg,
borderRadius: BorderRadius.circular(AppTheme.radiusLG),
boxShadow: AppTheme.cardShadow,
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Container(
width: 36,
height: 36,
decoration: BoxDecoration(
color: color.withOpacity(0.1),
borderRadius: BorderRadius.circular(10),
),
child: Icon(icon, color: color, size: 18),
),
const SizedBox(height: 10),
Text(
value,
style: const TextStyle(
fontSize: 18,
fontWeight: FontWeight.w800,
color: AppTheme.textPrimary,
),
),
const SizedBox(height: 2),
Text(
label,
style: const TextStyle(
fontSize: 12,
color: AppTheme.textSecondary,
),
),
],
),
);
}
}

// Recent Order Card
class _RecentOrderCard extends StatelessWidget {
final String storeName;
final int itemCount;
final double total;

const _RecentOrderCard({
required this.storeName,
required this.itemCount,
required this.total,
});

@override
Widget build(BuildContext context) {
return Container(
margin: const EdgeInsets.only(bottom: AppTheme.spacingSM),
padding: const EdgeInsets.symmetric(
horizontal: AppTheme.spacingMD,
vertical: 12,
),
decoration: BoxDecoration(
color: AppTheme.cardBg,
borderRadius: BorderRadius.circular(AppTheme.radiusMD),
border: Border.all(
color: AppTheme.divider,
width: 1,
),
boxShadow: AppTheme.cardShadow,
),
child: Row(
children: [
Container(
width: 40,
height: 40,
decoration: BoxDecoration(
color: AppTheme.primaryLight,
borderRadius: BorderRadius.circular(10),
),
child: const Icon(Icons.store_rounded,
color: AppTheme.primary, size: 20),
),
const SizedBox(width: 12),
Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
storeName,
style: const TextStyle(
fontSize: 14,
fontWeight: FontWeight.w600,
color: AppTheme.textPrimary,
),
),
Text(
'$itemCount items',
style: const TextStyle(
fontSize: 12,
color: AppTheme.textSecondary,
),
),
],
),
),
Text(
'Rs. ${total.toStringAsFixed(0)}',
style: const TextStyle(
fontSize: 14,
fontWeight: FontWeight.w700,
color: AppTheme.primary,
),
),
],
),
);
}
}
