---
name: comic-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the comic_ui package, the Comic design system: a page of inked panels with lettered titles, balloons and captions. Which part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on comic_ui or imports package:comic_ui/comic_ui.dart and any screen, form, list, settings page, chat, dialog, menu, chart, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with comic_ui

Comic is a printed page: panels in black ink on warm paper, titles lettered by hand, dots for shade. Somebody's words stand
in a balloon that points at them, and a yellow box tells when and where.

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
flutter pub add comic_ui
```

```dart
import 'package:comic_ui/comic_ui.dart';

void main() => runApp(
  const ComicApp(
    title: 'Film Club',
    debugShowCheckedModeBanner: false,
    home: FridayPage(),
  ),
);
```

`ComicApp` is the whole app: light and dark after the device, the paper, the page's turn, toasts, the words of every part.
Put no other app widget around it. For a brand give it `ComicThemeData.from(primary: …)` as `theme:` and the same
with `brightness: Brightness.dark` as `darkTheme:`: the inks, the dots and the status colours follow from it.

`ComicStyle(depth: …)` is how thick the printed shadow is: 1 as Comic is drawn, 0 with none.

Icons are `Icon(ComicGlyphs.star)`.

## A page

```dart
class FridayPage extends StatefulWidget {
  const FridayPage({super.key});

  @override
  State<FridayPage> createState() => _FridayPageState();
}

class _FridayPageState extends State<FridayPage> {
  int place = 0;
  bool coming = false;

