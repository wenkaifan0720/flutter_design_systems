---
name: polariscope-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the polariscope_ui package, the Polariscope design system: which part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on polariscope_ui or imports package:polariscope_ui/polariscope_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with polariscope_ui

Polariscope is controls moulded in clear plastic and seen between two polarisers: stress in the plastic shows as bands of
colour, at rest already, and a touch bends them. Words stay solid on the clear middle of each piece.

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
flutter pub add polariscope_ui
```

```dart
import 'dart:math' as math;

import 'package:polariscope_ui/polariscope_ui.dart';

void main() => runApp(
  PolariscopeApp(
    title: 'Radio',
    debugShowCheckedModeBanner: false,
    theme: PolariscopeThemeData.light(),
    darkTheme: PolariscopeThemeData.dark(),
    home: const RadioPage(),
  ),
);
```

`PolariscopeApp` is the whole app: light and dark after the device, the lit ground, page motion, toasts, the words of every
part. Put no other app widget around it. A brand's colour is dyed into the plastic:
`PolariscopeThemeData.light(dye: PolariscopeDye(…))` and the same for `PolariscopeThemeData.dark`. How much colour
the plastic shows is `effects:` on both themes: `PolariscopeEffects.standard` by itself, `PolariscopeEffects.vivid` for more,
`PolariscopeEffects.quiet` for less.

Icons are `PolariscopeIcon(PolariscopeIcons.play)`.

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
      final side = math.max(20.0, (box.maxWidth - maxWidth) / 2);
      return Column(
        children: [
          Padding(
            // The bar has 20 of its own.
            padding: EdgeInsets.symmetric(horizontal: side - 20),
            child: PolariscopeAppBar(title: Text(title), actions: actions),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: side, vertical: 20),
              child: body,
            ),
          ),
        ],
      );
    },
  );
}

class RadioPage extends StatefulWidget {
  const RadioPage({super.key});

  @override
  State<RadioPage> createState() => _RadioPageState();
}

class _RadioPageState extends State<RadioPage> {
  static const stations = [
    ('Harbour', 'Slow music, no news'),
    ('Radio Nord', 'Talk until ten, then jazz'),
    ('Long Wave', 'Old records'),
  ];

  String station = 'Harbour';
  bool playing = true;
  double volume = .6;

  Future<void> _sleep() async {
    final sure = await showPolariscopeDialog<bool>(
      context: context,
      builder: (context) => PolariscopeDialog(
        title: const Text('Stop in an hour?'),
        content: const Text('The music fades out by itself.'),
        actions: [
          PolariscopeButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not now'),
          ),
          PolariscopeButton.primary(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Stop then'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    showPolariscopeToast(context, const Text('It stops in an hour'));
  }

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final now = PolariscopeCard(
      bands: PolariscopeBands.rich,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(
            playing ? 'Playing now' : 'Paused',
            style: theme.textTheme.small.copyWith(color: theme.colors.inkSoft),
          ),
          Text(station, style: theme.textTheme.display),
          PolariscopeSlider(
            semanticLabel: 'Volume',
            value: volume,
            onChanged: (next) => setState(() => volume = next),
          ),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: PolariscopeButton.primary(
                  icon: PolariscopeIcon(
                    playing ? PolariscopeIcons.pause : PolariscopeIcons.play,
                  ),
                  onPressed: () => setState(() => playing = !playing),
                  child: Text(playing ? 'Pause' : 'Play'),
                ),
              ),
              Expanded(
                child: PolariscopeButton(
                  icon: const PolariscopeIcon(PolariscopeIcons.timer),
                  onPressed: _sleep,
                  child: const Text('Sleep'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    final list = PolariscopeListGroup(
      header: 'Stations',
      children: [
        for (final (name, note) in stations)
          PolariscopeListTile(
            title: Text(name),
            subtitle: Text(note),
            trailing: name == station
                ? const PolariscopeIcon(PolariscopeIcons.check)
                : null,
            onTap: () => setState(() => station = name),
          ),
      ],
    );
    final week = PolariscopeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text('Hours this week', style: theme.textTheme.heading),
          const PolariscopeBarChart(
            height: 160,
            semanticLabel: 'Hours of radio on each day of this week',
            categories: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
            series: [
              PolariscopeChartSeries(
                label: 'Hours',
                points: [
                  PolariscopeChartPoint(0, 2),
                  PolariscopeChartPoint(1, 3),
                  PolariscopeChartPoint(2, 1),
                  PolariscopeChartPoint(3, 4),
                  PolariscopeChartPoint(4, 2),
                ],
              ),
            ],
          ),
        ],
      ),
    );
    return AppPage(
      title: 'Radio',
      body: MediaQuery.sizeOf(context).width >= 1024
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 24,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 20,
                    children: [now, week],
                  ),
                ),
                Expanded(child: list),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 20,
              children: [now, list, week],
            ),
    );
  }
}
```

