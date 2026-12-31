# Counter in Adobe Spectrum

A counter rolls from one number to the next, digit by digit.

**Use it** for a number that changes in front of the reader, such as a total or a score.

**Use instead:**

- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/spectrum.md) for a figure with its name and its change over time.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/spectrum.md) for a small number beside a name.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Choose tickets

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
              SpectrumCounter(value: tickets),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              const Text('To pay'),
              SpectrumCounter(
                value: tickets * 14,
                format: (euros) => '€$euros',
              ),
            ],
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              SpectrumButton(
                onPressed: tickets == 1
                    ? null
                    : () => setState(() => tickets--),
                child: const Text('Fewer'),
              ),
              SpectrumButton(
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
  const SpectrumApp(
    home: Center(child: ChooseTickets()),
  ),
);
```

## Parameters

- `value`: The number.
- `format`: Writes the number, such as with a unit; as the app's language does when null.
- `textStyle`: The text style, over the `DefaultTextStyle`.

API: [SpectrumCounter](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumCounter-class.html)

## Shared behaviour

- **Keyboard and focus.** A counter is a readout and takes no focus.
- **Screen readers.** The new number is there at once and is read once, never the digits on their way.
- **Motion.** With Reduce Motion the digits fade and don’t roll.
- **Direction and type.** A number with units stands as it does in a sentence of the reader's language, and `format` writes it with that language's digits.
