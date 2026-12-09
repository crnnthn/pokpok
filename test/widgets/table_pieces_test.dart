import 'package:client/models/playing_card.dart';
import 'package:client/models/suit.dart';
import 'package:client/widgets/info_banner.dart';
import 'package:client/widgets/playing_card_widget.dart';
import 'package:client/widgets/table_center.dart';
import 'package:client/widgets/table_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Largeur confortable : la police des tests est plus large qu'Inter
Future<void> pumpPiece(WidgetTester tester, Widget piece) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: Center(child: SizedBox(width: 500, child: piece)),
    ),
  ),
);

void main() {
  testWidgets('l\'en-tête affiche la salle et réagit aux boutons', (
    tester,
  ) async {
    var back = 0;
    var menu = 0;
    await pumpPiece(
      tester,
      TableHeader(
        roomName: 'Les Amis',
        handNumber: 3,
        smallBlind: 10,
        bigBlind: 20,
        onBack: () => back++,
        onMenu: () => menu++,
      ),
    );

    expect(find.text('Les Amis'), findsOneWidget);
    expect(find.text('Main 3 · blinds 10/20'), findsOneWidget);

    await tester.tap(find.text('←'));
    await tester.tap(find.text('⋯'));
    expect(back, 1);
    expect(menu, 1);
  });

  testWidgets('le centre montre le pot, les cartes et la main du joueur', (
    tester,
  ) async {
    await pumpPiece(
      tester,
      const TableCenter(
        pot: 130,
        currentBet: 20,
        board: [
          PlayingCard(14, Suit.hearts),
          PlayingCard(13, Suit.hearts),
          PlayingCard(2, Suit.clubs),
        ],
        handName: 'Paire',
        heroBet: 20,
      ),
    );

    expect(find.text('130'), findsOneWidget);
    expect(find.text('Paire'), findsOneWidget);
    expect(find.text('+20'), findsOneWidget);

    // Cinq emplacements : trois cartes révélées et deux vides
    final cards = tester.widgetList<PlayingCardWidget>(
      find.byType(PlayingCardWidget),
    );
    expect(cards, hasLength(5));
    expect(cards.where((c) => c.card == null), hasLength(2));
  });

  testWidgets('sans main à afficher, seule la mise à zéro reste', (
    tester,
  ) async {
    await pumpPiece(
      tester,
      const TableCenter(pot: 0, currentBet: 0, board: []),
    );

    expect(find.text('Paire'), findsNothing);
    // Pot, mise et mise du joueur valent tous 0
    expect(find.text('0'), findsNWidgets(3));
  });

  testWidgets('le bandeau retire les marqueurs de gras', (tester) async {
    await pumpPiece(
      tester,
      const InfoBanner(message: 'Tu gagnes **200** : ok'),
    );

    expect(find.text('Tu gagnes 200 : ok', findRichText: true), findsOneWidget);
    expect(find.text('✦'), findsOneWidget);
  });

  testWidgets('le bandeau peut se passer de son étoile', (tester) async {
    await pumpPiece(
      tester,
      const InfoBanner(message: 'Gagné', isWinner: true, showIcon: false),
    );

    expect(find.text('✦'), findsNothing);
  });
}
