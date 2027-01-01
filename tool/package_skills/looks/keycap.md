---
look: keycap
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the keycap_ui package, the Keycap design system: controls as the keys of a
  mechanical keyboard, lists and fields in wells cut into its case. Which part to use for what, its exact names and
  parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it
  whenever a Flutter app depends on keycap_ui or imports package:keycap_ui/keycap_ui.dart and any screen, form, list,
  settings page, counter, player, dialog, menu, chart, navigation or theme is to be made, changed or reviewed.
lists:
  KeycapTextTheme: theme.textTheme.secondary
  KeycapColors: theme.colors.textMuted
  KeycapSpacing: KeycapSpacing.large
  KeycapTone: KeycapTone.success
texts:
  class: KeycapLocalizations
  change: chooseFileLabel
  to: Browse
---

## Intro

Keycap is a mechanical keyboard: keys that travel down under a finger, a case that holds them, and wells cut into the case
for what is read. One key is moulded in another colour, as Enter is on a keyboard, and it is the one to press.

## Set up

```sh
flutter pub add keycap_ui lucide_icons_flutter
```

```dart
import 'package:keycap_ui/keycap_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() => runApp(
  const KeycapApp(
    title: 'Row Counter',
    debugShowCheckedModeBanner: false,
    home: ScarfPage(),
  ),
);
```

`KeycapApp` is the whole app: light and dark after the device, the case under every page, page motion, toasts, the words of
every part. Put no other app widget around it. For a brand give it
`KeycapThemeData.from(accent: …, brightness: Brightness.light)` as `theme:` and the same with `Brightness.dark` as
`darkTheme:`: the accent takes the cobalt's place, `alpha:` of `KeycapThemeData.from` colours the plain keys.

Every key is a whole one, `KeycapStrength.full`. An app whose screens hold many keys may set `strength: KeycapStrength.half`
and `accentButtonStyle: KeycapButton.styleFrom(strength: KeycapStrength.full)` in the `copyWith` of `KeycapThemeData`: the
main key is found at once then.

Icons are `Icon(LucideIcons.plus)`, from the import above.

## A page

```dart
class ScarfPage extends StatefulWidget {
  const ScarfPage({super.key});

  @override
  State<ScarfPage> createState() => _ScarfPageState();
}

class _ScarfPageState extends State<ScarfPage> {
  static const rows = 120;
  static const steps = [
    ('Ribbed edge', 1, 12),
    ('Moss stitch', 13, 60),
    ('Cable, left over right', 61, 108),
    ('Ribbed edge', 109, 120),
  ];
  int place = 0;
  int row = 48;

  void _count(int by) {
    setState(() => row = (row + by).clamp(0, rows));
    if (row == rows) showKeycapToast(context, const Text('The scarf is done'));
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final text = KeycapTheme.of(context).textTheme;
    final counter = KeycapCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KeycapSpacing.regular,
        children: [
          Text('Winter scarf', style: text.title),
          Center(
            child: KeycapGauge(
              value: row.toDouble(),
              max: rows.toDouble(),
              label: 'rows of $rows',
              valueFormat: const RawChartValueFormat(fractionDigits: 0),
            ),
          ),
          Row(
            spacing: KeycapSpacing.small,
            children: [
              Expanded(
                child: KeycapButton(
                  icon: const Icon(LucideIcons.undo2),
                  onPressed: row == 0 ? null : () => _count(-1),
                  child: const Text('Back'),
                ),
              ),
              Expanded(
                child: KeycapButton.accent(
                  icon: const Icon(LucideIcons.plus),
                  onPressed: row == rows ? null : () => _count(1),
                  child: const Text('Next row'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    final pattern = KeycapListGroup(
      children: [
        for (final (name, from, to) in steps)
          KeycapListTile(
            title: Text(name),
            subtitle: Text('Rows $from to $to'),
            selected: row >= from && row <= to,
            trailing: row > to
                ? const KeycapTag(Text('Done'), tone: KeycapTone.success)
                : row >= from
                ? const KeycapTag(Text('Now'))
                : null,
          ),
      ],
    );
    return KeycapScaffold(
      header: const Text('Row Counter'),
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      destinations: const [
        KeycapDestination(icon: Icon(LucideIcons.hash), label: Text('Count')),
        KeycapDestination(
          icon: Icon(LucideIcons.library),
          label: Text('Patterns'),
        ),
        KeycapDestination(
          icon: Icon(LucideIcons.settings),
          label: Text('Settings'),
        ),
      ],
      body: KeycapScreen(
        maxWidth: 1200,
        topBar: KeycapAppBar(
          title: const Text('Count'),
          actions: [
            KeycapIconButton(
              icon: const Icon(LucideIcons.pencil),
              semanticLabel: 'Change the pattern',
              onPressed: () {},
            ),
          ],
        ),
        body: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: KeycapSpacing.large,
                children: [
                  Expanded(child: counter),
                  Expanded(child: pattern),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: KeycapSpacing.large,
                children: [counter, pattern],
              ),
      ),
    );
  }
}
```

