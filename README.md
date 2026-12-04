# Tally

An offline expense tracker. Photograph a receipt and a model running on the
device reads it, line by line, and files it. No server, no API key, no
account. Put the phone in airplane mode and it carries on working.

Built for **Build an AI Agent That Lives on Your Phone** at the Agents of
Change Buildathon, DevFest Nepal 2026, on top of
[flutter_edge_ai](https://pub.dev/packages/flutter_edge_ai).

## What it does

Say *"I spent 450 on coffee"* and it records it. Photograph a restaurant bill
and it records every line on it. Ask *"how much have I spent on coffee"* and
it adds them up. All of it happens on the device, on **Gemma 4 E2B**.

The interesting part is one line of setup:

```dart
final chat = await GemmaService.instance.openChat(
  supportImage: true,                    // it can see
  tools: ExpenseTools.declarations,      // and it can act
);
```

Most on-device demos do one or the other — a chat that can look at a photo,
or a chat that can call your functions. Tally opens a single chat with both,
so reading the receipt and recording what was on it happen in the same turn.

## The app does not trust the model

This is the part worth reading if you only read one file
([`expense_tools.dart`](lib/expenses/expense_tools.dart)).

A model reading a photograph of a receipt cannot tell a purchase from
arithmetic about purchases. Left alone it will cheerfully save `GRAND TOTAL`
and `SubTotal` as things you bought, and your ledger then counts the whole
bill three times. So:

- **Summary rows are refused.** `TOTAL`, `SUBTOTAL`, `TOTAL ITEMS`, `BALANCE`,
  `CHANGE` and friends — matched on the whole name, so `VAT` and `TAX`, which
  are real money, still get through.
- **Duplicate lines are refused** within one receipt.
- **The amount is parsed, not guessed.** `"Rs. 450"` must not become `0.45`,
  which is what you get if you strip non-digits and parse what is left.
- **The arithmetic is checked.** After saving the lines the model reports the
  grand total printed on the receipt, and the app compares it against what it
  actually stored. When they disagree it says so, because a ledger that is
  quietly wrong is worse than one that admits it.

The model decides *what to do*. The app decides *what is true*.

## Running it

You need Flutter 3.44+, and a real device — Android 11+, an iPhone on iOS 16+,
or a Mac on macOS 14+. Not an emulator: the model runs on the GPU.

```bash
git clone https://github.com/jakansha2001/tally.git
cd tally
flutter pub get
flutter run
```

The first run downloads **Gemma 4 E2B, about 2.6 GB**, from a public
repository — no Hugging Face token needed. Allow about 4 GB of free space.
After that, turn the wifi off and it still works.

## The codelab

[`codelab/`](codelab/) builds this app from scratch, step by step, in about
thirty-five minutes.

## Tests

```bash
flutter test
```

63 of them, and most are about the ways a model misreads a receipt.
