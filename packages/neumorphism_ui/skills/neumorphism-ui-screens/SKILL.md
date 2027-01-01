---
name: neumorphism-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the neumorphism_ui package, the Neumorphism design system: which part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on neumorphism_ui or imports package:neumorphism_ui/neumorphism_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with neumorphism_ui

Neumorphism is one wall of one colour, and every part is moulded out of it: raised or pressed in, told by a light and a
shadow side alone. There are no lines and no panels of another colour; one accent shows what is live.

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
flutter pub add neumorphism_ui lucide_icons_flutter
```

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

void main() => runApp(
  NeumorphicApp(
    title: 'Warmth',
    debugShowCheckedModeBanner: false,
    theme: NeumorphicThemeData.light(),
    darkTheme: NeumorphicThemeData.dark(),
    home: const WarmthPage(),
  ),
);
```

`NeumorphicApp` is the whole app: light and dark after the device, the wall, page motion, toasts, the words of every part.
Put no other app widget around it. For colours of your own build the two themes with
`NeumorphicThemeData.from(background: …, pigment: …)`, the dark one with `brightness: Brightness.dark`. The background is a pale, slightly coloured grey: on white or black no light side can be seen.

Icons are `Icon(LucideIcons.house)`, from the import above.

## A page

```dart
class WarmthPage extends StatefulWidget {
  const WarmthPage({super.key});

  @override
  State<WarmthPage> createState() => _WarmthPageState();
}

class _WarmthPageState extends State<WarmthPage> {
  static const rooms = [
    ('Living room', '19.5°, going up', LucideIcons.sofa),
    ('Bedroom', '17°, off since ten', LucideIcons.bed),
    ('Bath', '22°, until eight', LucideIcons.bath),
  ];

  double target = 21;
  final warm = <String>{'Living room', 'Bath'};

  Future<void> _leave() async {
    final sure = await showNeumorphicDialog<bool>(
      context,
      builder: (context) => NeumorphicDialog(
        title: const Text('Leaving the house?'),
        message: const Text('Every room goes down until you are back.'),
        actions: [
          NeumorphicButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not yet'),
          ),
          NeumorphicButton.filled(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(warm.clear);
    showNeumorphicSnackBar(context, message: 'The heating is down');
  }

  @override
  Widget build(BuildContext context) => NeumorphicScaffold(
    topBar: NeumorphicAppBar(
      title: const Text('Warmth'),
      actions: [
        NeumorphicButton.filled(
          onPressed: warm.isEmpty ? null : _leave,
          child: const Text('Leave home'),
        ),
      ],
    ),
    body: NeumorphicRow(
      spans: const [5, 7],
      children: [
        NeumorphicDial(
          value: target,
          min: 10,
          max: 30,
          now: 19.5,
          label: 'Living room',
          figure: '${target.toStringAsFixed(1)}°',
          sub: 'now 19.5°',
          onDecrease: () => setState(() => target -= .5),
          onIncrease: () => setState(() => target += .5),
        ),
        NeumorphicSections(
          children: [
            NeumorphicListSection(
              label: const Text('Rooms'),
              children: [
                for (final (room, state, icon) in rooms)
                  NeumorphicSwitchRow(
                    leading: NeumorphicIconWell(
                      Icon(icon),
                      live: warm.contains(room),
                    ),
                    label: Text(room),
                    subtitle: Text(state),
                    value: warm.contains(room),
                    onChanged: (on) =>
                        setState(() => on ? warm.add(room) : warm.remove(room)),
                  ),
              ],
            ),
            const NeumorphicCard(
              title: Text('Hours of heating'),
              children: [
                NeumorphicColumnBars(
                  semanticLabel: 'Hours of heating on each day of this week',
                  values: [6, 7, 5, 8, 4],
                  labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
                  now: 4,
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  );
}
```

- The body scrolls by itself: put no `ListView` or `SingleChildScrollView` round it. For hundreds of rows set
  `scroll: false` on `NeumorphicScaffold` and give it a `ListView.builder`.
- `NeumorphicRow` sets parts beside each other on 12 columns and under each other on a phone; `NeumorphicSections` sets
  them under each other. Both leave the room a soft shadow needs.
- A page to look through has its act at the end of `NeumorphicAppBar`, in `actions:`. A form has it in the `footer:` of
  `NeumorphicScaffold`. There is no floating button: a raised part over raised parts is mud.
- Two to five main places: `NeumorphicAppShell` with a page for each in `branches:`. It is a raised bar on a phone and a
  column down the side from 1024.
- On a computer controls are 40 high; on a phone and a tablet they are 48 high. That comes by itself. Set `device: NeumorphicDevice.mobile` on `NeumorphicApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(NeumorphicPageRoute<void>(builder: (context) => const WarmthPage()))`. The bar
  shows its way back by itself.
