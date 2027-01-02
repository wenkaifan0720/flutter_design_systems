---
name: liquid-glass-design-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the liquid_glass_design_ui package, the Liquid Glass design system: which part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on liquid_glass_design_ui or imports package:liquid_glass_design_ui/liquid_glass_design_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with liquid_glass_design_ui

Liquid Glass is a page of plain cards with controls of glass floating over it: bars, menus and buttons bend and blur what
passes under them and move with the finger. The content is still and opaque; only what controls it is glass, and now and then a
large clock or a sign over a photograph.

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
flutter pub add liquid_glass_design_ui lucide_icons_flutter
```

```dart
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() => runApp(
  const GlassApp(
    title: 'Walks',
    debugShowCheckedModeBanner: false,
    home: Shell(),
  ),
);
```

`GlassApp` is the whole app: light and dark after the device, the opaque colour under every page, page motion, toasts, the
words of every part. Put no other app widget around it. A brand's colour is `accent: GlassAccent.from(…)`.

In a browser run and build it with WebAssembly: `flutter run -d chrome --wasm`, `flutter build web --wasm`. A swipe sideways
over a page can go back in the history there; `overscroll-behavior: none` in `web/index.html` stops that.

Icons are `Icon(LucideIcons.map)`, from the import above, by their names on lucide.dev written as one word (`trash2`,
`wifiOff`); any icon package will do. The examples of the parts take theirs from `cupertino_ui`: put a Lucide icon in
their place.

## A page

```dart
/// The app's places: glass at a phone's foot, a sidebar in a wide window.
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  static const places = [
    ('Walks', LucideIcons.footprints),
    ('Map', LucideIcons.map),
    ('Friends', LucideIcons.users),
  ];

  int place = 0;

  @override
  Widget build(BuildContext context) {
    final page = switch (place) {
      0 => const WalksPage(),
      _ => Center(child: Text(places[place].$1)),
    };
    if (MediaQuery.sizeOf(context).width >= 1024) {
      return GlassSplitView(
        sidebar: GlassSidebar<int>(
          title: const Text('Outdoors'),
          value: place,
          onChanged: (next) => setState(() => place = next),
          sections: [
            GlassSidebarSection(
              items: [
                for (final (i, (name, icon)) in places.indexed)
                  GlassSidebarItem(
                    value: i,
                    icon: Icon(icon),
                    label: Text(name),
                  ),
              ],
            ),
          ],
        ),
        detail: page,
      );
    }
    return Stack(
      children: [
        Positioned.fill(child: page),
        PositionedDirectional(
          start: 0,
          end: 0,
          bottom: 0,
          child: SafeArea(
            top: false,
            minimum: const EdgeInsets.only(bottom: 12),
            child: GlassTabBar(
              index: place,
              onChanged: (next) => setState(() => place = next),
              tabs: [
                for (final (name, icon) in places)
                  GlassTab(label: name, icon: Icon(icon)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class WalksPage extends StatefulWidget {
  const WalksPage({super.key});

  @override
  State<WalksPage> createState() => _WalksPageState();
}

class _WalksPageState extends State<WalksPage> {
  final walks = [
    ('Ridge path', 'Sunday, two hours', '7.2 km'),
    ('Round the lake', 'Thursday, before work', '4.1 km'),
    ('Old railway', 'Tuesday, in the rain', '5.6 km'),
  ];

  bool wake = true;
  bool share = false;

  void _delete(int i) {
    final walk = walks[i];
    showGlassAlert(
      context,
      title: 'Delete “${walk.$1}”?',
      message: 'Its way and its pictures go with it.',
      actions: [
        GlassAlertAction(label: 'Keep', cancel: true, onPressed: () {}),
        GlassAlertAction(
          label: 'Delete',
          isDestructiveAction: true,
          onPressed: () {
            setState(() => walks.remove(walk));
            GlassToaster.show(
              context,
              RawToast(
                message: 'Walk deleted',
                actionLabel: 'Undo',
                onAction: () => setState(() => walks.insert(i, walk)),
              ),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final safe = MediaQuery.paddingOf(context);
      // One list reads best at 760, in the middle of a wide window.
      final side = math.max(0.0, (box.maxWidth - safe.horizontal - 760) / 2);
      final room = safe.bottom + (box.maxWidth < 1024 ? 100 : 24);
      return GlassBarRoom(
        bar: GlassNavigationBar(
          title: const Text('Walks'),
          // Large at a phone's start; in a wide window in the middle, over
          // the page.
          large: side == 0,
          titleInRow: side == 0,
          trailing: [
            GlassButtonGroup(
              items: [
                GlassBarItem(
                  icon: const Icon(LucideIcons.plus),
                  semanticLabel: 'New walk',
                  onPressed: () {},
                ),
              ],
            ),
          ],
        ),
        builder: (context, top) => GlassList(
          padding:
              safe.copyWith(top: top, bottom: room) +
              EdgeInsets.symmetric(horizontal: side),
          children: [
            Padding(
              padding: GlassListSection.marginOf(context),
              child: const GlassStat(
                shadow: false,
                label: 'This week',
                value: '16.9 km',
                change: '3 km',
                trend: RawStatTrend.up,
                comparison: 'more than last week',
                history: [9, 12, 11, 14, 13.9, 16.9],
              ),
            ),
            GlassListSection(
              header: const Text('Last walks'),
              children: [
                for (final (i, (name, note, length)) in walks.indexed)
                  GlassSwipeRow(
                    key: ValueKey(name),
                    endActions: [
                      GlassSwipeAction(
                        label: 'Delete',
                        icon: const Icon(LucideIcons.trash2),
                        isDestructiveAction: true,
                        onPressed: () => _delete(i),
                      ),
                    ],
                    child: GlassListRow(
                      title: Text(name),
                      subtitle: Text(note),
                      additionalInfo: Text(length),
                      accessory: GlassRowAccessory.chevron,
                      onTap: () {},
                    ),
                  ),
              ],
            ),
            GlassListSection(
              header: const Text('On the way'),
              children: [
                GlassListRow(
                  title: const Text('Keep the screen on'),
                  trailing: GlassSwitch(
                    semanticLabel: 'Keep the screen on',
                    value: wake,
                    onChanged: (next) => setState(() => wake = next),
                  ),
                ),
                GlassListRow(
                  title: const Text('Share where I am'),
                  trailing: GlassSwitch(
                    semanticLabel: 'Share where I am',
                    value: share,
                    onChanged: (next) => setState(() => share = next),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}
```

- The page scrolls under its bar: `GlassBarRoom` tells it how far down to start, and the bar follows its list by itself. At
  the bottom it leaves room for the `GlassTabBar`.
- On a phone the page's name stands large in the row of the bar's buttons: `large: true` and `titleInRow: true` on
  `GlassNavigationBar`. No empty row over it.
- In a wide window it is a computer's app: `GlassSplitView` with a `GlassSidebar`, and the parts take a computer's sizes by
  themselves. It is not a stretched phone.
- The act of a page is a button at the end of its `GlassNavigationBar`, in `trailing:`: “Save” in a form, “Lend out” on the
  details of a thing. A button as wide as the page under its rows looks like a stretched phone in a wide window.
- A list and the details of one item stand side by side from 600 wide: a `GlassSplitView`, its `content:` the list and its
  `detail:` the page. The rows are then in a `GlassListSection.column`, the open `GlassListRow` has `selected: true`, and none
  has a chevron. Narrower, the list is the page, and a row opens another.
- The `GlassSidebar` beside them has the app's places. An app with only one list has there what narrows the list: “All”, “Lent out”,
  each kind. That takes the place of the filter in the bar. A sidebar with a single row says nothing.
- Rows that are filtered or can go have a `key:` each, a `ValueKey` of what they show, as the rows of the walks above.
  Without it a `GlassSwipeRow` that is pulled open leaves the next one open in its place.
- A count over a list is right for one, too: “1 tool”.
- Another page: `Navigator.of(context).push(GlassPageRoute<void>(builder: (context) => const WalksPage()))`, with
  `GlassBarItem.back` in the `leading:` of its `GlassNavigationBar`. An opened page covers the tab bar. The app's page colour is under
  it; one in another colour, as the grey under grouped lists, has the `pageColor:` of its `GlassPageRoute`.
- A long menu is in groups: `GlassMenuItem.heading` over each, which brings the line that sets it apart, and at the top the two to four
  acts it is opened for most, side by side in `GlassMenuItem.icons`, each with an `icon:` and a `label:`. A check that one may want to
  try out, or one of several to set at once, has `closeOnActivate: false`: the menu stays open and shows the new `checked:`. A menu
  from `showGlassMenu` needs an `itemBuilder:` for that, in place of `items:`. A row for several things of which only some are on has
  `mixed: true`.
- A `GlassBarItem` is no widget and takes no key: a test finds its button with `find.bySemanticsLabel`.

Read [references/form.md](references/form.md) before you write a page whose answers are sent together.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `GlassSegmentedControl` | a row of `GlassButton` |
| Two or more sections of one page | `GlassSegmentedControl` with `tabs: true` | a second `GlassTabBar` |
| The app's 2 to 5 main places | `GlassTabBar` at a phone's foot, `GlassSidebar` in a wide window | `GlassSegmentedControl` |
| One of a few options in a form, each worth reading | `GlassRadioGroup` | `GlassMenuPicker`: it hides them |
| One of about 5 to 15 fixed options in a form | `GlassMenuPicker` | `GlassMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `GlassComboBox` | `GlassMenuPicker`: too long to scan |
| Several options of a list | `GlassCheckbox`, or `GlassTagInput` when there are many | a column of `GlassSwitch` |
| A setting that takes effect at once | `GlassSwitch` | `GlassCheckbox` |
| A yes or no that is sent with a form | `GlassCheckbox` | `GlassSwitch` |
| A condition that narrows a list, on or off | `GlassChip` | `GlassSegmentedControl`, `GlassButton` |
| Items of one kind, one under the other | `GlassListRow` in a `GlassListSection` | a `GlassCard` for each item |
| One subject with its own content and acts | `GlassCard` | cards inside cards |
| The facts of one record | `GlassDescriptionList` | `GlassTable` |
| The same facts of several records | `GlassTable`, also to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `GlassCounter` | a text that jumps |
| A headline figure | `GlassStat` | large text in a `GlassCard` |
| Commands on one thing | `GlassContextMenu`, a `GlassMenu` on its button, or `showGlassMenu` from a row's own key | a row of buttons |
| An answer that is needed before going on (delete, discard) | `showGlassAlert` | `GlassSheet`, `GlassToaster.show` |
| A short task or form that leaves the page in place | `GlassSheet` | `showGlassAlert`: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `GlassInspector`: it is for a short look at an item |
| A short look at an item, over the page | `GlassInspector` | `showGlassAlert` |
| A few words or one small control beside what they explain | `GlassPopover` | `showGlassAlert` |
| The name of an icon | `GlassTooltip` | `GlassPopover` |
| "Saved", "Deleted" with an Undo | `GlassToaster.show` | `showGlassAlert`; `GlassBanner` |
| An answer where the act was made (Copy to Copied) | `GlassSwap` in the button | `GlassToaster.show` |
| Something that stays true for now (offline, unpaid) | `GlassBanner` | `GlassToaster.show`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `GlassToaster.show`, `showGlassAlert` |
| Rows that come and go while the list is open | `GlassAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `GlassFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `GlassArrivingText` | a new text at every piece |
| A list with nothing in it yet | `GlassEmptyState`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `GlassEmptyState.search` | a blank space |
| Something this person may not see or change | `GlassEmptyState` that says who can, with the next step as its action; a single setting stays in its row, disabled, with the reason in the `footer:` of its `GlassListSection` | the words of an error: nothing is broken |
| A list that is loading | `GlassRedacted` in rows as high as the real ones, so that the page doesn't jump | a `GlassSpinner` on an empty page |
| A region that is loading or has failed | `GlassEmptyState`, or `GlassRedacted` in the shape of what comes | `GlassSpinner` alone |
| How far a task has come | `GlassProgressBar` | `GlassMeter` |
| How each of several pieces of work stands (a step, an upload) | `GlassWorkMark` in its row or its `GlassTimeline` | a `GlassSpinner` in every row |
| How much of a limit is used | `GlassMeter`, `GlassGauge` | `GlassProgressBar` |
| Values over time | `GlassLineChart`, also for a running total | `GlassBarChart` with 30 bars |
| Amounts side by side | `GlassBarChart` | `GlassPieChart` |
| Shares of a whole, up to 6 | `GlassPieChart` | more shares than that: `GlassBarChart` shows them |
| A trend inside a row or a tile | `GlassSparkline` | `GlassLineChart` |
| Rows (settings, a list, facts) | `GlassListSection` with `GlassListRow`, plain cards | `Glass` behind text |
| A row that opens a page | `GlassListRow` with `accessory: GlassRowAccessory.chevron` | a button in the row |
| Buttons of a bar | `GlassButtonGroup`: those that belong together share one glass | single buttons in a row |
| Tools of a desktop app's bar that each person wants in another order | `GlassCustomizableGroup` with a `GlassCustomizableItem` for each tool. Save the list `onOrderChanged:` gives, and pass it back as `order:` at the next start. Put Customize Toolbar… in the app's own View menu too, with `GlassCustomizableGroup.customize(context)`; tools everybody needs stay in a `GlassButtonGroup` beside it | a settings page with a switch for each tool |
| More than five main places on a phone | `GlassTabBar` with `more: GlassMoreTab(…)`: it shows four tabs and More, which opens a page of yours that lists the tabs from `GlassTabBar.shownOf` on | six tabs or more in the bar |
| A sign or words to press inside the page | `GlassButton.plain`, without glass | a `GlassButton` in a row |
| The one thing that matters most on a page | `tint:` on one `GlassButton` | `tint:` on several |
| A form over the page | `showGlassSheet`: from the foot of a phone, in the middle of a computer's window | `showGlassAlert` with fields |
| A filter or an order for a list | `GlassBarItem.menu` in the `GlassButtonGroup` of the bar, the chosen `GlassMenuItem` with `checked: true`, and its name in the header of the list | a `GlassMenu` in the bar whose words change with the choice |
| A list and the details of one item, from 600 wide | `GlassSplitView`, the list as its `content:` and the page as its `detail:` | two columns by hand |
| Several rows to delete, move or mark at once | `RawListSelection` with `multiple: true` and `editing: true` round the list, each row in a `RawListSelectionItem`: a `GlassListRow` shows its circle by itself, and a finger draws along the circles | a `GlassCheckbox` in each row |
| Several cards of a grid, chosen with a mouse | `RawListSelection` with `multiple: true`, `grid: true` and a `GlassSelectionFrame` from its `frameBuilder` | a box to tick on every card |
| A table whose columns people widen, move and hide | `GlassTable` with `layout:` and `onLayoutChanged:`; keep the `GlassTableLayout` with `toJson`. The menu that hides and shows columns comes with it: `GlassTableColumn(hideable: false)` for one that stays, `GlassTableColumn(startsHidden: true)` for one that is asked for | a menu of widths, or of columns beside the table |
| Kinds of one value, on a desktop | `menus:` of a `GlassSegmentedControl`, and the same rows in a menu of the bar on a phone | a second `GlassSegmentedControl` |
| One act mostly, and a few beside it | `onPressed:` of a `GlassMenu` or a `GlassBarItem.menu`: a tap does it, a hold opens the menu; have what stands in it in a place of its own, too | a menu whose first row is that act |
| A second act beside a command, for those who know it | `alternate:` of a `GlassMenuItem`, shown while Option is held on a desktop; have it in a place of its own, too | a row more in every menu |
| A control that is missing here: a player, a button held to record, a dock of tools, a price over a map | [references/components.md](references/components.md), on `Glass` with `touch:` | a half-clear `Container` |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. What is pressed, dragged or opened and is missing there you make as [references/components.md](references/components.md) says. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Liquid Glass's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `GlassApp`. The parts' own words and the
  direction of reading then follow the device; without it a reader of Arabic gets the page from left to right.
- **Days and numbers** are written by `RawWidgetsLocalizations.of(context)` in the reader's language:
  `formatMediumDate(…)` ("Nov 26, 2026"), `formatNarrowWeekday(…)` and `formatShortWeekday(…)` for the letters over a
  week, `relativeDayLabel(…)` ("Today") and `formatDecimal(…)`. A screen reader gets `formatFullDate(…)`, with the day of
  the week.
- **The hand.** A mouse shows it over everything that can be pressed. The parts do so by themselves, and so does a press
  area of the package. Where you catch a tap yourself, set `SystemMouseCursors.click`.
- **The app's own colours** (a brand's, a project's, a person's) stay as they are given: not tinted, not darkened.

## What makes a screen Liquid Glass

Each rule has a way to check it.

1. **Glass is for what controls, plain is for what is read.** Bars, buttons over the page, menus and sheets are glass; rows,
   cards, text and pictures are opaque. Only a few large words or a sign over a picture can be glass. *Check: scroll; what moves
   with the page is not glass, but for those.*
2. **No glass on glass.** Buttons in a bar, a menu or a sheet lie on its glass. *Check: no `Glass` stands in another.*
3. **Something has to be under it.** Glass shows the page: colour, rows, a picture run on under the bars to the edges of the
   screen. *Check: scroll until something passes under each bar; the page doesn't stop at the bar.*
4. **One dyed button.** `tint:` on a `GlassButton` is for the one act that matters most. Every other button is in the tone
   of the page. Buttons side by side have one height and their words on one line. *Check: at most one can be seen.*
5. **The accent is for what is chosen and what can be pressed in text.** *Check: no icon and no heading is in the accent for
   its looks.*
6. **Large corners that follow each other.** What lies near a card's corner takes `GlassShape.concentric` or a
   `GlassConcentricClip`. *Check: no picture with small corners in a card with large ones.*
7. **Panes of one bar have one height.** *Check: they stand on one middle line, and no fine control lies on a large pane of
   its own.*
8. **Rows are plain in a long list.** Glass over a page costs a little each frame; hundreds of rows are a
   `GlassSliverListSection`. A list that is read down, of people, letters or notes, has
   `style: GlassListStyle.plain`; settings and forms keep their cards. Sorted by name and longer than a few screens, its groups have an `indexLabel` and their rows
   no chevron. *Check: the only button in the row of a list is a
   `GlassButton.plain`.*
9. **A width for reading.** A page of several parts is at most 1200 wide, a form or one list 760, in the middle of the room
   the sidebar leaves. *Check at 1440 and 2560.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. Flutter's widgets come from
  `package:flutter/widgets.dart`. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No colour, no gradient and no line painted on glass or along its rim.
- No hover on a tab bar or a segmented control; no lift, no scale and no shadow of your own under a press.
- No bar at the foot of a wide window, no sidebar on a phone.
- No symbol, wallpaper or name of the company: this is a look in the manner of its system.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of liquid_glass_design_ui it looks like one of them.
- [ ] The nine rules above, each by its own check.
- [ ] The second search finds no `TextStyle` and only a title's `fontWeight:`. In a part, words have the part's own size and
      colour; elsewhere they take one of `GlassTextStyles.of(context)`, a title with
      `copyWith(fontWeight: FontWeight.w600)`.
- [ ] Reduce Transparency and Increase Contrast on: every bar and menu can be read.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
