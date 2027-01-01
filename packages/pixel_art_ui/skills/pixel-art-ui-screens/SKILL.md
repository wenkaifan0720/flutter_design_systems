---
name: pixel-art-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the pixel_art_ui package, the Pixel design system: which part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on pixel_art_ui or imports package:pixel_art_ui/pixel_art_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with pixel_art_ui

Pixel is controls drawn as pixel art: one coarse grid for every line, corner, letter and icon, keys with a hard bevel and
a band under them, dithered light, movement in steps. Nothing is blurred, rounded or faded.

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
flutter pub add pixel_art_ui
```

```dart
import 'dart:math' as math;

import 'package:pixel_art_ui/pixel_art_ui.dart';

void main() => runApp(
  PixelApp(
    title: 'Habits',
    debugShowCheckedModeBanner: false,
    theme: PixelThemeData.light(),
    darkTheme: PixelThemeData.dark(),
    home: const HabitsPage(),
  ),
);
```

`PixelApp` is the whole app: light and dark after the device, the ground, page motion, toasts, the words of every part.
Put no other app widget around it. For a brand colour build both themes with `PixelThemeData.from(fill: …)`, one of them
with `brightness: Brightness.dark`. For coarser or finer pixels set `pixelSize:` on `PixelThemeData`: everything follows.

Icons are `PixelIcon(PixelIcons.star)`. One that is missing is drawn by you, as a `PixelIconData` of 12 rows of 12.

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
      final grid = PixelGrid.of(context);
      final side = math.max(
        grid.art(box.maxWidth < 600 ? 6 : 12),
        grid.floorExtent((box.maxWidth - maxWidth) / 2),
      );
      return Column(
        children: [
          PixelAppBar(
            style: PixelStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsets.fromLTRB(side, grid.art(3), side, grid.art(4)),
              ),
            ),
            title: Text(title),
            actions: actions,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: side,
                vertical: grid.art(8),
              ),
              child: body,
            ),
          ),
        ],
      );
    },
  );
}

class HabitsPage extends StatefulWidget {
  const HabitsPage({super.key});

  @override
  State<HabitsPage> createState() => _HabitsPageState();
}

class _HabitsPageState extends State<HabitsPage> {
  static const habits = [
    ('Read', '12 days in a row', PixelIcons.file),
    ('Walk', '4 days in a row', PixelIcons.sun),
    ('Early to bed', 'New this week', PixelIcons.moon),
  ];

  final done = <String>{'Walk'};

  Future<void> _mark(String habit) async {
    final sure = await showPixelDialog<bool>(
      context: context,
      builder: (context) => PixelDialog(
        title: Text(habit),
        content: const Text('Done for today?'),
        actions: [
          PixelButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not yet'),
          ),
          PixelButton.primary(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Done'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => done.add(habit));
    showPixelToast(context, const Text('One more day'));
  }

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final list = PixelListGroup(
      header: const Text('Today'),
      children: [
        for (final (habit, streak, icon) in habits)
          PixelListTile(
            leading: PixelIcon(icon),
            title: Text(habit),
            subtitle: Text(streak),
            trailing: done.contains(habit)
                ? const PixelBadge(label: 'Done', tone: PixelBadgeTone.success)
                : null,
            onTap: done.contains(habit) ? null : () => _mark(habit),
          ),
      ],
    );
    final goal = PixelCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PixelText(
            'Kept today',
            style: theme.textTheme.caption.copyWith(
              color: theme.colors.textMuted,
            ),
          ),
          const PixelGapY(2),
          PixelText(
            '${done.length} of 3',
            fit: true,
            style: theme.textTheme.display,
          ),
          const PixelGapY(4),
          PixelMeter(value: done.length / 3, semanticLabel: 'Kept today'),
        ],
      ),
    );
    const week = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PixelSectionHeader(Text('This week'), ruled: false),
        PixelGapY(2),
        PixelBarChart(
          semanticLabel: 'Habits kept on each day of this week',
          labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
          series: [
            PixelChartSeries('Kept', [2, 3, 3, 1, 2]),
          ],
        ),
      ],
    );
    return AppPage(
      title: 'Habits',
      actions: [
        PixelButton.primary(
          icon: const PixelIcon(PixelIcons.add),
          onPressed: () {},
          child: const Text('New'),
        ),
      ],
      body: MediaQuery.sizeOf(context).width >= 1024
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: list),
                const PixelGapX(10),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [goal, const PixelGapY(8), week],
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                goal,
                const PixelGapY(8),
                list,
                const PixelGapY(8),
                week,
              ],
            ),
    );
  }
}
```

