# Hover card in Fluent 2

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/fluent2.md) for a few words about a control.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/fluent2.md) for something people open with a press.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Preview a file owner

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      Fluent2Popover(
        semanticLabel: 'Mara Chen',
        openOnHover: true,
        trigger: (_, toggle) => Fluent2Link(
          Text('Mara Chen'),
          onPressed: () => setState(() => showProfile = !showProfile),
        ),
        content: const Text('Design lead in Toronto.'),
      ),
      const SizedBox(height: 12),
      if (showProfile) const Text('Mara Chen · Design lead in Toronto.'),
    ],
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: PreviewOwner()),
  ),
);
```

## Parameters

- `trigger`: Builds the link under the pointer.
- `openOnHover`: Shows the flyout on pointer entry.
- `content`: Profile preview inside the flyout.
- `side`: Chooses the preferred side of the anchor.

API: [Fluent2Popover](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Popover-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the name and press Enter to open the profile. Moving the pointer away dismisses the hover preview.
- **Screen readers.** Read the name, activate it, then read the profile below. Some looks intentionally omit the hover copy from the accessibility tree.
- **Direction and type.** The profile text follows the page direction and wraps at large type. Check the floating copy at phone width too.
