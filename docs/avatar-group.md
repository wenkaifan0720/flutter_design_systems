# Avatar group

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar.md) for one person.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row.md) when people need the names.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/cupertino.md).

## Invite a reviewer

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntAvatarGroup(
            max: 2,
            semanticLabel: names.join(', '),
            children: [
              for (final name in names)
                AntAvatar(
                  initials: name.split(' ').map((part) => part[0]).join(),
                  semanticLabel: name,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const AntApp(
    home: Center(child: InviteReviewer()),
  ),
);
```

## Parameters

- `children`: The avatars.
- `max`: How many are shown; a number stands for the rest.
- `size`: The size of each avatar, as `AntAvatar.size`.
- `dimension`: The width of each avatar, instead of that of `size`.
- `square`: Whether the avatars are rounded squares.
- `semanticLabel`: The name for a screen reader, instead of those of the avatars.

API: [AntAvatarGroup](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntAvatarGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** The group takes no focus. Put one that opens a list of its people in a button.
- **Screen readers.** Give the group a name that says how many people are in it. A count such as "+3" doesn’t say who the others are: name them beside it, or one press away.
- **Direction and type.** The pictures run from the reading start, and the count of the others is at the end.
