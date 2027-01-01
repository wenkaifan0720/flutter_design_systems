---
name: streamline-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the streamline_ui package, the Streamline design system: which part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on streamline_ui or imports package:streamline_ui/streamline_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with streamline_ui

Streamline is a machine of the thirties: cream enamel, polished chrome round it, keys of cast resin that sink when they are
pressed, and one warm lamp behind the glass. In dark mode the enamel is navy and the lamps are brass.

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
flutter pub add streamline_ui
```

```dart
import 'dart:math' as math;

import 'package:streamline_ui/streamline_ui.dart';

void main() => runApp(
  StreamlineApp(
    title: 'Kitchen',
    debugShowCheckedModeBanner: false,
    theme: StreamlineThemeData.light(),
    darkTheme: StreamlineThemeData.dark(),
    home: const KitchenPage(),
  ),
);
```

`StreamlineApp` is the whole app: light and dark after the device, the enamel under every page, page motion, toasts, the
words of every part. Put no other app widget around it. A brand's colour is cast into the main key:
`StreamlineThemeData.from(accent: …, brightness: Brightness.light)` as `theme:` and the dark one as `darkTheme:`. How much the chrome
shines is `effects:` on both themes: `StreamlineEffects.standard` by itself, `StreamlineEffects.vivid` for more,
`StreamlineEffects.quiet` for less.

Icons are `StreamlineIcon(StreamlineIcons.timer)`.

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
      final back = ModalRoute.canPopOf(context) ?? false;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StreamlineAppBar(
            titleSpacing: side,
            // The band runs across the window, its name and keys keep to the
            // page: the bar begins 10 in and ends 12 in, after a gap of 6.
            leading: back
                ? Padding(
                    padding: EdgeInsetsDirectional.only(start: side - 10),
                    child: StreamlineIconButton(
                      icon: const StreamlineIcon(StreamlineIcons.back),
                      semanticLabel: 'Back',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  )
                : null,
            title: Text(title),
            actions: [
              ...actions,
              if (actions.isNotEmpty && side > 20) SizedBox(width: side - 18),
            ],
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

class KitchenPage extends StatefulWidget {
  const KitchenPage({super.key});

  @override
  State<KitchenPage> createState() => _KitchenPageState();
}

class _KitchenPageState extends State<KitchenPage> {
  static const timers = [
    ('Bread', 'Upper oven, 220 degrees', '24:00'),
    ('Eggs', 'Six minutes for soft', '6:00'),
    ('Tea', 'The green one', '3:00'),
  ];

  bool running = true;
  String now = 'Bread';
  double heat = 220;

  Future<void> _stop() async {
    final sure = await showStreamlineDialog<bool>(
      context: context,
      builder: (context) => StreamlineDialog(
        title: Text('Stop “$now”?'),
        content: const Text('It begins again with its full time.'),
        actions: [
          StreamlineButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Go on'),
          ),
          StreamlineButton.primary(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Stop'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => running = false);
    showStreamlineToast(
      context,
      Text('“$now” has stopped'),
      actionLabel: const Text('Undo'),
      onAction: () => setState(() => running = true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final clock = StreamlineCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(now, style: theme.textTheme.heading),
          StreamlineReadout(lit: running, child: const Text('18:42')),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: StreamlineButton.primary(
                  onPressed: () => setState(() => running = !running),
                  child: Text(running ? 'Pause' : 'Go on'),
                ),
              ),
              Expanded(
                child: StreamlineButton(
                  onPressed: running ? _stop : null,
                  child: const Text('Stop'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    final oven = StreamlineCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text('Oven', style: theme.textTheme.heading),
          StreamlineSlider(
            semanticLabel: 'Heat',
            min: 50,
            max: 250,
            value: heat,
            onChanged: (next) => setState(() => heat = next),
          ),
          Text(
            '${heat.round()} degrees, warm in nine minutes',
            style: theme.textTheme.small.copyWith(color: theme.colors.inkSoft),
          ),
        ],
      ),
    );
    final list = StreamlineListGroup(
      header: const Text('Timers'),
      children: [
        for (final (name, note, time) in timers)
          StreamlineListTile(
            title: Text(name),
            subtitle: Text(note),
            trailing: Text(time),
            selected: name == now,
            onTap: () => setState(() => now = name),
          ),
      ],
    );
    return AppPage(
      title: 'Kitchen',
      body: MediaQuery.sizeOf(context).width >= 1024
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 24,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 20,
                    children: [clock, oven],
                  ),
                ),
                Expanded(child: list),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 20,
              children: [clock, list, oven],
            ),
    );
  }
}
```

