# Divider: `FrostedDivider`

A divider marks a boundary inside a short run of content. Keep the text on both sides meaningful even when the rule is invisible.

## How it is made

`FrostedDivider(…)`

- `double height = 1`: The vertical space reserved for the component.
- `double? thickness`: Sets the thickness of the line.
- `double indent = 0`: Insets the line at its reading start.
- `double endIndent = 0`: Insets the line at its reading end.
- `Color? color`: The line's colour; null is the theme's hairline text colour.

`FrostedDivider.vertical(…)`: A rule down, standing in `width` of space. Also takes `double width = 1`. Without `height`.

Used with it: [`FrostedButton`](button.md).

## Read a receipt

Read the subtotal above the divider and the total below. Add or remove the delivery fee to change the total.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        const FrostedDivider(),
        const SizedBox(height: 12),
        Text(delivery ? 'Total £15' : 'Total £12'),
        const SizedBox(height: 12),
        FrostedButton(
          onPressed: () => setState(() => delivery = !delivery),
          child: Text(delivery ? 'Remove delivery' : 'Add delivery'),
        ),
      ],
    ),
  );
}
```
