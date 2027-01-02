---
name: material-expressive-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the material_expressive_ui package, the Material 3 Expressive design system: which part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on material_expressive_ui or imports package:material_expressive_ui/material_expressive_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with material_expressive_ui

Material 3 Expressive says what matters by size, shape and a tonal colour: large rounded containers, heavy type for the one
thing, buttons that change their shape under a finger on springs. The rest of the page stays plain Material.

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
flutter pub add material_expressive_ui
```

```dart
import 'dart:math' as math;

import 'package:material_expressive_ui/material_expressive_ui.dart';

void main() => runApp(
  const ExpressiveApp(
    title: 'Runs',
    debugShowCheckedModeBanner: false,
    home: RunsPage(),
  ),
);
```

`ExpressiveApp` is the whole app: light and dark after the device, page motion, snackbars, the words of every part. Put no
`MaterialApp` around it. For a brand colour give it two themes:
`ExpressiveThemeData.from(seed: …, brightness: Brightness.light)` as `theme:` and the dark one as `darkTheme:`. Every role
grows from the seed; set no single role by hand.

Icons are `ExpressiveIcon(ExpressiveSymbols.add)`: they fill when their part is chosen.

## A page

```dart
/// A page of the app: its bar and its scrolling body on one margin.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.body,
    this.actions = const [],
    this.maxWidth = 1200,
  });

  final String title;
  final Widget body;
  final List<Widget> actions;

  /// 1200 for a page of several parts, 760 for a form, settings or one list.
  final double maxWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final side = math.max(
        box.maxWidth < 600 ? ExpressiveSpacing.s16 : ExpressiveSpacing.s24,
        (box.maxWidth - maxWidth) / 2,
      );
      return ExpressiveScaffold(
        topBar: ExpressiveAppBar(
          title: Text(title),
          size: ExpressiveAppBarSize.medium,
          actions: actions,
          style: ExpressiveComponentThemeData(
            padding: WidgetStatePropertyAll(
              // The bar has 16 of its own.
              EdgeInsets.symmetric(horizontal: side - ExpressiveSpacing.s16),
            ),
          ),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: side,
          vertical: ExpressiveSpacing.s16,
        ),
        body: body,
      );
    },
  );
}

class RunsPage extends StatefulWidget {
  const RunsPage({super.key});

  @override
  State<RunsPage> createState() => _RunsPageState();
}

class _RunsPageState extends State<RunsPage> {
  int place = 0;
  final runs = [
    ('Along the river', '7.2 km, today'),
    ('Two hills', '8.1 km, on Tuesday'),
    ('Slow and flat', '3.4 km, on Sunday'),
  ];

