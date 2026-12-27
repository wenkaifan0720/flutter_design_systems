# Avatar

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [Avatar group](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group.md) for several people.
- [Media with fallback](https://wenkaifan0720.github.io/flutter_design_systems/docs/media.md) for a picture of anything else.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/cupertino.md).

## Switch reviewers

```dart
import 'package:appliance_ui/appliance_ui.dart';

class SwitchReviewer extends StatefulWidget {
  const SwitchReviewer({super.key});
  @override
  State<SwitchReviewer> createState() => _SwitchReviewerState();
}

class _SwitchReviewerState extends State<SwitchReviewer> {
  bool ana = true;
  @override
  Widget build(BuildContext context) {
    final name = ana ? 'Ana Lee' : 'Jo Ray';
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ApplianceAvatar(name: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          ApplianceButton(
            child: Text('Switch reviewer'),
            onPressed: () => setState(() => ana = !ana),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: SwitchReviewer()),
  ),
);
```

## Parameters

- `name`: Names the person and supplies the fallback initials where supported.
- `image`: Supplies the image provider for the picture.
- `size`: Its diameter.
- `style`: Its style, over ApplianceThemeData.avatarStyle.

API: [ApplianceAvatar](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceAvatar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Switch reviewer to change the person. The identity marker itself takes no action.
- **Screen readers.** Read the full name and compare it with the name the avatar exposes. The caption changes with the initials.
- **Direction and type.** Initials stay in their usual order in RTL. Try 200% and compare the compact face with the full-size name.
