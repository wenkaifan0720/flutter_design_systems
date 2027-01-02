---
name: ledger-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the ledger_ui package, the Ledger design system: like an account book on warm paper, with lines between the rows, dots between a name and its amount, and large amounts in a serif font. Which component to use for what, its exact names and parameters, how a page is laid out on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on ledger_ui or imports package:ledger_ui/ledger_ui.dart and any screen, form, list, statement, budget, report, settings page, dialog, menu, chart, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with ledger_ui

Ledger is like an account book: a warm paper background, a dark line above each section, dots from a name to its amount, and one
large amount in a serif font that the page is about. Lines divide a page, not boxes.

## The order of work

1. **Set up** the app once (below).
2. **List what the screen holds**, region by region, before any code. Find each region's part in
   [references/parts.md](references/parts.md), then read that part's file in `references/parts/`: its constructors, its
   parameters and, for most, code that runs. The names there are this version's. Write no name from memory, and read the
   file of a part you add later too: the list alone does not say how a part is written. The examples there show only
   that. How a page looks is said on this page: its distances, its words, and which button is the main one.
3. **Frame** the page: the app's places, then the page with its title and its one main act.
4. **Fill** it with the parts, at first on a phone, 360 wide. Wire every control to real state. Give each region its
   empty, loading and failed state.
5. **Widen** it to 1440: what stood in one column stands in two, and text and fields keep a readable width.
6. **Check** it with the list at the end. Mend what fails and run the list again, until every line passes.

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

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `LedgerSegmentedControl` | `LedgerTabs`: each tab is a section of its own |
| Two or more sections of one page | `LedgerTabs` | `LedgerSegmentedControl` |
| The app's 2 to 5 main places | `LedgerAppShell` | `LedgerTabs`, or a `LedgerNavBar` and a `LedgerSideBar` joined by hand |
| One of a few options in a form, each worth reading | `LedgerRadio` | `LedgerSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `LedgerSelect` | `LedgerMenuAnchor`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `LedgerCombobox` | `LedgerSelect`: too long to scan |
| Several options of a list | `LedgerCheckboxGroup`, or `LedgerMultiSelect` when there are many | a column of `LedgerSwitch` |
| A setting that takes effect at once | `LedgerSwitch` | `LedgerCheckbox` |
| A yes or no that is sent with a form | `LedgerCheckbox` | `LedgerSwitch` |
| A condition that narrows a list, on or off | `LedgerChip` | `LedgerTabs`, `LedgerButton` |
| Items of one kind, one under the other | `LedgerRow` in a `LedgerSection` | a `LedgerSlip` for each item |
| One subject with its own content and acts | `LedgerSlip` | cards inside cards |
| The facts of one record | `LedgerFacts` | `LedgerRegister` |
| The same facts of several records | `LedgerRegister`; `LedgerDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `LedgerCounter` | a text that jumps |
| A headline figure | `LedgerStat` | large text in a `LedgerSlip` |
| Commands on one thing | `LedgerMenuAnchor` from its button; `LedgerActionSheet.show` on a phone | `LedgerSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `LedgerDialog.show`, with `LedgerDialogType.destructive` where something is lost | `LedgerSheet`, `LedgerToast.show` |
| A short task or form that leaves the page in place | `LedgerSheet.show` | `LedgerDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `LedgerSideSheet.show`: it is for a short look at an item |
| A short look at an item, over the page | `LedgerSideSheet.show` | `LedgerDialog` |
| A few words or one small control beside what they explain | `LedgerPopover` | `LedgerDialog` |
| The name of an icon | `LedgerTooltip` | `LedgerPopover` |
| "Saved", "Deleted" with an Undo | `LedgerToast.show` | `LedgerDialog`; `LedgerBanner` |
| An answer where the act was made (Copy to Copied) | `LedgerSwap` in the button | `LedgerToast.show` |
| Something that stays true for now (offline, unpaid) | `LedgerBanner` | `LedgerToast.show`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `LedgerToast.show`, `LedgerDialog` |
| Rows that come and go while the list is open | `LedgerAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `LedgerFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `LedgerArrivingText` | a new text at every piece |
| A list with nothing in it yet | `LedgerEmptyState`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `LedgerEmptyState` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `LedgerEmptyState` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `LedgerErrorState` with an error: nothing is broken |
| A list that is loading | `LedgerSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `LedgerProgressRing` on an empty page |
| A region that is loading or has failed | `LedgerErrorState`, or `LedgerSkeleton` in the shape of what comes | `LedgerProgressRing` alone |
| How far a task has come | `LedgerProgressBar` | `LedgerGauge` |
| How each of several pieces of work stands (a step, an upload) | `LedgerWorkMark` in its row or its `LedgerTimeline` | a `LedgerProgressRing` in every row |
| How much of a limit is used | `LedgerGauge`, `LedgerGauge` | `LedgerProgressBar` |
| Values over time | `LedgerMonthLine`; `LedgerCumulativeChart` for a running total | `LedgerMonthBars` with 30 bars |
| Amounts side by side | `LedgerMonthBars` | `LedgerPieChart` |
| Shares of a whole, up to 6 | `LedgerPieChart` | more shares than that: `LedgerMonthBars` shows them |
| A trend inside a row or a tile | `LedgerSparkline` | `LedgerMonthLine` |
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

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Ledger's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `LedgerPressable` makes any widget a button that shows
hover, press and the keyboard focus as Ledger's do. `LedgerSurface` takes the style of your box and fades to a new one
by itself. For what else moves, `LedgerMotion.of(context)` has Ledger's springs; `RawMotion.durationOf` and
`RawMotion.curveOf` make a duration and a curve of one.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** On a wide window the content starts at the side bar and is at most 1200 wide, a form at most 640.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `LedgerApp`. The parts' own words and the
  direction of reading then follow the device; without it a reader of Arabic gets the page from left to right.
- **Days and numbers** are written by `RawWidgetsLocalizations.of(context)` in the reader's language:
  `formatMediumDate(…)` ("Nov 26, 2026"), `formatNarrowWeekday(…)` and `formatShortWeekday(…)` for the letters over a
  week, `relativeDayLabel(…)` ("Today") and `formatDecimal(…)`. A screen reader gets `formatFullDate(…)`, with the day of
  the week.
- **The hand.** A mouse shows it over everything that can be pressed. The parts do so by themselves, and so does a press
  area of the package. Where you catch a tap yourself, set `SystemMouseCursors.click`.
- **The app's own colours** (a brand's, a project's, a person's) stay as they are given: not tinted, not darkened.

## A text in other words

The parts speak 30 languages. To say one of their texts in other words and keep all others in the reader's language,
extend `LedgerLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `LedgerApp`:

