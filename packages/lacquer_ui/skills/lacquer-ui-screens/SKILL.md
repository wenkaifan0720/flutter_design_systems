---
name: lacquer-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the lacquer_ui package, the Art Deco design system: black and red lacquer and cream, strung with brass, in frames with stepped corners. Which part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in dark and light, and a checklist to finish with. Use it whenever a Flutter app depends on lacquer_ui or imports package:lacquer_ui/lacquer_ui.dart and any screen, form, list, settings page, booking, dialog, menu, chart, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with lacquer_ui

Art Deco is a grand hotel of 1930: lacquer, brass strings, letters cut as if in stone, and everything set out from the
middle. One frame on a page is the showpiece; the rest are plain rows with a fine line between them.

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
flutter pub add lacquer_ui lucide_icons_flutter
```

```dart
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() => runApp(
  const LacquerApp(
    title: 'Salon Aurora',
    debugShowCheckedModeBanner: false,
    home: TonightPage(),
  ),
);
```

`LacquerApp` is the whole app: light and dark after the device, the ground under every page, page motion, toasts, the words of
every part. Put no other app widget around it. An app that is dark only gets `brightness: Brightness.dark`. For a brand give
it `LacquerThemeData.from(metal: …, lacquer: …, brightness: Brightness.light)` as `theme:` and the same with
`Brightness.dark` as `darkTheme:`: the metal takes the brass's place, the lacquer the red's.

How much ornament the app wears is `ornament:` of `LacquerThemeData`: `LacquerOrnament.full` as Art Deco is drawn,
`LacquerOrnament.quiet` with less of it, `LacquerOrnament.plain` with the lines alone.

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
  bool reserved = false;

  Future<void> _reserve() async {
    final sure = await showLacquerDialog<bool>(
      context: context,
      builder: (context) => LacquerDialog(
        title: const Text('Two seats at half past eight?'),
        content: const Text('Row C, 64 euros. You pay at the door.'),
        actions: [
          LacquerButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not now'),
          ),
          LacquerButton.primary(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reserve'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => reserved = true);
    showLacquerToast(context, 'Your seats are C 7 and C 8');
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final text = LacquerTheme.of(context).textTheme;
    final tonight = LacquerCard(
      hero: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: LacquerSpacing.regular,
        children: [
          Text(
            'The Blue Quartet',
            textAlign: TextAlign.center,
            style: text.display,
          ),
          const LacquerDivider(ornament: true),
          const LacquerDescriptionList(
            entries: [
              LacquerDescription(
                Text('Begins'),
                Text('Half past eight, mirror hall'),
              ),
              LacquerDescription(
                Text('Plays'),
                Text('Ravel, Debussy and one waltz'),
              ),
              LacquerDescription(Text('Seats left'), Text('14')),
            ],
          ),
          LacquerButton.primary(
            onPressed: reserved ? null : _reserve,
            child: Text(reserved ? 'Reserved' : 'Reserve two seats'),
          ),
        ],
      ),
    );
    final week = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: LacquerSpacing.small,
      children: [
        const LacquerSectionHeader(Text('This week')),
        LacquerListGroup(
          children: [
            for (final (what, time, price) in const [
              ('Piano by candlelight', 'Wednesday, nine', '€24'),
              ('The Silver Trumpets', 'Thursday, half past eight', '€30'),
              ('Tea dance', 'Saturday, four', '€12'),
              ('Songs from the river', 'Sunday, seven', '€26'),
            ])
              LacquerListTile(
                title: Text(what),
                subtitle: Text(time),
                trailing: Text(price, style: text.figure),
                onTap: () {},
              ),
          ],
        ),
      ],
    );
    return LacquerScaffold(
      header: const Text('Salon Aurora'),
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      destinations: const [
        LacquerDestination(icon: Icon(LucideIcons.music), label: Text('Tonight')),
        LacquerDestination(
          icon: Icon(LucideIcons.ticket),
          label: Text('My seats'),
        ),
        LacquerDestination(icon: Icon(LucideIcons.map), label: Text('House')),
      ],
      body: LacquerScreen(
        maxWidth: 1200,
        topBar: const LacquerAppBar(title: Text('Tonight')),
        body: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: LacquerSpacing.extraLarge,
                children: [
                  Expanded(child: tonight),
                  Expanded(child: week),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: LacquerSpacing.extraLarge,
                children: [tonight, week],
              ),
      ),
    );
  }
}
```

