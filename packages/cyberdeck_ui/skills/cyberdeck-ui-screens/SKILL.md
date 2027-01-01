---
name: cyberdeck-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the cyberdeck_ui package, the Cyberpunk design system: flat boxes with cut corners, narrow capitals, one bright yellow, and numbers whose digits are equally wide. Which component to use for what, its exact names and parameters, how a page is made for a phone and a desktop, in light and dark mode, and a checklist to finish with. Use it whenever a Flutter app depends on cyberdeck_ui or imports package:cyberdeck_ui/cyberdeck_ui.dart and any screen, form, list, settings page, dashboard, dialog, menu, chart, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with cyberdeck_ui

Cyberpunk makes an app look like the control panel of a machine: flat boxes with cut corners, thin cyan lines, and one
filled yellow button for what to do. It is made for dark mode first; light mode has the same shapes on a pale background.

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
flutter pub add cyberdeck_ui lucide_icons_flutter
```

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() => runApp(
  const CyberdeckApp(
    title: 'Fleet',
    debugShowCheckedModeBanner: false,
    home: FleetPage(),
  ),
);
```

`CyberdeckApp` is the whole app: light and dark mode, page transitions, toasts and the texts of all components. Put no
other app widget around it. An app that is only dark gets `brightness: Brightness.dark`. For a brand give it
`CyberdeckThemeData.from(brightness: Brightness.light, fill: …, line: …)` as `theme:` and the same with
`Brightness.dark` as `darkTheme:`: the fill replaces the yellow, the line replaces the cyan.

`CyberdeckEffects` in the theme has the decorations of a page (grid, stripes, rulers): `CyberdeckEffects.full` has all of
them, `CyberdeckEffects.quiet` fewer, `CyberdeckEffects.plain` none.

Icons are `Icon(LucideIcons.plus)`, from the import above.

## A page

```dart
class FleetPage extends StatefulWidget {
  const FleetPage({super.key});

  @override
  State<FleetPage> createState() => _FleetPageState();
}

class _FleetPageState extends State<FleetPage> {
  static const drones = [
    ('Heron', 'Harbour round', 82, true),
    ('Kite', 'Dock 3, charging', 34, false),
    ('Swift', 'North gate', 57, true),
  ];
  int place = 0;
  String show = 'all';
  bool called = false;

  Future<void> _callBack() async {
    final sure = await showCyberdeckDialog<bool>(
      context: context,
      builder: (context) => CyberdeckDialog(
        title: const Text('Call Heron back?'),
        content: const Text('It lands at dock 2 in four minutes.'),
        actions: [
          CyberdeckButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Let it fly'),
          ),
          CyberdeckButton.primary(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Call back'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => called = true);
    showCyberdeckToast(context, const Text('Heron lands at 14:06'));
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final theme = CyberdeckTheme.of(context);
    final lead = CyberdeckCard(
      hero: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CyberdeckSpacing.regular,
        children: [
          Row(
            children: [
              Expanded(child: Text('Heron', style: theme.textTheme.title)),
              CyberdeckTag(
                label: Text(called ? 'Landing' : 'In the air'),
                tone: CyberdeckTagTone.info,
              ),
            ],
          ),
          const Center(
            child: CyberdeckGauge(
              value: 82,
              max: 100,
              label: 'Battery',
              valueFormat: RawChartValueFormat(suffix: ' %'),
            ),
          ),
          Text(
            'Harbour round, lap 3 of 5',
            style: theme.textTheme.body,
          ),
          CyberdeckButton.primary(
            icon: const Icon(LucideIcons.undo2),
            onPressed: called ? null : _callBack,
            child: const Text('Call back'),
          ),
        ],
      ),
    );
    final fleet = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CyberdeckSpacing.regular,
      children: [
        CyberdeckSegmentedButton<String>(
          value: show,
          onChanged: (next) => setState(() => show = next),
          segments: const [
            CyberdeckSegment(value: 'all', label: Text('All')),
            CyberdeckSegment(value: 'air', label: Text('In the air')),
            CyberdeckSegment(value: 'dock', label: Text('Docked')),
          ],
        ),
        CyberdeckDataFrame(
          children: [
            for (final (i, (name, where, charge, flies)) in drones.indexed)
              if (show == 'all' || flies == (show == 'air'))
                CyberdeckListTile(
                  index: Text('0${i + 1}'),
                  title: Text(name),
                  subtitle: Text(where),
                  trailing: Text('$charge %', style: theme.textTheme.mono),
                  onTap: () {},
                ),
          ],
        ),
      ],
    );
    return CyberdeckScaffold(
      header: const Text('Fleet'),
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      destinations: const [
        CyberdeckDestination(icon: Icon(LucideIcons.radar), label: Text('Now')),
        CyberdeckDestination(icon: Icon(LucideIcons.map), label: Text('Routes')),
        CyberdeckDestination(
          icon: Icon(LucideIcons.settings),
          label: Text('Setup'),
        ),
      ],
      body: CyberdeckScreen(
        maxWidth: 1200,
        topBar: const CyberdeckAppBar(title: Text('Now')),
        body: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CyberdeckSpacing.large,
                children: [
                  Expanded(child: lead),
                  Expanded(child: fleet),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CyberdeckSpacing.large,
                children: [lead, fleet],
              ),
      ),
    );
  }
}
```

