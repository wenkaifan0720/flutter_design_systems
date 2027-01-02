# Tag

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner.md) for a state of the whole page.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/cupertino.md).

## Label a draft

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class LabelDraft extends StatefulWidget {
  const LabelDraft({super.key});
  @override
  State<LabelDraft> createState() => _LabelDraftState();
}

class _LabelDraftState extends State<LabelDraft> {
  bool published = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AntTag(
          status: published ? AntStatus.success : AntStatus.neutral,
          child: Text(published ? 'Published' : 'Draft'),
        ),
        const SizedBox(height: 12),
        AntButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: LabelDraft()),
  ),
);
```

## Parameters

- `child`: The text.
- `status`: The status, which sets the colour when there is no `hue`.
- `hue`: The colour; null for that of the `status`.
- `variant`: How it looks.
- `icon`: An icon before the text.
- `onClose`: Called when its close button is pressed; null shows no button.
- `closeLabel`: The name of the close button for a screen reader; "Close" in the app's language when null.

API: [AntTag](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntTag-class.html)

## Shared behaviour

- **Keyboard and focus.** A tag is a label and takes no focus.
- **Screen readers.** It is read as the words it shows. Say the state in words: colour alone doesn’t.
- **Direction and type.** It follows the reading direction and grows with larger text.
