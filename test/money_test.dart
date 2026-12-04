import 'package:flutter_test/flutter_test.dart';
import 'package:tally/expenses/money.dart';

void main() {
  test('whole numbers lose the decimal', () => expect(rs(450), 'Rs 450'));
  test('pennies are kept', () => expect(rs(87.61), 'Rs 87.61'));
  test('thousands are grouped', () => expect(rs(1304), 'Rs 1,304'));
  test('and keep grouping', () => expect(rs(1234567), 'Rs 1,234,567'));
  test('grouping does not touch the decimals', () =>
      expect(rs(1304.5), 'Rs 1,304.50'));
  test('zero reads as zero', () => expect(rs(0), 'Rs 0'));
}
