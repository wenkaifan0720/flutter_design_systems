# Hover card in One UI

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/one_ui.md) for a few words about a control.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/one_ui.md) for something people open with a press.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Preview a file owner

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
      OneHoverCard(
        card: (_) => const Text('Design lead in Toronto.'),
        child: OneButton.text(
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
  const OneApp(
    home: Center(child: PreviewOwner()),
  ),
);
```

## Parameters

- `card`: Builds the content of the card.
- `child`: The widget that opens the card when you point at it or give it the focus.
- `width`: The width of the card.

API: [OneHoverCard](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneHoverCard-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the name and press Enter to open the profile. Moving the pointer away dismisses the hover preview.
- **Screen readers.** Read the name, activate it, then read the profile below. Some looks intentionally omit the hover copy from the accessibility tree.
- **Direction and type.** The profile text follows the page direction and wraps at large type. Check the floating copy at phone width too.
