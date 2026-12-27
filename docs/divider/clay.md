# Divider in Claymorphism

A divider is a line between two parts of a page.

**Use it** where space alone doesn’t keep them apart.

**Use instead:**

- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/clay.md) for a break that needs a name.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/clay.md) for a part that stands by itself.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Read a receipt

```dart
import 'package:clay_ui/clay_ui.dart';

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
        const SizedBox(height: 12),
        const ClayGroove(),
        const SizedBox(height: 12),
        Text(delivery ? 'Total £15' : 'Total £12'),
        const SizedBox(height: 12),
        ClayButton(
          child: Text(delivery ? 'Remove delivery' : 'Add delivery'),
          onPressed: () => setState(() => delivery = !delivery),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const ClayApp(
    home: Center(child: SplitReceipt()),
  ),
);
```

## Parameters

- `indent`: Where it starts.
- `endIndent`: How far before the end it stops.

API: [ClayGroove](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayGroove-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the delivery action. The rule itself needs no keyboard stop.
- **Screen readers.** Read Subtotal and Total in order. Their labels explain the relationship without relying on the divider.
- **Direction and type.** The horizontal rule separates the same two lines in either direction. The amount and its label grow with the text setting.
