---
look: studio
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the studio_ui package, the Studio design system: which part to use for
  what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a
  checklist to finish with. Use it whenever a Flutter app depends on studio_ui or imports
  package:studio_ui/studio_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation
  or theme is to be made, changed or reviewed.
lists:
  StudioTextTheme: theme.textTheme.body
  StudioColors: theme.colors.legendMuted
  StudioSpacing: StudioSpacing.regular
  StudioTagTone: StudioTagTone.lit
texts:
  class: StudioLocalizations
  extended: DefaultStudioLocalizations
  change: dataTableEmptyLabel
  to: No files yet
---

## Intro

Studio is an app as recording gear: brushed metal, keys that light, glass windows with lit figures, faders, knobs and level
meters. Controls stand on the metal, what people read stands on glass, and one lamp colour says what is live.

## Set up

```sh
flutter pub add studio_ui lucide_icons_flutter
```

```dart
import 'package:studio_ui/studio_ui.dart';

void main() => runApp(
  const StudioApp(
    title: 'Session',
    debugShowCheckedModeBanner: false,
    home: SessionPage(),
  ),
);
```

`StudioApp` is the whole app: silver in light mode and graphite in dark mode after the device, page motion, toasts, the words
of every part. Put no other app widget around it. For a finish of your own give it two themes:
`StudioThemeData.from(indicator: …, finish: …)` as `theme:` and the same with `brightness: Brightness.dark` as
`darkTheme:`. `indicator:` is the lamps' colour, `finish:` the metal's.

Icons are `Icon(LucideIcons.mic)`, from the import above.

## A page

```dart
class SessionPage extends StatefulWidget {
  const SessionPage({super.key});

  @override
  State<SessionPage> createState() => _SessionPageState();
}

class _SessionPageState extends State<SessionPage> {
  final takes = [
    ('Take 3', 'the slow ending', '4:12'),
    ('Take 2', 'breath before the bridge', '4:05'),
    ('Take 1', 'too fast', '3:41'),
  ];

  String loaded = 'Take 3';
  bool playing = false;
  bool recording = false;
  double voice = .7;
  double guitar = .5;

  Future<void> _delete(int i) async {
    final take = takes[i];
    final sure = await showStudioDialog<bool>(
      context: context,
      builder: (context) => StudioDialog(
        title: Text('Delete ${take.$1}?'),
        content: const Text('Its recording goes with it.'),
        actions: [
          StudioButton(
            const Text('Keep'),
            onPressed: () => Navigator.of(context).pop(false),
          ),
          StudioButton(
            const Text('Delete'),
            isDestructiveAction: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => takes.remove(take));
    showStudioToast(
      context,
      '${take.$1} deleted',
      actionLabel: 'Undo',
      onAction: () => setState(() => takes.insert(i, take)),
    );
  }

  Widget _channel(String name, double value, ValueChanged<double> onChanged) =>
      Row(
        spacing: StudioSpacing.regular,
        children: [
          SizedBox(width: 72, child: StudioLegend(Text(name))),
          Expanded(
            child: StudioFader(
              value: value,
              semanticLabel: '$name level',
              onChanged: onChanged,
            ),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final length =
        [
          for (final take in takes)
            if (take.$1 == loaded) take.$3,
        ].firstOrNull ??
        '0:00';
    final deck = StudioPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: StudioSpacing.large,
        children: [
          StudioReadout(recording ? '0:07' : length),
          StudioMeter(
            level: playing || recording ? .62 : 0,
            peak: playing || recording ? .8 : null,
            semanticLabel: 'Level',
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: StudioSpacing.large,
            children: [
              StudioTransportKey(
                icon: const Icon(LucideIcons.rotateCcw),
                tooltip: 'Back to the start',
                onPressed: () {},
              ),
              StudioTransportKey(
                icon: Icon(playing ? LucideIcons.pause : LucideIcons.play),
                tooltip: playing ? 'Pause' : 'Play',
                lit: playing,
                onPressed: recording
                    ? null
                    : () => setState(() => playing = !playing),
              ),
              StudioTransportKey(
                icon: Icon(recording ? LucideIcons.square : LucideIcons.circle),
                tooltip: recording ? 'Stop' : 'Record',
                record: true,
                lit: recording,
                onPressed: () => setState(() {
                  recording = !recording;
                  playing = false;
                }),
              ),
            ],
          ),
          _channel('Voice', voice, (next) => setState(() => voice = next)),
          _channel('Guitar', guitar, (next) => setState(() => guitar = next)),
        ],
      ),
    );
    final list = StudioListGroup(
      header: const Text('Takes'),
      children: [
        for (final (i, (name, note, length)) in takes.indexed)
          StudioListTile(
            title: Text(name),
            subtitle: Text('$length, $note'),
            leading: StudioLamp(on: name == loaded),
            semanticLabel: name == loaded ? '$name, loaded' : null,
            showChevron: false,
            onTap: () => setState(() => loaded = name),
            trailing: StudioIconButton(
              icon: const Icon(LucideIcons.trash2),
              tooltip: 'Delete $name',
              onPressed: () => _delete(i),
            ),
          ),
      ],
    );
    return StudioScreen(
      topBar: StudioAppBar(
        title: const Text('Session'),
        actions: [
          StudioButton(
            const Text('Export'),
            onPressed: takes.isEmpty
                ? null
                : () => showStudioToast(context, 'The takes are exported'),
          ),
        ],
      ),
      body: MediaQuery.sizeOf(context).width >= 1024
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: StudioSpacing.extraLarge,
              children: [
                Expanded(child: deck),
                Expanded(child: list),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: StudioSpacing.extraLarge,
              children: [deck, list],
            ),
    );
  }
}
```

