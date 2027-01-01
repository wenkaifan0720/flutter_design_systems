---
look: clay
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the clay_ui package, the Claymorphism design system: soft, rounded pieces
  of matte clay on a pale ground, with one coral key. Which part to use for what, its exact names and parameters, how a
  page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a
  Flutter app depends on clay_ui or imports package:clay_ui/clay_ui.dart and any screen, form, list, settings page,
  tracker, dialog, menu, chart, navigation or theme is to be made, changed or reviewed.
lists:
  ClayTextTheme: theme.textTheme.secondary
  ClayColors: theme.colors.textSecondary
  ClayTint: ClayTint.mint
  ClaySpacing: ClaySpacing.large
  ClayTagTone: ClayTagTone.success
texts:
  class: ClayLocalizations
  change: chooseFilesLabel
  to: Browse
---

## Intro

Claymorphism is a table with soft pieces of clay on it. What can be taken up or pressed stands up from the table, what is
filled in is pressed into it, and one coral key is the thing to do.

## Set up

```sh
flutter pub add clay_ui lucide_icons_flutter
```

```dart
import 'package:clay_ui/clay_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() => runApp(
  const ClayApp(
    title: 'Window Sill',
    debugShowCheckedModeBanner: false,
    home: PlantsPage(),
  ),
);
```

`ClayApp` is the whole app: light and dark after the device, the ground under every page, page motion, toasts, the words of
every part. Put no other app widget around it. For a brand give it
`ClayThemeData.from(accent: …, brightness: Brightness.light)` as `theme:` and the same with `Brightness.dark` as
`darkTheme:`: the accent takes the coral's place.

`ClayStyle(depth: …)` is how high a part stands: 1 as Clay is drawn, 0 flat.

Icons are `Icon(LucideIcons.plus)`, from the import above.

## A page

```dart
class PlantsPage extends StatefulWidget {
  const PlantsPage({super.key});

  @override
  State<PlantsPage> createState() => _PlantsPageState();
}

class _PlantsPageState extends State<PlantsPage> {
  static const plants = [
    ('Fern', 'A glass, twice a week', LucideIcons.sprout, ClayTint.mint),
    ('Lemon tree', 'Two glasses, on Mondays', LucideIcons.citrus, ClayTint.butter),
    ('Olive', 'Half a glass', LucideIcons.treeDeciduous, ClayTint.sky),
    ('Orchid', 'A dip in water', LucideIcons.flower2, ClayTint.rose),
  ];
  int place = 0;
  final watered = {'Fern'};

  void _water(String plant) {
    setState(() => watered.contains(plant) ? watered.remove(plant) : watered.add(plant));
    if (watered.length == plants.length) {
      showClayToast(context, 'All done until Thursday');
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final theme = ClayTheme.of(context);
    final text = theme.textTheme;
    final fill = theme.colors.tint(ClayTint.mint);
    final onFill = theme.colors.onColor(fill);
    final today = ClayCard(
      color: fill,
      child: Row(
        spacing: ClaySpacing.roomy,
        children: [
          ClayProgressRing(
            size: 96,
            value: watered.length / plants.length,
            color: theme.colors.success,
            semanticLabel: 'Watered today',
            child: Text(
              '${watered.length}/${plants.length}',
              style: text.title.copyWith(color: onFill),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: ClaySpacing.tight,
              children: [
                Text('Watered today', style: text.title.copyWith(color: onFill)),
                Text(
                  'The orchid is next.',
                  style: text.body.copyWith(color: onFill),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    final list = ClayGroup(
      children: [
        for (final (name, how, icon, tint) in plants)
          ClayListTile(
            leading: ClayIconTile(tint: tint, child: Icon(icon)),
            title: Text(name),
            subtitle: Text(how),
            checked: watered.contains(name),
            trailing: ClayCheckbox(
              value: watered.contains(name),
              onChanged: (_) => _water(name),
            ),
            onTap: () => _water(name),
          ),
      ],
    );
    return ClayScaffold(
      brand: wide ? const Text('Window Sill') : null,
      action: wide
          ? ClayButton.filled(
              icon: const Icon(LucideIcons.plus),
              onPressed: () {},
              child: const Text('Add a plant'),
            )
          : ClayIconButton.filled(
              icon: const Icon(LucideIcons.plus),
              tooltip: 'Add a plant',
              onPressed: () {},
            ),
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      destinations: const [
        ClayDestination(icon: Icon(LucideIcons.droplets), label: Text('Today')),
        ClayDestination(icon: Icon(LucideIcons.leaf), label: Text('Plants')),
        ClayDestination(
          icon: Icon(LucideIcons.settings),
          label: Text('Settings'),
        ),
      ],
      body: ClayScreen(
        topBar: const ClayTopBar(title: Text('Today'), large: true),
        body: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: ClaySpacing.extraLarge,
                children: [
                  Expanded(child: today),
                  Expanded(child: list),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: ClaySpacing.large,
                children: [today, list],
              ),
      ),
    );
  }
}
```

- `ClayScaffold` is the app's frame: its places float in a dock on a phone, stand in a rail from 600 wide and in a side
  panel from 1024. `ClayScaffold.branches` keeps each place's own pages. One act that belongs to every place is the
  `action:` of `ClayScaffold`.
