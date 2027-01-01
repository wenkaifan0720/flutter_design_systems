---
name: carbon-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the carbon_ui package, IBM's Carbon Design System for Flutter: which component to use for what, its exact names and parameters, how a page is laid out on a phone and a desktop, in the White and the Gray 100 theme, and a checklist to finish with. Use it whenever a Flutter app depends on carbon_ui or imports package:carbon_ui/carbon_ui.dart and any screen, form, table, list, settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed, or when a page has to follow IBM Carbon.
metadata:
  install-from: package
---

# Screens with carbon_ui

Carbon is IBM's design system for work software: square backgrounds, each one step of grey from the one below it, thin lines,
IBM Plex, and one blue for what can be pressed.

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
flutter pub add carbon_ui
```

```dart
import 'package:carbon_ui/carbon_ui.dart';

void main() => runApp(
  const CarbonApp(
    title: 'Backups',
    debugShowCheckedModeBanner: false,
    home: BackupsPage(),
  ),
);
```

`CarbonApp` is the whole app: Carbon's White theme in light mode and Gray 100 in dark mode, page transitions, toasts and
ui_core's texts. Put no other app widget around it. For Carbon's other two themes give it `CarbonThemeData.g10()` as `theme:` and
`CarbonThemeData.g90()` as `darkTheme:`; for your own accent colour `CarbonThemeData.from(brightness: …, primary: …)` as both.

Icons are `CarbonIcon(CarbonIcons.add)`, 16 wide and high unless they have a `size:`.

## A page

```dart
class BackupsPage extends StatefulWidget {
  const BackupsPage({super.key});

  @override
  State<BackupsPage> createState() => _BackupsPageState();
}

typedef Backup = ({String name, int size, String last});

class _BackupsPageState extends State<BackupsPage> {
  static bool _named(Backup backup, String words) =>
      backup.name.contains(words.toLowerCase());

  int place = 0;
  final failed = {'customers'};
  final table = CarbonTableController<Backup>(
    rowKey: (backup) => backup.name,
    filter: _named,
    rows: const [
      (name: 'customers', size: 84, last: 'Yesterday, 03:00'),
      (name: 'invoices', size: 36, last: 'Today, 03:25'),
      (name: 'orders', size: 212, last: 'Today, 03:10'),
      (name: 'sessions', size: 9, last: 'Today, 03:31'),
    ],
    columns: [
      CarbonDataColumn(
        id: 'name',
        label: 'Database',
        flex: 2,
        sortKey: (backup) => backup.name,
      ),
      CarbonDataColumn(id: 'last', label: 'Last backup', flex: 2),
      CarbonDataColumn(id: 'state', label: 'State'),
      CarbonDataColumn(
        id: 'size',
        label: 'Size',
        numeric: true,
        sortKey: (backup) => backup.size,
      ),
    ],
  );

  @override
  void dispose() {
    table.dispose();
    super.dispose();
  }

