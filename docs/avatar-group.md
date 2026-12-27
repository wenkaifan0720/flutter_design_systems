# Avatar group

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar.md) for one person.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row.md) when people need the names.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/cupertino.md).

## Invite a reviewer

```dart
import 'package:appliance_ui/appliance_ui.dart';

class InviteReviewer extends StatefulWidget {
  const InviteReviewer({super.key});
  @override
  State<InviteReviewer> createState() => _InviteReviewerState();
}

class _InviteReviewerState extends State<InviteReviewer> {
  bool invited = false;
  @override
  Widget build(BuildContext context) {
    final names = ['Ana Lee', 'Jo Ray', if (invited) 'Kim Yu'];
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ApplianceAvatarGroup(names: names, max: 2),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          ApplianceButton(
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
            onPressed: () => setState(() => invited = !invited),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: InviteReviewer()),
  ),
);
```

## Parameters

- `names`: Whose, in order.
- `max`: The most portholes, the last counting the rest.
- `size`: Each one's diameter.
- `style`: Overrides the component’s themed appearance for this instance.

API: [ApplianceAvatarGroup](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceAvatarGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to reach Invite Kim, then activate the same control to remove the invitation.
- **Screen readers.** Compare the group’s name or count with the names listed beneath it. The list includes everyone, including anyone represented by an overflow count.
- **Direction and type.** Check which edge holds the overflow count in RTL. The written names can wrap at larger text sizes.
