---
name: windows-95-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the windows_95_ui package, the Windows 95 design system: which component to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on windows_95_ui or imports package:windows_95_ui/windows_95_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with windows_95_ui

Windows 95 makes an app look like a computer of the middle 1990s: grey windows with a dark blue title bar, buttons that stand
out by one pixel of light and one of shadow, white lists and fields that lie deeper, and letters made of pixels. Everything
is drawn on whole pixels, and only menus move: they slide open.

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
flutter pub add windows_95_ui
```

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

void main() => runApp(
  const Win95App(
    title: 'Repairs',
    debugShowCheckedModeBanner: false,
    home: RepairsPage(),
  ),
);
```

`Win95App` is the whole app: light and dark mode after the device, toasts, scroll bars and the texts of all components. Put no
other app widget around it. Another accent is a dark colour of the brand:
`Win95ThemeData(colors: const Win95Colors.light().withAccent(…))` as `theme:`, and the same with `Win95Colors.dark` as
`darkTheme:`.

Icons are `Win95Icon(Win95Icons.add)`, in one colour beside words. `Win95Picture(Win95Pictures.folder)` has several colours and is
32 pixels wide, for a message box or an empty page. One that is missing is drawn as rows of letters:
`Win95Icon(Win95IconData([…]))`.

## A page

```dart
class RepairsPage extends StatefulWidget {
  const RepairsPage({super.key});

  @override
  State<RepairsPage> createState() => _RepairsPageState();
}

class _RepairsPageState extends State<RepairsPage> {
  static const bikes = [
    ('Blue touring bike', 'Ines, new chain', 'Due today'),
    ('Cargo bike', 'Tom, rear brake', 'Due Friday'),
    ('Child’s bike', 'Mara, flat tyre', 'Due 14 March'),
  ];

  final pickedUp = <String>{};

  Future<void> _handOver(String bike) async {
    final sure = await showWin95Dialog<bool>(
      context: context,
      isAlert: true,
      builder: (context) => Win95MessageBox(
        title: const Text('Hand Over'),
        message: Text('Has the owner picked up “$bike”?'),
        actions: [
          Win95Button(
            isDefault: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: const Win95AccessText('&Yes'),
          ),
          Win95Button(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Win95AccessText('&No'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => pickedUp.add(bike));
    showWin95Toast(context, Text('“$bike” is with its owner'));
  }

  @override
  Widget build(BuildContext context) {
    final grid = Win95Grid.of(context);
    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Win95SectionHeader(
          title: const Text('In repair'),
          trailing: Text('${bikes.length - pickedUp.length} bikes'),
        ),
        Win95List(
          semanticLabel: 'Bikes in repair',
          children: [
            for (final (bike, work, due) in bikes)
              Win95ListTile(
                title: Text(bike),
                description: Text(work),
                trailing: Text(pickedUp.contains(bike) ? 'Picked up' : due),
                onPressed: pickedUp.contains(bike)
                    ? null
                    : () => _handOver(bike),
              ),
          ],
        ),
      ],
    );
    const week = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Win95SectionHeader(
          title: Text('This week'),
          trailing: Text('26 of 40 hours'),
        ),
        Win95ProgressBar(
          semanticLabel: 'Hours of this week that are taken',
          value: 26 / 40,
        ),
      ],
    );
    return Win95Scaffold(
      appBar: Win95AppBar(
        title: const Text('Repairs'),
        actions: [
          Win95IconButton(
            icon: const Win95Icon(Win95Icons.add),
            semanticLabel: 'Take in a bike',
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(grid.size(12)),
        child: MediaQuery.sizeOf(context).width >= 1024
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: grid.size(12),
                children: [
                  Expanded(flex: 2, child: list),
                  const Expanded(child: week),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: grid.size(16),
                children: [list, week],
              ),
      ),
    );
  }
}
```

- A page is a `Win95Scaffold` with its title and its acts in a `Win95AppBar`. There is no floating button.
- Two to five main places: `Win95Scaffold.branches` with a page for each. They are tabs at the bottom of a phone, a column of
  buttons from 600 wide, and a list with their names from 1000.
- A tool for a desktop may have windows instead: a `Stack` on `theme.colors.desktop` with a `Win95Window` in a
  `Positioned.fromRect` for each. A window has its own `menuBar:`, `toolbar:` and `statusBar:`. The app keeps the `place:` of a
  `Win95Window` and changes it in `onPlaceChanged:`. `isActive: false` marks the ones behind.
- On a computer a button is 23 high, on a phone and a tablet 40, with larger letters. That comes by itself. Set
  `device: Win95Device.mobile` on `Win95App` only for a till or a screen on a wall.
- Sizes of your own are in Windows 95's pixels: `Win95Grid.of(context).size(12)`.
- Another page: `Navigator.of(context).push(Win95PageRoute<void>(builder: (context) => const RepairsPage()))`. The back button
  comes by itself.
