---
name: studio-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the studio_ui package, the Studio design system: which part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on studio_ui or imports package:studio_ui/studio_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with studio_ui

Studio is an app as recording gear: brushed metal, keys that light, glass windows with lit figures, faders, knobs and level
meters. Controls stand on the metal, what people read stands on glass, and one lamp colour says what is live.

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
flutter pub add studio_ui lucide_icons_flutter
```

```dart
import 'package:studio_ui/studio_ui.dart';

void main() => runApp(
  const StudioApp(
    title: 'Session',
    debugShowCheckedModeBanner: false,
    home: SessionPage(),
  ),
);
```

`StudioApp` is the whole app: silver in light mode and graphite in dark mode after the device, page motion, toasts, the words
of every part. Put no other app widget around it. For a finish of your own give it two themes:
`StudioThemeData.from(indicator: …, finish: …)` as `theme:` and the same with `brightness: Brightness.dark` as
`darkTheme:`. `indicator:` is the lamps' colour, `finish:` the metal's.

Icons are `Icon(LucideIcons.mic)`, from the import above.

## A page

```dart
class SessionPage extends StatefulWidget {
  const SessionPage({super.key});

  @override
  State<SessionPage> createState() => _SessionPageState();
}

class _SessionPageState extends State<SessionPage> {
  final takes = [
    ('Take 3', 'the slow ending', '4:12'),
    ('Take 2', 'breath before the bridge', '4:05'),
    ('Take 1', 'too fast', '3:41'),
  ];

  String loaded = 'Take 3';
  bool playing = false;
  bool recording = false;
  double voice = .7;
  double guitar = .5;

