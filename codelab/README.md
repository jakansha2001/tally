# The codelab

The 35-minute workshop that builds this app, kept next to the app so the two
can't drift apart. Published at
[akanshajain.dev/codelabs/ai-agent-on-your-phone](https://akanshajain.dev/codelabs/ai-agent-on-your-phone/).

- `index.html` — the eight steps.
- `setup/index.html` — what to install before the session.
- `fonts/` — self-hosted, so the pages work at a venue with no wifi.

Open `index.html` in a browser to read it locally. To publish, copy
`index.html`, `setup/index.html` and `fonts/` into
`speaker-portfolio/codelabs/ai-agent-on-your-phone/`.

## Keeping it true

The code on the page is the code in this repo. `codelab-start` is the branch
people check out at the start of the session: everything here except
`lib/expenses/expense_tools.dart`, `lib/expenses/receipt_turn.dart` and the
three methods at the top of `lib/screens/expense_screen.dart`.

`git diff codelab-start main` is exactly what the eight steps add.
