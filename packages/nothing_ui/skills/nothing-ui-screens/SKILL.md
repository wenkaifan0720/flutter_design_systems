---
name: nothing-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the nothing_ui package, the Nothing OS design system: which component to use for what, its exact names and parameters, how a page is made for a phone and a desktop, in light and dark mode, and a checklist to finish with. Use it whenever a Flutter app depends on nothing_ui or imports package:nothing_ui/nothing_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with nothing_ui

Nothing OS is black, white and grey, with round buttons on flat cards and large numbers made of dots. The title of a page is
large and moves into its bar when the page scrolls. One accent colour marks the one thing that matters most.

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
flutter pub add nothing_ui
```

```dart
import 'package:nothing_ui/nothing_ui.dart';

void main() => runApp(
  NothingApp(
    title: 'Focus',
    debugShowCheckedModeBanner: false,
    theme: NothingThemeData.light(),
    darkTheme: NothingThemeData.dark(),
    home: const FocusPage(),
  ),
);
```

`NothingApp` is the whole app: light and dark mode, page transitions, toasts and the texts of all components. Put no other
app widget around it. A brand's colour replaces the accent colour, `NothingThemeData.light(accent: …)` and the same for
`NothingThemeData.dark`; the rest stays grey.

Icons are `NothingIcon(NothingIcons.timer)`.

## A page

```dart
class FocusPage extends StatefulWidget {
  const FocusPage({super.key});

  @override
  State<FocusPage> createState() => _FocusPageState();
}

class _FocusPageState extends State<FocusPage> {
  bool running = true;
  bool quiet = true;
  final on = <String>{'Hold back messages'};

