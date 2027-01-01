---
name: hyper-design-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the hyper_design_ui package, a design system after Xiaomi's HyperOS: white groups on pale grey, one blue for what is on, large titles that move into the bar, and a navigation bar of glass. Which component to use for what, its exact names and parameters, how a page is made for a phone and a desktop, in light and dark mode, and a checklist to finish with. Use it whenever a Flutter app depends on hyper_design_ui or imports package:hyper_design_ui/hyper_design_ui.dart and any screen, form, list, settings page, dialog, menu, chart, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with hyper_design_ui

This design system follows HyperOS 4, the system on Xiaomi's phones: white groups on pale grey, no lines between things,
large thin numbers, and one blue for what is on. Bars, menus and dialogs are of glass, and a button grows into its menu.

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
flutter pub add hyper_design_ui
```

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

void main() => runApp(
  const HyperApp(
    title: 'Sleep',
    debugShowCheckedModeBanner: false,
    home: SleepPage(),
  ),
);
```

`HyperApp` is the whole app: light and dark mode, page transitions, toasts and the texts of all components. Put no other app
widget around it; an app that has to keep its own puts `HyperHost` in its `builder:`. For a brand give it
`HyperThemeData.light(feel: const HyperFeel(accent: …))` as `theme:` and `HyperThemeData.dark` with the same `feel:` as
`darkTheme:`. The accent colour replaces the blue, and the greys stay.

`HyperFeel` also has `corners:`, `press:`, `lift:` and `glass:`: how round the corners are, how much a press darkens, how
strong the shadows are, and the glass. Use its `asStyle()` for one kind of component in the theme, or for a single one, such
as the `style:` of a `HyperCard`.

Icons are `HyperIcon(HyperIcons.add)`: the filled ones for the navigation and the outlined ones elsewhere.

## A page

```dart
class SleepPage extends StatefulWidget {
  const SleepPage({super.key});

  @override
  State<SleepPage> createState() => _SleepPageState();
}

class _SleepPageState extends State<SleepPage> {
  int place = 0;
  bool alarm = true;
  bool quiet = true;
  String sound = 'Rain';

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final phone = width < 760;
    final wide = width >= 1024;
    final text = HyperTheme.of(context).textTheme;
    final night = HyperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Last night', style: text.secondary),
          Text('7 h 20 min', style: text.display),
          const SizedBox(height: 16),
          const HyperBarChart(
            semanticLabel: 'Hours slept this week',
            categories: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
            highlighted: HyperChartPointRef(0, 6),
            valueFormat: HyperChartValueFormat(suffix: ' h'),
            series: [
              HyperChartSeries(
                label: 'Slept',
                points: [
                  HyperChartPoint(0, 6.5),
                  HyperChartPoint(1, 7.1),
                  HyperChartPoint(2, 5.8),
                  HyperChartPoint(3, 7.6),
                  HyperChartPoint(4, 6.9),
                  HyperChartPoint(5, 8.4),
                  HyperChartPoint(6, 7.3),
                ],
              ),
            ],
          ),
        ],
      ),
    );
    final tonight = HyperListGroup(
      children: [
        HyperListTile(
          title: const Text('Wake me at 6:45'),
          subtitle: const Text('In 8 hours'),
          trailing: HyperSwitch(
            value: alarm,
            onChanged: (on) => setState(() => alarm = on),
          ),
        ),
        HyperListTile(
          title: const Text('Keep calls silent'),
          subtitle: const Text('From ten until I get up'),
          trailing: HyperSwitch(
            value: quiet,
            onChanged: (on) => setState(() => quiet = on),
          ),
        ),
        HyperMenu(
          entries: [
            for (final name in const ['Rain', 'Sea', 'Nothing'])
              HyperMenuEntry(
                label: name,
                onPressed: () => setState(() => sound = name),
              ),
          ],
          builder: (context, anchor) => HyperListTile.choice(
            title: const Text('Fall asleep to'),
            value: Text(sound),
            onTap: anchor.toggle,
          ),
        ),
      ],
    );
    return HyperScaffold(
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      floatingAction: HyperFloatingActionButton(
        icon: const HyperIcon(HyperIcons.add),
        semanticLabel: 'New alarm',
        onPressed: () {},
      ),
      destinations: const [
        HyperDestination(icon: HyperIcon(HyperIcons.moon), label: 'Sleep'),
        HyperDestination(icon: HyperIcon(HyperIcons.clock), label: 'Alarms'),
      ],
      body: CustomScrollView(
        slivers: [
          HyperSliverAppBar(
            title: const Text('Sleep'),
            subtitle: const Text('Sunday, 6 December'),
            actions: [
              if (!phone)
                HyperIconButton.plain(
                  icon: const HyperIcon(HyperIcons.add),
                  semanticLabel: 'New alarm',
                  onPressed: () {},
                ),
              HyperIconButton.plain(
                icon: const HyperIcon(HyperIcons.more),
                semanticLabel: 'More',
                onPressed: () {},
              ),
            ],
          ),
          HyperSliverPage(
            sliver: SliverToBoxAdapter(
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 12,
                      children: [
                        Expanded(child: night),
                        Expanded(child: tonight),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 12,
                      children: [night, tonight],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
```

