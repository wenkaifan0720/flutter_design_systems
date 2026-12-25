# Divider in Comic

A divider is a line between two parts of a page.

**Use it** where space alone doesn’t keep them apart.

**Use instead:**

- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/comic.md) for a break that needs a name.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/comic.md) for a part that stands by itself.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Read a receipt

```dart
import 'package:comic_ui/comic_ui.dart';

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
        const ComicDivider(),
        const SizedBox(height: 12),
        Text(delivery ? 'Total £15' : 'Total £12'),
        const SizedBox(height: 12),
        ComicButton(
          child: Text(delivery ? 'Remove delivery' : 'Add delivery'),
          onPressed: () => setState(() => delivery = !delivery),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const ComicApp(
    home: Center(child: SplitReceipt()),
  ),
);
```

## Parameters

- `axis`: Across the page, or down a row.
- `label`: Text in the middle of a horizontal rule.
- `space`: The space on either side of the rule.

API: [ComicDivider](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicDivider-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the delivery action. The rule itself needs no keyboard stop.
- **Screen readers.** Read Subtotal and Total in order. Their labels explain the relationship without relying on the divider.
- **Direction and type.** The horizontal rule separates the same two lines in either direction. The amount and its label grow with the text setting.
