class Customer {
  final int? id;
  final String userId;
  final String name;
  final String phone;
  final String address;
  final String city;
  final String contactPerson;
  final double creditLimit;
  final double balance;
  final String notes;
  final bool isActive;
  final DateTime? createdAt;

  const Customer({
    this.id,
    required this.userId,
    required this.name,
    this.phone = '',
    this.address = '',
    this.city = '',
    this.contactPerson = '',
    this.creditLimit = 0,
    this.balance = 0,
    this.notes = '',
    this.isActive = true,
    this.createdAt,
  });

  double get availableCredit => creditLimit - balance;
  bool get hasOverdue => balance > creditLimit && creditLimit > 0;

  Customer copyWith({
    int? id,
    String? userId,
    String? name,
    String? phone,
    String? address,
    String? city,
    String? contactPerson,
    double? creditLimit,
    double? balance,
    String? notes,
    bool? isActive,
    DateTime? createdAt,
  }) =>
      Customer(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        address: address ?? this.address,
        city: city ?? this.city,
        contactPerson: contactPerson ?? this.contactPerson,
        creditLimit: creditLimit ?? this.creditLimit,
        balance: balance ?? this.balance,
        notes: notes ?? this.notes,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt ?? this.createdAt,
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
        'phone': phone,
        'address': address,
        'city': city,
        'contact_person': contactPerson,
        'credit_limit': creditLimit,
        'notes': notes,
      };

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
        id: json['id'] as int?,
        userId: json['user_id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        address: json['address'] as String? ?? '',
        city: json['city'] as String? ?? '',
        contactPerson: json['contact_person'] as String? ?? '',
        creditLimit: double.tryParse(json['credit_limit']?.toString() ?? '') ?? 0,
        balance: double.tryParse(json['balance']?.toString() ?? '') ?? 0,
        notes: json['notes'] as String? ?? '',
        isActive: (json['is_active'] == 1 || json['is_active'] == true),
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'].toString())
            : null,
      );
}
