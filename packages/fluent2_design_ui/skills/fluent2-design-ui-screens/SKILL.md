---
name: fluent2-design-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the fluent2_design_ui package, Microsoft's Fluent 2 design system for Flutter: which part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on fluent2_design_ui or imports package:fluent2_design_ui/fluent2_design_ui.dart and any screen, form, list, table, settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed, or when a page has to look at home beside Microsoft 365.
metadata:
  install-from: package
---

# Screens with fluent2_design_ui

Fluent 2 is how Microsoft 365 looks today: white cards on a soft grey, small quiet controls, people by their faces, and the
brand's blue for the one thing a page is for. Its names here are Fluent's own.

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
flutter pub add fluent2_design_ui
```

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

void main() => runApp(
  const Fluent2App(
    title: 'Time off',
    debugShowCheckedModeBanner: false,
    home: TimeOffPage(),
  ),
);
```

`Fluent2App` is the whole app: light and dark after the device, page motion, toasts, the words of every part. Put no other
app widget around it. For a brand give it `light: Fluent2ThemeData.from(brand: …)` and
`dark: Fluent2ThemeData.from(brand: …, brightness: Brightness.dark)`: Fluent's sixteen shades are made from the one colour.
For someone who asks the system for high contrast the app changes to black, white and bright blue by itself: write nothing for
it, and take every colour from the theme.

Icons are `Fluent2Icon(Fluent2Icons.add)`. What is chosen wears the filled drawing of its icon, by the part itself.

## A page

```dart
class TimeOffPage extends StatefulWidget {
  const TimeOffPage({super.key});

  @override
  State<TimeOffPage> createState() => _TimeOffPageState();
}

class _TimeOffPageState extends State<TimeOffPage> {
  int place = 0;
  final waiting = {
    'Mara Okafor': '4 to 8 January · 5 days',
    'Theo Lindqvist': '16 January · 1 day',
    'Ines Duarte': '2 to 13 February · 10 days',
  };

  void _answer(String name, String word) {
    final days = waiting[name]!;
    setState(() => waiting.remove(name));
    showFluent2Toast(
      context,
      '$word: $name',
      actionLabel: 'Undo',
      onAction: () => setState(() => waiting[name] = days),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final requests = Fluent2ListSection(
      title: const Text('Waiting for you'),
      aside: Text('${waiting.length}'),
      rows: [
        for (final MapEntry(key: name, value: days) in waiting.entries)
          Fluent2ListItem(
            leading: Fluent2Avatar(
              name: name,
              color: Fluent2AvatarColor.colorful,
            ),
            title: Text(name),
            subtitle: Text(days),
            action: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Fluent2Spacing.xs,
              children: [
                Fluent2IconButton(
                  const Fluent2Icon(Fluent2Icons.dismiss),
                  semanticLabel: 'Decline $name',
                  onPressed: () => _answer(name, 'Declined'),
                ),
                Fluent2Button(
                  onPressed: () => _answer(name, 'Approved'),
                  child: const Text('Approve'),
                ),
              ],
            ),
          ),
      ],
    );
    final away = Fluent2ListSection(
      title: const Text('Away this week'),
      rows: [
        for (final (name, until, color, kind) in const [
          ('Aino Virtanen', 'Back on Thursday', Fluent2BadgeColor.brand, 'Holiday'),
          ('Jonas Weber', 'Back on Friday', Fluent2BadgeColor.brand, 'Holiday'),
          ('Priya Raman', 'Back tomorrow', Fluent2BadgeColor.informative, 'Course'),
        ])
          Fluent2ListItem(
            leading: Fluent2Avatar(
              name: name,
              color: Fluent2AvatarColor.colorful,
            ),
            title: Text(name),
            subtitle: Text(until),
            trailing: Fluent2LabelBadge(
              label: Text(kind),
              color: color,
              appearance: Fluent2BadgeAppearance.tint,
            ),
          ),
      ],
    );
    return Fluent2AppShell(
      header: const Text('Contoso Studio'),
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      action: Fluent2ShellAction(
        icon: const Fluent2Icon(Fluent2Icons.add),
        label: 'Ask for time off',
        accent: true,
        onPressed: (context) {},
      ),
      destinations: const [
        Fluent2NavItem(Fluent2Icon(Fluent2Icons.calendarLtr), 'Time off'),
        Fluent2NavItem(Fluent2Icon(Fluent2Icons.people), 'Team'),
        Fluent2NavItem(Fluent2Icon(Fluent2Icons.settings), 'Settings'),
      ],
      body: Fluent2Scaffold(
        topBar: const Fluent2AppBar(title: Text('Time off')),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Fluent2Spacing.xxl,
          children: [
            const Fluent2MessageBar(
              intent: Fluent2MessageIntent.warning,
              body: Text('Three of eight people are away on 6 January.'),
            ),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Fluent2Spacing.xxl,
                children: [
                  Expanded(flex: 3, child: requests),
                  Expanded(flex: 2, child: away),
                ],
              )
            else ...[
              requests,
              away,
            ],
          ],
        ),
      ),
    );
  }
}
```

