---
name: hologram-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the hologram_ui package, the Hologram design system: panes of projected light that rise from their lower edge, in one hue. Which part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in dark and light, and a checklist to finish with. Use it whenever a Flutter app depends on hologram_ui or imports package:hologram_ui/hologram_ui.dart and any screen, form, list, settings page, dashboard, dialog, menu, chart, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with hologram_ui

Hologram is light in a dark room: panes that rise from a bright lower edge and thin out upwards, all in one hue, with words
that stand sharp on top. In light mode the same panes stand in a lit studio.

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
flutter pub add hologram_ui lucide_icons_flutter
```

```dart
import 'dart:math' as math;

import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() => runApp(
  const HologramApp(
    title: 'Night Sky',
    debugShowCheckedModeBanner: false,
    home: TonightPage(),
  ),
);
```

`HologramApp` is the whole app: light and dark after the device, the room behind every page, page motion, toasts, the words
of every part. Put no other app widget around it. An app that is dark only gets `brightness: Brightness.dark`. For a light
of your own give `HologramThemeData.light(hue: …)` as `theme:` and the same with `HologramThemeData.dark` as
`darkTheme:`: the hue is an angle, 0 to 360, and all colours follow from it.

`HologramEffects` has a dial for each side of the light, among them `bloom:` for the glow round an edge and `rise:` for the
light over it: 1 as Hologram is drawn.

Icons are `Icon(LucideIcons.plus)`, from the import above.

## A page

```dart
class TonightPage extends StatefulWidget {
  const TonightPage({super.key});

  @override
  State<TonightPage> createState() => _TonightPageState();
}

class _TonightPageState extends State<TonightPage> {
  int place = 0;
  bool awake = false;

  void _wake() {
    setState(() => awake = !awake);
    showHologramToast(
      context,
      Text(awake ? 'We wake you at 22:30' : 'You sleep on'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final text = HologramTheme.of(context).textTheme;
    final next = HologramCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text('Jupiter', style: text.headline),
          const Center(
            child: HologramGauge(
              value: 64,
              max: 90,
              label: 'Over the roofs',
              valueFormat: HologramChartValueFormat(suffix: '°'),
            ),
          ),
          Text(
            'Highest at 22:40, clear until two',
            textAlign: TextAlign.center,
            style: text.body,
          ),
          HologramButton.primary(
            icon: Icon(awake ? LucideIcons.bellOff : LucideIcons.bell),
            onPressed: _wake,
            child: Text(awake ? 'Let me sleep' : 'Wake me for it'),
          ),
        ],
      ),
    );
    final later = HologramListGroup(
      children: [
        for (final (name, where, time) in const [
          ('Moon', 'Low in the west', '19:12'),
          ('Saturn', 'Beside the tower', '20:05'),
          ('Space station', 'Four minutes, north to east', '21:48'),
          ('Mars', 'Rises over the bay', '23:31'),
        ])
          HologramListRow(
            title: Text(name),
            subtitle: Text(where),
            trailing: Text(time, style: text.figure),
          ),
      ],
    );
    return HologramScaffold(
      header: const Text('Night Sky'),
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      destinations: const [
        HologramDestination(icon: Icon(LucideIcons.telescope), label: 'Tonight'),
        HologramDestination(icon: Icon(LucideIcons.calendar), label: 'Month'),
        HologramDestination(icon: Icon(LucideIcons.settings), label: 'Settings'),
      ],
      body: SkyPage(
        title: 'Tonight',
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 24,
                children: [
                  Expanded(child: next),
                  Expanded(child: later),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 24,
                children: [next, later],
              ),
      ),
    );
  }
}

