// lib/models/medicine.dart
// Model representing a medicine product

class Medicine {
  final String id;
  final String name;
  final double price;
  final String category;
  final String unit; // e.g. "tablet", "syrup", "injection"

  const Medicine({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    this.unit = 'tablet',
  });
}
