# Dial picker in Liquid Glass

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/liquid_glass.md) where a flat, wide control fits better.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/liquid_glass.md) for a number people know and type.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/liquid_glass.md) for a reading people can’t change.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Set the thermostat

Not in Liquid Glass: Liquid Glass has no dial; a slider or a stepper sets a value (see Slider).

## Shared behaviour

- **Keyboard and focus.** The dial is one Tab stop. The arrow keys go one step, Page Up and Page Down a larger one, and Home and End to the ends.
- **Screen readers.** It is read as a slider, with its name and its value as your app writes it, such as "21.5 °C".
- **Direction and type.** In most design systems the arc runs from the right in right-to-left text. The value in the middle gets smaller where it doesn’t fit.
