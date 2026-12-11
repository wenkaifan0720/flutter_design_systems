import 'package:pixel_art_ui/pixel_art_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => PixelPopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => PixelButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const PixelText('Only invited people can read this file.'),
  );
}