- Keep `AppPage` for every page of the app: the bar and the body stand on one margin at every width, and the bar keeps
  clear of the clock. A page without `PolariscopeScaffold` round it ends in a `SafeArea` with `top: false`, clear of the
  home bar.
- Because the body scrolls, its height has no end: a `Row` in it keeps `crossAxisAlignment: CrossAxisAlignment.start`.
- The act stands by what it acts on, as in the card above, or at the end of `PolariscopeAppBar`, in `actions:`. A form has
  its Save under the last field.
- Two to five main places: `PolariscopeScaffold.branches` with a page for each. It is a bar on a phone, a rail from 600 and
  a sidebar from 1024.
- Another page: `Navigator.of(context).push(PolariscopePageRoute<void>(builder: (context) => const RadioPage()))`. The bar
  shows its way back by itself.
- A form is checked when it is sent, not while someone types: the button looks at the answers and gives
  `PolariscopeTextField` its `errorText:`; the next edit takes it away.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `PolariscopeSegmentedButton` | `PolariscopeTabBar`: each tab is a section of its own |
| Two or more sections of one page | `PolariscopeTabBar` | `PolariscopeSegmentedButton` |
| The app's 2 to 5 main places | `PolariscopeScaffold` | `PolariscopeTabBar`, or a `PolariscopeNavigationBar` and a `PolariscopeNavigationRail` joined by hand |
| One of a few options in a form, each worth reading | `PolariscopeRadioGroup` | `PolariscopeSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `PolariscopeSelect` | `PolariscopeMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `PolariscopeCombobox` | `PolariscopeSelect`: too long to scan |
| Several options of a list | `PolariscopeCheckboxGroup`, or `PolariscopeTagInput` when there are many | a column of `PolariscopeSwitch` |
| A setting that takes effect at once | `PolariscopeSwitch` | `PolariscopeCheckbox` |
| A yes or no that is sent with a form | `PolariscopeCheckbox` | `PolariscopeSwitch` |
| A condition that narrows a list, on or off | `PolariscopeChip` | `PolariscopeTabBar`, `PolariscopeButton` |
| Items of one kind, one under the other | `PolariscopeListTile` in a `PolariscopeListGroup` | a `PolariscopeCard` for each item |
| One subject with its own content and acts | `PolariscopeCard` | cards inside cards |
| The facts of one record | `PolariscopeDescriptionList` | `PolariscopeTable` |
| The same facts of several records | `PolariscopeTable`; `PolariscopeDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `PolariscopeCounter` | a text that jumps |
| A headline figure | `PolariscopeStat` | large text in a `PolariscopeCard` |
| Commands on one thing | `PolariscopeMenu` from its button; `showPolariscopeActionSheet` on a phone | `PolariscopeSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `showPolariscopeDialog` | `showPolariscopeBottomSheet`, `showPolariscopeToast` |
| A short task or form that leaves the page in place | `showPolariscopeBottomSheet` | `showPolariscopeDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showPolariscopeSideSheet`: it is for a short look at an item |
| A short look at an item, over the page | `showPolariscopeSideSheet` | `showPolariscopeDialog` |
| A few words or one small control beside what they explain | `PolariscopePopover` | `showPolariscopeDialog` |
| The name of an icon | `PolariscopeTooltip` | `PolariscopePopover` |
| "Saved", "Deleted" with an Undo | `showPolariscopeToast` | `showPolariscopeDialog`; `PolariscopeBanner` |
| An answer where the act was made (Copy to Copied) | `PolariscopeSwap` in the button | `showPolariscopeToast` |
| Something that stays true for now (offline, unpaid) | `PolariscopeBanner` | `showPolariscopeToast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showPolariscopeToast`, `showPolariscopeDialog` |
| Rows that come and go while the list is open | `PolariscopeAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `PolariscopeFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `PolariscopeArrivingText` | a new text at every piece |
| A list with nothing in it yet | `PolariscopeStatusView`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `PolariscopeStatusView` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `PolariscopeStatusView` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `PolariscopeStatusView` with an error: nothing is broken |
| A list that is loading | `PolariscopeSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `PolariscopeSpinner` on an empty page |
| A region that is loading or has failed | `PolariscopeStatusView`, or `PolariscopeSkeleton` in the shape of what comes | `PolariscopeSpinner` alone |
| How far a task has come | `PolariscopeProgressBar` | `PolariscopeMeter` |
| How each of several pieces of work stands (a step, an upload) | `PolariscopeWorkMark` in its row or its `PolariscopeTimeline` | a `PolariscopeSpinner` in every row |
| How much of a limit is used | `PolariscopeMeter`, `PolariscopeGauge` | `PolariscopeProgressBar` |
| Values over time | `PolariscopeLineChart`; `PolariscopeAreaChart` for a running total | `PolariscopeBarChart` with 30 bars |
| Amounts side by side | `PolariscopeBarChart` | `PolariscopeDonutChart` |
| Shares of a whole, up to 6 | `PolariscopeDonutChart` | more shares than that: `PolariscopeBarChart` shows them |
| A trend inside a row or a tile | `PolariscopeSparkline` | `PolariscopeLineChart` |
| A page of settings | `PolariscopeListGroup` for each subject, a `PolariscopeListTile` for each setting with a `PolariscopeSwitch` as `trailing:` | a `PolariscopeCard` for each setting |
| Fields of a form | `PolariscopeTextField` with its `labelText:`; any other control under a label in a `PolariscopeField` | a `Text` over a control |
| The one thing a page is about | `PolariscopeCard(bands: PolariscopeBands.rich)` | a picture or a coloured panel behind it |
| An accent of the app's own | `dye:` on `PolariscopeThemeData.light` and `PolariscopeThemeData.dark` | a colour on each button |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Polariscope's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `RawButton` is a press area that draws nothing: it works
with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `PolariscopeCard` draws the
plastic, whose coloured bands move by themselves when the button round it is hovered or pressed. Pass the keyboard focus
on to it. [references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole,
and what each of these takes.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `PolariscopeApp`. The parts' own words and the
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
extend `DefaultRawWidgetsLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `PolariscopeApp`:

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

