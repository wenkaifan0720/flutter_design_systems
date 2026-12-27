# Image viewer in Liquid Glass

An image viewer shows a picture over the whole window, opened from its small picture.

**Use it** for photos and drawings people want to see large or look at closely.

**Use instead:**

- [Carousel](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/liquid_glass.md) for pictures people look through on the page itself.
- [Media with fallback](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/liquid_glass.md) for a picture that stays at its size.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Open a photo

Not in Liquid Glass: It comes with the next version.

## Shared behaviour

- **Mouse and touch.** Swipe or use the arrow buttons to turn. Pinch, turn the wheel or tap twice to look closer. Pull the picture down to close.
- **Keyboard and focus.** The arrow keys turn, + and − change the size and Escape closes. The focus goes back to the small picture.
- **Screen readers.** The viewer reads each picture’s title and its place in the row.
- **Direction and type.** In RTL the next picture comes from the left. The caption uses the selected text size.