  void _answer() {
    setState(() => coming = !coming);
    showComicToast(context, coming ? 'A seat is yours!' : 'Maybe next time');
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final film = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ComicSpace.gap,
      children: [
        ComicSplash(
          compact: true,
          caption: 'Friday, eight o’clock',
          title: 'Giant moth',
          heroSize: wide ? null : 46,
          art: const ComicArtBand(background: 2),
          burst: ComicCoverBurst(coming ? '4' : '5', over: 'Only', under: 'seats!'),
          facts: const [('94 min', 'no break'), ('1958', 'in colour')],
        ),
        ComicButton.filled(
          expand: true,
          onPressed: _answer,
          child: Text(coming ? 'I can’t after all' : 'Keep me a seat'),
        ),
      ],
    );
    final talk = ComicPanel(
      caption: const Text('In the queue'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ComicSpace.near,
        children: [
          ComicSpeech(
            person: ComicPerson.seeded('Ada Lund'),
            text: 'Who brings the popcorn?',
          ),
          ComicSpeech(
            person: ComicPerson.seeded('Ben Osei'),
            text: 'I do. Sweet or salty?',
          ),
        ],
      ),
    );
    final crowd = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ComicSpace.near,
      children: [
        const ComicSectionHeader(Text('Who is coming')),
        ComicListSection(
          children: [
            for (final (name, brings) in const [
              ('Ada Lund', 'Brings the lamp'),
              ('Ben Osei', 'Brings popcorn'),
              ('Chloé Marchand', 'Brings two friends'),
            ])
              ComicListTile(
                leading: ComicPerson.seeded(name),
                title: Text(name),
                subtitle: Text(brings),
              ),
          ],
        ),
      ],
    );
    return ComicAppShell(
      brand: 'Film Club',
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      destinations: const [
        ComicNavItem(label: 'Friday', short: 'Friday', icon: Icon(ComicGlyphs.star)),
        ComicNavItem(label: 'Films', short: 'Films', icon: Icon(ComicGlyphs.search)),
        ComicNavItem(label: 'Club', short: 'Club', icon: Icon(ComicGlyphs.house)),
      ],
      body: ComicScaffold(
        topBar: const ComicAppBar(title: Text('This Friday')),
        maxWidth: double.infinity,
        body: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: ComicSpace.tier,
                children: [
                  Expanded(flex: 7, child: film),
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: ComicSpace.tier,
                      children: [talk, crowd],
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: ComicSpace.room,
                children: [film, talk, crowd],
              ),
      ),
    );
  }
}
```

- `ComicAppShell` is the app's frame: its places are a bar at a phone's foot, a rail from 600 wide and the masthead from
  1024. `ComicAppShell.branches` keeps each place's own pages. One act that belongs to every place is its `action:`, a
  `ComicAppAction`.
- `ComicScaffold` is every page. Its body scrolls by itself, in the page's margins: put no `ListView` and no `Expanded`
  round it. Panels side by side take `maxWidth: double.infinity` on the `ComicScaffold` and fill the masthead's frame, a
  form takes 760. For a long list set `scroll: false` on it and give it a `ListView.builder`.
- `ComicSplash` opens the page that sells or tells something. With `compact: true` on it the rest of the page still shows. Keep
  its `title:` to two or three short words: a longer one makes a taller panel.
- `device: ComicDevice.adaptive(context)` on `ComicApp` makes controls and rows of a menu 40 high on a computer; without it they are
  48 high on every device. `ComicDevice.mobile` is for a till or a screen on a wall.
- Another page: `Navigator.of(context).push(ComicPageRoute<void>(builder: (context) => const FridayPage()))`. Its
  `ComicAppBar` brings the way back by itself.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `ComicSegmentedButton` | `ComicTabBar`: each tab is a section of its own |
| Two or more sections of one page | `ComicTabBar` | `ComicSegmentedButton` |
| The app's 2 to 5 main places | `ComicAppShell` | `ComicTabBar`, or a `ComicNavigationBar` and a `ComicNavigationDrawer` joined by hand |
| One of a few options in a form, each worth reading | `ComicRadioGroup` | `ComicSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `ComicSelect` | `ComicMenuAnchor`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `ComicCombobox` | `ComicSelect`: too long to scan |
| Several options of a list | `ComicCheckboxGroup`, or `ComicMultiSelect` when there are many | a column of `ComicSwitch` |
| A setting that takes effect at once | `ComicSwitch` | `ComicCheckbox` |
| A yes or no that is sent with a form | `ComicCheckbox` | `ComicSwitch` |
| A condition that narrows a list, on or off | `ComicChip` | `ComicTabBar`, `ComicButton` |
| Items of one kind, one under the other | `ComicListTile`s in a `ComicListSection` | a `ComicPanel` for each item |
| One subject with its own content and acts | `ComicPanel` | panels inside panels |
| The facts of one record | `ComicDescriptionList` | `ComicTable` |
| The same facts of several records | `ComicTable`; `ComicDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `ComicCounter` | a text that jumps |
| A headline figure | `ComicStat`; two to four of them in a `Row` | `ComicBurst`: it shouts |
| Commands on one thing | `ComicMenuAnchor` from its button; `showComicActionSheet` on a phone | `ComicSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `showComicDialog` with a `ComicDialog` | `showComicSheet`, `showComicToast` |
| A short task or form that leaves the page in place | `ComicBottomSheet` | `ComicDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `ComicSheet`: it is for a short look at an item |
| A short look at an item, over the page | `ComicSheet` | `ComicDialog` |
| A few words or one small control beside what they explain | `ComicPopover` | `ComicDialog` |
| The name of an icon | `ComicTooltip` | `ComicPopover` |
| "Saved", "Deleted" with an Undo | `showComicSnackBar` | `ComicDialog`; `ComicBanner` |
| An answer where the act was made (Copy to Copied) | `ComicSwap` in the button | `showComicSnackBar` |
| Something that stays true for now (offline, unpaid) | `ComicBanner` | `showComicSnackBar`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showComicSnackBar`, `ComicDialog` |
| Rows that come and go while the list is open | `ComicAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `ComicFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `ComicArrivingText` | a new text at every piece |
| A list with nothing in it yet | `ComicEmptyState`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `ComicEmptyState` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `ComicEmptyState` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `ComicStatusView` with an error: nothing is broken |
| A list that is loading | `ComicSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `ComicCircularProgressIndicator` on an empty page |
| A region that is loading or has failed | `ComicStatusView`, or `ComicSkeleton` in the shape of what comes | `ComicCircularProgressIndicator` alone |
| How far a task has come | `ComicLinearProgressIndicator` | `ComicMeter` |
| How each of several pieces of work stands (a step, an upload) | `ComicWorkMark` in its row or its `ComicTimeline` | a `ComicCircularProgressIndicator` in every row |
| How much of a limit is used | `ComicMeter`, `ComicGauge` | `ComicLinearProgressIndicator` |
| Values over time | `ComicLineChart`; `ComicAreaChart` for a running total | `ComicBarChart` with 30 bars |
| Amounts side by side | `ComicBarChart` | `ComicPieChart` |
| Shares of a whole, up to 6 | `ComicPieChart` | more shares than that: `ComicBarChart` shows them |
| A trend inside a row or a tile | `ComicSparkline` | `ComicLineChart` |
| What the page is about, told as a picture | one `ComicSplash` with `compact: true` | several large pictures |
| What somebody said (a comment, an answer) | `ComicSpeech`: the person and their balloon | a `ComicPanel` with the name over it |
| A talk of two or more | `ComicMessageBubble`s | `ComicListTile`s |
| When or where it is (Friday, eight o’clock) | `ComicCaption`, or `caption:` of a `ComicPanel` | `ComicTag` |
| The one figure that sells (5 seats, 20 % off) | `ComicBurst` | `ComicStat` |
| How something stands (paid, late) | `ComicTag` | coloured text |
| A setting with its switch | `ComicSwitchRow` in a `ComicListSection` | `ComicSwitch` set beside a text by hand |
| Fields of a form | `RawForm` round a `Column` with `ComicSpace.wide` between them; `ComicTextField` checks its text, `ComicFormField` goes round a control without a name | labels written by hand |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Comic's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `ComicPressable` makes any widget a button, and shows
hover, press and the keyboard focus as Comic's components do. `ComicPanel` draws the box. For what else moves,
`ComicMotion.of(context)` has the durations and curves.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** On a wide window panels side by side fill the masthead's frame, which is 1312 wide and stands in the middle; a form is at most 760 wide.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `ComicApp`. The parts' own words and the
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
extend `ComicLocalizationsEn` and give `AppTextsDelegate()` to `localizationsDelegates:` of `ComicApp`:

```dart
import 'package:flutter/foundation.dart' show SynchronousFuture;

