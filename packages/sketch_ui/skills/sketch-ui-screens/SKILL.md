---
name: sketch-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the sketch_ui package, the Sketch design system: which part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on sketch_ui or imports package:sketch_ui/sketch_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with sketch_ui

Sketch is a page drawn in pencil on calm paper: every line, circle and icon by a steady hand, a hand-lettered face for
titles and keys, a calm print for what is read. What matters is drawn twice or hatched, not filled or raised.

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
flutter pub add sketch_ui
```

```dart
import 'package:sketch_ui/sketch_ui.dart';

void main() => runApp(
  const SketchApp(
    title: 'Garden',
    debugShowCheckedModeBanner: false,
    home: GardenPage(),
  ),
);
```

`SketchApp` is the whole app: light and dark after the device, the paper, page motion, toasts, the words of every part.
Put no other app widget around it. For a brand colour give it two themes: `SketchThemeData.from(accent: …)` as `theme:`
and the same with `brightness: Brightness.dark` as `darkTheme:`.

Icons are `SketchIcon(SketchIcons.sun)`, drawn by hand. For one that `SketchIcons` lacks, run
`flutter pub add lucide_icons_flutter`, import `package:lucide_icons_flutter/lucide_icons.dart` and give `SketchIcon` a
`LucideIcons` name.

## A page

```dart
class GardenPage extends StatefulWidget {
  const GardenPage({super.key});

  @override
  State<GardenPage> createState() => _GardenPageState();
}

class _GardenPageState extends State<GardenPage> {
  static const jobs = [
    ('Sow the peas', 'Bed 2, two rows', SketchIcons.sun),
    ('Water the seedlings', 'Every evening', SketchIcons.calendarDays),
    ('Mend the gate', 'New hinge is in the shed', SketchIcons.penLine),
  ];

  final done = <String>{'Water the seedlings'};

