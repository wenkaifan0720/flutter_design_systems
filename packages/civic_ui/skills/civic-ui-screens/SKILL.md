---
name: civic-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the civic_ui package, the Civic design system for public services: one question to a page, large type, errors said in words, answers checked before they are sent. Which part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on civic_ui or imports package:civic_ui/civic_ui.dart and any screen, form, question, application, list, settings page, dialog, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with civic_ui

Civic is made for services everyone has to use: one thing on a page, in full words and large type, on white cards over a
cool page, with one filled button that says what happens next. Nothing is there for its looks.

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
flutter pub add civic_ui lucide_icons_flutter
```

```dart
import 'package:civic_ui/civic_ui.dart';

void main() => runApp(
  const CivicApp(
    title: 'Parking permits',
    debugShowCheckedModeBanner: false,
    home: StreetPage(),
  ),
);
```

`CivicApp` is the whole app: light and dark after the device, page motion, toasts, the words of every part. Put no other
app widget around it. For the service's own colour give it
`CivicThemeData.from(action: …, brightness: Brightness.light)` as `theme:` and the same with `Brightness.dark` as
`darkTheme:`: a deep colour in light mode, a pale one in dark mode.

`CivicStyle(depth: …)` is how deep the edge under a button is, in pixels.

Icons are `Icon(LucideIcons.house)` from `package:lucide_icons_flutter/lucide_icons.dart`; most pages need none.

## A page

```dart
class StreetPage extends StatefulWidget {
  const StreetPage({super.key});

  @override
  State<StreetPage> createState() => _StreetPageState();
}

class _StreetPageState extends State<StreetPage> {
  static const zones = {
    'a': ('Zone A, the old town', '€ 120 a year. There is a waiting list.'),
    'b': ('Zone B, the harbour', '€ 80 a year.'),
    'c': ('Zone C, everywhere else', '€ 40 a year.'),
  };
  final first = FocusNode();
  String? zone;
  int tries = 0;

  @override
  void dispose() {
    first.dispose();
    super.dispose();
  }

