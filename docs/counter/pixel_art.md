# Counter in Pixel

A counter rolls from one number to the next, digit by digit.

**Use it** for a number that changes in front of the reader, such as a total or a score.

**Use instead:**

- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/pixel_art.md) for a figure with its name and its change over time.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/pixel_art.md) for a small number beside a name.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Choose tickets

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        spacing: PixelGrid.of(context).art(6),
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: PixelGrid.of(context).art(4),
            children: [
              const PixelText('Tickets'),
              PixelCounter(value: tickets),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: PixelGrid.of(context).art(4),
            children: [
              const PixelText('To pay'),
              PixelCounter(value: tickets * 14, format: (euros) => '€$euros'),
            ],
          ),
          Wrap(
            spacing: PixelGrid.of(context).art(6),
            runSpacing: 8,
            children: [
              PixelButton(
                onPressed: tickets == 1
                    ? null
                    : () => setState(() => tickets--),
                child: const Text('Fewer'),
              ),
              PixelButton.primary(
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
  const PixelApp(
    home: Center(child: ChooseTickets()),
  ),
);
```

## Parameters

- `value`: The number.
- `format`: Writes the number, with a unit for instance; as Dart writes it when null.

API: [PixelCounter](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelCounter-class.html)

## Shared behaviour

- **Keyboard and focus.** A counter is a readout and takes no focus.
- **Screen readers.** The new number is there at once and is read once, never the digits on their way.
- **Motion.** With Reduce Motion the digits fade and don’t roll.
- **Direction and type.** A number with units stands as it does in a sentence of the reader's language, and `format` writes it with that language's digits.
