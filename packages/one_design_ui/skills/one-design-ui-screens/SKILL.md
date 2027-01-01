---
name: one-design-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the one_design_ui package, the One UI design system: which component to use for what, its exact names and parameters, how a page is made for a phone and a desktop, in light and dark mode, and a checklist to finish with. Use it whenever a Flutter app depends on one_design_ui or imports package:one_design_ui/one_design_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with one_design_ui

One UI is made for one hand: a page starts with its large title in an empty space at the top, so that what people press is in
reach of the thumb. It has white groups with large corners on pale grey, thick sliders, one blue, and buttons above the
bottom of a page.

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
flutter pub add one_design_ui
```

```dart
import 'package:one_design_ui/one_design_ui.dart';

void main() => runApp(
  OneApp(
    title: 'Rooms',
    debugShowCheckedModeBanner: false,
    home: const RoomPage(),
  ),
);
```

`OneApp` is the whole app: light and dark mode, page transitions, toasts and the texts of all components. Put no other app
widget around it; an app that has to keep its own puts `OneHost` in its `builder:`. For a brand's colour give it two
themes: `OneThemeData.light(colors: OneColors.from(…))` as `theme:` and the dark one as `darkTheme:`.

Icons are `OneIcon(OneIcons.bell)`.

## A page

```dart
class RoomPage extends StatefulWidget {
  const RoomPage({super.key});

  @override
  State<RoomPage> createState() => _RoomPageState();
}

class _RoomPageState extends State<RoomPage> {
  static const lamps = [
    ('Ceiling', 'Warm white', OneIcons.brightness),
    ('Reading lamp', 'Beside the sofa', OneIcons.sun),
    ('Shelf', 'Dims at ten', OneIcons.moon),
  ];

  final on = <String>{'Reading lamp', 'Shelf'};
  double light = .45;
  double warmth = .7;

