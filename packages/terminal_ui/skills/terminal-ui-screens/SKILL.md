---
name: terminal-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the terminal_ui package, the Terminal design system: which component to use for what, its exact names and parameters, how a page is laid out on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on terminal_ui or imports package:terminal_ui/terminal_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with terminal_ui

Terminal looks like a good terminal program: everything is on a grid of characters, frames are drawn in lines with the title in
the top one, buttons are in brackets, a chosen row is grey, and every action shows its shortcut.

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
flutter pub add terminal_ui
```

```dart
import 'package:flutter/services.dart';
import 'package:terminal_ui/terminal_ui.dart';

void main() => runApp(
  const TermApp(
    title: 'backups',
    debugShowCheckedModeBanner: false,
    home: BackupsPage(),
  ),
);
```

`TermApp` is the whole app: light and dark as the device is set, page transitions, toasts and the components' texts. Put no
other app widget around it. For your own accent colour give it `TermThemeData.dark(accent: …)` as `darkTheme:` and
`TermThemeData.light(accent: …)` as `theme:`.

An icon is a character in a `Text`, such as `Text('≡')`; no icon package is needed.

## A page

```dart
class BackupsPage extends StatefulWidget {
  const BackupsPage({super.key});

  @override
  State<BackupsPage> createState() => _BackupsPageState();
}

class _BackupsPageState extends State<BackupsPage> {
  final runs = [
    ('today 04:00', '4.2 gb in 6 min', true),
    ('yesterday 04:00', '3.9 gb in 5 min', true),
    ('friday 04:00', 'the disk was full', false),
    ('thursday 04:00', '4.0 gb in 6 min', true),
  ];

  bool running = false;

  void _run() => setState(() => running = true);

  Future<void> _delete(int i) async {
    final run = runs[i];
    final sure = await showTermConfirmDialog(
      context: context,
      title: const Text('delete backup'),
      message: Text('“${run.$1}” is gone for good.'),
      confirmLabel: 'delete',
      cancelLabel: 'keep',
      isDestructiveAction: true,
    );
    if (sure != true || !mounted) return;
    setState(() => runs.remove(run));
    showTermToast(context, message: 'backup deleted', tone: TermTone.success);
  }

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid;
    final disk = TermPane(
      title: const Text('disk'),
      trailing: const Text('nas-01'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TermMeter(
            value: .72,
            label: const Text('used'),
            reading: const Text('720 of 1000 gb'),
          ),
          SizedBox(height: grid.lines(1)),
          Text(
            running ? 'next: running now' : 'next: tomorrow 04:00',
            style: context.termTheme.dimStyle,
          ),
        ],
      ),
    );
    final list = TermPane.list(
      title: const Text('last runs'),
      children: [
        for (final (i, (time, note, good)) in runs.indexed)
          TermListTile(
            leading: Text(good ? '✓' : '✗'),
            title: Text(time),
            subtitle: Text(note),
            action: TermIconButton(
              glyph: const Text('×'),
              semanticLabel: 'delete the backup of $time',
              onPressed: () => _delete(i),
            ),
          ),
      ],
    );
    const week = TermPane(
      title: Text('size'),
      child: TermBarChart(
        unit: 'gb',
        semanticLabel: 'Size of each backup of this week in gigabytes',
        bars: [
          ('mon', 3.8),
          ('tue', 4.1),
          ('wed', 4),
          ('thu', 4),
          ('sat', 3.9),
        ],
      ),
    );
    // A button only shows its shortcut; the page sets it up.
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyR): () {
          if (!running) _run();
        },
      },
      child: Focus(
        autofocus: true,
        includeSemantics: false,
        child: TermScaffold(
          statusLine: TermStatusLine(
            mode: Text(running ? 'RUNNING' : 'IDLE'),
            segments: [TermStatusSegment('${runs.length} backups')],
            keys: const [(keys: 'r', label: 'run now')],
          ),
          body: TermScreen(
            title: const Text('backups'),
            maxCols: 132,
            actions: [
              TermButton.filled(
                label: const Text('run now'),
                shortcut: const SingleActivator(LogicalKeyboardKey.keyR),
                onPressed: running ? null : _run,
              ),
            ],
            body: grid.colsIn(MediaQuery.sizeOf(context).width) >= 113
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            disk,
                            SizedBox(height: grid.lines(1)),
                            week,
                          ],
                        ),
                      ),
                      SizedBox(width: grid.cols(2)),
                      Expanded(child: list),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      disk,
                      SizedBox(height: grid.lines(1)),
                      list,
                      SizedBox(height: grid.lines(1)),
                      week,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
