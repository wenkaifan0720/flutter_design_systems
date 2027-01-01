---
name: appliance-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the appliance_ui package, the Appliance design system: moulded plastic keys, indicator lamps, knobs and recessed displays. Which part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on appliance_ui or imports package:appliance_ui/appliance_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with appliance_ui

Appliance is a well-made household device: a housing of warm grained plastic, smooth plates let into it, keys that go
down under a press, small lamps, and displays behind glass. One orange key does what the page is for.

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
flutter pub add appliance_ui lucide_icons_flutter
```

```dart
import 'package:appliance_ui/appliance_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() => runApp(
  const ApplianceApp(
    title: 'Heating',
    debugShowCheckedModeBanner: false,
    home: HeatingPage(),
  ),
);
```

`ApplianceApp` is the whole app: light and dark after the device, the housing behind every page, page motion, toasts, the
words of every part. Put no other app widget around it. For a brand colour give it two themes:
`ApplianceThemeData.from(brightness: Brightness.light, signal: …)` as `theme:` and the same with `Brightness.dark`
as `darkTheme:`. The colour fills the main key and the lamps; the plastic stays.

`ApplianceStyle(depth: …)` is how high a part stands: 1 as Appliance is drawn, 0 level.

Icons are `Icon(LucideIcons.plus)`, from the import above.

## A page

```dart
class HeatingPage extends StatefulWidget {
  const HeatingPage({super.key});

  @override
  State<HeatingPage> createState() => _HeatingPageState();
}

class _HeatingPageState extends State<HeatingPage> {
  int place = 0;
  String program = 'comfort';
  double target = 21;
  final warm = <String>{'Living room', 'Bathroom'};

