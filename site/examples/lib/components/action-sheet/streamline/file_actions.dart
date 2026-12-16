import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineButton(
        onPressed: () => showStreamlineActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            StreamlineSheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            StreamlineSheetAction(
              'Unpin',
              onPressed: () => setState(() => pinned = false),
            ),
          ],
        ),
        child: const Text('File actions'),
      ),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}
