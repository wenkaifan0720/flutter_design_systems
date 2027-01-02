---
name: mac-os-9-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the mac_os_9_ui package, the Mac OS 9 design system: which component to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on mac_os_9_ui or imports package:mac_os_9_ui/mac_os_9_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with mac_os_9_ui

Mac OS 9 makes an app look like a computer of the late 1990s: grey windows with striped title bars, rounded buttons that turn
dark when they are pressed, letters made of pixels, and one light violet on what is chosen. Everything is drawn on whole
pixels, and nothing slides or fades.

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
flutter pub add mac_os_9_ui
```

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

void main() => runApp(
  const MacOs9App(
    title: 'Tapes',
    debugShowCheckedModeBanner: false,
    home: TapesPage(),
  ),
);
```

`MacOs9App` is the whole app: light and dark mode after the device, toasts, scroll bars and the texts of all components. Put no
other app widget around it. Another accent is a light colour of the brand:
`MacOs9ThemeData(colors: MacOs9Colors.light(accent: MacOs9Accent.from(…)))` as `theme:`, and the same with
`MacOs9Colors.dark` as `darkTheme:`.

Icons are `MacOs9Icon(MacOs9Icons.add)`. One it lacks is drawn as rows of letters, `MacOs9Icon(MacOs9IconData([…]))`.

## A page

```dart
class TapesPage extends StatefulWidget {
  const TapesPage({super.key});

  @override
  State<TapesPage> createState() => _TapesPageState();
}

class _TapesPageState extends State<TapesPage> {
  static const loans = [
    ('Night train', 'Ines, since 3 March', 'Due today'),
    ('Harbour songs', 'Tom, since 1 March', 'Due Friday'),
    ('Field recordings 2', 'Mara, since 28 February', 'Due 14 March'),
  ];

  final back = <String>{};

  Future<void> _takeBack(String tape) async {
    final sure = await showMacOs9Dialog<bool>(
      context: context,
      isAlert: true,
      builder: (context) => MacOs9Alert(
        message: Text('Is “$tape” back on its shelf?'),
        detail: const Text('Its reader gets a note.'),
        actions: [
          MacOs9Button(
            isCancel: true,
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          MacOs9Button(
            isDefault: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('It is back'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => back.add(tape));
    showMacOs9Toast(context, Text('“$tape” is back on its shelf'));
  }

  @override
  Widget build(BuildContext context) {
    final grid = MacOs9Grid.of(context);
    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MacOs9SectionHeader(
          title: const Text('On loan'),
          trailing: Text('${loans.length - back.length} tapes'),
        ),
        MacOs9List(
          semanticLabel: 'Tapes on loan',
          children: [
            for (final (tape, who, due) in loans)
              MacOs9ListTile(
                title: Text(tape),
                description: Text(who),
                trailing: Text(back.contains(tape) ? 'Back' : due),
                onPressed: back.contains(tape) ? null : () => _takeBack(tape),
              ),
          ],
        ),
      ],
    );
    const shelves = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MacOs9SectionHeader(
          title: Text('Shelves'),
          trailing: Text('371 of 412 tapes'),
        ),
        MacOs9ProgressBar(
          semanticLabel: 'Tapes on their shelves',
          value: 371 / 412,
        ),
      ],
    );
    return MacOs9Scaffold(
      appBar: MacOs9AppBar(
        title: const Text('Loans'),
        actions: [
          MacOs9IconButton(
            icon: const MacOs9Icon(MacOs9Icons.add),
            semanticLabel: 'Lend a tape',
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
                  const Expanded(child: shelves),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: grid.size(18),
                children: [list, shelves],
              ),
      ),
    );
  }
}
```

- A page is a `MacOs9Scaffold` with its title and its acts in a `MacOs9AppBar`. There is no floating button.
- Two to five main places: `MacOs9Scaffold.branches` with a page for each. They are tabs at the bottom of a phone, a column of
  icons from 600 wide, and have their names from 1000.
- A tool for a desktop may have windows instead: a `MacOs9MenuBar` across the top and under it a `Stack` with a
  `MacOs9Window` in a `Positioned.fromRect` for each. The app keeps the `place:` of a window and changes it in
  `onPlaceChanged:`. `isActive: false` marks the ones behind.
- On a computer a button is 20 high, on a phone and a tablet 40, with larger letters. That comes by itself. Set
  `device: MacOs9Device.mobile` on `MacOs9App` only for a till or a screen on a wall.
