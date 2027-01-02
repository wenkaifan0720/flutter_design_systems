---
look: ledger
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the ledger_ui package, the Ledger design system: like an account book on
  warm paper, with lines between the rows, dots between a name and its amount, and large amounts in a serif font. Which
  component to use for what, its exact names and parameters, how a page is laid out on a phone and a desktop, in light and
  dark, and a checklist to finish with. Use it whenever a Flutter app depends on ledger_ui or imports package:ledger_ui/ledger_ui.dart and any screen, form,
  list, statement, budget, report, settings page, dialog, menu, chart, navigation or theme is to be made, changed or
  reviewed.
lists:
  LedgerSpacing: LedgerSpacing.s24
  LedgerTone: LedgerTone.moneyIn
  LedgerFigureSize: LedgerFigureSize.page
width: >-
  On a wide window the content starts at the side bar and is at most 1200 wide, a form at most 640.
texts:
  class: LedgerLocalizations
  change: composerHint
  to: Ask about your money
---

## Intro

Ledger is like an account book: a warm paper background, a dark line above each section, dots from a name to its amount, and one
large amount in a serif font that the page is about. Lines divide a page, not boxes.

## Set up

```sh
flutter pub add ledger_ui lucide_icons_flutter
```

```dart
import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() => runApp(
  const LedgerApp(
    currency: 'EUR',
    title: 'Stall Nine',
    debugShowCheckedModeBanner: false,
    home: SaturdayPage(),
  ),
);
```

`LedgerApp` is the whole app: light and dark as the device is set, page transitions, toasts and the components' texts. Put
no other app widget around it. Its `currency:` is the only place that says which currency it is: every amount is
written in it, as the reader's language does. For your own accent colour give it
`LedgerThemeData.from(accent: …, brightness: Brightness.light)` as `theme:` and the same with `Brightness.dark` as
`darkTheme:`: the accent colour replaces the green, and the background stays.

Icons are `Icon(LucideIcons.plus)`, from the import above.

## A page

```dart
class SaturdayPage extends StatefulWidget {
  const SaturdayPage({super.key});

  @override
  State<SaturdayPage> createState() => _SaturdayPageState();
}

class _SaturdayPageState extends State<SaturdayPage> {
  int place = 0;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final takings = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: const [
        LedgerHead.hero(Text('Taken today')),
        SizedBox(height: LedgerSpacing.s16),
        Center(child: LedgerFigure(412.60, size: LedgerFigureSize.hero)),
        SizedBox(height: LedgerSpacing.s24),
        LedgerFacts(
          facts: [
            LedgerFact.money('Best hour', 96.40, note: 'Ten to eleven'),
            LedgerFact('Sales', '38', note: 'Six more than last week'),
          ],
        ),
      ],
    );
    final sold = LedgerSection(
      head: const LedgerHead(Text('Sold'), note: Text('Amount')),
      child: LedgerRows(
        children: [
          for (final (what, how, amount) in const [
            ('Rye bread', '24 loaves', 132.00),
            ('Plum jam', '17 jars', 102.00),
            ('Eggs', '31 boxes', 108.50),
            ('Honey', '7 jars', 70.10),
          ])
            LedgerRow(
              title: Text(what),
              subtitle: Text(how),
              value: LedgerAmount(amount),
              onTap: () {},
            ),
        ],
      ),
    );
    final spent = LedgerSection(
      head: const LedgerHead(Text('Spent'), note: Text('Amount')),
      child: const LedgerRows(
        children: [
          LedgerRow(
            title: Text('Pitch for the day'),
            value: LedgerAmount(-45),
          ),
          LedgerRow(title: Text('Paper bags'), value: LedgerAmount(-8.90)),
        ],
      ),
    );
    return LedgerAppShell(
      brand: const Text('Stall Nine'),
      action: LedgerShellAction(
        icon: const Icon(LucideIcons.plus),
        label: 'New entry',
        onPressed: (context) {},
      ),
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      destinations: const [
        LedgerNavItem(Icon(LucideIcons.bookOpen), 'Today'),
        LedgerNavItem(Icon(LucideIcons.calendarDays), 'Months'),
      ],
      body: LedgerScreen(
        topBar: const LedgerTopBar(
          title: Text('Saturday'),
          meta: Text('5 December'),
        ),
        body: wide
            ? Align(
                alignment: AlignmentDirectional.topStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: LedgerSpacing.s56,
                    children: [
                      Expanded(child: takings),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: LedgerSpacing.s48,
                          children: [sold, spent],
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: LedgerSpacing.s48,
                children: [takings, sold, spent],
              ),
      ),
    );
  }
}
```

- `LedgerAppShell` is the app's navigation: a bar at the bottom of a phone, a rail from 600 wide and a side bar from 1024.
  `LedgerAppShell.branches` gives each destination pages of its own. Its `action:` is the main action of the whole app, the
  green round button in a phone's bar.
