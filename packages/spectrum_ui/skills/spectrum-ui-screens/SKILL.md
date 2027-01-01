---
name: spectrum-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the spectrum_ui package, the Spectrum design system: which part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on spectrum_ui or imports package:spectrum_ui/spectrum_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with spectrum_ui

Spectrum is a frame for people's work: grey ground, white panels with round corners, black headings. Pills decide, square
boxes are tools, and colour is left to what people make in the app.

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
flutter pub add spectrum_ui
```

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

void main() => runApp(
  SpectrumApp(
    title: 'Harbour film',
    debugShowCheckedModeBanner: false,
    theme: SpectrumThemeData.light(),
    darkTheme: SpectrumThemeData.dark(),
    home: const ClipsPage(),
  ),
);
```

`SpectrumApp` is the whole app: light and dark after the device, page motion, toasts, the words of every part. Put no other
app widget around it. The accent is one of the look's hues, `SpectrumThemeData.light(accent: SpectrumHue.indigo)`, or a
brand's own, `SpectrumThemeData.light(accentColor: …)`; the same for `SpectrumThemeData.dark`.

Icons are `SpectrumIcon(SpectrumIcons.edit)`.

## A page

```dart
class ClipsPage extends StatefulWidget {
  const ClipsPage({super.key});

  @override
  State<ClipsPage> createState() => _ClipsPageState();
}

class _ClipsPageState extends State<ClipsPage> {
  final clips = [
    ('Boats at dawn', '0:42, two takes', SpectrumTone.positive, 'Cut'),
    ('The harbour master', '3:10, sound is thin', SpectrumTone.notice, 'Check'),
    ('Crane from below', '0:18', SpectrumTone.positive, 'Cut'),
    ('Rain on the pier', '1:05, no sound', SpectrumTone.neutral, 'New'),
  ];

  final chosen = <String>{};

  Future<void> _delete() async {
    final sure = await showSpectrumAlert(
      context: context,
      builder: (context) => SpectrumAlertDialog(
        title: const Text('Delete these clips?'),
        content: Text('${chosen.length} leave the film and the folder.'),
        actionLabel: 'Delete',
        cancelLabel: 'Keep',
        variant: SpectrumAlertVariant.destructive,
      ),
    );
    if (sure != true || !mounted) return;
    setState(() {
      clips.removeWhere((clip) => chosen.contains(clip.$1));
      chosen.clear();
    });
    showSpectrumToast(
      context,
      const Text('Clips deleted'),
      variant: SpectrumToastVariant.positive,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = SpectrumTheme.of(context);
    final list = SpectrumList(
      semanticLabel: 'Clips',
      children: [
        for (final (name, note, tone, state) in clips)
          SpectrumListTile(
            title: Text(name),
            description: Text(note),
            trailing: Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: SpectrumStatusLight(tone: tone, child: Text(state)),
            ),
            isSelected: chosen.contains(name),
            onSelectedChanged: (on) =>
                setState(() => on ? chosen.add(name) : chosen.remove(name)),
          ),
      ],
    );
    final about = SpectrumCard(
      variant: SpectrumCardVariant.secondary,
      title: const Text('About this film'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            'Five minutes about a harbour that wakes up. First cut on Friday.',
            style: theme.textTheme.body.m,
          ),
          const SpectrumProgressBar(value: .6, labelText: 'Cut'),
        ],
      ),
    );
    return SpectrumActionBar(
      count: chosen.length,
      label: (count) => '$count chosen',
      onClear: () => setState(chosen.clear),
      actions: [
        SpectrumActionButton(
          quiet: true,
          icon: const SpectrumIcon(SpectrumIcons.delete),
          onPressed: _delete,
          child: const Text('Delete'),
        ),
      ],
      child: CustomScrollView(
        slivers: [
          SpectrumSliverAppBar(
            title: 'Harbour film',
            actions: [
              SpectrumButton(
                variant: SpectrumButtonVariant.accent,
                onPressed: () =>
                    showSpectrumToast(context, const Text('A link is copied')),
                child: const Text('Share'),
              ),
            ],
          ),
          SpectrumSliverPage(
            sliver: SliverToBoxAdapter(
              child: MediaQuery.sizeOf(context).width >= 1024
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 24,
                      children: [
                        Expanded(flex: 2, child: list),
                        Expanded(child: about),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 24,
                      children: [list, about],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
```