- Keep `AppPage` for every page of the app: the bar's name and keys and the body stand on one margin at every width. A page
  without `StreamlineScaffold` round it ends in a `SafeArea` with `top: false`, clear of the home bar.
- Because the body scrolls, its height has no end: a `Row` in it keeps `crossAxisAlignment: CrossAxisAlignment.start`.
- The act stands by what it acts on, as in the card above, or at the end of `StreamlineAppBar`, in `actions:`. A form has
  its Save under the last field.
- Two to five main places: `StreamlineScaffold` with the chosen page as `body:`. It is a bar on a phone, a rail from 600 and
  a sidebar from 1024.
- `device: StreamlineDevice.adaptive(context)` on `StreamlineApp` makes buttons 40 high and fields 42 on a computer; without it
  they are 48 and 50 high on every device. `StreamlineDevice.mobile` is for a till or a screen on a wall.
- Another page: `Navigator.of(context).push(StreamlinePageRoute<void>(builder: (context) => const KitchenPage()))`.
- A form is checked when it is sent, not while someone types: the button looks at the answers and gives
  `StreamlineTextField` its `errorText:`; the next edit takes it away.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `StreamlineSegmentedButton` | `StreamlineTabBar`: each tab is a section of its own |
| Two or more sections of one page | `StreamlineTabBar` | `StreamlineSegmentedButton` |
| The app's 2 to 5 main places | `StreamlineScaffold` | `StreamlineTabBar`, or a `StreamlineNavigationBar` and a `StreamlineNavigationRail` joined by hand |
| One of a few options in a form, each worth reading | `StreamlineRadioGroup` | `StreamlineSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `StreamlineSelect` | `StreamlineMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `StreamlineCombobox` | `StreamlineSelect`: too long to scan |
| Several options of a list | `StreamlineCheckboxGroup`, or `StreamlineMultiSelect` when there are many | a column of `StreamlineSwitch` |
| A setting that takes effect at once | `StreamlineSwitch` | `StreamlineCheckbox` |
| A yes or no that is sent with a form | `StreamlineCheckbox` | `StreamlineSwitch` |
| A condition that narrows a list, on or off | `StreamlineChip` | `StreamlineTabBar`, `StreamlineButton` |
| Items of one kind, one under the other | `StreamlineListTile` in a `StreamlineListGroup` | a `StreamlineCard` for each item |
| One subject with its own content and acts | `StreamlineCard` | cards inside cards |
| The facts of one record | `StreamlineDescriptionList` | `StreamlineTable` |
| The same facts of several records | `StreamlineTable`; `StreamlineDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `StreamlineCounter` | a text that jumps |
| A headline figure | `StreamlineStat` | large text in a `StreamlineCard` |
| Commands on one thing | `StreamlineMenu` from its button; `showStreamlineActionSheet` on a phone | `StreamlineSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `showStreamlineDialog` | `showStreamlineBottomSheet`, `showStreamlineToast` |
| A short task or form that leaves the page in place | `showStreamlineBottomSheet` | `showStreamlineDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showStreamlineSideSheet`: it is for a short look at an item |
| A short look at an item, over the page | `showStreamlineSideSheet` | `showStreamlineDialog` |
| A few words or one small control beside what they explain | `StreamlinePopover` | `showStreamlineDialog` |
| The name of an icon | `StreamlineTooltip` | `StreamlinePopover` |
| "Saved", "Deleted" with an Undo | `showStreamlineToast` | `showStreamlineDialog`; `StreamlineBanner` |
| An answer where the act was made (Copy to Copied) | `StreamlineSwap` in the button | `showStreamlineToast` |
| Something that stays true for now (offline, unpaid) | `StreamlineBanner` | `showStreamlineToast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showStreamlineToast`, `showStreamlineDialog` |
| Rows that come and go while the list is open | `StreamlineAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `StreamlineFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `StreamlineArrivingText` | a new text at every piece |
| A list with nothing in it yet | `StreamlineStatusView`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `StreamlineStatusView` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `StreamlineStatusView` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `StreamlineStatusView` with an error: nothing is broken |
| A list that is loading | `StreamlineSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `StreamlineSpinner` on an empty page |
| A region that is loading or has failed | `StreamlineStatusView`, or `StreamlineSkeleton` in the shape of what comes | `StreamlineSpinner` alone |
| How far a task has come | `StreamlineProgressBar` | `StreamlineMeter` |
| How each of several pieces of work stands (a step, an upload) | `StreamlineWorkMark` in its row or its `StreamlineTimeline` | a `StreamlineSpinner` in every row |
| How much of a limit is used | `StreamlineMeter`, `StreamlineGauge` | `StreamlineProgressBar` |
| Values over time | `StreamlineLineChart`; `StreamlineAreaChart` for a running total | `StreamlineBarChart` with 30 bars |
| Amounts side by side | `StreamlineBarChart` | `StreamlineDonutChart` |
| Shares of a whole, up to 6 | `StreamlineDonutChart` | more shares than that: `StreamlineBarChart` shows them |
| A trend inside a row or a tile | `StreamlineSparkline` | `StreamlineLineChart` |
| A page of settings | `StreamlineListGroup` for each subject, a `StreamlineListTile` for each setting with a `StreamlineSwitch` as `trailing:` | a `StreamlineCard` for each setting |
| Fields of a form | `StreamlineTextField` with its `label:`; any other control under a label in a `StreamlineField` | a `Text` over a control |
| The one value a page is about | `StreamlineReadout`: lit while it runs | large plain text |
| A figure among others | `StreamlineStat` | several `StreamlineReadout` side by side |
| A key that opens or shows something | `StreamlineButton`, or `StreamlineButton.chrome` for one tool beside a readout | `StreamlineButton.primary` |
| An icon before each row | `StreamlineSocket` as `leading:` of `StreamlineListTile` | a coloured square |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Streamline's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `RawButton` is a press area that draws nothing: it works
with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `StreamlineCard` draws the
enamel in its chrome edge. The keyboard focus is a light round it, in the colour `lamp` of the theme.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `StreamlineApp`. The parts' own words and the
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
extend `DefaultRawWidgetsLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `StreamlineApp`:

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

