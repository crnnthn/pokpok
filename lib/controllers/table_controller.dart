import 'dart:async';

import 'package:client/controllers/game_controller.dart';
import 'package:client/controllers/game_runner.dart';
import 'package:client/models/game_phase.dart';
import 'package:client/models/hand_evaluator.dart';
import 'package:client/models/hand_value.dart';
import 'package:client/models/player.dart';
import 'package:client/models/player_action.dart';
import 'package:client/models/playing_card.dart';
import 'package:client/models/seat_showdown.dart';
import 'package:client/models/table_banner.dart';
import 'package:client/models/turn_options.dart';
import 'package:flutter/material.dart';

// Prépare pour l'écran de la table ce que le moteur de jeu calcule.
class TableController extends ChangeNotifier {
  TableController({
    required this.game,
    required this.runner,
    bool pedagogic = true,
  }) : hero = game.players.firstWhere((p) => p.isHuman) {
    _pedagogic = pedagogic;
    // Chaque changement du moteur met l'interface à jour
    game.addListener(notifyListeners);
    runner.beforeNextHand = waitForShowChoice;
  }

  final GameController game;
  final GameRunner runner;

  final Player hero;

  bool _pedagogic = true;
  bool _started = false;
  bool _disposed = false;

  Completer<void>? _showChoice;

  // --- Cycle de vie ---
  void start() {
    if (_started) return;
    _started = true;
    unawaited(runner.run());
  }

  @override
  void dispose() {
    _disposed = true;
    runner.stop();
    runner.beforeNextHand = null;
    game.removeListener(notifyListeners);

    // Libère la boucle si elle attendait un joueur
    final choice = _showChoice;
    if (choice != null && !choice.isCompleted) choice.complete();
    super.dispose();
  }

  // Mode pédagogique

  bool get pedagogic => _pedagogic;

  set pedagogic(bool value) {
    if (value == _pedagogic) return;
    _pedagogic = value;
    notifyListeners();
  }

  // --- Informations générales ---

  String get roomName => game.config.name;
  int get handNumber => game.handNumber;
  int get smallBlind => game.config.smallBlind;
  int get bigBlind => game.config.bigBlind;
  int get pot => game.pot;
  List<PlayingCard> get board => game.board;
  bool get isGameOver => game.isGameOver;
  Player? get gameWinner => game.gameWinner;

  // Mise la plus haute
  int get currentBet => game.phase == GamePhase.showdown ? 0 : game.currentBet;

  // Les adversaires
  List<Player> get opponents => [
    for (final p in game.players)
      if (!identical(p, hero)) p,
  ];

  // ---- Rôles et tour de jeu ----
  int _seatOf(Player player) => game.players.indexOf(player);

  // Avant la première main
  bool isDealer(Player player) =>
      handNumber > 0 && _seatOf(player) == game.dealerIndex;
  bool isSmallBlind(Player player) => _seatOf(player) == game.smallBlindIndex;
  bool isBigBlind(Player player) => _seatOf(player) == game.bigBlindIndex;

  // Joueur qui doit parler
  bool isTurn(Player player) =>
      game.phase != GamePhase.showdown &&
      _seatOf(player) == game.currentPlayerIndex;

  // ---- Tour du joueur ----
  bool get isHeroTurn => isTurn(hero);

  int get turnId => game.actionCount;
  Duration get turnDuration => Duration(seconds: game.config.turnSeconds);

  // Action possible du joueur
  TurnOptions? get turnOptions {
    if (!isHeroTurn) return null;
    return TurnOptions(
      stack: hero.stack,
      bet: hero.bet,
      toCall: game.toCall(hero),
      currentBet: game.currentBet,
      minRaiseTo: game.minRaiseTo,
      pot: game.pot,
      step: game.config.smallBlind,
    );
  }

  // Transmettre l'action du joueur au moteur
  void act(PlayerAction action) {
    if (!isHeroTurn) return;
    game.act(action);
  }

  // ---- Panneau du joueur ----

  // Nom de la meilleure main du joueur
  String? get heroHandName {
    if (!_pedagogic ||
        hero.holeCards.isEmpty ||
        hero.folded ||
        hero.eliminated) {
      return null;
    }
    return _describeHand(hero);
  }

  // Test affiché à la place des chances de victoire
  String? get heroStatusText {
    if (hero.eliminated) return 'Spectateur';
    if (hero.folded) return 'Couché';
    return null;
  }