- `Fluent2AppShell` is the app's frame: its places stand in a tab bar at a phone's foot, in a rail from 640 wide and in a
  pane from 1024. `Fluent2AppShell.branches` keeps each place's own pages. Its `action:` is the one act of every place.
- `Fluent2Scaffold` is every page. Its body scrolls by itself, in the page's margins and at most 1120 wide: put no `ListView`
  and no `Expanded` round it. A page that is one form keeps it in a `ConstrainedBox` of 760. For a long list set
  `scroll: false` on it and give it a `ListView.builder`.
- A page with an act of its own (Save) has it as `footer:` of its `Fluent2Scaffold`. By itself it is
  as wide as the page on a phone and as wide as its words from 600 wide: put no `Row` round it.
- Another page: `Navigator.of(context).push(Fluent2PageRoute<void>(builder: (context) => const TimeOffPage()))`. The way back
  comes by itself; `backLabel:` of its `Fluent2AppBar` names where it goes.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `Fluent2SegmentedButton` | `Fluent2TabList`: each tab is a section of its own |
| Two or more sections of one page | `Fluent2TabList` | `Fluent2SegmentedButton` |
| The app's 2 to 5 main places | `Fluent2AppShell` | `Fluent2TabList`, or a `Fluent2NavigationBar` and a `Fluent2NavigationDrawer` joined by hand |
| One of a few options in a form, each worth reading | `Fluent2RadioGroup` | `Fluent2Select`: it hides them |
| One of about 5 to 15 fixed options in a form | `Fluent2Select` | `Fluent2Menu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `Fluent2Combobox` | `Fluent2Select`: too long to scan |
| Several options of a list | `Fluent2CheckboxGroup`, or `Fluent2MultiSelect` when there are many | a column of `Fluent2Switch` |
| A setting that takes effect at once | `Fluent2Switch` | `Fluent2Checkbox` |
| A yes or no that is sent with a form | `Fluent2Checkbox` | `Fluent2Switch` |
| A condition that narrows a list, on or off | `Fluent2InteractionTag` | `Fluent2TabList`, `Fluent2Button` |
| Conditions that people put together, each a field, a comparison and a value | `Fluent2FilterEditor` | a `Fluent2Dialog` with a field for every fact |
| Items of one kind, one under the other | `Fluent2ListItem`s in the `rows:` of a `Fluent2ListSection` | a `Fluent2Card` for each item |
| One subject with its own content and acts | `Fluent2Card` | cards inside cards |
| The facts of one record | `Fluent2DescriptionList` | `Fluent2Table` |
| The same facts of several records | `Fluent2DataGrid` on a computer, `Fluent2ListItem`s on a phone | a table that scrolls sideways on a phone |
| A figure that changes while it is read | `Fluent2Counter` | a text that jumps |
| A headline figure | `Fluent2Stat` | large text in a `Fluent2Card` |
| Commands on one thing | `Fluent2Menu` from its button; `showFluent2ActionSheet` on a phone | `Fluent2Select`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `showFluent2Dialog` with a `Fluent2Dialog` | `Fluent2BottomSheet`, `showFluent2Toast` |
| A short task or form that leaves the page in place | `Fluent2Sheet.show`: from the foot of a phone, in the middle of a computer | `Fluent2Dialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `Fluent2Sheet`: it is for a short look at an item |
| A short look at an item, over the page | `showFluent2Sheet` with a `Fluent2Sheet` | `Fluent2Dialog` |
| A few words or one small control beside what they explain | `Fluent2Popover` | `Fluent2Dialog` |
| The name of an icon | `Fluent2Tooltip` | `Fluent2Popover` |
| "Saved", "Deleted" with an Undo | `showFluent2Toast` | `Fluent2Dialog`; `Fluent2MessageBar` |
| An answer where the act was made (Copy to Copied) | `Fluent2Swap` in the button | `showFluent2Toast` |
| Something that stays true for now (offline, unpaid) | `Fluent2MessageBar` | `showFluent2Toast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showFluent2Toast`, `Fluent2Dialog` |
| Rows that come and go while the list is open | `Fluent2AnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `Fluent2FollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `Fluent2ArrivingText` | a new text at every piece |
| A list with nothing in it yet | `Fluent2EmptyState`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `Fluent2EmptyState` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `Fluent2EmptyState` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `Fluent2StatusView` with an error: nothing is broken |
| A list that is loading | `Fluent2Skeleton` in rows as high as the real ones, so that the page doesn't jump | a `Fluent2Spinner` on an empty page |
| A region that is loading or has failed | `Fluent2StatusView`, or `Fluent2Skeleton` in the shape of what comes | `Fluent2Spinner` alone |
| How far a task has come | `Fluent2ProgressBar` | `Fluent2Spinner` |
| How each of several pieces of work stands (a step, an upload) | `Fluent2StatusGlyph` in its row or its `Fluent2Timeline` | a `Fluent2Spinner` in every row |
| How much of a limit is used | `Fluent2Spinner`, `Fluent2Gauge` | `Fluent2ProgressBar` |
| Values over time | `Fluent2LineChart`; `Fluent2AreaChart` for a running total | `Fluent2BarChart` with 30 bars |
| Amounts side by side | `Fluent2BarChart` | `Fluent2PieChart` |
| Shares of a whole, up to 6 | `Fluent2PieChart` | more shares than that: `Fluent2BarChart` shows them |
| A trend inside a row or a tile | `Fluent2Sparkline` | `Fluent2LineChart` |
| Thousands of rows, or cells that people select, copy and type in as in a spreadsheet | `Fluent2TableView` | `Fluent2DataGrid` with a field in every cell |
| Meetings, bookings or shifts, by days and hours | `Fluent2Schedule` | a `Fluent2Calendar` with a list under it |
| A person | `Fluent2Avatar` with `color: Fluent2AvatarColor.colorful`; `Fluent2AvatarGroup` for several | the name alone |
| What kind of thing a row is | `Fluent2IconTile` as `leading:` of the `Fluent2ListItem` | a coloured row |
| How something stands (holiday, late) | `Fluent2LabelBadge` with a `color:` and `appearance: Fluent2BadgeAppearance.tint` | coloured text |
| A number of new things | `Fluent2Badge` | `Fluent2LabelBadge` |
| An act on one row | one plain `Fluent2Button` or `Fluent2IconButton` as `action:` of the `Fluent2ListItem`, more in a `Fluent2Menu` | a blue button in every row |
| Commands on what is open or chosen | `Fluent2Toolbar` over it | buttons spread over the page |
| Fields of a form | `Fluent2Form` with `Fluent2TextFormField`s, in `Fluent2FormSection`s where they fall into groups | labels written by hand |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Fluent's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `Fluent2Pressable` makes any widget a button with
Fluent's focus ring, and gives your builder its states: `states.press.pick` chooses the colour for them. The theme has
the colours and corners of the box. For what else moves, `theme.motion` has the durations and curves.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** On a wide window the content starts at the navigation, as in Microsoft's apps, and is at most 1120 wide, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `Fluent2App`. The parts' own words and the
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
extend `Fluent2LocalizationsEn` and give `AppTextsDelegate()` to `localizationsDelegates:` of `Fluent2App`:

