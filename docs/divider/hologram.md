# Divider in Hologram

A divider is a line between two parts of a page.

**Use it** where space alone doesn’t keep them apart.

**Use instead:**

- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/hologram.md) for a break that needs a name.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/hologram.md) for a part that stands by itself.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Read a receipt

`HologramDivider.vertical` runs down, between panes or toolbar groups.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        if (delivery) const Text('Delivery £3'),
        const HologramDivider(),
        Text(delivery ? 'Total £15' : 'Total £12'),
        const SizedBox(height: 12),
        HologramButton(
          onPressed: () => setState(() => delivery = !delivery),
          child: Text(delivery ? 'Remove delivery' : 'Add delivery'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: SplitReceipt()),
  ),
);
```

## Parameters

- `space`: The room it takes across its rule.
- `indent`: How far in from the start it begins.
- `endIndent`: How far in from the end it stops.
- `style`: Overrides, over `HologramThemeData.dividerStyle`.

API: [HologramDivider](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramDivider-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the delivery action. The rule itself needs no keyboard stop.
- **Screen readers.** Read Subtotal and Total in order. Their labels explain the relationship without relying on the divider.
- **Direction and type.** The horizontal rule separates the same two lines in either direction. The amount and its label grow with the text setting.