  Future<void> _finish(String job) async {
    final sure = await showSketchDialog<bool>(
      context: context,
      builder: (context) => SketchDialog(
        title: Text(job),
        content: const Text('Is it done for today?'),
        actions: [
          SketchButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not yet'),
          ),
          SketchButton.primary(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Done'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => done.add(job));
    showSketchToast(
      context,
      'Crossed off the list',
      actionLabel: 'Undo',
      onAction: () => setState(() => done.remove(job)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sketchTheme;
    final list = SketchListGroup(
      header: const Text('Today'),
      children: [
        for (final (job, note, icon) in jobs)
          SketchListTile(
            leading: SketchIcon(icon),
            title: Text(job),
            subtitle: Text(note),
            trailing: done.contains(job)
                ? const SketchTag(label: Text('Done'), tone: SketchTone.success)
                : null,
            showChevron: false,
            onTap: done.contains(job) ? null : () => _finish(job),
          ),
      ],
    );
    final next = SketchCard(
      featured: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: SketchSpacing.small,
        children: [
          Text('Next to pick', style: theme.textTheme.title),
          const Text('The lettuce in bed 4 is ready from Saturday.'),
        ],
      ),
    );
    final harvest = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SketchSpacing.medium,
      children: [
        const SketchSectionHeader(Text('Picked, in kilos')),
        SketchBarChart(
          semanticLabel: 'Kilos picked in each month',
          categories: const ['May', 'Jun', 'Jul', 'Aug', 'Sep'],
          series: const [
            RawChartSeries(
              label: 'Picked',
              points: [
                RawChartPoint(0, 2),
                RawChartPoint(1, 5),
                RawChartPoint(2, 9),
                RawChartPoint(3, 12),
                RawChartPoint(4, 7),
              ],
            ),
          ],
        ),
      ],
    );
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    return SketchScreen(
      maxWidth: 1200,
      topBar: SketchAppBar(
        title: const Text('Garden'),
        actions: [
          SketchButton.primary(
            icon: const SketchIcon(SketchIcons.plus),
            onPressed: () {},
            child: const Text('Add a job'),
          ),
        ],
      ),
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: SketchSpacing.huge,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: SketchSpacing.large,
                    children: [next, list],
                  ),
                ),
                Expanded(flex: 2, child: harvest),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: SketchSpacing.large,
              children: [next, list, harvest],
            ),
    );
  }
}
```

- The body scrolls by itself: put no `ListView` or `SingleChildScrollView` round it. For hundreds of rows set
  `scroll: false` on `SketchScreen` and give it a `ListView.builder`.
- Because the body scrolls, its height has no end: a `Row` in it keeps `crossAxisAlignment: CrossAxisAlignment.start`.
- A page to look through has its act at the end of `SketchAppBar`, in `actions:`. A form has it in the `footer:` of
  `SketchScreen`: at the foot of a phone, at the end of the column on a wide window. There is no floating button.
- Two to five main places: `SketchScaffold.branches` with a `SketchScreen` for each. It is a bar on a phone, a rail from
  600 and a side column from 1024.
- On a computer buttons are 36 high and fields 40; on a phone and a tablet buttons are 44 high and fields 48. That comes by itself. Set `device: SketchDevice.mobile` on `SketchApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(SketchPageRoute<void>(builder: (context) => const GardenPage()))`. Give its
  `SketchAppBar` an `onBack:`.
- A form is checked when it is sent: `RawForm` stands round the page, `SketchTextField` takes a `validator:`, and the
  button, in a `Builder` of its own, calls `RawForm.of(context).submit()`. What is wrong then stands at its field, and
  the first one takes the focus.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `SketchSegmentedButton` | `SketchTabBar`: each tab is a section of its own |
| Two or more sections of one page | `SketchTabBar` | `SketchSegmentedButton` |
| The app's 2 to 5 main places | `SketchScaffold` | `SketchTabBar`, or a `SketchNavigationBar` and a `SketchSideNavigation` joined by hand |
| One of a few options in a form, each worth reading | `SketchRadioGroup` | `SketchSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `SketchSelect` | `SketchMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `SketchCombobox` | `SketchSelect`: too long to scan |
| Several options of a list | `SketchCheckboxGroup`, or `SketchTagInput` when there are many | a column of `SketchSwitch` |
| A setting that takes effect at once | `SketchSwitch` | `SketchCheckbox` |
| A yes or no that is sent with a form | `SketchCheckbox` | `SketchSwitch` |
| A condition that narrows a list, on or off | `SketchChip` | `SketchTabBar`, `SketchButton` |
| Items of one kind, one under the other | `SketchListTile` in a `SketchListGroup` | a `SketchCard` for each item |
| One subject with its own content and acts | `SketchCard` | cards inside cards |
| The facts of one record | `SketchDescriptionList` | `SketchTable` |
| The same facts of several records | `SketchTable`; `SketchDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `SketchCounter` | a text that jumps |
| A headline figure | `SketchStat` | large text in a `SketchCard` |
| Commands on one thing | `SketchMenu` from its button; `showSketchActionSheet` on a phone | `SketchSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `SketchDialog` | `showSketchBottomSheet`, `showSketchToast` |
| A short task or form that leaves the page in place | `showSketchBottomSheet` | `SketchDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showSketchSideSheet`: it is for a short look at an item |
| A short look at an item, over the page | `showSketchSideSheet` | `SketchDialog` |
| A few words or one small control beside what they explain | `SketchPopover` | `SketchDialog` |
| The name of an icon | `SketchTooltip` | `SketchPopover` |
| "Saved", "Deleted" with an Undo | `showSketchToast` | `SketchDialog`; `SketchBanner` |
| An answer where the act was made (Copy to Copied) | `SketchSwap` in the button | `showSketchToast` |
| Something that stays true for now (offline, unpaid) | `SketchBanner` | `showSketchToast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showSketchToast`, `SketchDialog` |
| Rows that come and go while the list is open | `SketchAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `SketchFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `SketchArrivingText` | a new text at every piece |
| A list with nothing in it yet | `SketchStatusView`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `SketchStatusView` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `SketchStatusView` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `SketchStatusView` with an error: nothing is broken |
| A list that is loading | `SketchSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `SketchSpinner` on an empty page |
| A region that is loading or has failed | `SketchStatusView`, or `SketchSkeleton` in the shape of what comes | `SketchSpinner` alone |
| How far a task has come | `SketchProgressBar` | `SketchMeter` |
| How each of several pieces of work stands (a step, an upload) | `SketchWorkMark` in its row or its `SketchTimeline` | a `SketchSpinner` in every row |
| How much of a limit is used | `SketchMeter`, `SketchGauge` | `SketchProgressBar` |
| Values over time | `SketchLineChart`; `SketchAreaChart` for a running total | `SketchBarChart` with 30 bars |
| Amounts side by side | `SketchBarChart` | `SketchPieChart` |
| Shares of a whole, up to 6 | `SketchPieChart` | more shares than that: `SketchBarChart` shows them |
| A trend inside a row or a tile | `SketchSparkline` | `SketchLineChart` |
| A page of settings | `SketchListGroup` for each subject, with `SketchSwitchListTile`, and `SketchListTile` with its answer as `value:` | `SketchSwitch` set beside a text by hand |
| Fields of a form | `SketchTextField` with a `validator:` in a `RawForm`; any other control under a label in a `SketchField` | a `Text` over a control |
| Several controls that answer one question | `SketchFieldset` | a `SketchCard` with a title |
| The one thing to look at first | `SketchCard(featured: true)` | a card in a colour |
| A frame round something of your own | `SketchFrame` with a `SketchDecoration` | `Container` with a `Border` |
| A line between two parts | `SketchDivider`, or `SketchRule` along one side of something | a `Border` or a `SizedBox` in a colour |
| A picture | `SketchMedia`: it stands in a drawn frame | `Image` by itself |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Sketch's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `RawButton` is a press area that draws nothing: it works
with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `SketchFrame` draws the box
in pencil and changes by itself, and `SketchScribble` draws a zigzag line under the text that has the keyboard focus.
For what else moves, `theme.motion` has Sketch's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration
and a curve of one. [references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one
whole, and what each of these takes.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `SketchApp`. The parts' own words and the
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
extend `DefaultRawWidgetsLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `SketchApp`:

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

## What makes a screen Sketch

Each rule has a way to check it.

1. **Drawn twice means look here.** `SketchButton.primary` is the page's one act, and at most one `SketchCard` takes
   `featured: true`. Every other button is `SketchButton` or `SketchButton.text`; what deletes takes
   `isDestructiveAction: true` on `SketchButton`. *Check: count both; an open dialog counts as a page of its own.*
2. **No ruled line.** Every edge is the pencil's: `SketchCard`, `SketchFrame`, `SketchRule`, `SketchDivider`.
   *Check: no `BoxDecoration`, `Border`, `BorderRadius` or `CustomPaint` with a straight line in the app.*
3. **Icons are drawn.** `SketchIcon` everywhere, also as `leading:` of a `SketchListTile` or `icon:` of a `SketchButton`. *Check: no bare `Icon(`.*
4. **Flat paper.** Nothing is raised and nothing stands on a coloured panel. `SketchListGroup`, `SketchTable` and charts
   have their own line, so none of them stands in a `SketchCard`. *Check: no `BoxShadow`, no `ColoredBox`, and follow each
   `SketchCard` down.*
5. **The hand for names, the print for reading.** `theme.textTheme.title`, `theme.textTheme.section` and
   `theme.textTheme.label` are lettered by hand: a few words. Anything of a sentence or more takes
   `theme.textTheme.body`, a second line `theme.textTheme.bodySmall`, a number `theme.textTheme.figure`.
   *Check: no hand-lettered line is longer than about six words, and none is in capitals.*
6. **Pencil and one pen.** Things are drawn in the pencil; the accent marks the act, the choice and a link. A state's
   colour comes from a `SketchTone` on a `SketchTag` or a `SketchBanner`, with a word.
   *Check: no words and no frames in a colour for their looks.*
7. **An area is hatched.** Bars, shares and progress fill themselves with strokes; a patch of your own takes `hatch:` of
   `SketchDecoration`. *Check: no flat block of colour larger than a button.*
8. **Square corners.** Only a circle, a pill and a switch are round. *Check: no `radii:` on a `SketchDecoration` but for
   those.*
9. **Its own distances.** `SketchSpacing.large` between parts of a page, `SketchSpacing.regular` between fields,
   `SketchSpacing.small` between a title and its line, `SketchSpacing.huge` between two columns.
   *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*
10. **A width for reading.** `SketchScreen` holds the page, its bar and its `footer:` to 1200 by itself, in the middle of a
    wide window; a form, settings or one list takes `maxWidth: 760`. *Check at 1440: no field is wider than 760, and no
    page of several parts is one narrow column beside an empty half.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:sketch_ui/sketch_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No second paper on one page: ruled, squared or dotted paper is set once, as `paper:` of `SketchThemeData`.
- No doodles, arrows, stains or tape for decoration, no emoji, and no words set at an angle.
- No other handwriting: both faces come with the package.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of sketch_ui it looks like one of them.
- [ ] The ten rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
