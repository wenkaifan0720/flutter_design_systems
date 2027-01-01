---
look: spectrum
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the spectrum_ui package, the Spectrum design system: which part to use for
  what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a
  checklist to finish with. Use it whenever a Flutter app depends on spectrum_ui or imports
  package:spectrum_ui/spectrum_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation
  or theme is to be made, changed or reviewed.
lists:
  SpectrumTextTheme: theme.textTheme.body.m
  SpectrumColors: theme.colors.subdued
  SpectrumTone: SpectrumTone.positive
  SpectrumHue: SpectrumHue.indigo
  SpectrumIcons: SpectrumIcon(SpectrumIcons.add)
---

## Intro

Spectrum is a frame for people's work: grey ground, white panels with round corners, black headings. Pills decide, square
boxes are tools, and colour is left to what people make in the app.

## Set up

```sh
flutter pub add spectrum_ui
```

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

void main() => runApp(
  SpectrumApp(
    title: 'Harbour film',
    debugShowCheckedModeBanner: false,
    theme: SpectrumThemeData.light(),
    darkTheme: SpectrumThemeData.dark(),
    home: const ClipsPage(),
  ),
);
```

`SpectrumApp` is the whole app: light and dark after the device, page motion, toasts, the words of every part. Put no other
app widget around it. The accent is one of the look's hues, `SpectrumThemeData.light(accent: SpectrumHue.indigo)`, or a
brand's own, `SpectrumThemeData.light(accentColor: …)`; the same for `SpectrumThemeData.dark`.

Icons are `SpectrumIcon(SpectrumIcons.edit)`.

## A page

```dart
class ClipsPage extends StatefulWidget {
  const ClipsPage({super.key});

  @override
  State<ClipsPage> createState() => _ClipsPageState();
}

class _ClipsPageState extends State<ClipsPage> {
  final clips = [
    ('Boats at dawn', '0:42, two takes', SpectrumTone.positive, 'Cut'),
    ('The harbour master', '3:10, sound is thin', SpectrumTone.notice, 'Check'),
    ('Crane from below', '0:18', SpectrumTone.positive, 'Cut'),
    ('Rain on the pier', '1:05, no sound', SpectrumTone.neutral, 'New'),
  ];

  final chosen = <String>{};

