# Hover card in IBM Carbon

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/carbon.md) for a few words about a control.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/carbon.md) for something people open with a press.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Preview a file owner

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      CarbonHoverCard(
        content: (_) => const Text('Design lead in Toronto.'),
        child: CarbonLink(
          Text('Mara Chen'),
          onPressed: () => setState(() => showProfile = !showProfile),
        ),
      ),
      const SizedBox(height: 12),
      if (showProfile) const Text('Mara Chen · Design lead in Toronto.'),
    ],
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: PreviewOwner()),
  ),
);
```

## Parameters

- `child`: The widget that opens the card on hover or focus.
- `content`: What it holds.
- `width`: Its width; null: the style's `RawStyle.fixedSize` width, else as wide as what it holds, up to Carbon's 368.
- `semanticLabel`: What a screen reader calls it.
- `style`: Overrides, over `CarbonThemeData.popoverStyle`: the sheet's fill (`RawStyle.backgroundColor`), its line (`RawStyle.side`, else `RawStyle.sideColor`), its outline (`RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners`), `RawStyle.shadows`, its padding (`RawStyle.padding`), its size, the text in it (`RawStyle.foregroundColor`, `RawStyle.textStyle`) and the spring it floats in on (`RawStyle.motion`).

API: [CarbonHoverCard](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonHoverCard-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the name and press Enter to open the profile. Moving the pointer away dismisses the hover preview.
- **Screen readers.** Read the name, activate it, then read the profile below. Some looks intentionally omit the hover copy from the accessibility tree.
- **Direction and type.** The profile text follows the page direction and wraps at large type. Check the floating copy at phone width too.
