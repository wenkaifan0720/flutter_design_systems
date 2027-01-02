import 'package:windows_95_ui/windows_95_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});
  @override
  Widget build(BuildContext context) => Win95Button(
    child: const Text('View draft details'),
    onPressed: () => showWin95Dialog<void>(
      context: context,
      builder: (dialogContext) => Win95Dialog(
        title: const Text('Draft details'),
        actions: [
          Win95Button(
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