  Future<void> _delete() async {
    final sure = await showSpectrumAlert(
      context: context,
      builder: (context) => SpectrumAlertDialog(
        title: const Text('Delete these clips?'),
        content: Text('${chosen.length} leave the film and the folder.'),
        actionLabel: 'Delete',
        cancelLabel: 'Keep',
        variant: SpectrumAlertVariant.destructive,
      ),
    );
    if (sure != true || !mounted) return;
    setState(() {
      clips.removeWhere((clip) => chosen.contains(clip.$1));
      chosen.clear();
    });
    showSpectrumToast(
      context,
      const Text('Clips deleted'),
      variant: SpectrumToastVariant.positive,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = SpectrumTheme.of(context);
    final list = SpectrumList(
      semanticLabel: 'Clips',
      children: [
        for (final (name, note, tone, state) in clips)
          SpectrumListTile(
            title: Text(name),
            description: Text(note),
            trailing: Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: SpectrumStatusLight(tone: tone, child: Text(state)),
            ),
            isSelected: chosen.contains(name),
            onSelectedChanged: (on) =>
                setState(() => on ? chosen.add(name) : chosen.remove(name)),
          ),
      ],
    );
    final about = SpectrumCard(
      variant: SpectrumCardVariant.secondary,
      title: const Text('About this film'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            'Five minutes about a harbour that wakes up. First cut on Friday.',
            style: theme.textTheme.body.m,
          ),
          const SpectrumProgressBar(value: .6, labelText: 'Cut'),
        ],
      ),
    );
    return SpectrumActionBar(
      count: chosen.length,
      label: (count) => '$count chosen',
      onClear: () => setState(chosen.clear),
      actions: [
        SpectrumActionButton(
          quiet: true,
          icon: const SpectrumIcon(SpectrumIcons.delete),
          onPressed: _delete,
          child: const Text('Delete'),
        ),
      ],
      child: CustomScrollView(
        slivers: [
          SpectrumSliverAppBar(
            title: 'Harbour film',
            actions: [
              SpectrumButton(
                variant: SpectrumButtonVariant.accent,
                onPressed: () =>
                    showSpectrumToast(context, const Text('A link is copied')),
                child: const Text('Share'),
              ),
            ],
          ),
          SpectrumSliverPage(
            sliver: SliverToBoxAdapter(
              child: MediaQuery.sizeOf(context).width >= 1024
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 24,
                      children: [
                        Expanded(flex: 2, child: list),
                        Expanded(child: about),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 24,
                      children: [list, about],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
```

- A page that scrolls is a `CustomScrollView`: `SpectrumSliverAppBar`, whose name stands large and goes up into the bar, then
  `SpectrumSliverPage` with the page's margins. Both hold a page to 1200; give both `maxWidth: 760` for a form, settings
  or one list.
- Because the page scrolls, its height has no end: a `Row` in it keeps `crossAxisAlignment: CrossAxisAlignment.start`.
- The act stands at the end of `SpectrumSliverAppBar`, in `actions:`; a form has it under its last field. Tools for the work stand in a
  `SpectrumToolbar` over it.
- Two to five main places: `SpectrumScaffold.branches` with a page for each. It is a bar on a phone, a column of icons from
  600, with names from 1000.
- Another page: `Navigator.of(context).push(SpectrumPageRoute<void>(builder: (context) => const ClipsPage()))`. The bar shows
  its way back by itself.
- A form is checked when it is sent: `SpectrumTextField` takes a `validator:`, the fields stand in Flutter's `Form`
  with a `GlobalKey<FormState>` as its key, and the button calls `form.currentState!.validate()`. What is wrong then
  stands at its field.

## Choices

| What decides something (save, share, next) | `SpectrumButton`, the pill | `SpectrumActionButton` |
| A tool that works on what is on the page | `SpectrumActionButton`, the box; `quiet: true` in a bar of many | `SpectrumButton` |
| Something to do with rows that are chosen | `SpectrumActionBar` round the list, with `isSelected:` on each `SpectrumListTile` | a menu on each row |
| The same facts of several records | `SpectrumDataTable` with its `SpectrumDataTableController`; on a phone a `SpectrumList` | a `SpectrumCard` for each record |
| Thousands of rows, or cells that people select, copy and type in as in a spreadsheet | `SpectrumDataGrid` | `SpectrumDataTable` with a field in every cell |
| How a thing stands | `SpectrumStatusLight` in a list; `SpectrumBadge` once on a card | a coloured row |
| A question that must be answered | `showSpectrumAlert` with a `SpectrumAlertDialog` | `showSpectrumDialog` |
| Fields of a form | `SpectrumForm` round `SpectrumTextField`; names at the side in a wide window with `labelPosition:` | a `Text` over a control |
| Settings of a thing beside the work | `SpectrumSideSheet`, or fields in a `SpectrumCard` at the end | a page of its own |
| A picture people made | `preview:` of a `SpectrumCard` | a picture as the page's ground |

## Rules

Each rule has a way to check it.

1. **Grey frame, coloured work.** Ground, panels and tools are grey, white and black. *Check: cover people's pictures and the
   one accent button; what is left has no colour but tones.*
2. **One accent button.** `SpectrumButtonVariant.accent` is what the page is for. The next is
   `SpectrumButtonVariant.primary`, black, then `SpectrumButtonVariant.secondary`. *Check: at most one accent; an open dialog
   counts as a page of its own.*
3. **Pills decide, boxes are tools.** *Check: read each button; if it changes what lies on the page, it is a
   `SpectrumActionButton`.*
4. **A tone says one thing.** `SpectrumTone.positive` is done, `SpectrumTone.notice` asks for care, `SpectrumTone.negative`
   is wrong, `SpectrumTone.informative` tells. Each comes with a word. *Check: no tone stands there because a page looked
   grey.*
5. **Tools don't jump.** A tool that can't be used now is grey in its place. *Check: choose something; no other tool moves.*
6. **One size in a row.** `SpectrumSize.m` everywhere; a dense panel is `SpectrumSize.s` as a whole. *Check: no two sizes
   beside each other.*
7. **No panel in a panel.** A `SpectrumList` has its frame already; inside a `SpectrumCard` it is `quiet: true`. *Check:
   follow each panel down.*
8. **Text styles by role.** `theme.textTheme.title.m` for a part's name, `theme.textTheme.body.m` to read,
   `theme.textTheme.detail.m` for small labels. Quieter words take `theme.colors.subdued`. *Check: no `TextStyle(`.*
9. **Its own distances.** 12 in a panel, 24 between panels, 8 between tools. *Check: no other number in a `SizedBox`, a
   `Padding` or the `spacing:` of a `Row` or `Column`.*

## Never

- No `SpectrumButtonVariant.genai` or `SpectrumButtonVariant.premium` for an act that is neither.
- No shadow on what lies on the page: only what floats has one.
- No name, sign or picture of the company: this is a look after its open system.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

SpectrumTheme.of(context)

## App in the test

## More parts

### Page
- SpectrumApp: The app itself: the look in light and dark mode, page motion, toasts.
- SpectrumSliverAppBar: The bar of a page that scrolls, with its large name.
- SpectrumSliverPage: What a page holds, in the middle of a wide window.
- SpectrumPageRoute: Pushes a page.
- SpectrumDestination: One place of the app shell.
- SpectrumIcon: An icon in one colour.
- SpectrumIllustration: A picture in lines, for an empty page or a drop place.

### Tools and work
- SpectrumActionButton: A tool: words, an icon or both in a square box.
- SpectrumToggleButton: A tool that is on or off.
- SpectrumActionBar: What can be done with the rows that are chosen, over the foot of a list or a table.
- SpectrumStatusLight: A coloured dot before a word, for how something stands.
- SpectrumTagGroup: Several tags that belong together.
- SpectrumSelectBoxes: Large boxes with a picture, to choose one of a few things.
- SpectrumContextualHelp: A small sign beside a name, with a few words about it.

### Rows and forms
- SpectrumForm: Fields one under another, with one size and one place for their names.
- SpectrumField: Any control with its name over it and its help or error under it.
- SpectrumDateField: A day typed in a form.
- SpectrumHoldToConfirm: A button that fills while it is held, for what can't be undone.

### Over the page
- showSpectrumAlert: Asks a question that must be answered, true for the main button.
- SpectrumAlertDialog: That question: two or three buttons, the main one last.
- showSpectrumDialog: Opens a larger panel, such as a form.
- SpectrumSideSheet: Details beside the work.
- SpectrumContextMenu: Commands on a right click or a long press.
