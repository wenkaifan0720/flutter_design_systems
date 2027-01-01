# Slider: `Fluent2Slider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`Fluent2SpinButton`](number-field.md) for an exact number.
- [`Fluent2RangeSlider`](range-slider.md) for a lowest and a highest value.
- [`Fluent2DialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`Fluent2Slider(…)`

- `required double value`: The current value.
- `required ValueChanged<double>? onChanged`: Called with the new value while the thumb moves; null disables it.
- `required String semanticLabel`: The name for a screen reader.
- `double min = 0`: The value at the start; of a vertical slider at the bottom.
- `double max = 100`: The value at the end; of a vertical slider at the top.
- `double? step`: The distance between two values it can take; null allows every value.
- `Axis axis = Axis.horizontal`: The direction of the line.
- `Fluent2SliderSize size = Fluent2SliderSize.medium`: The size.
- `String Function(double)? valueLabel`: Writes the value as text for a screen reader; the plain number when null.
- `ValueChanged<double>? onChangeEnd`: Called with the value when the thumb is released.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `MouseCursor? mouseCursor`: The mouse cursor.

Has to be true: `step == null || step > 0`; `max > min`.

## Its pieces

`Fluent2SliderSize`: `small`, `medium`

## Set the volume

Move the handle, and the volume changes in steps of five.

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
```

## Stand a slider upright

Move a handle up to make its band louder and down to make it quieter. The colour begins at 0 in the middle.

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
```
