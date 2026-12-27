# Media with fallback

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar.md) for a person.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton.md) for a whole part of the page that is still loading.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/cupertino.md).

## Resize a missing cover

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ResizeCover extends StatefulWidget {
  const ResizeCover({super.key});
  @override
  State<ResizeCover> createState() => _ResizeCoverState();
}

class _ResizeCoverState extends State<ResizeCover> {
  bool square = false;
  @override
  Widget build(BuildContext context) {
    final aspect = square ? 1.0 : 16 / 9;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 156,
              child: ApplianceMedia(
                semanticLabel: 'Route guide cover',
                aspectRatio: aspect,
              ),
            ),
            const SizedBox(height: 12),
            ApplianceButton(
              child: Text(square ? 'Wide cover' : 'Square cover'),
              onPressed: () => setState(() => square = !square),
            ),
          ],
        ),
      ),
    );
  }
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ResizeCover()),
  ),
);
```

## Parameters

- `image`: Supplies the image provider for the picture.
- `semanticLabel`: What it shows, for a screen reader.
- `aspectRatio`: Its width over its height.
- `placeholder`: What shows until the picture loads.
- `style`: Overrides the component’s themed appearance for this instance.

API: [ApplianceMedia](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceMedia-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Square cover or Wide cover and activate it to change the frame.
- **Screen readers.** Read the missing cover’s description and the resize action. The description stays the same when the shape changes.
- **Direction and type.** The empty picture keeps its proportions in either direction. Its label and the resize action use the selected text size.
