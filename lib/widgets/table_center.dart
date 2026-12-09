import 'package:client/models/playing_card.dart';
import 'package:client/theme/app_colors.dart';
import 'package:client/theme/app_surfaces.dart';
import 'package:client/widgets/playing_card_widget.dart';
import 'package:client/widgets/table_pill.dart';
import 'package:flutter/material.dart';

// Centre de la table : pot, mise, cartes communes, main du joueur
class TableCenter extends StatelessWidget {
  const TableCenter({
    super.key,
    required this.pot,
    required this.currentBet,
    required this.board,
    this.handName,
    this.heroBet = 0,
  });

  // Jetons dans le pot
  final int pot;

  // Mise la plus haute
  final int currentBet;

  // Catrtes communes révélées
  final List<PlayingCard> board;

  // Nom de la meilleure main du joueur
  final String? handName;

  // Jetons déjà misés par le joueur sur ce tour
  final int heroBet;

  static const int _slots = 5;

  static const double _step = 54;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withNoTextScaling(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              TablePill(
                label: 'Pot',
                value: '$pot',
                valueColor: AppColors.primary,
              ),
              TablePill(
                label: 'Mise',
                value: '$currentBet',
                valueColor: AppColors.text,
              ),
            ],
          ),
          _buildBoard(),
          _buildHandRow(),
        ],
      ),
    );
  }

  // Emplacements des cartes
  Widget _buildBoard() {
    const standard = CardSize.standard;

    return SizedBox(
      width: _step * (_slots - 1) + standard.width,
      height: standard.height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < _slots; i++)
            Positioned(
              left: i * _step,
              child: i < board.length
                  ? PlayingCardWidget(card: board[i])
                  : const PlayingCardWidget.empty(),
            ),
        ],
      ),
    );
  }

  // Nom de la main à gauche et nom du joueur à droite
  Widget _buildHandRow() {
    final name = handName;

    return SizedBox(
      width: double.infinity,
      height: 36,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (name != null)
            TablePill(label: name, isLight: true, height: 32)
          else
            const SizedBox.shrink(),
          Text(
            heroBet > 0 ? "+$heroBet" : "0",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: pot > 0 ? AppColors.text : AppSurfaces.surface3,
            ),
          ),
        ],
      ),
    );
  }
}
