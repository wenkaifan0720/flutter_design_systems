---
name: keycap-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the keycap_ui package, the Keycap design system: controls as the keys of a mechanical keyboard, lists and fields in wells cut into its case. Which part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on keycap_ui or imports package:keycap_ui/keycap_ui.dart and any screen, form, list, settings page, counter, player, dialog, menu, chart, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with keycap_ui

Keycap is a mechanical keyboard: keys that travel down under a finger, a case that holds them, and wells cut into the case
for what is read. One key is moulded in another colour, as Enter is on a keyboard, and it is the one to press.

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
flutter pub add keycap_ui lucide_icons_flutter
```

```dart
import 'package:keycap_ui/keycap_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() => runApp(
  const KeycapApp(
    title: 'Row Counter',
    debugShowCheckedModeBanner: false,
    home: ScarfPage(),
  ),
);
```

`KeycapApp` is the whole app: light and dark after the device, the case under every page, page motion, toasts, the words of
every part. Put no other app widget around it. For a brand give it
`KeycapThemeData.from(accent: …, brightness: Brightness.light)` as `theme:` and the same with `Brightness.dark` as
`darkTheme:`: the accent takes the cobalt's place, `alpha:` of `KeycapThemeData.from` colours the plain keys.

Every key is a whole one, `KeycapStrength.full`. An app whose screens hold many keys may set `strength: KeycapStrength.half`
and `accentButtonStyle: KeycapButton.styleFrom(strength: KeycapStrength.full)` in the `copyWith` of `KeycapThemeData`: the
main key is found at once then.

Icons are `Icon(LucideIcons.plus)`, from the import above.

## A page

```dart
class ScarfPage extends StatefulWidget {
  const ScarfPage({super.key});

  @override
  State<ScarfPage> createState() => _ScarfPageState();
}

class _ScarfPageState extends State<ScarfPage> {
  static const rows = 120;
  static const steps = [
    ('Ribbed edge', 1, 12),
    ('Moss stitch', 13, 60),
    ('Cable, left over right', 61, 108),
    ('Ribbed edge', 109, 120),
  ];
  int place = 0;
  int row = 48;

