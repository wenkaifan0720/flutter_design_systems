# Divider in Minimal

A divider is a line between two parts of a page.

**Use it** where space alone doesn’t keep them apart.

**Use instead:**

- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/minimal.md) for a break that needs a name.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/minimal.md) for a part that stands by itself.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Read a receipt

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        const MinimalDivider(),
        const SizedBox(height: 12),
        Text(delivery ? 'Total £15' : 'Total £12'),
        const SizedBox(height: 12),
        MinimalButton(
          child: Text(delivery ? 'Remove delivery' : 'Add delivery'),
          onPressed: () => setState(() => delivery = !delivery),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: SplitReceipt()),
  ),
);
```

## Parameters

- `label`: The text in the middle of the line.
- `indent`: The space before the line, or above a vertical one.
- `endIndent`: The space after the line, or below a vertical one.
- `space`: Its height with the space around the line, or its width when it is vertical; null uses the style's size, or 16.

API: [MinimalDivider](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalDivider-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** It isn’t read. Where it parts two groups, give each group a heading.
- **Direction and type.** A line across is the same in both reading directions.
