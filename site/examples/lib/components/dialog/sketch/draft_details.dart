import 'package:flutter/widgets.dart';
import 'package:sketch_ui/sketch_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => SketchButton.primary(
    onPressed: () => showSketchDialog<void>(
      context: context,
      builder: (dialogContext) => SketchDialog(
        title: 'Draft details',
        content: const Text('Only visible to you until you publish'),
        actions: [
          SketchButton.primary(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
      ),
    ),
    child: const Text('View draft details'),
  );
}
