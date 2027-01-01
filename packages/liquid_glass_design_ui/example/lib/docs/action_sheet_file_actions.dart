import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class FileActions extends StatefulWidget {
  const FileActions({super.key});

  @override
  State<FileActions> createState() => _FileActionsState();
}

class _FileActionsState extends State<FileActions> {
  bool open = false;
  bool pinned = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassConfirmationDialog(
        open: open,
        onOpenChanged: (next) => setState(() => open = next),
        title: 'File actions',
        actions: [
          GlassAlertAction(
            label: 'Pin',
            onPressed: () => setState(() => pinned = true),
          ),
          GlassAlertAction(
            label: 'Unpin',
            onPressed: () => setState(() => pinned = false),
          ),
        ],
        child: GlassButton(
          onPressed: () => setState(() => open = true),
          expanded: open,
          child: const Text('File actions'),
        ),
      ),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}
