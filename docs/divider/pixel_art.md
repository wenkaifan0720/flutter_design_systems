# Divider in Pixel

A divider is a line between two parts of a page.

**Use it** where space alone doesn’t keep them apart.

**Use instead:**

- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/pixel_art.md) for a break that needs a name.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/pixel_art.md) for a part that stands by itself.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Read a receipt

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class SplitReceipt extends StatefulWidget {
  const SplitReceipt({super.key});

  @override
  State<SplitReceipt> createState() => _SplitReceiptState();
}

class _SplitReceiptState extends State<SplitReceipt> {
  bool delivery = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Subtotal £12'),
        const PixelGapY(6),
        const PixelDivider(),
        const PixelGapY(6),
        Text(delivery ? 'Total £15' : 'Total £12'),
        const PixelGapY(6),
        PixelButton(
          onPressed: () => setState(() => delivery = !delivery),
          child: Text(delivery ? 'Remove delivery' : 'Add delivery'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: SplitReceipt()),
  ),
);
```

## Parameters

- `indent`: Art pixels in from the start.
- `style`: Overrides, over PixelThemeData.dividerStyle: the dots' colour (sideColor).

API: [PixelDivider](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelDivider-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the delivery action. The rule itself needs no keyboard stop.
- **Screen readers.** Read Subtotal and Total in order. Their labels explain the relationship without relying on the divider.
- **Direction and type.** The horizontal rule separates the same two lines in either direction. The amount and its label grow with the text setting.
