import 'package:frosted_ui/frosted_ui.dart';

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
      FrostedButton(
        onPressed: () async {
          final choice = await showFrostedActionSheet<bool>(
            context,
            builder: (_) => const FrostedActionSheet<bool>(
              title: Text('File actions'),
              actions: [
                FrostedActionSheetAction(Text('Pin'), value: true),
                FrostedActionSheetAction(Text('Unpin'), value: false),
              ],
            ),
          );
          if (mounted && choice != null) setState(() => pinned = choice);
        },
        child: Text('File actions'),
      ),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}
