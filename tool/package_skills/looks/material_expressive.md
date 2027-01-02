---
look: material_expressive
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the material_expressive_ui package, the Material 3 Expressive design system: which part to use for
  what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a
  checklist to finish with. Use it whenever a Flutter app depends on material_expressive_ui or imports
  package:material_expressive_ui/material_expressive_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation
  or theme is to be made, changed or reviewed.
lists:
  ExpressiveTextTheme: theme.type.bodyMedium
  ExpressiveColorScheme: theme.colors.primary
  ExpressiveSpacing: ExpressiveSpacing.s16
  ExpressiveTone: ExpressiveTone.success
  ExpressiveSymbols: ExpressiveIcon(ExpressiveSymbols.add)
texts:
  class: ExpressiveLocalizations
  change: tryAgain
  to: Once more
---

## Intro

Material 3 Expressive says what matters by size, shape and a tonal colour: large rounded containers, heavy type for the one
thing, buttons that change their shape under a finger on springs. The rest of the page stays plain Material.

## Set up

```sh
flutter pub add material_expressive_ui
```

```dart
import 'dart:math' as math;

import 'package:material_expressive_ui/material_expressive_ui.dart';

void main() => runApp(
  const ExpressiveApp(
    title: 'Runs',
    debugShowCheckedModeBanner: false,
    home: RunsPage(),
  ),
);
```

`ExpressiveApp` is the whole app: light and dark after the device, page motion, snackbars, the words of every part. Put no
`MaterialApp` around it. For a brand colour give it two themes:
`ExpressiveThemeData.from(seed: …, brightness: Brightness.light)` as `theme:` and the dark one as `darkTheme:`. Every role
grows from the seed; set no single role by hand.

Icons are `ExpressiveIcon(ExpressiveSymbols.add)`: they fill when their part is chosen.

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
      final side = math.max(
        box.maxWidth < 600 ? ExpressiveSpacing.s16 : ExpressiveSpacing.s24,
        (box.maxWidth - maxWidth) / 2,
      );
      return ExpressiveScaffold(
        topBar: ExpressiveAppBar(
          title: Text(title),
          size: ExpressiveAppBarSize.medium,
          actions: actions,
          style: ExpressiveComponentThemeData(
            padding: WidgetStatePropertyAll(
              // The bar has 16 of its own.
              EdgeInsets.symmetric(horizontal: side - ExpressiveSpacing.s16),
            ),
          ),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: side,
          vertical: ExpressiveSpacing.s16,
        ),
        body: body,
      );
    },
  );
}

class RunsPage extends StatefulWidget {
  const RunsPage({super.key});

  @override
  State<RunsPage> createState() => _RunsPageState();
}

class _RunsPageState extends State<RunsPage> {
  int place = 0;
  final runs = [
    ('Along the river', '7.2 km, today'),
    ('Two hills', '8.1 km, on Tuesday'),
    ('Slow and flat', '3.4 km, on Sunday'),
  ];

