import 'order_item.dart';

enum OrderStatus { pending, confirmed, dispatched, delivered, cancelled }

extension OrderStatusExt on OrderStatus {
  String get label => name[0].toUpperCase() + name.substring(1);
  String get value => name;

  static OrderStatus fromString(String s) =>
      OrderStatus.values.firstWhere((e) => e.name == s, orElse: () => OrderStatus.pending);
}

class Order {
  final int? id;
  final String userId;
  final int? customerId;
  final String storeName;
  final String invoiceNo;
  final OrderStatus status;
  final double totalAmount;
  final double discountTotal;
  final List<OrderItem> items;
  final String notes;
  final DateTime date;
  final String dateKey;
  final String? customerName;

  Order({
    this.id,
    required this.userId,
    this.customerId,
    required this.storeName,
    this.invoiceNo = '',
    this.status = OrderStatus.pending,
    this.totalAmount = 0,
    this.discountTotal = 0,
    required this.items,
    this.notes = '',
    required this.date,
    required this.dateKey,
    this.customerName,
  });

  double get computedTotal => items.fold(0.0, (s, i) => s + i.subtotal);
  int get totalUnits => items.fold(0, (s, i) => s + i.quantity);

  Map<String, dynamic> toJson() => {
        'store_name': storeName,
        'customer_id': customerId,
        'notes': notes,
        'discount_total': discountTotal,
        'items': items.map((i) => i.toJson()).toList(),
      };

  factory Order.fromJson(Map<String, dynamic> json, List<OrderItem> items) => Order(
        id: json['id'] as int?,
        userId: json['user_id'] as String? ?? '',
        customerId: json['customer_id'] as int?,
        storeName: json['store_name'] as String? ?? '',
        invoiceNo: json['invoice_no'] as String? ?? '',
        status: OrderStatusExt.fromString(json['status'] as String? ?? 'pending'),
        totalAmount: double.tryParse(json['total_amount']?.toString() ?? '') ?? 0,
        discountTotal: double.tryParse(json['discount_total']?.toString() ?? '') ?? 0,
        items: items,
        notes: json['notes'] as String? ?? '',
        date: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
            : DateTime.now(),
        dateKey: json['date_key'] as String? ?? '',
        customerName: json['customer_name'] as String?,
      );
}
