---
look: frosted
# What the published package calls the looks.
names:
  frosted: Frosted
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the frosted_ui package, the Frosted design system: which part to use
  for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a
  checklist to finish with. Use it whenever a Flutter app depends on frosted_ui or imports
  package:frosted_ui/frosted_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard,
  navigation or theme is to be made, changed or reviewed.
lists:
  FrostedTextTheme: theme.textTheme.bodyMedium
  FrostedColorScheme: theme.colorScheme.textSecondary
  FrostedHues: theme.hues.mint
  FrostedSpacing: FrostedSpacing.s16
  FrostedBreakpoints: FrostedBreakpoints.gap(context)
  FrostedTone: FrostedTone.success
  FrostedGlyphs: Icon(FrostedGlyphs.add)
texts:
  class: FrostedLocalizations
  extended: FrostedLocalizationsEn
  change: tryAgain
  to: Once more
---

## Intro

Frosted is panes of clear glass on a pale canvas lit by soft colour, dark glass on a night canvas in dark mode. Almost
everything is quiet: one dark button carries the page, colour stays in small marks, figures are set large.

## Set up

```sh
flutter pub add frosted_ui lucide_icons_flutter
```

```dart
import 'package:frosted_ui/frosted_ui.dart';

void main() => runApp(
  FrostedApp(
    title: 'Rooms',
    debugShowCheckedModeBanner: false,
    home: const RoomsPage(),
  ),
);
```

`FrostedApp` is the whole app: light and dark after the device, the background, page motion, toasts, the words of every
part. Put no other app widget around it. For a brand colour give it two themes: `FrostedThemeData.from(accent: …)` as
`theme:` and the same with `brightness: Brightness.dark` as `darkTheme:`.

Icons are `FrostedGlyphs.add`, `FrostedGlyphs.settings` and so on. For one it lacks, import
`package:lucide_icons_flutter/lucide_icons.dart` and use `LucideIcons`.

## A page

```dart
class RoomsPage extends StatefulWidget {
  const RoomsPage({super.key});

  @override
  State<RoomsPage> createState() => _RoomsPageState();
}

class _RoomsPageState extends State<RoomsPage> {
  final booked = <String>{'Library'};

  Future<void> _book(String room) async {
    final sure = await FrostedDialog.show(
      context,
      title: 'Book $room?',
      message: 'Today, 14:00 to 15:00.',
      confirmLabel: 'Book',
      cancelLabel: 'Not now',
    );
    if (sure != true || !mounted) return;
    setState(() => booked.add(room));
    showFrostedSnackBar(context, Text('$room is booked'));
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.frostedTheme;
    final gap = FrostedBreakpoints.gap(context);
    final rooms = FrostedListSection(
      title: const Text('Rooms'),
      hairlines: true,
      rows: [
        for (final (i, room) in const ['Library', 'Studio', 'Attic'].indexed)
          FrostedListTile(
            leading: FrostedMonogram(room, hue: theme.hue(i)),
            title: Text(room),
            meta: const Text('8 seats'),
            trailing: booked.contains(room)
                ? const FrostedTag(Text('Booked'), tone: FrostedTone.success)
                : null,
            onPressed: () => _book(room),
          ),
      ],
    );
    final use = FrostedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const FrostedCardHeader(Text('Hours booked')),
          FrostedBarChart(
            label: 'Hours booked',
            labels: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
            series: const [
              FrostedChartSeries('Hours', [6, 9, 7, 11, 4]),
            ],
          ),
        ],
      ),
    );
    return FrostedScaffold(
      maxWidth: 1200,
      topBar: FrostedAppBar(
        title: const Text('Rooms'),
        caption: Text('${booked.length} booked today'),
      ),
      body: FrostedBreakpoints.isWide(context)
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: gap,
              children: [
                Expanded(flex: 3, child: rooms),
                Expanded(flex: 2, child: use),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: gap,
              children: [rooms, use],
            ),
    );
  }
}
```

- The body scrolls by itself: put no `ListView`, `SingleChildScrollView` or `Expanded` round it. For a list of
  hundreds of rows set `scroll: false` on `FrostedScaffold` and give it a `ListView.builder`.
- Because the body scrolls, its height has no end: a `Row` in it keeps `crossAxisAlignment: CrossAxisAlignment.start`.
  `CrossAxisAlignment.stretch` on a `Row`, or an `IntrinsicHeight` round one, leaves the whole page blank.
- A page with something to finish (a form, a checkout) has its main act in the `footer:` of `FrostedScaffold`: one
  `FrostedButton`, or two or three in a `FrostedButtonRow`. A page to look through (a list, figures) has it in the `actions:` of `FrostedAppBar`, as a
  `FrostedIconButton` or a small `FrostedButton`: a footer as wide as a desktop with one button in it is wrong. There is
  no floating button.
