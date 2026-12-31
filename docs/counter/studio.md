# Counter in Studio

A counter rolls from one number to the next, digit by digit.

**Use it** for a number that changes in front of the reader, such as a total or a score.

**Use instead:**

- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/studio.md) for a figure with its name and its change over time.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/studio.md) for a small number beside a name.

Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`. Setup, styles and palettes: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md).

## Choose tickets

```dart
import 'package:studio_ui/studio_ui.dart';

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
              StudioCounter(value: tickets),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              const Text('To pay'),
              StudioCounter(value: tickets * 14, format: (euros) => '€$euros'),
            ],
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              StudioButton(
                const Text('Fewer'),
                onPressed: tickets == 1
                    ? null
                    : () => setState(() => tickets--),
              ),
              StudioButton.lit(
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
  const StudioApp(
    home: Center(child: ChooseTickets()),
  ),
);
```

## Parameters

- `value`: The number.
- `format`: Writes the number, as with a unit and in the user's language; null writes it as Dart does.

API: [StudioCounter](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioCounter-class.html)

## Shared behaviour

- **Keyboard and focus.** A counter is a readout and takes no focus.
- **Screen readers.** The new number is there at once and is read once, never the digits on their way.
- **Motion.** With Reduce Motion the digits fade and don’t roll.
- **Direction and type.** A number with units stands as it does in a sentence of the reader's language, and `format` writes it with that language's digits.
