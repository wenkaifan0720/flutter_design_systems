# Image cropper

An image cropper lets people choose the part of an image that your app uses, and turn it.

**Use it** for a round photo of a person, a cover of a fixed shape, or a scan without the table round it.

**Use instead:**

- [File upload](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload.md) to take the image from someone’s device first.
- [Image viewer](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer.md) to look at an image closely.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-cropper/cupertino.md).

## Choose a profile photo

Not in Ant Design: only Minimal has it so far.

## Shared behaviour

- **Mouse and touch.** Drag the image under the frame. Two fingers or the wheel zoom, and a double tap zooms in and back. A ratio has handles at the corners, and a free shape also at its sides.
- **Keyboard and focus.** The arrow keys move the image, with Shift in larger steps. + and − zoom, and [ and ] turn it. The sides of a free shape are Tab stops of their own.
- **Screen readers.** The image is read with the part that is chosen. Each side of a free shape, or the position and the zoom of a fixed one, can be changed by itself.
- **Always full.** The frame never holds an empty corner: while the image is turned by degrees, the part gets a little smaller around its middle.
- **Phone photos.** A photo is cut as people see it, however the phone was held.
- **Direction and type.** The image, the ruler and a turn to the left stay as they are in right-to-left text.

Both photos are in the public domain: a red fox by the U.S. Fish and Wildlife Service and a meadow by the National Park Service.
