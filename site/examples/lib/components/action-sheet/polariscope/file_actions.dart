import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeButton(
        onPressed: () => showPolariscopeActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            PolariscopeSheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            PolariscopeSheetAction(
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
