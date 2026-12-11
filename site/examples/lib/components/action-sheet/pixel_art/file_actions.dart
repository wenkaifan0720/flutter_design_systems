import 'package:pixel_art_ui/pixel_art_ui.dart';

class FileActions extends StatefulWidget {
  const FileActions({super.key});
  @override
  State<FileActions> createState() => _FileActionsState();
}

class _FileActionsState extends State<FileActions> {
  bool pinned = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      PixelButton(
        onPressed: () => showPixelActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            PixelSheetAction(
              const Text('Pin'),
              onPressed: () => setState(() => pinned = true),
            ),
            PixelSheetAction(
              const Text('Unpin'),
              onPressed: () => setState(() => pinned = false),
            ),
          ],
        ),
        child: const Text('File actions'),
      ),
      const PixelGapY(6),
      PixelText(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}
