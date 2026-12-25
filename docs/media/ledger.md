# Media with fallback in Ledger

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/ledger.md) for a person.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/ledger.md) for a whole part of the page that is still loading.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Resize a missing cover

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
              child: LedgerMedia(
                aspectRatio: aspect,
                semanticLabel: 'Route guide cover',
              ),
            ),
            const SizedBox(height: 12),
            LedgerButton(
              Text(square ? 'Wide cover' : 'Square cover'),
              onPressed: () => setState(() => square = !square),
            ),
          ],
        ),
      ),
    );
  }
}

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: ResizeCover()),
  ),
);
```

## Parameters

- `image`: Supplies the photo when one is available. The component uses its fallback otherwise.
- `aspectRatio`: Its width over its height.
- `alignment`: Which part of the picture stays in view when it is cropped.
- `caption`: The text under it.
- `semanticLabel`: Describes the picture independently of its fallback.

API: [LedgerMedia](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerMedia-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Square cover or Wide cover and activate it to change the frame.
- **Screen readers.** Read the missing cover’s description and the resize action. The description stays the same when the shape changes.
- **Direction and type.** The empty picture keeps its proportions in either direction. Its label and the resize action use the selected text size.