- A form is checked when it is sent: `RawForm` stands round the page, `NeumorphicTextFormField` takes a `validator:`,
  and the button, in a `Builder` of its own, calls `RawForm.of(context).submit()`. What is wrong then stands at its
  field, and the first one takes the focus.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `NeumorphicSegmentedButton` | `NeumorphicTabBar`: each tab is a section of its own |
| Two or more sections of one page | `NeumorphicTabBar` | `NeumorphicSegmentedButton` |
| The app's 2 to 5 main places | `NeumorphicAppShell` | `NeumorphicTabBar`, or a `NeumorphicNavigationBar` and a `NeumorphicNavigationDrawer` joined by hand |
| One of a few options in a form, each worth reading | `NeumorphicRadioGroup` | `NeumorphicSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `NeumorphicSelect` | `showNeumorphicMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `NeumorphicCombobox` | `NeumorphicSelect`: too long to scan |
| Several options of a list | `NeumorphicCheckboxGroup`, or `NeumorphicMultiSelect` when there are many | a column of `NeumorphicSwitch` |
| A setting that takes effect at once | `NeumorphicSwitch` | `NeumorphicCheckbox` |
| A yes or no that is sent with a form | `NeumorphicCheckbox` | `NeumorphicSwitch` |
| A condition that narrows a list, on or off | `NeumorphicChip` | `NeumorphicTabBar`, `NeumorphicButton` |
| Items of one kind, one under the other | `NeumorphicListTile` in a `NeumorphicListSection` | a `NeumorphicCard` for each item |
| One subject with its own content and acts | `NeumorphicCard` | cards inside cards |
| The facts of one record | `NeumorphicDescriptionList` | `NeumorphicTable` |
| The same facts of several records | `NeumorphicTable`; `NeumorphicDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `NeumorphicCounter` | a text that jumps |
| A headline figure | `NeumorphicStatTile` | large text in a `NeumorphicCard` |
| Commands on one thing | `showNeumorphicMenu` from its button; `showNeumorphicActionSheet` on a phone | `NeumorphicSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `NeumorphicDialog` | `NeumorphicBottomSheet`, `showNeumorphicSnackBar` |
| A short task or form that leaves the page in place | `NeumorphicBottomSheet` | `NeumorphicDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showNeumorphicSheet`: it is for a short look at an item |
| A short look at an item, over the page | `showNeumorphicSheet` | `NeumorphicDialog` |
| A few words or one small control beside what they explain | `NeumorphicPopover` | `NeumorphicDialog` |
| The name of an icon | `NeumorphicTooltip` | `NeumorphicPopover` |
| "Saved", "Deleted" with an Undo | `showNeumorphicSnackBar` | `NeumorphicDialog`; `NeumorphicBanner` |
| An answer where the act was made (Copy to Copied) | `NeumorphicSwap` in the button | `showNeumorphicSnackBar` |
| Something that stays true for now (offline, unpaid) | `NeumorphicBanner` | `showNeumorphicSnackBar`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showNeumorphicSnackBar`, `NeumorphicDialog` |
| Rows that come and go while the list is open | `NeumorphicAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `NeumorphicFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `NeumorphicArrivingText` | a new text at every piece |
| A list with nothing in it yet | `NeumorphicEmptyState`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `NeumorphicEmptyState` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `NeumorphicEmptyState` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `NeumorphicStatusView` with an error: nothing is broken |
| A list that is loading | `NeumorphicSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `NeumorphicCircularProgressIndicator` on an empty page |
| A region that is loading or has failed | `NeumorphicStatusView`, or `NeumorphicSkeleton` in the shape of what comes | `NeumorphicCircularProgressIndicator` alone |
| How far a task has come | `NeumorphicLinearProgressIndicator` | `NeumorphicMeter` |
| How each of several pieces of work stands (a step, an upload) | `NeumorphicWorkMark` in its row or its `NeumorphicTimeline` | a `NeumorphicCircularProgressIndicator` in every row |
| How much of a limit is used | `NeumorphicMeter`, `NeumorphicGauge` | `NeumorphicLinearProgressIndicator` |
| Values over time | `NeumorphicLineChart`; `NeumorphicAreaChart` for a running total | `NeumorphicBarChart` with 30 bars |
| Amounts side by side | `NeumorphicBarChart` | `NeumorphicPieChart` |
| Shares of a whole, up to 6 | `NeumorphicPieChart` | more shares than that: `NeumorphicBarChart` shows them |
| A trend inside a row or a tile | `NeumorphicSparkline` | `NeumorphicLineChart` |
| A page of settings | `NeumorphicListSection` for each subject, with `NeumorphicSwitchRow` in it, and `NeumorphicListTile` with its answer as `trailing:` | `NeumorphicSwitch` set beside a text by hand |
| One value the page is about (a temperature, a timer, a volume) | `NeumorphicDial`, with its two keys; `NeumorphicSpanDial` for time that runs | `NeumorphicSlider` over the whole page |
| The same kind of value for several things | `NeumorphicMiniDial` for each | several `NeumorphicDial` |
| Fields of a form | `NeumorphicTextFormField` in a `RawForm`; any other control under a label in a `NeumorphicFormGroup` | a `Text` over a control |
| A few figures together | `NeumorphicStats`: each in a small well | a `NeumorphicCard` for each figure |
| The one figure of a card | `NeumorphicFigure` | a `Text` in a larger size |
| Something set apart in a card (a chart, a note, times) | `NeumorphicWell`: pressed in | a second `NeumorphicCard` in the card |
| Kinds of things (work, home, school) | `NeumorphicShapeMark`: told by shape | a colour for each |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Neumorphism's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `NeumorphicTap` makes any widget a button that is
pressed in under a finger and raised with the keyboard focus. `NeumorphicSurface` draws the surface, raised or pressed
in. For what else moves, `NeumorphicMotion.of(context)` has the durations and curves.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `NeumorphicApp`. The parts' own words and the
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
extend `NeumorphicLocalizationsEn` and give `AppTextsDelegate()` to `localizationsDelegates:` of `NeumorphicApp`:

