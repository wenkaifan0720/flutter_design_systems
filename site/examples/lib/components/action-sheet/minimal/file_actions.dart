import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalButton(
        child: Text('File actions'),
        onPressed: () => showMinimalActionSheet(
          context,
          title: Text('File actions'),
          actions: [
            MinimalActionSheetAction(
              Text('Pin'),
              onPressed: () => setState(() => pinned = true),
            ),
            MinimalActionSheetAction(
              Text('Unpin'),
              onPressed: () => setState(() => pinned = false),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}
