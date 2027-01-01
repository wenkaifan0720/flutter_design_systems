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