- Keep `AppPage` for every page of the app: the bar's title, its keys and the body stand on one margin at every width, and
  the bar keeps clear of the clock. A page without `PixelScaffold` round it ends in a `SafeArea` with `top: false`, clear of
  the home bar.
- Because the body scrolls, its height has no end: a `Row` in it keeps `crossAxisAlignment: CrossAxisAlignment.start`.
- A page to look through has its act at the end of `PixelAppBar`, in `actions:`. A form has its Save under the last
  field. There is no floating button.
- Two to five main places: `PixelScaffold.branches` with one page for each. It is a bar on a phone, a rail from 600 and a
  column of rows from 1024.
- Another page: `Navigator.of(context).push(PixelPageRoute<void>(builder: (context) => const HabitsPage()))`. The bar
  shows its way back by itself.
- A form is checked when it is sent: `RawForm` stands round the page, `PixelTextField` takes a `validator:`, and the
  button, in a `Builder` of its own, calls `RawForm.of(context).submit()`. What is wrong then stands at its field, and
  the first one takes the focus.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `PixelSegmentedButton` | `PixelTabBar`: each tab is a section of its own |
| Two or more sections of one page | `PixelTabBar` | `PixelSegmentedButton` |
| The app's 2 to 5 main places | `PixelScaffold` | `PixelTabBar`, or a `PixelNavigationBar` and a `PixelNavigationRail` joined by hand |
| One of a few options in a form, each worth reading | `PixelRadioGroup` | `PixelSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `PixelSelect` | `PixelMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `PixelCombobox` | `PixelSelect`: too long to scan |
| Several options of a list | `PixelCheckboxGroup`, or `PixelTagInput` when there are many | a column of `PixelSwitch` |
| A setting that takes effect at once | `PixelSwitch` | `PixelCheckbox` |
| A yes or no that is sent with a form | `PixelCheckbox` | `PixelSwitch` |
| A condition that narrows a list, on or off | `PixelChip` | `PixelTabBar`, `PixelButton` |
| Items of one kind, one under the other | `PixelListTile` in a `PixelListGroup` | a `PixelCard` for each item |
| One subject with its own content and acts | `PixelCard` | cards inside cards |
| The facts of one record | `PixelDescriptionList` | `PixelTable` |
| The same facts of several records | `PixelTable`; `PixelDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `PixelCounter` | a text that jumps |
| A headline figure | `PixelStat` | large text in a `PixelCard` |
| Commands on one thing | `PixelMenu` from its button; `showPixelActionSheet` on a phone | `PixelSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `PixelDialog` | `showPixelBottomSheet`, `showPixelToast` |
| A short task or form that leaves the page in place | `showPixelBottomSheet` | `PixelDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showPixelSideSheet`: it is for a short look at an item |
| A short look at an item, over the page | `showPixelSideSheet` | `PixelDialog` |
| A few words or one small control beside what they explain | `PixelPopover` | `PixelDialog` |
| The name of an icon | `PixelTooltip` | `PixelPopover` |
| "Saved", "Deleted" with an Undo | `showPixelToast` | `PixelDialog`; `PixelBanner` |
| An answer where the act was made (Copy to Copied) | `PixelSwap` in the button | `showPixelToast` |
| Something that stays true for now (offline, unpaid) | `PixelBanner` | `showPixelToast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showPixelToast`, `PixelDialog` |
| Rows that come and go while the list is open | `PixelAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `PixelFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `PixelArrivingText` | a new text at every piece |
| A list with nothing in it yet | `PixelStatusView`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `PixelStatusView` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `PixelStatusView` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `PixelStatusView` with an error: nothing is broken |
| A list that is loading | `PixelSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `PixelSpinner` on an empty page |
| A region that is loading or has failed | `PixelStatusView`, or `PixelSkeleton` in the shape of what comes | `PixelSpinner` alone |
| How far a task has come | `PixelProgressBar` | `PixelMeter` |
| How each of several pieces of work stands (a step, an upload) | `PixelWorkMark` in its row or its `PixelTimeline` | a `PixelSpinner` in every row |
| How much of a limit is used | `PixelMeter`, `PixelGauge` | `PixelProgressBar` |
| Values over time | `PixelLineChart`; `PixelAreaChart` for a running total | `PixelBarChart` with 30 bars |
| Amounts side by side | `PixelBarChart` | `PixelDonutChart` |
| Shares of a whole, up to 6 | `PixelDonutChart` | more shares than that: `PixelBarChart` shows them |
| A trend inside a row or a tile | `PixelSparkline` | `PixelLineChart` |
| A page of settings | `PixelListGroup` for each subject, a `PixelListTile` for each setting with a `PixelSwitch` as `trailing:` | a `PixelCard` for each setting |
| Fields of a form | `PixelTextField` with its `labelText:`; any other control under a label in a `PixelField` | a `Text` over a control |
| How much is done | `PixelMeter` for a share, `PixelProgressBar` while it runs | a bar made of a `Container` |
| Room between two parts | `PixelGapY` and `PixelGapX` | `SizedBox` |
| Words that stand by themselves | `PixelText` in a style of `theme.textTheme` | `Text`, which can land between two pixels |
| The one figure of a page | `PixelText` in `theme.textTheme.display` with `fit: true` | a larger `fontSize` |
| A small drawing of your own | `PixelIconData` in a `PixelIcon`, or `PixelPaint` | an `Image` scaled up, `CustomPaint` |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Pixel's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `RawButton` is a press area that draws nothing: it works
with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `PixelPaint` paints on the
grid of pixels, a whole key with `canvas.key`, and `PixelFocusMark` draws the corners of the keyboard focus. What else
moves does so in steps: `theme.motion.frames(4)` is how long four of them take.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `PixelApp`. The parts' own words and the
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
extend `PixelLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `PixelApp`:

