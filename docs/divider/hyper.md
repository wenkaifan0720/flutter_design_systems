# Divider in HyperOS

A divider is a line between two parts of a page.

**Use it** where space alone doesn’t keep them apart.

**Use instead:**

- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/hyper.md) for a break that needs a name.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/hyper.md) for a part that stands by itself.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Read a receipt

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
        const SizedBox(height: 8),
        const HyperDivider(),
        const SizedBox(height: 8),
        Text(delivery ? 'Total £15' : 'Total £12'),
        const SizedBox(height: 12),
        HyperButton(
          onPressed: () => setState(() => delivery = !delivery),
          child: Text(delivery ? 'Remove delivery' : 'Add delivery'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: SplitReceipt()),
  ),
);
```

## Parameters

- `indent`: The space left free at both ends of the line.

API: [HyperDivider](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperDivider-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the delivery action. The rule itself needs no keyboard stop.
- **Screen readers.** Read Subtotal and Total in order. Their labels explain the relationship without relying on the divider.
- **Direction and type.** The horizontal rule separates the same two lines in either direction. The amount and its label grow with the text setting.
