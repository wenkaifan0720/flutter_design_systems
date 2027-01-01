---
name: we-design-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the we_design_ui package, the WeUI design system: which part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on we_design_ui or imports package:we_design_ui/we_design_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with we_design_ui

WeUI is white rows from edge to edge on pale grey, one green button in the middle of the page, half-screen dialogs, wheels
and a dark square that says something went well. Nothing has a shadow; quiet is the point.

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
flutter pub add we_design_ui
```

```dart
import 'package:we_design_ui/we_design_ui.dart';

void main() => runApp(
  WeApp(
    title: 'Table',
    debugShowCheckedModeBanner: false,
    theme: WeThemeData.light(),
    darkTheme: WeThemeData.dark(),
    home: const TablePage(),
  ),
);
```

`WeApp` is the whole app: light and dark after the device, page motion, toasts, the words of every part. Put no other app
widget around it. A brand's colour takes the green's place: `WeThemeData.light(accent: …)` and the same for
`WeThemeData.dark`.

Icons are `WeIcon(WeIcons.search)`.

## A page

```dart
class TablePage extends StatefulWidget {
  const TablePage({super.key});

  @override
  State<TablePage> createState() => _TablePageState();
}

class _TablePageState extends State<TablePage> {
  String day = 'Friday';
  String place = 'By the window';
  bool chair = false;
  bool quiet = true;

  Future<void> _ask(
    String question,
    List<String> answers,
    ValueChanged<String> onAnswer,
  ) => showWeActionSheet(
    context: context,
    title: Text(question),
    actions: [
      for (final answer in answers)
        WeSheetAction(
          answer,
          onPressed: () => setState(() => onAnswer(answer)),
        ),
    ],
  );

