---
name: brutal-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the brutal_ui package, the Brutalism design system: square boxes in heavy rules, flat blocks of colour, hard shadows under what is pressed. Which part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on brutal_ui or imports package:brutal_ui/brutal_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with brutal_ui

Brutalism is ink on paper: square boxes in heavy black rules, large bold words, and one flat block of colour that says what
the page is about. What can be pressed stands on a hard shadow and sinks into it.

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
flutter pub add brutal_ui lucide_icons_flutter
```

```dart
import 'package:brutal_ui/brutal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() => runApp(
  const BrutalApp(
    title: 'Cellar Bar',
    debugShowCheckedModeBanner: false,
    home: TonightPage(),
  ),
);
```

`BrutalApp` is the whole app: light and dark after the device, the paper, page motion, toasts, the words of every part.
Put no other app widget around it. For a brand give it two themes:
`BrutalThemeData.from(signal: …, lead: …, brightness: Brightness.light)` as `theme:` and the same with
`Brightness.dark` as `darkTheme:`. The signal fills the main button, the lead colour the page's block; words on both are
black, so take bright colours.

`BrutalStyle(depth: …)` is how deep the hard shadow is: 1 as Brutalism is drawn, 0 with none.

Icons are `Icon(LucideIcons.plus)`, from the import above.

## A page

```dart
class TonightPage extends StatefulWidget {
  const TonightPage({super.key});

  @override
  State<TonightPage> createState() => _TonightPageState();
}

class _TonightPageState extends State<TonightPage> {
  int place = 0;
  final going = <String>{'Tin Orchestra'};

