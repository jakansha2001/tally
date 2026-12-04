import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'expense.dart';

/// Every expense, and the file they live in.
///
/// One JSON file in the app's documents directory. No database, no account,
/// no sync — which is the whole point: there is nowhere for your spending
/// to go.
class ExpenseStore extends ChangeNotifier {
  static const _filename = 'tally.json';

  final List<Expense> _items = [];
  List<Expense> get items => List.unmodifiable(_items);

  bool get isEmpty => _items.isEmpty;
  int get count => _items.length;
  double get total => _items.fold(0, (sum, e) => sum + e.amount);

  File? _file;
  Future<File> _open() async {
    final dir = await getApplicationDocumentsDirectory();
    return _file ??= File('${dir.path}/$_filename');
  }

  Future<void> load() async {
    try {
      final f = await _open();
      if (!f.existsSync()) return;
      final raw = jsonDecode(await f.readAsString());
      if (raw is! List) return;
      _items
        ..clear()
        ..addAll(raw.map(Expense.fromJson).whereType<Expense>());
      _sort();
      notifyListeners();
    } on Exception catch (e) {
      debugPrint('tally: could not read the ledger — $e');
    }
  }

  void _sort() => _items.sort((a, b) => b.at.compareTo(a.at));

  Future<void> _flush() async {
    final f = await _open();
    await f.writeAsString(
      jsonEncode([for (final e in _items) e.toJson()]),
      flush: true,
    );
  }

  Future<Expense?> add(double amount, String item) async {
    final name = item.trim();
    if (amount <= 0 || name.isEmpty) return null;
    final e = Expense(amount: amount, item: name, at: DateTime.now());
    _items.insert(0, e);
    notifyListeners();
    await _flush();
    return e;
  }

  Future<void> remove(Expense e) async {
    _items.remove(e);
    notifyListeners();
    await _flush();
  }

  List<Expense> recent([int n = 8]) => _items.take(n).toList();

  /// Everything whose item name contains [term], case ignored.
  List<Expense> matching(String term) {
    final t = term.trim().toLowerCase();
    if (t.isEmpty) return const [];
    return [
      for (final e in _items)
        if (e.item.toLowerCase().contains(t)) e,
    ];
  }

  double totalMatching(String term) =>
      matching(term).fold(0, (sum, e) => sum + e.amount);
}