  Future<void> _book() async {
    final sure = await showWeDialog<bool>(
      context: context,
      builder: (context) => WeDialog(
        title: Text('Book for $day?'),
        content: const Text('Until noon you can still change it.'),
        actions: [
          WeButton.text(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not yet'),
          ),
          WeButton.text(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Book'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    showWeToast(
      context,
      const Text('Booked'),
      icon: const WeIcon(WeIcons.doneFilled),
    );
  }

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      const WeSliverAppBar(title: 'Book a table', maxWidth: 760),
      WeSliverPage(
        maxWidth: 760,
        sliver: SliverList.list(
          children: [
            WeListGroup(
              header: const Text('Your table'),
              children: [
                WeListTile(
                  title: const Text('Day'),
                  trailing: Text(day),
                  showChevron: true,
                  onTap: () => _ask('Which day?', [
                    'Friday',
                    'Saturday',
                    'Sunday',
                  ], (next) => day = next),
                ),
                WeListTile(
                  title: const Text('Place'),
                  trailing: Text(place),
                  showChevron: true,
                  onTap: () => _ask('Where would you like to sit?', [
                    'By the window',
                    'In the garden',
                    'At the bar',
                  ], (next) => place = next),
                ),
                WeListTile.toggle(
                  title: const Text('A quiet corner'),
                  value: quiet,
                  onChanged: (next) => setState(() => quiet = next),
                ),
                WeListTile.toggle(
                  title: const Text('A chair for a child'),
                  value: chair,
                  onChanged: (next) => setState(() => chair = next),
                ),
              ],
            ),
            const SizedBox(height: 16),
            WeListGroup(
              header: const Text('Been before'),
              children: const [
                WeListTile(
                  title: Text('Two, in the garden'),
                  subtitle: Text('A Sunday in May'),
                ),
                WeListTile(
                  title: Text('Four, by the window'),
                  subtitle: Text('New year’s eve'),
                ),
              ],
            ),
            const SizedBox(height: 48),
            Center(
              child: WeButton.primary(
                onPressed: _book,
                child: const Text('Book'),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
```

- A page that scrolls is a `CustomScrollView`: `WeSliverAppBar`, then `WeSliverPage`, which has no margin on a phone, so
  groups go from edge to edge. Words and controls that stand on the page itself get a `Padding` of 16. For hundreds of rows
  use `WeSliverListGroup`.
- `WeSliverAppBar` and `WeSliverPage` hold a page to 1200 by themselves; the page above is a form, so both have
  `maxWidth: 760`.
- The act is `WeButton.primary` in the middle, 48 under the last group and as wide as it is by itself. It is not at the end
  of the bar and not pinned to the foot.
- Two to five main places: `WeScaffold.branches` with a page for each. It is a bar on a phone and stands at the side from 640.
- On a computer the parts are lower with `device: WeDevice.adaptive(context)` on `WeApp`: rows and fields 44 high, text of 15. A phone and a tablet
  keep the larger ones. Without it a computer gets them too.
- Another page: `Navigator.of(context).push(WePageRoute<void>(builder: (context) => const TablePage()))`. The bar shows its
  way back by itself.
- A form is checked when it is sent: `WeTextField` takes a `validator:`, the fields stand in Flutter's `Form` with a
  `GlobalKey<FormState>` as its key, and the button calls `form.currentState!.validate()`. What is wrong then stands at
  its field.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `WeSegmentedButton` | `WeTabBar`: each tab is a section of its own |
| Two or more sections of one page | `WeTabBar` | `WeSegmentedButton` |
| The app's 2 to 5 main places | `WeScaffold` | `WeTabBar`, or a `WeNavigationBar` and a `WeNavigationRail` joined by hand |
| One of a few options in a form, each worth reading | `WeRadioGroup` | `WeSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `WeSelect` | `WeMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `WeCombobox` | `WeSelect`: too long to scan |
| Several options of a list | `WeCheckboxGroup`, or `WeTagInput` when there are many | a column of `WeSwitch` |
| A setting that takes effect at once | `WeSwitch` | `WeCheckbox` |
| A yes or no that is sent with a form | `WeCheckbox` | `WeSwitch` |
| A condition that narrows a list, on or off | `WeChip` | `WeTabBar`, `WeButton` |
| Items of one kind, one under the other | `WeListTile` in a `WeListGroup` | a `WeCard` for each item |
| One subject with its own content and acts | `WeCard` | cards inside cards |
| The facts of one record | `WeDescriptionList` | `WeTable` |
| The same facts of several records | `WeTable`; `WeDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `WeCounter` | a text that jumps |
| A headline figure | `WeStat` | large text in a `WeCard` |
| Commands on one thing | `WeMenu` from its button; `showWeActionSheet` on a phone | `WeSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `showWeDialog` | `showWeBottomSheet`, `showWeToast` |
| A short task or form that leaves the page in place | `showWeBottomSheet` | `showWeDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showWeSideSheet`: it is for a short look at an item |
| A short look at an item, over the page | `showWeSideSheet` | `showWeDialog` |
| A few words or one small control beside what they explain | `WePopover` | `showWeDialog` |
| The name of an icon | `WeTooltip` | `WePopover` |
| "Saved", "Deleted" with an Undo | `showWeToast` | `showWeDialog`; `WeBanner` |
| An answer where the act was made (Copy to Copied) | `WeSwap` in the button | `showWeToast` |
| Something that stays true for now (offline, unpaid) | `WeBanner` | `showWeToast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showWeToast`, `showWeDialog` |
| Rows that come and go while the list is open | `WeAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `WeFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `WeArrivingText` | a new text at every piece |
| A list with nothing in it yet | `WeStatusView`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `WeStatusView` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `WeStatusView` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `WeStatusView` with an error: nothing is broken |
| A list that is loading | `WeSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `WeSpinner` on an empty page |
| A region that is loading or has failed | `WeStatusView`, or `WeSkeleton` in the shape of what comes | `WeSpinner` alone |
| How far a task has come | `WeProgressBar` | `WeMeter` |
| How each of several pieces of work stands (a step, an upload) | `WeTaskMark` in its row or its `WeTimeline` | a `WeSpinner` in every row |
| How much of a limit is used | `WeMeter`, `WeGauge` | `WeProgressBar` |
| Values over time | `WeLineChart`; `WeAreaChart` for a running total | `WeBarChart` with 30 bars |
| Amounts side by side | `WeBarChart` | `WeDonutChart` |
| Shares of a whole, up to 6 | `WeDonutChart` | more shares than that: `WeBarChart` shows them |
| A trend inside a row or a tile | `WeSparkline` | `WeLineChart` |
| A row that opens something | `WeListTile` with its answer as `trailing:` and `showChevron: true` | a button at the end of the row |
| One of a few things to do with one thing | `showWeActionSheet`: from the foot of a phone, a menu in a wide window | `WeMenu` on a phone |
| One of many values that lie in a row (a year, a size) | `WeWheelPicker` in `showWeBottomSheet` | a `WeSelect` with forty items |
| It went well | `showWeToast` with an `icon:` and one or two words | `WeBanner` |
| It went wrong | the `errorText:` of the `WeTextField`, or a `WeDialog` | `showWeToast` |
| A question with two answers | `WeDialog` with two `WeButton.text`, the answer that goes on at the end | `WeButton.primary` in a dialog |
| The end of a longer task | `WeStatusView`: a large sign, a line, one button | `WeDialog` |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like WeUI's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `RawButton` is a press area that draws nothing: it works
with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `WeSurface` draws the box
that a `WeFace` describes, with its focus ring. It takes a new one at once, as WeUI's components do.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `WeApp`. The parts' own words and the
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
extend `DefaultRawWidgetsLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `WeApp`:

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

## What makes a screen WeUI

Each rule has a way to check it.

1. **One green button.** `WeButton.primary` is what the page is for: one, in the middle, as wide as it is by itself on a
   phone too. Every other is a grey `WeButton`; the least is `WeButton.text`. *Check: count them; and none runs from side to
   side.*
2. **Green is for that button, the open place and what is on.** Words to press take `theme.colors.link`, a blue-grey, as
   `WeLink` does. *Check: no green words in a sentence.*
3. **Rows from edge to edge.** On a phone a `WeListGroup` has no margin and no round corners; in a wide window it draws
   itself as a block. *Check at 402: no margin of yours round a group, and no `inset:` set by hand.*
4. **Lines start with the words.** The line between two rows begins where their words begin and ends at the edge; the parts
   draw it. *Check: no `Border`, no `WeDivider` between rows.*
5. **No shadow, no large corners.** White lies on grey and that is all. *Check: no `BoxShadow`.*
6. **A row is one line.** What it is at the start in black, its answer at the end in grey, then the arrow; a `subtitle:`
   only where the name isn't enough. *Check: no `WeListTile` with three lines of words.*
7. **A toast says well done.** It is a dark square with a sign and one or two words, and it goes by itself. *Check: no
   sentence and no fault in one.*
8. **Text styles by role.** `theme.textTheme.body` for rows and reading, `theme.textTheme.secondary` for a note,
   `theme.textTheme.figure` for the one large number. Quieter words take `theme.colors.inkMuted`. *Check: no `TextStyle(`.*
9. **Its own distances.** 16 at a phone's sides, 16 between groups, 48 over the page's button. *Check: no other number in a
   `SizedBox` or a `Padding`.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:we_design_ui/we_design_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No large name on every page: `largeTitle:` of `WeSliverAppBar` is for the first page of a place.
- No gradient, no glass, no picture behind rows.
- No name, sign or picture of the company: this is a look after its open system.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of we_design_ui it looks like one of them.
- [ ] The nine rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
