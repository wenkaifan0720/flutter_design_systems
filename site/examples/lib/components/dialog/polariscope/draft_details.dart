import 'package:polariscope_ui/polariscope_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => PolariscopeButton.primary(
    onPressed: () => showPolariscopeDialog<void>(
      context: context,
      builder: (dialogContext) => PolariscopeDialog(
        title: const Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          PolariscopeButton.primary(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
      ),
    ),
    child: const Text('View draft details'),
  );
}
