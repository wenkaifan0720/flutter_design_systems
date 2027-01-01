---
name: minimal-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the minimal_ui package, the Minimal design system: which component to use for what, its exact names and parameters, how a page is laid out on a phone and a desktop, in light and dark mode, and a checklist to finish with. Use it whenever a Flutter app depends on minimal_ui or imports package:minimal_ui/minimal_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with minimal_ui

Minimal has neutral backgrounds, thin lines in place of boxes, small text and one accent colour. Rows and forms are directly
on the page; order, font weight and aligned numbers show what matters, not frames or colour.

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
flutter pub add minimal_ui lucide_icons_flutter
```

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

void main() => runApp(
  const MinimalApp(
    title: 'Issues',
    debugShowCheckedModeBanner: false,
    home: IssuesPage(),
  ),
);
```

`MinimalApp` is the whole app: light and dark mode as the device has it, page transitions, toasts and ui_core's texts. Put no
other app widget around it. For your own accent colour give it two themes: `MinimalThemeData.from(primary: …)` as `light:` and
the same with `brightness: Brightness.dark` as `dark:`.

Icons are `LucideIcons`, given to a component as `Icon(LucideIcons.plus)`: it sets their size, stroke and
colour.

## A page

```dart
class IssuesPage extends StatefulWidget {
  const IssuesPage({super.key});

  @override
  State<IssuesPage> createState() => _IssuesPageState();
}

class _IssuesPageState extends State<IssuesPage> {
  static const issues = [
    ('Login code arrives late', MinimalPriority.urgent, 'Today'),
    ('Search forgets the filter', MinimalPriority.high, 'Wed'),
    ('Receipts print twice', MinimalPriority.medium, 'Fri'),
    ('Maps are too dim at night', MinimalPriority.low, '12 Jan'),
    ('Export leaves out notes', MinimalPriority.low, '15 Jan'),
  ];

  final closed = <String>{'Receipts print twice'};

  Future<void> _close(String issue) async {
    final sure = await showMinimalDialog<bool>(
      context,
      builder: (context) => MinimalDialog(
        title: const Text('Close this issue?'),
        message: Text('“$issue” leaves the open list.'),
        confirmLabel: const Text('Close issue'),
        cancelLabel: const Text('Keep open'),
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => closed.add(issue));
    showMinimalSnackBar(
      context,
      'Issue closed',
      actionLabel: 'Undo',
      onAction: () => setState(() => closed.remove(issue)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final figures = MinimalStatRow.joined(
      children: [
        MinimalStat(label: 'Open', value: '${issues.length - closed.length}'),
        const MinimalStat(label: 'Due today', value: '1'),
        const MinimalStat(label: 'Median age', value: '2 d'),
      ],
    );
    final list = MinimalListSection(
      gutter: false,
      children: [
        for (final (issue, priority, due) in issues)
          MinimalListTile(
            leading: MinimalStatusIcon(
              closed.contains(issue)
                  ? MinimalTaskStatus.done
                  : MinimalTaskStatus.todo,
            ),
            title: Text(issue),
            meta: Text(due),
            metaWidth: 48,
            trailing: MinimalPriorityIcon(priority),
            muted: closed.contains(issue),
            onTap: closed.contains(issue) ? null : () => _close(issue),
          ),
      ],
    );
    const week = MinimalSection(
      title: 'Closed this week',
      count: Text('24'),
      child: MinimalBarChart(
        [3, 6, 4, 7, 4],
        labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
        height: 180,
        semanticLabel: 'Issues closed on each day of this week',
      ),
    );
    final wide = MediaQuery.sizeOf(context).width >= MinimalLayout.expanded;
    return MinimalScaffold(
      maxWidth: wide ? 1200 : null,
      topBar: MinimalAppBar(
        title: 'Issues',
        actions: [
          MinimalButton(
            icon: const Icon(LucideIcons.plus),
            onPressed: () {},
            child: const Text('New issue'),
          ),
        ],
      ),
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: MinimalSpacing.s40,
              children: [
                Expanded(flex: 3, child: list),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: MinimalSpacing.s24,
                    children: [figures, week],
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: MinimalSpacing.s24,
              children: [figures, list, week],
            ),
    );
  }
}
```

- The body scrolls by itself: put no `ListView` or `SingleChildScrollView` around it. For hundreds of rows set
  `scroll: false` on `MinimalScaffold` and give it a `ListView.builder`.
- Because the body scrolls, its height has no end: a `Row` in it keeps `crossAxisAlignment: CrossAxisAlignment.start`.
- A page to look through has its main action at the end of `MinimalAppBar`, in `actions:`. A form has it in the `footer:` of
  `MinimalScaffold`; with a total or a count beside it, as a `MinimalActionBar`. There is no floating button.
- Two to five main pages: `MinimalAppShell.branches` with a `MinimalScaffold` for each. It is a tab bar on a phone, a
  rail from 600 and a sidebar from 960.
