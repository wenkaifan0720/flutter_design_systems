---
name: frosted-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the frosted_ui package, the Frosted design system: which part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on frosted_ui or imports package:frosted_ui/frosted_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with frosted_ui

Frosted is panes of clear glass on a pale canvas lit by soft colour, dark glass on a night canvas in dark mode. Almost
everything is quiet: one dark button carries the page, colour stays in small marks, figures are set large.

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
flutter pub add frosted_ui lucide_icons_flutter
```

```dart
import 'package:frosted_ui/frosted_ui.dart';

void main() => runApp(
  FrostedApp(
    title: 'Rooms',
    debugShowCheckedModeBanner: false,
    home: const RoomsPage(),
  ),
);
```

`FrostedApp` is the whole app: light and dark after the device, the background, page motion, toasts, the words of every
part. Put no other app widget around it. For a brand colour give it two themes: `FrostedThemeData.from(accent: …)` as
`theme:` and the same with `brightness: Brightness.dark` as `darkTheme:`.

Icons are `FrostedGlyphs.add`, `FrostedGlyphs.settings` and so on. For one it lacks, import
`package:lucide_icons_flutter/lucide_icons.dart` and use `LucideIcons`.

## A page

```dart
class RoomsPage extends StatefulWidget {
  const RoomsPage({super.key});

  @override
  State<RoomsPage> createState() => _RoomsPageState();
}

class _RoomsPageState extends State<RoomsPage> {
  final booked = <String>{'Library'};