```dart
import 'package:flutter/foundation.dart' show SynchronousFuture;

class AppTexts extends NeumorphicLocalizationsEn {
  AppTexts(super.locale) : super.forLocale();

  @override
  String get nothingToShow => 'No steps yet';
}

class AppTextsDelegate extends LocalizationsDelegate<NeumorphicLocalizations> {
  const AppTextsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<NeumorphicLocalizations> load(Locale locale) =>
      SynchronousFuture(AppTexts(locale));

  @override
  bool shouldReload(AppTextsDelegate old) => false;
}
```

## What makes a screen Neumorphism

Each rule has a way to check it.

1. **One wall.** Every part has the wall's colour; only light and shadow set it off. *Check: no `ColoredBox`, no `Container`
   with a colour and no `BoxShadow` in the app.*
2. **Raised or pressed in, and it means something.** What holds or can be pressed is raised: a `NeumorphicCard`, a button.
   What takes something in or is chosen is pressed in: a field, a `NeumorphicWell`, a chart, the current place.
   *Check: nothing is raised or pressed in for its looks alone.*
3. **One step.** On a card things are pressed in; the only raised things there are what can be pressed. No
   `NeumorphicCard` or `NeumorphicSlab` stands in another. *Check: follow each card down.*
4. **Room for the light.** A shadow reaches further than a line. Parts of a page stand in `NeumorphicSections` and
   `NeumorphicRow`, which leave 28 and more. *Check: no two raised parts closer than their shadows, and nothing cut off at a
   scroll view's edge.*
5. **The accent means live.** It is on `NeumorphicButton.filled`, on a switch that is on, on the present bar of
   `NeumorphicColumnBars` and in a `NeumorphicLed`. *Check: no heading, icon or row is in the accent for its looks.*
6. **One filled button.** `NeumorphicButton.filled` is the page's one act. Every other is `NeumorphicButton`, or
   `NeumorphicButton.text` for the least. Buttons side by side have one height and their words on one line. *Check: at most
   one can be seen; an open dialog counts as a page of its own.*
7. **One large dial.** `NeumorphicDial` is what its page is about. *Check: at most one, and none on a page that sets nothing.*
8. **No lines.** Rows are parted by the crease a list brings, groups by room. *Check: no `Border`, no `Divider`, no
   outline round a card.*
9. **Text styles by role.** `theme.textTheme.title` for a part's name, `theme.textTheme.body` to read,
   `theme.textTheme.caption` for a note, `theme.textTheme.value` for a number in a card. Quieter words take
   `theme.colors.textSecondary`. *Check: no `TextStyle(`, and no words embossed out of the wall: they can't be read.*
10. **A width for reading.** `NeumorphicScaffold` holds a page of several parts to 1200 by itself; a form, settings or one
    list takes `maxWidth: 760`. *Check at 1440: no field is wider than 760, and no page of several parts is one narrow column
    beside an empty half.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:neumorphism_ui/neumorphism_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No pure white and no black as the wall: one side of the light is lost.
- No sharp corners, no gradients of two colours, no glass, no coloured shadows.
- No long page of nothing but raised cards: rows belong in one `NeumorphicListSection`.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of neumorphism_ui it looks like one of them.
- [ ] The ten rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
