---
look: terminal
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the terminal_ui package, the Terminal design system: which component to
  use for what, its exact names and parameters, how a page is laid out on a phone and a desktop, in light and dark, and a
  checklist to finish with. Use it whenever a Flutter app depends on terminal_ui or imports
  package:terminal_ui/terminal_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation
  or theme is to be made, changed or reviewed.
lists:
  TermThemeData: theme.accent
  TermGrid: context.termGrid.cellWidth
  TermTone: TermTone.success
  TermGlyphs: context.termGlyphs.check
texts:
  class: TermLocalizations
  extended: DefaultTermLocalizations
  change: noCommandLabel
  to: unknown command
---

## Intro

Terminal looks like a good terminal program: everything is on a grid of characters, frames are drawn in lines with the title in
the top one, buttons are in brackets, a chosen row is grey, and every action shows its shortcut.

## Set up

```sh
flutter pub add terminal_ui
```

```dart
import 'package:flutter/services.dart';
import 'package:terminal_ui/terminal_ui.dart';

void main() => runApp(
  const TermApp(
    title: 'backups',
    debugShowCheckedModeBanner: false,
    home: BackupsPage(),
  ),
);
```

`TermApp` is the whole app: light and dark as the device is set, page transitions, toasts and the components' texts. Put no
other app widget around it. For your own accent colour give it `TermThemeData.dark(accent: …)` as `darkTheme:` and
`TermThemeData.light(accent: …)` as `theme:`.

An icon is a character in a `Text`, such as `Text('≡')`; no icon package is needed.

## A page

```dart
class BackupsPage extends StatefulWidget {
  const BackupsPage({super.key});

  @override
  State<BackupsPage> createState() => _BackupsPageState();
}

class _BackupsPageState extends State<BackupsPage> {
  final runs = [
    ('today 04:00', '4.2 gb in 6 min', true),
    ('yesterday 04:00', '3.9 gb in 5 min', true),
    ('friday 04:00', 'the disk was full', false),
    ('thursday 04:00', '4.0 gb in 6 min', true),
  ];

  bool running = false;

  void _run() => setState(() => running = true);

  Future<void> _delete(int i) async {
    final run = runs[i];
    final sure = await showTermConfirmDialog(
      context: context,
      title: const Text('delete backup'),
      message: Text('“${run.$1}” is gone for good.'),
      confirmLabel: 'delete',
      cancelLabel: 'keep',
      isDestructiveAction: true,
    );
    if (sure != true || !mounted) return;
    setState(() => runs.remove(run));
    showTermToast(context, message: 'backup deleted', tone: TermTone.success);
  }

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid;
    final disk = TermPane(
      title: const Text('disk'),
      trailing: const Text('nas-01'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TermMeter(
            value: .72,
            label: const Text('used'),
            reading: const Text('720 of 1000 gb'),
          ),
          SizedBox(height: grid.lines(1)),
          Text(
            running ? 'next: running now' : 'next: tomorrow 04:00',
            style: context.termTheme.dimStyle,
          ),
        ],
      ),
    );
    final list = TermPane.list(
      title: const Text('last runs'),
      children: [
        for (final (i, (time, note, good)) in runs.indexed)
          TermListTile(
            leading: Text(good ? '✓' : '✗'),
            title: Text(time),
            subtitle: Text(note),
            action: TermIconButton(
              glyph: const Text('×'),
              semanticLabel: 'delete the backup of $time',
              onPressed: () => _delete(i),
            ),
          ),
      ],
    );
    const week = TermPane(
      title: Text('size'),
      child: TermBarChart(
        unit: 'gb',
        semanticLabel: 'Size of each backup of this week in gigabytes',
        bars: [
          ('mon', 3.8),
          ('tue', 4.1),
          ('wed', 4),
          ('thu', 4),
          ('sat', 3.9),
        ],
      ),
    );
    // A button only shows its shortcut; the page sets it up.
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyR): () {
          if (!running) _run();
        },
      },
      child: Focus(
        autofocus: true,
        includeSemantics: false,
        child: TermScaffold(
          statusLine: TermStatusLine(
            mode: Text(running ? 'RUNNING' : 'IDLE'),
            segments: [TermStatusSegment('${runs.length} backups')],
            keys: const [(keys: 'r', label: 'run now')],
          ),
          body: TermScreen(
            title: const Text('backups'),
            maxCols: 132,
            actions: [
              TermButton.filled(
                label: const Text('run now'),
                shortcut: const SingleActivator(LogicalKeyboardKey.keyR),
                onPressed: running ? null : _run,
              ),
            ],
            body: grid.colsIn(MediaQuery.sizeOf(context).width) >= 113
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            disk,
                            SizedBox(height: grid.lines(1)),
                            week,
                          ],
                        ),
                      ),
                      SizedBox(width: grid.cols(2)),
                      Expanded(child: list),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      disk,
                      SizedBox(height: grid.lines(1)),
                      list,
                      SizedBox(height: grid.lines(1)),
                      week,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
```

- The body scrolls by itself: put no `ListView` or `SingleChildScrollView` around it. For hundreds of rows make the
  `body:` of `TermScaffold` a `Column` of a `TermTopBar` and an `Expanded` `ListView.builder`.
