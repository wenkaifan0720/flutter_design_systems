# Swap

A swap changes a word, an icon or another small piece where it stands, and its width follows.

**Use it** for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text.

**Use instead:**

- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast.md) for an answer that needs more words, or an Undo.
- [Counter](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter.md) for a number that goes up and down.
- [Work mark](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark.md) for the state of a piece of work.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/cupertino.md).

## Follow a maker

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class FollowMaker extends StatefulWidget {
  const FollowMaker({super.key});
  @override
  State<FollowMaker> createState() => _FollowMakerState();
}

class _FollowMakerState extends State<FollowMaker> {
  bool following = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          const Text('Ada Moreau, ceramics'),
          AntButton(
            onPressed: () => setState(() => following = !following),
            child: AntSwap(
              value: following,
              builder: (context, following) =>
                  Text(following ? 'Following' : 'Follow'),
            ),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: FollowMaker()),
  ),
);
```

## Parameters

- `value`: The value.
- `builder`: Builds the content for a value.
- `alignment`: Where the content is while its size changes; when null, where the old one was.

API: [AntSwap](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSwap-class.html)

## Shared behaviour

- **Keyboard and focus.** The swap itself takes no focus. In a button, the button keeps the focus while its word changes.
- **Screen readers.** Only the new piece can be read or pressed; the old one is gone for a screen reader at once.
- **Motion.** With Reduce Motion the size changes at once.
- **Direction and type.** The two pieces share a baseline, and the text around them moves over as the width changes.
