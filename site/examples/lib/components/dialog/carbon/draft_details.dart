import 'package:carbon_ui/carbon_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => CarbonButton.primary(
    onPressed: () => showCarbonDialog<void>(
      context: context,
      builder: (dialogContext) => CarbonDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          CarbonButton.primary(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
      ),
    ),
    child: const Text('View draft details'),
  );
}
