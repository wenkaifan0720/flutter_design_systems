import 'package:streamline_ui/streamline_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => StreamlineButton.primary(
    onPressed: () => showStreamlineDialog<void>(
      context: context,
      builder: (dialogContext) => StreamlineDialog(
        title: const Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          StreamlineButton.primary(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
      ),
    ),
    child: const Text('View draft details'),
  );
}
