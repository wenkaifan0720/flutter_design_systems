import 'package:appliance_ui/appliance_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => ApplianceButton.filled(
    child: Text('View draft details'),
    onPressed: () => showApplianceDialog<void>(
      context: context,
      builder: (dialogContext) => ApplianceDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          ApplianceButton.filled(
            child: Text('Done'),
            onPressed: () => Navigator.pop(dialogContext),
          ),
        ],
      ),
    ),
  );
}
