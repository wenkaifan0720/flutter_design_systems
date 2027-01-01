---
name: northern-lights-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the northern_lights_ui package, the Northern Lights design system: which component to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on northern_lights_ui or imports package:northern_lights_ui/northern_lights_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with northern_lights_ui

Northern Lights is neutral grey with coloured light at the edges: under the mouse, where something is pressed, and at the
lower edge of what is chosen, running or in use. The rest of the page is grey.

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
flutter pub add northern_lights_ui
```

```dart
import 'dart:math' as math;

import 'package:northern_lights_ui/northern_lights_ui.dart';

void main() => runApp(
  AuroraApp(
    title: 'Renders',
    debugShowCheckedModeBanner: false,
    theme: AuroraThemeData.light(),
    darkTheme: AuroraThemeData.dark(),
    home: const RendersPage(),
  ),
);
```

`AuroraApp` is the whole app: light and dark mode, page transitions, toasts and the texts of all components. Put no
other app widget around it. The colours of the light are `lights:` on `AuroraThemeData.light` and
`AuroraThemeData.dark`: `AuroraLights.boreal` by default, `AuroraLights.dusk`, `AuroraLights.fjord` and three more, or
an `AuroraLights` of your own. How much light there is, is `effects:` on both: `AuroraEffects.full` by default,
`AuroraEffects.quiet` for less.

Icons are `AuroraIcon(AuroraIcons.play)`.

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
      final side = math.max(20.0, (box.maxWidth - maxWidth) / 2);
      return Column(
        children: [
          Padding(
            // The bar has 20 of its own.
            padding: EdgeInsets.symmetric(horizontal: side - 20),
            child: AuroraAppBar(title: Text(title), actions: actions),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: side, vertical: 20),
              child: body,
            ),
          ),
        ],
      );
    },
  );
}

class RendersPage extends StatefulWidget {
  const RendersPage({super.key});

  @override
  State<RendersPage> createState() => _RendersPageState();
}

class _RendersPageState extends State<RendersPage> {
  final waiting = [
    ('Night ferry', 'Two minutes, for the cinema'),
    ('Rooftops', 'Forty seconds, for phones'),
    ('Interview, uncut', 'An hour, for the archive'),
  ];

  bool running = true;
  String size = '4K';
  double power = .7;

  Future<void> _stop() async {
    final sure = await showAuroraDialog<bool>(
      context: context,
      builder: (context) => AuroraDialog(
        title: const Text('Stop this render?'),
        content: const Text('What is done so far is thrown away.'),
        actions: [
          AuroraButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Go on'),
          ),
          AuroraButton(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Stop'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => running = false);
    showAuroraToast(context, const Text('The render has stopped'));
  }

  void _remove(int i) {
    final film = waiting[i];
    setState(() => waiting.removeAt(i));
    showAuroraToast(
      context,
      Text('${film.$1} is off the list'),
      actionLabel: const Text('Undo'),
      onAction: () => setState(() => waiting.insert(i, film)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AuroraTheme.of(context);
    final now = AuroraCard(
      running: running,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(
            running ? 'Rendering now' : 'Stands still',
            style: theme.textTheme.secondary.copyWith(
              color: theme.colors.inkMuted,
            ),
          ),
          Text('Harbour, the long cut', style: theme.textTheme.headline),
          const AuroraProgressBar(value: .64, semanticLabel: 'Rendered'),
          Text('Scene 14 of 22, twelve minutes left', style: theme.textTheme.body),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: AuroraButton.primary(
                  icon: AuroraIcon(
                    running ? AuroraIcons.pause : AuroraIcons.play,
                  ),
                  onPressed: () => setState(() => running = !running),
                  child: Text(running ? 'Pause' : 'Go on'),
                ),
              ),
              Expanded(
                child: AuroraButton(
                  icon: const AuroraIcon(AuroraIcons.stop),
                  onPressed: running ? _stop : null,
                  child: const Text('Stop'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    final settings = AuroraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text('For the next one', style: theme.textTheme.heading),
          AuroraField(
            labelText: 'Size',
            child: AuroraSegmentedButton<String>(
              expand: true,
              semanticLabel: 'Size',
              value: size,
              segments: const [
                AuroraSegment(value: 'HD', label: 'HD'),
                AuroraSegment(value: '4K', label: '4K'),
                AuroraSegment(value: '8K', label: '8K'),
              ],
              onChanged: (next) => setState(() => size = next),
            ),
          ),
          AuroraField(
            labelText: 'Power it may take',
            child: AuroraSlider(
              semanticLabel: 'Power it may take',
              value: power,
              onChanged: (next) => setState(() => power = next),
            ),
          ),
        ],
      ),
    );
    final list = AuroraListGroup(
      header: const Text('Waiting'),
      children: [
        if (waiting.isEmpty)
          const AuroraListTile(title: Text('Nothing waits')),
        for (final (i, (name, note)) in waiting.indexed)
          AuroraListTile(
            title: Text(name),
            subtitle: Text(note),
            trailing: AuroraIconButton.plain(
              icon: const AuroraIcon(AuroraIcons.close),
              semanticLabel: 'Take $name off the list',
              onPressed: () => _remove(i),
            ),
          ),
      ],
    );
    return AppPage(
      title: 'Renders',
      body: MediaQuery.sizeOf(context).width >= 1024
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 24,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 20,
                    children: [now, settings],
                  ),
                ),
                Expanded(child: list),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 20,
              children: [now, list, settings],
            ),
    );
  }
}
```

