/// One thing you spent money on.
class Expense {
  const Expense({required this.amount, required this.item, required this.at});

  final double amount;
  final String item;
  final DateTime at;

  /// Money, written the way people write it rather than the way doubles
  /// print: 450 not 450.0, and 12.50 not 12.5.
  String get money => amount == amount.roundToDouble()
      ? amount.toStringAsFixed(0)
      : amount.toStringAsFixed(2);

  Map<String, dynamic> toJson() =>
      {'amount': amount, 'item': item, 'at': at.toIso8601String()};

  /// Returns null on a row it cannot read, so one bad line never costs you
  /// the whole ledger.
  static Expense? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final amount = (raw['amount'] as num?)?.toDouble();
    final item = raw['item'];
    final at = DateTime.tryParse('${raw['at']}');
    if (amount == null || amount <= 0 || item is! String ||
        item.trim().isEmpty || at == null) {
      return null;
    }
    return Expense(amount: amount, item: item.trim(), at: at);
  }
}