  Future<void> _toggle() async {
    if (running) {
      final sure = await showNothingDialog<bool>(
        context: context,
        builder: (context) => NothingDialog(
          title: const Text('Stop now?'),
          content: const Text('Eighteen minutes are left.'),
          actions: [
            NothingButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Go on'),
            ),
            NothingButton.primary(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Stop'),
            ),
          ],
        ),
      );
      if (sure != true || !mounted) return;
      showNothingToast(context, const Text('Seven minutes kept'));
    }
    setState(() => running = !running);
  }

  @override
  Widget build(BuildContext context) {
    final text = NothingTheme.of(context).textTheme;
    final timer = NothingCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text('Reading', style: text.body),
          Center(
            child: NothingGauge.dial(
              value: 18 / 25,
              size: 200,
              semanticLabel: 'Eighteen of 25 minutes are left',
              child: Text('18', style: text.figure),
            ),
          ),
          NothingButton.accent(
            expand: true,
            onPressed: _toggle,
            child: Text(running ? 'Stop' : 'Start'),
          ),
        ],
      ),
    );
    final settings = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        NothingListGroup(
          children: [
            NothingListTile.toggle(
              isMain: true,
              title: const Text('Quiet hours'),
              value: quiet,
              onChanged: (next) => setState(() => quiet = next),
            ),
          ],
        ),
        NothingListGroup(
          children: [
            for (final (name, note) in const [
              ('Hold back messages', 'They come when you are done'),
              ('Let calls through', 'From people you know'),
              ('Grey screen', 'Until the time is up'),
            ])
              NothingListTile.toggle(
                title: Text(name),
                subtitle: Text(note),
                value: on.contains(name),
                onChanged: (next) =>
                    setState(() => next ? on.add(name) : on.remove(name)),
              ),
          ],
        ),
      ],
    );
    final week = NothingCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text('Hours this week', style: text.body),
          const NothingBarChart(
            height: 160,
            semanticLabel: 'Hours of focus on each day of this week',
            categories: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
            series: [
              NothingChartSeries(
                label: 'Hours',
                points: [
                  NothingChartPoint(0, 2),
                  NothingChartPoint(1, 3),
                  NothingChartPoint(2, 1),
                  NothingChartPoint(3, 4),
                  NothingChartPoint(4, 2),
                ],
              ),
            ],
          ),
        ],
      ),
    );
    return CustomScrollView(
      slivers: [
        const NothingSliverAppBar(title: 'Focus'),
        NothingSliverPage(
          sliver: SliverToBoxAdapter(
            child: MediaQuery.sizeOf(context).width >= 1024
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 24,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 16,
                          children: [timer, week],
                        ),
                      ),
                      Expanded(child: settings),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16,
                    children: [timer, settings, week],
                  ),
          ),
        ),
      ],
    );
  }
}
```

- A page that scrolls is a `CustomScrollView`: `NothingSliverAppBar`, whose title is large at first and gets smaller, then
  `NothingSliverPage`, which has the content in the middle of the page. For hundreds of rows put a
  `NothingSliverListGroup` into that. A page that doesn't scroll is a `Column` with a `NothingAppBar`.
- A page that scrolls has no fixed height: a `Row` in it needs `crossAxisAlignment: CrossAxisAlignment.start`.
- A button is beside what it is for, as in the card above. The main button of a whole page is a
  `NothingFloatingActionButton` on a phone, or the `action:` of a `NothingScaffold`; a form has it below its last field, with
  `expand: true` on `NothingButton.primary`.
- Two to five main pages: `NothingScaffold.branches` with a page for each. It is a bar at the bottom of a phone and a
  sidebar from 900 wide.
- Another page: `Navigator.of(context).push(NothingPageRoute<void>(builder: (context) => const FocusPage()))`. The
  back button comes by itself.
- A form is checked when it is sent: give `NothingTextField` a `validator:`, put the fields into Flutter's `Form` with
  a `GlobalKey<FormState>` as its key, and let the button call `form.currentState!.validate()`. Each error is then shown at
  its field.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `NothingSegmentedButton` | `NothingTabBar`: each tab is a section of its own |
| Two or more sections of one page | `NothingTabBar` | `NothingSegmentedButton` |
| The app's 2 to 5 main places | `NothingScaffold` | `NothingTabBar`, or a `NothingNavigationBar` and a `NothingNavigationRail` joined by hand |
| One of a few options in a form, each worth reading | `NothingRadioGroup` | `NothingSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `NothingSelect` | `NothingMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `NothingCombobox` | `NothingSelect`: too long to scan |
| Several options of a list | `NothingCheckboxGroup`, or `NothingTagInput` when there are many | a column of `NothingSwitch` |
| A setting that takes effect at once | `NothingSwitch` | `NothingCheckbox` |
| A yes or no that is sent with a form | `NothingCheckbox` | `NothingSwitch` |
| A condition that narrows a list, on or off | `NothingChip` | `NothingTabBar`, `NothingButton` |
| Items of one kind, one under the other | `NothingListTile` in a `NothingListGroup` | a `NothingCard` for each item |
| One subject with its own content and acts | `NothingCard` | cards inside cards |
| The facts of one record | `NothingDescriptionList` | `NothingTable` |
| The same facts of several records | `NothingTable`; `NothingDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `NothingCounter` | a text that jumps |
| A headline figure | `NothingStat` | large text in a `NothingCard` |
| Commands on one thing | `NothingMenu` from its button; `showNothingActionSheet` on a phone | `NothingSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `showNothingDialog` | `showNothingBottomSheet`, `showNothingToast` |
| A short task or form that leaves the page in place | `showNothingBottomSheet` | `showNothingDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showNothingSideSheet`: it is for a short look at an item |
| A short look at an item, over the page | `showNothingSideSheet` | `showNothingDialog` |
| A few words or one small control beside what they explain | `NothingPopover` | `showNothingDialog` |
| The name of an icon | `NothingTooltip` | `NothingPopover` |
| "Saved", "Deleted" with an Undo | `showNothingToast` | `showNothingDialog`; `NothingBanner` |
| An answer where the act was made (Copy to Copied) | `NothingSwap` in the button | `showNothingToast` |
| Something that stays true for now (offline, unpaid) | `NothingBanner` | `showNothingToast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showNothingToast`, `showNothingDialog` |
| Rows that come and go while the list is open | `NothingAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `NothingFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `NothingArrivingText` | a new text at every piece |
| A list with nothing in it yet | `NothingStatusView`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `NothingStatusView` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `NothingStatusView` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `NothingStatusView` with an error: nothing is broken |
| A list that is loading | `NothingSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `NothingSpinner` on an empty page |
| A region that is loading or has failed | `NothingStatusView`, or `NothingSkeleton` in the shape of what comes | `NothingSpinner` alone |
| How far a task has come | `NothingProgressBar` | `NothingMeter` |
| How each of several pieces of work stands (a step, an upload) | `NothingWorkMark` in its row or its `NothingTimeline` | a `NothingSpinner` in every row |
| How much of a limit is used | `NothingMeter`, `NothingGauge` | `NothingProgressBar` |
| Values over time | `NothingLineChart`; `NothingAreaChart` for a running total | `NothingBarChart` with 30 bars |
| Amounts side by side | `NothingBarChart` | `NothingDonutChart` |
| Shares of a whole, up to 6 | `NothingDonutChart` | more shares than that: `NothingBarChart` shows them |
| A trend inside a row or a tile | `NothingSparkline` | `NothingLineChart` |
| A page of settings | `NothingListGroup` for each subject, with `NothingListTile.toggle` for what is on or off and `NothingListTile` with a `subtitle:` that says what is set | a `NothingSwitch` beside a text |
| The switch that a whole page is about | `NothingListTile.toggle(isMain: true)` alone in the first group | the first row of a long group |
| Fields of a form | `NothingTextField`; any other control in a `NothingField` with a label | a `Text` above a control |
| A count or an amount of time that the page is about | `Text` in `theme.textTheme.figure` in a `NothingCard` | text made of dots, or a `NothingStat` in capitals |
| A running timer | `NothingGauge.dial` with the time in its middle | `NothingProgressBar` |
| A few numbers beside each other | `NothingStat` in a `Row` | several numbers made of dots |
| A page with nothing on it yet | `NothingDotPicture` above a line of text, or `NothingStatusView` | a drawing in colour |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Nothing OS's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `RawButton` is a press area that draws nothing: it works
with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `NothingSurface` draws the
box that a `NothingFace` describes, with its focus ring, and fades to a new one by itself.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `NothingApp`. The parts' own words and the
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
extend `DefaultRawWidgetsLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `NothingApp`:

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

## What makes a screen Nothing OS

Each rule has a way to check it.

1. **Black, white and grey.** The components have their greys; nothing gets a colour as decoration. For a state use a
   `NothingTone` on a `NothingTag` or a `NothingBanner`, with a word. *Check: without colours the page would lose only its
   accent colour and its errors.*
2. **One thing in the accent colour.** That is what is running, or the one button that matters most: `NothingButton.accent`,
   the hand of a `NothingGauge.dial`. *Check: the accent colour is there once on a page; none is fine.*
3. **One main button.** `NothingButton.primary` is filled, and there is one; with `NothingButton.accent` on the page there is
   none. All others are `NothingButton` or `NothingButton.text`. *Check: count them; an open dialog counts as a page of its
   own.*
4. **Dots only for numbers.** `theme.textTheme.figure` is for one short number, up to about five characters, once in a card.
   A clock that counts seconds uses `theme.textTheme.clock`. *Check: no word, no list and no date is made of dots.*
5. **The font with serifs is for the title of a page.** `NothingSliverAppBar` and `NothingAppBar` use it; other titles are in
   the font of the text, in a `NothingSectionHeader`. *Check: only one title on a page has serifs.*
6. **Flat.** A card differs from the page only in its colour, without a shadow or an outline. `NothingListGroup` has cards
   already: put it into no `NothingCard`, and no card into a card. *Check: no `BoxShadow`, no `Border`, and no card in a
   card.*
7. **Round buttons.** Buttons have round ends, and an icon alone is in a round `NothingIconButton`. *Check: no square button,
   and no icon on a coloured square.*
8. **Rows say what they do.** A `NothingListTile` has a `title:` of one to three words and a `subtitle:` in plain words; it
   needs no icon. *Check: no group where only some rows have an icon.*
9. **The same spaces everywhere.** 16 in a card and between cards, 24 between two columns, 8 between things in a row.
   *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*
10. **Not too wide.** `NothingSliverPage` and its bar are at most 1200 wide; give both `maxWidth: 760` for a form, settings
    or one list. *Check at 1440: no field is wider than 760, and no page with several sections is one narrow column beside an
    empty half.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:nothing_ui/nothing_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No letters made of dots, no dotted lines as decoration, no pictures of the phone's lights.
- No gradients, and nothing transparent on the page: it can be seen only through the bar at the bottom.
- No name, logo or picture of the company: this design system only follows its system.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of nothing_ui it looks like one of them.
- [ ] The ten rules above, each with its check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