  void _count(int by) {
    setState(() => row = (row + by).clamp(0, rows));
    if (row == rows) showKeycapToast(context, const Text('The scarf is done'));
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final text = KeycapTheme.of(context).textTheme;
    final counter = KeycapCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KeycapSpacing.regular,
        children: [
          Text('Winter scarf', style: text.title),
          Center(
            child: KeycapGauge(
              value: row.toDouble(),
              max: rows.toDouble(),
              label: 'rows of $rows',
              valueFormat: const RawChartValueFormat(fractionDigits: 0),
            ),
          ),
          Row(
            spacing: KeycapSpacing.small,
            children: [
              Expanded(
                child: KeycapButton(
                  icon: const Icon(LucideIcons.undo2),
                  onPressed: row == 0 ? null : () => _count(-1),
                  child: const Text('Back'),
                ),
              ),
              Expanded(
                child: KeycapButton.accent(
                  icon: const Icon(LucideIcons.plus),
                  onPressed: row == rows ? null : () => _count(1),
                  child: const Text('Next row'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    final pattern = KeycapListGroup(
      children: [
        for (final (name, from, to) in steps)
          KeycapListTile(
            title: Text(name),
            subtitle: Text('Rows $from to $to'),
            selected: row >= from && row <= to,
            trailing: row > to
                ? const KeycapTag(Text('Done'), tone: KeycapTone.success)
                : row >= from
                ? const KeycapTag(Text('Now'))
                : null,
          ),
      ],
    );
    return KeycapScaffold(
      header: const Text('Row Counter'),
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      destinations: const [
        KeycapDestination(icon: Icon(LucideIcons.hash), label: Text('Count')),
        KeycapDestination(
          icon: Icon(LucideIcons.library),
          label: Text('Patterns'),
        ),
        KeycapDestination(
          icon: Icon(LucideIcons.settings),
          label: Text('Settings'),
        ),
      ],
      body: KeycapScreen(
        maxWidth: 1200,
        topBar: KeycapAppBar(
          title: const Text('Count'),
          actions: [
            KeycapIconButton(
              icon: const Icon(LucideIcons.pencil),
              semanticLabel: 'Change the pattern',
              onPressed: () {},
            ),
          ],
        ),
        body: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: KeycapSpacing.large,
                children: [
                  Expanded(child: counter),
                  Expanded(child: pattern),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: KeycapSpacing.large,
                children: [counter, pattern],
              ),
      ),
    );
  }
}
```

- `KeycapScaffold` is the app's frame: its places stand in a bar at a phone's foot, in a rail from 600 wide and in a side
  column from 1024. `KeycapScaffold.branches` keeps each place's own pages. One act that belongs to every place is the
  `action:` of `KeycapScaffold`, with the same act in words as its `wideAction:`.
- `KeycapScreen` is every page. Its body scrolls by itself, in the page's margins: put no `ListView` and no `Expanded`
  round it. `maxWidth:` of `KeycapScreen` is 1200 for a page of two columns and 760 for a form; left out, it is 1040.
  For a long list set `scroll: false` on it and give it a `ListView.builder`.
- A page with an act of its own (Save) has it as `footer:` of its `KeycapScreen`. On a phone it is as wide as the page,
  from 600 wide as wide as its words, at the end.
- On a computer keys and fields are 40 high and rows of a menu 36; on a phone and a tablet keys and fields are 48 high and rows of a menu 44. That comes by itself. Set `device: KeycapDevice.mobile` on `KeycapApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(KeycapPageRoute<void>(builder: (context) => const ScarfPage()))`. Its
  `KeycapAppBar` takes `onBack: () => Navigator.of(context).pop()`.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `KeycapSegmentedButton`: the chosen key stays down | `KeycapTabBar`: each tab is a section of its own |
| Two or more sections of one page | `KeycapTabBar` | `KeycapSegmentedButton` |
| The app's 2 to 5 main places | `KeycapScaffold` | `KeycapTabBar`, or a `KeycapNavigationBar` and a `KeycapSideNavigation` joined by hand |
| One of a few options in a form, each worth reading | `KeycapRadioGroup` | `KeycapSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `KeycapSelect` | `KeycapMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `KeycapCombobox` | `KeycapSelect`: too long to scan |
| Several options of a list | `KeycapCheckboxGroup`, or `KeycapTagInput` when there are many | a column of `KeycapSwitch` |
| A setting that takes effect at once | `KeycapSwitch` | `KeycapCheckbox` |
| A yes or no that is sent with a form | `KeycapCheckbox` | `KeycapSwitch` |
| A condition that narrows a list, on or off | `KeycapChip` | `KeycapTabBar`, `KeycapButton` |
| Items of one kind, one under the other | `KeycapListTile`s in a `KeycapListGroup`: rows lie in a well | a key for each item |
| One subject with its own content and acts | `KeycapCard` | cards inside cards |
| The facts of one record | `KeycapDescriptionList` | `KeycapTable` |
| The same facts of several records | `KeycapTable`; `KeycapDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `KeycapCounter` | a text that jumps |
| A headline figure | `KeycapStat` | large text in a `KeycapCard` |
| Commands on one thing | `KeycapMenu` from its button; `showKeycapActionSheet` on a phone | `KeycapSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `showKeycapDialog` with a `KeycapDialog` | `showKeycapBottomSheet`, `showKeycapToast` |
| A short task or form that leaves the page in place | `showKeycapBottomSheet` | `KeycapDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showKeycapSideSheet`: it is for a short look at an item |
| A short look at an item, over the page | `showKeycapSideSheet` | `KeycapDialog` |
| A few words or one small control beside what they explain | `KeycapPopover` | `KeycapDialog` |
| The name of an icon | `KeycapTooltip` | `KeycapPopover` |
| "Saved", "Deleted" with an Undo | `showKeycapToast` | `KeycapDialog`; `KeycapBanner` |
| An answer where the act was made (Copy to Copied) | `KeycapSwap` in the button | `showKeycapToast` |
| Something that stays true for now (offline, unpaid) | `KeycapBanner` | `showKeycapToast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showKeycapToast`, `KeycapDialog` |
| Rows that come and go while the list is open | `KeycapAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `KeycapFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `KeycapArrivingText` | a new text at every piece |
| A list with nothing in it yet | `KeycapEmptyState`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `KeycapEmptyState` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `KeycapEmptyState` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `KeycapStatusView` with an error: nothing is broken |
| A list that is loading | `KeycapSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `KeycapSpinner` on an empty page |
| A region that is loading or has failed | `KeycapStatusView`, or `KeycapSkeleton` in the shape of what comes | `KeycapSpinner` alone |
| How far a task has come | `KeycapProgressBar` | `KeycapMeter` |
| How each of several pieces of work stands (a step, an upload) | `KeycapWorkMark` in its row or its `KeycapTimeline` | a `KeycapSpinner` in every row |
| How much of a limit is used | `KeycapMeter`, `KeycapGauge` | `KeycapProgressBar` |
| Values over time | `KeycapLineChart`; `KeycapAreaChart` for a running total | `KeycapBarChart` with 30 bars |
| Amounts side by side | `KeycapBarChart` | `KeycapDonutChart` |
| Shares of a whole, up to 6 | `KeycapDonutChart` | more shares than that: `KeycapBarChart` shows them |
| A trend inside a row or a tile | `KeycapSparkline` | `KeycapLineChart` |
| A choice that stays (bold, a filter, a day) | a key that latches: `isSelected:` of `KeycapIconButton`, `onSelected:` of `KeycapChip` | `KeycapSwitch`: that is a setting |
| A reading or a count with an end | `KeycapGauge`, or `KeycapMeter` in a small space | large text in a `KeycapCard` |
| Tools that belong together | `KeycapToolbar` | keys spread over the page |
| A shortcut | `KeycapKbd.shortcut` beside the command, on a computer | the keys written as words |
| How something stands (done, late) | `KeycapTag` with a `tone:` | coloured text, or a key |
| A setting with its switch | `KeycapSwitchListTile` in a `KeycapListGroup` | `KeycapSwitch` set beside a text by hand |
| Fields of a form | Flutter's `Form` round a `Column` with `KeycapSpacing.regular` between them; `KeycapField` round a control without a name | labels written by hand |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Keycap's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `RawButton` is a press area that draws nothing: it works
with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `keycapKeyDecoration` says
how a key looks in each state, and `AnimatedKeycapCap` draws it and lets it go down and come up. For what else moves,
`theme.motion` has Keycap's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `KeycapApp`. The parts' own words and the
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
extend `KeycapLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `KeycapApp`:

```dart
import 'package:flutter/foundation.dart' show SynchronousFuture;

class AppTexts extends KeycapLocalizations {
  AppTexts(super.locale) : super.forLocale();

  @override
  String get chooseFileLabel => 'Browse';
}

class AppTextsDelegate extends LocalizationsDelegate<KeycapLocalizations> {
  const AppTextsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<KeycapLocalizations> load(Locale locale) =>
      SynchronousFuture(AppTexts(locale));

  @override
  bool shouldReload(AppTextsDelegate old) => false;
}
```

## What makes a screen Keycap

Each rule has a way to check it.

1. **A key is pressed, a well is read.** All that can be pressed is a cap that stands up from the case, all that is read or
   filled in lies in a well. *Check: no cap that does nothing, and no text that looks like a cap.*
2. **One accent key.** `KeycapButton.accent` is Enter: one to a page. Beside it stands the plain `KeycapButton`;
   `KeycapButton.modifier` is for keys that change what others do, `KeycapButton.text` for the least act. An open dialog
   counts as a page. *Check: at most one accent key can be seen at a time.*
3. **Side by side alike.** Keys side by side have one height and one line of words: only the colour says which is the main
   one. *Check at 360: no key of a pair breaks into two lines.*
4. **On means down.** What is chosen stays pressed down, in the darker plastic, by the part itself.
   *Check: nothing that is on stands higher than what is off.*
5. **Keys stand close, groups apart.** `KeycapSpacing.small` between keys of one group, `KeycapSpacing.large` between groups,
   `KeycapSpacing.regular` in a well. *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or
   `Column`.*
6. **Short legends.** One or two words on a key, with an icon where it helps. *Check at 360: no legend breaks into two lines.*
7. **Printed, not moulded.** Titles are `theme.textTheme.title`, words `theme.textTheme.body`, counts
   `theme.textTheme.figure`; colour on words comes only through `KeycapTone`. *Check: no `TextStyle` and no `Color`.*
8. **It works from the keyboard.** Each act that is done often has a real shortcut, shown with `KeycapKbd` on a computer.
   *Check: do the page's main act without a mouse.*
9. **No key on a key.** A `KeycapCard` holds keys, a key holds words. No `KeycapCard` in a `KeycapCard`.
   *Check: follow each well down.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:keycap_ui/keycap_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No rainbow of keys: one accent, one darker plastic, the rest plain.
- No row of keys that spells a word for decoration.
- No soft, floating card with a shadow: things stand in the case or are cut into it.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of keycap_ui it looks like one of them.
- [ ] The nine rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
