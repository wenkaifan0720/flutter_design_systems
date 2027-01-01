---
name: retro-desktop-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the retro_desktop_ui package, the Retro Desktop design system: which component to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on retro_desktop_ui or imports package:retro_desktop_ui/retro_desktop_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with retro_desktop_ui

Retro Desktop makes an app look like a desktop of the late 1990s: grey windows with striped title bars on a patterned
background, raised buttons with light and dark edges, white panels for what is read and written, a font made of pixels for
titles and buttons, and an easy one for text.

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
flutter pub add retro_desktop_ui
```

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() => runApp(
  const RetroDesktopApp(
    title: 'Tapes',
    debugShowCheckedModeBanner: false,
    home: TapesPage(),
  ),
);
```

`RetroDesktopApp` is the whole app: light and dark mode, the desktop, toasts, scroll bars and the texts of all
components. Put no other app widget around it. For a brand colour give it two themes:
`RetroDesktopThemeData.from(primary: …, brightness: Brightness.light)` as `theme:` and the dark one as `darkTheme:`.

Icons are `Icon(RetroDesktopGlyphs.folder)`. For one it lacks, run `flutter pub add lucide_icons_flutter` and use
`LucideIcons`.

## A page

```dart
class TapesPage extends StatefulWidget {
  const TapesPage({super.key});

  @override
  State<TapesPage> createState() => _TapesPageState();
}

class _TapesPageState extends State<TapesPage> {
  static const loans = [
    ('Night train', 'Ines, since 3 March', 'Due today'),
    ('Harbour songs', 'Tom, since 1 March', 'Due Friday'),
    ('Field recordings 2', 'Mara, since 28 February', 'Due 14 March'),
  ];

  final back = <String>{};
  int place = 0;

  Future<void> _takeBack(String tape) async {
    final sure = await showRetroDesktopDialog<bool>(
      context,
      builder: (context) => RetroDesktopDialog(
        title: const Text('Take back'),
        message: Text('Is “$tape” back on its shelf?'),
        actions: const [
          RetroDesktopDialogAction(Text('Cancel'), value: false),
          RetroDesktopDialogAction(
            Text('It is back'),
            value: true,
            isDefaultAction: true,
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => back.add(tape));
    showRetroDesktopSnackBar(context, '“$tape” is back on its shelf');
  }

  @override
  Widget build(BuildContext context) => RetroDesktopAppShell(
    brand: 'Tape library',
    destinations: const [
      RetroDesktopNavItem(
        label: 'Loans',
        short: 'Loans',
        icon: Icon(RetroDesktopGlyphs.folder),
      ),
      RetroDesktopNavItem(
        label: 'Shelves',
        short: 'Shelves',
        icon: Icon(RetroDesktopGlyphs.listChecks),
      ),
      RetroDesktopNavItem(
        label: 'People',
        short: 'People',
        icon: Icon(RetroDesktopGlyphs.contacts),
      ),
    ],
    selectedIndex: place,
    onDestinationSelected: (next) => setState(() => place = next),
    body: RetroDesktopScaffold(
      appBar: const RetroDesktopAppBar(title: Text('Loans')),
      body: _desk(),
    ),
  );

  Widget _desk() => RetroDesktopDesktop(
    active: 'On loan',
    tiles: [
      RetroDesktopWindowColumn(
        span: 7,
        windows: [
          RetroDesktopWindow(
            title: const Text('On loan'),
            icon: const Icon(RetroDesktopGlyphs.folder),
            toolbar: RetroDesktopToolbar(
              children: [
                RetroDesktopButton(
                  const Text('Lend a tape'),
                  isDefaultAction: true,
                  onPressed: () {},
                ),
                RetroDesktopButton(
                  const Text('Print the list'),
                  onPressed: () {},
                ),
              ],
            ),
            status: [Text('${loans.length - back.length} tapes out')],
            child: RetroDesktopWell(
              child: RetroDesktopList(
                children: [
                  for (final (tape, who, due) in loans)
                    RetroDesktopListTile(
                      leading: const Icon(RetroDesktopGlyphs.microphone),
                      title: Text(tape),
                      subtitle: Text(who),
                      trailing: RetroDesktopTag(
                        Text(back.contains(tape) ? 'Back' : due),
                      ),
                      onPressed: back.contains(tape)
                          ? null
                          : () => _takeBack(tape),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      const RetroDesktopWindowColumn(
        span: 5,
        windows: [
          RetroDesktopWindow(
            title: Text('Lent this week'),
            icon: Icon(RetroDesktopGlyphs.calendar),
            child: RetroDesktopDayBars(
              semanticLabel: 'Tapes lent on each day of this week',
              values: [4, 7, 3, 9, 6],
              labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
            ),
          ),
          RetroDesktopWindow(
            title: Text('The shelves'),
            icon: Icon(RetroDesktopGlyphs.listChecks),
            child: RetroDesktopStats([
              ('Tapes', '412', null),
              ('Shelves', '9', null),
              ('Missing', '2', null),
            ]),
          ),
        ],
      ),
    ],
  );
}
```

