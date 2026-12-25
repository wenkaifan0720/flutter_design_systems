# Meter: `FrostedMeter`

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [`FrostedLinearProgressIndicator`](linear-progress.md) for a task that comes to an end.
- [`FrostedGauge`](gauge.md) for one reading shown large.

## How it is made

`FrostedMeter(fraction, …)`

- `double fraction`: Occupied fraction between zero and one.
- `required FrostedHue hue`: Colour sampled for the filled portion.
- `bool over = false`: Whether the pane is over its budget: no track, the rest in the over red.
- `FrostedMeterSize size = FrostedMeterSize.regular`: How tall the meter stands: 4, or a small pane's 3.
- `String? label`: Names the meter.

## Its pieces

`FrostedHue(…)`

- `required Color a`: The first stop of the hue's marks.
- `required Color b`: The second stop of the hue's marks.
- `required Color foreground`: The hue's text colour for words and figures on its tint.
- `required Color foregroundDeep`: The deeper text colour for labels set on the marks themselves.
- `required Color tint`: The hue's fill.
- `required Color tintSolid`: The hue's small solid: a monogram, a token, a legend dot.
- `required Color edge`: The hue's hairline.
- `Color? foregroundQuiet`: A share's figures on the hue's pane, quieter than `foreground`.
- `Color? foregroundNote`: A note or a due day on the hue's pane.

`FrostedHue.turned(…)`: A hue of the spectrum turned to `degrees` on the wheel, at Frosted's pastel lightness, for a record that names no spectrum: its marks at 74% and 72% lightness fifteen degrees apart, its text colour at 36% (80% when `dark`), its deep text colour (on the marks themselves, a share's plate) at 24%. Also takes `double degrees`, `double saturation`, `required bool dark`. Without `a`, `b`, `foreground`, `foregroundDeep`, `tint`, `tintSolid`, `edge`, `foregroundQuiet`, `foregroundNote`.

`FrostedMeterSize`: `regular`, `small`

Used with it: [`FrostedButton`](button.md).

## Check room capacity

The room holds eight people. Add two at a time and watch the level and count change. Reset the room when all eight places are taken.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class CheckCapacity extends StatefulWidget {
  const CheckCapacity({super.key});
  @override
  State<CheckCapacity> createState() => _CheckCapacityState();
}

class _CheckCapacityState extends State<CheckCapacity> {
  int people = 2;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FrostedMeter(
          people / 8,
          hue: context.frostedTheme.hue(0),
          label: 'Room capacity',
        ),
        const SizedBox(height: 12),
        Text('$people of 8 places'),
        const SizedBox(height: 12),
        FrostedButton(
          onPressed: () =>
              setState(() => people = people == 8 ? 2 : people + 2),
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
        ),
      ],
    ),
  );
}
```