  Future<void> _remove(int i) async {
    final run = runs[i];
    final sure = await showExpressiveDialog<bool>(
      context: context,
      builder: (context) => ExpressiveDialog(
        icon: const ExpressiveIcon(ExpressiveSymbols.delete),
        title: const Text('Delete this run?'),
        text: Text('“${run.$1}” leaves your week.'),
        actions: const [
          ExpressiveDialogAction(Text('Keep'), value: false),
          ExpressiveDialogAction(Text('Delete'), value: true),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => runs.remove(run));
    showExpressiveSnackBar(
      context,
      'Run deleted',
      actionLabel: 'Undo',
      onAction: () => setState(() => runs.insert(i, run)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final goal = ExpressiveCard.filled(
      padding: const EdgeInsets.all(ExpressiveSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ExpressiveSpacing.s16,
        children: [
          ExpressiveStat(
            label: const Text('This week'),
            value: 18.7,
            fractionDigits: 1,
            unit: 'km',
            supporting: const Text('6.3 to go'),
            size: ExpressiveStatSize.large,
            emphasized: true,
          ),
          const ExpressiveLinearProgressIndicator(
            value: .75,
            wavy: true,
            expand: true,
            semanticLabel: 'Three quarters of the week’s goal',
          ),
        ],
      ),
    );
    final list = ExpressiveListSection(
      header: const Text('Last runs'),
      children: [
        for (final (i, (name, note)) in runs.indexed)
          ExpressiveListTile(
            leading: const ExpressiveIcon(ExpressiveSymbols.directionsRun),
            title: Text(name),
            subtitle: Text(note),
            trailing: ExpressiveIconButton(
              const ExpressiveIcon(ExpressiveSymbols.delete),
              semanticLabel: 'Delete “$name”',
              onPressed: () => _remove(i),
            ),
          ),
      ],
    );
    const days = ExpressiveCard.outlined(
      padding: EdgeInsets.all(ExpressiveSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ExpressiveSpacing.s16,
        children: [
          ExpressiveText('Kilometres a day', role: ExpressiveTextRole.title),
          ExpressiveBarChart(
            semanticLabel: 'Kilometres run on each day of this week',
            points: [
              ExpressiveChartPoint('Mon', 0),
              ExpressiveChartPoint('Tue', 8.1),
              ExpressiveChartPoint('Wed', 0),
              ExpressiveChartPoint('Thu', 3.4),
              ExpressiveChartPoint('Fri', 7.2),
            ],
          ),
        ],
      ),
    );
    return ExpressiveAppShell(
      destinations: const [
        ExpressiveNavItem(
          ExpressiveIcon(ExpressiveSymbols.directionsRun),
          Text('Runs'),
        ),
        ExpressiveNavItem(
          ExpressiveIcon(ExpressiveSymbols.map),
          Text('Routes'),
        ),
        ExpressiveNavItem(
          ExpressiveIcon(ExpressiveSymbols.group),
          Text('Friends'),
        ),
      ],
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      action: ExpressiveFloatingActionButton(
        icon: const ExpressiveIcon(ExpressiveSymbols.add),
        semanticLabel: 'Start a run',
        onPressed: () {},
      ),
      body: AppPage(
        title: 'Runs',
        body: MediaQuery.sizeOf(context).width >= 1200
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: ExpressiveSpacing.s24,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: ExpressiveSpacing.s16,
                      children: [goal, days],
                    ),
                  ),
                  Expanded(child: list),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: ExpressiveSpacing.s16,
                children: [goal, list, days],
              ),
      ),
    );
  }
}
```

- Keep `AppPage` for every page of the app: bar and body stand on one margin, and on a wide window they keep to the middle.
- The body scrolls by itself: put no `ListView` or `SingleChildScrollView` round it. For hundreds of rows set
  `scroll: false` on `ExpressiveScaffold` and give it a `ListView.builder`.
- Because the body scrolls, its height has no end: a `Row` in it keeps `crossAxisAlignment: CrossAxisAlignment.start`.
- `ExpressiveAppShell` holds the app's places: a bar on a phone, a rail from 600 and the rail opened from 1200. The app's one
  act is its `action:`, above the bar on a phone and at the head of the rail. A page with an act of its own has it as
  `floating:` of `ExpressiveScaffold`, a form has it in the `footer:`; never both.
- Another page: `Navigator.of(context).push(ExpressivePageRoute<void>(builder: (context) => const RunsPage()))`. The bar shows
  its way back by itself.
- A form is checked when it is sent: `RawForm` stands round the page, `ExpressiveTextField` takes a `validator:`, and
  the button, in a `Builder` of its own, calls `RawForm.of(context).submit()`. What is wrong then stands at its field,
  and the first one takes the focus.

## Choices

| The one thing people come to do | `ExpressiveFloatingActionButton`; `ExpressiveFabMenu` for two to six kinds of it | an `ExpressiveFilledButton` at the end of a long page |
| Two to five choices that belong together (day, week, month) | `ExpressiveSegmentedButton`; `ExpressiveButtonGroup` for acts, which give way to the one pressed | `ExpressiveChip` |
| One of a few options worth a picture and a line | `ExpressiveChoiceGroup` | `ExpressiveRadioGroup` |
| A wait of a few seconds | `ExpressiveLoadingIndicator`: a shape that changes | `ExpressiveCircularProgressIndicator` |
| How far something has come that the page is about | `ExpressiveLinearProgressIndicator(wavy: true)` | the same wave on every row |
| Rows of a page | `ExpressiveListSection`: each row its own container, two apart | rows with a divider between them |
| Tools for what is on the page | `ExpressiveFloatingToolbar` | a second app bar |
| Thousands of rows, or cells that people select, copy and type in as in a spreadsheet | `ExpressiveDataGrid` | `ExpressiveDataTable` with a field in every cell |
| Meetings, bookings or shifts, by days and hours | `ExpressiveSchedule` | an `ExpressiveCalendar` with a list under it |
| Commands on one thing, on a phone | `showExpressiveBottomSheet` with rows in it | a dialog with a list |

## Rules

Each rule has a way to check it.

1. **One thing is large.** A page has one hero: the largest type, the fullest shape or the one tonal colour, not all three on
   three things. *Check: look at the page from far; one part is seen first.*
2. **One filled act.** The floating button or one `ExpressiveFilledButton` is the page's act. The next is
   `ExpressiveFilledButton.tonal`, then `ExpressiveOutlinedButton`, then `ExpressiveTextButton`. Buttons side by side have one
   `size:`. *Check: count the filled ones; at most one, and an open dialog counts as a page of its own.*
3. **Colour comes in pairs.** Words on a container take its own partner: `theme.colors.onPrimaryContainer` on
   `theme.colors.primaryContainer`. Tertiary is for the rare contrast. *Check: each coloured surface has its on-colour, and no
   `Color(0x` stands outside the seed.*
4. **A card has room.** `ExpressiveCard` brings none: give it `padding: const EdgeInsets.all(ExpressiveSpacing.s16)`, unless a
   picture fills it. *Check: no word touches a card's edge.*
5. **Tone, not shadow.** Surfaces are set off by `theme.colors.surfaceContainer` and its steps. Only what floats has a
   shadow. *Check: no `BoxShadow`, and `ExpressiveCard.elevated` only over a picture.*
6. **Shape has a job.** Round corners grow with the part; a chosen or pressed part changes its shape by itself. One of
   Material's special shapes marks one picture or one button, not a row of them. *Check: at most one
   `ExpressiveMaterialShapeBorder` on a page.*
7. **Emphasized type on one line.** `ExpressiveText(emphasized: true)` or `emphasized: true` on `ExpressiveStat` for the hero
   and the chosen thing; all else is plain. *Check: count them.*
8. **Springs do the moving.** The parts move on the theme's motion. *Check: no `Curves.` and no `AnimatedContainer`.*
9. **Its own distances.** `ExpressiveSpacing.s16` in a card and between parts, `ExpressiveSpacing.s24` between two columns,
   `ExpressiveSpacing.s8` between things in a row. *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a
   `Row` or `Column`.*
10. **A width for reading.** `AppPage` holds a page of several parts to 1200, and with 760 a form, settings or one list.
   *Check at 1440 and 2560: nothing runs from edge to edge, and the page's name stands over what is under it.*

## Never

- No sheet with Cancel and a list of commands as on an iPhone, no wheel to pick from, no hover cards: Material has none.
- No second floating button, and none over a page that has a footer.
- No capitals on buttons, no divider under a title.

## Check

- [ ] The ten rules above, each by its own check.

## Theme

context.expressiveTheme

## App in the test

## More parts

### Page
- ExpressiveApp: The app itself: the look in light and dark mode, page motion, snackbars.
- ExpressivePageRoute: Pushes a page.
- ExpressiveNavItem: One place of the app shell.
- ExpressiveAppBarAction: One action of an app bar; what has no room goes into its menu.

### Buttons
- ExpressiveButton: The common button in one of five kinds and five sizes.
- ExpressiveOutlinedButton: A button of middle weight, with an outline.
- ExpressiveTextButton: The least of a page's buttons.
- ExpressiveFabMenu: A floating button that opens into a few related acts.
- ExpressiveToggleButton: A button that stays on or off.

### Rows and forms
- ExpressiveChoiceGroup: Large tiles to choose from, one or several.
- ExpressiveChipRow: Chips that flow onto more lines.
- ExpressiveHoldToConfirm: A button that fills while it is held, for what can't be undone.

### Words and marks
- ExpressiveText: Text in one of Material's type styles, plain or emphasized.
- ExpressiveIcon: A Material symbol, filled when its part is chosen.
- ExpressiveAmount: Money, large or small.
- ExpressiveLoadingIndicator: The changing shape that shows a short wait.
- ExpressiveMaterialShapeBorder: One of Material's 35 shapes as the shape of a part.
- ExpressiveGrid: A grid of cards that takes as many columns as fit.

### Over the page
- showExpressiveDialog: Opens a dialog and waits for its answer.
- ExpressiveDialogAction: One button of a dialog and the answer it gives.