- `RetroDesktopDesktop` puts its windows into 12 columns from 1024 wide: give each `RetroDesktopWindowColumn` its share
  as `span:`, together 12. On a phone the windows are below each other, the active one first. It scrolls by itself: put
  no `ListView` or `SingleChildScrollView` around it.
- Name the window the page is about in `active:` of `RetroDesktopDesktop`, by its title. Only that one has the striped bar.
- Give `RetroDesktopScaffold` its `appBar:` even where you see no bar: it has the title of the page's window when `body:`
  is no `RetroDesktopDesktop`, and the back button of a page that was pushed.
- The buttons of a window go into its `toolbar:` and its counts into its `status:`, both on `RetroDesktopWindow`. There
  is no floating button.
- `RetroDesktopAppShell` has the app's navigation: a bar at the bottom of a phone, and the menu bar at the top from 1024
  wide. With `RetroDesktopAppShell.branches` each destination keeps its own pages.
- On a computer fields are 34 high; on a phone and a tablet they are 40 high. That comes by itself. Set `device: RetroDesktopDevice.mobile` on `RetroDesktopApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(RetroDesktopPageRoute<void>(builder: (context) => const TapesPage()))`. The
  back button comes by itself.
- A form is checked when it is sent: put a `RawForm` around the page, give `RetroDesktopTextField` a `validator:`, and
  let the button, in a `Builder` of its own, call `RawForm.of(context).submit()`. Each error is then shown at its field,
  and the first of them gets the focus.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `RetroDesktopSegmentedButton` | `RetroDesktopTabBar`: each tab is a section of its own |