- On a computer controls are 28 high and rows of a menu 32; on a phone and a tablet controls are 32 high and rows of a menu 40. That comes by itself. Set `device: MinimalDevice.mobile` on `MinimalApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(MinimalPageRoute<void>(builder: (context) => const IssuesPage()))`. The bar
  shows its back button by itself.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `MinimalSegmentedButton` | `MinimalTabBar`: each tab is a section of its own |
| Two or more sections of one page | `MinimalTabBar` | `MinimalSegmentedButton` |
| The app's 2 to 5 main places | `MinimalAppShell` | `MinimalTabBar`, or a `MinimalNavigationBar` and a `MinimalNavigationDrawer` joined by hand |
| One of a few options in a form, each worth reading | `MinimalRadioGroup` | `MinimalSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `MinimalSelect` | `MinimalMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `MinimalCombobox` | `MinimalSelect`: too long to scan |
| Several options of a list | `MinimalCheckboxGroup`, or `MinimalMultiSelect` when there are many | a column of `MinimalSwitch` |
| A setting that takes effect at once | `MinimalSwitch` | `MinimalCheckbox` |
| A yes or no that is sent with a form | `MinimalCheckbox` | `MinimalSwitch` |
| A condition that narrows a list, on or off | `MinimalChip` | `MinimalTabBar`, `MinimalButton` |
| Conditions that people put together, each a field, a comparison and a value | `MinimalFilterEditor` | a `MinimalDialog` with a field for every fact |
| Items of one kind, one under the other | `MinimalListTile` in a `MinimalListSection` | a `MinimalCard` for each item |
| One subject with its own content and acts | `MinimalCard` | cards inside cards |
| The facts of one record | `MinimalDescriptionList` | `MinimalTable` |
| The same facts of several records | `MinimalTable`; `MinimalDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `MinimalCounter` | a text that jumps |
| A headline figure | `MinimalStat` | large text in a `MinimalCard` |
| Commands on one thing | `MinimalMenu` from its button; `showMinimalActionSheet` on a phone | `MinimalSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `MinimalDialog` | `showMinimalBottomSheet`, `showMinimalSnackBar` |
| A short task or form that leaves the page in place | `showMinimalBottomSheet` | `MinimalDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showMinimalSheet`: it is for a short look at an item |
| A short look at an item, over the page | `showMinimalSheet` | `MinimalDialog` |
| A few words or one small control beside what they explain | `MinimalPopover` | `MinimalDialog` |
| The name of an icon | `MinimalTooltip` | `MinimalPopover` |
| "Saved", "Deleted" with an Undo | `showMinimalSnackBar` | `MinimalDialog`; `MinimalBanner` |
| An answer where the act was made (Copy to Copied) | `MinimalSwap` in the button | `showMinimalSnackBar` |
| Something that stays true for now (offline, unpaid) | `MinimalBanner` | `showMinimalSnackBar`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showMinimalSnackBar`, `MinimalDialog` |
| Rows that come and go while the list is open | `MinimalAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `MinimalFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `MinimalArrivingText` | a new text at every piece |
| A list with nothing in it yet | `MinimalEmptyState`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `MinimalEmptyState` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `MinimalEmptyState` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `MinimalStatusView` with an error: nothing is broken |
| A list that is loading | `MinimalSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `MinimalCircularProgressIndicator` on an empty page |
| A region that is loading or has failed | `MinimalStatusView`, or `MinimalSkeleton` in the shape of what comes | `MinimalCircularProgressIndicator` alone |
| How far a task has come | `MinimalLinearProgressIndicator` | `MinimalMeter` |
| How each of several pieces of work stands (a step, an upload) | `MinimalStatusIcon` in its row or its `MinimalTimeline` | a `MinimalCircularProgressIndicator` in every row |
| How much of a limit is used | `MinimalMeter`, `MinimalGauge` | `MinimalLinearProgressIndicator` |
| Values over time | `MinimalLineChart`; `MinimalAreaChart` for a running total | `MinimalBarChart` with 30 bars |
| Amounts side by side | `MinimalBarChart` | `MinimalPieChart` |
| Shares of a whole, up to 6 | `MinimalPieChart` | more shares than that: `MinimalBarChart` shows them |
| A trend inside a row or a tile | `MinimalSparkline` | `MinimalLineChart` |
| A page of settings | `MinimalFormSection` for each subject, with `MinimalFormRow` in it: the label, and a `MinimalSwitch` or the value as `trailing:` | a `MinimalCard` for each setting |
| One of two to four short words, all in view | `MinimalSegmentedButton` | `MinimalSelect`: it hides them |
| One of a few options that need a line of text each | `MinimalSelectionGroup` with `MinimalChoiceRow` | `MinimalSegmentedButton` |
| Fields of a form | `MinimalTextFormField` in a `MinimalForm`, sent with `MinimalForm.submit(context)` | `MinimalTextField` with checks of your own |
| The properties of a new thing (due, priority, project) | `MinimalPropertyBar` with `MinimalPropertyPill` | a field with a label for each |
| Filters over a list | `MinimalFilterBar` | `MinimalTabBar` |
| Where a piece of work stands | `MinimalStatusIcon` before its title | a coloured row or a coloured title |
| Rows, cards or folders that people drag from one part of a page to another | `RawDragArea` round both; a `MinimalTreeView` takes them with `onAccept:` | a menu with Move to as the only way |
| The status of a record (Paid, Late) | `MinimalTag` or `MinimalStatusBadge` with a `tone:` | coloured text |
| The main numbers of a page | `MinimalStatRow.joined` with two to four `MinimalStat` | a `MinimalCard` for each number |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Minimal's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `MinimalPressable` makes any widget a button that shows
hover, press and the keyboard focus as Minimal's do. The theme has the colours and corners of the box. For what else
moves, `MinimalMotion.of(context)` has the durations and their curve.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `MinimalApp`. The parts' own words and the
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
extend `MinimalLocalizationsEn` and give `AppTextsDelegate()` to `localizationsDelegates:` of `MinimalApp`:

