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