```

- The body scrolls by itself: put no `ListView` or `SingleChildScrollView` around it. For hundreds of rows make the
  `body:` of `TermScaffold` a `Column` of a `TermTopBar` and an `Expanded` `ListView.builder`.
- Because the body scrolls, it has no limit to its height: a `Row` in it needs `crossAxisAlignment: CrossAxisAlignment.start`.
- The main action of a page is a `TermButton.filled` in the `actions:` of `TermScreen`, with its `shortcut:`, which the
  `TermStatusLine` shows too. A form has it below its last field. Nothing floats over the text.
- Two to five main pages: `TermScaffold.branches` with a `TermScreen` for each. It shows them in a bar at the bottom of a
  phone, in a rail from 600 wide and in a side bar from 1100.
- On a computer a row is one line high; on a phone and a tablet it is two lines high. That comes by itself. Set `device: TermDevice.mobile` on `TermApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(TermPageRoute<void>(builder: (context) => const BackupsPage()))`. The back
  button comes by itself.

Read [references/form.md](references/form.md) before you write a page whose answers are sent together.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `TermToggleGroup` | `TermTabBar`: each tab is a section of its own |
| Two or more sections of one page | `TermTabBar` | `TermToggleGroup` |
| The app's 2 to 5 main places | `TermScaffold` | `TermTabBar`, or a `TermNavigationBar` and a `TermSideBar` joined by hand |
| One of a few options in a form, each worth reading | `TermRadio` | `TermSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `TermSelect` | `TermMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `TermCombobox` | `TermSelect`: too long to scan |
| Several options of a list | `TermCheckboxGroup`, or `TermTagInput` when there are many | a column of `TermSwitch` |
| A setting that takes effect at once | `TermSwitch` | `TermCheckbox` |
| A yes or no that is sent with a form | `TermCheckbox` | `TermSwitch` |
| A condition that narrows a list, on or off | `TermChip` | `TermTabBar`, `TermButton` |
| Items of one kind, one under the other | `TermListTile` in a `TermPane` | a `TermPane` for each item |
| One subject with its own content and acts | `TermPane` | cards inside cards |
| The facts of one record | `TermDescriptionList` | `TermTable` |
| The same facts of several records | `TermTable`; `TermDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `TermCounter` | a text that jumps |
| A headline figure | `TermStat` | large text in a `TermPane` |
| Commands on one thing | `TermMenu` from its button; `showTermActionSheet` on a phone | `TermSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `TermDialog` | `TermSheet`, `showTermToast` |
| A short task or form that leaves the page in place | `TermSheet` | `TermDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `TermSideSheet`: it is for a short look at an item |
| A short look at an item, over the page | `TermSideSheet` | `TermDialog` |
| A few words or one small control beside what they explain | `TermPopover` | `TermDialog` |
| The name of an icon | `TermTooltip` | `TermPopover` |
| "Saved", "Deleted" with an Undo | `showTermToast` | `TermDialog`; `TermBanner` |
| An answer where the act was made (Copy to Copied) | `TermSwap` in the button | `showTermToast` |
| Something that stays true for now (offline, unpaid) | `TermBanner` | `showTermToast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showTermToast`, `TermDialog` |
| Rows that come and go while the list is open | `TermAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `TermFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `TermArrivingText` | a new text at every piece |
| A list with nothing in it yet | `TermEmptyState`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `TermEmptyState` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `TermEmptyState` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `TermStatusView` with an error: nothing is broken |
| A list that is loading | `TermSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `TermSpinner` on an empty page |
| A region that is loading or has failed | `TermStatusView`, or `TermSkeleton` in the shape of what comes | `TermSpinner` alone |
| How far a task has come | `TermProgressBar` | `TermMeter` |
| How each of several pieces of work stands (a step, an upload) | `TermWorkMark` in its row or its `TermTimeline` | a `TermSpinner` in every row |
| How much of a limit is used | `TermMeter`, `TermGauge` | `TermProgressBar` |
| Values over time | `TermLineChart`; `TermAreaChart` for a running total | `TermBarChart` with 30 bars |
| Amounts side by side | `TermBarChart` | pie or donut chart |
| A trend inside a row or a tile | `TermSparkline` | `TermLineChart` |
| A section of a page | `TermPane` with its `title:` | a heading above plain text |
| Rows | `TermPane.list` with `TermListTile` | `TermPane` with a `Column` of texts |
| Thousands of rows, or cells that people select, copy and type in as in a spreadsheet | `TermDataGrid` | `TermDataTable` with a field in every cell |
| How full something is | `TermMeter`, with its number as `reading:` | `TermGauge` |
| Values of a week | `TermBarChart`; `TermSparkline` in one line | `TermLineChart` for five numbers |
| A question before something is deleted | `showTermConfirmDialog`: a yes or no question | `TermDialog` with buttons of your own |
| Fields of a form | `TermTextField`, one below the other; `TermFieldset` around others | `TermTextField` in several columns |
| What is going on, and the shortcuts | `TermStatusLine` | a line of small text below the title |
| All actions, for the keyboard | `TermCommandPalette` | a page of buttons |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Terminal's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `RawButton` is a press area that draws nothing: it works
with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `TermPane` draws the frame,
with a double line for the keyboard focus. Nothing in Terminal moves between two states.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `TermApp`. The parts' own words and the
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
extend `DefaultTermLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `TermApp`:

