// Message du bandeau d'information de la table
class TableBanner {
  const TableBanner(this.message, {this.isResult = false});

  final String message;
  final bool isResult;
}
