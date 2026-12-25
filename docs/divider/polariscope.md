# Divider in Polariscope

A divider is a line between two parts of a page.

**Use it** where space alone doesn’t keep them apart.

**Use instead:**

- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/polariscope.md) for a break that needs a name.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/polariscope.md) for a part that stands by itself.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Read a receipt

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        const PolariscopeDivider(),
        const SizedBox(height: 8),
        Text(delivery ? 'Total £15' : 'Total £12'),
        const SizedBox(height: 12),
        PolariscopeButton(
          onPressed: () => setState(() => delivery = !delivery),
          child: Text(delivery ? 'Remove delivery' : 'Add delivery'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: SplitReceipt()),
  ),
);
```

## Parameters

- `indent`: Space before the rule.
- `endIndent`: Space after the rule.

API: [PolariscopeDivider](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeDivider-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the delivery action. The rule itself needs no keyboard stop.
- **Screen readers.** Read Subtotal and Total in order. Their labels explain the relationship without relying on the divider.
- **Direction and type.** The horizontal rule separates the same two lines in either direction. The amount and its label grow with the text setting.
