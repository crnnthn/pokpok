import 'package:client/models/player.dart';
import 'package:client/models/playing_card.dart';
import 'package:client/models/suit.dart';
import 'package:client/widgets/hero_panel.dart';
import 'package:client/widgets/playing_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Joueur humain avec une paire de cœurs
Player makeHero() =>
    Player(id: 0, name: 'Joueur', emoji: '🦊', stack: 990, isHuman: true)
      ..holeCards = const [
        PlayingCard(14, Suit.hearts),
        PlayingCard(13, Suit.hearts),
      ];

// Largeur confortable : la police des tests est plus large qu'Inter
Future<void> pumpPanel(WidgetTester tester, HeroPanel panel) =>
    tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(child: SizedBox(width: 700, child: panel)),
        ),
      ),
    );

void main() {
  testWidgets('le mode pédagogique affiche les chances et la grille', (
    tester,
  ) async {
    await pumpPanel(
      tester,
      HeroPanel(player: makeHero(), winChance: 57, tieChance: 3),
    );

    expect(find.text('57%'), findsOneWidget);
    expect(find.text('3%'), findsOneWidget);
    expect(find.text('Victoire'), findsOneWidget);
    expect(find.text('Égalité'), findsOneWidget);
    expect(find.textContaining('Grille'), findsOneWidget);
    expect(find.byType(PlayingCardWidget), findsNWidgets(2));
  });

  testWidgets('sans mode pédagogique, ni chances ni grille', (tester) async {
    await pumpPanel(tester, HeroPanel(player: makeHero(), pedagogic: false));

    expect(find.text('Mode pédagogique désactivé'), findsOneWidget);
    expect(find.textContaining('Grille'), findsNothing);
  });

  testWidgets('les chances absentes sont remplacées par le texte d\'état', (
    tester,
  ) async {
    await pumpPanel(
      tester,
      HeroPanel(player: makeHero(), statusText: 'Couché'),
    );

    expect(find.text('Couché'), findsOneWidget);
    expect(find.text('Victoire'), findsNothing);
  });

  testWidgets('un joueur couché voit ses cartes grisées', (tester) async {
    await pumpPanel(tester, HeroPanel(player: makeHero()..folded = true));

    final cards = tester.widgetList<PlayingCardWidget>(
      find.byType(PlayingCardWidget),
    );
    expect(cards.every((c) => c.dimmed), isTrue);
  });

  testWidgets('un joueur éliminé n\'a plus qu\'un emplacement vide', (
    tester,
  ) async {
    await pumpPanel(
      tester,
      HeroPanel(
        player: makeHero()
          ..folded = true
          ..eliminated = true,
        statusText: 'Spectateur',
      ),
    );

    final card = tester.widget<PlayingCardWidget>(
      find.byType(PlayingCardWidget),
    );
    expect(card.card, isNull);
    expect(find.text('Spectateur'), findsOneWidget);
    expect(find.textContaining('Grille'), findsNothing);
  });

  testWidgets('le tapis et les rôles sont affichés, la grille est cliquable', (
    tester,
  ) async {
    var opened = 0;
    await pumpPanel(
      tester,
      HeroPanel(
        player: makeHero(),
        isDealer: true,
        isSmallBlind: true,
        onOpenGrid: () => opened++,
      ),
    );

    expect(find.text('990 · D · SB'), findsOneWidget);

    await tester.tap(find.textContaining('Grille'));
    expect(opened, 1);
  });
}