- Sizes of your own are in Mac OS 9's pixels: `MacOs9Grid.of(context).size(12)`.
- Another page: `Navigator.of(context).push(MacOs9PageRoute<void>(builder: (context) => const TapesPage()))`. The back
  button comes by itself.
- A form is a `MacOs9Defaults` around the fields and the buttons: Return then presses the `MacOs9Button`
  with `isDefault: true`, Escape the one with `isCancel: true`. Check the values when it is sent, and give each `MacOs9TextField` its `errorText:`.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `MacOs9SegmentedControl` | `MacOs9Tabs`: each tab is a section of its own |
| Two or more sections of one page | `MacOs9Tabs` | `MacOs9SegmentedControl` |
| The app's 2 to 5 main places | `MacOs9Scaffold.branches` | `MacOs9Tabs`, or a `MacOs9NavigationBar` and a `MacOs9NavigationDrawer` joined by hand |
| One of a few options in a form, each worth reading | `MacOs9RadioGroup` | `MacOs9Select`: it hides them |
| One of about 5 to 15 fixed options in a form | `MacOs9Select` | `MacOs9Menu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `MacOs9Combobox` | `MacOs9Select`: too long to scan |
| Several options of a list | `MacOs9CheckboxGroup`, or `MacOs9TagInput` when there are many | a column of `MacOs9Switch` |
| A setting that takes effect at once | `MacOs9Switch` | `MacOs9Checkbox` |
| A yes or no that is sent with a form | `MacOs9Checkbox` | `MacOs9Switch` |
| A condition that narrows a list, on or off | `MacOs9Chip` | `MacOs9Tabs`, `MacOs9Button` |
| Conditions that people put together, each a field, a comparison and a value | `MacOs9FilterEditor` | a `showMacOs9Dialog` with a field for every fact |
| Items of one kind, one under the other | `MacOs9ListTile` in a `MacOs9List` | a `MacOs9Card` for each item |
| One subject with its own content and acts | `MacOs9Card` | cards inside cards |
| The facts of one record | `MacOs9DescriptionList` | `MacOs9Table` |
| The same facts of several records | `MacOs9Table`, also to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `MacOs9Counter` | a text that jumps |
| A headline figure | `MacOs9Stat` | large text in a `MacOs9Card` |
| Commands on one thing | `MacOs9Menu` from its button; `showMacOs9ActionSheet` on a phone | `MacOs9Select`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `showMacOs9Dialog` | `showMacOs9BottomSheet`, `showMacOs9Toast` |
| A short task or form that leaves the page in place | `showMacOs9BottomSheet` | `showMacOs9Dialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showMacOs9SideSheet`: it is for a short look at an item |
| A short look at an item, over the page | `showMacOs9SideSheet` | `showMacOs9Dialog` |
| A few words or one small control beside what they explain | `MacOs9Popover` | `showMacOs9Dialog` |
| The name of an icon | `MacOs9Tooltip` | `MacOs9Popover` |
| "Saved", "Deleted" with an Undo | `showMacOs9Toast` | `showMacOs9Dialog`; `MacOs9Banner` |
| An answer where the act was made (Copy to Copied) | `MacOs9Swap` in the button | `showMacOs9Toast` |
| Something that stays true for now (offline, unpaid) | `MacOs9Banner` | `showMacOs9Toast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showMacOs9Toast`, `showMacOs9Dialog` |
| Rows that come and go while the list is open | `MacOs9AnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `MacOs9FollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `MacOs9ArrivingText` | a new text at every piece |
| A list with nothing in it yet | `MacOs9StatusView`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `MacOs9StatusView` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `MacOs9StatusView` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `MacOs9StatusView` with an error: nothing is broken |
| A list that is loading | `MacOs9Skeleton` in rows as high as the real ones, so that the page doesn't jump | a `MacOs9CircularProgressIndicator` on an empty page |
| A region that is loading or has failed | `MacOs9StatusView`, or `MacOs9Skeleton` in the shape of what comes | `MacOs9CircularProgressIndicator` alone |
| How far a task has come | `MacOs9ProgressBar` | `MacOs9Meter` |
| How each of several pieces of work stands (a step, an upload) | `MacOs9WorkMark` in its row or its `MacOs9Timeline` | a `MacOs9CircularProgressIndicator` in every row |
| How much of a limit is used | `MacOs9Meter`, `MacOs9Gauge` | `MacOs9ProgressBar` |
| Values over time | `MacOs9LineChart`; `MacOs9AreaChart` for a running total | `MacOs9BarChart` with 30 bars |
| Amounts side by side | `MacOs9BarChart` | `MacOs9PieChart` |
| Shares of a whole, up to 6 | `MacOs9PieChart` | more shares than that: `MacOs9BarChart` shows them |
| A trend inside a row or a tile | `MacOs9Sparkline` | `MacOs9LineChart` |
| A section of a page | a `MacOs9SectionHeader` over a `MacOs9List`, or a `MacOs9GroupBox` around controls | a `MacOs9Card` around every section |
| Rows people read or press | `MacOs9ListTile` in a `MacOs9List` | rows on the grey |
| Records with the same facts | `MacOs9Table` with a `MacOs9TableColumn` for each fact; on a phone a `MacOs9List` | a `MacOs9Card` for each record |
| Folders, and what is in them | `MacOs9Tree` with a `MacOs9TreeController` | – |
| A page of settings | a `MacOs9GroupBox` for each subject, with `MacOs9Checkbox`, `MacOs9Select` and `MacOs9Field` in it | a window for each setting |
| A control without a label of its own | `MacOs9Field` around it, in a form with the same `labelWidth:` on all | a `Text` beside it |
| All commands of an app on a desktop | `MacOs9MenuBar` | `MacOs9Toolbar` with twenty tools |
| A command on a row | `MacOs9ContextMenu` around the list, and the same command in a menu | buttons on every row |
| A question that must be answered | `showMacOs9Dialog` with a `MacOs9Alert` | `showMacOs9BottomSheet` |
| What a control means, for who wants to know | `MacOs9HelpButton` | a sentence under every control |
| A tool that is on or off | `MacOs9BevelButton` with `isSelected:` | `MacOs9Switch` |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Mac OS 9's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `MacOs9Paint` draws in whole pixels behind its child,
and `RawButton` makes any widget a button for a mouse, a finger, the keyboard and a screen reader.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** Lists and tables fill their window from edge to edge; a form in one is at most 560 wide and begins at the start side.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `MacOs9App`. The parts' own words and the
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
extend `DefaultRawWidgetsLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `MacOs9App`:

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