- A page that scrolls is a `CustomScrollView`: `SpectrumSliverAppBar`, whose name stands large and goes up into the bar, then
  `SpectrumSliverPage` with the page's margins. Both hold a page to 1200; give both `maxWidth: 760` for a form, settings
  or one list.
- Because the page scrolls, its height has no end: a `Row` in it keeps `crossAxisAlignment: CrossAxisAlignment.start`.
- The act stands at the end of `SpectrumSliverAppBar`, in `actions:`; a form has it under its last field. Tools for the work stand in a
  `SpectrumToolbar` over it.
- Two to five main places: `SpectrumScaffold.branches` with a page for each. It is a bar on a phone, a column of icons from
  600, with names from 1000.
- Another page: `Navigator.of(context).push(SpectrumPageRoute<void>(builder: (context) => const ClipsPage()))`. The bar shows
  its way back by itself.
- A form is checked when it is sent: `SpectrumTextField` takes a `validator:`, the fields stand in Flutter's `Form`
  with a `GlobalKey<FormState>` as its key, and the button calls `form.currentState!.validate()`. What is wrong then
  stands at its field.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `SpectrumSegmentedControl` | `SpectrumTabs`: each tab is a section of its own |
| Two or more sections of one page | `SpectrumTabs` | `SpectrumSegmentedControl` |
| The app's 2 to 5 main places | `SpectrumScaffold` | `SpectrumTabs`, or a `SpectrumNavigationBar` and a `SpectrumSideNavigation` joined by hand |
| One of a few options in a form, each worth reading | `SpectrumRadioGroup` | `SpectrumPicker`: it hides them |
| One of about 5 to 15 fixed options in a form | `SpectrumPicker` | `SpectrumMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `SpectrumComboBox` | `SpectrumPicker`: too long to scan |
| Several options of a list | `SpectrumCheckboxGroup`, or `SpectrumTagInput` when there are many | a column of `SpectrumSwitch` |
| A setting that takes effect at once | `SpectrumSwitch` | `SpectrumCheckbox` |
| A yes or no that is sent with a form | `SpectrumCheckbox` | `SpectrumSwitch` |
| A condition that narrows a list, on or off | `SpectrumTag` | `SpectrumTabs`, `SpectrumButton` |
| Conditions that people put together, each a field, a comparison and a value | `SpectrumFilterEditor` | a `showSpectrumDialog` with a field for every fact |
| Items of one kind, one under the other | `SpectrumListTile` in a `SpectrumList` | a `SpectrumCard` for each item |
| One subject with its own content and acts | `SpectrumCard` | cards inside cards |
| The facts of one record | `SpectrumLabeledValue` | `SpectrumTable` |
| The same facts of several records | `SpectrumDataTable` with its `SpectrumDataTableController`; on a phone a `SpectrumList` | a `SpectrumCard` for each record |
| A figure that changes while it is read | `SpectrumCounter` | a text that jumps |
| A headline figure | `SpectrumStat` | large text in a `SpectrumCard` |
| Commands on one thing | `SpectrumMenu` from its button; `showSpectrumActionSheet` on a phone | `SpectrumPicker`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `showSpectrumDialog` | `showSpectrumBottomSheet`, `showSpectrumToast` |
| A short task or form that leaves the page in place | `showSpectrumBottomSheet` | `showSpectrumDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showSpectrumSideSheet`: it is for a short look at an item |
| A short look at an item, over the page | `showSpectrumSideSheet` | `showSpectrumDialog` |
| A few words or one small control beside what they explain | `SpectrumPopover` | `showSpectrumDialog` |
| The name of an icon | `SpectrumTooltip` | `SpectrumPopover` |
| "Saved", "Deleted" with an Undo | `showSpectrumToast` | `showSpectrumDialog`; `SpectrumInlineAlert` |
| An answer where the act was made (Copy to Copied) | `SpectrumSwap` in the button | `showSpectrumToast` |
| Something that stays true for now (offline, unpaid) | `SpectrumInlineAlert` | `showSpectrumToast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showSpectrumToast`, `showSpectrumDialog` |
| Rows that come and go while the list is open | `SpectrumAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `SpectrumFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `SpectrumArrivingText` | a new text at every piece |
| A list with nothing in it yet | `SpectrumIllustratedMessage`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `SpectrumIllustratedMessage` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `SpectrumIllustratedMessage` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `SpectrumIllustratedMessage` with an error: nothing is broken |
| A list that is loading | `SpectrumSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `SpectrumProgressCircle` on an empty page |
| A region that is loading or has failed | `SpectrumIllustratedMessage`, or `SpectrumSkeleton` in the shape of what comes | `SpectrumProgressCircle` alone |
| How far a task has come | `SpectrumProgressBar` | `SpectrumMeter` |
| How each of several pieces of work stands (a step, an upload) | `SpectrumWorkMark` in its row or its `SpectrumTimeline` | a `SpectrumProgressCircle` in every row |
| How much of a limit is used | `SpectrumMeter`, `SpectrumGauge` | `SpectrumProgressBar` |
| Values over time | `SpectrumLineChart`; `SpectrumAreaChart` for a running total | `SpectrumBarChart` with 30 bars |
| Amounts side by side | `SpectrumBarChart` | `SpectrumDonutChart` |
| Shares of a whole, up to 6 | `SpectrumDonutChart` | more shares than that: `SpectrumBarChart` shows them |
| A trend inside a row or a tile | `SpectrumSparkline` | `SpectrumLineChart` |
| What decides something (save, share, next) | `SpectrumButton`, the pill | `SpectrumActionButton` |
| A tool that works on what is on the page | `SpectrumActionButton`, the box; `quiet: true` in a bar of many | `SpectrumButton` |
| Something to do with rows that are chosen | `SpectrumActionBar` round the list, with `isSelected:` on each `SpectrumListTile` | a menu on each row |
| Thousands of rows, or cells that people select, copy and type in as in a spreadsheet | `SpectrumDataGrid` | `SpectrumDataTable` with a field in every cell |
| How a thing stands | `SpectrumStatusLight` in a list; `SpectrumBadge` once on a card | a coloured row |
| A question that must be answered | `showSpectrumAlert` with a `SpectrumAlertDialog` | `showSpectrumDialog` |
| Fields of a form | `SpectrumForm` round `SpectrumTextField`; names at the side in a wide window with `labelPosition:` | a `Text` over a control |
| Settings of a thing beside the work | `SpectrumSideSheet`, or fields in a `SpectrumCard` at the end | a page of its own |
| A picture people made | `preview:` of a `SpectrumCard` | a picture as the page's ground |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Adobe Spectrum's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `RawButton` is a press area that draws nothing: it works
with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `SpectrumSurface` draws the
box that a `SpectrumFace` describes, with its focus ring, and fades to a new one by itself.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `SpectrumApp`. The parts' own words and the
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
extend `DefaultRawWidgetsLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `SpectrumApp`:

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

## What makes a screen Adobe Spectrum

Each rule has a way to check it.

1. **Grey frame, coloured work.** Ground, panels and tools are grey, white and black. *Check: cover people's pictures and the
   one accent button; what is left has no colour but tones.*
2. **One accent button.** `SpectrumButtonVariant.accent` is what the page is for. The next is
   `SpectrumButtonVariant.primary`, black, then `SpectrumButtonVariant.secondary`. *Check: at most one accent; an open dialog
   counts as a page of its own.*
3. **Pills decide, boxes are tools.** *Check: read each button; if it changes what lies on the page, it is a
   `SpectrumActionButton`.*
4. **A tone says one thing.** `SpectrumTone.positive` is done, `SpectrumTone.notice` asks for care, `SpectrumTone.negative`
   is wrong, `SpectrumTone.informative` tells. Each comes with a word. *Check: no tone stands there because a page looked
   grey.*
5. **Tools don't jump.** A tool that can't be used now is grey in its place. *Check: choose something; no other tool moves.*
6. **One size in a row.** `SpectrumSize.m` everywhere; a dense panel is `SpectrumSize.s` as a whole. *Check: no two sizes
   beside each other.*
7. **No panel in a panel.** A `SpectrumList` has its frame already; inside a `SpectrumCard` it is `quiet: true`. *Check:
   follow each panel down.*
8. **Text styles by role.** `theme.textTheme.title.m` for a part's name, `theme.textTheme.body.m` to read,
   `theme.textTheme.detail.m` for small labels. Quieter words take `theme.colors.subdued`. *Check: no `TextStyle(`.*
9. **Its own distances.** 12 in a panel, 24 between panels, 8 between tools. *Check: no other number in a `SizedBox`, a
   `Padding` or the `spacing:` of a `Row` or `Column`.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:spectrum_ui/spectrum_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No `SpectrumButtonVariant.genai` or `SpectrumButtonVariant.premium` for an act that is neither.
- No shadow on what lies on the page: only what floats has one.
- No name, sign or picture of the company: this is a look after its open system.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of spectrum_ui it looks like one of them.
- [ ] The nine rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
