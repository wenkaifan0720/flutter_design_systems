# Counter in Liquid Glass

A counter rolls from one number to the next, digit by digit.

**Use it** for a number that changes in front of the reader, such as a total or a score.

**Use instead:**

- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/liquid_glass.md) for a figure with its name and its change over time.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/liquid_glass.md) for a small number beside a name.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Choose tickets

Not in Liquid Glass: Liquid Glass has no counter.

## Shared behaviour

- **Keyboard and focus.** A counter is a readout and takes no focus.
- **Screen readers.** The new number is there at once and is read once, never the digits on their way.
- **Motion.** With Reduce Motion the new number is there at once.
- **Direction and type.** A number with units stands as it does in a sentence of the reader's language, and `format` writes it with that language's digits.
