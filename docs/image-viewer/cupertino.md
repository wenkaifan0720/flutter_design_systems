# Image viewer in Cupertino (Flutter)

An image viewer shows a picture over the whole window, opened from its small picture.

**Use it** for photos and drawings people want to see large or look at closely.

**Use instead:**

- [Carousel](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/cupertino.md) for pictures people look through on the page itself.
- [Media with fallback](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/cupertino.md) for a picture that stays at its size.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Open a photo

Cupertino has no image viewer.

## Shared behaviour

- **Mouse and touch.** Swipe or use the arrow buttons to turn. Pinch, turn the wheel or tap twice to look closer. Pull the picture down to close.
- **Keyboard and focus.** The arrow keys turn, + and − change the size and Escape closes. The focus goes back to the small picture.
- **Screen readers.** The viewer reads each picture’s title and its place in the row.
- **Direction and type.** In right-to-left text the next picture comes from the left. The caption uses the selected text size.
