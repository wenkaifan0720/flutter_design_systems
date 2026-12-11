import 'package:pixel_art_ui/pixel_art_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => PixelButton(
    onPressed: () => showPixelSideSheet<void>(
      context: context,
      title: const Text('File details'),
      builder: (_) => const PixelText('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}
