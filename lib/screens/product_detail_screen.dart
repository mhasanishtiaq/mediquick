import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/medicine.dart';
import '../providers/order_provider.dart';
import '../utils/app_theme.dart';

class ProductDetailScreen extends StatefulWidget {
  final Medicine medicine;
  const ProductDetailScreen({super.key, required this.medicine});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;
  final _qtyCtrl = TextEditingController(text: '1');

  @override
  void initState() {
    super.initState();
    final existing =
        context.read<OrderProvider>().getQuantityInOrder(widget.medicine.id ?? 0);
    if (existing > 0) {
      _quantity = existing;
      _qtyCtrl.text = existing.toString();
    }
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    super.dispose();
  }

  void _increment() {
    HapticFeedback.lightImpact();
    setState(() {
      _quantity++;
      _qtyCtrl.text = _quantity.toString();
    });
  }

  void _decrement() {
    if (_quantity <= 1) return;
    HapticFeedback.lightImpact();
    setState(() {
      _quantity--;
      _qtyCtrl.text = _quantity.toString();
    });
  }

  void _onQtyChanged(String val) {
    final n = int.tryParse(val);
    if (n != null && n >= 1) setState(() => _quantity = n);
  }

  void _addToOrder() {
    HapticFeedback.mediumImpact();
    final provider = context.read<OrderProvider>();
    provider.addToOrder(widget.medicine, _quantity);

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: AppColors.success,
      content: Row(
        children: [
          const Icon(Icons.check_circle_rounded,
              color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${widget.medicine.name} added to order',
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isInOrder =
        context.watch<OrderProvider>().isInOrder(widget.medicine.id ?? 0);
    final color = AppTheme.getCategoryColor(widget.medicine.category);
    final icon = AppTheme.getCategoryIcon(widget.medicine.category);
    final subtotal = widget.medicine.price * _quantity;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Gradient header
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primaryDark,
                  color.withValues(alpha: 0.9)
                ],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white, size: 20),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
                    child: Row(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                                color: Colors.white.withValues(alpha: 0.3),
                                width: 1.5),
                          ),
                          child:
                              Icon(icon, color: Colors.white, size: 30),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(widget.medicine.name,
                                  style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      height: 1.2)),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.white
                                          .withValues(alpha: 0.2),
                                      borderRadius:
                                          BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                        widget.medicine.category,
                                        style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600)),
                                  ),
                                  const SizedBox(width: 8),
                                  Text('/ ${widget.medicine.unit}',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.white
                                              .withValues(alpha: 0.7))),
                                ],
                              ),
                              if (widget.medicine.manufacturer.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(widget.medicine.manufacturer,
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.white
                                            .withValues(alpha: 0.65))),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Scrollable content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info tiles
                  Row(
                    children: [
                      _InfoTile(
                          icon: Icons.sell_rounded,
                          label: 'Unit Price',
                          value:
                              'Rs. ${widget.medicine.price.toStringAsFixed(0)}',
                          color: AppColors.primary),
                      const SizedBox(width: 12),
                      _InfoTile(
                          icon: Icons.inventory_2_rounded,
                          label: 'Form',
                          value: widget.medicine.unit,
                          color: color),
                      if (widget.medicine.packSize > 1) ...[
                        const SizedBox(width: 12),
                        _InfoTile(
                            icon: Icons.grid_view_rounded,
                            label: 'Pack',
                            value: '${widget.medicine.packSize}',
                            color: AppColors.textMedium),
                      ] else ...[
                        const SizedBox(width: 12),
                        _InfoTile(
                            icon: Icons.category_rounded,
                            label: 'Type',
                            value: widget.medicine.category.split(' ').first,
                            color: AppColors.textMedium),
                      ],
                    ],
                  ),

                  // Description
                  if (widget.medicine.description.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: Text(widget.medicine.description,
                          style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textMedium,
                              height: 1.5)),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Quantity
                  const Text('Select Quantity',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark)),
                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.divider),
                      boxShadow: AppTheme.cardShadow,
                    ),
                    child: Row(
                      children: [
                        _QtyBtn(
                            icon: Icons.remove_rounded,
                            onTap: _decrement,
                            enabled: _quantity > 1),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            children: [
                              SizedBox(
                                width: 80,
                                child: TextField(
                                  controller: _qtyCtrl,
                                  textAlign: TextAlign.center,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  onChanged: _onQtyChanged,
                                  style: const TextStyle(
                                      fontSize: 30,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textDark),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    filled: false,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                ),
                              ),
                              Text('${widget.medicine.unit}(s)',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textLight)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        _QtyBtn(
                            icon: Icons.add_rounded,
                            onTap: _increment,
                            enabled: true),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Quick presets
                  Wrap(
                    spacing: 8,
                    children: [10, 25, 50, 100, 200].map((qty) {
                      final selected = _quantity == qty;
                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _quantity = qty;
                            _qtyCtrl.text = qty.toString();
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primary
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.divider,
                                width: 1.5),
                          ),
                          child: Text('$qty',
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: selected
                                      ? Colors.white
                                      : AppColors.textMedium)),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 24),

                  // Subtotal card
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      gradient: AppTheme.accentGradient,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Order Subtotal',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white70,
                                      fontWeight: FontWeight.w500)),
                              const SizedBox(height: 2),
                              Text(
                                  '$_quantity × Rs. ${widget.medicine.price.toStringAsFixed(0)}',
                                  style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.white
                                          .withValues(alpha: 0.85))),
                            ],
                          ),
                        ),
                        Text('Rs. ${subtotal.toStringAsFixed(0)}',
                            style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: Colors.white)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),

      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
            20, 12, 20, MediaQuery.of(context).padding.bottom + 12),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: SizedBox(
          height: 52,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(14),
              boxShadow: AppTheme.buttonShadow,
            ),
            child: ElevatedButton.icon(
              onPressed: _addToOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              icon: Icon(
                  isInOrder
                      ? Icons.edit_rounded
                      : Icons.add_shopping_cart_rounded,
                  size: 18),
              label: Text(isInOrder ? 'Update Order' : 'Add to Order',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700)),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 6),
            Text(value,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(
                    fontSize: 10, color: AppColors.textLight)),
          ],
        ),
      ),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;

  const _QtyBtn(
      {required this.icon, required this.onTap, required this.enabled});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: enabled ? AppColors.primary : AppColors.dividerLight,
          borderRadius: BorderRadius.circular(14),
          boxShadow: enabled ? AppTheme.buttonShadow : [],
        ),
        child: Icon(icon,
            color: enabled ? Colors.white : AppColors.textHint,
            size: 22),
      ),
    );
  }
}