- `HyperScaffold` is the navigation of the app: a bar at the bottom of a phone, with `floatingAction:` beside it, a small bar
  at the top from 760 wide, and a sidebar from 1180. From 760 wide `floatingAction:` isn't shown: put the same action into
  the page's bar, as above. `HyperScaffold.branches` takes the first page of each destination in place of `body:`, and each
  destination keeps the pages opened in it.
- On a computer the parts are lower with `device: HyperDevice.adaptive(context)` on `HyperApp`: fields 46 high, buttons 42. A phone and a tablet
  keep the larger ones. Without it a computer gets them too.
- Every page is a `CustomScrollView`: first a `HyperSliverAppBar`, whose large title moves into the bar, then one
  `HyperSliverPage` with all the rest. It has the margins, is at most 1200 wide, and leaves space for the bar at the bottom.
  A page with one form needs `maxWidth: 760` on both. A long list is a `SliverList.builder` as its `sliver:`.
- A page that must not scroll has a `HyperAppBar` in a `Column`.
- Another page: `Navigator.of(context).push(HyperPageRoute<void>(builder: (context) => const SleepPage()))`. The back
  button comes by itself.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `HyperSegmentedButton` | `HyperTabBar`: each tab is a section of its own |
| Two or more sections of one page | `HyperTabBar` | `HyperSegmentedButton` |
| The app's 2 to 5 main places | `HyperScaffold` | `HyperTabBar`, or a `HyperNavigationBar` and a `HyperNavigationRail` joined by hand |
| One of a few options in a form, each worth reading | `HyperRadioGroup` | `HyperSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `HyperSelect` | `HyperMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `HyperCombobox` | `HyperSelect`: too long to scan |
| Several options of a list | `HyperCheckboxGroup`, or `HyperTagInput` when there are many | a column of `HyperSwitch` |
| A setting that takes effect at once | `HyperSwitch` | `HyperCheckbox` |
| A yes or no that is sent with a form | `HyperCheckbox` | `HyperSwitch` |
| A condition that narrows a list, on or off | `HyperChip` | `HyperTabBar`, `HyperButton` |
| Items of one kind, one under the other | `HyperListTile` in a `HyperListGroup` | a `HyperCard` for each item |
| One subject with its own content and acts | `HyperCard` | cards inside cards |
| The facts of one record | `HyperDescriptionList` | `HyperTable` |
| The same facts of several records | `HyperTable`; `HyperDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `HyperCounter` | a text that jumps |
| A headline figure | `HyperStat` | large text in a `HyperCard` |
| Commands on one thing | `HyperMenu` from its button; `showHyperActionSheet` on a phone | `HyperSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `showHyperDialog` with a `HyperDialog`: at the bottom of a phone, in the middle of a wide window | `showHyperBottomSheet`, `showHyperToast` |
| A short task or form that leaves the page in place | `showHyperBottomSheet` | `showHyperDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showHyperSideSheet`: it is for a short look at an item |
| A short look at an item, over the page | `showHyperSideSheet` | `showHyperDialog` |
| A few words or one small control beside what they explain | `HyperPopover` | `showHyperDialog` |
| The name of an icon | `HyperTooltip` | `HyperPopover` |
| "Saved", "Deleted" with an Undo | `showHyperToast` | `showHyperDialog`; `HyperBanner` |
| An answer where the act was made (Copy to Copied) | `HyperSwap` in the button | `showHyperToast` |
| Something that stays true for now (offline, unpaid) | `HyperBanner` | `showHyperToast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showHyperToast`, `showHyperDialog` |
| Rows that come and go while the list is open | `HyperAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `HyperFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `HyperArrivingText` | a new text at every piece |
| A list with nothing in it yet | `HyperStatusView`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `HyperStatusView` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `HyperStatusView` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `HyperStatusView` with an error: nothing is broken |
| A list that is loading | `HyperSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `HyperSpinner` on an empty page |
| A region that is loading or has failed | `HyperStatusView`, or `HyperSkeleton` in the shape of what comes | `HyperSpinner` alone |
| How far a task has come | `HyperProgressBar` | `HyperMeter` |
| How each of several pieces of work stands (a step, an upload) | `HyperWorkMark` in its row or its `HyperTimeline` | a `HyperSpinner` in every row |
| How much of a limit is used | `HyperMeter`, `HyperGauge` | `HyperProgressBar` |
| Values over time | `HyperLineChart`; `HyperAreaChart` for a running total | `HyperBarChart` with 30 bars |
| Amounts side by side | `HyperBarChart` | `HyperDonutChart` |
| Shares of a whole, up to 6 | `HyperDonutChart` | more shares than that: `HyperBarChart` shows them |
| A trend inside a row or a tile | `HyperSparkline` | `HyperLineChart` |
| Items of one kind, below each other | `HyperListTile`s in a `HyperListGroup`, without lines | a `HyperCard` for each item |
| A setting with its switch | `HyperListTile` with a `HyperSwitch` as `trailing:` | `HyperCheckbox` |
| A setting with a few answers | `HyperListTile.choice` in a `HyperMenu`: the row shows the answer and opens the menu | a page of its own for three answers |
| A setting that opens a page | `HyperListTile` with `showChevron: true` | a button at the end of the row |
| Actions for what is open | `HyperMenu` from a `HyperIconButton.plain` in the bar | a row of buttons below the title |
| The main action of the app (new, write) | `HyperFloatingActionButton` as `floatingAction:` of `HyperScaffold` | `HyperButton.primary` at the top of a page |
| The most important value of a chart | `highlighted:` of `HyperBarChart`: it is blue, the others grey | a colour for every column |
| The most important number of a page | `theme.textTheme.display` above its chart | `HyperGauge` and the number once more |
| A weather page, a player, a page about a place | `HyperScene` with a `HyperBackdrop`: all components on it are of glass then | cards of glass on a plain page |
| Fields of a form | Flutter's `Form` around a `Column` with 12 between them; `HyperField` around a control without a label | a `Text` as a label |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like HyperOS's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `RawButton` is a press area that draws nothing: it works
with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `HyperSurface` draws the
box that a `HyperFace` describes, and changes its colour by itself for the states you pass on. For what else moves,
`HyperMotion` has HyperOS's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `HyperApp`. The parts' own words and the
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
extend `DefaultRawWidgetsLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `HyperApp`:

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