class AppTexts extends ComicLocalizationsEn {
  AppTexts(super.locale) : super.forLocale();

  @override
  String get tryAgain => 'Once more';
}

class AppTextsDelegate extends LocalizationsDelegate<ComicLocalizations> {
  const AppTextsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<ComicLocalizations> load(Locale locale) =>
      SynchronousFuture(AppTexts(locale));

  @override
  bool shouldReload(AppTextsDelegate old) => false;
}
```

## What makes a screen Comic

Each rule has a way to check it.

1. **Panels in reading order.** A page is a few panels, one for each subject, read from the first to the last without a
   jump. No panel stands in a panel. *Check: follow each `ComicPanel` down, and read the page by its panels alone.*
2. **A balloon speaks.** In a balloon stand words that a person said, and its tail points at them. A help text, an empty
   page's words or a setting has none. *Check: name the speaker of each balloon.*
3. **The yellow box tells.** `ComicCaption` says when or where, or names the panel it stands on, in a few words. It is
   no button and no warning. *Check: no caption is longer than one line.*
4. **One shout.** One `ComicBurst` to a page, and only for what may be missed. Prices, errors and dates to be kept stand
   in plain words. *Check: count the bursts and the exclamation marks; one of each at most.*
5. **One coloured button.** `ComicButton.filled` is the page's one main act, `ComicButton` any other, `ComicButton.text` the
   least. An open dialog or sheet counts as a page. *Check: at most one can be seen at a time.*
6. **Side by side alike.** Buttons side by side have one height and one line of words: only the colour says which is the main
   one. *Check at 360: no button of a pair breaks into two lines.*
7. **Lettered is short.** Titles, buttons and balloons are lettered in capitals by their part: you write normal words. What
   is longer than two lines is `theme.type.body`, a second line `theme.type.small`. Its letters are Latin; a language
   in another script takes the device's. *Check: no `TextStyle`, no words typed in capitals.*
8. **Ink and flat colour.** Colours are printed flat and dots make the shade. *Check: no gradient, no soft shadow, no
   see-through colour in the app.*
9. **Its own distances.** `ComicSpace.gap` in a panel, `ComicSpace.near` between balloons and under a heading,
   `ComicSpace.room` between panels on a phone, `ComicSpace.tier` on a computer. *Check: no other number in a `SizedBox`, a
   `Padding` or the `spacing:` of a `Row` or `Column`.*
10. **Two columns on a computer.** From 1024 wide the splash stands beside the small panels, and both columns start at one
    height. *Check at 1440: no list is as wide as the page.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:comic_ui/comic_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No joke in an error, a price or a legal text.
- No balloon, burst or star as decoration, and no emoji.
- No round, soft or thin box beside the inked ones.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of comic_ui it looks like one of them.
- [ ] The ten rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