- The body scrolls by itself: put no `ListView` or `SingleChildScrollView` round it. For hundreds of rows set
  `scroll: false` on `StudioScreen` and give it a `ListView.builder`.
- Because the body scrolls, its height has no end: a `Row` in it keeps `crossAxisAlignment: CrossAxisAlignment.start`.
- `StudioScreen` holds the bar, the body and the foot on one column, 1200 wide; `maxWidth: 760` for a form, settings or one
  list.
- The act stands with what it acts on, as the keys above, or at the end of `StudioAppBar`, in `actions:`. A form has it in
  the `footer:` of `StudioScreen`.
- Two to five main places: `StudioAppShell.branches` with a page for each. It is a bank of keys on a phone, a rail from 600
  and a panel down the side from 1024; its `action:` is a `StudioShellAction`.
- On a computer controls and rows are 36 high; on a phone and a tablet they are 44 high. That comes by itself. Set `device: StudioDevice.mobile` on `StudioApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(StudioPageRoute<void>(builder: (context) => const SessionPage()))`. The bar shows
  its way back by itself.
- A form is checked when it is sent: `StudioForm` stands round the whole `StudioScreen`, `StudioTextFormField` takes a
  `validator:`, and the button in `footer:`, in a `Builder` of its own, calls `StudioForm.submit(context)`. What is
  wrong then stands at its field.

## Choices

| Controls that belong together | `StudioPanel`: a module of metal | `StudioDisplay` |
| Something to read (notes, an episode, a list) | `StudioDisplay`; rows in a `StudioListGroup` | text on a `StudioPanel` |
| Thousands of rows, or cells that people select, copy and type in as in a spreadsheet | `StudioDataGrid` | `StudioDataTable` with a field in every cell |
| A level that is set by ear or eye (volume, light, mix) | `StudioFader`; `StudioKnob` where several stand close together | `StudioTextField` with a number |
| A level that is measured | `StudioMeter` | `StudioProgressBar` |
| A figure people check often (a time, a count) | `StudioReadout` | large plain text |
| Start and stop something that runs | `StudioTransportKey`, lit while it runs | `StudioButton` with a word that changes |
| Fields of a form | `StudioTextFormField` in a `StudioForm`; any other control under a label in a `StudioFormField` | a `StudioLegend` over a control |
| On or off in settings | `StudioListTile.toggle` in a `StudioListGroup` | `StudioLamp` as a button |
| A state | `StudioLamp` with a word beside it, or a `StudioTag` | a coloured word |

## Rules

Each rule has a way to check it.

1. **Controls on metal, reading on glass.** Keys, faders and knobs stand on a `StudioPanel` or the page; lists and longer
   text on a `StudioDisplay` or in a `StudioListGroup`, which is glass already. *Check: no fader on glass, no paragraph on
   metal.*
2. **A light means live.** The lamps' colour is on what is on, playing or measured. *Check: turn everything off; nothing on
   the page is lit but the one main key.*
3. **One lit key.** `StudioButton.lit`, or a `StudioTransportKey` that is `lit:`, is the act of the page. Every other is a
   `StudioButton` in the metal, or a `StudioButton.text` for the least. Keys side by side have one height and their words on
   one line. *Check: at most one lit key while nothing runs; an open dialog counts as a page of its own.*
4. **Red is for recording and for what destroys.** `record: true` on `StudioTransportKey`, `isDestructiveAction: true` on
   `StudioButton`. *Check: no other red.*
5. **Gear only where something is set or measured.** A knob turns a value, a meter shows a level, a readout a figure.
   *Check: no knob, screw, lamp or meter stands there as decoration.*
6. **Every control has its printed word.** `StudioLegend` beside or over it, or its own label; a `StudioTransportKey` has a `tooltip:`.
   *Check: read the page aloud; no control is without a name.*
7. **No panel in a panel.** A `StudioDisplay` may be set into a `StudioPanel`, nothing deeper. *Check: follow each down.*
8. **Text styles by role.** `theme.textTheme.title` for a part's name, `theme.textTheme.body` to read,
   `theme.textTheme.secondary` for a note. Quieter words take `theme.colors.legendMuted`. *Check: no `TextStyle(`.*
9. **Its own distances.** `StudioSpacing.regular` between things in a panel, `StudioSpacing.large` between its groups,
   `StudioSpacing.extraLarge` between parts of the page. *Check: no plain number in a `Padding` or the `spacing:` of a
   `Row` or `Column`.*

## Never

- No wood, no leather, no photo of gear: the metal is drawn by the look.
- No coloured panels beside each other: one finish for the whole app.
- No figures in a `StudioReadout` that people have to type: that is a `StudioTextField`.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

context.studioTheme

## App in the test

## More parts

### Page
- StudioApp: The app itself: the look in light and dark mode, page motion, toasts.
- StudioScreen: One page: its bar, its scrolling body and its foot on one column.
- StudioPageRoute: Pushes a page.
- StudioDestination: One place of the app shell.
- StudioShellAction: The app's one act beside its places.

### Gear
- StudioDisplay: A pane of glass set into the metal, for what people read.
- StudioReadout: A figure in a lit window: a time, a level, a count.
- StudioTransportKey: A large round key: play, pause, record.
- StudioLamp: A small light for a state, with a word beside it.
- StudioLampRing: A ring of small lamps for a part of a whole.
- StudioLegend: A short printed word over a control.

### Rows and forms
- StudioForm: The fields of a form, checked together.
- StudioTextFormField: A text field that takes part in a form.
- StudioFieldset: Controls that answer one question, under one label.
- StudioCheckRow: A box to tick with its words.
- StudioHoldToConfirm: A key that sinks as it is held, for what can't be undone.

### Over the page
- showStudioDialog: Opens a dialog and waits for its answer.
- StudioSheet: The plate of a bottom sheet.
