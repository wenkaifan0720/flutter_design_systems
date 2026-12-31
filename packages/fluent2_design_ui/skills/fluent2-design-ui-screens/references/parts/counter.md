# Counter: `Fluent2Counter`

A counter rolls from one number to the next, digit by digit.

**Use it** for a number that changes in front of the reader, such as a total or a score.

**Use instead:**

- [`Fluent2Stat`](stat-tile.md) for a figure with its name and its change over time.
- [`Fluent2Badge`](badge.md) for a small number beside a name.

## How it is made

`Fluent2Counter(…)`

- `required double value`: The number.
- `double? from`: The number to start from at first; when null, it doesn't count at first.
- `String Function(double)? format`: Writes the number as text; when null, a whole number as the app's language writes it.
- `Fluent2CounterStyle style = Fluent2CounterStyle.title1`: The size of the text.
- `Color? color`: The colour; the text colour when null.

## Its pieces

`Fluent2ButtonAppearance`: `secondary`, `primary`, `outline`, `subtle`, `transparent`

`Fluent2CounterStyle`: `body1Strong`, `subtitle1`, `title1`, `largeTitle`

Used with it: [`Fluent2Button`](button.md).

## Choose tickets

Add tickets and watch the two figures. Press several times quickly: the digits go on from where they are.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
              Fluent2Counter(value: tickets.toDouble()),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              const Text('To pay'),
              Fluent2Counter(
                value: (tickets * 14).toDouble(),
                format: (euros) => '€${euros.round()}',
              ),
            ],
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              Fluent2Button(
                onPressed: tickets == 1
                    ? null
                    : () => setState(() => tickets--),
                child: const Text('Fewer'),
              ),
              Fluent2Button(
                appearance: Fluent2ButtonAppearance.primary,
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
