import 'package:pixel_art_ui/pixel_art_ui.dart';

class SyncFolder extends StatefulWidget {
  const SyncFolder({super.key});
  @override
  State<SyncFolder> createState() => _SyncFolderState();
}

class _SyncFolderState extends State<SyncFolder> {
  bool running = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: PixelGrid.of(context).art(6),
    children: [
      if (running) const PixelSpinner(semanticLabel: 'Syncing folder'),
      PixelText(running ? 'Syncing folder' : 'Folder ready'),
      PixelButton(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}
