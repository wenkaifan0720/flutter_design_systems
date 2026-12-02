import 'package:civic_ui/civic_ui.dart';

class SyncFolder extends StatefulWidget {
  const SyncFolder({super.key});
  @override
  State<SyncFolder> createState() => _SyncFolderState();
}

class _SyncFolderState extends State<SyncFolder> {
  bool syncing = false;
  bool done = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      if (syncing)
        const CivicSpinner(label: Text('Syncing folder'))
      else
        Text(done ? 'Folder ready' : 'Folder not synced yet'),
      CivicButton.secondary(
        expand: false,
        onPressed: () => setState(() {
          done = syncing;
          syncing = !syncing;
        }),
        child: Text(syncing ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}
