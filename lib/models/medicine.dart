class Medicine {
  final int? id;
  final String name;
  final double price;
  final String category;
  final String unit;
  final String manufacturer;
  final String description;
  final String strength;
  final int packSize;
  final int stockQty;
  final int minStockLevel;
  final double discountPercent;
  final DateTime? expiryDate;
  final String batchNo;
  final String imageUrl;
  final bool isActive;

  const Medicine({
    this.id,
    required this.name,
    required this.price,
    required this.category,
    this.unit = 'tablet',
    this.manufacturer = '',
    this.description = '',
    this.strength = '',
    this.packSize = 1,
    this.stockQty = 0,
    this.minStockLevel = 10,
    this.discountPercent = 0,
    this.expiryDate,
    this.batchNo = '',
    this.imageUrl = '',
    this.isActive = true,
  });

  double get discountedPrice =>
      discountPercent > 0 ? price * (1 - discountPercent / 100) : price;

  bool get isLowStock => stockQty <= minStockLevel;

  bool get isExpiringSoon {
    if (expiryDate == null) return false;
    return expiryDate!.difference(DateTime.now()).inDays <= 30;
  }

  bool get isExpired {
    if (expiryDate == null) return false;
    return expiryDate!.isBefore(DateTime.now());
  }

  Medicine copyWith({
    int? id,
    String? name,
    double? price,
    String? category,
    String? unit,
    String? manufacturer,
    String? description,
    String? strength,
    int? packSize,
    int? stockQty,
    int? minStockLevel,
    double? discountPercent,
    DateTime? expiryDate,
    String? batchNo,
    String? imageUrl,
    bool? isActive,
  }) =>
      Medicine(
        id: id ?? this.id,
        name: name ?? this.name,
        price: price ?? this.price,
        category: category ?? this.category,
        unit: unit ?? this.unit,
        manufacturer: manufacturer ?? this.manufacturer,
        description: description ?? this.description,
        strength: strength ?? this.strength,
        packSize: packSize ?? this.packSize,
        stockQty: stockQty ?? this.stockQty,
        minStockLevel: minStockLevel ?? this.minStockLevel,
        discountPercent: discountPercent ?? this.discountPercent,
        expiryDate: expiryDate ?? this.expiryDate,
        batchNo: batchNo ?? this.batchNo,
        imageUrl: imageUrl ?? this.imageUrl,
        isActive: isActive ?? this.isActive,
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
        'price': price,
        'category': category,
        'unit': unit,
        'manufacturer': manufacturer,
        'description': description,
        'strength': strength,
        'pack_size': packSize,
        'stock_qty': stockQty,
        'min_stock_level': minStockLevel,
        'discount_percent': discountPercent,
        'expiry_date': expiryDate?.toIso8601String().split('T')[0],
        'batch_no': batchNo,
        'image_url': imageUrl,
        'is_active': isActive ? 1 : 0,
      };

  factory Medicine.fromJson(Map<String, dynamic> json) => Medicine(
        id: json['id'] as int?,
        name: json['name'] as String? ?? '',
        price: double.tryParse(json['price']?.toString() ?? '') ?? 0,
        category: json['category'] as String? ?? 'General',
        unit: json['unit'] as String? ?? 'tablet',
        manufacturer: json['manufacturer'] as String? ?? '',
        description: json['description'] as String? ?? '',
        strength: json['strength'] as String? ?? '',
        packSize: (json['pack_size'] as num?)?.toInt() ?? 1,
        stockQty: (json['stock_qty'] as num?)?.toInt() ?? 0,
        minStockLevel: (json['min_stock_level'] as num?)?.toInt() ?? 10,
        discountPercent: double.tryParse(json['discount_percent']?.toString() ?? '') ?? 0,
        expiryDate: json['expiry_date'] != null
            ? DateTime.tryParse(json['expiry_date'].toString())
            : null,
        batchNo: json['batch_no'] as String? ?? '',
        imageUrl: json['image_url'] as String? ?? '',
        isActive: (json['is_active'] == 1 || json['is_active'] == true),
      );
}
