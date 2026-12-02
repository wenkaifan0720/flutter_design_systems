import 'package:minimal_ui/minimal_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => MinimalButton(
    child: Text('View draft details'),
    onPressed: () => showMinimalDialog<bool>(
      context,
      builder: (_) => const MinimalDialog(
        title: Text('Draft details'),
        message: Text('Only visible to you until you publish'),
        confirmLabel: Text('Done'),
      ),
    ),
  );
}
