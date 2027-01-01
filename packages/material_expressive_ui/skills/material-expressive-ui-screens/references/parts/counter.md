# Counter: `ExpressiveCounter`

A counter rolls from one number to the next, digit by digit.

**Use it** for a number that changes in front of the reader, such as a total or a score.

**Use instead:**

- [`ExpressiveStat`](stat-tile.md) for a figure with its name and its change over time.
- [`ExpressiveBadge`](badge.md) for a small number beside a name.

## How it is made

`ExpressiveCounter(value, …)`

- `num value`: The number.
- `required TextStyle style`: The text style.
- `String Function(num)? format`: Writes the number, such as with a unit; in the user's language when null.
- `int fractionDigits = 0`: The number of decimals.
- `String? semanticsLabel`: What a screen reader reads; the number when null.

Used with it: [`ExpressiveFilledButton`](button.md), [`ExpressiveOutlinedButton`](buttons.md).

## Choose tickets

Add tickets and watch the two figures. Press several times quickly: the digits go on from where they are.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
            children: [
              const Text('Tickets'),
              ExpressiveCounter(
                tickets,
                style: DefaultTextStyle.of(context).style,
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              const Text('To pay'),
              ExpressiveCounter(
                tickets * 14,
                style: DefaultTextStyle.of(context).style,
                format: (euros) => '€$euros',
              ),
            ],
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              ExpressiveOutlinedButton(
                onPressed: tickets == 1
                    ? null
                    : () => setState(() => tickets--),
                child: const Text('Fewer'),
              ),
              ExpressiveFilledButton(
                onPressed: () => setState(() => tickets++),
                child: const Text('More'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
```