- `CyberdeckScaffold` has the app's navigation: a bar at the bottom of a phone, a narrow column from 600 wide and a wide one
  from 1024. With `CyberdeckScaffold.branches` each destination keeps its own pages. A button that belongs to all of them is
  the `action:` of `CyberdeckScaffold`.
- `CyberdeckScreen` is every page. Its body scrolls by itself and has the page's margins: put no `ListView` and no
  `Expanded` around it. For cards beside each other set `maxWidth: 1200` on the `CyberdeckScreen`, for a form 760.
  For a long list set `scroll: false` on it and give it a `ListView.builder`.
- A page with a button of its own (Save) has it as `footer:` of its `CyberdeckScreen`. It is as wide as the page on a phone
  and as wide as its label from 600 wide: put no `SizedBox` around it.
- On a computer buttons are 40 high and fields 36; on a phone and a tablet both are 44 high. That comes by itself. Set `device: CyberdeckDevice.mobile` on `CyberdeckApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(CyberdeckPageRoute<void>(builder: (context) => const FleetPage()))`. Its
  `CyberdeckAppBar` gets `onBack: () => Navigator.of(context).pop()`.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `CyberdeckSegmentedButton` | `CyberdeckTabBar`: each tab is a section of its own |
| Two or more sections of one page | `CyberdeckTabBar` | `CyberdeckSegmentedButton` |
| The app's 2 to 5 main places | `CyberdeckScaffold` | `CyberdeckTabBar` |
| One of a few options in a form, each worth reading | `CyberdeckRadioGroup` | `CyberdeckSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `CyberdeckSelect` | `CyberdeckMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `CyberdeckCombobox` | `CyberdeckSelect`: too long to scan |
| Several options of a list | `CyberdeckCheckboxGroup`, or `CyberdeckTagInput` when there are many | a column of `CyberdeckSwitch` |
| A setting that takes effect at once | `CyberdeckSwitch` | `CyberdeckCheckbox` |
| A yes or no that is sent with a form | `CyberdeckCheckbox` | `CyberdeckSwitch` |
| A condition that narrows a list, on or off | `CyberdeckChip` | `CyberdeckTabBar`, `CyberdeckButton` |
| Items of one kind, one under the other | `CyberdeckListTile` in a `CyberdeckDataFrame` | a `CyberdeckCard` for each item |
| One subject with its own content and acts | `CyberdeckCard` | cards inside cards |
| The facts of one record | `CyberdeckDescriptionList` | `CyberdeckTable` |
| The same facts of several records | `CyberdeckTable`; `CyberdeckDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `CyberdeckCounter` | a text that jumps |
| A headline figure | `CyberdeckStat` | large text in a `CyberdeckCard` |
| Commands on one thing | `CyberdeckMenu` from its button; `showCyberdeckActionSheet` on a phone | `CyberdeckSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `CyberdeckDialog` | `showCyberdeckBottomSheet`, `showCyberdeckToast` |
| A short task or form that leaves the page in place | `showCyberdeckBottomSheet` | `CyberdeckDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showCyberdeckSideSheet`: it is for a short look at an item |
| A short look at an item, over the page | `showCyberdeckSideSheet` | `CyberdeckDialog` |
| A few words or one small control beside what they explain | `CyberdeckPopover` | `CyberdeckDialog` |
| The name of an icon | `CyberdeckTooltip` | `CyberdeckPopover` |
| "Saved", "Deleted" with an Undo | `showCyberdeckToast` | `CyberdeckDialog`; `CyberdeckBanner` |
| An answer where the act was made (Copy to Copied) | `CyberdeckSwap` in the button | `showCyberdeckToast` |
| Something that stays true for now (offline, unpaid) | `CyberdeckBanner` | `showCyberdeckToast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showCyberdeckToast`, `CyberdeckDialog` |
| Rows that come and go while the list is open | `CyberdeckAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `CyberdeckFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `CyberdeckArrivingText` | a new text at every piece |
| A list with nothing in it yet | `CyberdeckEmptyState`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `CyberdeckEmptyState` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `CyberdeckEmptyState` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `CyberdeckStatusView` with an error: nothing is broken |
| A list that is loading | `CyberdeckSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `CyberdeckSpinner` on an empty page |
| A region that is loading or has failed | `CyberdeckStatusView`, or `CyberdeckSkeleton` in the shape of what comes | `CyberdeckSpinner` alone |
| How far a task has come | `CyberdeckProgressBar` | `CyberdeckMeter` |
| How each of several pieces of work stands (a step, an upload) | `CyberdeckWorkMark` in its row or its `CyberdeckTimeline` | a `CyberdeckSpinner` in every row |
| How much of a limit is used | `CyberdeckMeter`, `CyberdeckGauge` | `CyberdeckProgressBar` |
| Values over time | `CyberdeckLineChart`; `CyberdeckAreaChart` for a running total | `CyberdeckBarChart` with 30 bars |
| Amounts side by side | `CyberdeckBarChart` | `CyberdeckDonutChart` |
| Shares of a whole, up to 6 | `CyberdeckDonutChart` | more shares than that: `CyberdeckBarChart` shows them |
| A trend inside a row or a tile | `CyberdeckSparkline` | `CyberdeckLineChart` |
| Items of one kind, below each other | `CyberdeckListTile` in a `CyberdeckDataFrame`; `index:` of the `CyberdeckListTile` where the order matters | a `CyberdeckCard` for each item |
| The main thing of a page | `CyberdeckCard(hero: true)`, one to a page | several of them |
| A value that somebody watches | `CyberdeckGauge` in the `CyberdeckCard` it belongs to; `CyberdeckMeter` in a row or a small space | large text in a `CyberdeckCard` |
| A few facts about the whole page (ready, last seen) | up to three `CyberdeckReadout`s in `readouts:` of the `CyberdeckAppBar` | a row of `CyberdeckTag`s |
| A state (paid, late) | `CyberdeckTag` with a `tone:`; each tone has its own mark | coloured text |
| A setting with a switch | `CyberdeckSwitchListTile` in a `CyberdeckDataFrame` | a `CyberdeckSwitch` beside a text |
| Fields of a form | Flutter's `Form` around a `Column` with `CyberdeckSpacing.regular` between them; `CyberdeckFormField` around a control without a label | labels of your own |
| A question that must be answered first (delete, discard) | `showCyberdeckDialog` with a `CyberdeckDialog`, `isDestructiveAction: true` on it where something is deleted | `showCyberdeckBottomSheet`, `showCyberdeckToast` |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Cyberpunk's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `RawButton` is a press area that draws nothing: it works
with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `CyberdeckSurface` draws
the box with its cut corners, and fades to new colours by itself. For what else moves, `theme.motion` has Cyberpunk's
springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and in the middle, a form at most 760. The page's grid fills both sides by itself.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `CyberdeckApp`. The parts' own words and the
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
extend `DefaultRawWidgetsLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `CyberdeckApp`:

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

