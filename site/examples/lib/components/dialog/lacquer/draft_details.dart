import 'package:flutter/widgets.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => LacquerButton.primary(
    onPressed: () => showLacquerDialog<void>(
      context: context,
      builder: (dialogContext) => LacquerDialog(
        title: 'Draft details',
        content: const Text('Only visible to you until you publish'),
        actions: [
          LacquerButton.primary(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
      ),
    ),
    child: const Text('View draft details'),
  );
}