- Because the body scrolls, it has no limit to its height: a `Row` in it needs `crossAxisAlignment: CrossAxisAlignment.start`.
- The main action of a page is a `TermButton.filled` in the `actions:` of `TermScreen`, with its `shortcut:`, which the
  `TermStatusLine` shows too. A form has it below its last field. Nothing floats over the text.
- Two to five main pages: `TermScaffold.branches` with a `TermScreen` for each. It shows them in a bar at the bottom of a
  phone, in a rail from 600 wide and in a side bar from 1100.
- On a computer a row is one line high; on a phone and a tablet it is two lines high. That comes by itself. Set `device: TermDevice.mobile` on `TermApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(TermPageRoute<void>(builder: (context) => const BackupsPage()))`. The back
  button comes by itself.

## Choices

| A section of a page | `TermPane` with its `title:` | a heading above plain text |
| Rows | `TermPane.list` with `TermListTile` | `TermPane` with a `Column` of texts |
| Thousands of rows, or cells that people select, copy and type in as in a spreadsheet | `TermDataGrid` | `TermDataTable` with a field in every cell |
| How full something is | `TermMeter`, with its number as `reading:` | `TermGauge` |
| Values of a week | `TermBarChart`; `TermSparkline` in one line | `TermLineChart` for five numbers |
| A question before something is deleted | `showTermConfirmDialog`: a yes or no question | `TermDialog` with buttons of your own |
| Fields of a form | `TermTextField`, one below the other; `TermFieldset` around others | `TermTextField` in several columns |
| What is going on, and the shortcuts | `TermStatusLine` | a line of small text below the title |
| All actions, for the keyboard | `TermCommandPalette` | a page of buttons |

## Rules

Each rule has a way to check it.

1. **Everything is on the grid.** Widths are `grid.cols(…)`, heights `grid.lines(…)`, from `context.termGrid`. *Check: no
   number of pixels in a `SizedBox`, a `Padding` or a `Row`.*
2. **One text size.** Bold and grey say what matters: `theme.textStyle`, `theme.boldStyle`,
   `theme.dimStyle`; `theme.displayStyle` for one large number at most. *Check: no `TextStyle(`, no `fontSize:`.*
3. **Lower case.** Titles, buttons and messages are short and in lower case; capitals are for the `mode:` of
   `TermStatusLine`. *Check: read the buttons; none begins with a capital.*
4. **Every action has a shortcut.** `shortcut:` on a `TermButton` and the `keys:` of `TermStatusLine` only show it,
   both written in the same way (`^S` for Ctrl and S); a `CallbackShortcuts` around the page makes it work,
   as above. Use a letter alone only where nothing is typed; on a page with a field add Ctrl. *Check: do the page's main
   action without the mouse.*
5. **One filled button.** `TermButton.filled` is the main action of the page; all others are a `TermButton`.
   *Check: at most one can be seen; an open dialog counts as a page.*
6. **Never by colour alone.** A state has a character too: `✓`, `✗`, `!`, `i`. A `TermTone` on `TermTag`, `TermBanner` and
   `showTermToast` adds it. *Check: the page can be understood without its colours.*
7. **No frame in a frame.** Put no `TermPane` into a `TermPane`. *Check: look inside each `TermPane`.*
8. **Nothing slides.** What opens or closes does so in place. *Check: no `AnimatedContainer`, no slide of your own, no
   floating button, no carousel.*
9. **A limited width.** `maxCols: 132` on `TermScreen` for a page of several panes, `maxCols: TermScreen.formCols` for
   a form, settings or one list. *Check at 1440 and 2560: no line of text is as wide as the window.*

## Never

- No round corners, no shadows, no icons with curves, no pictures as decoration.
- No falling green characters, no typing animation for text people wait for, no effects of an old screen unless asked for.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

context.termTheme

## App in the test

## More parts

### Screen
- TermApp: The app itself: light and dark theme, page transitions, toasts.
- TermScreen: Every page: its top bar and its scrolling body.
- TermPageRoute: Pushes a page.
- TermNavigationDestination: A page of the app in a TermScaffold, with its shortcut.
- TermStatusLine: The line at the bottom: what is going on, and the shortcuts.
- TermStatusSegment: A text in the status line.
- TermGrid: The size of a cell, for all widths and heights.

### Rows and forms
- TermFieldset: Controls that belong together, under one label.
- TermTimeField: A field to type a time.
- TermHoldToConfirm: A button that has to be held, for what can't be undone.

### Over the page
- showTermConfirmDialog: Asks a yes or no question and waits for the answer.
- showTermDialog: Opens a dialog of your own.
- showTermSheet: Opens a sheet at the bottom.
- showTermActionSheet: A few actions for one thing.
- TermContextMenu: A menu on a right click or a long press.

### Drawing
- TermBracketSet: The brackets around buttons, checkboxes and chips, for the whole app.
- TermSpinnerFrames: The characters of the loading animation.
- TermBarGlyphs: The characters of progress bars and meters.
- TermCrt: The effects of an old screen; none by default.
- TermPagePattern: Bars across the background of the page; none by default.
- TermPageGround: The background of a page with its bars, for a page that is no TermScreen or TermScaffold.