  Future<void> _book(String room) async {
    final sure = await FrostedDialog.show(
      context,
      title: 'Book $room?',
      message: 'Today, 14:00 to 15:00.',
      confirmLabel: 'Book',
      cancelLabel: 'Not now',
    );
    if (sure != true || !mounted) return;
    setState(() => booked.add(room));
    showFrostedSnackBar(context, Text('$room is booked'));
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.frostedTheme;
    final gap = FrostedBreakpoints.gap(context);
    final rooms = FrostedListSection(
      title: const Text('Rooms'),
      hairlines: true,
      rows: [
        for (final (i, room) in const ['Library', 'Studio', 'Attic'].indexed)
          FrostedListTile(
            leading: FrostedMonogram(room, hue: theme.hue(i)),
            title: Text(room),
            meta: const Text('8 seats'),
            trailing: booked.contains(room)
                ? const FrostedTag(Text('Booked'), tone: FrostedTone.success)
                : null,
            onPressed: () => _book(room),
          ),
      ],
    );
    final use = FrostedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const FrostedCardHeader(Text('Hours booked')),
          FrostedBarChart(
            label: 'Hours booked',
            labels: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
            series: const [
              FrostedChartSeries('Hours', [6, 9, 7, 11, 4]),
            ],
          ),
        ],
      ),
    );
    return FrostedScaffold(
      maxWidth: 1200,
      topBar: FrostedAppBar(
        title: const Text('Rooms'),
        caption: Text('${booked.length} booked today'),
      ),
      body: FrostedBreakpoints.isWide(context)
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: gap,
              children: [
                Expanded(flex: 3, child: rooms),
                Expanded(flex: 2, child: use),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: gap,
              children: [rooms, use],
            ),
    );
  }
}
```

- The body scrolls by itself: put no `ListView`, `SingleChildScrollView` or `Expanded` round it. For a list of
  hundreds of rows set `scroll: false` on `FrostedScaffold` and give it a `ListView.builder`.
- Because the body scrolls, its height has no end: a `Row` in it keeps `crossAxisAlignment: CrossAxisAlignment.start`.
  `CrossAxisAlignment.stretch` on a `Row`, or an `IntrinsicHeight` round one, leaves the whole page blank.
- A page with something to finish (a form, a checkout) has its main act in the `footer:` of `FrostedScaffold`: one
  `FrostedButton`, or two or three in a `FrostedButtonRow`. A page to look through (a list, figures) has it in the `actions:` of `FrostedAppBar`, as a
  `FrostedIconButton` or a small `FrostedButton`: a footer as wide as a desktop with one button in it is wrong. There is
  no floating button.
- Two to five main places: `FrostedAppShell` with a `FrostedScaffold` in each branch. It is the tab bar on a phone and
  the sidebar from 1024.
- On a computer controls are 36 high; on a phone and a tablet they are 44 high. That comes by itself. Set `device: FrostedDevice.mobile` on `FrostedApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(FrostedPageRoute<void>(builder: (context) => const RoomsPage()))`. The bar
  shows its way back by itself; draw no back button and no close.

Read [references/form.md](references/form.md) before you write a page whose answers are sent together.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `FrostedSegmentedButton` | `FrostedTabBar`: each tab is a section of its own |
| Two or more sections of one page | `FrostedTabBar` | `FrostedSegmentedButton` |
| The app's 2 to 5 main places | `FrostedAppShell` | `FrostedTabBar`, or a `FrostedNavigationBar` and a `FrostedNavigationDrawer` joined by hand |
| One of a few options in a form, each worth reading | `FrostedRadioGroup` | `FrostedSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `FrostedSelect` | `FrostedMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `FrostedCombobox` | `FrostedSelect`: too long to scan |
| Several options of a list | `FrostedCheckboxGroup`, or `FrostedMultiSelect` when there are many | a column of `FrostedSwitch` |
| A setting that takes effect at once | `FrostedSwitch` | `FrostedCheckbox` |
| A yes or no that is sent with a form | `FrostedCheckbox` | `FrostedSwitch` |
| A condition that narrows a list, on or off | `FrostedChip` | `FrostedTabBar`, `FrostedButton` |
| Items of one kind, one under the other | `FrostedListTile` in a `FrostedListSection` | a `FrostedCard` for each item |
| One subject with its own content and acts | `FrostedCard` | cards inside cards |
| The facts of one record | `FrostedDescriptionList` | `FrostedTable` |
| The same facts of several records | `FrostedTable`; `FrostedDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `FrostedCounter.number` | a text that jumps |
| A headline figure | `FrostedStat` | large text in a `FrostedCard` |
| Commands on one thing | `FrostedMenu` from its button; `FrostedActionSheet` on a phone | `FrostedSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `FrostedDialog` | `FrostedBottomSheet`, `showFrostedSnackBar` |
| A short task or form that leaves the page in place | `FrostedSheet.show`, with `FrostedFormSection(bare: true)` for its fields and the button in its `foot:` | `FrostedDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `FrostedSheet.showSide`: it is for a short look at an item |
| A short look at an item, over the page | `FrostedSheet.showSide` | `FrostedDialog` |
| A few words or one small control beside what they explain | `FrostedPopover` | `FrostedDialog` |
| The name of an icon | `FrostedTooltip` | `FrostedPopover` |
| "Saved", "Deleted" with an Undo | `showFrostedSnackBar` | `FrostedDialog`; `FrostedBanner` |
| An answer where the act was made (Copy to Copied) | `FrostedSwap` in the button | `showFrostedSnackBar` |
| Something that stays true for now (offline, unpaid) | `FrostedBanner` | `showFrostedSnackBar`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showFrostedSnackBar`, `FrostedDialog` |
| Rows that come and go while the list is open | `FrostedAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `FrostedFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `FrostedArrivingText` | a new text at every piece |
| A list with nothing in it yet | `FrostedEmptyState`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `FrostedEmptyState` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `FrostedEmptyState` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `FrostedStatusView` with an error: nothing is broken |
| A list that is loading | `FrostedSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `FrostedCircularProgressIndicator` on an empty page |
| A region that is loading or has failed | `FrostedStatusView`, or `FrostedSkeleton` in the shape of what comes | `FrostedCircularProgressIndicator` alone |
| How far a task has come | `FrostedLinearProgressIndicator` | `FrostedMeter` |
| How each of several pieces of work stands (a step, an upload) | `FrostedWorkMark` in its row or its `FrostedTimeline` | a `FrostedCircularProgressIndicator` in every row |
| How much of a limit is used | `FrostedMeter`, `FrostedGauge` | `FrostedLinearProgressIndicator` |
| Values over time | `FrostedLineChart`; `FrostedAreaChart` for a running total | `FrostedBarChart` with 30 bars |
| Amounts side by side | `FrostedBarChart` | `FrostedPieChart` |
| Shares of a whole, up to 6 | `FrostedPieChart` | more shares than that: `FrostedBarChart` shows them |
| A trend inside a row or a tile | `FrostedSparkline` | `FrostedLineChart` |
| A page of settings | `FrostedSettingsGroup` for each subject, with `FrostedSwitchRow` and `FrostedValueRow` in it | `FrostedSwitch` set beside a text by hand |
| A setting with 2 to 4 short values (theme, text size) | `FrostedSegmentedButton(labelled: true, fill: true)` in a `FrostedSettingsGroup`, so all are seen; straight in its `children:`, with no `Padding`, and with a `label:` that says something else than the group's title. Two or more of them together: `FrostedFormSection(title: …)`, which keeps them apart | a `FrostedValueRow` that hides them behind a sheet |
| A setting that opens a form or a page | `FrostedValueRow` with its answer as `value:` (On, English, an e-mail address): it stands at the row's end, or whole under the title where it has no room there | the value joined to the title in one text |
| The figures of a page | a row of `FrostedStat` above the chart: up to four beside each other from 1024, two on a phone | figures in a column beside a chart, or one under the other over a whole window |
| Fields of a form | `FrostedFormSection` with the fields in it; `FrostedFormField` goes around a control that has no error of its own | a `Column` of fields with gaps of your own |
| A day in a form | `FrostedDateField` | `FrostedDatePicker`: it is the open calendar |
| One filter out of a row (All, Unread, Archived) | `FrostedFilterChipGroup` | `FrostedTabBar` |
| Thousands of payments, or cells that people select, copy and type in as in a spreadsheet | `FrostedDataGrid` | `FrostedDataTable` with a field in every cell |
| Money | `FrostedAmount` in a row, `FrostedMoney` for the one large figure, `FrostedAmountField` to type it | a `Text` with a sign put in by hand |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Frosted's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `FrostedPressable` makes any widget a button that gets a
little smaller when pressed and clearer with the keyboard focus, as Frosted's components do. `FrostedSurface` draws the
glass. For what else moves, `FrostedMotion.of(context)` has the durations and their curve.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `FrostedApp`. The parts' own words and the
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
extend `FrostedLocalizationsEn` and give `AppTextsDelegate()` to `localizationsDelegates:` of `FrostedApp`:

