import 'expense.dart';

/// What one turn did, so the app can check the model's work.
///
/// A receipt arrives as a dozen separate tool calls with no connection
/// between them. Collecting them lets us do two things the model cannot be
/// trusted to do itself: refuse a line twice, and compare the lines against
/// the total printed on the receipt.
class ReceiptTurn {
  final List<Expense> saved = [];
  final List<String> skipped = [];

  double get sum => saved.fold(0, (s, e) => s + e.amount);

  bool alreadyHave(String item, double amount) => saved.any((e) =>
      e.item.toLowerCase() == item.toLowerCase() &&
      (e.amount - amount).abs() < 0.005);
}