  Future<void> _remove(int i) async {
    final run = runs[i];
    final sure = await showExpressiveDialog<bool>(
      context: context,
      builder: (context) => ExpressiveDialog(
        icon: const ExpressiveIcon(ExpressiveSymbols.delete),
        title: const Text('Delete this run?'),
        text: Text('“${run.$1}” leaves your week.'),
        actions: const [
          ExpressiveDialogAction(Text('Keep'), value: false),
          ExpressiveDialogAction(Text('Delete'), value: true),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => runs.remove(run));
    showExpressiveSnackBar(
      context,
      'Run deleted',
      actionLabel: 'Undo',
      onAction: () => setState(() => runs.insert(i, run)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final goal = ExpressiveCard.filled(
      padding: const EdgeInsets.all(ExpressiveSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ExpressiveSpacing.s16,
        children: [
          ExpressiveStat(
            label: const Text('This week'),
            value: 18.7,
            fractionDigits: 1,
            unit: 'km',
            supporting: const Text('6.3 to go'),
            size: ExpressiveStatSize.large,
            emphasized: true,
          ),
          const ExpressiveLinearProgressIndicator(
            value: .75,
            wavy: true,
            expand: true,
            semanticLabel: 'Three quarters of the week’s goal',
          ),
        ],
      ),
    );
    final list = ExpressiveListSection(
      header: const Text('Last runs'),
      children: [
        for (final (i, (name, note)) in runs.indexed)
          ExpressiveListTile(
            leading: const ExpressiveIcon(ExpressiveSymbols.directionsRun),
            title: Text(name),
            subtitle: Text(note),
            trailing: ExpressiveIconButton(
              const ExpressiveIcon(ExpressiveSymbols.delete),
              semanticLabel: 'Delete “$name”',
              onPressed: () => _remove(i),
            ),
          ),
      ],
    );
    const days = ExpressiveCard.outlined(
      padding: EdgeInsets.all(ExpressiveSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ExpressiveSpacing.s16,
        children: [
          ExpressiveText('Kilometres a day', role: ExpressiveTextRole.title),
          ExpressiveBarChart(
            semanticLabel: 'Kilometres run on each day of this week',
            points: [
              ExpressiveChartPoint('Mon', 0),
              ExpressiveChartPoint('Tue', 8.1),
              ExpressiveChartPoint('Wed', 0),
              ExpressiveChartPoint('Thu', 3.4),
              ExpressiveChartPoint('Fri', 7.2),
            ],
          ),
        ],
      ),
    );
    return ExpressiveAppShell(
      destinations: const [
        ExpressiveNavItem(
          ExpressiveIcon(ExpressiveSymbols.directionsRun),
          Text('Runs'),
        ),
        ExpressiveNavItem(
          ExpressiveIcon(ExpressiveSymbols.map),
          Text('Routes'),
        ),
        ExpressiveNavItem(
          ExpressiveIcon(ExpressiveSymbols.group),
          Text('Friends'),
        ),
      ],
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      action: ExpressiveFloatingActionButton(
        icon: const ExpressiveIcon(ExpressiveSymbols.add),
        semanticLabel: 'Start a run',
        onPressed: () {},
      ),
      body: AppPage(
        title: 'Runs',
        body: MediaQuery.sizeOf(context).width >= 1200
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: ExpressiveSpacing.s24,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: ExpressiveSpacing.s16,
                      children: [goal, days],
                    ),
                  ),
                  Expanded(child: list),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: ExpressiveSpacing.s16,
                children: [goal, list, days],
              ),
      ),
    );
  }
}
```

- Keep `AppPage` for every page of the app: bar and body stand on one margin, and on a wide window they keep to the middle.
- The body scrolls by itself: put no `ListView` or `SingleChildScrollView` round it. For hundreds of rows set
  `scroll: false` on `ExpressiveScaffold` and give it a `ListView.builder`.
- Because the body scrolls, its height has no end: a `Row` in it keeps `crossAxisAlignment: CrossAxisAlignment.start`.
- `ExpressiveAppShell` holds the app's places: a bar on a phone, a rail from 600 and the rail opened from 1200. The app's one
  act is its `action:`, above the bar on a phone and at the head of the rail. A page with an act of its own has it as
  `floating:` of `ExpressiveScaffold`, a form has it in the `footer:`; never both.
- Another page: `Navigator.of(context).push(ExpressivePageRoute<void>(builder: (context) => const RunsPage()))`. The bar shows
  its way back by itself.
- A form is checked when it is sent: `RawForm` stands round the page, `ExpressiveTextField` takes a `validator:`, and
  the button, in a `Builder` of its own, calls `RawForm.of(context).submit()`. What is wrong then stands at its field,
  and the first one takes the focus.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `ExpressiveSegmentedButton` | `ExpressiveTabBar`: each tab is a section of its own |
| Two or more sections of one page | `ExpressiveTabBar` | `ExpressiveSegmentedButton` |
| The app's 2 to 5 main places | `ExpressiveAppShell` | `ExpressiveTabBar`, or a `ExpressiveNavigationBar` and a `ExpressiveNavigationDrawer` joined by hand |
| One of a few options in a form, each worth reading | `ExpressiveRadioGroup` | `ExpressiveSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `ExpressiveSelect` | `ExpressiveMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `ExpressiveCombobox` | `ExpressiveSelect`: too long to scan |
| Several options of a list | `ExpressiveCheckboxGroup`, or `ExpressiveMultiSelect` when there are many | a column of `ExpressiveSwitch` |
| A setting that takes effect at once | `ExpressiveSwitch` | `ExpressiveCheckbox` |
| A yes or no that is sent with a form | `ExpressiveCheckbox` | `ExpressiveSwitch` |
| A condition that narrows a list, on or off | `ExpressiveChip` | `ExpressiveTabBar`, `ExpressiveFilledButton` |
| Conditions that people put together, each a field, a comparison and a value | `ExpressiveFilterEditor` | a `ExpressiveDialog` with a field for every fact |
| Items of one kind, one under the other | `ExpressiveListTile` in a `ExpressiveListSection` | a `ExpressiveCard` for each item |
| One subject with its own content and acts | `ExpressiveCard` | cards inside cards |
| The facts of one record | `ExpressiveDescriptionList` | `ExpressiveTable` |
| The same facts of several records | `ExpressiveTable`; `ExpressiveDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `ExpressiveCounter` | a text that jumps |
| A headline figure | `ExpressiveStat` | large text in a `ExpressiveCard` |
| An answer that is needed before going on (delete, discard) | `ExpressiveDialog` | `showExpressiveBottomSheet`, `showExpressiveSnackBar` |
| A short task or form that leaves the page in place | `showExpressiveBottomSheet` | `ExpressiveDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `ExpressiveSheet.show`: it is for a short look at an item |
| A short look at an item, over the page | `ExpressiveSheet.show` | `ExpressiveDialog` |
| A few words or one small control beside what they explain | `ExpressivePopover` | `ExpressiveDialog` |
| The name of an icon | `ExpressiveTooltip` | `ExpressivePopover` |
| "Saved", "Deleted" with an Undo | `showExpressiveSnackBar` | `ExpressiveDialog`; `ExpressiveBanner` |
| An answer where the act was made (Copy to Copied) | `ExpressiveSwap` in the button | `showExpressiveSnackBar` |
| Something that stays true for now (offline, unpaid) | `ExpressiveBanner` | `showExpressiveSnackBar`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showExpressiveSnackBar`, `ExpressiveDialog` |
| Rows that come and go while the list is open | `ExpressiveAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `ExpressiveFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `ExpressiveArrivingText` | a new text at every piece |
| A list with nothing in it yet | `ExpressiveEmptyState`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `ExpressiveEmptyState` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `ExpressiveEmptyState` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `ExpressiveStatusView` with an error: nothing is broken |
| A list that is loading | `ExpressiveSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `ExpressiveCircularProgressIndicator` on an empty page |
| A region that is loading or has failed | `ExpressiveStatusView`, or `ExpressiveSkeleton` in the shape of what comes | `ExpressiveCircularProgressIndicator` alone |
| How far a task has come | `ExpressiveLinearProgressIndicator` | `ExpressiveMeter` |
| How each of several pieces of work stands (a step, an upload) | `ExpressiveWorkMark` in its row or its `ExpressiveTimeline` | a `ExpressiveCircularProgressIndicator` in every row |
| How much of a limit is used | `ExpressiveMeter`, `ExpressiveGauge` | `ExpressiveLinearProgressIndicator` |
| Values over time | `ExpressiveLineChart`; `ExpressiveAreaChart` for a running total | `ExpressiveBarChart` with 30 bars |
| Amounts side by side | `ExpressiveBarChart` | `ExpressivePieChart` |
| Shares of a whole, up to 6 | `ExpressivePieChart` | more shares than that: `ExpressiveBarChart` shows them |
| A trend inside a row or a tile | `ExpressiveSparkline` | `ExpressiveLineChart` |
| The one thing people come to do | `ExpressiveFloatingActionButton`; `ExpressiveFabMenu` for two to six kinds of it | an `ExpressiveFilledButton` at the end of a long page |
| Two to five choices that belong together (day, week, month) | `ExpressiveSegmentedButton`; `ExpressiveButtonGroup` for acts, which give way to the one pressed | `ExpressiveChip` |
| One of a few options worth a picture and a line | `ExpressiveChoiceGroup` | `ExpressiveRadioGroup` |
| A wait of a few seconds | `ExpressiveLoadingIndicator`: a shape that changes | `ExpressiveCircularProgressIndicator` |
| How far something has come that the page is about | `ExpressiveLinearProgressIndicator(wavy: true)` | the same wave on every row |
| Rows of a page | `ExpressiveListSection`: each row its own container, two apart | rows with a divider between them |
| Tools for what is on the page | `ExpressiveFloatingToolbar` | a second app bar |
| Thousands of rows, or cells that people select, copy and type in as in a spreadsheet | `ExpressiveDataGrid` | `ExpressiveDataTable` with a field in every cell |
| Meetings, bookings or shifts, by days and hours | `ExpressiveSchedule` | an `ExpressiveCalendar` with a list under it |
| Commands on one thing, on a phone | `showExpressiveBottomSheet` with rows in it | a dialog with a list |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Material 3 Expressive's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `ExpressivePressable` is the press area and the surface
in one: it changes its shape and its colour in each state, with Material's ripple and focus ring. For what else moves,
`ExpressiveSpringTween` moves a value on one of the springs that `ExpressiveMotionKey` names.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `ExpressiveApp`. The parts' own words and the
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
extend `ExpressiveLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `ExpressiveApp`:

```dart
import 'package:flutter/foundation.dart' show SynchronousFuture;

class AppTexts extends ExpressiveLocalizations {
  AppTexts(super.locale) : super.forLocale();

  @override
  String get tryAgain => 'Once more';
}

class AppTextsDelegate extends LocalizationsDelegate<ExpressiveLocalizations> {
  const AppTextsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<ExpressiveLocalizations> load(Locale locale) =>
      SynchronousFuture(AppTexts(locale));

  @override
  bool shouldReload(AppTextsDelegate old) => false;
}
```

## What makes a screen Material 3 Expressive

Each rule has a way to check it.

1. **One thing is large.** A page has one hero: the largest type, the fullest shape or the one tonal colour, not all three on
   three things. *Check: look at the page from far; one part is seen first.*
2. **One filled act.** The floating button or one `ExpressiveFilledButton` is the page's act. The next is
   `ExpressiveFilledButton.tonal`, then `ExpressiveOutlinedButton`, then `ExpressiveTextButton`. Buttons side by side have one
   `size:`. *Check: count the filled ones; at most one, and an open dialog counts as a page of its own.*
3. **Colour comes in pairs.** Words on a container take its own partner: `theme.colors.onPrimaryContainer` on
   `theme.colors.primaryContainer`. Tertiary is for the rare contrast. *Check: each coloured surface has its on-colour, and no
   `Color(0x` stands outside the seed.*
4. **A card has room.** `ExpressiveCard` brings none: give it `padding: const EdgeInsets.all(ExpressiveSpacing.s16)`, unless a
   picture fills it. *Check: no word touches a card's edge.*
5. **Tone, not shadow.** Surfaces are set off by `theme.colors.surfaceContainer` and its steps. Only what floats has a
   shadow. *Check: no `BoxShadow`, and `ExpressiveCard.elevated` only over a picture.*
6. **Shape has a job.** Round corners grow with the part; a chosen or pressed part changes its shape by itself. One of
   Material's special shapes marks one picture or one button, not a row of them. *Check: at most one
   `ExpressiveMaterialShapeBorder` on a page.*
7. **Emphasized type on one line.** `ExpressiveText(emphasized: true)` or `emphasized: true` on `ExpressiveStat` for the hero
   and the chosen thing; all else is plain. *Check: count them.*
8. **Springs do the moving.** The parts move on the theme's motion. *Check: no `Curves.` and no `AnimatedContainer`.*
9. **Its own distances.** `ExpressiveSpacing.s16` in a card and between parts, `ExpressiveSpacing.s24` between two columns,
   `ExpressiveSpacing.s8` between things in a row. *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a
   `Row` or `Column`.*
10. **A width for reading.** `AppPage` holds a page of several parts to 1200, and with 760 a form, settings or one list.
   *Check at 1440 and 2560: nothing runs from edge to edge, and the page's name stands over what is under it.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:material_expressive_ui/material_expressive_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No sheet with Cancel and a list of commands as on an iPhone, no wheel to pick from, no hover cards: Material has none.
- No second floating button, and none over a page that has a footer.
- No capitals on buttons, no divider under a title.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of material_expressive_ui it looks like one of them.
- [ ] The ten rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