```dart
import 'package:flutter/foundation.dart' show SynchronousFuture;

class AppTexts extends PixelLocalizations {
  AppTexts(super.locale) : super.forLocale();

  @override
  String get playLabel => 'Start';
}

class AppTextsDelegate extends LocalizationsDelegate<PixelLocalizations> {
  const AppTextsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<PixelLocalizations> load(Locale locale) =>
      SynchronousFuture(AppTexts(locale));

  @override
  bool shouldReload(AppTextsDelegate old) => false;
}
```

## What makes a screen Pixel

Each rule has a way to check it.

1. **Everything on the grid.** Gaps are `PixelGapX` and `PixelGapY`; padding and widths are counted in pixels of the art,
   `grid.art(6)` with `final grid = PixelGrid.of(context)`. *Check: no plain number in an `EdgeInsets`, a `SizedBox` or a
   `spacing:` of a `Row` or `Column`.*
2. **Hard edges.** Corners are cut in steps, light and shadow are whole pixels, a scrim is a pattern of dots.
   *Check: no `BorderRadius`, `BoxShadow`, `Gradient`, `Opacity` or `BackdropFilter` in the app.*
3. **Pixel icons.** `PixelIcon` everywhere, larger only through `scale:`, by whole steps. *Check: no `Icon(`, no emoji.*
4. **Movement in steps.** What moves goes from frame to frame: `PixelFrames`, `PixelReveal`, or a part that moves by
   itself. *Check: no `AnimatedOpacity`, `FadeTransition` or `AnimatedContainer`.*
5. **One lit key.** `PixelButton.primary` is the page's one act. Every other button is `PixelButton` or
   `PixelButton.text`; what deletes takes `isDestructiveAction: true` on `PixelButton`. Keys side by side have one height
   and their words on one line. *Check: at most one can be seen; an open dialog counts as a page of its own.*
6. **One window deep.** Things stand on the ground in a frame. `PixelListGroup`, `PixelTable`, `PixelStat` and every
   chart bring their own, under a `PixelSectionHeader`; all else takes a `PixelCard`, and nothing framed stands in one. *Check: follow each `PixelCard`
   down.*
7. **Few words.** The letters are wide: a phone holds about 26 in a line. A button and a tab have one or two words, a title
   up to three; what needs a sentence stands under the title as `subtitle:` of a `PixelListTile`.
   *Check at 360: no title and no button ends in three dots.*
8. **Colour from the ramps.** A colour is never one flat tone: `theme.colors.success` has a light, a face and a shade. Use
   `PixelTone` and `PixelBadgeTone` on the parts, and `theme.colors.success.face` in a drawing of your own.
   *Check: no `Color(0x` but the brand's.*
9. **A width for reading.** `AppPage` holds a page of several parts to 1200, and with 760 a form, settings or one list. *Check at 1440: no field is wider than 760, and no page of several parts is one
   narrow column beside an empty half.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:pixel_art_ui/pixel_art_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No second pixel size on a page: a picture of your own is drawn on the same grid.
- No game words where the app isn't a game: a button says Save, not START.
- No smooth photo beside the controls without a frame: `PixelMedia` gives it one.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of pixel_art_ui it looks like one of them.
- [ ] The nine rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
