# Divider: `RetroDesktopDivider`

A divider is a line between two parts of a page.

**Use it** where space alone doesn’t keep them apart.

**Use instead:**

- [`RetroDesktopSectionHeader`](section-header.md) for a break that needs a name.
- [`RetroDesktopCard`](card.md) for a part that stands by itself.

## How it is made

`RetroDesktopDivider(…)`

- `double indent = 0`: The space before the line.
- `double endIndent = 0`: The space after the line.

Has to be true: `indent >= 0`; `endIndent >= 0`.

`RetroDesktopDivider.etched(…)`: An engraved line: a dark one with a light one below it.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Read a receipt

Read the subtotal above the divider and the total below. Add or remove the delivery fee to change the total.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Subtotal £12'),
          const SizedBox(height: 12),
          const RetroDesktopDivider(),
          const SizedBox(height: 12),
          Text(delivery ? 'Total £15' : 'Total £12'),
          const SizedBox(height: 12),
          RetroDesktopButton(
            Text(delivery ? 'Remove delivery' : 'Add delivery'),
            onPressed: () => setState(() => delivery = !delivery),
          ),
        ],
      ),
    ),
  );
}
```
