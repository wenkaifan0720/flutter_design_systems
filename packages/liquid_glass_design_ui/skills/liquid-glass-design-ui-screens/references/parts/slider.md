# Slider: `GlassSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`GlassNumberField`](number-field.md) for an exact number.
- [`GlassRangeSlider`](range-slider.md) for a lowest and a highest value.

## How it is made

`GlassSlider(…)`

- `required double value`: Where the knob is, from `min` to `max`.
- `required ValueChanged<double>? onChanged`: Called while the knob is pulled, and once more with where it will rest; also for keys and screen readers.
- `ValueChanged<double>? onChangeStart`: Called with the value when the knob is touched, and when it is let go.
- `ValueChanged<double>? onChangeEnd`: Called with the value when the knob is touched, and when it is let go.
- `double min = 0`: The values at the two ends.
- `double max = 1`: The values at the two ends.
- `Widget? minIcon`: What stands before the line and after it, such as a quiet and a loud speaker; none when null.
- `Widget? maxIcon`: What stands before the line and after it, such as a quiet and a loud speaker; none when null.
- `double? step`: How far the values the knob can rest on are apart, from `min` on; it rests anywhere when null.
- `double? altStep`: How far an arrow key goes on a Mac while Option is held, finer or larger than `step`: 1 where the step is 10, say.
- `List<GlassSliderTick>? ticks`: Marks under the line; none when null.
- `double? neutralValue`: The value from which the line is coloured to the knob, on either side of it, such as 0 from -1 to 1; from the line's start when null.
- `bool showThumb = true`: Whether it has a knob.
- `Axis axis = Axis.horizontal`: Which way the line runs.
- `Color? color`: The colour of the line up to the knob; the page's accent when null.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `String? semanticLabel`: The name for a screen reader.
- `String Function(double)? semanticFormatterCallback`: How a screen reader says a value; as a share of the way in percent when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `min < max`; `value >= min && value <= max`; `step == null || step > 0`; `altStep == null || altStep > 0`; `neutralValue == null || neutralValue >= min && neutralValue <= max`.

## Its pieces

`GlassSliderTick(value, …)`: A mark under the line of a `GlassSlider` or a `GlassRangeSlider`, at one of its values.

- `double value`: Where it is, from the slider's min to its max.
- `String? label`: Its name: what a screen reader says at `value`.

## Set the volume

Move the handle, and the volume changes in steps of five.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassSlider(
          value: volume,
          max: 100,
          step: 5,
          ticks: const [
            GlassSliderTick(0),
            GlassSliderTick(25),
            GlassSliderTick(50),
            GlassSliderTick(75),
            GlassSliderTick(100),
          ],
          semanticLabel: 'Volume',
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
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
                child: GlassSlider(
                  axis: Axis.vertical,
                  value: level,
                  min: -12,
                  max: 12,
                  step: 1,
                  ticks: const [
                    GlassSliderTick(-12),
                    GlassSliderTick(0),
                    GlassSliderTick(12),
                  ],
                  neutralValue: 0,
                  semanticLabel: band,
                  semanticFormatterCallback: decibels,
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
