# Image cropper in Polariscope

An image cropper lets people choose the part of an image that your app uses, and turn it.

**Use it** for a round photo of a person, a cover of a fixed shape, or a scan without the table round it.

**Use instead:**

- [File upload](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/polariscope.md) to take the image from someone’s device first.
- [Image viewer](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/polariscope.md) to look at an image closely.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Choose a profile photo

Not in Polariscope: only Minimal has it so far.

## Shared behaviour

- **Mouse and touch.** Drag the image under the frame. Two fingers or the wheel zoom, and a double tap zooms in and back. A ratio has handles at the corners, and a free shape also at its sides.
- **Keyboard and focus.** The arrow keys move the image, with Shift in larger steps. + and − zoom, and [ and ] turn it. The sides of a free shape are Tab stops of their own.
- **Screen readers.** The image is read with the part that is chosen. Each side of a free shape, or the position and the zoom of a fixed one, can be changed by itself.
- **Always full.** The frame never holds an empty corner: while the image is turned by degrees, the part gets a little smaller around its middle.
- **Phone photos.** A photo is cut as people see it, however the phone was held.
- **Direction and type.** The image, the ruler and a turn to the left stay as they are in right-to-left text.

Both photos are in the public domain: a red fox by the U.S. Fish and Wildlife Service and a meadow by the National Park Service.
