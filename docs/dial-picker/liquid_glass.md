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

- **Keyboard and focus.** The dial is one Tab stop. Arrow keys move one step, Page Up and Page Down a larger step, Home and End to the ends.
- **Screen readers.** The dial is a slider: its name, its value as the page writes it, such as "21.5 °C", and increase and decrease actions.
- **Direction and type.** In right-to-left text the arc turns the other way, rising from the right. At 200% text the value in the middle scales down to fit.