  Future<void> _airOut() async {
    final sure = await showApplianceDialog<bool>(
      context: context,
      builder: (context) => ApplianceDialog(
        title: const Text('Air the rooms?'),
        content: const Text('The heating rests for ten minutes.'),
        actions: [
          ApplianceButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not now'),
          ),
          ApplianceButton.filled(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Air'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    showApplianceToast(context, 'The heating rests until 14:10');
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 1024;
    final phone = width < 600;
    final air = ApplianceButton.filled(
      icon: const Icon(LucideIcons.wind),
      onPressed: _airOut,
      child: const Text('Air the rooms'),
    );
    final now = AppliancePanel(
      child: Column(
        children: [
          const ApplianceGauge(
            value: 20.5,
            min: 10,
            max: 30,
            label: 'Living room, °C',
          ),
          ApplianceKnob<String>(
            semanticLabel: 'Program',
            value: program,
            onChanged: (next) => setState(() => program = next),
            options: const [
              ApplianceKnobOption(value: 'off', label: Text('Off')),
              ApplianceKnobOption(value: 'eco', label: Text('Eco')),
              ApplianceKnobOption(value: 'comfort', label: Text('Comfort')),
              ApplianceKnobOption(value: 'boost', label: Text('Boost')),
            ],
          ),
          ApplianceField(
            labelText: 'Target: ${target.round()} °C',
            child: ApplianceSlider(
              semanticLabel: 'Target',
              value: target,
              min: 15,
              max: 25,
              divisions: 10,
              onChanged: (next) => setState(() => target = next),
            ),
          ),
          if (!phone) ...[const SizedBox(height: ApplianceSpacing.large), air],
        ],
      ),
    );
    final rooms = ApplianceListGroup(
      header: const Text('Rooms'),
      children: [
        for (final (room, degrees) in const [
          ('Living room', '20.5 °C'),
          ('Bathroom', '22 °C'),
          ('Bedroom', '17 °C'),
          ('Hall', '16.5 °C'),
        ])
          ApplianceListTile(
            leading: ApplianceLamp(lit: warm.contains(room)),
            title: Text(room),
            subtitle: Text(degrees),
            trailing: ApplianceSwitch(
              semanticLabel: room,
              value: warm.contains(room),
              onChanged: (on) => setState(
                () => on ? warm.add(room) : warm.remove(room),
              ),
            ),
          ),
      ],
    );
    return ApplianceScaffold(
      selectedIndex: place,
      onSelected: (next) => setState(() => place = next),
      destinations: const [
        ApplianceDestination(
          icon: Icon(LucideIcons.thermometer),
          label: Text('Heating'),
        ),
        ApplianceDestination(
          icon: Icon(LucideIcons.lightbulb),
          label: Text('Lights'),
        ),
        ApplianceDestination(
          icon: Icon(LucideIcons.settings),
          label: Text('Settings'),
        ),
      ],
      body: ApplianceScreen(
        topBar: const ApplianceAppBar(title: Text('Heating')),
        footer: phone ? air : null,
        body: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: ApplianceSpacing.large,
                children: [
                  Expanded(child: now),
                  Expanded(child: rooms),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: ApplianceSpacing.extraLarge,
                children: [now, rooms],
              ),
      ),
    );
  }
}
```

- `ApplianceScaffold` is the app's frame: its places are a strip of keys on a phone, a rail from 600 wide and a side
  panel from 1024. `ApplianceScaffold.branches` keeps each place's own pages. One act that belongs to every place (add,
  write) is its `action:`, an `ApplianceShellAction`.
- `ApplianceScreen` is every page. Its body scrolls by itself, in the page's margins and at most 1200 wide: put no
  `ListView` and no `Expanded` round it. For a list of hundreds of rows set `scroll: false` on `ApplianceScreen` and give it a
  `ListView.builder`. A page that is one form takes `maxWidth: 760`.
- The page's main key stands on the panel it works for, as its last control. On a phone alone it stands in the `footer:`
  of `ApplianceScreen`, under the thumb. In a form it stands under the last field. A page that is only looked through has
  none.
- `ApplianceKnob` keeps room for its words all round it: put no gap between it and what stands over or under it.
- On a computer controls are 40 high and rows of a menu 36; on a phone and a tablet controls are 48 high and rows of a menu 44. That comes by itself. Set `device: ApplianceDevice.mobile` on `ApplianceApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(AppliancePageRoute<void>(builder: (context) => const HeatingPage()))`. Its
  `ApplianceAppBar` takes `leading: ApplianceAppBar.autoLeading(context)` for the way back.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `ApplianceSegmentedButton` | `ApplianceKnob` |
| Two or more sections of one page | `ApplianceTabBar` | `ApplianceSegmentedButton` |
| The app's 2 to 5 main places | `ApplianceScaffold` | `ApplianceTabBar`, or a `ApplianceNavigationBar` and a `ApplianceSideNavigation` joined by hand |
| One of a few options in a form, each worth reading | `ApplianceRadio` | `ApplianceSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `ApplianceSelect` | `ApplianceMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `ApplianceCombobox` | `ApplianceSelect`: too long to scan |
| Several options of a list | `ApplianceCheckboxGroup`, or `ApplianceTagInput` when there are many | a column of `ApplianceSwitch` |
| A setting that takes effect at once | `ApplianceSwitch` | `ApplianceCheckbox` |
| A yes or no that is sent with a form | `ApplianceCheckbox` | `ApplianceSwitch` |
| A condition that narrows a list, on or off | `ApplianceChip` | `ApplianceTabBar`, `ApplianceButton` |
| Items of one kind, one under the other | `ApplianceListTile` in a `ApplianceListGroup` | a `AppliancePanel` for each item |
| One subject with its own content and acts | `AppliancePanel` | cards inside cards |
| The facts of one record | `ApplianceDescriptionList` | `ApplianceTable` |
| The same facts of several records | `ApplianceTable`; `ApplianceDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `ApplianceCounter` | a text that jumps |
| A headline figure | `ApplianceStat` | large text in a `AppliancePanel` |
| Commands on one thing | `ApplianceMenu` from its button; `showApplianceActionSheet` on a phone | `ApplianceSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `showApplianceDialog` with an `ApplianceDialog`; `isDestructiveAction: true` on its `ApplianceButton.filled` where something is lost | `showApplianceBottomSheet`, `showApplianceToast` |
| A short task or form that leaves the page in place | `showApplianceBottomSheet` | `ApplianceDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showApplianceSideSheet`: it is for a short look at an item |
| A short look at an item, over the page | `showApplianceSideSheet` | `ApplianceDialog` |
| A few words or one small control beside what they explain | `AppliancePopover` | `ApplianceDialog` |
| The name of an icon | `ApplianceTooltip` | `AppliancePopover` |
| "Saved", "Deleted" with an Undo | `showApplianceToast` | `ApplianceDialog`; `ApplianceBanner` |
| An answer where the act was made (Copy to Copied) | `ApplianceSwap` in the button | `showApplianceToast` |
| Something that stays true for now (offline, unpaid) | `ApplianceBanner` | `showApplianceToast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showApplianceToast`, `ApplianceDialog` |
| Rows that come and go while the list is open | `ApplianceAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `ApplianceFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `ApplianceArrivingText` | a new text at every piece |
| A list with nothing in it yet | `ApplianceEmptyState`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `ApplianceEmptyState` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `ApplianceEmptyState` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `ApplianceStatusView` with an error: nothing is broken |
| A list that is loading | `ApplianceSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `ApplianceProgressRing` on an empty page |
| A region that is loading or has failed | `ApplianceStatusView`, or `ApplianceSkeleton` in the shape of what comes | `ApplianceProgressRing` alone |
| How far a task has come | `ApplianceProgressBar` | `ApplianceMeter` |
| How each of several pieces of work stands (a step, an upload) | `ApplianceWorkMark` in its row or its `ApplianceTimeline` | a `ApplianceProgressRing` in every row |
| How much of a limit is used | `ApplianceMeter`, `ApplianceGauge` | `ApplianceProgressBar` |
| Values over time | `ApplianceLineChart`; `ApplianceAreaChart` for a running total | `ApplianceBarChart` with 30 bars |
| Amounts side by side | `ApplianceBarChart` | `ApplianceDonutChart` |
| Shares of a whole, up to 6 | `ApplianceDonutChart` | more shares than that: `ApplianceBarChart` shows them |
| A trend inside a row or a tile | `ApplianceSparkline` | `ApplianceLineChart` |
| One of 3 to 6 fixed settings that a device would have a dial for (a program, a mode, a speed) | `ApplianceKnob`, one to a page | `ApplianceSelect`: it hides them |
| A small whole number (guests, copies, minutes) | `ApplianceStepper`: two keys and a window between them | `ApplianceSlider` |
| An amount that is felt more than typed (volume, warmth) | `ApplianceSlider` in an `ApplianceField` | `ApplianceTextField` |
| Whether something is on or at work, only shown | `ApplianceLamp` before the words that say it | a coloured dot, or a lamp without words |
| How something stands (paid, late, ready) | `ApplianceTag` with a `tone:` | coloured text |
| A setting with its switch | `ApplianceListTile` with an `ApplianceSwitch` as `trailing:`, in an `ApplianceListGroup` | `ApplianceSwitch` set beside a text by hand |
| A setting that opens a page | `ApplianceListTile` with its answer as a `Text` in `trailing:` and `showChevron: true` | the answer joined to the title |
| Fields of a form | `ApplianceForm` round a `Column` with `ApplianceSpacing.regular` between them; `ApplianceTextFormField` for text that is checked, `ApplianceField` round a control without a name | labels written by hand |
| A day in a form | `ApplianceDateField` among text fields | `ApplianceCalendar`: it is the open month |
| Two or more tools side by side | `ApplianceToolbar`: one recess for all | keys in a `Row` |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Appliance's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `RawButton` is a press area that draws nothing: it works
with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `AnimatedApplianceSurface`
draws a key, up or down, with the light of the keyboard focus, and moves from one to the other by itself. For what else
moves, `theme.motion` has Appliance's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a
curve of one. [references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one
whole, and what each of these takes.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `ApplianceApp`. The parts' own words and the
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
extend `ApplianceLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `ApplianceApp`:

```dart
import 'package:flutter/foundation.dart' show SynchronousFuture;

class AppTexts extends ApplianceLocalizations {
  AppTexts(super.locale) : super.forLocale();

  @override
  String get chooseFileLabel => 'Browse';
}

class AppTextsDelegate extends LocalizationsDelegate<ApplianceLocalizations> {
  const AppTextsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<ApplianceLocalizations> load(Locale locale) =>
      SynchronousFuture(AppTexts(locale));

  @override
  bool shouldReload(AppTextsDelegate old) => false;
}
```

## What makes a screen Appliance

Each rule has a way to check it.

1. **One orange key.** `ApplianceButton.filled` is what the page is for. Other acts are the plain `ApplianceButton`, the
   least of them `ApplianceButton.text`. An open dialog or sheet counts as a page.
   *Check: at most one `ApplianceButton.filled` can be seen at a time.*
2. **Side by side alike.** Keys side by side have one height and one line of words: only the colour says which is the main
   one. *Check at 360: no key of a pair breaks into two lines.*
3. **Read it on glass, press it as a key, find it on a plate.** A figure or a chart shows in its own display
   (`ApplianceStat`, `ApplianceGauge`, `ApplianceLineChart`), rows lie on an `ApplianceListGroup`, loose controls and
   words on an `AppliancePanel`. *Check: no large figure is a `Text`, and no words but a page's or a group's title lie on
   the bare housing.*
4. **One plate deep.** `ApplianceListGroup`, `ApplianceStat` and `ApplianceAccordion` are plates already: none stands on an
   `AppliancePanel`, and no panel on a panel. Charts and gauges have a window, no plate: they may stand on one.
   *Check: follow each `AppliancePanel` down.*
5. **Keys do not light up under a mouse.** A real key doesn't answer a hand held over it; the hand cursor says that it can
   be pressed. *Check: no `MouseRegion` that changes a colour.*
6. **A lamp says one thing.** Lit is on or at work, dark is off. Its colour is the signal, `theme.colors.ready` for done
   and `theme.colors.danger` for wrong. *Check: no `ApplianceLamp` is there for its looks, and each has words beside it.*
7. **Print by role.** `theme.textTheme.heading` for a plate's title, `theme.textTheme.body` to read,
   `theme.textTheme.secondary` for a note, `theme.textTheme.figure` for figures that line up. Capitals are for the legend
   over a group: `header:` of `ApplianceListGroup` sets them, you write normal words. *Check: no `TextStyle`, no words typed in capitals.*
8. **Its own distances.** `ApplianceSpacing.regular` inside a plate and between fields, `ApplianceSpacing.large` between
   plates side by side, `ApplianceSpacing.extraLarge` between those one under the other, `ApplianceSpacing.medium` between keys, `ApplianceSpacing.small` between a line and its note.
   *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*
9. **Plates side by side.** From 1024 wide the plates stand in two columns that start at one height; a phone has them one
   under the other, what is read before what is set. *Check at 1440: no list and no slider is as wide as the page.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:appliance_ui/appliance_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No flat coloured box, no outline round a group and no shadow of your own: every surface is moulded by its part.
- No picture of a screw, a grille or a cable drawn for decoration.
- No second bright colour beside the signal.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of appliance_ui it looks like one of them.
- [ ] The nine rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
