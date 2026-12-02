import 'package:terminal_ui/terminal_ui.dart';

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
      TermButton(
        label: Text('File actions'),
        onPressed: () async {
          final choice = await showTermActionSheet<bool>(
            context: context,
            title: Text('File actions'),
            actions: const [
              TermSheetAction(label: Text('Pin'), value: true),
              TermSheetAction(label: Text('Unpin'), value: false),
            ],
          );
          if (mounted && choice != null) setState(() => pinned = choice);
        },
      ),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}
