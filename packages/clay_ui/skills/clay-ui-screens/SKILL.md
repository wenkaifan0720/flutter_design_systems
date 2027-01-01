---
name: clay-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the clay_ui package, the Claymorphism design system: soft, rounded pieces of matte clay on a pale ground, with one coral key. Which part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on clay_ui or imports package:clay_ui/clay_ui.dart and any screen, form, list, settings page, tracker, dialog, menu, chart, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with clay_ui

Claymorphism is a table with soft pieces of clay on it. What can be taken up or pressed stands up from the table, what is
filled in is pressed into it, and one coral key is the thing to do.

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
flutter pub add clay_ui lucide_icons_flutter
```

```dart
import 'package:clay_ui/clay_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() => runApp(
  const ClayApp(
    title: 'Window Sill',
    debugShowCheckedModeBanner: false,
    home: PlantsPage(),
  ),
);
```

`ClayApp` is the whole app: light and dark after the device, the ground under every page, page motion, toasts, the words of
every part. Put no other app widget around it. For a brand give it
`ClayThemeData.from(accent: …, brightness: Brightness.light)` as `theme:` and the same with `Brightness.dark` as
`darkTheme:`: the accent takes the coral's place.

`ClayStyle(depth: …)` is how high a part stands: 1 as Clay is drawn, 0 flat.

Icons are `Icon(LucideIcons.plus)`, from the import above.

## A page

```dart
class PlantsPage extends StatefulWidget {
  const PlantsPage({super.key});

  @override
  State<PlantsPage> createState() => _PlantsPageState();
}

class _PlantsPageState extends State<PlantsPage> {
  static const plants = [
    ('Fern', 'A glass, twice a week', LucideIcons.sprout, ClayTint.mint),
    ('Lemon tree', 'Two glasses, on Mondays', LucideIcons.citrus, ClayTint.butter),
    ('Olive', 'Half a glass', LucideIcons.treeDeciduous, ClayTint.sky),
    ('Orchid', 'A dip in water', LucideIcons.flower2, ClayTint.rose),
  ];
  int place = 0;
  final watered = {'Fern'};

