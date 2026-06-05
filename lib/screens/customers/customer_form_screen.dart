import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/customer.dart';
import '../../providers/customer_provider.dart';
import '../../utils/app_theme.dart';

class CustomerFormScreen extends StatefulWidget {
  final Customer? customer;
  const CustomerFormScreen({super.key, this.customer});

  @override
  State<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends State<CustomerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;

  final _name          = TextEditingController();
  final _phone         = TextEditingController();
  final _address       = TextEditingController();
  final _city          = TextEditingController();
  final _contactPerson = TextEditingController();
  final _creditLimit   = TextEditingController();
  final _notes         = TextEditingController();

  bool get _isEdit => widget.customer != null;

  @override
  void initState() {
    super.initState();
    final c = widget.customer;
    if (c != null) {
      _name.text          = c.name;
      _phone.text         = c.phone;
      _address.text       = c.address;
      _city.text          = c.city;
      _contactPerson.text = c.contactPerson;
      _creditLimit.text   = c.creditLimit > 0 ? c.creditLimit.toStringAsFixed(0) : '';
      _notes.text         = c.notes;
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _address, _city, _contactPerson, _creditLimit, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final data = {
      'name':           _name.text.trim(),
      'phone':          _phone.text.trim(),
      'address':        _address.text.trim(),
      'city':           _city.text.trim(),
      'contact_person': _contactPerson.text.trim(),
      'credit_limit':   double.tryParse(_creditLimit.text) ?? 0,
      'notes':          _notes.text.trim(),
    };

    final prov = context.read<CustomerProvider>();
    final result = _isEdit
        ? await prov.updateCustomer(widget.customer!.id!, data)
        : await prov.createCustomer(data);

    setState(() => _saving = false);
    if (mounted) {
      if (result != null) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_isEdit ? 'Customer updated' : 'Customer added'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(prov.error.isNotEmpty ? prov.error : 'Failed to save'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ));
      }
    }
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
              background: Container(decoration: const BoxDecoration(gradient: AppTheme.headerGradient)),
              title: Text(_isEdit ? 'Edit Customer' : 'Add Customer',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18)),
              centerTitle: false,
            ),
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close_rounded, color: Colors.white),
            ),
            actions: [
              if (_saving)
                const Padding(padding: EdgeInsets.all(16),
                    child: SizedBox(width: 20, height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)))
              else
                TextButton(
                  onPressed: _save,
                  child: const Text('Save',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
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
                    _Card(title: 'Store / Customer Info', children: [
                      _Field(ctrl: _name, label: 'Store / Customer Name *',
                          hint: 'e.g. Al-Shifa Pharmacy',
                          validator: (v) => v!.trim().isEmpty ? 'Name is required' : null),
                      _Field(ctrl: _phone, label: 'Phone Number',
                          hint: 'e.g. 0300-1234567',
                          keyboardType: TextInputType.phone),
                      _Field(ctrl: _contactPerson, label: 'Contact Person',
                          hint: 'e.g. Mr. Hasan'),
                    ]),
                    const SizedBox(height: 12),
                    _Card(title: 'Location', children: [
                      _Field(ctrl: _city, label: 'City', hint: 'e.g. Lahore'),
                      _Field(ctrl: _address, label: 'Address', hint: 'Street, area…', maxLines: 2),
                    ]),
                    const SizedBox(height: 12),
                    _Card(title: 'Credit & Notes', children: [
                      _Field(
                        ctrl: _creditLimit,
                        label: 'Credit Limit (Rs.)',
                        hint: '0',
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v != null && v.isNotEmpty && double.tryParse(v) == null) {
                            return 'Enter a valid amount';
                          }
                          return null;
                        },
                      ),
                      _Field(ctrl: _notes, label: 'Notes', hint: 'Any additional info…', maxLines: 3),
                    ]),
                    const SizedBox(height: 28),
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
                              : Text(_isEdit ? 'Update Customer' : 'Add Customer',
                                  style: const TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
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

class _Card extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Card({required this.title, required this.children});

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
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w700,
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
