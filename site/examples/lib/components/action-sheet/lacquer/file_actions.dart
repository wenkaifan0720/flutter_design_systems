import 'package:lacquer_ui/lacquer_ui.dart';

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
      LacquerButton(
        onPressed: () async {
          final choice = await showLacquerActionSheet<bool>(
            context: context,
            title: Text('File actions'),
            actions: const [
              LacquerSheetAction(label: Text('Pin'), value: true),
              LacquerSheetAction(label: Text('Unpin'), value: false),
            ],
          );
          if (mounted && choice != null) setState(() => pinned = choice);
        },
        child: const Text('File actions'),
      ),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}