- Two to five main places: `FrostedAppShell` with a `FrostedScaffold` in each branch. It is the tab bar on a phone and
  the sidebar from 1024.
- On a computer controls are 36 high; on a phone and a tablet they are 44 high. That comes by itself. Set `device: FrostedDevice.mobile` on `FrostedApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(FrostedPageRoute<void>(builder: (context) => const RoomsPage()))`. The bar
  shows its way back by itself; draw no back button and no close.

## Choices

| A page of settings | `FrostedSettingsGroup` for each subject, with `FrostedSwitchRow` and `FrostedValueRow` in it | `FrostedSwitch` set beside a text by hand |
| A setting with 2 to 4 short values (theme, text size) | `FrostedSegmentedButton(labelled: true, fill: true)` in a `FrostedSettingsGroup`, so all are seen; straight in its `children:`, with no `Padding`, and with a `label:` that says something else than the group's title. Two or more of them together: `FrostedFormSection(title: …)`, which keeps them apart | a `FrostedValueRow` that hides them behind a sheet |
| A setting that opens a form or a page | `FrostedValueRow` with its answer as `value:` (On, English, an e-mail address): it stands at the row's end, or whole under the title where it has no room there | the value joined to the title in one text |
| The figures of a page | a row of `FrostedStat` above the chart: up to four beside each other from 1024, two on a phone | figures in a column beside a chart, or one under the other over a whole window |
| Fields of a form | `FrostedFormSection` with the fields in it; `FrostedFormField` goes around a control that has no error of its own | a `Column` of fields with gaps of your own |
| A day in a form | `FrostedDateField` | `FrostedDatePicker`: it is the open calendar |
| One filter out of a row (All, Unread, Archived) | `FrostedFilterChipGroup` | `FrostedTabBar` |
| Thousands of payments, or cells that people select, copy and type in as in a spreadsheet | `FrostedDataGrid` | `FrostedDataTable` with a field in every cell |
| Money | `FrostedAmount` in a row, `FrostedMoney` for the one large figure, `FrostedAmountField` to type it | a `Text` with a sign put in by hand |
| A short task or form that leaves the page in place | `FrostedSheet.show`, with `FrostedFormSection(bare: true)` for its fields and the button in its `foot:` | `FrostedDialog`: it is for one question |

## Rules

Each rule has a way to check it.

1. **One dark button.** The plain `FrostedButton` is the page's one main act. Every other button is `FrostedButton.glass`,
   `FrostedButton.quiet` or `FrostedButton.destructive`. The button of a `FrostedEmptyState` is a dark one too. An open
   sheet or dialog counts as a page of its own.
   *Check: on any page, at most one plain `FrostedButton` can be seen at a time.*
2. **The canvas stays free.** `FrostedScaffold` paints the background, and the glass shows it. Lay nothing between them.
   *Check: no `ColoredBox`, `DecoratedBox` or `Container` with a colour on any page.*
3. **One pane deep.** `FrostedListSection`, `FrostedSettingsGroup`, `FrostedFormSection`, `FrostedTable`,
   `FrostedDataTable`, `FrostedDataGrid`, `FrostedStat`, `FrostedBanner`, `FrostedEmptyState` and `FrostedErrorState` are
   panes already, so none of them stands in a `FrostedCard`, and no `FrostedCard` stands in another. Charts, `FrostedStatusView`,
   `FrostedDescriptionList`, `FrostedAccordion` and plain text have no pane: they go in a `FrostedCard`.
   *Check: follow each `FrostedCard` down.*
4. **Colour in small marks.** Colour comes from `theme.hues` or `theme.hue(i)` and stands in a `FrostedMonogram`, a
   `FrostedIconMark`, a `FrostedHueDot`, a chart. One category keeps one hue on every page. State colours come from
   `FrostedTone` on a `FrostedTag`, and always with a word. *Check: no text, button or pane is coloured for its looks.*
5. **At most one lit pane.** `FrostedCard.hero` or `FrostedCard.record` with a `hue:` marks the one thing the page is
   about. All others are the plain `FrostedCard`. *Check: count them; none is fine.*
6. **Titles in the pane.** Give a group its title through `FrostedListSection(title: …)`, `FrostedSettingsGroup(title: …)`
   or `FrostedCardHeader`. `FrostedSectionHeader` shows on phones only: from 1024 wide it draws nothing.
   Words in a `FrostedCard` start at its edge: `crossAxisAlignment: CrossAxisAlignment.start` on their `Column`.
   *Check: every group still has its title at 1440, no title is said twice, and nothing is centred over a figure.*
