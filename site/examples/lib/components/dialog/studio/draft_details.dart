import 'package:studio_ui/studio_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => StudioButton.lit(
    Text('View draft details'),
    onPressed: () => showStudioDialog<void>(
      context: context,
      builder: (dialogContext) => StudioDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          StudioButton.lit(
            Text('Done'),
            onPressed: () => Navigator.pop(dialogContext),
          ),
        ],
      ),
    ),
  );
}
