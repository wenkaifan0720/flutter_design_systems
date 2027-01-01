---
look: sketch
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the sketch_ui package, the Sketch design system: which part to use for
  what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a
  checklist to finish with. Use it whenever a Flutter app depends on sketch_ui or imports
  package:sketch_ui/sketch_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation
  or theme is to be made, changed or reviewed.
lists:
  SketchTextTheme: theme.textTheme.body
  SketchColors: theme.colors.textMuted
  SketchSpacing: SketchSpacing.regular
  SketchTone: SketchTone.success
  SketchIcons: SketchIcon(SketchIcons.plus)
---

## Intro

Sketch is a page drawn in pencil on calm paper: every line, circle and icon by a steady hand, a hand-lettered face for
titles and keys, a calm print for what is read. What matters is drawn twice or hatched, not filled or raised.

## Set up

```sh
flutter pub add sketch_ui
```

```dart
import 'package:sketch_ui/sketch_ui.dart';

void main() => runApp(
  const SketchApp(
    title: 'Garden',
    debugShowCheckedModeBanner: false,
    home: GardenPage(),
  ),
);
```

`SketchApp` is the whole app: light and dark after the device, the paper, page motion, toasts, the words of every part.
Put no other app widget around it. For a brand colour give it two themes: `SketchThemeData.from(accent: …)` as `theme:`
and the same with `brightness: Brightness.dark` as `darkTheme:`.

Icons are `SketchIcon(SketchIcons.sun)`, drawn by hand. For one that `SketchIcons` lacks, run
`flutter pub add lucide_icons_flutter`, import `package:lucide_icons_flutter/lucide_icons.dart` and give `SketchIcon` a
`LucideIcons` name.

## A page

```dart
class GardenPage extends StatefulWidget {
  const GardenPage({super.key});

  @override
  State<GardenPage> createState() => _GardenPageState();
}

class _GardenPageState extends State<GardenPage> {
  static const jobs = [
    ('Sow the peas', 'Bed 2, two rows', SketchIcons.sun),
    ('Water the seedlings', 'Every evening', SketchIcons.calendarDays),
    ('Mend the gate', 'New hinge is in the shed', SketchIcons.penLine),
  ];

  final done = <String>{'Water the seedlings'};

  Future<void> _finish(String job) async {
    final sure = await showSketchDialog<bool>(
      context: context,
      builder: (context) => SketchDialog(
        title: Text(job),
        content: const Text('Is it done for today?'),
        actions: [
          SketchButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not yet'),
          ),
          SketchButton.primary(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Done'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => done.add(job));
    showSketchToast(
      context,
      'Crossed off the list',
      actionLabel: 'Undo',
      onAction: () => setState(() => done.remove(job)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sketchTheme;
    final list = SketchListGroup(
      header: const Text('Today'),
      children: [
        for (final (job, note, icon) in jobs)
          SketchListTile(
            leading: SketchIcon(icon),
            title: Text(job),
            subtitle: Text(note),
            trailing: done.contains(job)
                ? const SketchTag(label: Text('Done'), tone: SketchTone.success)
                : null,
            showChevron: false,
            onTap: done.contains(job) ? null : () => _finish(job),
          ),
      ],
    );
    final next = SketchCard(
      featured: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: SketchSpacing.small,
        children: [
          Text('Next to pick', style: theme.textTheme.title),
          const Text('The lettuce in bed 4 is ready from Saturday.'),
        ],
      ),
    );
    final harvest = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SketchSpacing.medium,
      children: [
        const SketchSectionHeader(Text('Picked, in kilos')),
        SketchBarChart(
          semanticLabel: 'Kilos picked in each month',
          categories: const ['May', 'Jun', 'Jul', 'Aug', 'Sep'],
          series: const [
            RawChartSeries(
              label: 'Picked',
              points: [
                RawChartPoint(0, 2),
                RawChartPoint(1, 5),
                RawChartPoint(2, 9),
                RawChartPoint(3, 12),
                RawChartPoint(4, 7),
              ],
            ),
          ],
        ),
      ],
    );
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    return SketchScreen(
      maxWidth: 1200,
      topBar: SketchAppBar(
        title: const Text('Garden'),
        actions: [
          SketchButton.primary(
            icon: const SketchIcon(SketchIcons.plus),
            onPressed: () {},
            child: const Text('Add a job'),
          ),
        ],
      ),
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: SketchSpacing.huge,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: SketchSpacing.large,
                    children: [next, list],
                  ),
                ),
                Expanded(flex: 2, child: harvest),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: SketchSpacing.large,
              children: [next, list, harvest],
            ),
    );
  }
}
```

- The body scrolls by itself: put no `ListView` or `SingleChildScrollView` round it. For hundreds of rows set
  `scroll: false` on `SketchScreen` and give it a `ListView.builder`.
- Because the body scrolls, its height has no end: a `Row` in it keeps `crossAxisAlignment: CrossAxisAlignment.start`.
- A page to look through has its act at the end of `SketchAppBar`, in `actions:`. A form has it in the `footer:` of
  `SketchScreen`: at the foot of a phone, at the end of the column on a wide window. There is no floating button.
- Two to five main places: `SketchScaffold.branches` with a `SketchScreen` for each. It is a bar on a phone, a rail from
  600 and a side column from 1024.