- `KeycapScaffold` is the app's frame: its places stand in a bar at a phone's foot, in a rail from 600 wide and in a side
  column from 1024. `KeycapScaffold.branches` keeps each place's own pages. One act that belongs to every place is the
  `action:` of `KeycapScaffold`, with the same act in words as its `wideAction:`.
- `KeycapScreen` is every page. Its body scrolls by itself, in the page's margins: put no `ListView` and no `Expanded`
  round it. `maxWidth:` of `KeycapScreen` is 1200 for a page of two columns and 760 for a form; left out, it is 1040.
  For a long list set `scroll: false` on it and give it a `ListView.builder`.
- A page with an act of its own (Save) has it as `footer:` of its `KeycapScreen`. On a phone it is as wide as the page,
  from 600 wide as wide as its words, at the end.
- On a computer keys and fields are 40 high and rows of a menu 36; on a phone and a tablet keys and fields are 48 high and rows of a menu 44. That comes by itself. Set `device: KeycapDevice.mobile` on `KeycapApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(KeycapPageRoute<void>(builder: (context) => const ScarfPage()))`. Its
  `KeycapAppBar` takes `onBack: () => Navigator.of(context).pop()`.

## Choices

| Items of one kind, one under the other | `KeycapListTile`s in a `KeycapListGroup`: rows lie in a well | a key for each item |
| A choice that stays (bold, a filter, a day) | a key that latches: `isSelected:` of `KeycapIconButton`, `onSelected:` of `KeycapChip` | `KeycapSwitch`: that is a setting |
| One of 2 to 5 short values that change what is shown (week, month, year) | `KeycapSegmentedButton`: the chosen key stays down | `KeycapTabBar`: each tab is a section of its own |
| A reading or a count with an end | `KeycapGauge`, or `KeycapMeter` in a small space | large text in a `KeycapCard` |
| Tools that belong together | `KeycapToolbar` | keys spread over the page |
| A shortcut | `KeycapKbd.shortcut` beside the command, on a computer | the keys written as words |
| How something stands (done, late) | `KeycapTag` with a `tone:` | coloured text, or a key |
| A setting with its switch | `KeycapSwitchListTile` in a `KeycapListGroup` | `KeycapSwitch` set beside a text by hand |
| Fields of a form | Flutter's `Form` round a `Column` with `KeycapSpacing.regular` between them; `KeycapField` round a control without a name | labels written by hand |
| An answer that is needed before going on (delete, discard) | `showKeycapDialog` with a `KeycapDialog` | `showKeycapBottomSheet`, `showKeycapToast` |

## Rules

Each rule has a way to check it.

1. **A key is pressed, a well is read.** All that can be pressed is a cap that stands up from the case, all that is read or
   filled in lies in a well. *Check: no cap that does nothing, and no text that looks like a cap.*
2. **One accent key.** `KeycapButton.accent` is Enter: one to a page. Beside it stands the plain `KeycapButton`;
   `KeycapButton.modifier` is for keys that change what others do, `KeycapButton.text` for the least act. An open dialog
   counts as a page. *Check: at most one accent key can be seen at a time.*
3. **Side by side alike.** Keys side by side have one height and one line of words: only the colour says which is the main
   one. *Check at 360: no key of a pair breaks into two lines.*
4. **On means down.** What is chosen stays pressed down, in the darker plastic, by the part itself.
   *Check: nothing that is on stands higher than what is off.*
5. **Keys stand close, groups apart.** `KeycapSpacing.small` between keys of one group, `KeycapSpacing.large` between groups,
   `KeycapSpacing.regular` in a well. *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or
   `Column`.*
6. **Short legends.** One or two words on a key, with an icon where it helps. *Check at 360: no legend breaks into two lines.*
7. **Printed, not moulded.** Titles are `theme.textTheme.title`, words `theme.textTheme.body`, counts
   `theme.textTheme.figure`; colour on words comes only through `KeycapTone`. *Check: no `TextStyle` and no `Color`.*
8. **It works from the keyboard.** Each act that is done often has a real shortcut, shown with `KeycapKbd` on a computer.
   *Check: do the page's main act without a mouse.*
9. **No key on a key.** A `KeycapCard` holds keys, a key holds words. No `KeycapCard` in a `KeycapCard`.
   *Check: follow each well down.*

## Never

- No rainbow of keys: one accent, one darker plastic, the rest plain.
- No row of keys that spells a word for decoration.
- No soft, floating card with a shadow: things stand in the case or are cut into it.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

KeycapTheme.of(context)

## App in the test

## More parts

### Page
- KeycapApp: The app itself: theme, dark theme, the case, toasts, page motion.
- KeycapScreen: Every page: its bar, its scrolling body, its footer.
- KeycapPageRoute: Pushes a page.
- KeycapLegendKey: A tall key that leads into a place, with a name and a count.
- KeycapWell: A hollow of your own in the case.

### Forms
- KeycapSwitchListTile: A setting in one row with its switch.
- KeycapHoldToConfirm: A key that has to be held, for a step that should never happen by accident.

### Over the page
- showKeycapDialog: Shows a dialog and gives back its answer.
- KeycapContextMenu: Commands on a right click or a long press.