  void _water(String plant) {
    setState(() => watered.contains(plant) ? watered.remove(plant) : watered.add(plant));
    if (watered.length == plants.length) {
      showClayToast(context, 'All done until Thursday');
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final theme = ClayTheme.of(context);
    final text = theme.textTheme;
    final fill = theme.colors.tint(ClayTint.mint);
    final onFill = theme.colors.onColor(fill);
    final today = ClayCard(
      color: fill,
      child: Row(
        spacing: ClaySpacing.roomy,
        children: [
          ClayProgressRing(
            size: 96,
            value: watered.length / plants.length,
            color: theme.colors.success,
            semanticLabel: 'Watered today',
            child: Text(
              '${watered.length}/${plants.length}',
              style: text.title.copyWith(color: onFill),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: ClaySpacing.tight,
              children: [
                Text('Watered today', style: text.title.copyWith(color: onFill)),
                Text(
                  'The orchid is next.',
                  style: text.body.copyWith(color: onFill),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    final list = ClayGroup(
      children: [
        for (final (name, how, icon, tint) in plants)
          ClayListTile(
            leading: ClayIconTile(tint: tint, child: Icon(icon)),
            title: Text(name),
            subtitle: Text(how),
            checked: watered.contains(name),
            trailing: ClayCheckbox(
              value: watered.contains(name),
              onChanged: (_) => _water(name),
            ),
            onTap: () => _water(name),
          ),
      ],
    );
    return ClayScaffold(
      brand: wide ? const Text('Window Sill') : null,
      action: wide
          ? ClayButton.filled(
              icon: const Icon(LucideIcons.plus),
              onPressed: () {},
              child: const Text('Add a plant'),
            )
          : ClayIconButton.filled(
              icon: const Icon(LucideIcons.plus),
              tooltip: 'Add a plant',
              onPressed: () {},
            ),
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      destinations: const [
        ClayDestination(icon: Icon(LucideIcons.droplets), label: Text('Today')),
        ClayDestination(icon: Icon(LucideIcons.leaf), label: Text('Plants')),
        ClayDestination(
          icon: Icon(LucideIcons.settings),
          label: Text('Settings'),
        ),
      ],
      body: ClayScreen(
        topBar: const ClayTopBar(title: Text('Today'), large: true),
        body: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: ClaySpacing.extraLarge,
                children: [
                  Expanded(child: today),
                  Expanded(child: list),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: ClaySpacing.large,
                children: [today, list],
              ),
      ),
    );
  }
}
```

- `ClayScaffold` is the app's frame: its places float in a dock on a phone, stand in a rail from 600 wide and in a side
  panel from 1024. `ClayScaffold.branches` keeps each place's own pages. One act that belongs to every place is the
  `action:` of `ClayScaffold`.
- `ClayScreen` is every page. Its body scrolls by itself, in the page's margins and at most 1200 wide: put no `ListView` and
  no `Expanded` round it. A page that is one form takes `maxWidth: ClayMetrics.readingWidth` on its `ClayScreen`. For a long
  list set `scroll: false` on it and give it a `ListView.builder`.
- A page with an act of its own (Save) has it as `footer:` of its `ClayScreen`, and `ClayScaffold` has no `action:` then.
- On a computer controls are 40 high; on a phone and a tablet they are 48 high. That comes by itself. Set `device: ClayDevice.mobile` on `ClayApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(ClayPageRoute<void>(builder: (context) => const PlantsPage()))`. Its
  `ClayTopBar` takes `onBack: () => Navigator.of(context).pop()`.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `ClaySegmentedButton` | `ClayTabBar`: each tab is a section of its own |
| Two or more sections of one page | `ClayTabBar` | `ClaySegmentedButton` |
| The app's 2 to 5 main places | `ClayScaffold` | `ClayTabBar`, or a `ClayNavigationBar` and a `ClaySidebar` joined by hand |
| One of a few options in a form, each worth reading | `ClayRadio` | `ClaySelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `ClaySelect` | `ClayMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `ClayCombobox` | `ClaySelect`: too long to scan |
| Several options of a list | `ClayCheckboxGroup`, or `ClayTagInput` when there are many | a column of `ClaySwitch` |
| A setting that takes effect at once | `ClaySwitch` | `ClayCheckbox` |
| A yes or no that is sent with a form | `ClayCheckbox` | `ClaySwitch` |
| A condition that narrows a list, on or off | `ClayChip` | `ClayTabBar`, `ClayButton` |
| Items of one kind, one under the other | `ClayListTile` in a `ClayGroup` | a `ClayCard` for each item |
| One subject with its own content and acts | `ClayCard` | cards inside cards |
| The facts of one record | `ClayDescriptionList` | `ClayTable` |
| The same facts of several records | `ClayTable`; `ClayDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `ClayCounter` | a text that jumps |
| A headline figure | `ClayStat`; two to four of them in a `Row`, all with the same parts | large text in a `ClayCard` |
| Commands on one thing | `ClayMenu` from its button; `showClayActionSheet` on a phone | `ClaySelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `showClayDialog` with a `ClayDialog` and its `ClayDialogAction`s | `showClayBottomSheet`, `showClayToast` |
| A short task or form that leaves the page in place | `showClayBottomSheet` | `ClayDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showClaySideSheet`: it is for a short look at an item |
| A short look at an item, over the page | `showClaySideSheet` | `ClayDialog` |
| A few words or one small control beside what they explain | `ClayPopover` | `ClayDialog` |
| The name of an icon | `ClayTooltip` | `ClayPopover` |
| "Saved", "Deleted" with an Undo | `showClayToast` | `ClayDialog`; `ClayBanner` |
| An answer where the act was made (Copy to Copied) | `ClaySwap` in the button | `showClayToast` |
| Something that stays true for now (offline, unpaid) | `ClayBanner` | `showClayToast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showClayToast`, `ClayDialog` |
| Rows that come and go while the list is open | `ClayAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `ClayFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `ClayArrivingText` | a new text at every piece |
| A list with nothing in it yet | `ClayStateView`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `ClayStateView` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `ClayStateView` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `ClayStateView` with an error: nothing is broken |
| A list that is loading | `ClaySkeleton` in rows as high as the real ones, so that the page doesn't jump | a `ClaySpinner` on an empty page |
| A region that is loading or has failed | `ClayStateView`, or `ClaySkeleton` in the shape of what comes | `ClaySpinner` alone |
| How far a task has come | `ClayProgressBar` | `ClayMeter` |
| How each of several pieces of work stands (a step, an upload) | `ClayWorkMark` in its row or its `ClayTimeline` | a `ClaySpinner` in every row |
| How much of a limit is used | `ClayMeter`, `ClayGauge` | `ClayProgressBar` |
| Values over time | `ClayLineChart`; `ClayAreaChart` for a running total | `ClayBarChart` with 30 bars |
| Amounts side by side | `ClayBarChart` | `ClayPieChart` |
| Shares of a whole, up to 6 | `ClayPieChart` | more shares than that: `ClayBarChart` shows them |
| A trend inside a row or a tile | `ClaySparkline` | `ClayLineChart` |
| How much of the day or the goal is done | `ClayProgressRing` with the figure in it, on a `ClayCard` in a pastel | `ClayGauge` |
| Something to be ticked off | `ClayListTile` with a `ClayCheckbox` as `trailing:`; a press on the row ticks it too | `ClaySwitch`: that is a setting |
| What kind of thing a row is | `ClayIconTile` with its `tint:` as `leading:` of the `ClayListTile` | a coloured row |
| How something stands (paid, late) | `ClayTag` with a `tone:` | coloured text |
| A setting with its switch | `ClayListTile` with a `ClaySwitch` as `trailing:`, in a `ClayGroup` | `ClaySwitch` set beside a text by hand |
| A setting that opens a page | `ClayListTile` with its answer in `trailingText:` | the answer joined to the title |
| Fields of a form | `ClayForm` round a `Column` with `ClaySpacing.roomy` between them; `ClayFormField` round a control without a name | labels written by hand |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Claymorphism's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `RawButton` is a press area that draws nothing: it works
with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `AnimatedClaySurface` draws
the clay, and moves by itself when it is lifted, pressed or focused. For what else moves, `theme.motion` has
Claymorphism's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `ClayApp`. The parts' own words and the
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
extend `ClayLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `ClayApp`:

```dart
import 'package:flutter/foundation.dart' show SynchronousFuture;

class AppTexts extends ClayLocalizations {
  AppTexts(super.locale) : super.forLocale();

  @override
  String get chooseFilesLabel => 'Browse';
}

class AppTextsDelegate extends LocalizationsDelegate<ClayLocalizations> {
  const AppTextsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<ClayLocalizations> load(Locale locale) =>
      SynchronousFuture(AppTexts(locale));

  @override
  bool shouldReload(AppTextsDelegate old) => false;
}
```

## What makes a screen Claymorphism

Each rule has a way to check it.

1. **Up, flat or hollow.** What can be pressed or taken up stands up from the page (`ClayCard`, `ClayGroup`, `ClayButton`).
   What is filled in is a hollow (`ClayTextField`, the groove of a switch or a ring). The page itself is flat. The parts
   have it right; build nothing that has both. *Check: point at each thing and say which of the three it is.*
2. **One coral key.** `ClayButton.filled` or `ClayIconButton.filled` is the one thing to press. Other acts are the plain
   `ClayButton`, the least of them `ClayButton.text`. An open dialog or sheet counts as a page.
   *Check: at most one filled key can be seen at a time.*
3. **Side by side alike.** Keys side by side have one height and one line of words: only the colour says which is the main
   one. *Check at 360: no key of a pair breaks into two lines.*
4. **A pastel belongs to a thing.** Each plant, person or project keeps its own `ClayTint` on every page, in its
   `ClayIconTile` or its `ClayCard`. *Check: no two pastels for one thing, and no pastel that belongs to nothing.*
5. **Words on a pastel.** On `theme.colors.tint(ClayTint.mint)` words take `theme.colors.onColor` of that same colour, on all
   else `theme.colors.text` and `theme.colors.textSecondary`. *Check in light and dark: every word on a coloured card.*
6. **No clay on clay.** No `ClayCard` stands in a `ClayCard` or in a `ClayGroup`: put a line or a space between the parts of
   one piece. *Check: follow each `ClayCard` down.*
7. **Room for the soft shadow.** `ClaySpacing.large` between pieces on a phone, `ClaySpacing.extraLarge` between columns,
   `ClaySpacing.roomy` inside a card. *Check: no shadow falls on the next piece, and no other number in a `SizedBox`, a
   `Padding` or the `spacing:` of a `Row` or `Column`.*
8. **Round, short, friendly words.** `theme.textTheme.title` for a card's name, `theme.textTheme.body` to read,
   `theme.textTheme.secondary` for a second line. *Check: no `TextStyle`, and no card with more than three lines of text.*
9. **Two columns on a computer.** From 1024 wide the cards stand beside the list and start at the same height.
   *Check at 1440: the first card and the first row's group have one upper edge.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:clay_ui/clay_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No thin outline round a piece and no line that divides the page: the relief does it.
- No gradient, no gloss, no picture behind the pieces: clay is matt.
- No grey shadow: a shadow has the colour of its clay, from the part.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of clay_ui it looks like one of them.
- [ ] The nine rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
