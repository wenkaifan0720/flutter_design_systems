# Avatar group

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar.md) for one person.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row.md) when people need the names.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/cupertino.md).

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

- `children`: The avatars; the group gives them their size and their shape.
- `max`: The most that show; the rest become a number after them.
- `size`: How wide each is, as an `AntAvatar.size`.
- `dimension`: How wide each is, where `size` does not fit.
- `square`: Whether they are rounded squares.
- `semanticLabel`: What a screen reader says in place of them all.

API: [AntAvatarGroup](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntAvatarGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to reach Invite Kim, then activate the same control to remove the invitation.
- **Screen readers.** Compare the group’s name or count with the names listed beneath it. The list includes everyone, including anyone represented by an overflow count.
- **Direction and type.** Check which edge holds the overflow count in RTL. The written names can wrap at larger text sizes.
