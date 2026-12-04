import 'package:flutter_test/flutter_test.dart';
import 'package:tally/expenses/expense.dart';
import 'package:tally/expenses/expense_tools.dart';
import 'package:tally/expenses/receipt_turn.dart';

void main() {
  // Every one of these came off a real receipt. The model cannot tell a
  // purchase from arithmetic about purchases, so this list is the app's job.
  group('summary rows the model tries to save as purchases', () {
    for (final line in [
      'GRAND TOTAL', 'Grand Total', 'grand total',
      'SubTotal', 'SUB TOTAL', 'Subtotal',
      'Total', 'TOTAL', 'Total Items', 'TOTAL ITEMS 6', 'Items',
      'Amount', 'Amount Due', 'Balance', 'Change', 'Cash', 'Paid',
      'Qty', 'Bill No', 'PAN NO', 'Invoice', 'Round Off',
      'No of Guests', 'Table', '', '   ', 'GRAND TOTAL :',
    ]) {
      test('rejects "$line"', () {
        expect(ExpenseTools.isSummaryLine(line), isTrue);
      });
    }
  });

  group('real purchases, which must survive', () {
    for (final line in [
      'VAT', 'Tax', 'Service Charge',
      'CHICKEN MOMO STE', 'COKE', 'KINLEY WATER 500', 'SPRITE',
      'VEG MOMO STEAM', 'coffee', 'Totally Chocolate Cake',
    ]) {
      test('keeps "$line"', () {
        expect(ExpenseTools.isSummaryLine(line), isFalse);
      });
    }
  });

  group('reading an amount off a model that is improvising', () {
    test('a plain number', () => expect(ExpenseTools.parseAmount(450), 450));
    test('a number as a string',
        () => expect(ExpenseTools.parseAmount('450'), 450));
    test('with a currency prefix',
        () => expect(ExpenseTools.parseAmount('Rs. 450'), 450));
    test('with thousands separators',
        () => expect(ExpenseTools.parseAmount('1,280'), 1280));
    test('with trailing zeros',
        () => expect(ExpenseTools.parseAmount('87.61'), 87.61));
    test('nothing readable is null, never a guess',
        () => expect(ExpenseTools.parseAmount('abc'), isNull));
    test('empty is null', () => expect(ExpenseTools.parseAmount(''), isNull));
    test('zero is null', () => expect(ExpenseTools.parseAmount(0), isNull));
    test('negative is null',
        () => expect(ExpenseTools.parseAmount(-5), isNull));
  });

  group('the same line arriving twice in one receipt', () {
    test('is spotted', () {
      final turn = ReceiptTurn()
        ..saved.add(Expense(amount: 87.61, item: 'COKE', at: DateTime(2026)));
      expect(turn.alreadyHave('coke', 87.61), isTrue);
      expect(turn.alreadyHave('COKE', 87.61), isTrue);
    });
    test('but two genuinely different lines are not', () {
      final turn = ReceiptTurn()
        ..saved.add(Expense(amount: 87.61, item: 'COKE', at: DateTime(2026)));
      expect(turn.alreadyHave('SPRITE', 87.61), isFalse);
      expect(turn.alreadyHave('COKE', 43.36), isFalse);
    });
    test('and the running sum is what the app checks against', () {
      final turn = ReceiptTurn()
        ..saved.add(Expense(amount: 300, item: 'MOMO', at: DateTime(2026)))
        ..saved.add(Expense(amount: 98.25, item: 'VAT', at: DateTime(2026)));
      expect(turn.sum, closeTo(398.25, 0.001));
    });
  });
}
