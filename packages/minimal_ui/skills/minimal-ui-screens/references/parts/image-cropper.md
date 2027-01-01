# Image cropper: `MinimalImageCropper`

An image cropper lets people choose the part of an image that your app uses, and turn it.

**Use it** for a round photo of a person, a cover of a fixed shape, or a scan without the table round it.

**Use instead:**

- [`MinimalFileUpload`](file-upload.md) to take the image from someone’s device first.
- [`MinimalThumbnail`](image-viewer.md) to look at an image closely.

## How it is made

`MinimalImageCropper(…)`

- `required ImageProvider<Object> image`: The image.
- `required RawImageCrop? value`: The part that is chosen.
- `required ValueChanged<RawImageCrop>? onChanged`: Called with the new part, also while the image moves, and once as it has loaded when `value` is null.
- `List<RawImageCropShape> shapes = const [RawImageCropShape.free()]`: The shapes that the part can have: one, or up to four to choose from.
- `String? semanticLabel`: The name for a screen reader; "Crop image" when null, in the app's language.

Has to be true: `shapes.length > 0 && shapes.length <= 4`.

## Its pieces

`RawImageCrop(…)`: The part of an image that people chose in a `RawImageCropper`, and how they turned it.

- `required Rect rect`: The part, in whole pixels of the image before it is turned.
- `double angle = 0`: How far the image is turned clockwise under the rectangle, in degrees from -45 to 45, such as to level a horizon.
- `int quarterTurns = 0`: How often the part is turned clockwise by 90 degrees, from 0 to 3.
- `bool isMirrored = false`: Whether the part is mirrored left to right, after it is turned.

Has to be true: `angle >= -45 && angle <= 45`; `quarterTurns >= 0 && quarterTurns < 4`.

`RawImageCropShape.free(…)`: The shape of the part that people choose in a `RawImageCropper`.

- `String? label`: The name, such as "Cover"; null uses that of the shape, such as "16:9" or "Square", in the app's language.

`RawImageCropShape.ratio(…)`: A rectangle as wide to its height as `width` to `height`, such as 16 to 9. Also takes `double width`, `double height`. Has to be true: `width > 0 && height > 0`.

`RawImageCropShape.square(…)`: A square.

`RawImageCropShape.circle(…)`: A circle, such as for the portrait of an account.

Used with it: [`MinimalAvatar`](avatar.md), [`MinimalButton`](button.md), [`MinimalButtonVariant`](button.md).

## Choose a profile photo

Press Add photo, move the face into the circle and press Done: the avatar shows the part. Press Change photo and it is where you left it.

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
```

## Crop a cover

Choose the wide shape or the square, and move, zoom or straighten the image. Save cuts it, and the line below says how large it is now.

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
```
