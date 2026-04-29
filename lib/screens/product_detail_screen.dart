// lib/screens/product_detail_screen.dart
// Shows medicine details with +/- quantity selector and "Add to Order" button

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/medicine.dart';
import '../providers/order_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/primary_button.dart';

class ProductDetailScreen extends StatefulWidget {
  final Medicine medicine;
  const ProductDetailScreen({super.key, required this.medicine});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;

  void _increment() => setState(() => _quantity++);
  void _decrement() {
    if (_quantity > 1) setState(() => _quantity--);
  }

  void _addToOrder() {
    final provider = context.read<OrderProvider>();
    provider.addToOrder(widget.medicine, _quantity);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMD)),
        margin: const EdgeInsets.all(AppTheme.spacingMD),
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded,
                color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Text(
              '${widget.medicine.name} added to order',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 2),
      ),
    );

    Navigator.of(context).pop();
  }

  @override
  void initState() {
    super.initState();
    // Pre-fill quantity if medicine already in order
    final provider = context.read<OrderProvider>();
    final existingQty = provider.getQuantityInOrder(widget.medicine.id);
    if (existingQty > 0) _quantity = existingQty;
  }

  @override
  Widget build(BuildContext context) {
    final isInOrder =
        context.watch<OrderProvider>().isInOrder(widget.medicine.id);
    final subtotal = widget.medicine.price * _quantity;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Medicine Detail'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Hero Card ────────────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppTheme.spacingLG),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primary, Color(0xFF1B96E8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                boxShadow: AppTheme.buttonShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                    ),
                    child: const Icon(
                      Icons.medication_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingMD),
                  Text(
                    widget.medicine.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusCircle),
                    ),
                    child: Text(
                      widget.medicine.category,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spacingXL),

            // ── Price Info ───────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingMD),
              decoration: BoxDecoration(
                color: AppTheme.cardBg,
                borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Row(
                children: [
                  _InfoChip(
                    label: 'Unit Price',
                    value:
                        'Rs. ${widget.medicine.price.toStringAsFixed(0)}',
                    icon: Icons.sell_rounded,
                  ),
                  const SizedBox(width: AppTheme.spacingMD),
                  _InfoChip(
                    label: 'Unit',
                    value: widget.medicine.unit,
                    icon: Icons.inventory_2_rounded,
                  ),
                  const SizedBox(width: AppTheme.spacingMD),
                  _InfoChip(
                    label: 'Category',
                    value: widget.medicine.category,
                    icon: Icons.category_rounded,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spacingXL),

            // ── Quantity Selector ────────────────────────────────────────
            const Text(
              'Quantity',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: AppTheme.spacingMD),
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingMD),
              decoration: BoxDecoration(
                color: AppTheme.cardBg,
                borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Decrement
                  _QtyButton(
                    icon: Icons.remove_rounded,
                    onTap: _decrement,
                    enabled: _quantity > 1,
                  ),

                  // Quantity display
                  Column(
                    children: [
                      Text(
                        '$_quantity',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        '${widget.medicine.unit}(s)',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),

                  // Increment
                  _QtyButton(
                    icon: Icons.add_rounded,
                    onTap: _increment,
                    enabled: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spacingXL),

            // ── Subtotal ─────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacingMD,
                vertical: 14,
              ),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                border: Border.all(
                    color: AppTheme.primary.withOpacity(0.2), width: 1.5),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$_quantity × Rs. ${widget.medicine.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    'Rs. ${subtotal.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spacingXL),

            // ── Add to Order Button ───────────────────────────────────────
            PrimaryButton(
              label: isInOrder ? 'Update Order' : 'Add to Order',
              icon: isInOrder
                  ? Icons.edit_rounded
                  : Icons.add_shopping_cart_rounded,
              onPressed: _addToOrder,
            ),
            const SizedBox(height: AppTheme.spacingMD),
          ],
        ),
      ),
    );
  }
}

// ── Quantity action button ────────────────────────────────────────────────────
class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;

  const _QtyButton({
    required this.icon,
    required this.onTap,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: enabled ? AppTheme.primary : AppTheme.divider,
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          boxShadow: enabled ? AppTheme.buttonShadow : [],
        ),
        child: Icon(
          icon,
          color: enabled ? Colors.white : AppTheme.textHint,
          size: 24,
        ),
      ),
    );
  }
}

// ── Info chip ─────────────────────────────────────────────────────────────────
class _InfoChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _InfoChip({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: AppTheme.primary, size: 18),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
