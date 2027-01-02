# Slider in Fluent

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/fluent2.md) for an exact number.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/fluent2.md) for a lowest and a highest value.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/fluent2.md) for a value people know from a knob, such as the temperature of a room.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Set the volume

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class SetVolume extends StatefulWidget {
  const SetVolume({super.key});
  @override
  State<SetVolume> createState() => _SetVolumeState();
}

class _SetVolumeState extends State<SetVolume> {
  double volume = 40;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Fluent2Slider(
          value: volume,
          max: 100,
          step: 5,
          semanticLabel: 'Volume',
          valueLabel: (v) => '${v.round()}%',
          onChanged: (next) => setState(() => volume = next),
        ),
        const SizedBox(height: 12),
        Text('Volume ${volume.round()}%'),
      ],
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: SetVolume()),
  ),
);
```

## Stand a slider upright

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class SetTone extends StatefulWidget {
  const SetTone({super.key});

  @override
  State<SetTone> createState() => _SetToneState();
}

class _SetToneState extends State<SetTone> {
  final levels = {'Bass': 4.0, 'Middle': 0.0, 'Treble': -2.0};

  String decibels(double value) => '${value > 0 ? '+' : ''}${value.round()} dB';

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 24,
    children: [
      for (final MapEntry(key: band, value: level) in levels.entries)
        SizedBox(
          width: 64,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              SizedBox(
                height: 160,
                child: Fluent2Slider(
                  axis: Axis.vertical,
                  value: level,
                  min: -12,
                  max: 12,
                  step: 1,
                  semanticLabel: band,
                  valueLabel: decibels,
                  onChanged: (next) => setState(() => levels[band] = next),
                ),
              ),
              Text(band),
              Text(decibels(level)),
            ],
          ),
        ),
    ],
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: SetTone()),
  ),
);
```

## Parameters

- `value`: The current value.
- `max`: The value at the end; of a vertical slider at the top.
- `step`: The distance between two values it can take; null allows every value.
- `axis`: The direction of the line.
- `semanticLabel`: The name for a screen reader.
- `valueLabel`: Writes the value as text for a screen reader; the plain number when null.
- `onChanged`: Called with the new value while the thumb moves; null disables it.

API: [Fluent2Slider](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Slider-class.html)

## Shared behaviour

- **Keyboard and focus.** The arrow keys move it by a step. In most design systems it is one Tab stop, Page Up and Page Down move it by a larger step, and Home and End to the ends.
- **Screen readers.** It is read with its label and its value. Give the value words where a percentage says too little, such as "12 books".
- **Direction and type.** The low end is at the reading start, so in right-to-left text Left raises the value.
