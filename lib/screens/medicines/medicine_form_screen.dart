import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/medicine.dart';
import '../../providers/medicine_provider.dart';
import '../../utils/app_theme.dart';

class MedicineFormScreen extends StatefulWidget {
  final Medicine? medicine;
  const MedicineFormScreen({super.key, this.medicine});

  @override
  State<MedicineFormScreen> createState() => _MedicineFormScreenState();
}

class _MedicineFormScreenState extends State<MedicineFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;

  final _name = TextEditingController();
  final _price = TextEditingController();
  final _manufacturer = TextEditingController();
  final _description = TextEditingController();
  final _strength = TextEditingController();
  final _batchNo = TextEditingController();
  final _stockQty = TextEditingController();
  final _minStock = TextEditingController();
  final _discount = TextEditingController();
  final _packSize = TextEditingController();

  String _category = 'General';
  String _unit = 'tablet';
  DateTime? _expiryDate;

  bool get _isEdit => widget.medicine != null;

  static const _units = ['tablet', 'capsule', 'syrup', 'injection', 'cream', 'drops', 'inhaler', 'sachet'];
  static const _categories = [
    'Analgesic', 'Antibiotic', 'Anti-Inflammatory', 'Antihistamine',
    'Antidiabetic', 'Antacid', 'Respiratory', 'Cardiovascular',
    'Vitamins & Supplements', 'Cough & Cold', 'Antianxiety',
    'Dermatology', 'Diuretic', 'Hormonal', 'Cholesterol', 'General',
  ];

  @override
  void initState() {
    super.initState();
    final m = widget.medicine;
    if (m != null) {
      _name.text = m.name;
      _price.text = m.price.toStringAsFixed(2);
      _manufacturer.text = m.manufacturer;
      _description.text = m.description;
      _strength.text = m.strength;
      _batchNo.text = m.batchNo;
      _stockQty.text = m.stockQty.toString();
      _minStock.text = m.minStockLevel.toString();
      _discount.text = m.discountPercent > 0 ? m.discountPercent.toStringAsFixed(0) : '';
      _packSize.text = m.packSize.toString();
      _category = m.category;
      _unit = m.unit;
      _expiryDate = m.expiryDate;
    } else {
      _stockQty.text = '100';
      _minStock.text = '10';
      _packSize.text = '1';
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _price, _manufacturer, _description, _strength,
        _batchNo, _stockQty, _minStock, _discount, _packSize]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final data = {
      'name': _name.text.trim(),
      'price': double.parse(_price.text),
      'category': _category,
      'unit': _unit,
      'manufacturer': _manufacturer.text.trim(),
      'description': _description.text.trim(),
      'strength': _strength.text.trim(),
      'pack_size': int.tryParse(_packSize.text) ?? 1,
      'stock_qty': int.tryParse(_stockQty.text) ?? 0,
      'min_stock_level': int.tryParse(_minStock.text) ?? 10,
      'discount_percent': double.tryParse(_discount.text) ?? 0,
      'expiry_date': _expiryDate != null ? DateFormat('yyyy-MM-dd').format(_expiryDate!) : null,
      'batch_no': _batchNo.text.trim(),
      'is_active': 1,
    };
    final prov = context.read<MedicineProvider>();
    final result = _isEdit
        ? await prov.updateMedicine(widget.medicine!.id!, data)
        : await prov.createMedicine(data);
    setState(() => _saving = false);
    if (mounted) {
      if (result != null) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_isEdit ? 'Medicine updated' : 'Medicine created'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(prov.error.isNotEmpty ? prov.error : 'Failed to save'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ));
      }
    }
  }

  Future<void> _pickExpiry() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _expiryDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 100,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: AppTheme.headerGradient),
              ),
              title: Text(_isEdit ? 'Edit Medicine' : 'Add Medicine',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18)),
              centerTitle: false,
            ),
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close_rounded, color: Colors.white),
            ),
            actions: [
              if (_saving)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: SizedBox(width: 20, height: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                )
              else
                TextButton(
                  onPressed: _save,
                  child: const Text('Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                ),
            ],
          ),
          SliverToBoxAdapter(
            child: Form(
              key: _formKey,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _Section(title: 'Basic Information', children: [
                      _Field(ctrl: _name, label: 'Medicine Name *', hint: 'e.g. Panadol Extra',
                          validator: (v) => v!.trim().isEmpty ? 'Required' : null),
                      _Row(children: [
                        _Field(ctrl: _price, label: 'Price (Rs.) *', hint: '0.00', keyboardType: TextInputType.number,
                            validator: (v) {
                              if (v!.trim().isEmpty) return 'Required';
                              if (double.tryParse(v) == null) return 'Invalid';
                              return null;
                            }),
                        _DropField<String>(
                          label: 'Unit',
                          value: _unit,
                          items: _units,
                          itemLabel: (u) => u,
                          onChanged: (v) => setState(() => _unit = v!),
                        ),
                      ]),
                      _DropField<String>(
                        label: 'Category',
                        value: _category,
                        items: _categories,
                        itemLabel: (c) => c,
                        onChanged: (v) => setState(() => _category = v!),
                      ),
                      _Field(ctrl: _strength, label: 'Strength', hint: 'e.g. 500mg'),
                      _Field(ctrl: _manufacturer, label: 'Manufacturer', hint: 'e.g. GSK'),
                    ]),
                    const SizedBox(height: 12),
                    _Section(title: 'Stock & Pricing', children: [
                      _Row(children: [
                        _Field(ctrl: _stockQty, label: 'Stock Qty', keyboardType: TextInputType.number,
                            validator: (v) => int.tryParse(v ?? '') == null ? 'Invalid' : null),
                        _Field(ctrl: _minStock, label: 'Min Stock Alert', keyboardType: TextInputType.number,
                            validator: (v) => int.tryParse(v ?? '') == null ? 'Invalid' : null),
                      ]),
                      _Row(children: [
                        _Field(ctrl: _packSize, label: 'Pack Size', keyboardType: TextInputType.number,
                            validator: (v) => int.tryParse(v ?? '') == null ? 'Invalid' : null),
                        _Field(ctrl: _discount, label: 'Discount %', hint: '0', keyboardType: TextInputType.number),
                      ]),
                    ]),
                    const SizedBox(height: 12),
                    _Section(title: 'Additional Details', children: [
                      _Field(ctrl: _batchNo, label: 'Batch Number', hint: 'e.g. BTH-20250101'),
                      GestureDetector(
                        onTap: _pickExpiry,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.divider),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today_rounded, size: 18, color: AppColors.textLight),
                              const SizedBox(width: 10),
                              Text(
                                _expiryDate != null
                                    ? 'Expiry: ${DateFormat('dd MMM yyyy').format(_expiryDate!)}'
                                    : 'Set Expiry Date (optional)',
                                style: TextStyle(
                                    color: _expiryDate != null ? AppColors.textDark : AppColors.textHint,
                                    fontSize: 14),
                              ),
                              const Spacer(),
                              if (_expiryDate != null)
                                GestureDetector(
                                  onTap: () => setState(() => _expiryDate = null),
                                  child: const Icon(Icons.clear_rounded, size: 18, color: AppColors.textLight),
                                ),
                            ],
                          ),
                        ),
                      ),
                      _Field(ctrl: _description, label: 'Description', hint: 'Optional notes…',
                          maxLines: 3),
                    ]),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: AppTheme.buttonShadow,
                        ),
                        child: ElevatedButton(
                          onPressed: _saving ? null : _save,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: _saving
                              ? const SizedBox(width: 20, height: 20,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : Text(_isEdit ? 'Update Medicine' : 'Create Medicine',
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Form helpers ──────────────────────────────────────────────────────────────

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
          boxShadow: AppTheme.cardShadow,
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                    color: AppColors.textMedium, letterSpacing: 0.3)),
            const SizedBox(height: 14),
            ...children.map((c) => Padding(padding: const EdgeInsets.only(bottom: 12), child: c)),
          ],
        ),
      );
}

class _Field extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final String? hint;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final int maxLines;

  const _Field({
    required this.ctrl,
    required this.label,
    this.hint,
    this.keyboardType,
    this.validator,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: ctrl,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(labelText: label, hintText: hint),
      );
}

class _Row extends StatelessWidget {
  final List<Widget> children;
  const _Row({required this.children});

  @override
  Widget build(BuildContext context) => Row(
        children: children
            .expand((c) => [Expanded(child: c), const SizedBox(width: 10)])
            .take(children.length * 2 - 1)
            .toList(),
      );
}

class _DropField<T> extends StatelessWidget {
  final String label;
  final T value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T?> onChanged;

  const _DropField({
    required this.label,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<T>(
        // ignore: deprecated_member_use
        value: value,
        decoration: InputDecoration(labelText: label),
        items: items.map((i) => DropdownMenuItem(value: i, child: Text(itemLabel(i)))).toList(),
        onChanged: onChanged,
      );
}
