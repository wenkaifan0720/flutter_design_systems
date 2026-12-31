# Counter: `GlassCounter`

A counter rolls from one number to the next, digit by digit.

**Use it** for a number that changes in front of the reader, such as a total or a score.

**Use instead:**

- [`GlassStat`](stat-tile.md) for a figure with its name and its change over time.
- [`GlassBadge`](badge.md) for a small number beside a name.

## How it is made

`GlassCounter(…)`

- `required num value`: The number.
- `String Function(num)? format`: Writes the number: with a unit, or without marks where it is no count, as a year or a code.
- `Duration stagger = const Duration(milliseconds: 85)`: How much later than the one before it each digit that changes sets out; with `Duration.zero` all go together.

Used with it: [`GlassButton`](button.md).

## Choose tickets

Add tickets and watch the two figures. Press several times quickly: the digits go on from where they are.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ChooseTickets extends StatefulWidget {
  const ChooseTickets({super.key});

  @override
  State<ChooseTickets> createState() => _ChooseTicketsState();
}

class _ChooseTicketsState extends State<ChooseTickets> {
  int tickets = 2;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          const Text('Tickets'),
          GlassCounter(value: tickets),
        ],
      ),
      const SizedBox(height: 8),
      Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          const Text('To pay'),
          GlassCounter(value: tickets * 14, format: (euros) => '€$euros'),
        ],
      ),
      const SizedBox(height: 12),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          GlassButton(
            onPressed: tickets == 1 ? null : () => setState(() => tickets--),
            child: const Text('Fewer'),
          ),
          GlassButton(
            onPressed: () => setState(() => tickets++),
            child: const Text('More'),
          ),
        ],
      ),
    ],
  );
}
```
