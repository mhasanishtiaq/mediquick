import 'medicine.dart';

class OrderItem {
  final int? id;
  final Medicine medicine;
  int quantity;
  final double unitPrice;

  OrderItem({
    this.id,
    required this.medicine,
    required this.quantity,
    double? unitPrice,
  }) : unitPrice = unitPrice ?? medicine.discountedPrice;

  double get subtotal => unitPrice * quantity;

  Map<String, dynamic> toJson() => {
        'medicine_id': medicine.id,
        'quantity': quantity,
        'unit_price': unitPrice,
        'subtotal': subtotal,
      };

  factory OrderItem.fromJson(Map<String, dynamic> json, Medicine medicine) =>
      OrderItem(
        id: json['id'] as int?,
        medicine: medicine,
        quantity: (json['quantity'] as num).toInt(),
        unitPrice: double.tryParse(json['unit_price']?.toString() ?? '') ?? 0,
      );
}