- `LacquerScaffold` is the app's frame: its places stand in a bar at a phone's foot, in a rail from 600 wide and in a side
  column from 1024. `LacquerScaffold.branches` keeps each place's own pages.
- `LacquerScreen` is every page. Its body scrolls by itself, in the page's margins: put no `ListView` and no `Expanded`
  round it. `maxWidth:` of `LacquerScreen` is 1200 for a page of two columns and 640 for a form; left out, it is 1040.
  For a long list set `scroll: false` on it and give it a `ListView.builder`.
- A page with an act of its own (Save) has it as `footer:` of its `LacquerScreen`. On a phone it is as wide as the page:
  `SizedBox(width: phone ? double.infinity : null, child: …)`, with `phone` for a window under 600.
- Another page: `Navigator.of(context).push(LacquerPageRoute<void>(builder: (context) => const TonightPage()))`. Its
  `LacquerAppBar` takes `onBack: () => Navigator.of(context).pop()`.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `LacquerSegmentedButton` | `LacquerTabBar`: each tab is a section of its own |
| Two or more sections of one page | `LacquerTabBar` | `LacquerSegmentedButton` |
| The app's 2 to 5 main places | `LacquerScaffold` | `LacquerTabBar`, or a `LacquerNavigationBar` and a `LacquerScaffold` joined by hand |
| One of a few options in a form, each worth reading | `LacquerRadioGroup` | `LacquerSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `LacquerSelect` | `LacquerMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `LacquerCombobox` | `LacquerSelect`: too long to scan |
| Several options of a list | `LacquerCheckboxGroup`, or `LacquerTagInput` when there are many | a column of `LacquerSwitch` |
| A setting that takes effect at once | `LacquerSwitch` | `LacquerCheckbox` |
| A yes or no that is sent with a form | `LacquerCheckbox` | `LacquerSwitch` |
| A condition that narrows a list, on or off | `LacquerChip` | `LacquerTabBar`, `LacquerButton` |
| Items of one kind, one under the other | `LacquerListTile`s in a `LacquerListGroup`, under a `LacquerSectionHeader` | a `LacquerCard` for each item |
| One subject with its own content and acts | `LacquerCard` | cards inside cards |
| The facts of one record | `LacquerDescriptionList` | `LacquerTable` |
| The same facts of several records | `LacquerTable`; `LacquerDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `LacquerCounter` | a text that jumps |
| A headline figure | `LacquerStat` | large text in a `LacquerCard` |
| Commands on one thing | `LacquerMenu` from its button; `showLacquerActionSheet` on a phone | `LacquerSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `showLacquerDialog` with a `LacquerDialog` | `showLacquerBottomSheet`, `showLacquerToast` |
| A short task or form that leaves the page in place | `showLacquerBottomSheet` | `LacquerDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showLacquerSideSheet`: it is for a short look at an item |
| A short look at an item, over the page | `showLacquerSideSheet` | `LacquerDialog` |
| A few words or one small control beside what they explain | `LacquerPopover` | `LacquerDialog` |
| The name of an icon | `LacquerTooltip` | `LacquerPopover` |
| "Saved", "Deleted" with an Undo | `showLacquerToast` | `LacquerDialog`; `LacquerBanner` |
| An answer where the act was made (Copy to Copied) | `LacquerSwap` in the button | `showLacquerToast` |
| Something that stays true for now (offline, unpaid) | `LacquerBanner` | `showLacquerToast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showLacquerToast`, `LacquerDialog` |
| Rows that come and go while the list is open | `LacquerAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `LacquerFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `LacquerArrivingText` | a new text at every piece |
| A list with nothing in it yet | `LacquerStatusView`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `LacquerStatusView` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `LacquerStatusView` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `LacquerStatusView` with an error: nothing is broken |
| A list that is loading | `LacquerSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `LacquerSpinner` on an empty page |
| A region that is loading or has failed | `LacquerStatusView`, or `LacquerSkeleton` in the shape of what comes | `LacquerSpinner` alone |
| How far a task has come | `LacquerProgressBar` | `LacquerMeter` |
| How each of several pieces of work stands (a step, an upload) | `LacquerWorkMark` in its row or its `LacquerTimeline` | a `LacquerSpinner` in every row |
| How much of a limit is used | `LacquerMeter`, `LacquerGauge` | `LacquerProgressBar` |
| Values over time | `LacquerLineChart`; `LacquerAreaChart` for a running total | `LacquerBarChart` with 30 bars |
| Amounts side by side | `LacquerBarChart` | `LacquerPieChart` |
| Shares of a whole, up to 6 | `LacquerPieChart` | more shares than that: `LacquerBarChart` shows them |
| A trend inside a row or a tile | `LacquerSparkline` | `LacquerLineChart` |
| The one subject of the page | `LacquerCard(hero: true)`, one to a page | several of them |
| Cards of one kind in a row or a grid | `LacquerCard(ornament: LacquerCardOrnament.quiet)`, the frame made for repeating | `LacquerCard(hero: true)` for each |
| The facts of one thing (when, where, how much) | `LacquerDescriptionList` | a line of text with commas |
| How something stands (paid, late) | `LacquerTag` with a `tone:` | coloured text |
| A break in a frame | `LacquerDivider(ornament: true)`, once | `LacquerFan`: it is for an empty page |
| A setting with its switch | `LacquerSwitchListTile` in a `LacquerListGroup` | `LacquerSwitch` set beside a text by hand |
| Fields of a form | Flutter's `Form` round a `Column` with `LacquerSpacing.regular` between them; `LacquerField` round a control without a name | labels written by hand |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Art Deco's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `RawButton` is a press area that draws nothing: it works
with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `LacquerDecoBorder` is the
shape with the stepped corners, for a `ShapeDecoration` in the theme's colours. For what else moves, `theme.motion` has
Lacquer's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 640.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `LacquerApp`. The parts' own words and the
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
extend `DefaultRawWidgetsLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `LacquerApp`:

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