```dart
import 'package:flutter/foundation.dart' show SynchronousFuture;

class AppTexts extends MinimalLocalizationsEn {
  AppTexts(super.locale) : super.forLocale();

  @override
  String get noActivity => 'Nothing yet';
}

class AppTextsDelegate extends LocalizationsDelegate<MinimalLocalizations> {
  const AppTextsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MinimalLocalizations> load(Locale locale) =>
      SynchronousFuture(AppTexts(locale));

  @override
  bool shouldReload(AppTextsDelegate old) => false;
}
```

## What makes a screen Minimal

Each rule has a way to check it.

1. **Lines, not boxes.** `MinimalListSection`, `MinimalFormSection`, `MinimalSection`, `MinimalTable` and charts are
   directly on the page. `MinimalCard` is for one thing that is separate (a plan, a note, an order's total).
   *Check: no list, form, table or chart is in a `MinimalCard`, and no card in a card.*
2. **One main action.** The plain `MinimalButton` has the accent colour: it is the page's main action. Others take
   `variant: MinimalButtonVariant.secondary` or `variant: MinimalButtonVariant.ghost`; what deletes takes
   `variant: MinimalButtonVariant.destructive`. *Check: on any page at most one plain `MinimalButton` can be seen.*
3. **Colour shows a state.** It comes from a `MinimalTone` on a `MinimalTag`, a `MinimalStatusBadge` or a `MinimalStat`,
   always with a word or a number. *Check: no row, title or background is coloured as decoration.*
4. **Numbers align.** Money, days and times come from `MinimalFormat`; an id, a time or a code is in `theme.text.mono`, a
   number that matters in `theme.text.figure`. In a list they are in `meta:` of `MinimalListTile`, with one `metaWidth:` for
   all rows, so that what is before them aligns too. *Check: go down the end of a list: icons are below icons, and numbers
   end on one line.*
5. **Small headings.** `MinimalSection`, `MinimalFormSection` and `MinimalSectionHeader` show their title in small
   capitals by themselves: write it in sentence case. `theme.text.h1` and larger are for a page that is one text.
   *Check: no text typed in capitals; no heading larger than the bar's title on a page of lists.*
6. **Dense, and the same everywhere.** A `MinimalListTile` is 44 high, with `dense: true` 36; a button, a field and a select in one
   line share their height. For more or less space set `density:` on `MinimalApp`, never a height on one component.
   *Check: no `SizedBox` with a height and no `Padding` around a row, a field or a button.*
7. **Supporting text has its own style.** A second line, a note and a caption take `theme.text.caption` or
   `theme.colors.mutedForeground`; no third grey. *Check: no `TextStyle(`, no opacity on text.*
8. **Its own spacing.** `MinimalSpacing.s24` between sections of a page, `MinimalSpacing.s16` between fields,
   `MinimalSpacing.s8` between things in a row, `MinimalSpacing.s40` between two columns.
   *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*
9. **A width for reading.** `MinimalScaffold` takes `maxWidth: MinimalLayout.contentWidth(context)` for one list and
   `maxWidth: MinimalLayout.formWidth(context)` for a form or settings; a page of two columns goes to 1200.
   *Check at 1440: a label and its control are never more than 640 apart, and no page of several sections is one narrow
   column beside an empty half.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:minimal_ui/minimal_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No shadow on the page: only what floats (a menu, a dialog, a toast) has one, and it brings its own.
- No filled panel behind a group, no icon in a coloured square, no emoji, no gradient.
- No second accent colour. The colour of a category is a small dot or a chart.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of minimal_ui it looks like one of them.
- [ ] The nine rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