  Future<void> _book(String band) async {
    final sure = await showBrutalDialog<bool>(
      context: context,
      builder: (context) => BrutalDialog(
        title: Text('Book $band?'),
        content: const Text('€ 14 at the door. Give it back until six.'),
        actions: [
          BrutalDialogAction(
            label: const Text('Not now'),
            onPressed: () => Navigator.of(context).pop(false),
          ),
          BrutalDialogAction(
            label: const Text('Book'),
            isDefaultAction: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => going.add(band));
    showBrutalToast(context, '$band is booked');
  }

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final text = theme.textTheme;
    final onBlock = theme.colors.onBlock;
    final tonight = BrutalBlock(
      lead: true,
      color: theme.colors.lead,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: BrutalSpacing.medium,
        children: [
          Text('Doors at 20:00', style: text.label.copyWith(color: onBlock)),
          Text('Paper Lions', style: text.display.copyWith(color: onBlock)),
          Text(
            'Two drums, one bass, no singer.',
            style: text.body.copyWith(color: onBlock),
          ),
          BrutalButton.filled(
            onPressed: () => _book('Paper Lions'),
            child: const Text('Book a place'),
          ),
        ],
      ),
    );
    final figures = Row(
      spacing: BrutalSpacing.regular,
      children: const [
        Expanded(child: BrutalStat(label: 'Places left', value: '38')),
        Expanded(child: BrutalStat(label: 'Door price', value: '€ 14')),
      ],
    );
    final week = BrutalListGroup(
      header: const Text('This week'),
      children: [
        for (final (band, day) in const [
          ('Tin Orchestra', 'Thu 21:00'),
          ('Marguerite & Sons', 'Fri 20:30'),
          ('Night Bus', 'Sat 22:00'),
        ])
          BrutalListTile(
            title: Text(band),
            subtitle: Text(day),
            trailing: going.contains(band)
                ? const BrutalTag(Text('Booked'), tone: BrutalTagTone.strong)
                : null,
            onTap: () => _book(band),
          ),
      ],
    );
    return BrutalAppShell(
      brand: const BrutalBrand('Cellar Bar'),
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      destinations: const [
        BrutalDestination(
          icon: Icon(LucideIcons.music),
          label: Text('Tonight'),
        ),
        BrutalDestination(
          icon: Icon(LucideIcons.calendar),
          label: Text('Dates'),
        ),
        BrutalDestination(
          icon: Icon(LucideIcons.ticket),
          label: Text('Tickets'),
        ),
      ],
      child: BrutalScreen(
        topBar: const BrutalAppBar(title: Text('Tonight'), large: true),
        body: MediaQuery.sizeOf(context).width >= 1024
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: BrutalSpacing.extraLarge,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: BrutalSpacing.large,
                      children: [tonight, figures],
                    ),
                  ),
                  Expanded(child: week),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: BrutalSpacing.large,
                children: [tonight, figures, week],
              ),
      ),
    );
  }
}
```

- `BrutalAppShell` is the app's frame: its places are a bar along a phone's foot, a rail from 600 wide and a list down
  the side from 1024. `BrutalAppShell.branches` keeps each place's own pages.
- `BrutalScreen` is every page. Its body scrolls by itself, in the page's margins and at most 1200 wide: put no
  `ListView` and no `Expanded` round it. For a list of hundreds of rows set `scroll: false` on `BrutalScreen` and give it a
  `ListView.builder`. A page that is one form has it in a `ConstrainedBox` at most 760 wide, at the start of the line.
- The page's main act is a `BrutalButton.filled` on the lead block, or fixed in the `footer:` of `BrutalScreen` where the
  page is something to finish (a form, an order).
- The words of `theme.textTheme` are in the colour of the page's text. On a coloured block give them
  `theme.colors.onBlock`, as above, or they turn white on a bright block in the dark.
- On a computer controls are 40 high; on a phone and a tablet they are 48 high. That comes by itself. Set `device: BrutalDevice.mobile` on `BrutalApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(BrutalPageRoute<void>(builder: (context) => const TonightPage()))`. Its
  `BrutalAppBar` takes `leading: BrutalAppBar.autoLeading(context)` for the way back.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `BrutalSegmentedButton` | `BrutalTabBar`: each tab is a section of its own |
| Two or more sections of one page | `BrutalTabBar` | `BrutalSegmentedButton` |
| The app's 2 to 5 main places | `BrutalAppShell` | `BrutalTabBar`, or a `BrutalNavigationBar` and a `BrutalSideNavigation` joined by hand |
| One of a few options in a form, each worth reading | `BrutalRadio` | `BrutalSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `BrutalSelect` | `BrutalMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `BrutalCombobox` | `BrutalSelect`: too long to scan |
| Several options of a list | `BrutalCheckboxGroup`, or `BrutalTagInput` when there are many | a column of `BrutalSwitch` |
| A setting that takes effect at once | `BrutalSwitch` | `BrutalCheckbox` |
| A yes or no that is sent with a form | `BrutalCheckbox` | `BrutalSwitch` |
| A condition that narrows a list, on or off | `BrutalChip` | `BrutalTabBar`, `BrutalButton` |
| Items of one kind, one under the other | `BrutalListTile` in a `BrutalListGroup` | a `BrutalBlock` for each item |
| One subject with its own content and acts | `BrutalBlock` without a colour | blocks inside blocks |
| The facts of one record | `BrutalDescriptionList` | `BrutalTable` |
| The same facts of several records | `BrutalTable`; `BrutalDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `BrutalCounter` | a text that jumps |
| A headline figure | `BrutalStat`; two to four of them in a `Row`, all with the same parts | large text in a `BrutalBlock` |
| Commands on one thing | `BrutalMenu` from its button; `showBrutalActionSheet` on a phone | `BrutalSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `showBrutalDialog` with a `BrutalDialog` and its `BrutalDialogAction`s | `showBrutalSheet`, `showBrutalToast` |
| A short task or form that leaves the page in place | `showBrutalSheet` | `BrutalDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showBrutalSideSheet`: it is for a short look at an item |
| A short look at an item, over the page | `showBrutalSideSheet` | `BrutalDialog` |
| A few words or one small control beside what they explain | `BrutalPopover` | `BrutalDialog` |
| The name of an icon | `BrutalTooltip` | `BrutalPopover` |
| "Saved", "Deleted" with an Undo | `showBrutalToast` | `BrutalDialog`; `BrutalNotice` |
| An answer where the act was made (Copy to Copied) | `BrutalSwap` in the button | `showBrutalToast` |
| Something that stays true for now (offline, unpaid) | `BrutalNotice` | `showBrutalToast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showBrutalToast`, `BrutalDialog` |
| Rows that come and go while the list is open | `BrutalAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `BrutalFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `BrutalArrivingText` | a new text at every piece |
| A list with nothing in it yet | `BrutalStateView`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `BrutalStateView` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `BrutalStateView` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `BrutalStateView` with an error: nothing is broken |
| A list that is loading | `BrutalSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `BrutalSpinner` on an empty page |
| A region that is loading or has failed | `BrutalStateView`, or `BrutalSkeleton` in the shape of what comes | `BrutalSpinner` alone |
| How far a task has come | `BrutalProgressBar` | `BrutalMeter` |
| How each of several pieces of work stands (a step, an upload) | `BrutalWorkMark` in its row or its `BrutalTimeline` | a `BrutalSpinner` in every row |
| How much of a limit is used | `BrutalMeter`, `BrutalGauge` | `BrutalProgressBar` |
| Values over time | `BrutalLineChart`; `BrutalAreaChart` for a running total | `BrutalBarChart` with 30 bars |
| Amounts side by side | `BrutalBarChart` | `BrutalPieChart` |
| Shares of a whole, up to 6 | `BrutalPieChart` | more shares than that: `BrutalBarChart` shows them |
| A trend inside a row or a tile | `BrutalSparkline` | `BrutalLineChart` |
| What the page is about (tonight's concert, the open question, the sum) | one `BrutalBlock(lead: true, color: theme.colors.lead)` with its largest words | a picture, or several coloured blocks |
| Two or more tools side by side | `BrutalButtonGroup`: cells that share their rules | `BrutalIconButton`s in a `Row` |
| A small whole number (places, copies) | `BrutalStepper` | `BrutalSlider` |
| How something stands (paid, late) | `BrutalTag` with a `tone:` | coloured text |
| A setting with its switch | `BrutalListTile` with a `BrutalSwitch` as `trailing:`, in a `BrutalListGroup` | `BrutalSwitch` set beside a text by hand |
| A setting that opens a page | `BrutalListTile` with its answer in `trailingText:` | the answer joined to the title |
| Fields of a form | Flutter's `Form` round a `Column` with `BrutalSpacing.regular` between them; `BrutalTextField` checks its text, `BrutalFormField` goes round a control without a name | labels written by hand |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Brutalism's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `RawButton` is a press area that draws nothing: it works
with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `AnimatedBrutalSurface`
draws the box with its line and its hard shadow, and moves towards the shadow when it is pressed. For what else moves,
`theme.motion` has Brutalism's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of
one. [references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and
what each of these takes.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `BrutalApp`. The parts' own words and the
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
extend `BrutalLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `BrutalApp`:

```dart
import 'package:flutter/foundation.dart' show SynchronousFuture;

class AppTexts extends BrutalLocalizations {
  AppTexts(super.locale) : super.forLocale();

  @override
  String get chooseFileLabel => 'Browse';
}

class AppTextsDelegate extends LocalizationsDelegate<BrutalLocalizations> {
  const AppTextsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<BrutalLocalizations> load(Locale locale) =>
      SynchronousFuture(AppTexts(locale));

  @override
  bool shouldReload(AppTextsDelegate old) => false;
}
```

## What makes a screen Brutalism

Each rule has a way to check it.

1. **One block of colour.** A page has one block in `theme.colors.lead`, and it says what the page is about. All else is
   ink on paper. The other colours of `theme.colors.blocks` are for charts and people. A page that has nothing to say
   first has no block. *Check: count the coloured `BrutalBlock`s on each page; one or none.*
2. **One orange button.** `BrutalButton.filled` is the page's one main act, `BrutalButton` any other, `BrutalButton.text`
   the least. An open dialog or sheet counts as a page. *Check: at most one can be seen at a time.*
3. **A shadow means press.** The hard shadow is under what can be pressed, and under the lead block. The parts bring it.
   *Check: no `BoxShadow`, and nothing that only shows has a shadow.*
4. **Side by side alike.** Buttons side by side have one height and one line of words: only the colour says which is the main
   one. *Check at 360: no button of a pair breaks into two lines.*
5. **Boxes share their rules.** Rows stand in one `BrutalListGroup`, tools in one `BrutalButtonGroup`, panels that open in
   one `BrutalDisclosureGroup`. Boxes that don't belong together stand `BrutalSpacing.large` apart.
   *Check: no two boxes stand with a gap of a few pixels, or touch with two rules side by side.*
6. **Square and flat.** No round corner, no gradient, no see-through colour, no picture that fades out.
   *Check: no `BorderRadius`, `Opacity` or `withValues` in the app.*
7. **The words are the ornament.** One `theme.textTheme.display` to a page, on the block; `theme.textTheme.title` for a
   box's name; `theme.textTheme.body` to read; `theme.textTheme.secondary` for a note. At most four sizes. Write normal
   words: `BrutalSectionHeader`, `BrutalTag` and `header:` of `BrutalListGroup` set the capitals.
   *Check: no `TextStyle`, no words typed in capitals.*
8. **On the grid.** `BrutalSpacing.regular` in a box and between figures, `BrutalSpacing.large` between boxes on a phone,
   `BrutalSpacing.extraLarge` between columns, `BrutalSpacing.medium` between the lines of a block.
   *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*
9. **Chosen is ink.** What is chosen is turned over: paper words on black, by the part itself or by `selected:` on a
   `BrutalListTile`.
   *Check: no chosen thing is only tinted.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:brutal_ui/brutal_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No soft shadow, no blur, no grey box to set something apart: a rule does that.
- No tilted, overlapping or torn pieces: order is what makes the heavy rules bearable.
- No icon as decoration; no emoji.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of brutal_ui it looks like one of them.
- [ ] The nine rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