## What makes a screen Art Deco

Each rule has a way to check it.

1. **One showpiece.** What the page is about stands in one `LacquerCard(hero: true)`. A list stands under its
   `LacquerSectionHeader` and needs no frame. *Check: count the cards with `hero: true` on each page; one or none.*
2. **One main button.** `LacquerButton.primary`, brass in the dark and red in the light, is the one thing to press. Beside it
   stands the plain `LacquerButton`, as high and with one line of words; the least act is `LacquerButton.text`. An open dialog
   counts as a page. *Check: at most one filled button can be seen at a time.*
3. **From the middle.** In a frame and in a dialog names and words stand in the middle, and both sides are alike. Rows and
   forms begin at the start. *Check: fold the frame in your mind; the halves match.*
4. **Brass is a line.** Brass strings, rules and lozenges come from the parts. Brass is never a surface behind words, but for
   the main button. *Check: no `Color` in the page's code.*
5. **Cut letters for names.** `theme.textTheme.display` for the showpiece, `theme.textTheme.title` for a card's name,
   `theme.textTheme.body` to read. Capitals are drawn by `LacquerSectionHeader` and the buttons: write normal words.
   *Check: no `TextStyle`, no text typed in capitals.*
6. **Few words, well set.** A frame holds a name, a line and up to four facts. *Check at 360: the frame ends before the screen
   does, or its button is seen with it.*
7. **Red is chosen, green and amber speak.** The lacquer's red says what is chosen or the main act; how something stands comes
   through `LacquerTone`. *Check: no red for its looks.*
8. **Steps, not curves.** Corners step twice on frames and are square on small parts, from the parts themselves.
   *Check: no `BorderRadius` in the code.*
9. **Room round the frame.** `LacquerSpacing.extraLarge` between the showpiece and what follows, `LacquerSpacing.regular`
   inside it, `LacquerSpacing.small` under a `LacquerSectionHeader`. *Check: no other number in a `SizedBox`, a `Padding` or
   the `spacing:` of a `Row` or `Column`.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:lacquer_ui/lacquer_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No ornament of your own: no fans in corners, no sunburst behind a title.
- No frame in a frame.
- No soft shadow, no gradient of gold.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of lacquer_ui it looks like one of them.
- [ ] The nine rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