## What makes a screen Polariscope

Each rule has a way to check it.

1. **The plastic carries the colour, nothing else does.** Bands come from the parts. A state has a `PolariscopeTone` on a
   `PolariscopeTag` or a `PolariscopeBanner`, with a word. *Check: no `Color(0x`, no `Gradient`, no coloured icon.*
2. **One rich piece.** `PolariscopeBands.rich` belongs to the one card the page is about; every other keeps the bands it has
   by itself. *Check: at most one can be seen at a time.*
3. **One printed key.** `PolariscopeButton.primary` is the page's one act. Every other is `PolariscopeButton`, or
   `PolariscopeButton.text` for the least. Keys side by side have one height and their words on one line. *Check: at most one
   can be seen; an open dialog counts as a page of its own.*
4. **Words on the clear middle.** A piece is clear where its words are: give it room, and set no words over a band.
   *Check: no `Text` closer than 16 to a card's edge, no small text on a `PolariscopeBands.rich` card's rim.*
5. **One sheet.** What lies in a `PolariscopeCard` shows that card's bands, running on through it. No card stands in a
   card, and a `PolariscopeListGroup` is a piece already. *Check: follow each card down.*
6. **A touch answers with light.** Hover, press and drag bend the bands by themselves. *Check: no scale, no lift, no ripple
   and no glow of your own.*
7. **Text styles by role.** `theme.textTheme.display` for the one large word or figure, `theme.textTheme.heading` for a
   card's name, `theme.textTheme.body` to read, `theme.textTheme.small` for a note. Quieter words take
   `theme.colors.inkSoft`. *Check: no `TextStyle(`.*
8. **Its own distances.** 20 between pieces and round the page, 24 between two columns, 16 in a card, 12 between keys side by
   side. *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*
9. **A width for reading.** `AppPage` holds a page of several parts to 1200, and with 760 a form, settings or one list.
   *Check at 1440: no field is wider than 760, and no page of several parts is one narrow column beside an empty half.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:polariscope_ui/polariscope_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No photo or pattern behind the plastic: the ground is the light it is seen by.
- No `BackdropFilter`: this is clear plastic, not frosted glass.
- No bands that move by themselves on a page people read.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of polariscope_ui it looks like one of them.
- [ ] The nine rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
