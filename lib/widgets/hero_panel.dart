import 'package:client/models/player.dart';
import 'package:client/theme/app_colors.dart';
import 'package:client/theme/app_surfaces.dart';
import 'package:client/widgets/playing_card_widget.dart';
import 'package:flutter/material.dart';

// Bas de table : les cartes du joueur et encadré d'information
class HeroPanel extends StatelessWidget {
  const HeroPanel({
    super.key,
    required this.player,
    this.isDealer = false,
    this.isSmallBlind = false,
    this.isBigBlind = false,
    this.pedagogic = true,
    this.winChance,
    this.tieChance,
    this.statusText,
    this.onOpenGrid,
  });

  final Player player;

  // Rôle pour la main en cours
  final bool isDealer;
  final bool isSmallBlind;
  final bool isBigBlind;

  // Mode pédagogique
  final bool pedagogic;

  // Chances en pourcentage
  final int? winChance;
  final int? tieChance;

  final String? statusText;

  final VoidCallback? onOpenGrid;

  static const double _cardsWidth = 162;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withNoTextScaling(
      // Cadre d'informations
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            SizedBox(width: _cardsWidth, child: _buildCards()),
            Expanded(child: _buildBox()),
          ],
        ),
      ),
    );
  }

  // Main du joueur
  Widget _buildCards() {
    final cards = player.holeCards;
    final visible = !player.eliminated && cards.length == 2;
    const size = CardSize.hero;

    return Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 150,
        height: size.height,
        child: Stack(
          clipBehavior: Clip.none,
          children: visible
              ? [
                  Positioned(
                    left: 4,
                    child: PlayingCardWidget(
                      card: cards[0],
                      size: size,
                      dimmed: player.folded,
                    ),
                  ),
                  Positioned(
                    left: 4 + size.width - 14,
                    child: PlayingCardWidget(
                      card: cards[1],
                      size: size,
                      dimmed: player.folded,
                    ),
                  ),
                ]
              : const [
                  Positioned(
                    left: 4,
                    child: PlayingCardWidget.empty(size: size),
                  ),
                ],
        ),
      ),
    );
  }

  Widget _buildBox() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: Border.all(color: AppSurfaces.border, width: 1.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        spacing: 10,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [_buildWho(), ..._buildInfo()],
      ),
    );
  }

  // Avatar, pseudo, tapis et rôles
  Widget _buildWho() {
    final details = [
      '${player.stack}',
      if (isDealer) 'D',
      if (isSmallBlind) 'SB',
      if (isBigBlind) 'BB',
    ].join(' · ');

    return Row(
      spacing: 8,
      children: [
        Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppSurfaces.surface2,
            shape: BoxShape.circle,
          ),
          child: Text(player.emoji, style: const TextStyle(fontSize: 18)),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                player.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                  color: AppColors.text,
                ),
              ),
              Text(
                details,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.2,
                  color: AppColors.secondaryText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Chance de victoire, message, grille des mains
  List<Widget> _buildInfo() {
    if (!pedagogic) return [_muted('Mode pédagogique désactivé')];

    // Éliminé
    final hasHand = !player.eliminated && player.holeCards.isNotEmpty;
    if (!hasHand) return [_muted(statusText ?? '')];

    final win = winChance;
    final tie = tieChance;
    return [
      win != null && tie != null
          ? _buildChances(win, tie)
          : _muted(statusText ?? '…'),
      _buildGridButton(),
    ];
  }

  // Victoire en orange, égalité en blanc
  Widget _buildChances(int win, int tie) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _chance('Victoire', win, AppColors.primary),
        _chance('Égalité', tie, AppColors.text),
      ],
    );
  }

  Widget _chance(String label, int percent, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$percent%',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.secondaryText),
        ),
      ],
    );
  }

  Widget _buildGridButton() {
    return Material(
      color: AppSurfaces.surface1,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onOpenGrid,
        borderRadius: BorderRadius.circular(8),
        child: const Padding(
          padding: EdgeInsets.all(4),
          child: Text(
            '▦ Grille des mains',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: AppColors.secondaryText),
          ),
        ),
      ),
    );
  }

  Widget _muted(String text) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 11.5, color: AppColors.secondaryText),
    );
  }
}
