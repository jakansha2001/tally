import 'package:flutter_edge_ai/flutter_edge_ai.dart';

import 'expense_store.dart';
import 'receipt_turn.dart';

/// The three functions the model is allowed to call.
///
/// The descriptions carry worked examples on purpose. They are the only
/// thing the model ever reads about your code, so they are prompts, and a
/// model matches a literal example far more reliably than an abstraction.
abstract final class ExpenseTools {
  static const declarations = <Tool>[
    Tool(
      name: 'save_expense',
      description:
          'Record one thing the user spent money on. For "I spent 450 on '
          'coffee" call it with amount 450 and item "coffee".\n'
          'On a receipt, call this once per line: a receipt listing '
          'CHICKEN MOMO 300.00 and COKE 87.61 is two calls, not one. '
          'Tax or VAT is its own line too, so the lines add up to the '
          'grand total.',
      parameters: {
        'type': 'object',
        'properties': {
          'amount': {
            'type': 'number',
            'description': 'How much, as a plain number. No currency symbol.',
          },
          'item': {
            'type': 'string',
            'description': 'What it was for, in one or two words.',
          },
        },
        'required': ['amount', 'item'],
      },
    ),

    Tool(
      name: 'list_expenses',
      description:
          'Show what has been spent recently. Use for "what have I spent", '
          '"show my expenses", "what did I buy".',
      parameters: {
        'type': 'object',
        'properties': <String, dynamic>{},
        'required': <String>[],
      },
    ),

    Tool(
      name: 'check_total',
      description:
          'After saving every line of a receipt, call this once with the '
          'grand total printed on it. Do NOT save the grand total as an '
          'expense — this is how you report it.',
      parameters: {
        'type': 'object',
        'properties': {
          'amount': {
            'type': 'number',
            'description': 'The grand total printed on the receipt.',
          },
        },
        'required': ['amount'],
      },
    ),

    Tool(
      name: 'total_spent',
      description:
          'Add up spending. Use for "how much have I spent". If they ask '
          'about one thing — "how much on coffee" — pass item "coffee". '
          'Leave item out for the overall total.',
      parameters: {
        'type': 'object',
        'properties': {
          'item': {
            'type': 'string',
            'description': 'Optional. Only count expenses matching this word.',
          },
        },
        'required': <String>[],
      },
    ),
  ];


  /// Lines that appear on a receipt but are not things you bought.
  ///
  /// The model is reading a picture and has no idea which rows are money
  /// spent and which are arithmetic about money spent. Left alone it saves
  /// SUBTOTAL and GRAND TOTAL as purchases, and the ledger then counts the
  /// whole receipt three times. Your code knows the difference; the model
  /// does not, so your code decides.
  ///
  /// Matched on the whole name, not as a substring, so VAT and TAX — which
  /// are real money — still get through.
  static const _notAPurchase = {
    'total', 'subtotal', 'sub total', 'grand total', 'total items',
    'items', 'item total', 'net total', 'gross total', 'net', 'gross',
    'amount', 'amount due', 'amount paid', 'balance', 'balance due',
    'change', 'cash', 'card', 'payment', 'paid', 'tendered',
    'qty', 'quantity', 'bill', 'invoice', 'tax invoice', 'round off',
    'rounding', 'no of guests', 'table', 'bill no', 'pan no',
  };

  static String _normalise(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  /// True when this looks like a summary row rather than a purchase.
  static bool isSummaryLine(String item) {
    final n = _normalise(item);
    if (n.isEmpty) return true;
    if (_notAPurchase.contains(n)) return true;
    // "TOTAL ITEMS 6", "GRAND TOTAL :" and friends.
    return _notAPurchase.any((w) => n == w || n.startsWith('$w '));
  }

  /// Runs one call and never throws.
  ///
  /// A tool that throws kills the turn and the model never learns what went
  /// wrong. Returning an `error` key lets the app say something useful.
  static Future<Map<String, dynamic>> run(
    FunctionCallResponse call,
    ExpenseStore store,
    ReceiptTurn turn,
  ) async {
    try {
      switch (call.name) {
        case 'save_expense':
          final amount = parseAmount(call.args['amount']);
          final item = '${call.args['item'] ?? ''}'.trim();
          if (amount == null) {
            return {'error': "I couldn't read an amount from that"};
          }
          if (item.isEmpty) return {'error': 'No idea what that was for'};
          // Two things the model gets wrong and the app can simply refuse.
          if (isSummaryLine(item)) {
            turn.skipped.add(item);
            return {
              'skipped': item,
              'why': 'that is a summary line, not a purchase',
            };
          }
          if (turn.alreadyHave(item, amount)) {
            turn.skipped.add(item);
            return {'skipped': item, 'why': 'already recorded on this receipt'};
          }
          final e = await store.add(amount, item);
          if (e == null) return {'error': 'That did not look like a purchase'};
          turn.saved.add(e);
          return {'saved': e.item, 'amount': e.money, 'total': store.count};

        case 'list_expenses':
          final recent = store.recent();
          return {
            'count': recent.length,
            'entries': [for (final e in recent) '${e.item} ${e.money}'],
          };

        case 'check_total':
          // The model read a dozen numbers off a photograph. At least one of
          // them is eventually going to be wrong, and a ledger that is
          // quietly wrong is worse than one that admits it. So the app adds
          // up what it actually saved and compares.
          final claimed = parseAmount(call.args['amount']);
          if (claimed == null) return {'error': 'No total to check against'};
          final diff = (turn.sum - claimed).abs();
          return {
            'receipt_says': claimed.toStringAsFixed(2),
            'lines_add_to': turn.sum.toStringAsFixed(2),
            'agrees': diff < 0.5,
            'out_by': diff.toStringAsFixed(2),
          };

        case 'total_spent':
          final item = '${call.args['item'] ?? ''}'.trim();
          if (item.isEmpty) {
            return {'total': store.total.toStringAsFixed(0), 'of': 'everything'};
          }
          final hits = store.matching(item);
          return {
            'total': store.totalMatching(item).toStringAsFixed(0),
            'of': item,
            'count': hits.length,
          };

        default:
          return {'error': 'There is no tool called ${call.name}'};
      }
    } on Exception catch (e) {
      return {'error': 'That did not work: $e'};
    }
  }

  /// The model sends `450`, and also `"450"`, and sometimes `"Rs. 450"` or
  /// `"450.00"`. Strip everything that is not part of a number and see what
  /// is left; anything unreadable becomes null rather than a wrong figure,
  /// because a wrong amount in a ledger is worse than no amount.
  static double? parseAmount(Object? raw) {
    if (raw is num) return raw.toDouble() > 0 ? raw.toDouble() : null;
    // Pull out the first run that actually looks like a number, rather than
    // deleting everything that isn't a digit. Stripping characters turns
    // "Rs. 450" into ".450", which parses quite happily as 0.45 — a
    // thousand-fold error that nothing downstream would ever catch.
    final m = RegExp(r'\d[\d,]*(?:\.\d+)?').firstMatch('$raw');
    if (m == null) return null;
    final v = double.tryParse(m.group(0)!.replaceAll(',', ''));
    return (v != null && v > 0) ? v : null;
  }
}