- Use `AppPage` for every page of the app: the bar and the body have the same margin at every width, and the bar is below
  the clock. A page without an `AuroraScaffold` around it ends in a `SafeArea` with `top: false`, above the home bar.
- The body scrolls, so it has no fixed height: a `Row` in it keeps `crossAxisAlignment: CrossAxisAlignment.start`.
- A button is beside what it is for, as in the card above, or at the end of `AuroraAppBar`, in `actions:`. A form has
  its Save button below the last field.
- Two to five main pages: `AuroraScaffold.branches` with a page for each. It is a bar on a phone, a rail on a tablet and
  a sidebar on a desktop.
- On a computer buttons are 38 high and fields 42; on a phone and a tablet buttons are 44 high and fields 46. That comes by itself. Set `device: AuroraDevice.mobile` on `AuroraApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(AuroraPageRoute<void>(builder: (context) => const RendersPage()))`. The back
  button comes by itself.
- A form is checked when it is sent: `AuroraTextField` takes a `validator:`, the fields are in Flutter's `Form` with a
  `GlobalKey<FormState>` as its key, and the button calls `form.currentState!.validate()`. Each error is then shown at
  its field.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `AuroraSegmentedButton` | `AuroraTabBar`: each tab is a section of its own |
| Two or more sections of one page | `AuroraTabBar` | `AuroraSegmentedButton` |
| The app's 2 to 5 main places | `AuroraScaffold` | `AuroraTabBar`, or a `AuroraNavigationBar` and a `AuroraNavigationRail` joined by hand |
| One of a few options in a form, each worth reading | `AuroraRadioGroup` | `AuroraSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `AuroraSelect` | `AuroraMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `AuroraCombobox` | `AuroraSelect`: too long to scan |
| Several options of a list | `AuroraCheckboxGroup`, or `AuroraTagInput` when there are many | a column of `AuroraSwitch` |
| A setting that takes effect at once | `AuroraSwitch` | `AuroraCheckbox` |
| A yes or no that is sent with a form | `AuroraCheckbox` | `AuroraSwitch` |
| A condition that narrows a list, on or off | `AuroraChip` | `AuroraTabBar`, `AuroraButton` |
| Items of one kind, one under the other | `AuroraListTile` in a `AuroraListGroup` | a `AuroraCard` for each item |
| One subject with its own content and acts | `AuroraCard` | cards inside cards |
| The facts of one record | `AuroraDescriptionList` | `AuroraTable` |
| The same facts of several records | `AuroraTable`; `AuroraDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `AuroraCounter` | a text that jumps |
| A headline figure | `AuroraStat` | large text in a `AuroraCard` |
| Commands on one thing | `AuroraMenu` from its button; `showAuroraActionSheet` on a phone | `AuroraSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `showAuroraDialog` | `showAuroraBottomSheet`, `showAuroraToast` |
| A short task or form that leaves the page in place | `showAuroraBottomSheet` | `showAuroraDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showAuroraSideSheet`: it is for a short look at an item |
| A short look at an item, over the page | `showAuroraSideSheet` | `showAuroraDialog` |
| A few words or one small control beside what they explain | `AuroraPopover` | `showAuroraDialog` |
| The name of an icon | `AuroraTooltip` | `AuroraPopover` |
| "Saved", "Deleted" with an Undo | `showAuroraToast` | `showAuroraDialog`; `AuroraBanner` |
| An answer where the act was made (Copy to Copied) | `AuroraSwap` in the button | `showAuroraToast` |
| Something that stays true for now (offline, unpaid) | `AuroraBanner` | `showAuroraToast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showAuroraToast`, `showAuroraDialog` |
| Rows that come and go while the list is open | `AuroraAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `AuroraFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `AuroraArrivingText` | a new text at every piece |
| A list with nothing in it yet | `AuroraStatusView`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `AuroraStatusView` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `AuroraStatusView` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `AuroraStatusView` with an error: nothing is broken |
| A list that is loading | `AuroraSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `AuroraSpinner` on an empty page |
| A region that is loading or has failed | `AuroraStatusView`, or `AuroraSkeleton` in the shape of what comes | `AuroraSpinner` alone |
| How far a task has come | `AuroraProgressBar` | `AuroraMeter` |
| How each of several pieces of work stands (a step, an upload) | `AuroraWorkMark` in its row or its `AuroraTimeline` | a `AuroraSpinner` in every row |
| How much of a limit is used | `AuroraMeter`, `AuroraGauge` | `AuroraProgressBar` |
| Values over time | `AuroraLineChart`; `AuroraAreaChart` for a running total | `AuroraBarChart` with 30 bars |
| Amounts side by side | `AuroraBarChart` | `AuroraDonutChart` |
| Shares of a whole, up to 6 | `AuroraDonutChart` | more shares than that: `AuroraBarChart` shows them |
| A trend inside a row or a tile | `AuroraSparkline` | `AuroraLineChart` |
| What runs now (a timer, a render, a call) | `AuroraCard(running: true)`, one on a page, with a text that says so | a coloured card, a glow of your own |
| Rows | `AuroraListGroup` with `AuroraListTile` | an `AuroraCard` with a `Column` of texts |
| A page of settings | `AuroraListGroup` for each subject, an `AuroraListTile` for each setting with an `AuroraSwitch` as `trailing:` | an `AuroraCard` for each setting |
| Fields of a form | `AuroraTextField` with its `labelText:`; any other control with a label in an `AuroraField` | a `Text` over a control |
| A state | `AuroraTag` with a word; `active: true` on `AuroraTag` for what goes on now | a coloured word |
| Other colours of light | `lights:` on `AuroraThemeData.light` and `AuroraThemeData.dark` | a colour on each component |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Northern Lights's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `RawButton` is a press area that draws nothing: it works
with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `AuroraSurface` draws the
box that an `AuroraFace` describes, and its light answers by itself to the states you pass on.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `AuroraApp`. The parts' own words and the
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
extend `DefaultRawWidgetsLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `AuroraApp`:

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

