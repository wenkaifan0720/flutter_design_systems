# Image cropper in Minimal

An image cropper lets people choose the part of an image that your app uses, and turn it.

**Use it** for a round photo of a person, a cover of a fixed shape, or a scan without the table round it.

**Use instead:**

- [File upload](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/minimal.md) to take the image from someone’s device first.
- [Image viewer](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/minimal.md) to look at an image closely.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Choose a profile photo

```dart
import 'package:minimal_ui/minimal_ui.dart';

class ChooseProfilePhoto extends StatefulWidget {
  const ChooseProfilePhoto({super.key});
  @override
  State<ChooseProfilePhoto> createState() => _ChooseProfilePhotoState();
}

class _ChooseProfilePhotoState extends State<ChooseProfilePhoto> {
  static const photo = AssetImage('assets/photographs/fox.webp');

  RawImageCrop? crop;

  Future<void> choose() async {
    final chosen = await showMinimalImageCropper(
      context,
      image: photo,
      value: crop,
      shapes: const [RawImageCropShape.circle()],
    );
    if (chosen != null && mounted) setState(() => crop = chosen);
  }

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      MinimalAvatar(
        'Robin Fox',
        size: 80,
        photo: switch (crop) {
          final crop? => RawCroppedImage(photo, crop, width: 240),
          null => null,
        },
      ),
      MinimalButton(
        variant: MinimalButtonVariant.secondary,
        onPressed: choose,
        child: Text(crop == null ? 'Add photo' : 'Change photo'),
      ),
    ],
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: ChooseProfilePhoto()),
  ),
);
```

## Crop a cover

```dart
import 'dart:ui' show ImageByteFormat;

import 'package:minimal_ui/minimal_ui.dart';

class CropCover extends StatefulWidget {
  const CropCover({super.key});
  @override
  State<CropCover> createState() => _CropCoverState();
}

class _CropCoverState extends State<CropCover> {
  static const photo = AssetImage('assets/photographs/meadow.webp');

  RawImageCrop? crop;
  String saved = 'Not saved yet';

  Future<void> save() async {
    final cover = await crop!.toImage(photo, width: 1200);
    final size = '${cover.width} × ${cover.height} pixels';
    final png = await cover.toByteData(format: ImageByteFormat.png);
    cover.dispose();
    // Your app uploads the bytes here.
    final kilobytes = png!.lengthInBytes ~/ 1000;
    if (mounted) setState(() => saved = 'Saved: $size, $kilobytes kB');
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MinimalImageCropper(
            image: photo,
            value: crop,
            onChanged: (next) => setState(() => crop = next),
            shapes: const [
              RawImageCropShape.ratio(16, 9),
              RawImageCropShape.square(),
            ],
          ),
          MinimalButton(
            onPressed: crop == null ? null : save,
            child: const Text('Save'),
          ),
          const SizedBox(height: 12),
          Text(saved),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: CropCover()),
  ),
);
```

## Parameters

- `image`: The image.
- `value`: The area that is chosen.
- `onChanged`: Called with the new part, also while the image moves, and once as it has loaded when `value` is null.
- `shapes`: The shapes that the area can have: one, or up to four to choose from.
- `semanticLabel`: The name for a screen reader; "Crop image" when null, in the app's language.

API: [MinimalImageCropper](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalImageCropper-class.html)

## Shared behaviour

- **Mouse and touch.** Drag the image under the frame. Two fingers or the wheel zoom, and a double tap zooms in and back. A ratio has handles at the corners, and a free shape also at its sides.
- **Keyboard and focus.** The arrow keys move the image, with Shift in larger steps. + and − zoom, and [ and ] turn it. The sides of a free shape are Tab stops of their own.
- **Screen readers.** The image is read with the part that is chosen. Each side of a free shape, or the position and the zoom of a fixed one, can be changed by itself.
- **Always full.** The frame never holds an empty corner: while the image is turned by degrees, the part gets a little smaller around its middle.
- **Phone photos.** A photo is cut as people see it, however the phone was held.
- **Direction and type.** The image, the ruler and a turn to the left stay as they are in right-to-left text.

Both photos are in the public domain: a red fox by the U.S. Fish and Wildlife Service and a meadow by the National Park Service.