  // Minimum 5 cartes => évalue la main
  String _describeHand(Player player) {
    final cards = [...player.holeCards, ...game.board];
    if (cards.length >= 5) return HandEvaluator.evaluate(cards).label;

    final isPair = player.holeCards[0].rank == player.holeCards[1].rank;
    return (isPair ? HandCategory.pair : HandCategory.highCard).label;
  }

  // ---- Showdown ----

  // Ce que le siège de [player] affiche quand il montre ses cartes
  SeatShowdown? showdownOf(Player player) {
    final reveals = game.reveals;
    final index = reveals.indexWhere((r) => identical(r.player, player));
    if (index == -1) return null;

    // Joueur resté seul qui choisit de montrer sa main
    if (reveals.length == 1 && game.handFinished) {
      return SeatShowdown(handLabel: _describeHand(player));
    }

    final value = reveals[index].value;
    if (value == null) return null;

    final best = reveals
        .map((r) => r.value!)
        .reduce((a, b) => a.compareTo(b) >= 0 ? a : b);

    final SeatResult result;
    if (game.handFinished) {
      result = game.winners.contains(player)
          ? SeatResult.winner
          : SeatResult.beaten;
    } else if (value.compareTo(best) == 0) {
      final ties = reveals.where((r) => r.value!.compareTo(best) == 0).length;
      result = ties > 1 ? SeatResult.tied : SeatResult.leading;
    } else {
      result = SeatResult.beaten;
    }

    return SeatShowdown(
      handLabel: value.label,
      result: result,
      winnings: game.winnings[player.id] ?? 0,
    );
  }

  // ---- Choix du joueur resté seul ----

  // Choisir si montre sa main
  bool get canChooseToShow {
    final choice = _showChoice;
    return choice != null && !choice.isCompleted;
  }

  Future<void> waitForShowChoice() async {
    final isAlone =
        game.handFinished &&
        game.reveals.isEmpty &&
        game.winners.length == 1 &&
        identical(game.winners.first, hero);
    if (!isAlone) return;

    final choice = Completer<void>();
    _showChoice = choice;
    notifyListeners();

    // Sans réponse, main cachée
    await choice.future.timeout(const Duration(seconds: 10), onTimeout: () {});

    _showChoice = null;
    if (!_disposed) notifyListeners();
  }

  // Réponse du joueur
  void chooseToShow(bool show) {
    final choice = _showChoice;
    if (choice == null || choice.isCompleted) return;
    if (show) game.revealWinnerHand();
    choice.complete();
  }

  // ---- Bandeau d'information ----
  TableBanner? get banner {
    if (handNumber == 0) return null;

    if (game.handFinished) {
      return TableBanner(_resultMessage(), isResult: true);
    }
    if (game.phase == GamePhase.showdown) {
      return const TableBanner(
        '**Showdown** : les mains sont révélées une par une.',
      );
    }

    // Conseils affichés uniquement en mode pédagogique
    if (!_pedagogic) return null;
    if (hero.eliminated) {
      return const TableBanner(
        'Tu regardes la partie. Tu peux quitter à tout moment.',
      );
    }
    if (hero.folded) {
      return const TableBanner(
        "Tu t'es couché. Regarde la fin de la main pour apprendre.",
      );
    }
    return TableBanner(_tip());
  }

  // Résumé de la main terminée
  String _resultMessage() {
    final winners = game.winners;
    if (winners.isEmpty) return '';

    if (winners.length > 1) {
      final share = game.winnings[winners.last.id];
      return '**Égalité** : le pot est partagé ($share chacun).';
    }

    final winner = winners.first;
    final amount = game.winnings[winner.id];
    final who = identical(winner, hero) ? 'Tu gagnes' : '${winner.name} gagne';

    final reveals = game.reveals;
    if (reveals.length <= 1) {
      return '**$who $amount** : tous les autres se sont couchés.';
    }

    final value = reveals.firstWhere((r) => identical(r.player, winner)).value;
    return '**$who $amount** avec la main « ${value!.label} ».';
  }

  // Conseil adapté à la phase de jeu
  String _tip() => switch (game.phase) {
    GamePhase.preflop =>
      '**Pré-flop** : chacun a reçu 2 cartes. Les blinds lancent la mise.',
    GamePhase.flop =>
      '**Flop** : 3 cartes communes sont révélées. '
          'Combine-les avec tes 2 cartes.',
    GamePhase.turn =>
      '**Turn** : une 4ᵉ carte commune. '
          'Il reste un dernier tour après celui-ci.',
    GamePhase.river =>
      '**River** : dernière carte commune. '
          'Dernier tour de mise avant le showdown.',
    GamePhase.showdown => '',
  };
}