  Future<void> _delete(int i) async {
    final take = takes[i];
    final sure = await showStudioDialog<bool>(
      context: context,
      builder: (context) => StudioDialog(
        title: Text('Delete ${take.$1}?'),
        content: const Text('Its recording goes with it.'),
        actions: [
          StudioButton(
            const Text('Keep'),
            onPressed: () => Navigator.of(context).pop(false),
          ),
          StudioButton(
            const Text('Delete'),
            isDestructiveAction: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => takes.remove(take));
    showStudioToast(
      context,
      '${take.$1} deleted',
      actionLabel: 'Undo',
      onAction: () => setState(() => takes.insert(i, take)),
    );
  }

  Widget _channel(String name, double value, ValueChanged<double> onChanged) =>
      Row(
        spacing: StudioSpacing.regular,
        children: [
          SizedBox(width: 72, child: StudioLegend(Text(name))),
          Expanded(
            child: StudioFader(
              value: value,
              semanticLabel: '$name level',
              onChanged: onChanged,
            ),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final length =
        [
          for (final take in takes)
            if (take.$1 == loaded) take.$3,
        ].firstOrNull ??
        '0:00';
    final deck = StudioPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: StudioSpacing.large,
        children: [
          StudioReadout(recording ? '0:07' : length),
          StudioMeter(
            level: playing || recording ? .62 : 0,
            peak: playing || recording ? .8 : null,
            semanticLabel: 'Level',
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: StudioSpacing.large,
            children: [
              StudioTransportKey(
                icon: const Icon(LucideIcons.rotateCcw),
                tooltip: 'Back to the start',
                onPressed: () {},
              ),
              StudioTransportKey(
                icon: Icon(playing ? LucideIcons.pause : LucideIcons.play),
                tooltip: playing ? 'Pause' : 'Play',
                lit: playing,
                onPressed: recording
                    ? null
                    : () => setState(() => playing = !playing),
              ),
              StudioTransportKey(
                icon: Icon(recording ? LucideIcons.square : LucideIcons.circle),
                tooltip: recording ? 'Stop' : 'Record',
                record: true,
                lit: recording,
                onPressed: () => setState(() {
                  recording = !recording;
                  playing = false;
                }),
              ),
            ],
          ),
          _channel('Voice', voice, (next) => setState(() => voice = next)),
          _channel('Guitar', guitar, (next) => setState(() => guitar = next)),
        ],
      ),
    );
    final list = StudioListGroup(
      header: const Text('Takes'),
      children: [
        for (final (i, (name, note, length)) in takes.indexed)
          StudioListTile(
            title: Text(name),
            subtitle: Text('$length, $note'),
            leading: StudioLamp(on: name == loaded),
            semanticLabel: name == loaded ? '$name, loaded' : null,
            showChevron: false,
            onTap: () => setState(() => loaded = name),
            trailing: StudioIconButton(
              icon: const Icon(LucideIcons.trash2),
              tooltip: 'Delete $name',
              onPressed: () => _delete(i),
            ),
          ),
      ],
    );
    return StudioScreen(
      topBar: StudioAppBar(
        title: const Text('Session'),
        actions: [
          StudioButton(
            const Text('Export'),
            onPressed: takes.isEmpty
                ? null
                : () => showStudioToast(context, 'The takes are exported'),
          ),
        ],
      ),
      body: MediaQuery.sizeOf(context).width >= 1024
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: StudioSpacing.extraLarge,
              children: [
                Expanded(child: deck),
                Expanded(child: list),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: StudioSpacing.extraLarge,
              children: [deck, list],
            ),
    );
  }
}
```

- The body scrolls by itself: put no `ListView` or `SingleChildScrollView` round it. For hundreds of rows set
  `scroll: false` on `StudioScreen` and give it a `ListView.builder`.
- Because the body scrolls, its height has no end: a `Row` in it keeps `crossAxisAlignment: CrossAxisAlignment.start`.
- `StudioScreen` holds the bar, the body and the foot on one column, 1200 wide; `maxWidth: 760` for a form, settings or one
  list.
- The act stands with what it acts on, as the keys above, or at the end of `StudioAppBar`, in `actions:`. A form has it in
  the `footer:` of `StudioScreen`.
- Two to five main places: `StudioAppShell.branches` with a page for each. It is a bank of keys on a phone, a rail from 600
  and a panel down the side from 1024; its `action:` is a `StudioShellAction`.
- On a computer controls and rows are 36 high; on a phone and a tablet they are 44 high. That comes by itself. Set `device: StudioDevice.mobile` on `StudioApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(StudioPageRoute<void>(builder: (context) => const SessionPage()))`. The bar shows
  its way back by itself.
- A form is checked when it is sent: `StudioForm` stands round the whole `StudioScreen`, `StudioTextFormField` takes a
  `validator:`, and the button in `footer:`, in a `Builder` of its own, calls `StudioForm.submit(context)`. What is
  wrong then stands at its field.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `StudioSegmentedButton` | `StudioTabBar`: each tab is a section of its own |
| Two or more sections of one page | `StudioTabBar` | `StudioSegmentedButton` |
| The app's 2 to 5 main places | `StudioAppShell` | `StudioTabBar`, or a `StudioNavigationBar` and a `StudioSideNavigation` joined by hand |
| One of a few options in a form, each worth reading | `StudioRadioGroup` | `StudioSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `StudioSelect` | `StudioMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `StudioCombobox` | `StudioSelect`: too long to scan |
| Several options of a list | `StudioCheckboxGroup`, or `StudioTagInput` when there are many | a column of `StudioSwitch` |
| A setting that takes effect at once | `StudioSwitch` | `StudioCheckbox` |
| A yes or no that is sent with a form | `StudioCheckbox` | `StudioSwitch` |
| A condition that narrows a list, on or off | `StudioChip` | `StudioTabBar`, `StudioButton` |
| Items of one kind, one under the other | `StudioListTile` in a `StudioListGroup` | a `StudioPanel` for each item |
| One subject with its own content and acts | `StudioPanel` | cards inside cards |
| The facts of one record | `StudioDescriptionList` | `StudioTable` |
| The same facts of several records | `StudioTable`; `StudioDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `StudioCounter` | a text that jumps |
| A headline figure | `StudioStat` | large text in a `StudioPanel` |
| Commands on one thing | `StudioMenu` from its button; `showStudioActionSheet` on a phone | `StudioSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `StudioDialog` | `showStudioBottomSheet`, `showStudioToast` |
| A short task or form that leaves the page in place | `showStudioBottomSheet` | `StudioDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showStudioSideSheet`: it is for a short look at an item |
| A short look at an item, over the page | `showStudioSideSheet` | `StudioDialog` |
| A few words or one small control beside what they explain | `StudioPopover` | `StudioDialog` |
| The name of an icon | `StudioTooltip` | `StudioPopover` |
| "Saved", "Deleted" with an Undo | `showStudioToast` | `StudioDialog`; `StudioBanner` |
| An answer where the act was made (Copy to Copied) | `StudioSwap` in the button | `showStudioToast` |
| Something that stays true for now (offline, unpaid) | `StudioBanner` | `showStudioToast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showStudioToast`, `StudioDialog` |
| Rows that come and go while the list is open | `StudioAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `StudioFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `StudioArrivingText` | a new text at every piece |
| A list with nothing in it yet | `StudioStatusView`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `StudioStatusView` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `StudioStatusView` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `StudioStatusView` with an error: nothing is broken |
| A list that is loading | `StudioSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `StudioSpinner` on an empty page |
| A region that is loading or has failed | `StudioStatusView`, or `StudioSkeleton` in the shape of what comes | `StudioSpinner` alone |
| How far a task has come | `StudioProgressBar` | `StudioMeter` |
| How each of several pieces of work stands (a step, an upload) | `StudioWorkMark` in its row or its `StudioTimeline` | a `StudioSpinner` in every row |
| How much of a limit is used | `StudioMeter`, `StudioGauge` | `StudioProgressBar` |
| Values over time | `StudioLineChart`; `StudioAreaChart` for a running total | `StudioBarChart` with 30 bars |
| Amounts side by side | `StudioBarChart` | `StudioPieChart` |
| Shares of a whole, up to 6 | `StudioPieChart` | more shares than that: `StudioBarChart` shows them |
| A trend inside a row or a tile | `StudioSparkline` | `StudioLineChart` |
| Controls that belong together | `StudioPanel`: a module of metal | `StudioDisplay` |
| Something to read (notes, an episode, a list) | `StudioDisplay`; rows in a `StudioListGroup` | text on a `StudioPanel` |
| Thousands of rows, or cells that people select, copy and type in as in a spreadsheet | `StudioDataGrid` | `StudioDataTable` with a field in every cell |
| A level that is set by ear or eye (volume, light, mix) | `StudioFader`; `StudioKnob` where several stand close together | `StudioTextField` with a number |
| A level that is measured | `StudioMeter` | `StudioProgressBar` |
| A figure people check often (a time, a count) | `StudioReadout` | large plain text |
| Start and stop something that runs | `StudioTransportKey`, lit while it runs | `StudioButton` with a word that changes |
| Fields of a form | `StudioTextFormField` in a `StudioForm`; any other control under a label in a `StudioFormField` | a `StudioLegend` over a control |
| On or off in settings | `StudioListTile.toggle` in a `StudioListGroup` | `StudioLamp` as a button |
| A state | `StudioLamp` with a word beside it, or a `StudioTag` | a coloured word |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Studio's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `RawButton` is a press area that draws nothing: it works
with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `AnimatedStudioSurface`
draws a key, raised or lit, and goes down and comes up by itself. For what else moves, `theme.motion` has Studio's
springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `StudioApp`. The parts' own words and the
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
extend `DefaultStudioLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `StudioApp`:

```dart
import 'package:flutter/foundation.dart' show SynchronousFuture;

class AppTexts extends DefaultStudioLocalizations {
  AppTexts(super.locale) : super.forLocale();

  @override
  String get dataTableEmptyLabel => 'No files yet';
}

class AppTextsDelegate extends LocalizationsDelegate<StudioLocalizations> {
  const AppTextsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<StudioLocalizations> load(Locale locale) =>
      SynchronousFuture(AppTexts(locale));

  @override
  bool shouldReload(AppTextsDelegate old) => false;
}
```

## What makes a screen Studio

Each rule has a way to check it.

1. **Controls on metal, reading on glass.** Keys, faders and knobs stand on a `StudioPanel` or the page; lists and longer
   text on a `StudioDisplay` or in a `StudioListGroup`, which is glass already. *Check: no fader on glass, no paragraph on
   metal.*
2. **A light means live.** The lamps' colour is on what is on, playing or measured. *Check: turn everything off; nothing on
   the page is lit but the one main key.*
3. **One lit key.** `StudioButton.lit`, or a `StudioTransportKey` that is `lit:`, is the act of the page. Every other is a
   `StudioButton` in the metal, or a `StudioButton.text` for the least. Keys side by side have one height and their words on
   one line. *Check: at most one lit key while nothing runs; an open dialog counts as a page of its own.*
4. **Red is for recording and for what destroys.** `record: true` on `StudioTransportKey`, `isDestructiveAction: true` on
   `StudioButton`. *Check: no other red.*
5. **Gear only where something is set or measured.** A knob turns a value, a meter shows a level, a readout a figure.
   *Check: no knob, screw, lamp or meter stands there as decoration.*
6. **Every control has its printed word.** `StudioLegend` beside or over it, or its own label; a `StudioTransportKey` has a `tooltip:`.
   *Check: read the page aloud; no control is without a name.*
7. **No panel in a panel.** A `StudioDisplay` may be set into a `StudioPanel`, nothing deeper. *Check: follow each down.*
8. **Text styles by role.** `theme.textTheme.title` for a part's name, `theme.textTheme.body` to read,
   `theme.textTheme.secondary` for a note. Quieter words take `theme.colors.legendMuted`. *Check: no `TextStyle(`.*
9. **Its own distances.** `StudioSpacing.regular` between things in a panel, `StudioSpacing.large` between its groups,
   `StudioSpacing.extraLarge` between parts of the page. *Check: no plain number in a `Padding` or the `spacing:` of a
   `Row` or `Column`.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:studio_ui/studio_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No wood, no leather, no photo of gear: the metal is drawn by the look.
- No coloured panels beside each other: one finish for the whole app.
- No figures in a `StudioReadout` that people have to type: that is a `StudioTextField`.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of studio_ui it looks like one of them.
- [ ] The nine rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
