import 'package:client/theme/app_colors.dart';
import 'package:client/theme/app_radius.dart';
import 'package:client/theme/app_texts_sizes.dart';
import 'package:flutter/material.dart';

class EmojieCard extends StatelessWidget {
  final String emoji;
  final bool isSelected;
  final VoidCallback onPressed;

  const EmojieCard({
    super.key,
    required this.emoji,
    required this.onPressed,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.all(8),
        backgroundColor: isSelected
          ? AppColors.primaryTransparent
          : AppColors.card,
        side: BorderSide(
          color: isSelected
              ? AppColors.primary
              : Colors.transparent,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
      ),
      child: Text(
        emoji,
        style: const TextStyle(fontSize: AppTextSizes.title),
      ),
    );
  }
}
