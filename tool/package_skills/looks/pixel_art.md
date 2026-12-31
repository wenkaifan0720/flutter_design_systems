---
look: pixel_art
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the pixel_art_ui package, the Pixel design system: which part to use for
  what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a
  checklist to finish with. Use it whenever a Flutter app depends on pixel_art_ui or imports
  package:pixel_art_ui/pixel_art_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation
  or theme is to be made, changed or reviewed.
lists:
  PixelTextTheme: theme.textTheme.body
  PixelColors: theme.colors.textMuted
  PixelRamp: theme.colors.success.face
  PixelTone: PixelTone.success
  PixelBadgeTone: PixelBadgeTone.success
  PixelIcons: PixelIcon(PixelIcons.add)
texts:
  class: PixelLocalizations
  change: playLabel
  to: Start
---

## Intro

Pixel is controls drawn as pixel art: one coarse grid for every line, corner, letter and icon, keys with a hard bevel and
a band under them, dithered light, movement in steps. Nothing is blurred, rounded or faded.

## Set up

```sh
flutter pub add pixel_art_ui
```

```dart
import 'dart:math' as math;

import 'package:pixel_art_ui/pixel_art_ui.dart';

void main() => runApp(
  PixelApp(
    title: 'Habits',
    debugShowCheckedModeBanner: false,
    theme: PixelThemeData.light(),
    darkTheme: PixelThemeData.dark(),
    home: const HabitsPage(),
  ),
);
```

`PixelApp` is the whole app: light and dark after the device, the ground, page motion, toasts, the words of every part.
Put no other app widget around it. For a brand colour build both themes with `PixelThemeData.from(fill: …)`, one of them
with `brightness: Brightness.dark`. For coarser or finer pixels set `pixelSize:` on `PixelThemeData`: everything follows.

Icons are `PixelIcon(PixelIcons.star)`. One that is missing is drawn by you, as a `PixelIconData` of 12 rows of 12.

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
      final grid = PixelGrid.of(context);
      final side = math.max(
        grid.art(box.maxWidth < 600 ? 6 : 12),
        grid.floorExtent((box.maxWidth - maxWidth) / 2),
      );
      return Column(
        children: [
          PixelAppBar(
            style: PixelStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsets.fromLTRB(side, grid.art(3), side, grid.art(4)),
              ),
            ),
            title: Text(title),
            actions: actions,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: side,
                vertical: grid.art(8),
              ),
              child: body,
            ),
          ),
        ],
      );
    },
  );
}

class HabitsPage extends StatefulWidget {
  const HabitsPage({super.key});

  @override
  State<HabitsPage> createState() => _HabitsPageState();
}

class _HabitsPageState extends State<HabitsPage> {
  static const habits = [
    ('Read', '12 days in a row', PixelIcons.file),
    ('Walk', '4 days in a row', PixelIcons.sun),
    ('Early to bed', 'New this week', PixelIcons.moon),
  ];

  final done = <String>{'Walk'};