- `ClayScreen` is every page. Its body scrolls by itself, in the page's margins and at most 1200 wide: put no `ListView` and
  no `Expanded` round it. A page that is one form takes `maxWidth: ClayMetrics.readingWidth` on its `ClayScreen`. For a long
  list set `scroll: false` on it and give it a `ListView.builder`.
- A page with an act of its own (Save) has it as `footer:` of its `ClayScreen`, and `ClayScaffold` has no `action:` then.
- On a computer controls are 40 high; on a phone and a tablet they are 48 high. That comes by itself. Set `device: ClayDevice.mobile` on `ClayApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(ClayPageRoute<void>(builder: (context) => const PlantsPage()))`. Its
  `ClayTopBar` takes `onBack: () => Navigator.of(context).pop()`.

## Choices

| How much of the day or the goal is done | `ClayProgressRing` with the figure in it, on a `ClayCard` in a pastel | `ClayGauge` |
| Something to be ticked off | `ClayListTile` with a `ClayCheckbox` as `trailing:`; a press on the row ticks it too | `ClaySwitch`: that is a setting |
| What kind of thing a row is | `ClayIconTile` with its `tint:` as `leading:` of the `ClayListTile` | a coloured row |
| How something stands (paid, late) | `ClayTag` with a `tone:` | coloured text |
| A setting with its switch | `ClayListTile` with a `ClaySwitch` as `trailing:`, in a `ClayGroup` | `ClaySwitch` set beside a text by hand |
| A setting that opens a page | `ClayListTile` with its answer in `trailingText:` | the answer joined to the title |
| A headline figure | `ClayStat`; two to four of them in a `Row`, all with the same parts | large text in a `ClayCard` |
| Fields of a form | `ClayForm` round a `Column` with `ClaySpacing.roomy` between them; `ClayFormField` round a control without a name | labels written by hand |
| An answer that is needed before going on (delete, discard) | `showClayDialog` with a `ClayDialog` and its `ClayDialogAction`s | `showClayBottomSheet`, `showClayToast` |

## Rules

Each rule has a way to check it.

1. **Up, flat or hollow.** What can be pressed or taken up stands up from the page (`ClayCard`, `ClayGroup`, `ClayButton`).
   What is filled in is a hollow (`ClayTextField`, the groove of a switch or a ring). The page itself is flat. The parts
   have it right; build nothing that has both. *Check: point at each thing and say which of the three it is.*
2. **One coral key.** `ClayButton.filled` or `ClayIconButton.filled` is the one thing to press. Other acts are the plain
   `ClayButton`, the least of them `ClayButton.text`. An open dialog or sheet counts as a page.
   *Check: at most one filled key can be seen at a time.*
3. **Side by side alike.** Keys side by side have one height and one line of words: only the colour says which is the main
   one. *Check at 360: no key of a pair breaks into two lines.*
4. **A pastel belongs to a thing.** Each plant, person or project keeps its own `ClayTint` on every page, in its
   `ClayIconTile` or its `ClayCard`. *Check: no two pastels for one thing, and no pastel that belongs to nothing.*
5. **Words on a pastel.** On `theme.colors.tint(ClayTint.mint)` words take `theme.colors.onColor` of that same colour, on all
   else `theme.colors.text` and `theme.colors.textSecondary`. *Check in light and dark: every word on a coloured card.*
6. **No clay on clay.** No `ClayCard` stands in a `ClayCard` or in a `ClayGroup`: put a line or a space between the parts of
   one piece. *Check: follow each `ClayCard` down.*
7. **Room for the soft shadow.** `ClaySpacing.large` between pieces on a phone, `ClaySpacing.extraLarge` between columns,
   `ClaySpacing.roomy` inside a card. *Check: no shadow falls on the next piece, and no other number in a `SizedBox`, a
   `Padding` or the `spacing:` of a `Row` or `Column`.*
8. **Round, short, friendly words.** `theme.textTheme.title` for a card's name, `theme.textTheme.body` to read,
   `theme.textTheme.secondary` for a second line. *Check: no `TextStyle`, and no card with more than three lines of text.*
9. **Two columns on a computer.** From 1024 wide the cards stand beside the list and start at the same height.
   *Check at 1440: the first card and the first row's group have one upper edge.*

## Never

- No thin outline round a piece and no line that divides the page: the relief does it.
- No gradient, no gloss, no picture behind the pieces: clay is matt.
- No grey shadow: a shadow has the colour of its clay, from the part.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

ClayTheme.of(context)

## App in the test

## More parts

### Page
- ClayApp: The app itself: theme, dark theme, ground, toasts, page motion.
- ClayScreen: Every page: its bar, its scrolling body, its footer with the coral key.
- ClayPageRoute: Pushes a page.
- ClayIconTile: An icon on a small piece of coloured clay.

### Forms
- ClayForm: The fields of a form, checked together.

### Over the page
- showClayDialog: Shows a dialog and gives back its answer.
- ClayDialogAction: A key at the foot of a ClayDialog.
- ClayContextMenu: Commands on a right click or a long press.