```dart
import 'package:flutter/foundation.dart' show SynchronousFuture;

class AppTexts extends Fluent2LocalizationsEn {
  AppTexts(super.locale) : super.forLocale();

  @override
  String get typeAMessage => 'Write to the team';
}

class AppTextsDelegate extends LocalizationsDelegate<Fluent2Localizations> {
  const AppTextsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<Fluent2Localizations> load(Locale locale) =>
      SynchronousFuture(AppTexts(locale));

  @override
  bool shouldReload(AppTextsDelegate old) => false;
}
```

## What makes a screen Fluent

Each rule has a way to check it.

1. **One blue button.** `Fluent2ButtonAppearance.primary`, or `accent: true` on the `Fluent2ShellAction`, is for the one act a
   page is for. All others are the plain `Fluent2Button`; commands among others are `Fluent2ButtonAppearance.subtle`. An open
   dialog counts as a page. *Check: at most one filled blue button can be seen at a time.*
2. **White on grey.** What belongs together stands on one white surface, a `Fluent2ListSection` or a `Fluent2Card`, and the
   page's grey is between them. No card stands in a card. *Check: every row and field lies on white.*
3. **Blue means chosen or pressable.** The open place, a link, the main act. How something stands comes through
   `Fluent2BadgeColor`. *Check: no title, figure or icon is blue for its looks.*
4. **People are faces.** Where a row is about a person their `Fluent2Avatar` leads it, in their own colour, the same on every
   page. *Check: no list of people without `Fluent2Avatar`.*
5. **Fluent's sizes of words.** `theme.subtitle2` for a section, `theme.body1` to read, `theme.caption1` for a note, and
   `theme.body1Strong` for what counts in a line. *Check: no `TextStyle`, and no word larger than the page's title.*
6. **Small icons with words.** An icon stands before a command's word, or alone in a `Fluent2IconButton` with its
   `semanticLabel:`. Filled icons only mark what is chosen. *Check: no icon stands there as an ornament.*
7. **Controls side by side are alike.** One height and one line of words; in a dialog the main act stands first on a computer
   and on top on a phone, from `Fluent2Dialog` itself. *Check at 360: no button of a pair breaks into two lines.*
8. **Say it where it belongs.** What went well is a `showFluent2Toast`, with Undo where that can be done; what stays true is
   a `Fluent2MessageBar` over the content; what is wrong with a field is its own error text. *Check: every act answers in one
   of these ways, and none in two.*
9. **Its own distances.** `Fluent2Spacing.xxl` between sections, `Fluent2Spacing.l` between fields, `Fluent2Spacing.s` between
   buttons. *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:fluent2_design_ui/fluent2_design_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No capitals for labels and no centred page: words begin at the left.
- No strong shadow under a resting card: only what floats has one.
- No clear or tinted panel for content: that material belongs to bars, menus and sheets, and the parts bring it.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of fluent2_design_ui it looks like one of them.
- [ ] The nine rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
