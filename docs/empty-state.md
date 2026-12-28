# Empty state

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton.md) while the content is loading.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/cupertino.md).

## Start a reading list

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class StartList extends StatefulWidget {
  const StartList({super.key});
  @override
  State<StartList> createState() => _StartListState();
}

class _StartListState extends State<StartList> {
  bool added = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: added
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('A Field Guide'),
                const SizedBox(height: 12),
                AntButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : AntEmpty(
              description: const Text('Books you save will appear here.'),
              child: AntButton(
                type: AntButtonType.primary,
                onPressed: () => setState(() => added = true),
                child: const Text('Add book'),
              ),
            ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `description`: The line under the picture; the localized "No results" when null.
- `image`: Which picture stands there.
- `picture`: A picture of the app's own, in place of `image`.
- `child`: What to do about it, under the words: a button.

API: [AntEmpty](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntEmpty-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add book and activate it. In the populated view, use Remove book to return to the empty list.
- **Screen readers.** Read the empty heading and its action. After adding the book, read the title that replaces the invitation.
- **Direction and type.** The heading, explanation and action follow the reading direction. Try them at phone width and 200% text.