| Two or more sections of one page | `RetroDesktopTabBar` | `RetroDesktopSegmentedButton` |
| The app's 2 to 5 main places | `RetroDesktopAppShell` | `RetroDesktopTabBar`, or a `RetroDesktopNavigationBar` and a `RetroDesktopNavigationDrawer` joined by hand |
| One of a few options in a form, each worth reading | `RetroDesktopRadioGroup` | `RetroDesktopSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `RetroDesktopSelect` | `RetroDesktopMenuAnchor`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `RetroDesktopCombobox` | `RetroDesktopSelect`: too long to scan |
| Several options of a list | `RetroDesktopCheckboxGroup` in a `RetroDesktopWell` | `RetroDesktopChip` |
| A setting that takes effect at once | `RetroDesktopSwitch` | `RetroDesktopCheckbox` |
| A yes or no that is sent with a form | `RetroDesktopCheckbox` | `RetroDesktopSwitch` |
| A condition that narrows a list, on or off | `RetroDesktopChip` | `RetroDesktopTabBar`, `RetroDesktopButton` |
| Items of one kind, one under the other | `RetroDesktopListTile` in a `RetroDesktopListSection` | a `RetroDesktopCard` for each item |
| One subject with its own content and acts | `RetroDesktopCard` | cards inside cards |
| The facts of one record | `RetroDesktopDescriptionList` | `RetroDesktopTable` |
| The same facts of several records | `RetroDesktopTable`; `RetroDesktopDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `RetroDesktopCounter` | a text that jumps |
| A headline figure | `RetroDesktopStat` | large text in a `RetroDesktopCard` |
| Commands on one thing | `RetroDesktopMenuAnchor` from its button, or a right click | buttons on every row |
| An answer that is needed before going on (delete, discard) | `RetroDesktopDialog` | `RetroDesktopBottomSheet`, `showRetroDesktopSnackBar` |
| A short task or form that leaves the page in place | `RetroDesktopBottomSheet` | `RetroDesktopDialog`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showRetroDesktopSheet`: it is for a short look at an item |
| A short look at an item, over the page | `showRetroDesktopSheet` | `RetroDesktopDialog` |
| A few words or one small control beside what they explain | `RetroDesktopPopover` | `RetroDesktopDialog` |
| The name of an icon | `RetroDesktopTooltip` | `RetroDesktopPopover` |
| "Saved", "Deleted" with an Undo | `showRetroDesktopSnackBar` | `RetroDesktopDialog`; `RetroDesktopBanner` |
| An answer where the act was made (Copy to Copied) | `RetroDesktopSwap` in the button | `showRetroDesktopSnackBar` |
| Something that stays true for now (offline, unpaid) | `RetroDesktopBanner` | `showRetroDesktopSnackBar`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showRetroDesktopSnackBar`, `RetroDesktopDialog` |
| Rows that come and go while the list is open | `RetroDesktopAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `RetroDesktopFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `RetroDesktopArrivingText` | a new text at every piece |
| A list with nothing in it yet | `RetroDesktopEmptyState`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `RetroDesktopEmptyState` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `RetroDesktopEmptyState` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `RetroDesktopStatusView` with an error: nothing is broken |
| A list that is loading | `RetroDesktopSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `RetroDesktopCircularProgressIndicator` on an empty page |
| A region that is loading or has failed | `RetroDesktopStatusView`, or `RetroDesktopSkeleton` in the shape of what comes | `RetroDesktopCircularProgressIndicator` alone |
| How far a task has come | `RetroDesktopLinearProgressIndicator` | `RetroDesktopMeter` |
| How each of several pieces of work stands (a step, an upload) | `RetroDesktopWorkMark` in its row or its `RetroDesktopTimeline` | a `RetroDesktopCircularProgressIndicator` in every row |
| How much of a limit is used | `RetroDesktopMeter`, `RetroDesktopGauge` | `RetroDesktopLinearProgressIndicator` |
| Values over time | `RetroDesktopLineChart`; `RetroDesktopAreaChart` for a running total | `RetroDesktopBarChart` with 30 bars |
| Amounts side by side | `RetroDesktopBarChart` | `RetroDesktopPieChart` |
| Shares of a whole, up to 6 | `RetroDesktopPieChart` | more shares than that: `RetroDesktopBarChart` shows them |
| A trend inside a row or a tile | `RetroDesktopSparkline` | `RetroDesktopLineChart` |
| A section of a page | a `RetroDesktopWindow` in a `RetroDesktopWindowColumn` | a `RetroDesktopCard` directly on the desktop |
| Rows people read or press | `RetroDesktopListTile` in a `RetroDesktopList` in a `RetroDesktopWell`, or a `RetroDesktopListTable` where they have columns | rows on the window's grey |
| A page of settings | a `RetroDesktopGroupBox` for each subject, with `RetroDesktopSwitchRow`, `RetroDesktopCheckRow` or a `RetroDesktopSelect` in it | a window for each setting |
| Fields of a form | `RetroDesktopTextField` in a `RawForm`, its buttons at the bottom of the window | a dialog for each field |
| Folders and files | `RetroDesktopFolderGrid`, `RetroDesktopFileGrid` | a `RetroDesktopCard` for each |
| All commands of a large app | `RetroDesktopMenuBar` | `RetroDesktopToolbar` with twenty tools |
| Facts at the bottom of the desktop (synced, the time) | `RetroDesktopDeskStrip` | a `RetroDesktopBanner` |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Retro Desktop's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `RetroDesktopPressable` makes any widget a button with
Retro Desktop's focus ring and room for a finger. `RetroDesktopSurface` draws the panel, raised, pressed or chosen.
Everything changes at once, unless the app gives `theme.motion` times.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** A window is as wide as its columns on the desktop; a form in one is at most 760 wide.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `RetroDesktopApp`. The parts' own words and the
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
extend `RetroDesktopLocalizationsEn` and give `AppTextsDelegate()` to `localizationsDelegates:` of `RetroDesktopApp`:

```dart
import 'package:flutter/foundation.dart' show SynchronousFuture;

