import 'package:flutter_test/flutter_test.dart';
import 'package:tally/expenses/expense.dart';

void main() {
  group('writing money the way people write it', () {
    test('a whole number loses the decimal', () {
      expect(Expense(amount: 450, item: 'coffee', at: DateTime(2026)).money,
          '450');
    });
    test('pennies are kept', () {
      expect(Expense(amount: 12.5, item: 'tea', at: DateTime(2026)).money,
          '12.50');
    });
  });

  group('a ledger line that has gone wrong', () {
    final at = '2026-12-05T09:00:00.000';
    test('round trips', () {
      final e = Expense(amount: 99, item: 'bus', at: DateTime(2026, 12, 5));
      final back = Expense.fromJson(e.toJson())!;
      expect(back.amount, 99);
      expect(back.item, 'bus');
    });
    test('a missing amount is skipped', () {
      expect(Expense.fromJson({'item': 'x', 'at': at}), isNull);
    });
    test('a zero or negative amount is skipped', () {
      expect(Expense.fromJson({'amount': 0, 'item': 'x', 'at': at}), isNull);
      expect(Expense.fromJson({'amount': -5, 'item': 'x', 'at': at}), isNull);
    });
    test('a blank item is skipped', () {
      expect(Expense.fromJson({'amount': 10, 'item': '  ', 'at': at}), isNull);
    });
    test('an unparseable date is skipped', () {
      expect(Expense.fromJson({'amount': 10, 'item': 'x', 'at': 'soon'}),
          isNull);
    });
    test('something that is not a map at all is skipped', () {
      expect(Expense.fromJson('nonsense'), isNull);
    });
  });
}
