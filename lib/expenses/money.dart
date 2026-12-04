/// Money, written the way a receipt writes it.
///
/// One place for this so the ledger, the totals and the model's confirmations
/// can never disagree about how a number looks.
String rs(num amount) {
  final whole = amount == amount.roundToDouble();
  final s = whole ? amount.toStringAsFixed(0) : amount.toStringAsFixed(2);
  final parts = s.split('.');
  final digits = parts.first;
  // Group in thousands: 1304 -> 1,304
  final grouped = digits.replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (m) => '${m[1]},',
  );
  return 'Rs $grouped${parts.length > 1 ? '.${parts[1]}' : ''}';
}