/// A page: its bar, and under it a column at most 1200 wide that scrolls.
class SkyPage extends StatelessWidget {
  const SkyPage({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final margin =
          math.max(0.0, (box.maxWidth - 1200) / 2) +
          (box.maxWidth < 600 ? 16 : 24);
      return Column(
        children: [
          // The bar runs from edge to edge, its words begin where the column
          // does: 16 are the bar's own.
          HologramAppBar(
            title: Padding(
              padding: EdgeInsetsDirectional.only(start: margin - 16),
              child: Text(title),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(
                horizontal: margin,
                vertical: 24,
              ),
              children: [child],
            ),
          ),
        ],
      );
    },
  );
}
```

- `HologramScaffold` is the app's frame: its places stand in a bar at a phone's foot, in a rail from 600 wide and in a
  sidebar from 1024. `HologramScaffold.branches` keeps each place's own pages. One act that belongs to every place is a
  `HologramFloatingButton` as its `action:`, with the same act in words as `wideAction:` of `HologramScaffold`.
- Hologram has no part for a whole page: `SkyPage` above is one. Copy it, and use it for every page. A page that is one form
  takes 760 in place of 1200 in it.
- Another page: `Navigator.of(context).push(HologramPageRoute<void>(builder: (context) => const TonightPage()))`. Its
  `HologramAppBar` shows the way back by itself.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `HologramSegmentedButton` | `HologramTabs`: each tab is a section of its own |
| Two or more sections of one page | `HologramTabs` | `HologramSegmentedButton` |
| The app's 2 to 5 main places | `HologramScaffold` | `HologramTabs`, or a `HologramNavigationBar` and a `HologramNavigationRail` joined by hand |
| One of a few options in a form, each worth reading | `HologramRadioGroup` | `HologramSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `HologramSelect` | `HologramMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `HologramCombobox` | `HologramSelect`: too long to scan |
| Several options of a list | `HologramCheckboxGroup`, or `HologramMultiSelect` when there are many | a column of `HologramSwitch` |
| A setting that takes effect at once | `HologramSwitch` | `HologramCheckbox` |
| A yes or no that is sent with a form | `HologramCheckbox` | `HologramSwitch` |
| A condition that narrows a list, on or off | `HologramChip` | `HologramTabs`, `HologramButton` |
| Items of one kind, one under the other | `HologramListRow`s in a `HologramListGroup` | a `HologramCard` for each item |
| One subject with its own content and acts | `HologramCard` | cards inside cards |
| The facts of one record | `HologramDescriptionList` | `HologramTable` |
| The same facts of several records | `HologramTable`; `HologramDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `HologramCounter` | a text that jumps |
| A headline figure | `HologramStat`, with `history:` where its way counts; two to four in a `Row`, all with the same parts | large text in a `HologramCard` |
| Commands on one thing | `HologramMenu` from its button; `showHologramActionSheet` on a phone | `HologramSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `showHologramDialog` with a `HologramDialog` | `showHologramBottomSheet`, `showHologramToast` |
| A short task or form that leaves the page in place | `showHologramBottomSheet` | `showHologramDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showHologramSideSheet`: it is for a short look at an item |
| A short look at an item, over the page | `showHologramSideSheet` | `showHologramDialog` |
| A few words or one small control beside what they explain | `HologramPopover` | `showHologramDialog` |
| The name of an icon | `HologramTooltip` | `HologramPopover` |
| "Saved", "Deleted" with an Undo | `showHologramToast` | `showHologramDialog`; `HologramBanner` |
| An answer where the act was made (Copy to Copied) | `HologramSwap` in the button | `showHologramToast` |
| Something that stays true for now (offline, unpaid) | `HologramBanner` | `showHologramToast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showHologramToast`, `showHologramDialog` |
| Rows that come and go while the list is open | `HologramAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `HologramFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `HologramArrivingText` | a new text at every piece |
| A list with nothing in it yet | `HologramStatusView`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `HologramStatusView` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `HologramStatusView` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `HologramStatusView` with an error: nothing is broken |
| A list that is loading | `HologramSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `HologramSpinner` on an empty page |
| A region that is loading or has failed | `HologramStatusView`, or `HologramSkeleton` in the shape of what comes | `HologramSpinner` alone |
| How far a task has come | `HologramProgress` | `HologramMeter` |
| How each of several pieces of work stands (a step, an upload) | `HologramWorkMark` in its row or its `HologramTimeline` | a `HologramSpinner` in every row |
| How much of a limit is used | `HologramMeter`, `HologramGauge` | `HologramProgress` |
| Values over time | `HologramLineChart`; `HologramAreaChart` for a running total | `HologramBarChart` with 30 bars |
| Amounts side by side | `HologramBarChart` | `HologramDonutChart` |
| Shares of a whole, up to 6 | `HologramDonutChart` | more shares than that: `HologramBarChart` shows them |
| A trend inside a row or a tile | `HologramSparkline` | `HologramLineChart` |
| The one subject of the page | one `HologramCard` with `HologramTextTheme.headline` for its name | two cards of one weight |
| Shares of one whole (what fills a disk) | `HologramMeter.parts` | `HologramDonutChart` in a small space |
| How something stands (paid, late) | `HologramChip` with a `tone:` and no `onSelected:` | coloured text |
| A setting with its switch | `HologramListRow` with a `HologramSwitch` as `trailing:`, in a `HologramListGroup` | `HologramSwitch` set beside a text by hand |
| Fields of a form | Flutter's `Form` round a `Column` with 16 between them; `HologramField` round a control without a name | labels written by hand |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Hologram's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `RawButton` is a press area that draws nothing: it works
with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `HologramSurface` draws the
light, and answers by itself to the states you pass on. For what else moves, `theme.motion` has Hologram's springs;
`RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `HologramApp`. The parts' own words and the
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
extend `HologramLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `HologramApp`:

