import 'package:civic_ui/civic_ui.dart';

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
    spacing: 16,
    children: [
      CivicButton.secondary(
        expand: false,
        onPressed: () async {
          final pin = await showCivicActionSheet<bool>(
            context: context,
            title: Text('File actions'),
            actions: [
              CivicActionSheetAction(
                value: !pinned,
                label: pinned ? 'Unpin' : 'Pin',
              ),
            ],
          );
          if (mounted && pin != null) setState(() => pinned = pin);
        },
        child: const Text('File actions'),
      ),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}
