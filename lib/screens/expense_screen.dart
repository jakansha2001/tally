// Analyzer warnings here are expected: the starter has fields and
// helpers that nothing calls yet. They go away as you fill in the
// three steps.
// ignore_for_file: unused_field, unused_element, prefer_final_fields

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:image_picker/image_picker.dart';

import 'package:tally/expenses/expense.dart';
import 'package:tally/expenses/expense_store.dart';
import 'package:tally/expenses/money.dart';
import 'package:tally/gemma/gemma_service.dart';
import 'package:tally/theme.dart';

/// The screen you will wire up.
///
/// Everything below `build()` is finished: the total, the list, the
/// composer, the line that shows which function the model picked. None of
/// it is the interesting part.
///
/// The three holes above it are. Fill them in and this becomes an agent:
/// `_start` opens the chat, `_send` runs the tool loop, `_attach` takes the
/// photograph.
class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  final _store = ExpenseStore();
  final _input = TextEditingController();
  final _picker = ImagePicker();

  InferenceChat? _chat;
  Uint8List? _receipt;
  String? _error;
  bool _busy = false;

  /// What the model did last: the calls it made, and the app's own account
  /// of what they changed. Only the latest turn — this is a ledger, not a
  /// chat log.
  final List<String> _calls = [];
  String _said = '';

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      await _store.load();
      // STEP 3 — a plain conversation, which is all this is until you hand
      // it your functions. Replace this call with the real one.
      final chat = await GemmaService.instance.openChat(temperature: 0.2);
      if (!mounted) return;
      setState(() => _chat = chat);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  Future<void> _attach() async {
    // STEP 6 — take the photograph and put the bytes in `_receipt`.
  }

  Future<void> _send() async {
    // STEP 4 — send what they typed, then run the tool loop.
  }

  String _args(Map<String, Object?> a) =>
      a.entries.map((e) => '${e.key}: ${e.value}').join(', ');

  @override
  void dispose() {
    _chat?.close();
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Tally'),
        centerTitle: false,
        titleSpacing: 24,
      ),
      body: _error != null
          ? _Centered(child: Text(_error!, textAlign: TextAlign.center))
          : _chat == null
              ? const _Centered(child: CircularProgressIndicator())
              : Column(children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                      children: [_hero(), Gap.lg, _recent()],
                    ),
                  ),
                  _lastTurn(),
                  _composer(),
                ]),
    );
  }

  /// The number you came to see, with room around it.
  Widget _hero() => AnimatedBuilder(
        animation: _store,
        builder: (_, _) => Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 26),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Spent so far',
                  style: TextStyle(
                      fontSize: 13,
                      letterSpacing: .2,
                      color: AppColors.textSecondary)),
              const SizedBox(height: 10),
              Text(
                rs(_store.total),
                style: const TextStyle(
                  fontSize: 40,
                  height: 1.0,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 12),
              Row(children: [
                Icon(Icons.lock_outline, size: 13, color: AppColors.tool),
                const SizedBox(width: 6),
                Text(
                  _store.isEmpty
                      ? 'nothing recorded yet'
                      : '${_store.count} ${_store.count == 1 ? "expense" : "expenses"}  ·  stays on this device',
                  style: TextStyle(
                      fontSize: 12.5, color: AppColors.textTertiary),
                ),
              ]),
            ],
          ),
        ),
      );

  Widget _recent() => AnimatedBuilder(
        animation: _store,
        builder: (_, _) {
          if (_store.isEmpty) {
            return Padding(
              padding: const EdgeInsets.only(top: 48),
              child: Column(children: [
                Icon(Icons.receipt_long_outlined,
                    size: 34, color: AppColors.textTertiary),
                const SizedBox(height: 14),
                Text('Tell me what you spent,',
                    style: TextStyle(
                        fontSize: 15, color: AppColors.textSecondary)),
                const SizedBox(height: 2),
                Text('or photograph a receipt.',
                    style: TextStyle(
                        fontSize: 15, color: AppColors.textSecondary)),
              ]),
            );
          }
          final items = _store.items;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 10),
                child: Text('RECENT',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                        color: AppColors.textTertiary)),
              ),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0)
                      Divider(
                          height: 1,
                          indent: 20,
                          endIndent: 20,
                          color: AppColors.border),
                    _row(items[i]),
                  ],
                ]),
              ),
            ],
          );
        },
      );

  Widget _row(Expense e) => Dismissible(
        key: ValueKey('${e.at.microsecondsSinceEpoch}-${e.item}'),
        direction: DismissDirection.endToStart,
        background: Container(
          color: AppColors.danger.withValues(alpha: .18),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 22),
          child: Icon(Icons.delete_outline, size: 19, color: AppColors.danger),
        ),
        onDismissed: (_) => _store.remove(e),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 20),
          child: Row(children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.item,
                      style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                          height: 1.2)),
                  const SizedBox(height: 3),
                  Text(_when(e.at),
                      style: TextStyle(
                          fontSize: 12, color: AppColors.textTertiary)),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Text(rs(e.amount),
                style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    fontFeatures: [FontFeature.tabularFigures()])),
          ]),
        ),
      );

  static String _when(DateTime d) {
    final now = DateTime.now();
    final sameDay =
        d.year == now.year && d.month == now.month && d.day == now.day;
    if (sameDay) {
      return 'today  ${d.hour.toString().padLeft(2, '0')}:'
          '${d.minute.toString().padLeft(2, '0')}';
    }
    const m = ['Jan','Feb','Mar','Apr','May','Jun',
               'Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${d.day} ${m[d.month - 1]}';
  }

  /// What just happened, and nothing older. The function names stay visible
  /// on purpose: this is the one screen where you can watch a model choose.
  Widget _lastTurn() {
    if (_calls.isEmpty && _said.isEmpty && !_busy) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 4),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final c in _calls)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('→ $c',
                  style: TextStyle(
                      fontFamily: AppFonts.mono,
                      fontSize: 11.5,
                      height: 1.35,
                      color: AppColors.tool)),
            ),
          if (_said.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: _calls.isEmpty ? 0 : 6),
              child: Text(_said,
                  style: const TextStyle(fontSize: 14, height: 1.4)),
            ),
          if (_busy && _said.isEmpty)
            Text('reading the receipt…',
                style:
                    TextStyle(fontSize: 13, color: AppColors.textTertiary)),
        ],
      ),
    );
  }

  Widget _composer() => Padding(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 22),
        child: Column(children: [
          if (_receipt != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.memory(_receipt!,
                      width: 46, height: 46, fit: BoxFit.cover),
                ),
                const SizedBox(width: 12),
                const Expanded(
                    child: Text('Receipt attached',
                        style: TextStyle(fontSize: 13.5))),
                IconButton(
                  onPressed: () => setState(() => _receipt = null),
                  icon: const Icon(Icons.close, size: 17),
                  tooltip: 'Remove',
                ),
              ]),
            ),
          Row(children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(children: [
                  IconButton(
                    onPressed: _busy ? null : _attach,
                    icon: const Icon(Icons.photo_camera_outlined, size: 20),
                    tooltip: 'Photograph a receipt',
                    color: AppColors.textSecondary,
                  ),
                  Expanded(
                    child: TextField(
                      controller: _input,
                      enabled: !_busy,
                      onSubmitted: (_) => _send(),
                      style: const TextStyle(fontSize: 15),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: 'What did you spend?',
                        hintStyle: TextStyle(color: AppColors.textTertiary),
                        border: InputBorder.none,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ]),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 48,
              height: 48,
              child: IconButton.filled(
                onPressed: _busy ? null : _send,
                icon: _busy
                    ? const SizedBox(
                        width: 15,
                        height: 15,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.arrow_upward, size: 20),
              ),
            ),
          ]),
        ]),
      );
}

class _Centered extends StatelessWidget {
  const _Centered({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      Center(child: Padding(padding: const EdgeInsets.all(32), child: child));
}