```dart
import 'package:flutter/foundation.dart' show SynchronousFuture;

class AppTexts extends FrostedLocalizationsEn {
  AppTexts(super.locale) : super.forLocale();

  @override
  String get tryAgain => 'Once more';
}

class AppTextsDelegate extends LocalizationsDelegate<FrostedLocalizations> {
  const AppTextsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<FrostedLocalizations> load(Locale locale) =>
      SynchronousFuture(AppTexts(locale));

  @override
  bool shouldReload(AppTextsDelegate old) => false;
}
```

## What makes a screen Frosted

Each rule has a way to check it.

1. **One dark button.** The plain `FrostedButton` is the page's one main act. Every other button is `FrostedButton.glass`,
   `FrostedButton.quiet` or `FrostedButton.destructive`. The button of a `FrostedEmptyState` is a dark one too. An open
   sheet or dialog counts as a page of its own.
   *Check: on any page, at most one plain `FrostedButton` can be seen at a time.*
2. **The canvas stays free.** `FrostedScaffold` paints the background, and the glass shows it. Lay nothing between them.
   *Check: no `ColoredBox`, `DecoratedBox` or `Container` with a colour on any page.*
3. **One pane deep.** `FrostedListSection`, `FrostedSettingsGroup`, `FrostedFormSection`, `FrostedTable`,
   `FrostedDataTable`, `FrostedDataGrid`, `FrostedStat`, `FrostedBanner`, `FrostedEmptyState` and `FrostedErrorState` are
   panes already, so none of them stands in a `FrostedCard`, and no `FrostedCard` stands in another. Charts, `FrostedStatusView`,
   `FrostedDescriptionList`, `FrostedAccordion` and plain text have no pane: they go in a `FrostedCard`.
   *Check: follow each `FrostedCard` down.*
