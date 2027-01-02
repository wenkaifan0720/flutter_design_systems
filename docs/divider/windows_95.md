# Divider in Windows 95

A divider is a line between two parts of a page.

**Use it** where space alone doesn’t keep them apart.

**Use instead:**

- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/windows_95.md) for a break that needs a name.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/windows_95.md) for a part that stands by itself.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Read a receipt

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
        const Win95Divider(),
        const SizedBox(height: 8),
        Text(delivery ? 'Total £15' : 'Total £12'),
        const SizedBox(height: 12),
        Win95Button(
          onPressed: () => setState(() => delivery = !delivery),
          child: Text(delivery ? 'Remove delivery' : 'Add delivery'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: SplitReceipt()),
  ),
);
```

## Parameters

- `axis`: Its direction: `Axis.horizontal` is as wide as the space it gets, and `Axis.vertical` as high.

API: [Win95Divider](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Divider-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** It isn’t read. Where it parts two groups, give each group a heading.
- **Direction and type.** A line across is the same in both reading directions.