  Future<void> _off() async {
    final sure = await showOneDialog<bool>(
      context: context,
      builder: (context) => OneDialog(
        title: const Text('Turn everything off?'),
        content: const Text('The heating stays as it is.'),
        actions: [
          OneButton.text(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          OneButton.text(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Turn off'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(on.clear);
    showOneToast(context, const Text('Everything is off'));
  }

  @override
  Widget build(BuildContext context) {
    final theme = OneTheme.of(context);
    final list = OneListGroup(
      header: const Text('Lamps'),
      children: [
        for (final (name, note, icon) in lamps)
          OneListTile(
            leading: OneIcon(icon),
            title: Text(name),
            subtitle: Text(note),
            trailing: OneSwitch(
              semanticLabel: name,
              value: on.contains(name),
              onChanged: (next) =>
                  setState(() => next ? on.add(name) : on.remove(name)),
            ),
          ),
      ],
    );
    final levels = OneCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text('Brightness', style: theme.textTheme.bodyStrong),
          OneSlider(
            semanticLabel: 'Brightness',
            value: light,
            onChanged: (next) => setState(() => light = next),
          ),
          Text('Warmth', style: theme.textTheme.bodyStrong),
          OneSlider(
            semanticLabel: 'Warmth',
            value: warmth,
            onChanged: (next) => setState(() => warmth = next),
          ),
        ],
      ),
    );
    return OneScreen(
      appBar: OneSliverAppBar(
        title: const Text('Living room'),
        subtitle: Text('${on.length} lamps on'),
      ),
      foot: OneFootButtons(
        children: [
          OneButton(
            onPressed: on.isEmpty ? null : _off,
            child: const Text('All off'),
          ),
          OneButton.primary(
            onPressed: () => setState(() => light = .2),
            child: const Text('Film evening'),
          ),
        ],
      ),
      slivers: [
        SliverToBoxAdapter(
          child: MediaQuery.sizeOf(context).width >= 1024
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 20,
                  children: [
                    Expanded(child: list),
                    Expanded(child: levels),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 20,
                  children: [list, levels],
                ),
        ),
      ],
    );
  }
}
```

- `OneScreen` scrolls by itself and keeps the bar, the content and the buttons at the bottom in one column, 1200 wide. For a
  form, settings or one list give it `maxWidth: OneScreen.forms`, which is 760. For hundreds of rows put a `OneSliverListGroup`
  among its `slivers:`.
- A page that scrolls has no fixed height: a `Row` in it needs `crossAxisAlignment: CrossAxisAlignment.start`.
- The main action is above the bottom of the page: `OneFootButtons` with one or two buttons as `foot:` of `OneScreen`. The
  bar at the top has only icon buttons.
- Two to five main pages: `OneScaffold.branches` with the first page of each, which keeps the pages opened in it. It is a bar
  at the bottom of a phone, a sidebar with icons from 760 wide, and one with labels from 1100; its `floatingAction:` is a
  `OneFloatingActionButton` beside the bar.
- On a computer the parts are lower with `device: OneDevice.adaptive(context)` on `OneApp`: rows of a list 44 high, buttons 32. A phone and a tablet
  keep the larger ones. Without it a computer gets them too.
- Another page: `Navigator.of(context).push(OnePageRoute<void>(builder: (context) => const RoomPage()))`. It starts with the
  small title, and the back button comes by itself.

Read [references/form.md](references/form.md) before you write a page whose answers are sent together.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `OneSegmentedButton` | `OneTabBar`: each tab is a section of its own |
| Two or more sections of one page | `OneTabBar` | `OneSegmentedButton` |
| The app's 2 to 5 main places | `OneScaffold` | `OneTabBar`, or a `OneNavigationBar` and a `OneNavigationRail` joined by hand |
| One of a few options in a form, each worth reading | `OneRadioGroup` | `OneSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `OneSelect` | `OneMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `OneCombobox` | `OneSelect`: too long to scan |
| Several options of a list | `OneCheckboxGroup`, or `OneTagInput` when there are many | a column of `OneSwitch` |
| A setting that takes effect at once | `OneSwitch` | `OneCheckbox` |
| A yes or no that is sent with a form | `OneCheckbox` | `OneSwitch` |
| A condition that narrows a list, on or off | `OneChip` | `OneTabBar`, `OneButton` |
| Items of one kind, one under the other | `OneListTile` in a `OneListGroup` | a `OneCard` for each item |
| One subject with its own content and acts | `OneCard` | cards inside cards |
| The facts of one record | `OneDescriptionList` | `OneTable` |
| The same facts of several records | `OneTable`; `OneDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `OneCounter` | a text that jumps |
| A headline figure | `OneStat` | large text in a `OneCard` |
| Commands on one thing | `OneMenu` from its button; `showOneActionSheet` on a phone | `OneSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `showOneDialog` | `showOneBottomSheet`, `showOneToast` |
| A short task or form that leaves the page in place | `showOneBottomSheet` | `showOneDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showOneSideSheet`: it is for a short look at an item |
| A short look at an item, over the page | `showOneSideSheet` | `showOneDialog` |
| A few words or one small control beside what they explain | `OnePopover` | `showOneDialog` |
| The name of an icon | `OneTooltip` | `OnePopover` |
| "Saved", "Deleted" with an Undo | `showOneToast` | `showOneDialog`; `OneBanner` |
| An answer where the act was made (Copy to Copied) | `OneSwap` in the button | `showOneToast` |
| Something that stays true for now (offline, unpaid) | `OneBanner` | `showOneToast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showOneToast`, `showOneDialog` |
| Rows that come and go while the list is open | `OneAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `OneFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `OneArrivingText` | a new text at every piece |
| A list with nothing in it yet | `OneStatusView`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `OneStatusView` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `OneStatusView` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `OneStatusView` with an error: nothing is broken |
| A list that is loading | `OneSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `OneSpinner` on an empty page |
| A region that is loading or has failed | `OneStatusView`, or `OneSkeleton` in the shape of what comes | `OneSpinner` alone |
| How far a task has come | `OneProgressBar` | `OneMeter` |
| How each of several pieces of work stands (a step, an upload) | `OneWorkMark` in its row or its `OneTimeline` | a `OneSpinner` in every row |
| How much of a limit is used | `OneMeter`, `OneGauge` | `OneProgressBar` |
| Values over time | `OneLineChart`; `OneAreaChart` for a running total | `OneBarChart` with 30 bars |
| Amounts side by side | `OneBarChart` | `OneDonutChart` |
| Shares of a whole, up to 6 | `OneDonutChart` | more shares than that: `OneBarChart` shows them |
| A trend inside a row or a tile | `OneSparkline` | `OneLineChart` |
| A page of settings | `OneListGroup` for each subject, `OneListTile` with a `OneSwitch` as `trailing:` | a `OneCard` for each setting |
| A setting that is on or off and has a page of its own | `OneListTile(split: true)`: a press on the text opens the page, and the switch works by itself | two rows |
| The first page of settings | `OneTile` as `leading:` of `OneListTile`, a colour for each subject | `OneTile` in every list |
| A level | `OneSlider`, as wide as its card | `OneNumberField` |
| A search in the content of the page | `OneSearchField(isFloating: true)` as `foot:` of `OneScreen` | `OneSearchField` at the top of a phone |
| Yes or no | `OneDialog` with two `OneButton.text` | `OneButton.primary` in a dialog |
| A page about the person who uses the app (a day, health) | `glow:` on `OneScreen`, once in the app | `glow:` on every page |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like One UI's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `RawButton` is a press area that draws nothing: it works
with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `OneSurface` draws the box
that a `OneFace` describes, and changes its colour by itself for the states you pass on. For what else moves,
`OneMotion` has One UI's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `OneApp`. The parts' own words and the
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
extend `DefaultRawWidgetsLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `OneApp`:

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

## What makes a screen One UI

Each rule has a way to check it.

1. **The top is for looking, the bottom for pressing.** The title is in the empty space of `OneSliverAppBar`; what is pressed
   often is in the lower two thirds. *Check at 402: no button that a page needs is in the top bar.*
2. **One blue button.** The main action of the page is a `OneButton.primary` in `OneFootButtons`, or the
   `OneFloatingActionButton`, never both. The button beside it is a plain `OneButton`. *Check: at most one can be seen.*
3. **White groups on grey.** Rows are in a `OneListGroup`, other things in a `OneCard`; neither has an outline, and no
   group is in a card. *Check: no `Border`, no `BoxShadow`, and no card in a card.*
4. **Only what is above the page has a shadow.** That is the navigation bar, the buttons at the bottom and a dialog; they have
   it by themselves. *Check: scroll; nothing that moves with the page has a shadow.*
5. **Blue is for what is on.** A switch, a slider, what is chosen, the main button. A coloured circle is only for the first
   page of settings. *Check: turn everything off; only the button is blue.*
6. **Large corners.** The components have them. *Check: no `ClipRRect` and no `BorderRadius` of your own except around a
   picture.*
7. **The value is below the title.** A row has a title, and below it in grey what is set now. *Check: no row ends with a
   sentence.*
8. **A text style for each purpose.** `theme.textTheme.bodyStrong` for a title in a card, `theme.textTheme.body` for text,
   `theme.textTheme.secondary` for a note, `theme.textTheme.display` for one large number. Less important text has the colour
   `theme.colors.inkSoft`. *Check: no `TextStyle(`.*
9. **The same spaces everywhere.** 20 between groups, between two columns and between the fields of a form, 12 in a card.
   *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:one_design_ui/one_design_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No small title at the top of a first page, and no buttons with text in the bar.
- No arrow at the end of a row that opens a page: One UI has none.
- No name, logo, icon or font of the company: this design system only follows its system.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of one_design_ui it looks like one of them.
- [ ] The nine rules above, each with its check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