```dart
import 'package:flutter/foundation.dart' show SynchronousFuture;

class AppTexts extends LedgerLocalizations {
  AppTexts(super.locale) : super.forLocale();

  @override
  String get composerHint => 'Ask about your money';
}

class AppTextsDelegate extends LocalizationsDelegate<LedgerLocalizations> {
  const AppTextsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<LedgerLocalizations> load(Locale locale) =>
      SynchronousFuture(AppTexts(locale));

  @override
  bool shouldReload(AppTextsDelegate old) => false;
}
```

## What makes a screen Ledger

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

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:ledger_ui/ledger_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No cards side by side for numbers: `LedgerFacts` puts lines between them.
- No stains, no torn edges, no handwriting: the paper is clean.
- No bright colour in a chart: the text colour, green and parallel lines are enough.

## Check until every line passes

Run these, and look at the pictures the test draws:

```sh
dart format lib test
flutter analyze
grep -rnE "material\.dart|cupertino\.dart|material_ui|cupertino_ui" lib
grep -rnE "Color\(0x|Color\.from|(^|[^A-Za-z])Colors\.|BoxShadow|BackdropFilter|Gradient\(|TextStyle\(|fontSize:|fontWeight:" lib
flutter test test/screens_test.dart
```

`test/screens_test.dart` is [assets/screens_test.dart](assets/screens_test.dart), copied into the app with your screens
listed in it. It draws each one as a phone, 360 wide, and as a computer, 1440 wide, in light and dark, left to right and
right to left, with text at 100 % and 200 %, and fails when something overflows. The pictures are in `build/screens/`:
one of the window and, where the page is longer, one of the whole page (`…_whole.png`). The test also prints two things
to read: the words that are cut short or broken in two, and the controls in the order that Tab reaches them.

- [ ] `flutter analyze` prints "No issues found".
- [ ] Both searches print nothing. (One colour is fine: the brand's, given to the theme. So is what a painting takes from
      [references/drawing.md](references/drawing.md).)
- [ ] The test passes for every screen in each of its states (loading, empty, failed), and for every sheet and dialog of
      your own.
- [ ] Light and dark: every word and every icon can be read.
- [ ] No word is "broken in two" in what the test prints, and "cut short" stands only beside text that can be read whole
      somewhere else. At 200 % no button or field covers another.
- [ ] Right to left: rows, icons and margins are mirrored. No `left:`, `right:`, `centerLeft` or `EdgeInsets.fromLTRB`
      with two different sides; use `EdgeInsetsDirectional`, `AlignmentDirectional` and `PositionedDirectional`.
- [ ] 360 wide: nothing scrolls sideways that shouldn't. 1440 wide: no field, no row and no button runs the whole
      window's width.
- [ ] Keyboard: the test prints every control, in reading order and with a name that says what it does. Enter or Space
      works it, Escape closes what opened.
- [ ] Every icon alone on a button has its name in `semanticLabel`.
- [ ] What you painted yourself: nothing else shows it, and beside a chart of ledger_ui it looks like one of them.
- [ ] The nine rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