- A form is a `Win95Dialog` on a desktop and a page of its own on a phone. Return presses the `Win95Button` with
  `isDefault: true`, Escape closes the dialog. Check the values when it is sent, and give each `Win95TextField` its `errorText:`.
- The letter after an `&` in a `Win95AccessText`, in a field's label and in a menu is underlined, and Alt with it presses the button
  or goes to the field.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `Win95SegmentedControl` | `Win95Tabs`: each tab is a section of its own |
| Two or more sections of one page | `Win95Tabs` | `Win95SegmentedControl` |
| The app's 2 to 5 main places | `Win95Scaffold.branches` | `Win95Tabs`, or a `Win95NavigationBar` and a `Win95NavigationDrawer` joined by hand |
| One of a few options in a form, each worth reading | `Win95RadioGroup` | `Win95Select`: it hides them |
| One of about 5 to 15 fixed options in a form | `Win95Select` | `Win95Menu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `Win95Combobox` | `Win95Select`: too long to scan |
| Several options of a list | `Win95CheckboxGroup`, or `Win95TagInput` when there are many | a column of `Win95Switch` |
| A setting that takes effect at once | `Win95Switch` | `Win95Checkbox` |
| A yes or no that is sent with a form | `Win95Checkbox` | `Win95Switch` |
| A condition that narrows a list, on or off | `Win95Chip` | `Win95Tabs`, `Win95Button` |
| Conditions that people put together, each a field, a comparison and a value | `Win95FilterEditor` | a `showWin95Dialog` with a field for every fact |
| Items of one kind, one under the other | `Win95ListTile` in a `Win95List` | a `Win95Card` for each item |
| One subject with its own content and acts | `Win95Card` | cards inside cards |
| The facts of one record | `Win95DescriptionList` | `Win95Table` |
| The same facts of several records | `Win95Table`, also to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `Win95Counter` | a text that jumps |
| A headline figure | `Win95Stat` | large text in a `Win95Card` |
| Commands on one thing | `Win95Menu` from its button; `showWin95ActionSheet` on a phone | `Win95Select`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `showWin95Dialog` | `showWin95BottomSheet`, `showWin95Toast` |
| A short task or form that leaves the page in place | `showWin95BottomSheet` | `showWin95Dialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showWin95SideSheet`: it is for a short look at an item |
| A short look at an item, over the page | `showWin95SideSheet` | `showWin95Dialog` |
| A few words or one small control beside what they explain | `Win95Popover` | `showWin95Dialog` |
| The name of an icon | `Win95Tooltip` | `Win95Popover` |
| "Saved", "Deleted" with an Undo | `showWin95Toast` | `showWin95Dialog`; `Win95Banner` |
| An answer where the act was made (Copy to Copied) | `Win95Swap` in the button | `showWin95Toast` |
| Something that stays true for now (offline, unpaid) | `Win95Banner` | `showWin95Toast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showWin95Toast`, `showWin95Dialog` |
| Rows that come and go while the list is open | `Win95AnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `Win95FollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `Win95ArrivingText` | a new text at every piece |
| A list with nothing in it yet | `Win95StatusView`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `Win95StatusView` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `Win95StatusView` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `Win95StatusView` with an error: nothing is broken |
| A list that is loading | `Win95Skeleton` in rows as high as the real ones, so that the page doesn't jump | a `Win95CircularProgressIndicator` on an empty page |
| A region that is loading or has failed | `Win95StatusView`, or `Win95Skeleton` in the shape of what comes | `Win95CircularProgressIndicator` alone |
| How far a task has come | `Win95ProgressBar` | `Win95Meter` |
| How each of several pieces of work stands (a step, an upload) | `Win95WorkMark` in its row or its `Win95Timeline` | a `Win95CircularProgressIndicator` in every row |
| How much of a limit is used | `Win95Meter`, `Win95Gauge` | `Win95ProgressBar` |
| Values over time | `Win95LineChart`; `Win95AreaChart` for a running total | `Win95BarChart` with 30 bars |
| Amounts side by side | `Win95BarChart` | `Win95PieChart` |
| Shares of a whole, up to 6 | `Win95PieChart` | more shares than that: `Win95BarChart` shows them |
| A trend inside a row or a tile | `Win95Sparkline` | `Win95LineChart` |
| A section of a page | a `Win95SectionHeader` over a `Win95List`, or a `Win95GroupBox` around controls | a `Win95Card` around every section |
| Rows people read or press | `Win95ListTile` in a `Win95List` | rows on the grey |
| Records with the same facts | `Win95Table` with a `Win95TableColumn` for each fact; on a phone a `Win95List` | a `Win95Card` for each record |
| Folders, and what is in them | `Win95Tree` with a `Win95TreeController` | – |
| A page of settings | a `Win95GroupBox` for each subject, with `Win95Checkbox`, `Win95Select` and `Win95Field` in it | a window for each setting |
| A control without a label of its own | `Win95Field` around it, in a form with the same `labelWidth:` on all | a `Text` beside it |
| All commands of a window on a desktop | `Win95MenuBar`, and the five that are used most in a `Win95Toolbar` | a `Win95Toolbar` with twenty tools |
| A command on a row | `Win95ContextMenu` around the list, and the same command in a menu | buttons on every row |
| A question that must be answered | `showWin95Dialog` with a `Win95MessageBox` | `showWin95BottomSheet` |
| How many, how far, who is signed in, in a window | a `Win95StatusPane` for each in a `Win95StatusBar` | a row of `Win95Tag` |
| A tool that is on or off | `Win95ToolButton` with `isSelected:` | `Win95Switch` |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Windows 95's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `Win95Paint` draws in whole pixels behind its child,
with the edges that the components have, and `RawButton` makes any widget a button for a mouse, a finger, the keyboard
and a screen reader. [references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows
one whole, and what each of these takes.

## On every screen

- **Width.** Lists and tables fill their window from edge to edge; a form in one is at most 480 wide and begins at the start side.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `Win95App`. The parts' own words and the
  direction of reading then follow the device; without it a reader of Arabic gets the page from left to right.
- **Days and numbers** are written by `RawWidgetsLocalizations.of(context)` in the reader's language:
  `formatMediumDate(…)` ("Nov 26, 2026"), `formatNarrowWeekday(…)` and `formatShortWeekday(…)` for the letters over a
  week, `relativeDayLabel(…)` ("Today") and `formatDecimal(…)`. A screen reader gets `formatFullDate(…)`, with the day of
  the week.
- **The hand.** A mouse shows it over a `Win95Link` alone, and an arrow over everything else. Where you make something to press with `RawButton`, set its `mouseCursor:` to `SystemMouseCursors.basic`.
- **The app's own colours** (a brand's, a project's, a person's) stay as they are given: not tinted, not darkened.

## A text in other words

The parts speak 30 languages. To say one of their texts in other words and keep all others in the reader's language,
extend `DefaultRawWidgetsLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `Win95App`:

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