  Future<void> _mark(String habit) async {
    final sure = await showPixelDialog<bool>(
      context: context,
      builder: (context) => PixelDialog(
        title: Text(habit),
        content: const Text('Done for today?'),
        actions: [
          PixelButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not yet'),
          ),
          PixelButton.primary(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Done'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => done.add(habit));
    showPixelToast(context, const Text('One more day'));
  }

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final list = PixelListGroup(
      header: const Text('Today'),
      children: [
        for (final (habit, streak, icon) in habits)
          PixelListTile(
            leading: PixelIcon(icon),
            title: Text(habit),
            subtitle: Text(streak),
            trailing: done.contains(habit)
                ? const PixelBadge(label: 'Done', tone: PixelBadgeTone.success)
                : null,
            onTap: done.contains(habit) ? null : () => _mark(habit),
          ),
      ],
    );
    final goal = PixelCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PixelText(
            'Kept today',
            style: theme.textTheme.caption.copyWith(
              color: theme.colors.textMuted,
            ),
          ),
          const PixelGapY(2),
          PixelText(
            '${done.length} of 3',
            fit: true,
            style: theme.textTheme.display,
          ),
          const PixelGapY(4),
          PixelMeter(value: done.length / 3, semanticLabel: 'Kept today'),
        ],
      ),
    );
    const week = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PixelSectionHeader(Text('This week'), ruled: false),
        PixelGapY(2),
        PixelBarChart(
          semanticLabel: 'Habits kept on each day of this week',
          labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
          series: [
            PixelChartSeries('Kept', [2, 3, 3, 1, 2]),
          ],
        ),
      ],
    );
    return AppPage(
      title: 'Habits',
      actions: [
        PixelButton.primary(
          icon: const PixelIcon(PixelIcons.add),
          onPressed: () {},
          child: const Text('New'),
        ),
      ],
      body: MediaQuery.sizeOf(context).width >= 1024
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: list),
                const PixelGapX(10),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [goal, const PixelGapY(8), week],
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                goal,
                const PixelGapY(8),
                list,
                const PixelGapY(8),
                week,
              ],
            ),
    );
  }
}
```

- Keep `AppPage` for every page of the app: the bar's title, its keys and the body stand on one margin at every width, and
  the bar keeps clear of the clock. A page without `PixelScaffold` round it ends in a `SafeArea` with `top: false`, clear of
  the home bar.
- Because the body scrolls, its height has no end: a `Row` in it keeps `crossAxisAlignment: CrossAxisAlignment.start`.
- A page to look through has its act at the end of `PixelAppBar`, in `actions:`. A form has its Save under the last
  field. There is no floating button.
- Two to five main places: `PixelScaffold.branches` with one page for each. It is a bar on a phone, a rail from 600 and a
  column of rows from 1024.
- Another page: `Navigator.of(context).push(PixelPageRoute<void>(builder: (context) => const HabitsPage()))`. The bar
  shows its way back by itself.
- A form is checked when it is sent: `RawForm` stands round the page, `PixelTextField` takes a `validator:`, and the
  button, in a `Builder` of its own, calls `RawForm.of(context).submit()`. What is wrong then stands at its field, and
  the first one takes the focus.

## Choices

| A page of settings | `PixelListGroup` for each subject, a `PixelListTile` for each setting with a `PixelSwitch` as `trailing:` | a `PixelCard` for each setting |
| Fields of a form | `PixelTextField` with its `labelText:`; any other control under a label in a `PixelField` | a `Text` over a control |
| How much is done | `PixelMeter` for a share, `PixelProgressBar` while it runs | a bar made of a `Container` |
| Room between two parts | `PixelGapY` and `PixelGapX` | `SizedBox` |
| Words that stand by themselves | `PixelText` in a style of `theme.textTheme` | `Text`, which can land between two pixels |
| The one figure of a page | `PixelText` in `theme.textTheme.display` with `fit: true` | a larger `fontSize` |
| A small drawing of your own | `PixelIconData` in a `PixelIcon`, or `PixelPaint` | an `Image` scaled up, `CustomPaint` |

## Rules

Each rule has a way to check it.

1. **Everything on the grid.** Gaps are `PixelGapX` and `PixelGapY`; padding and widths are counted in pixels of the art,
   `grid.art(6)` with `final grid = PixelGrid.of(context)`. *Check: no plain number in an `EdgeInsets`, a `SizedBox` or a
   `spacing:` of a `Row` or `Column`.*
2. **Hard edges.** Corners are cut in steps, light and shadow are whole pixels, a scrim is a pattern of dots.
   *Check: no `BorderRadius`, `BoxShadow`, `Gradient`, `Opacity` or `BackdropFilter` in the app.*
3. **Pixel icons.** `PixelIcon` everywhere, larger only through `scale:`, by whole steps. *Check: no `Icon(`, no emoji.*
4. **Movement in steps.** What moves goes from frame to frame: `PixelFrames`, `PixelReveal`, or a part that moves by
   itself. *Check: no `AnimatedOpacity`, `FadeTransition` or `AnimatedContainer`.*
5. **One lit key.** `PixelButton.primary` is the page's one act. Every other button is `PixelButton` or
   `PixelButton.text`; what deletes takes `isDestructiveAction: true` on `PixelButton`. Keys side by side have one height
   and their words on one line. *Check: at most one can be seen; an open dialog counts as a page of its own.*
6. **One window deep.** Things stand on the ground in a frame. `PixelListGroup`, `PixelTable`, `PixelStat` and every
   chart bring their own, under a `PixelSectionHeader`; all else takes a `PixelCard`, and nothing framed stands in one. *Check: follow each `PixelCard`
   down.*
7. **Few words.** The letters are wide: a phone holds about 26 in a line. A button and a tab have one or two words, a title
   up to three; what needs a sentence stands under the title as `subtitle:` of a `PixelListTile`.
   *Check at 360: no title and no button ends in three dots.*
8. **Colour from the ramps.** A colour is never one flat tone: `theme.colors.success` has a light, a face and a shade. Use
   `PixelTone` and `PixelBadgeTone` on the parts, and `theme.colors.success.face` in a drawing of your own.
   *Check: no `Color(0x` but the brand's.*
9. **A width for reading.** `AppPage` holds a page of several parts to 1200, and with 760 a form, settings or one list. *Check at 1440: no field is wider than 760, and no page of several parts is one
   narrow column beside an empty half.*

## Never

- No second pixel size on a page: a picture of your own is drawn on the same grid.
- No game words where the app isn't a game: a button says Save, not START.
- No smooth photo beside the controls without a frame: `PixelMedia` gives it one.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

PixelTheme.of(context)

## App in the test

## More parts

### Page
- PixelApp: The app itself: Pixel in light and dark mode, page motion, toasts.
- PixelPageRoute: Pushes a page.
- PixelDestination: One place of the app shell.
- PixelGapX: A gap across, counted in pixels of the art.
- PixelGapY: A gap down, counted in pixels of the art.

### Rows and forms
- PixelField: Any control with its label over it and its help or error under it.
- PixelHoldToConfirm: A key that fills while it is held, for what can't be undone.

### Drawn in pixels
- PixelIcon: A pixel icon, in whole steps of its size.
- PixelIconData: A pixel icon of your own, from rows of # and dots.
- PixelText: Text in the pixel typeface, kept on the grid where it moves or is scaled.
- PixelGrid: How large one pixel is, to size a drawing of your own.
- PixelPaint: A drawing of your own in whole pixels.
- PixelFrames: Something of your own that moves in whole frames.
- PixelReveal: Shows and hides something row by row.

### Over the page
- showPixelDialog: Opens a dialog and waits for its answer.
- PixelSheet: The panel of a bottom sheet.
- PixelSideSheet: The panel of a side sheet.
- PixelContextMenu: Commands on a right click or a long press.
