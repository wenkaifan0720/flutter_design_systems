---
look: brutal
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the brutal_ui package, the Brutalism design system: square boxes in
  heavy rules, flat blocks of colour, hard shadows under what is pressed. Which part to use for what, its exact names and
  parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use
  it whenever a Flutter app depends on brutal_ui or imports package:brutal_ui/brutal_ui.dart and any screen, form, list,
  settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed.
lists:
  BrutalTextTheme: theme.textTheme.secondary
  BrutalColors: theme.colors.lead
  BrutalSpacing: BrutalSpacing.regular
  BrutalTagTone: BrutalTagTone.strong
texts:
  class: BrutalLocalizations
  change: chooseFileLabel
  to: Browse
---

## Intro

Brutalism is ink on paper: square boxes in heavy black rules, large bold words, and one flat block of colour that says what
the page is about. What can be pressed stands on a hard shadow and sinks into it.

## Set up

```sh
flutter pub add brutal_ui lucide_icons_flutter
```

```dart
import 'package:brutal_ui/brutal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() => runApp(
  const BrutalApp(
    title: 'Cellar Bar',
    debugShowCheckedModeBanner: false,
    home: TonightPage(),
  ),
);
```

`BrutalApp` is the whole app: light and dark after the device, the paper, page motion, toasts, the words of every part.
Put no other app widget around it. For a brand give it two themes:
`BrutalThemeData.from(signal: …, lead: …, brightness: Brightness.light)` as `theme:` and the same with
`Brightness.dark` as `darkTheme:`. The signal fills the main button, the lead colour the page's block; words on both are
black, so take bright colours.

`BrutalStyle(depth: …)` is how deep the hard shadow is: 1 as Brutalism is drawn, 0 with none.

Icons are `Icon(LucideIcons.plus)`, from the import above.

## A page

```dart
class TonightPage extends StatefulWidget {
  const TonightPage({super.key});

  @override
  State<TonightPage> createState() => _TonightPageState();
}

class _TonightPageState extends State<TonightPage> {
  int place = 0;
  final going = <String>{'Tin Orchestra'};

  Future<void> _book(String band) async {
    final sure = await showBrutalDialog<bool>(
      context: context,
      builder: (context) => BrutalDialog(
        title: Text('Book $band?'),
        content: const Text('€ 14 at the door. Give it back until six.'),
        actions: [
          BrutalDialogAction(
            label: const Text('Not now'),
            onPressed: () => Navigator.of(context).pop(false),
          ),
          BrutalDialogAction(
            label: const Text('Book'),
            isDefaultAction: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => going.add(band));
    showBrutalToast(context, '$band is booked');
  }

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final text = theme.textTheme;
    final onBlock = theme.colors.onBlock;
    final tonight = BrutalBlock(
      lead: true,
      color: theme.colors.lead,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: BrutalSpacing.medium,
        children: [
          Text('Doors at 20:00', style: text.label.copyWith(color: onBlock)),
          Text('Paper Lions', style: text.display.copyWith(color: onBlock)),
          Text(
            'Two drums, one bass, no singer.',
            style: text.body.copyWith(color: onBlock),
          ),
          BrutalButton.filled(
            onPressed: () => _book('Paper Lions'),
            child: const Text('Book a place'),
          ),
        ],
      ),
    );
    final figures = Row(
      spacing: BrutalSpacing.regular,
      children: const [
        Expanded(child: BrutalStat(label: 'Places left', value: '38')),
        Expanded(child: BrutalStat(label: 'Door price', value: '€ 14')),
      ],
    );
    final week = BrutalListGroup(
      header: const Text('This week'),
      children: [
        for (final (band, day) in const [
          ('Tin Orchestra', 'Thu 21:00'),
          ('Marguerite & Sons', 'Fri 20:30'),
          ('Night Bus', 'Sat 22:00'),
        ])
          BrutalListTile(
            title: Text(band),
            subtitle: Text(day),
            trailing: going.contains(band)
                ? const BrutalTag(Text('Booked'), tone: BrutalTagTone.strong)
                : null,
            onTap: () => _book(band),
          ),
      ],
    );
    return BrutalAppShell(
      brand: const BrutalBrand('Cellar Bar'),
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      destinations: const [
        BrutalDestination(
          icon: Icon(LucideIcons.music),
          label: Text('Tonight'),
        ),
        BrutalDestination(
          icon: Icon(LucideIcons.calendar),
          label: Text('Dates'),
        ),
        BrutalDestination(
          icon: Icon(LucideIcons.ticket),
          label: Text('Tickets'),
        ),
      ],
      child: BrutalScreen(
        topBar: const BrutalAppBar(title: Text('Tonight'), large: true),
        body: MediaQuery.sizeOf(context).width >= 1024
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: BrutalSpacing.extraLarge,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: BrutalSpacing.large,
                      children: [tonight, figures],
                    ),
                  ),
                  Expanded(child: week),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: BrutalSpacing.large,
                children: [tonight, figures, week],
              ),
      ),
    );
  }
}
```

- `BrutalAppShell` is the app's frame: its places are a bar along a phone's foot, a rail from 600 wide and a list down
  the side from 1024. `BrutalAppShell.branches` keeps each place's own pages.
- `BrutalScreen` is every page. Its body scrolls by itself, in the page's margins and at most 1200 wide: put no
  `ListView` and no `Expanded` round it. For a list of hundreds of rows set `scroll: false` on `BrutalScreen` and give it a
  `ListView.builder`. A page that is one form has it in a `ConstrainedBox` at most 760 wide, at the start of the line.