## What makes a screen HyperOS

Each rule has a way to check it.

1. **Groups, not lines.** What belongs together is on one white `HyperListGroup` or `HyperCard`, with the grey of the page
   between them. *Check: no `HyperDivider` in a list, no outline around a card.*
2. **Blue is what is on.** A switch, the chosen value and the main button have `theme.colors.accent` by themselves. Icons and
   titles are never blue. *Check: say for each blue thing what is on or what it does.*
3. **One main button.** The `HyperFloatingActionButton` of the app on a phone, or one `HyperButton.primary` at the bottom of a
   page or a dialog; the button beside it is the grey `HyperButton`, as high and as wide.
   *Check: at most one blue button can be seen at a time.*
4. **A large title.** The title of the page is in `HyperSliverAppBar` and gets smaller when the page scrolls; the bar has at
   most two `HyperIconButton.plain`. *Check: scroll the page; the title is small in the bar.*
5. **One large thin number.** `theme.textTheme.display` once on a page; elsewhere `theme.textTheme.bodyStrong` for a first
   line and `theme.textTheme.secondary` for a second one. *Check: no `TextStyle`, no second large number.*
6. **Smooth round corners.** They come from the components and from `corners:` of `HyperFeel`. *Check: no `BorderRadius` in the
   code.*
7. **Glass only above something.** On a plain page only bars, menus and dialogs are of glass. The buttons in the top bar are
   too, once the page has scrolled: use one or two, no more. *Check: no `BackdropFilter` in the code, and a `HyperScene` only
   with a picture that has a meaning.*
8. **Rows are easy to press.** All of a `HyperListTile` with an `onTap:` can be pressed. A `HyperSwitch` is at the end of its
   row and needs no `semanticLabel:` there: the row's text is its name. A title is one line.
   *Check at 360: no title in a row has a third line.*
9. **The same spaces everywhere.** 12 between groups and 16 inside one; `HyperSliverPage` has the margins. *Check: no other number in
   a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:hyper_design_ui/hyper_design_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No shadow below a card: only bars, menus and round buttons have one.
- No coloured cards and no coloured icons in a list of settings: the text is more important.
- None of Xiaomi's names, pictures, icons or fonts: this design system only follows theirs.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of hyper_design_ui it looks like one of them.
- [ ] The nine rules above, each with its check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