7. **Text styles by role.** `theme.textTheme.bodyMedium` for a quiet line, `theme.textTheme.bodySmall` for a note,
   `theme.textTheme.titleLarge` for a pane's title, `theme.textTheme.stat` for a figure in a pane,
   `theme.textTheme.displaySmall` for a large one. Quieter text takes `theme.colorScheme.textSecondary`.
   *Check: no `TextStyle` in the app.*
8. **Its own distances.** `FrostedBreakpoints.gap` between panes, `FrostedSpacing.s16` between fields,
   `FrostedSpacing.s24` between groups inside one pane, `FrostedSpacing.s8` between a large figure and its note;
   `FrostedScaffold` and the panes bring their own margins.
   *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*
9. **The window's width, used.** From 1024 panes stand in two or three columns, together at most 1200 wide
   (`maxWidth: 1200` on `FrostedScaffold`); groups of settings do too, and a list with a total and filters has those in one column and its rows in the other. Only a page that is one
   form, or one list and nothing else, keeps `maxWidth: 760` on `FrostedScaffold`. `FrostedStat` tiles in one row all
   have the same parts (each a `change:`, or none; each a `history:`, or none): that alone makes them equally high.
   *Check at 1440: no field is wider than 760, and no page of several panes is one narrow column beside an empty half; at 2560
   nothing is wider than 1200.*

## Never

- No `BackdropFilter`: `FrostedCard` is the glass a page uses. All cards of a page share one blur; one of your own is
  blurred by itself in every frame.
- No ring, outline or glow for focus or hover: the glass clears and its rim lights up by itself.
- No capitals for labels, no line under a title, no emoji in place of an icon.
- `FrostedAmount`, `FrostedMoney` and `FrostedFigure` write US dollars. For another currency write the amount with
  `RawWidgetsLocalizations.of(context).formatDecimal(12.5, fractionDigits: 2)` in
  `theme.textTheme.amount`.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

context.frostedTheme

## App in the test

## More parts

### Page
- FrostedApp: The app itself: theme, dark theme, background, toasts, page motion.
- FrostedScaffold: Every page: its bar, its scrolling body, its footer with the main act.
- FrostedPageRoute: Pushes a page.
- FrostedButtonRow: Two or three buttons in a page's footer.
- FrostedActionBar: A footer with a sum or a summary beside the one act (a checkout).
- FrostedWordmark: The app's name at the head of the sidebar.
- FrostedErrorState: A pane that says what couldn't be loaded, with a button to try again.

### Rows and forms
- FrostedSettingsGroup: Settings of one subject in a pane, a line between each two.
- FrostedSwitchRow: A setting with its switch; the whole row turns it.
- FrostedValueRow: A setting that opens a page or a sheet; its answer in value, what the setting does in subtitle.
- FrostedCheckRow: A checkbox with its words as one row.
- FrostedFormSection: The fields of a form in a pane, evenly spaced; bare on a sheet.
- FrostedFormField: A label, a help text and an error round an input that has none.
- FrostedTextFormField: A text field that is checked in Flutter's Form.
- FrostedDateField: A day in a form, chosen from a calendar.
- FrostedDateRangeField: A first and a last day in a form.
- FrostedAmountField: Money typed into a form.
- FrostedFieldPair: Two short fields on one line.
- FrostedFilterChipGroup: One filter out of a row of chips over a list.
- FrostedChoices: One of a few short options as chips in a form.
- FrostedIconPicker: One icon out of a grid.
- FrostedPickerRow: A choice with a mark and two lines that opens a list.
- FrostedRowGroup: Rows without a pane, for a page that is one list.
- FrostedRowEnd: An amount over a small note at a row's end.

### Marks and figures
- FrostedCardHeader: A pane's title, with a note or a small control at its end.
- FrostedMonogram: A name's initials on a tinted square, before a row.
- FrostedIconMark: An icon on a tinted square, before a row.
- FrostedHueDot: A dot in a category's colour.
- FrostedAmount: Money in a row or a column, green with a plus when it comes in.
- FrostedMoney: The one large sum of a page; leave FrostedSpacing.s8 between it and a line under it.
- FrostedStats: Two or three small figures together in a pane, each a FrostedFigure.
- FrostedPercent: A percentage as a figure.
- FrostedTrack: One bar cut into parts of a whole.

### Over the page
- FrostedSheet: A sheet for a short form or a choice; it gives back what was chosen.
- FrostedContextMenu: Commands on a right click or a long press.
- FrostedNudge: One line of advice inside a pane, with a small button.