## What makes a screen Windows 95

Each rule has a way to check it.

1. **Grey holds, white is read.** Buttons and labels are on the grey of a page or a window; rows, tables and fields are white
   and lie deeper. *Check: no `Win95Button` lies on a list, and no list is put in a `Win95Card`.*
2. **One button with a black frame.** `isDefault: true` on `Win95Button` is what Return presses, one in a window or dialog. It is the first
   of its row, and Cancel comes after it. *Check: at most one such frame can be seen; an open dialog counts as a window of its own.*
3. **A group has a name.** Controls that belong together are in a `Win95GroupBox` with a `label:`. *Check: no group box
   without a label, and none in another.*
4. **Buttons answer.** A question has Yes and No, a form OK and Cancel, everything else a verb, with three dots where a dialog
   asks for more: “Print…”. *Check: read the message and then each button; no “OK” under a question.*
5. **Alt reaches everything.** Every button, field and menu of a window has an `&` in its label, except OK and Cancel. *Check: no
   letter stands twice behind an `&` in one window.*
6. **Dark blue is the title bar and what is chosen.** *Check: no label, panel or icon has it as decoration.*
7. **Whole pixels.** Each size and space goes through `Win95Grid.of(context).size`. *Check: no other number in a `SizedBox`, a
   `Padding` or the `spacing:` of a `Row` or `Column`, and no `Transform` that turns or scales.*
8. **Edges, not shadows.** Components draw their own edges of light and dark lines. *Check: no `BoxShadow`, `BorderRadius`,
   `Gradient` or `Opacity` in the app, and no `AnimatedContainer` or `AnimatedOpacity`.*
9. **One size of letters.** `theme.textTheme.body` for nearly everything, `theme.textTheme.title`, which is bold, for a row with news,
   `theme.textTheme.caption` in `theme.colors.secondaryText` for what explains. *Check: no `TextStyle(`, and no `fontSize`.*
10. **Even spaces.** 12 round a page and between panes, 8 between a control and the next, 16 between sections. *Check: no other
    number in `size(`.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:windows_95_ui/windows_95_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No card grids, no large pictures behind text, no round avatars, no large titles.
- No jokes about old computers in the texts: no fake errors, no blue screens, no “loading…” that isn't true.
- No name, sign, sound or picture of the company whose system looked like this, also not on a Start button.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of windows_95_ui it looks like one of them.
- [ ] The ten rules above, each with its check.
- [ ] On a desktop: open each menu with the mouse held down, press each letter with Alt, and press Return and Escape in each
      dialog.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
