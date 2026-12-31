# Counter: `MinimalCounter`

A counter rolls from one number to the next, digit by digit.

**Use it** for a number that changes in front of the reader, such as a total or a score.

**Use instead:**

- [`MinimalStat`](stat-tile.md) for a figure with its name and its change over time.
- [`MinimalBadge`](badge.md) for a small number beside a name.

## How it is made

`MinimalCounter(value, …)`

- `int value`: The number.
- `TextStyle? textStyle`: The text style; when null, the style's over `MinimalThemeData.figure`.
- `String Function(int)? format`: Makes the text for the number, such as `12d`; null shows only the number.

Used with it: [`MinimalButton`](button.md), [`MinimalButtonVariant`](button.md).

## Choose tickets

Add tickets and watch the two figures. Press several times quickly: the digits go on from where they are.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
            children: [const Text('Tickets'), MinimalCounter(tickets)],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              const Text('To pay'),
              MinimalCounter(tickets * 14, format: (euros) => '€$euros'),
            ],
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              MinimalButton(
                variant: MinimalButtonVariant.secondary,
                onPressed: tickets == 1
                    ? null
                    : () => setState(() => tickets--),
                child: const Text('Fewer'),
              ),
              MinimalButton(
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
