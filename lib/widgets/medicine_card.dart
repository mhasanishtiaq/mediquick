// lib/widgets/medicine_card.dart
// Card widget for displaying a medicine in the list

import 'package:flutter/material.dart';
import '../models/medicine.dart';
import '../utils/app_theme.dart';

class MedicineCard extends StatelessWidget {
  final Medicine medicine;
  final bool isInOrder;
  final VoidCallback onTap;

  const MedicineCard({
    super.key,
    required this.medicine,
    required this.isInOrder,
    required this.onTap,
  });

  // Return an icon based on category
  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'antibiotic':
        return Icons.biotech_rounded;
      case 'analgesic':
      case 'anti-inflammatory':
        return Icons.healing_rounded;
      case 'antidiabetic':
        return Icons.monitor_heart_rounded;
      case 'antacid':
        return Icons.local_pharmacy_rounded;
      case 'supplement':
        return Icons.spa_rounded;
      case 'respiratory':
        return Icons.air_rounded;
      case 'hypertension':
      case 'diuretic':
        return Icons.favorite_rounded;
      case 'antihistamine':
        return Icons.masks_rounded;
      case 'topical':
        return Icons.medication_liquid_rounded;
      default:
        return Icons.medication_rounded;
    }
  }

  Color _categoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'antibiotic':
        return const Color(0xFF7C3AED);
      case 'analgesic':
      case 'anti-inflammatory':
        return const Color(0xFFDC2626);
      case 'antidiabetic':
        return const Color(0xFF0891B2);
      case 'antacid':
        return const Color(0xFF059669);
      case 'supplement':
        return const Color(0xFF16A34A);
      case 'respiratory':
        return const Color(0xFF2563EB);
      case 'hypertension':
      case 'diuretic':
        return const Color(0xFFE11D48);
      case 'antihistamine':
        return const Color(0xFFD97706);
      case 'topical':
        return const Color(0xFF0D9488);
      default:
        return AppTheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final catColor = _categoryColor(medicine.category);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(
          horizontal: AppTheme.spacingMD,
          vertical: AppTheme.spacingXS + 2,
        ),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          border: Border.all(
            color: isInOrder ? AppTheme.primary : AppTheme.divider,
            width: isInOrder ? 2 : 1.5,
          ),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingMD),
          child: Row(
            children: [
              // Icon badge
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: catColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                ),
                child: Icon(
                  _categoryIcon(medicine.category),
                  color: catColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppTheme.spacingMD),

              // Name & category
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      medicine.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: catColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            medicine.category,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: catColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '/ ${medicine.unit}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Price & cart indicator
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Rs. ${medicine.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (isInOrder)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.success.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Added ✓',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.success,
                        ),
                      ),
                    )
                  else
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppTheme.textHint,
                      size: 18,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