class AppTexts extends RetroDesktopLocalizationsEn {
  AppTexts(super.locale) : super.forLocale();

  @override
  String get noData => 'No files yet';
}

class AppTextsDelegate extends LocalizationsDelegate<RetroDesktopLocalizations> {
  const AppTextsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<RetroDesktopLocalizations> load(Locale locale) =>
      SynchronousFuture(AppTexts(locale));

  @override
  bool shouldReload(AppTextsDelegate old) => false;
}
```

## What makes a screen Retro Desktop

Each rule has a way to check it.

1. **Every section of a page is a window.** It has a title, an icon and, where there is something to count, a line in
   `status:` of `RetroDesktopWindow`. Only a `RetroDesktopDeskIcon` is directly on the desktop. Text outside a window has
   the colour for the desktop, white in light mode: on a background of your own, set its colour too.
   *Check: no text and no control is directly on the desktop's pattern, and no `ColoredBox` replaces a window.*
2. **One active window.** `active:` of `RetroDesktopDesktop` names it. *Check: one striped title bar on the page.*
3. **White for content, grey for controls.** Text to read, rows and fields are on a white panel: put text and a
   `RetroDesktopList` into a `RetroDesktopWell`; tables and fields have one already. Buttons, labels and numbers are on the
   window's grey. *Check: no paragraph and no list on the grey, no button on a white panel.*
4. **One main button.** `isDefaultAction: true` on `RetroDesktopButton` marks the button that Enter presses, one in a
   window with buttons and only in the active one; in a dialog it is on a `RetroDesktopDialogAction`, at the end of the
   row. Buttons beside each other have the same height and their labels on one line. *Check: at most one can be seen; an open dialog counts as a
   page of its own.*
5. **Edges, not shadows.** What is raised can be pressed, and what is set in has something in it. The components draw
   both; for a panel of your own, use a `RetroDesktopSurface` or a `RetroDesktopWell`. *Check: no `BoxShadow`, `BorderRadius`, `Gradient` or `Opacity` in the
   app, and nothing raised that can't be pressed.*
6. **Groups with a title.** Controls that belong together are in a `RetroDesktopGroupBox`.
   *Check: no group box in a group box, and no group of controls without a title.*
7. **Nothing slides.** Windows, menus and pages open at once. *Check: no `AnimatedContainer`, `SlideTransition` or
   `AnimatedOpacity`; while something loads, there is a `RetroDesktopCircularProgressIndicator`.*
8. **Two fonts.** Titles, buttons and menus have the pixel font by themselves; for text use `theme.textTheme.body`,
   `theme.textTheme.read` for a long one, `theme.textTheme.note` for a small one, and `theme.textTheme.figure` for numbers
   in a column. *Check: no `TextStyle(`, and no sentence in the pixel font.*
9. **The accent colour is for the main button and for what is chosen.** A state is a word in a `RetroDesktopTag` or a
   `RetroDesktopFlag`, with an icon where it matters. *Check: no row, title or window has a colour only as decoration.*
10. **The same spaces everywhere.** `RetroDesktopSections` spaces what is in a window; between things in a row use
    `RetroDesktopSpacing.s8`. A form is one window of `span: 7` on `RetroDesktopWindowColumn` or less, never the whole
    desktop. *Check at 1440: no field is wider than 760, and no other number in a `SizedBox` or the `spacing:` of a `Row`.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:retro_desktop_ui/retro_desktop_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No card grids, no large pictures behind text, no round avatars in rows.
- No swiping a row aside, no pulling to refresh, no floating button: desktops of that time had none of them.
- No jokes about old computers in the texts: no fake errors, no "loading…" that isn't true.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of retro_desktop_ui it looks like one of them.
- [ ] The ten rules above, each with its check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