  void _goOn() {
    if (zone case final chosen?) {
      Navigator.of(context).push(
        CivicPageRoute<void>(builder: (_) => AnswersPage(zones[chosen]!.$1)),
      );
    } else {
      setState(() => tries++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wrong = tries > 0 && zone == null;
    return CivicScaffold(
      topBar: const CivicTopBar(title: Text('Harbour City')),
      body: CivicPageBody(
        errorSummary: wrong
            ? CivicErrorSummary(
                title: const Text('There is a problem'),
                submission: tries,
                errors: [
                  CivicErrorSummaryItem(
                    text: 'Choose the zone you live in',
                    onPressed: first.requestFocus,
                  ),
                ],
              )
            : null,
        caption: const Text('Question 1 of 3'),
        action: CivicButton(onPressed: _goOn, child: const Text('Continue')),
        children: [
          CivicRadioGroup<String>(
            isPageHeading: true,
            labelText: 'Where do you live?',
            helperText: 'The zone is on the sign at the end of your street.',
            errorText: wrong ? 'Choose the zone you live in' : null,
            groupValue: zone,
            onChanged: (next) => setState(() => zone = next),
            children: [
              for (final MapEntry(key: id, value: (name, price)) in zones.entries)
                CivicRadio(
                  value: id,
                  labelText: name,
                  helperText: price,
                  focusNode: id == 'a' ? first : null,
                ),
            ],
          ),
          const SizedBox(height: CivicSpacing.s24),
          const CivicDetails(
            title: Text('I can’t find the sign'),
            child: Text(
              'Look at the letter on a parking meter near you: it is the same.',
            ),
          ),
        ],
      ),
    );
  }
}

class AnswersPage extends StatelessWidget {
  const AnswersPage(this.zone, {super.key});

  final String zone;

  @override
  Widget build(BuildContext context) => CivicScaffold(
    topBar: const CivicTopBar(title: Text('Harbour City')),
    body: CivicPageBody(
      backLink: CivicBackLink(onPressed: () => Navigator.of(context).pop()),
      title: const Text('Check your answer'),
      action: CivicButton(
        onPressed: () => Navigator.of(context).pushReplacement(
          CivicPageRoute<void>(builder: (_) => const DonePage()),
        ),
        child: const Text('Send the application'),
      ),
      children: [
        CivicSummaryList(
          rows: [
            CivicSummaryRow(
              label: 'Zone',
              value: Text(zone),
              actionLabel: 'Change',
              actionSemanticLabel: 'Change the zone',
              onActionPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ],
    ),
  );
}

class DonePage extends StatelessWidget {
  const DonePage({super.key});

  @override
  Widget build(BuildContext context) => const CivicScaffold(
    topBar: CivicTopBar(title: Text('Harbour City')),
    body: CivicPageBody(
      children: [
        CivicConfirmationPanel(
          title: Text('Application sent'),
          child: Text('Your number is HC 2041'),
        ),
        Text('We write to you within five working days.'),
      ],
    ),
  );
}
```

- `CivicPageBody` is a page that asks or tells one thing: the way back, the summary of errors, the caption, the
  heading, what it holds, and its one `action:`. In an app-sized window the act stands at the foot, on a site under the
  answer. The page scrolls by itself: put no `ListView` and no `Expanded` round it.
- A service is a row of such pages: a start page with `CivicButton.start`, one page for each question, one to check the
  answers, one that says it is done.
- An app with places has `CivicAppShell` round them: a bar at a phone's foot, a rail from 600 wide, a side navigation from
  1024. A place that lists things is a `CivicScreen` with `CivicListGroup`s.
- Another page: `Navigator.of(context).push(CivicPageRoute<void>(builder: (context) => const StreetPage()))`. On a phone
  its `CivicTopBar` takes `leading: CivicTopBar.autoLeading(context)` for the way back, on a site the page has a
  `CivicBackLink`.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `CivicSegmentedControl` | `CivicTabBar`: each tab is a section of its own |
| Two or more sections of one page | `CivicTabBar` | `CivicSegmentedControl` |
| The app's 2 to 5 main places | `CivicAppShell` | `CivicTabBar`, or a `CivicNavigationBar` and a `CivicSideNavigation` joined by hand |
| One of a few options in a form, each worth reading | `CivicRadioGroup` | `CivicSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `CivicSelect` | `CivicMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `CivicCombobox` | `CivicSelect`: too long to scan |
| Several options of a list | `CivicCheckboxGroup`, or `CivicMultiSelect` when there are many | a column of `CivicSwitch` |
| A setting that takes effect at once | `CivicSwitch` | `CivicCheckbox` |
| A yes or no that is sent with a form | `CivicCheckbox` | `CivicSwitch` |
| A condition that narrows a list, on or off | `CivicChip` | `CivicTabBar`, `CivicButton` |
| Items of one kind, one under the other | `CivicListRow` in a `CivicSummaryCard` | a `CivicSummaryCard` for each item |
| One subject with its own content and acts | `CivicSummaryCard` | cards inside cards |
| The facts of one record | `CivicSummaryList` in a `CivicSummaryCard` | `CivicTable` |
| The same facts of several records | `CivicTable`, also to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `CivicCounter` | a text that jumps |
| A headline figure | `CivicKeyFigure` | large text in a `CivicSummaryCard` |
| Commands on one thing | `CivicMenu` from its button; `showCivicActionSheet` on a phone | `CivicSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `CivicDialog` | `showCivicBottomSheet`, `CivicToast.show` |
| A short task or form that leaves the page in place | `showCivicBottomSheet` | `CivicDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showCivicSideSheet`: it is for a short look at an item |
| A short look at an item, over the page | `showCivicSideSheet` | `CivicDialog` |
| A few words or one small control beside what they explain | `CivicPopover` | `CivicDialog` |
| The name of an icon | `CivicTooltip` | `CivicPopover` |
| "Saved", "Deleted" with an Undo | `CivicToast.show` | `CivicDialog`; `CivicNotificationBanner` |
| An answer where the act was made (Copy to Copied) | `CivicSwap` in the button | `CivicToast.show` |
| Something that stays true for now (offline, unpaid) | `CivicNotificationBanner` over the page's heading | `CivicToast` |
| What is wrong with a field | `errorText:` of its `CivicTextField`, and the same words in the `CivicErrorSummary` on top | `CivicToast`, `CivicDialog` |
| Rows that come and go while the list is open | `CivicAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `CivicFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `CivicArrivingText` | a new text at every piece |
| A list with nothing in it yet | `CivicEmptyState`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `CivicEmptyState` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `CivicEmptyState` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `CivicEmptyState` with an error: nothing is broken |
| A list that is loading | `CivicSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `CivicSpinner` on an empty page |
| A region that is loading or has failed | `CivicEmptyState`, or `CivicSkeleton` in the shape of what comes | `CivicSpinner` alone |
| How far a task has come | `CivicProgressBar` | `CivicMeter` |
| How each of several pieces of work stands (a step, an upload) | `CivicWorkMark` in its row or its `CivicTimeline` | a `CivicSpinner` in every row |
| How much of a limit is used | `CivicMeter`, `CivicGauge` | `CivicProgressBar` |
| Values over time | `CivicLineChart`; `CivicAreaChart` for a running total | `CivicBarChart` with 30 bars |
| Amounts side by side | `CivicBarChart` | `CivicPieChart` |
| Shares of a whole, up to 6 | `CivicPieChart` | more shares than that: `CivicBarChart` shows them |
| A trend inside a row or a tile | `CivicSparkline` | `CivicLineChart` |
| A question with up to 7 answers | `CivicRadioGroup` with `isPageHeading: true`, alone on its page | `CivicSelect`: it hides them |
| A question that is answered in words | `CivicTextField` with `isPageHeading: true`, as long as its answer by `widthInCharacters:` | a field as wide as the page |
| A date that one knows (a birthday, a date on a letter) | `CivicDateInput`: three boxes | `CivicDatePicker`: it is for a day to be found |
| Thousands of rows, or cells that people select, copy and type in as in a spreadsheet | `CivicDataGrid` | `CivicTable` with a field in every cell |
| The answers before they are sent | `CivicSummaryList` with a Change at each `CivicSummaryRow` | sending at once |
| That it is done | `CivicConfirmationPanel` on a page of its own | `CivicToast` |
| Help that few need | `CivicDetails` under the answer | `CivicTooltip` |
| What must not be missed (a fine, a last day) | `CivicWarning` in the text | `CivicToast` |
| Going to another page | `CivicLink` | `CivicButton.secondary` |
| How something stands (sent, late) | `CivicTag` with a `tone:` | coloured text |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Civic's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `RawButton` is a press area that draws nothing: it works
with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `CivicSurface` draws the
surface of a button with its edge, pressed down, or yellow with the keyboard focus. For what else moves, `theme.motion`
has Civic's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `CivicApp`. The parts' own words and the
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
extend `CivicLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `CivicApp`:

```dart
import 'package:flutter/foundation.dart' show SynchronousFuture;

class AppTexts extends CivicLocalizations {
  AppTexts(super.locale) : super.forLocale();

  @override
  String get pictureMissingLabel => 'No picture';
}

class AppTextsDelegate extends LocalizationsDelegate<CivicLocalizations> {
  const AppTextsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CivicLocalizations> load(Locale locale) =>
      SynchronousFuture(AppTexts(locale));

  @override
  bool shouldReload(AppTextsDelegate old) => false;
}
```

## What makes a screen Civic

Each rule has a way to check it.

1. **One thing to a page.** A page asks one question or says one thing, and its largest words are that question.
   *Check: say what the page is for in one sentence without "and".*
2. **One filled button.** `CivicButton` says what happens next: Continue, Send the application. Another act is
   `CivicButton.secondary`, of the same height, or a `CivicLink`. *Check: at most one filled button can be seen at a time.*
3. **The button always works.** An answer that is missing is told after the press: first in the `CivicErrorSummary` on top,
   then at its field. *Check: no `CivicButton` gets `onPressed: null`.*
4. **An error says what to do.** "Enter your postcode", not "Invalid input", and the same words in both places. No "please",
   no "oops". *Check: read each error alone; one knows what to type.*
5. **Everyday words, whole sentences.** Short ones, no abbreviations, no words of the office. A heading is a question or a
   plain name. *Check: read the page aloud to somebody who doesn't know the service.*
6. **What is underlined goes somewhere.** A link opens a page, a button does something. *Check: no `CivicLink` saves, sends
   or deletes; no underline on other words.*
7. **Check, then send, then a receipt.** Nothing is sent before the reader has seen all answers and could change each. The
   last page gives a number and says what comes next. *Check: walk from the first question to the end.*
8. **Large type, few sizes.** One `context.civicText.headingXL` to a page, `context.civicText.headingM` for a part of it,
   `context.civicText.body` for all else, `context.civicText.bodySmall` for a help text. *Check: no `TextStyle`, no smaller print.*
9. **One narrow column.** Text and questions keep to the reading column of `CivicPageBody` on every screen, with nothing
   beside them. *Check at 1440: the room on the right is empty.*
10. **Its own distances.** `CivicSpacing.s16` between paragraphs, `CivicSpacing.s24` between fields, `CivicSpacing.s32`
    before an act, `CivicSpacing.s48` between sections. *Check: no other number in a `SizedBox`, a `Padding` or the
    `spacing:` of a `Row` or `Column`.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:civic_ui/civic_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No picture, no icon and no colour that carries no fact.
- No text that stands in an empty field in place of its label.
- No progress in per cent for a form: "Question 1 of 3" is enough.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of civic_ui it looks like one of them.
- [ ] The ten rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
