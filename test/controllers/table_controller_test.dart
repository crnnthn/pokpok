import 'package:client/controllers/game_controller.dart';
import 'package:client/controllers/game_runner.dart';
import 'package:client/controllers/table_controller.dart';
import 'package:client/models/deck.dart';
import 'package:client/models/game_config.dart';
import 'package:client/models/game_phase.dart';
import 'package:client/models/player.dart';
import 'package:client/models/player_action.dart';
import 'package:client/models/playing_card.dart';
import 'package:client/models/seat_showdown.dart';
import 'package:client/models/suit.dart';
import 'package:flutter_test/flutter_test.dart';

const _config = GameConfig(
  name: 'Test',
  maxPlayers: 6,
  startingStack: 1000,
  smallBlind: 10,
  bigBlind: 20,
);

// Cartes dans l'ordre du tirage. Le dealer est le joueur (siège 0) :
// la distribution commence par Luna (petite blind), puis Eli, puis le joueur.
const _cards = [
  // Première carte de chacun
  PlayingCard(2, Suit.clubs), // Luna
  PlayingCard(13, Suit.clubs), // Eli
  PlayingCard(14, Suit.spades), // Joueur
  // Seconde carte de chacun
  PlayingCard(7, Suit.diamonds), // Luna : carte haute Dame
  PlayingCard(9, Suit.diamonds), // Eli : carte haute Roi
  PlayingCard(14, Suit.hearts), // Joueur : paire d'As
  // Flop, turn, river
  PlayingCard(3, Suit.spades),
  PlayingCard(5, Suit.diamonds),
  PlayingCard(11, Suit.clubs),
  PlayingCard(8, Suit.hearts),
  PlayingCard(12, Suit.diamonds),
];

// Table à 3 joueurs avec le paquet truqué
TableController makeTable({bool pedagogic = true}) {
  final game = GameController(
    config: _config,
    players: [
      Player(id: 0, name: 'Joueur', emoji: '🦊', stack: 1000, isHuman: true),
      Player(id: 1, name: 'Luna', emoji: '🐸', stack: 1000),
      Player(id: 2, name: 'Eli', emoji: '😈', stack: 1000),
    ],
    initialDealer: 2,
    deckBuilder: () => Deck.fromCards(_cards),
  );
  return TableController(
    game: game,
    runner: GameRunner(game: game),
    pedagogic: pedagogic,
  );
}

// Tout le monde suit ou checke jusqu'au showdown
void playToShowdown(GameController game) {
  while (game.phase != GamePhase.showdown) {
    final p = game.currentPlayer!;
    game.act(
      game.toCall(p) == 0
          ? const PlayerAction.check()
          : const PlayerAction.callBet(),
    );
  }
}

void main() {
  test('au début de la main, le joueur doit parler et voit ses options', () {
    final table = makeTable();
    addTearDown(table.dispose);
    table.game.startHand();

    expect(table.isHeroTurn, isTrue);

    final options = table.turnOptions!;
    expect(options.stack, 1000);
    expect(options.toCall, 20);
    expect(options.currentBet, 20);
    expect(options.minRaiseTo, 40);
    expect(options.pot, 30);
    expect(options.step, 10);
  });

  test('les rôles sont attribués aux bons sièges', () {
    final table = makeTable();
    addTearDown(table.dispose);
    table.game.startHand();
    final players = table.game.players;

    expect(table.isDealer(players[0]), isTrue);
    expect(table.isSmallBlind(players[1]), isTrue);
    expect(table.isBigBlind(players[2]), isTrue);
    expect(table.isTurn(players[0]), isTrue);
    expect(table.isTurn(players[1]), isFalse);
    expect(table.opponents.map((p) => p.name), ['Luna', 'Eli']);
  });

  test('une action hors de son tour est ignorée', () {
    final table = makeTable();
    addTearDown(table.dispose);
    final game = table.game..startHand();

    table.act(const PlayerAction.callBet());
    expect(game.actionCount, 1);
    expect(table.isHeroTurn, isFalse);
    expect(table.turnOptions, isNull);

    // C'est à Luna : l'action du joueur ne doit rien changer
    table.act(const PlayerAction.fold());
    expect(game.actionCount, 1);
    expect(game.players[1].folded, isFalse);
  });

  test('le nom de la main du joueur dépend du mode pédagogique', () {
    final table = makeTable();
    addTearDown(table.dispose);
    table.game.startHand();
    expect(table.heroHandName, 'Paire');

    table.pedagogic = false;
    expect(table.heroHandName, isNull);
  });

  test('le bandeau donne un conseil, ou rien hors mode pédagogique', () {
    final table = makeTable();
    addTearDown(table.dispose);
    table.game.startHand();

    expect(table.banner!.message, contains('Pré-flop'));
    expect(table.banner!.isResult, isFalse);

    table.pedagogic = false;
    expect(table.banner, isNull);
  });

  test('un joueur couché le voit dans le bandeau et le panneau', () {
    final table = makeTable();
    addTearDown(table.dispose);
    table.game.startHand();

    table.act(const PlayerAction.fold());

    expect(table.banner!.message, contains('couché'));
    expect(table.heroStatusText, 'Couché');
    expect(table.heroHandName, isNull);
  });

  test('au showdown, chaque siège affiche son résultat à son tour', () {
    final table = makeTable();
    addTearDown(table.dispose);
    final game = table.game..startHand();
    final [hero, luna, eli] = game.players;

    playToShowdown(game);
    expect(table.showdownOf(luna), isNull);
    expect(table.banner!.message, contains('Showdown'));

    // Luna montre sa main en premier
    game.revealNextHand();
    expect(table.showdownOf(luna)!.result, SeatResult.leading);
    expect(table.showdownOf(luna)!.handLabel, 'Carte haute');

    // Eli la bat
    game.revealNextHand();
    expect(table.showdownOf(luna)!.result, SeatResult.beaten);
    expect(table.showdownOf(eli)!.result, SeatResult.leading);

    // Le joueur gagne le pot de 3 × 20
    game.revealNextHand();
    expect(table.showdownOf(eli)!.result, SeatResult.beaten);
    expect(table.showdownOf(hero)!.result, SeatResult.winner);
    expect(table.showdownOf(hero)!.resultText, 'Gagne 60');

    expect(table.banner!.isResult, isTrue);
    expect(table.banner!.message, '**Tu gagnes 60** avec la main « Paire ».');
  });

  test('le joueur resté seul peut choisir de montrer sa main', () async {
    final table = makeTable();
    addTearDown(table.dispose);
    final game = table.game..startHand();

    // Le joueur relance, les deux autres se couchent
    table.act(const PlayerAction.raiseTo(60));
    game.act(const PlayerAction.fold());
    game.act(const PlayerAction.fold());
    expect(game.handFinished, isTrue);

    final waiting = table.waitForShowChoice();
    expect(table.canChooseToShow, isTrue);

    table.chooseToShow(true);
    await waiting;

    expect(table.canChooseToShow, isFalse);
    expect(game.reveals.single.player, table.hero);
    expect(
      table.banner!.message,
      '**Tu gagnes 90** : tous les autres se sont couchés.',
    );
  });
}