  Future<void> _run(String name) async {
    final sure = await showCarbonDialog<bool>(
      context: context,
      builder: (context) => CarbonDialog(
        title: Text('Back up $name now?'),
        content: const Text('It takes about four minutes. Writes wait so long.'),
        actions: [
          CarbonButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          CarbonButton.primary(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Back up'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => failed.remove(name));
    showCarbonToast(
      context,
      '$name is backed up',
      tone: CarbonTone.success,
      lowContrast: true,
    );
  }

  Widget _state(String name) => failed.contains(name)
      ? const CarbonTag(label: Text('Failed'), tone: CarbonTone.danger)
      : const CarbonTag(label: Text('Done'), tone: CarbonTone.success);

  @override
  Widget build(BuildContext context) {
    final phone = MediaQuery.sizeOf(context).width < 672;
    return CarbonScaffold(
      header: const Text('Storage'),
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      destinations: const [
        CarbonDestination(icon: CarbonIcon(CarbonIcons.archive), label: 'Backups'),
        CarbonDestination(icon: CarbonIcon(CarbonIcons.renew), label: 'Restores'),
        CarbonDestination(
          icon: CarbonIcon(CarbonIcons.settings),
          label: 'Settings',
        ),
      ],
      body: CarbonScreen(
        maxWidth: 1200,
        topBar: phone ? const CarbonAppBar(title: Text('Backups')) : null,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CarbonSpacing.spacing06,
          children: [
            if (!phone)
              Text(
                'Backups',
                style: CarbonTheme.of(context).textTheme.heading04,
              ),
            for (final name in failed)
              CarbonBanner(
                tone: CarbonTone.danger,
                lowContrast: true,
                title: Text('$name was not backed up'),
                message: const Text('The disk was full at 03:00.'),
                actions: [
                  CarbonButton.text(
                    small: true,
                    onPressed: () => _run(name),
                    child: const Text('Run again'),
                  ),
                ],
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CarbonToolbar(
                  semanticLabel: 'Databases',
                  children: [
                    Expanded(
                      child: CarbonSearchField(
                        hintText: 'Find a database',
                        onChanged: (words) =>
                            setState(() => table.query = words),
                      ),
                    ),
                    CarbonButton.primary(
                      icon: const CarbonIcon(CarbonIcons.add),
                      onPressed: () {},
                      child: const Text('Add'),
                    ),
                  ],
                ),
                if (phone)
                  CarbonListGroup(
                    children: [
                      for (final backup in table.rows)
                        if (_named(backup, table.query))
                          CarbonListTile(
                            title: Text(backup.name),
                            subtitle: Text(
                              '${backup.last} · ${backup.size} GB',
                            ),
                            trailing: _state(backup.name),
                            onTap: () => _run(backup.name),
                          ),
                    ],
                  )
                else
                  CarbonDataTable<Backup>(
                    controller: table,
                    selectable: false,
                    onActivate: (backup) => _run(backup.name),
                    cell: (backup, column) => switch (column) {
                      'name' => backup.name,
                      'last' => backup.last,
                      'size' => '${backup.size} GB',
                      _ => failed.contains(backup.name) ? 'Failed' : 'Done',
                    },
                    cellBuilder: (context, backup, column) => switch (column) {
                      'name' => Text(backup.name),
                      'last' => Text(backup.last),
                      'size' => Text('${backup.size} GB'),
                      _ => _state(backup.name),
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
```

- `CarbonScaffold` is the app's navigation: a bar at the bottom of a phone, a rail from 600 wide and a sidebar from 1024.
  `CarbonScaffold.branches` gives each destination pages of its own.
- `CarbonScreen` is every page. Its body scrolls by itself, in the page's margins, and starts at the sidebar, as
  Carbon's grid does: put no `ListView` and no `Expanded` around it. A page that is one form takes `maxWidth: 760` on its
  `CarbonScreen`. For a long list set `scroll: false` on it and give it a `ListView.builder`.
- The page's title is in a `CarbonAppBar` on a phone; on a wide window it is the first line of the page, in
  `theme.textTheme.heading04`.
- A table is directly on the page with its `CarbonToolbar` above it; the toolbar's main button is the page's. In a form
  the buttons are below the last field, in a wide window at its start.
- On a computer fields are 40 high and text is 14; on a phone and a tablet fields are 48 high and text is 16. That comes by itself. Set `device: CarbonDevice.mobile` on `CarbonApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(CarbonPageRoute<void>(builder: (context) => const BackupsPage()))`. Its
  `CarbonAppBar` takes `onBack: () => Navigator.of(context).pop()`.

Read [references/form.md](references/form.md) before you write a page whose answers are sent together.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `CarbonSegmentedButton` | `CarbonTabBar`: each tab is a section of its own |
| Two or more sections of one page | `CarbonTabBar` | `CarbonSegmentedButton` |
| The app's 2 to 5 main places | `CarbonScaffold` | `CarbonTabBar`, or a `CarbonNavigationBar` and a `CarbonSideNavigation` joined by hand |
| One of a few options in a form, each worth reading | `CarbonRadioGroup` | `CarbonSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `CarbonSelect` | `CarbonMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `CarbonCombobox` | `CarbonSelect`: too long to scan |
| Several options of a list | `CarbonCheckboxOptions`, or `CarbonTagInput` when there are many | a column of `CarbonSwitch` |
| A setting that takes effect at once | `CarbonSwitch` | `CarbonCheckbox` |
| A yes or no that is sent with a form | `CarbonCheckbox` | `CarbonSwitch` |
| A condition that narrows a list, on or off | `CarbonChip` | `CarbonTabBar`, `CarbonButton` |
| Conditions that people put together, each a field, a comparison and a value | `CarbonFilterEditor` | a `CarbonDialog` with a field for every fact |
| Items of one kind, one under the other | `CarbonListTile` in a `CarbonListGroup` | a `CarbonCard` for each item |
| One subject with its own content and acts | `CarbonCard` | cards inside cards |
| The facts of one record | `CarbonDescriptionList` | `CarbonTable` |
| The same facts of several records | `CarbonDataTable` with its `CarbonTableController`, under a `CarbonToolbar`; on a phone a `CarbonListGroup` | a `CarbonCard` for each record |
| A figure that changes while it is read | `CarbonCounter` | a text that jumps |
| A headline figure | `CarbonStat`; two to four of them in a `Row` | large text in a `CarbonCard` |
| Commands on one thing | `CarbonMenu` from its button; `showCarbonActionSheet` on a phone | `CarbonSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `showCarbonDialog` with a `CarbonDialog`; `isDestructiveAction: true` on its last `CarbonButton.primary` where something is lost | `showCarbonBottomSheet`, `showCarbonToast` |
| A short task or form that leaves the page in place | `showCarbonBottomSheet` | `CarbonDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showCarbonSideSheet`: it is for a short look at an item |
| A short look at an item, over the page | `showCarbonSideSheet` | `CarbonDialog` |
| A few words or one small control beside what they explain | `CarbonPopover` | `CarbonDialog` |
| The name of an icon | `CarbonTooltip` | `CarbonPopover` |
| "Saved", "Deleted" with an Undo | `showCarbonToast` | `CarbonDialog`; `CarbonBanner` |
| An answer where the act was made (Copy to Copied) | `CarbonSwap` in the button | `showCarbonToast` |
| Something that stays true for now (offline, unpaid) | `CarbonBanner` with `lowContrast: true`, above what it is about | `showCarbonToast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showCarbonToast`, `CarbonDialog` |
| Rows that come and go while the list is open | `CarbonAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `CarbonFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `CarbonArrivingText` | a new text at every piece |
| A list with nothing in it yet | `CarbonStatusView`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `CarbonStatusView` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `CarbonStatusView` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `CarbonStatusView` with an error: nothing is broken |
| A list that is loading | `CarbonSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `CarbonSpinner` on an empty page |
| A region that is loading or has failed | `CarbonStatusView`, or `CarbonSkeleton` in the shape of what comes | `CarbonSpinner` alone |
| How far a task has come | `CarbonProgressBar` | `CarbonMeter` |
| How each of several pieces of work stands (a step, an upload) | `CarbonWorkMark` in its row or its `CarbonTimeline` | a `CarbonSpinner` in every row |
| How much of a limit is used | `CarbonMeter`, `CarbonGauge` | `CarbonProgressBar` |
| Values over time | `CarbonLineChart`; `CarbonAreaChart` for a running total | `CarbonBarChart` with 30 bars |
| Amounts side by side | `CarbonBarChart` | `CarbonPieChart` |
| Shares of a whole, up to 6 | `CarbonPieChart` | more shares than that: `CarbonBarChart` shows them |
| A trend inside a row or a tile | `CarbonSparkline` | `CarbonLineChart` |
| Thousands of rows, or cells that people select, copy and type in as in a spreadsheet | `CarbonDataGrid` | `CarbonDataTable` with a field in every cell |
| The status of something (done, failed) | `CarbonTag` with a `tone:` | coloured text |
| What kind of thing it is (a region, a team) | `CarbonTag` with a `type:`, one colour for each kind | `CarbonTag` with a `tone:`: green says that something is well |
| Where a page is, on every page below the first | `CarbonBreadcrumb` above the page's title | a row of `CarbonLink` |
| A setting with its switch | `CarbonSwitchListTile` in a `CarbonListGroup` | `CarbonSwitch` set beside a text by hand |
| Fields of a form | a `Column` with `CarbonSpacing.spacing07` between them; `CarbonField` goes around a control that has no label or no error of its own | labels written by hand |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like IBM Carbon's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `RawButton` is a press area that draws nothing: it works
with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `CarbonFrame` draws the
background and the lines and fades to new ones by itself, and `CarbonFocusBorder` draws the focus border. For what else
moves, `theme.motion` has Carbon's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve
of one. [references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and
what each of these takes.

## On every screen

- **Width.** On a wide window the content starts at the side navigation, as Carbon's grid does, and is at most 1200 wide, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `CarbonApp`. The parts' own words and the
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
extend `DefaultRawWidgetsLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `CarbonApp`:

```dart
import 'package:flutter/foundation.dart' show SynchronousFuture;

class AppTexts extends DefaultRawWidgetsLocalizations {
  AppTexts(super.locale) : super.forLocale();

  @override
  String get searchFieldLabel => 'Find';
}

class AppTextsDelegate extends LocalizationsDelegate<RawWidgetsLocalizations> {
  const AppTextsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<RawWidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture(AppTexts(locale));

  @override
  bool shouldReload(AppTextsDelegate old) => false;
}
```

## What makes a screen IBM Carbon

Each rule has a way to check it.

1. **One primary button.** `CarbonButton.primary` is the page's main action. `CarbonButton` is beside a primary one as the
   other choice, `CarbonButton.tertiary` alone for a less important action, `CarbonButton.text` in rows and bars. An open
   dialog counts as a page. *Check: at most one `CarbonButton.primary` can be seen at a time.*
2. **Layers, not shadows.** What is on something is one step of grey away from it: `CarbonCard`, `CarbonListGroup` and
   `CarbonLayer` take that step. Only what floats over the page (a menu, a toast) has a shadow, its own.
   *Check: no `BoxShadow`, and no background colour set by hand to set something apart.*
3. **Square.** Boxes, fields and buttons have square corners; only a tag, a switch and a radio button are round.
   *Check: no `BorderRadius` in the app.*
4. **Blue can be pressed.** Blue is what can be pressed or what is selected. Titles, numbers and icons are
   `theme.colors.textPrimary` and `theme.colors.textSecondary`. *Check: press each blue thing; something happens.*
5. **A state is said in words.** Red, yellow and green come with a text, in a `CarbonTag`, a `CarbonBanner` or a toast.
   *Check: in a grey copy of the picture one can still see what failed.*
6. **Label at the start, icon at the end.** A `CarbonButton` puts its label at the start and its `icon:` at the end by
   itself. A button names the action (Back up, not OK). *Check: no centred text in a button, no button called Yes or OK.*
7. **A dialog's buttons fill its bottom.** Two halves, the main action last. The title asks the question, the text says what
   follows. *Check: the last of `actions:` of a `CarbonDialog` is the `CarbonButton.primary`.*
8. **Small and even type.** `theme.textTheme.bodyCompact01` for rows and labels of controls, `theme.textTheme.body01` for
   text to read, `theme.textTheme.label01` for the label above a value, `theme.textTheme.headingCompact01` for the heading of a group.
   *Check: no `TextStyle`, and no size above `theme.textTheme.heading04` except for a number.*
9. **Carbon's spacing.** `CarbonSpacing.spacing05` inside a box, `CarbonSpacing.spacing06` between the sections of a page,
   `CarbonSpacing.spacing07` between fields and between large sections; a table touches its toolbar.
   *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:carbon_ui/carbon_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No round button that floats over the page: the main action is in the page.
- No box around a table, and no striped rows together with lines: one of them is enough.
- No illustration to fill an empty corner; space is part of the grid.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of carbon_ui it looks like one of them.
- [ ] The nine rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
