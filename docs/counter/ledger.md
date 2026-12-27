# Counter in Ledger

A counter rolls from one number to the next, digit by digit.

**Use it** for a number that changes in front of the reader, such as a total or a score.

**Use instead:**

- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/ledger.md) for a figure with its name and its change over time.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/ledger.md) for a small number beside a name.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Choose tickets

```dart
import 'package:ledger_ui/ledger_ui.dart';

class ChooseTickets extends StatefulWidget {
  const ChooseTickets({super.key});
  @override
  State<ChooseTickets> createState() => _ChooseTicketsState();
}

class _ChooseTicketsState extends State<ChooseTickets> {
  int tickets = 2;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [const Text('Tickets'), LedgerCounter(tickets)],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              const Text('To pay'),
              LedgerCounter(tickets * 14, format: (euros) => '€$euros'),
            ],
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              LedgerButton(
                const Text('Fewer'),
                onPressed: tickets == 1
                    ? null
                    : () => setState(() => tickets--),
              ),
              LedgerButton.filled(
                const Text('More'),
                onPressed: () => setState(() => tickets++),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: ChooseTickets()),
  ),
);
```

## Parameters

- `value`: The number it goes to.
- `format`: Writes the number, with a currency or a unit.

API: [LedgerCounter](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerCounter-class.html)

## Shared behaviour

- **Keyboard and focus.** A counter is a readout and takes no focus.
- **Screen readers.** The new number is there at once and is read once, never the digits on their way.
- **Motion.** With Reduce Motion the new number is there at once.
- **Direction and type.** A number with units stands as it does in a sentence of the reader's language, and `format` writes it with that language's digits.