```dart
import 'package:flutter/foundation.dart' show SynchronousFuture;

class AppTexts extends DefaultTermLocalizations {
  AppTexts(super.locale) : super.forLocale();

  @override
  String get noCommandLabel => 'unknown command';
}

class AppTextsDelegate extends LocalizationsDelegate<TermLocalizations> {
  const AppTextsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<TermLocalizations> load(Locale locale) =>
      SynchronousFuture(AppTexts(locale));

  @override
  bool shouldReload(AppTextsDelegate old) => false;
}
```

## What makes a screen Terminal

Each rule has a way to check it.

1. **Everything is on the grid.** Widths are `grid.cols(…)`, heights `grid.lines(…)`, from `context.termGrid`. *Check: no
   number of pixels in a `SizedBox`, a `Padding` or a `Row`.*
2. **One text size.** Bold and grey say what matters: `theme.textStyle`, `theme.boldStyle`,
   `theme.dimStyle`; `theme.displayStyle` for one large number at most. *Check: no `TextStyle(`, no `fontSize:`.*
3. **Lower case.** Titles, buttons and messages are short and in lower case; capitals are for the `mode:` of
   `TermStatusLine`. *Check: read the buttons; none begins with a capital.*
4. **Every action has a shortcut.** `shortcut:` on a `TermButton` and the `keys:` of `TermStatusLine` only show it,
   both written in the same way (`^S` for Ctrl and S); a `CallbackShortcuts` around the page makes it work,
   as above. Use a letter alone only where nothing is typed; on a page with a field add Ctrl. *Check: do the page's main
   action without the mouse.*
5. **One filled button.** `TermButton.filled` is the main action of the page; all others are a `TermButton`.
   *Check: at most one can be seen; an open dialog counts as a page.*
6. **Never by colour alone.** A state has a character too: `✓`, `✗`, `!`, `i`. A `TermTone` on `TermTag`, `TermBanner` and
   `showTermToast` adds it. *Check: the page can be understood without its colours.*
7. **No frame in a frame.** Put no `TermPane` into a `TermPane`. *Check: look inside each `TermPane`.*
8. **Nothing slides.** What opens or closes does so in place. *Check: no `AnimatedContainer`, no slide of your own, no
   floating button, no carousel.*
9. **A limited width.** `maxCols: 132` on `TermScreen` for a page of several panes, `maxCols: TermScreen.formCols` for
   a form, settings or one list. *Check at 1440 and 2560: no line of text is as wide as the window.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:terminal_ui/terminal_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No round corners, no shadows, no icons with curves, no pictures as decoration.
- No falling green characters, no typing animation for text people wait for, no effects of an old screen unless asked for.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of terminal_ui it looks like one of them.
- [ ] The nine rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