- The page's main act is a `BrutalButton.filled` on the lead block, or fixed in the `footer:` of `BrutalScreen` where the
  page is something to finish (a form, an order).
- The words of `theme.textTheme` are in the colour of the page's text. On a coloured block give them
  `theme.colors.onBlock`, as above, or they turn white on a bright block in the dark.
- On a computer controls are 40 high; on a phone and a tablet they are 48 high. That comes by itself. Set `device: BrutalDevice.mobile` on `BrutalApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(BrutalPageRoute<void>(builder: (context) => const TonightPage()))`. Its
  `BrutalAppBar` takes `leading: BrutalAppBar.autoLeading(context)` for the way back.

## Choices

| What the page is about (tonight's concert, the open question, the sum) | one `BrutalBlock(lead: true, color: theme.colors.lead)` with its largest words | a picture, or several coloured blocks |
| One subject with its own content and acts | `BrutalBlock` without a colour | blocks inside blocks |
| A headline figure | `BrutalStat`; two to four of them in a `Row`, all with the same parts | large text in a `BrutalBlock` |
| Two or more tools side by side | `BrutalButtonGroup`: cells that share their rules | `BrutalIconButton`s in a `Row` |
| A small whole number (places, copies) | `BrutalStepper` | `BrutalSlider` |
| How something stands (paid, late) | `BrutalTag` with a `tone:` | coloured text |
| A setting with its switch | `BrutalListTile` with a `BrutalSwitch` as `trailing:`, in a `BrutalListGroup` | `BrutalSwitch` set beside a text by hand |
| A setting that opens a page | `BrutalListTile` with its answer in `trailingText:` | the answer joined to the title |
| Fields of a form | Flutter's `Form` round a `Column` with `BrutalSpacing.regular` between them; `BrutalTextField` checks its text, `BrutalFormField` goes round a control without a name | labels written by hand |
| An answer that is needed before going on (delete, discard) | `showBrutalDialog` with a `BrutalDialog` and its `BrutalDialogAction`s | `showBrutalSheet`, `showBrutalToast` |

## Rules

Each rule has a way to check it.

1. **One block of colour.** A page has one block in `theme.colors.lead`, and it says what the page is about. All else is
   ink on paper. The other colours of `theme.colors.blocks` are for charts and people. A page that has nothing to say
   first has no block. *Check: count the coloured `BrutalBlock`s on each page; one or none.*
2. **One orange button.** `BrutalButton.filled` is the page's one main act, `BrutalButton` any other, `BrutalButton.text`
   the least. An open dialog or sheet counts as a page. *Check: at most one can be seen at a time.*
3. **A shadow means press.** The hard shadow is under what can be pressed, and under the lead block. The parts bring it.
   *Check: no `BoxShadow`, and nothing that only shows has a shadow.*
4. **Side by side alike.** Buttons side by side have one height and one line of words: only the colour says which is the main
   one. *Check at 360: no button of a pair breaks into two lines.*
5. **Boxes share their rules.** Rows stand in one `BrutalListGroup`, tools in one `BrutalButtonGroup`, panels that open in
   one `BrutalDisclosureGroup`. Boxes that don't belong together stand `BrutalSpacing.large` apart.
   *Check: no two boxes stand with a gap of a few pixels, or touch with two rules side by side.*
6. **Square and flat.** No round corner, no gradient, no see-through colour, no picture that fades out.
   *Check: no `BorderRadius`, `Opacity` or `withValues` in the app.*
7. **The words are the ornament.** One `theme.textTheme.display` to a page, on the block; `theme.textTheme.title` for a
   box's name; `theme.textTheme.body` to read; `theme.textTheme.secondary` for a note. At most four sizes. Write normal
   words: `BrutalSectionHeader`, `BrutalTag` and `header:` of `BrutalListGroup` set the capitals.
   *Check: no `TextStyle`, no words typed in capitals.*
8. **On the grid.** `BrutalSpacing.regular` in a box and between figures, `BrutalSpacing.large` between boxes on a phone,
   `BrutalSpacing.extraLarge` between columns, `BrutalSpacing.medium` between the lines of a block.
   *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*
9. **Chosen is ink.** What is chosen is turned over: paper words on black, by the part itself or by `selected:` on a
   `BrutalListTile`.
   *Check: no chosen thing is only tinted.*

## Never

- No soft shadow, no blur, no grey box to set something apart: a rule does that.
- No tilted, overlapping or torn pieces: order is what makes the heavy rules bearable.
- No icon as decoration; no emoji.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

BrutalTheme.of(context)

## App in the test

## More parts

### Page
- BrutalApp: The app itself: theme, dark theme, paper, toasts, page motion.
- BrutalScreen: Every page: its bar, its scrolling body, its footer with the main act.
- BrutalPageRoute: Pushes a page.
- BrutalBrand: The app's name over its places.
- BrutalAppBarAction: A cell with an icon at the end of a BrutalAppBar.
- BrutalShellAction: The app's one act beside its places.

### Boxes and rows
- BrutalDisclosureGroup: Headings that open, in one ruled box.
- BrutalHoldToConfirm: A button that has to be held, for a step that takes something away.

### Over the page
- showBrutalDialog: Shows a dialog and gives back its answer.
- BrutalDialogAction: A cell at the foot of a BrutalDialog.
- BrutalSheet: The sheet that showBrutalSheet raises: a title, its content, its foot.
- BrutalContextMenu: Commands on a right click or a long press.
