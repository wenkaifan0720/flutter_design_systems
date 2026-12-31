# Divider: `LedgerDivider`

A divider is a line between two parts of a page.

**Use it** where space alone doesn’t keep them apart.

**Use instead:**

- [`LedgerHead`](section-header.md) for a break that needs a name.
- [`LedgerSlip`](card.md) for a part that stands by itself.

## How it is made

`LedgerDivider(…)`

- `Widget? label`: The text in the line; it is shown in capitals.
- `bool strong = false`: Whether it is dark.
- `bool total = false`: Whether it is double, as above a total.
- `bool vertical = false`: Whether it is vertical.

Has to be true: `!(vertical && label != null)`.

Used with it: [`LedgerButton`](button.md).

## Read a receipt

Read the subtotal above the divider and the total below. Add or remove the delivery fee to change the total.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        const LedgerDivider(),
        const SizedBox(height: 12),
        Text(delivery ? 'Total £15' : 'Total £12'),
        const SizedBox(height: 12),
        LedgerButton(
          Text(delivery ? 'Remove delivery' : 'Add delivery'),
          onPressed: () => setState(() => delivery = !delivery),
        ),
      ],
    ),
  );
}
```