- On a computer buttons are 36 high and fields 40; on a phone and a tablet buttons are 44 high and fields 48. That comes by itself. Set `device: SketchDevice.mobile` on `SketchApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(SketchPageRoute<void>(builder: (context) => const GardenPage()))`. Give its
  `SketchAppBar` an `onBack:`.
- A form is checked when it is sent: `RawForm` stands round the page, `SketchTextField` takes a `validator:`, and the
  button, in a `Builder` of its own, calls `RawForm.of(context).submit()`. What is wrong then stands at its field, and
  the first one takes the focus.

## Choices

| A page of settings | `SketchListGroup` for each subject, with `SketchSwitchListTile`, and `SketchListTile` with its answer as `value:` | `SketchSwitch` set beside a text by hand |
| Fields of a form | `SketchTextField` with a `validator:` in a `RawForm`; any other control under a label in a `SketchField` | a `Text` over a control |
| Several controls that answer one question | `SketchFieldset` | a `SketchCard` with a title |
| The one thing to look at first | `SketchCard(featured: true)` | a card in a colour |
| A frame round something of your own | `SketchFrame` with a `SketchDecoration` | `Container` with a `Border` |
| A line between two parts | `SketchDivider`, or `SketchRule` along one side of something | a `Border` or a `SizedBox` in a colour |
| A picture | `SketchMedia`: it stands in a drawn frame | `Image` by itself |

## Rules

Each rule has a way to check it.

1. **Drawn twice means look here.** `SketchButton.primary` is the page's one act, and at most one `SketchCard` takes
   `featured: true`. Every other button is `SketchButton` or `SketchButton.text`; what deletes takes
   `isDestructiveAction: true` on `SketchButton`. *Check: count both; an open dialog counts as a page of its own.*
2. **No ruled line.** Every edge is the pencil's: `SketchCard`, `SketchFrame`, `SketchRule`, `SketchDivider`.
   *Check: no `BoxDecoration`, `Border`, `BorderRadius` or `CustomPaint` with a straight line in the app.*
3. **Icons are drawn.** `SketchIcon` everywhere, also as `leading:` of a `SketchListTile` or `icon:` of a `SketchButton`. *Check: no bare `Icon(`.*
4. **Flat paper.** Nothing is raised and nothing stands on a coloured panel. `SketchListGroup`, `SketchTable` and charts
   have their own line, so none of them stands in a `SketchCard`. *Check: no `BoxShadow`, no `ColoredBox`, and follow each
   `SketchCard` down.*
5. **The hand for names, the print for reading.** `theme.textTheme.title`, `theme.textTheme.section` and
   `theme.textTheme.label` are lettered by hand: a few words. Anything of a sentence or more takes
   `theme.textTheme.body`, a second line `theme.textTheme.bodySmall`, a number `theme.textTheme.figure`.
   *Check: no hand-lettered line is longer than about six words, and none is in capitals.*
6. **Pencil and one pen.** Things are drawn in the pencil; the accent marks the act, the choice and a link. A state's
   colour comes from a `SketchTone` on a `SketchTag` or a `SketchBanner`, with a word.
   *Check: no words and no frames in a colour for their looks.*
7. **An area is hatched.** Bars, shares and progress fill themselves with strokes; a patch of your own takes `hatch:` of
   `SketchDecoration`. *Check: no flat block of colour larger than a button.*
8. **Square corners.** Only a circle, a pill and a switch are round. *Check: no `radii:` on a `SketchDecoration` but for
   those.*
9. **Its own distances.** `SketchSpacing.large` between parts of a page, `SketchSpacing.regular` between fields,
   `SketchSpacing.small` between a title and its line, `SketchSpacing.huge` between two columns.
   *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*
10. **A width for reading.** `SketchScreen` holds the page, its bar and its `footer:` to 1200 by itself, in the middle of a
    wide window; a form, settings or one list takes `maxWidth: 760`. *Check at 1440: no field is wider than 760, and no
    page of several parts is one narrow column beside an empty half.*

## Never

- No second paper on one page: ruled, squared or dotted paper is set once, as `paper:` of `SketchThemeData`.
- No doodles, arrows, stains or tape for decoration, no emoji, and no words set at an angle.
- No other handwriting: both faces come with the package.

## Check

- [ ] The ten rules above, each by its own check.

## Theme

context.sketchTheme

## App in the test

## More parts

### Page
- SketchApp: The app itself: Sketch in light and dark mode, page motion, toasts.
- SketchScreen: Every page: its top bar, its scrolling body, its footer for a form's Save.
- SketchPageRoute: Pushes a page.
- SketchDestination: One place of the app shell.
- SketchPaper: The sheet a page is drawn on: plain, ruled, squared, dotted or a picture.

### Rows and forms
- SketchField: Any control with its label over it and its help or error under it.
- SketchFieldset: Controls that answer one question together, under one label.
- SketchSwitchListTile: A setting with its switch; the whole row turns it.
- SketchHoldToConfirm: A key that is hatched full while it is held, for what can't be undone.

### Drawn by hand
- SketchIcon: An icon drawn in pencil.
- SketchFrame: A pencil frame round something of your own.
- SketchDecoration: What a SketchFrame draws: its paper, its line, its hatching.
- SketchHatch: How hatching fills a patch.
- SketchRule: One pencil line along a side.

### Over the page
- showSketchDialog: Opens a dialog and waits for its answer.
- SketchSheet: A sheet with a title, a close key and a foot, for a short form.
- SketchContextMenu: Commands on a right click or a long press.