```dart
import 'package:flutter/foundation.dart' show SynchronousFuture;

class AppTexts extends HologramLocalizations {
  AppTexts(super.locale) : super.forLocale();

  @override
  String get playLabel => 'Start';
}

class AppTextsDelegate extends LocalizationsDelegate<HologramLocalizations> {
  const AppTextsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<HologramLocalizations> load(Locale locale) =>
      SynchronousFuture(AppTexts(locale));

  @override
  bool shouldReload(AppTextsDelegate old) => false;
}
```

## What makes a screen Hologram

Each rule has a way to check it.

1. **One bright button.** `HologramButton.primary` is the one thing to press. Other acts are the plain `HologramButton`, the
   least of them `HologramButton.text`. An open dialog counts as a page.
   *Check: at most one bright button can be seen at a time.*
2. **Side by side alike.** Buttons side by side have one height and one line of words: only the colour says which is the main
   one. *Check at 360: no button of a pair breaks into two lines.*
3. **One hue.** All is one light: cyan, or the hue you gave. Amber, red and green come only through `HologramTone`.
   *Check: no `Color` in the page's code.*
4. **Light comes from below.** A pane is bright at its lower edge and thin at the top, by the part. Things stand one over the
   other, not one on top of the other: no `HologramCard` in a `HologramCard`. *Check: follow each pane down.*
5. **Words are solid.** Nothing that is read glows or is half clear: `theme.textTheme.body` in `theme.colors.ink`, a second
   line `theme.textTheme.secondary`. *Check in light and dark: no `Opacity` and no `Shadow` on a word.*
6. **Dark room, lit studio.** Look at the page in both; dark is Hologram's home. *Check: no background of your own behind the
   panes, or the light has nothing to stand in.*
7. **Figures carry the page.** Readings, times and counts are `theme.textTheme.figure`, with their unit, at the end of a row
   or in a `HologramGauge`. *Check: the figures of a list stand exactly under each other.*
8. **Still at rest.** Light moves when something is pressed, opens or comes. *Check: no animation of your own that repeats.*
9. **Its own distances.** 24 between panes, 16 inside one, 8 between an icon and its word. *Check: no other number in a
   `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:hologram_ui/hologram_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No grid, no crosshair, no made up readings: the light is enough, and every word on the page is true.
- No second glow behind a part and no blur over the page.
- No flicker at rest: `instability:` of `HologramEffects` is for an error.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of hologram_ui it looks like one of them.
- [ ] The nine rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
