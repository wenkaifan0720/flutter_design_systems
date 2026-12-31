# Counter in Fluent

A counter rolls from one number to the next, digit by digit.

**Use it** for a number that changes in front of the reader, such as a total or a score.

**Use instead:**

- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/fluent2.md) for a figure with its name and its change over time.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/fluent2.md) for a small number beside a name.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Choose tickets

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

void main() => runApp(
  const Fluent2App(
    home: Center(child: ChooseTickets()),
  ),
);
```

## Parameters

- `value`: The number.
- `format`: Writes the number as text; when null, a whole number as the app's language writes it.

API: [Fluent2Counter](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Counter-class.html)

## Shared behaviour

- **Keyboard and focus.** A counter is a readout and takes no focus.
- **Screen readers.** The new number is there at once and is read once, never the digits on their way.
- **Motion.** With Reduce Motion the digits fade and don’t roll.
- **Direction and type.** A number with units stands as it does in a sentence of the reader's language, and `format` writes it with that language's digits.
