import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
      MacOs9Button(
        onPressed: () => showMacOs9ActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            MacOs9SheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            MacOs9SheetAction(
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
