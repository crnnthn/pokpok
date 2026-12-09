import 'package:client/theme/app_colors.dart';
import 'package:flutter/material.dart';

// Nom du salon, menu et retour
class TableHeader extends StatelessWidget {
  const TableHeader({
    super.key,
    required this.roomName,
    required this.handNumber,
    required this.smallBlind,
    required this.bigBlind,
    required this.onBack,
    this.onMenu,
  });

  final String roomName;

  final int handNumber;
  final int smallBlind;
  final int bigBlind;

  final VoidCallback onBack;

  // Sans menu (tutoriel)
  final VoidCallback? onMenu;

  static const double _height = 36;

  @override
  Widget build(BuildContext context) {
    final menu = onMenu;

    return MediaQuery.withNoTextScaling(
      child: SizedBox(
        height: _height,
        child: Row(
          children: [
            _circleButton('←', onBack),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    roomName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                      color: AppColors.text,
                    ),
                  ),
                  Text(
                    'Main $handNumber · blinds $smallBlind/$bigBlind',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.3,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            if (menu != null)
              _circleButton('⋯', menu)
            else
              const SizedBox(width: _height),
          ],
        ),
      ),
    );
  }

  // Bouton rond contenant un symbole
  Widget _circleButton(String glyph, VoidCallback onTap) {
    return SizedBox(
      width: _height,
      height: _height,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Center(
          child: Text(
            glyph,
            style: const TextStyle(fontSize: 20, color: AppColors.text),
          ),
        ),
      ),
    );
  }
}
