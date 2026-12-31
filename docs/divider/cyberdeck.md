# Divider in Cyberpunk

A divider is a line between two parts of a page.

**Use it** where space alone doesn’t keep them apart.

**Use instead:**

- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/cyberdeck.md) for a break that needs a name.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/cyberdeck.md) for a part that stands by itself.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Read a receipt

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        const CyberdeckDivider(),
        const SizedBox(height: 12),
        Text(delivery ? 'Total £15' : 'Total £12'),
        const SizedBox(height: 12),
        CyberdeckButton(
          onPressed: () => setState(() => delivery = !delivery),
          child: Text(delivery ? 'Remove delivery' : 'Add delivery'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: SplitReceipt()),
  ),
);
```

## Parameters

- `label`: The label.
- `style`: Its style, over `CyberdeckThemeData.dividerStyle`: `sideColor` or `side` is the line, `foregroundColor` the label, `backgroundColor` the marks at its ends and `padding` the space around the label.

API: [CyberdeckDivider](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckDivider-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** It isn’t read. Where it parts two groups, give each group a heading.
- **Direction and type.** A line across is the same in both reading directions.
