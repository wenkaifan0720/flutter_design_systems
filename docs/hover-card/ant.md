# Hover card in Ant Design

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/ant.md) for a few words about a control.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/ant.md) for something people open with a press.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Preview a file owner

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class PreviewOwner extends StatefulWidget {
  const PreviewOwner({super.key});
  @override
  State<PreviewOwner> createState() => _PreviewOwnerState();
}

class _PreviewOwnerState extends State<PreviewOwner> {
  bool showProfile = false;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      AntPopover.hover(
        width: 200,
        content: (_, _) => const Text('Design lead in Toronto.'),
        child: AntLink(
          onPressed: () => setState(() => showProfile = !showProfile),
          child: const Text('Mara Chen'),
        ),
      ),
      const SizedBox(height: 12),
      if (showProfile) const Text('Mara Chen · Design lead in Toronto.'),
    ],
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: PreviewOwner()),
  ),
);
```

## Parameters

- `content`: Builds what is on it; `close` closes it.
- `child`: What the pointer rests on, for `AntPopover.hover`.
- `title`: A short name at its top.
- `placement`: Where it stands; across the button where there is no room.
- `width`: How wide it is at most.
- `arrow`: Whether an arrow points at the button.

API: [AntPopover.hover](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntPopover/hover.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the name and press Enter to open the profile. Moving the pointer away dismisses the hover preview.
- **Screen readers.** Read the name, activate it, then read the profile below. Some looks intentionally omit the hover copy from the accessibility tree.
- **Direction and type.** The profile text follows the page direction and wraps at large type. Check the floating copy at phone width too.
