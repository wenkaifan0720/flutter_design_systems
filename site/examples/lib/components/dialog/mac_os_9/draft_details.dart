import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});
  @override
  Widget build(BuildContext context) => MacOs9Button(
    child: const Text('View draft details'),
    onPressed: () => showMacOs9Dialog<void>(
      context: context,
      builder: (dialogContext) => MacOs9Dialog(
        title: const Text('Draft details'),
        actions: [
          MacOs9Button(
            isDefault: true,
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
        child: const Text('Only visible to you until you publish'),
      ),
    ),
  );
}
