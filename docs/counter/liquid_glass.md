# Counter in Liquid Glass

A counter rolls from one number to the next, digit by digit.

**Use it** for a number that changes in front of the reader, such as a total or a score.

**Use instead:**

- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/liquid_glass.md) for a figure with its name and its change over time.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/liquid_glass.md) for a small number beside a name.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Choose tickets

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

void main() => runApp(
  const GlassApp(
    home: Center(child: ChooseTickets()),
  ),
);
```

## Parameters

- `value`: The number.
- `format`: Writes the number: with a unit, or without marks where it is no count, as a year or a code.
- `style`: The style of the digits, over the `DefaultTextStyle`.
- `stagger`: How much later than the one before it each digit that changes sets out; with `Duration.zero` all go together.

API: [GlassCounter](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassCounter-class.html)

## Shared behaviour

- **Keyboard and focus.** A counter is a readout and takes no focus.
- **Screen readers.** The new number is there at once and is read once, never the digits on their way.
- **Motion.** With Reduce Motion the digits fade and don’t roll.
- **Direction and type.** A number with units stands as it does in a sentence of the reader's language, and `format` writes it with that language's digits.