4. **Colour in small marks.** Colour comes from `theme.hues` or `theme.hue(i)` and stands in a `FrostedMonogram`, a
   `FrostedIconMark`, a `FrostedHueDot`, a chart. One category keeps one hue on every page. State colours come from
   `FrostedTone` on a `FrostedTag`, and always with a word. *Check: no text, button or pane is coloured for its looks.*
5. **At most one lit pane.** `FrostedCard.hero` or `FrostedCard.record` with a `hue:` marks the one thing the page is
   about. All others are the plain `FrostedCard`. *Check: count them; none is fine.*
6. **Titles in the pane.** Give a group its title through `FrostedListSection(title: …)`, `FrostedSettingsGroup(title: …)`
   or `FrostedCardHeader`. `FrostedSectionHeader` shows on phones only: from 1024 wide it draws nothing.
   Words in a `FrostedCard` start at its edge: `crossAxisAlignment: CrossAxisAlignment.start` on their `Column`.
   *Check: every group still has its title at 1440, no title is said twice, and nothing is centred over a figure.*
7. **Text styles by role.** `theme.textTheme.bodyMedium` for a quiet line, `theme.textTheme.bodySmall` for a note,
   `theme.textTheme.titleLarge` for a pane's title, `theme.textTheme.stat` for a figure in a pane,
   `theme.textTheme.displaySmall` for a large one. Quieter text takes `theme.colorScheme.textSecondary`.
   *Check: no `TextStyle` in the app.*
8. **Its own distances.** `FrostedBreakpoints.gap` between panes, `FrostedSpacing.s16` between fields,
   `FrostedSpacing.s24` between groups inside one pane, `FrostedSpacing.s8` between a large figure and its note;
   `FrostedScaffold` and the panes bring their own margins.
   *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*
9. **The window's width, used.** From 1024 panes stand in two or three columns, together at most 1200 wide
   (`maxWidth: 1200` on `FrostedScaffold`); groups of settings do too, and a list with a total and filters has those in one column and its rows in the other. Only a page that is one
   form, or one list and nothing else, keeps `maxWidth: 760` on `FrostedScaffold`. `FrostedStat` tiles in one row all
   have the same parts (each a `change:`, or none; each a `history:`, or none): that alone makes them equally high.
   *Check at 1440: no field is wider than 760, and no page of several panes is one narrow column beside an empty half; at 2560
   nothing is wider than 1200.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:frosted_ui/frosted_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No `BackdropFilter`: `FrostedCard` is the glass a page uses. All cards of a page share one blur; one of your own is
  blurred by itself in every frame.
- No ring, outline or glow for focus or hover: the glass clears and its rim lights up by itself.
- No capitals for labels, no line under a title, no emoji in place of an icon.
- `FrostedAmount`, `FrostedMoney` and `FrostedFigure` write US dollars. For another currency write the amount with
  `RawWidgetsLocalizations.of(context).formatDecimal(12.5, fractionDigits: 2)` in
  `theme.textTheme.amount`.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of frosted_ui it looks like one of them.
- [ ] The nine rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
