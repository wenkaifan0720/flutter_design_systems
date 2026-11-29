import 'package:flutter/widgets.dart';
import 'package:sketch_ui/sketch_ui.dart';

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
      SketchButton(onPressed: () async {
          final choice = await showSketchActionSheet<bool>(
            context: context,
            title: 'File actions',
            actions: const [
              SketchSheetAction(label: 'Pin', value: true),
              SketchSheetAction(label: 'Unpin', value: false),
            ],
          );
          if (mounted && choice != null) setState(() => pinned = choice);
        }, child: const Text('File actions'),),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}