## What makes a screen Northern Lights

Each rule has a way to check it.

1. **Light means that something is happening.** Colour is at the edge of what is chosen, running or in use, and the
   components put it there. *Check: without what is chosen and what is running, the page is grey but for its main button.*
2. **Greys without a tint.** The page, the panels and the controls take their greys from the theme. *Check: no
   `Color(0x`, no `Gradient`, no coloured icon.*
3. **One main button.** `AuroraButton.primary` or `AuroraIconButton.primary` is for the main action of the page. All
   others are an `AuroraButton`, or an `AuroraButton.text` for the least important. Buttons beside each other have the
   same height and their labels on one line. *Check: at most one can be seen; an open dialog counts as a page of its own.*
4. **One running card.** `running: true` is for one `AuroraCard`, and only while something is running in it. *Check:
   stop it; the card is as grey as the others.*
5. **Text beside the light.** What is lit also says in a text what it is, for people who can't see the light or have it
   off. *Check: read the page with `AuroraEffects.plain` in the theme; every state is still clear.*
6. **One panel, not two.** No `AuroraCard` is in an `AuroraCard`, and an `AuroraListGroup` is a panel already.
   *Check: look into each panel for another one.*
7. **Text styles for their purpose.** `theme.textTheme.headline` for the title of a page, `theme.textTheme.heading` for
   that of a panel, `theme.textTheme.body` for text, `theme.textTheme.secondary` for a note, `theme.textTheme.display`
   for a large number. Text that is less important has `theme.colors.inkMuted`. *Check: no `TextStyle(`. *
8. **The same spaces everywhere.** 20 between panels and around the page, 24 between two columns, 16 in a panel, 12
   between buttons beside each other. *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.
   *
9. **A width for reading.** `AppPage` is at most 1200 wide for a page of several panels, and 760 for a form, settings or
   one list. *Check at 1440: no field is wider than 760, and no page of several panels is one narrow column beside an
   empty half.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:northern_lights_ui/northern_lights_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No glow, no coloured shadow and no gradient of your own: the components have the light.
- No picture of a sky behind the page: the background is grey.
- No title in capitals.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of northern_lights_ui it looks like one of them.
- [ ] The nine rules above, each with its check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