## What makes a screen Cyberpunk

Each rule has a way to check it.

1. **One yellow button.** `CyberdeckButton.primary` is for the main action. Others use a plain `CyberdeckButton`, and the
   least important ones `CyberdeckButton.text`. An open dialog counts as a page.
   *Check: at most one `CyberdeckButton.primary` can be seen at a time.*
2. **What is chosen is filled.** A chosen tab, row or destination turns yellow with dark text by itself.
   *Check: nothing else is filled with yellow but the main button, and nothing chosen has only a slightly different colour.*
3. **Each colour has one meaning.** Yellow: the main button, and what is chosen. Cyan: outlines and links. Magenta: charts.
   Green, amber and red come only from `CyberdeckTagTone` or from a component itself. *Check: nothing has a colour only as
   decoration.*
4. **Capitals are for titles and labels.** The components write titles, buttons and labels in narrow capitals themselves:
   give them normal text. A sentence uses `theme.textTheme.body`. *Check: no text in the code is typed in capitals.*
5. **Digits of one width.** Times, counts and measures use `theme.textTheme.mono`, with their unit, at the end of a row.
   *Check: the numbers of a list are exactly below each other.*
6. **Cut corners.** Corners are cut at 45°, a little on small components and more on cards. A box of your own uses
   `CyberdeckCutBorder`. *Check: no `BorderRadius` in the code.*
7. **Decorations mean something.** Numbers before rows are for rows whose order matters, stripes for the main card and for a
   dialog that deletes something, readouts for values the app really has. *Check: you can say what each of them means.*
8. **Controls beside each other look the same.** They have the same height, one line of text and the same outline: only the
   yellow shows which one is the main one. *Check at 360: no button of a pair has two lines.*
9. **The same spaces everywhere.** `CyberdeckSpacing.large` between boxes, `CyberdeckSpacing.regular` inside a card,
   `CyberdeckSpacing.small` between an icon and its label. *Check: no other number in a `SizedBox`, a `Padding` or the
   `spacing:` of a `Row` or `Column`.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:cyberdeck_ui/cyberdeck_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No round corners, no soft shadows, no gradients: the boxes are flat.
- No invented machine text ("SYS.OK // 0x3F"): every word and number on the page is true and useful.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of cyberdeck_ui it looks like one of them.
- [ ] The nine rules above, each with its check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