## What makes a screen Mac OS 9

Each rule has a way to check it.

1. **Grey holds, white is read.** Buttons and labels are on the grey of a page or a window; rows, tables and fields bring a
   light panel of their own. *Check: no `MacOs9Button` lies on a list, and no list is put in a `MacOs9Card`.*
2. **One button with a ring.** `isDefault: true` on `MacOs9Button` is what Return presses, one in a page or dialog. It stands at
   the end of its row, Cancel before it. *Check: at most one ring can be seen; an open dialog counts as a page of its own.*
3. **A group has a name.** Controls that belong together are in a `MacOs9GroupBox` with a `label:`. *Check: no group box
   without a label, and none in another.*
4. **Buttons say what they do.** A verb, and three dots where a dialog asks for more: “Save”, “Print…”. *Check: read each
   button alone; no “OK” under a question.*
5. **The accent is for what is chosen.** A row, a slider, a bar that fills. *Check: no title, label or surface has it as
   decoration.*
6. **Whole pixels.** Each size and space goes through `MacOs9Grid.of(context).size`. *Check: no other number in a `SizedBox`, a
   `Padding` or the `spacing:` of a `Row` or `Column`, and no `Transform` that turns or scales.*
7. **Flat.** Components draw their own edges of light and dark lines. *Check: no `BoxShadow`, `BorderRadius`, `Gradient` or
   `Opacity` in the app.*
8. **Nothing slides.** What opens is there at once. *Check: no `AnimatedContainer`, `SlideTransition` or `AnimatedOpacity`.*
9. **Text styles by role.** `theme.textTheme.body` for labels and buttons, `theme.textTheme.list` to read,
   `theme.textTheme.caption` in `theme.colors.secondaryText` for what explains, `theme.textTheme.heading` for a title.
   *Check: no `TextStyle(`, and no `fontSize`.*
10. **Even spaces.** 12 round a page and between buttons, 8 between a control and the next, 18 between sections.
    *Check: no other number in `size(`.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:mac_os_9_ui/mac_os_9_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No card grids, no large pictures behind text, no round avatars.
- No jokes about old computers in the texts: no fake errors, no “loading…” that isn't true.
- No name, sign or picture of a company whose computers looked like this.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of mac_os_9_ui it looks like one of them.
- [ ] The ten rules above, each with its check.
- [ ] On a desktop: open each menu with the mouse held down, and press Return and Escape in each dialog.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
