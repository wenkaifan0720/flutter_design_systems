import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SyncFolder extends StatefulWidget {
  const SyncFolder({super.key});
  @override
  State<SyncFolder> createState() => _SyncFolderState();
}

class _SyncFolderState extends State<SyncFolder> {
  bool running = false;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        if (running)
          const RetroDesktopCircularProgressIndicator(
            semanticLabel: 'Syncing folder',
          ),
        Text(running ? 'Syncing folder' : 'Folder ready'),
        RetroDesktopButton(
          Text(running ? 'Finish sync' : 'Start sync'),
          onPressed: () => setState(() => running = !running),
        ),
      ],
    ),
  );
}