## What makes a screen Streamline

Each rule has a way to check it.

1. **Everything is a thing.** A key sinks, a rocker tips, a lamp lights; nothing lifts, grows or slides under a finger.
   *Check: no `AnimatedScale`, no shadow that grows, no ripple.*
2. **One key in the accent.** `StreamlineButton.primary` is the page's act, cast in colour. Every other is
   `StreamlineButton`, or `StreamlineButton.text` for the least. Keys side by side have one height and their words on one
   line. *Check: at most one can be seen; an open dialog counts as a page of its own.*
3. **One lamp.** Warm light stands behind what runs, what is on and what has the keyboard. *Check: turn everything off; the
   page has no light left.*
4. **Chrome is an edge, not a surface.** It runs round enamel as the parts draw it. *Check: no panel, card or bar of your own
   in chrome, and no `Gradient`.*
5. **One readout.** `StreamlineReadout` holds what its page is about. *Check: at most one can be seen.*
6. **No panel in a panel.** A `StreamlineListGroup` is one already, and no `StreamlineCard` stands in another. *Check:
   follow each one down.*
7. **Text styles by role.** `theme.textTheme.heading` for a panel's name, `theme.textTheme.body` to read,
   `theme.textTheme.small` for a note. The capitals of the bar come by themselves: write “Kitchen”, not “KITCHEN”. Quieter
   words take `theme.colors.inkSoft`. *Check: no `TextStyle(`, no text typed in capitals.*
8. **Its own distances.** 20 between panels and round the page, 24 between two columns, 16 in a panel, 12 between keys side by
   side. *Check: outside `AppPage` no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or
   `Column`.*
9. **A width for reading.** `AppPage` holds a page of several parts to 1200, and with 760 a form, settings or one list.
   *Check at 1440: no field is wider than 760, and no page of several parts is one narrow column beside an empty half.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:streamline_ui/streamline_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No rivets, no wings, no speed lines of your own: the bar has them.
- No sepia, no worn paper, no old photographs as decoration: it is new, only from then.
- No second colour for keys.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of streamline_ui it looks like one of them.
- [ ] The nine rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
