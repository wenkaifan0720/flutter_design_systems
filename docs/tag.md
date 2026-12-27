# Tag

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner.md) for a state of the whole page.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/cupertino.md).

## Label a draft

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceTag(
          Text(published ? 'Published' : 'Draft'),
          tone: published ? ApplianceTagTone.ready : ApplianceTagTone.neutral,
        ),
        const SizedBox(height: 12),
        ApplianceButton(
          child: Text(published ? 'Return to draft' : 'Publish'),
          onPressed: () => setState(() => published = !published),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: LabelDraft()),
  ),
);
```

## Parameters

- `label`: Its text.
- `tone`: What it says about its subject.
- `style`: Its style, over ApplianceThemeData.tagStyle.

API: [ApplianceTag](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceTag-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Publish or Return to draft. The status tag itself is a label.
- **Screen readers.** Read Draft or Published before and after using the action. Both states have distinct words.
- **Direction and type.** The tag follows the surrounding reading direction. Try the longer Published label at the larger text size.
