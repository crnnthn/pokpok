import 'package:client/theme/app_colors.dart';
import 'package:client/theme/app_surfaces.dart';
import 'package:flutter/material.dart';

// Pastille arrondie
class TablePill extends StatelessWidget {
  const TablePill({
    super.key,
    required this.label,
    this.value,
    this.valueColor,
    this.isLight = false,
    this.height = 28,
  });

  // Texte de la pastille
  final String label;

  final String? value;
  final Color? valueColor;

  // Version light mode
  final bool isLight;

  final double height;

  static const Color _darkText = Color(0xFFDDDDDD);

  @override
  Widget build(BuildContext context) {
    final textColor = isLight ? AppColors.background : _darkText;
    final amount = value;

    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: isLight ? AppColors.text : AppSurfaces.surface2,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Center(
        widthFactor: 1,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            if (amount != null) ...[
              const SizedBox(width: 6),
              Text(
                amount,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: valueColor ?? textColor,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
