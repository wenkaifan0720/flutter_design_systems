import 'package:hologram_ui/hologram_ui.dart';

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
    spacing: 12,
    children: [
      if (running) const HologramSpinner(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      HologramButton(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}
