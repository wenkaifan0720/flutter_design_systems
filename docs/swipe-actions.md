# Swipe actions

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet.md) for more commands, or longer names.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu.md) for commands behind a button people can see.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/cupertino.md).

## Archive a note

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ArchiveNote extends StatefulWidget {
  const ArchiveNote({super.key});

  @override
  State<ArchiveNote> createState() => _ArchiveNoteState();
}

class _ArchiveNoteState extends State<ArchiveNote> {
  bool archived = false;
  bool read = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: archived
        ? AntButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: const Text('Restore note'),
          )
        : AntSwipeAction(
            endActions: [
              AntSwipeButton(
                label: 'Archive',
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: AntListItem(
              title: const Text('Route note'),
              description: Text(read ? 'Read' : 'Unread'),
              onPressed: () => setState(() => read = !read),
            ),
          ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ArchiveNote()),
  ),
);
```

## Parameters

- `child`: The row.
- `startActions`: The actions a swipe towards the reading end shows, in reading order.
- `endActions`: The actions a swipe towards the reading start shows, in reading order: the last stands at the edge.
- `fullSwipe`: Whether a long swipe runs the outermost action.
- `controller`: Opens and closes it from outside.
- `onOpenChanged`: Called when it opens or closes.

API: [AntSwipeAction](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSwipeAction-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the row. Where the look supports keyboard reveal, press the arrow toward the reading start to show Archive and Escape to close it. Material 3 Expressive places an Archive note button after the row.
- **Screen readers.** Inspect the named actions on the row. Archiving replaces it with a restore button, which also identifies the result.
- **Direction and type.** Swipe toward the left in LTR and the right in RTL. Compare the revealed action at normal and large text sizes.
