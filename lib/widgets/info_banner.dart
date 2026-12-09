import 'package:client/theme/app_colors.dart';
import 'package:client/theme/app_surfaces.dart';
import 'package:flutter/material.dart';

// Bandeau d'information : conseil, résultat de la main...
class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.message,
    this.isWinner = false,
    this.showIcon = true,
  });

  final String message;
  final bool isWinner;
  final bool showIcon;

  static const _text = Color(0xFFD6D6DA);
  static const _border = Color(0xFF1D1D20);

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withNoTextScaling(
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 62),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: isWinner ? AppSurfaces.accentDark : AppSurfaces.surface1,
          border: Border.all(color: isWinner ? AppColors.primary : _border),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            if (showIcon)
              const Text(
                '✦',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  height: 1.45,
                  color: AppColors.primary,
                ),
              ),
            Expanded(
              child: Text.rich(
                TextSpan(children: _buildSpans()),
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: _text,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<TextSpan> _buildSpans() {
    final parts = message.split('**');

    return [
      for (var i = 0; i < parts.length; i++)
        TextSpan(
          text: parts[i],
          style: i.isOdd
              ? const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                )
              : null,
        ),
    ];
  }
}
