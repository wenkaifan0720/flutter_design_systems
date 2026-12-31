# Divider in Ant Design

A divider is a line between two parts of a page.

**Use it** where space alone doesn’t keep them apart.

**Use instead:**

- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/ant.md) for a break that needs a name.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/ant.md) for a part that stands by itself.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Read a receipt

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        const AntDivider(size: AntSize.small),
        Text(delivery ? 'Total £15' : 'Total £12'),
        const SizedBox(height: 12),
        AntButton(
          onPressed: () => setState(() => delivery = !delivery),
          child: Text(delivery ? 'Remove delivery' : 'Add delivery'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: SplitReceipt()),
  ),
);
```

## Parameters

- `child`: The text in it.
- `align`: Where `child` is.
- `dashed`: Whether the line is dashed.
- `plain`: Whether `child` looks like normal text instead of a small heading, on a desktop.
- `size`: The size, which sets the space above and below it on a desktop.

API: [AntDivider](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntDivider-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** It isn’t read. Where it parts two groups, give each group a heading.
- **Direction and type.** A line across is the same in both reading directions.