- `LedgerScreen` is every page. On a phone the app's name, the `title:` of `LedgerApp`, is at its top. Its body scrolls
  by itself, in the page's margins: put no `ListView` and no `Expanded` around it. It is as wide as the window: a
  `ConstrainedBox` limits a page to 1200, as above. A page that is one form is a `LedgerScreen.form`, at most 640 wide, with
  `LedgerSpacing.s24` between its fields. For a long list set `scrollable: false` on `LedgerScreen` and give it a
  `ListView.builder`.
- A pushed page with an action of its own (Save) has it as `footer:` of its `LedgerScreen`. By itself it is as
  wide as the page on a phone and as wide as its label from 600 wide: put no `Row` around it.
- On a computer controls are 40 high and round buttons 32; on a phone and a tablet controls are 48 high and round buttons 40. That comes by itself. Set `device: LedgerDevice.mobile` on `LedgerApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(LedgerPageRoute<void>(builder: (context) => const SaturdayPage()))`. The back
  button comes by itself.

## Choices

| A name and its amount | `LedgerRow` with a `LedgerAmount` as `value:`, in `LedgerRows` | a table with two columns, or a card |
| The main amount of a page | `LedgerFigure` with `LedgerFigureSize.hero` under a `LedgerHead.hero` | large text of your own |
| Two to four facts beside it | `LedgerFacts` | a row of cards |
| A section of a page | `LedgerSection` with a `LedgerHead`: a dark line and its title | a card with a title |
| Payments, grouped by their day | `LedgerRegister` with a `LedgerDayGroup` for each day | `LedgerDataTable`: that is for sorting and selecting |
| Thousands of entries, or cells that people select, copy and type in as in a spreadsheet | `LedgerDataGrid` | `LedgerDataTable` with a field in every cell |
| How much of a budget is used | `LedgerGauge` | `LedgerProgressBar`: that is for something that is going on |
| A receipt, a note, a cheque | `LedgerSlip`: a card on the page | `LedgerSlip` around every section |
| A setting with its switch | `LedgerRow` with a `LedgerSwitch` as `trailing:` | `LedgerSwitch` put beside a text by hand |
| Fields of a form | `LedgerTextField`s and `LedgerDateField`s on a `LedgerScreen.form`; `LedgerField` around a control without a label | fields in boxes |
| An answer that is needed before going on (delete, discard) | `LedgerDialog.show`, with `LedgerDialogType.destructive` where something is lost | `LedgerSheet`, `LedgerToast.show` |

## Rules

Each rule has a way to check it.

1. **Lines, not boxes.** Sections begin with the dark line of a `LedgerHead`, and `LedgerRows` puts thin lines between
   rows. Only what would be a paper of its own is a `LedgerSlip`. *Check: count the boxes on the page: at most one.*
2. **Every amount is a `LedgerAmount`.** Or a `LedgerFigure`: they write the currency, the sign and the cents as the
   reader's language does. *Check: no `€` and no `$` typed in the code.*
3. **One large amount.** The amount the page is about is a `LedgerFigure`, once. All others stay small in their rows.
   *Check: half close your eyes; one amount can still be seen.*
4. **Amounts are below each other.** They are at the end of the row, after the dots, all with the same number of
   decimals. *Check: the last digits of a section are on one vertical line.*
5. **Green is money that came in, red is too much.** `LedgerTone.moneyIn` and `LedgerTone.over`; what was spent keeps the
   colour of the text. *Check: no amount is red just because it was paid.*
6. **One green button.** `LedgerButton.filled`, or the `LedgerShellAction` of the navigation; other actions are a
   `LedgerButton` with a border, as high and with a label of one line, or `LedgerButton.text`. An open dialog counts as a page.
   *Check: at most one green button can be seen at a time.*
7. **Three fonts.** The serif is for page titles and large amounts, capitals for the headings of sections and columns, the sans
   for all else; each component sets its own. *Check: no `TextStyle`, no text typed in capitals.*
8. **Say when.** Every page of amounts says its day or its month, in `meta:` of its `LedgerTopBar`. *Check: no sum without a
   time.*
9. **Ledger's spacing.** `LedgerSpacing.s48` between sections, `LedgerSpacing.s56` between columns, `LedgerSpacing.s24`
   between fields. *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*

## Never

- No cards side by side for numbers: `LedgerFacts` puts lines between them.
- No stains, no torn edges, no handwriting: the paper is clean.
- No bright colour in a chart: the text colour, green and parallel lines are enough.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

context.ledgerTheme

## App in the test

currency: 'EUR',
title: 'Stall Nine',

## More parts

### Page
- LedgerApp: The app itself: currency, light and dark theme, toasts, page transitions.
- LedgerScreen: Every page: its top bar, its scrolling body, its footer.
- LedgerPageRoute: Pushes a page.
- LedgerShellAction: The main action of an app, in its LedgerAppShell.
- LedgerFigure: The large amount of a page.
- LedgerAmount: An amount in a row.
- LedgerDateTab: A day as a small calendar page, before a row.

### Forms
- LedgerField: A label and a help text around a control that has none of its own.
- LedgerHoldToConfirm: A button that has to be held, for an action that must not happen by accident.

### Over the page
- LedgerDialog: A question in the middle of the screen, shown by LedgerDialog.show.
