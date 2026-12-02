import 'package:material_expressive_ui/material_expressive_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => ExpressiveFilledButton(
    child: Text('View draft details'),
    onPressed: () => showExpressiveDialog<void>(
      context: context,
      builder: (_) => const ExpressiveDialog(
        title: Text('Draft details'),
        text: Text('Only visible to you until you publish'),
        actions: [ExpressiveDialogAction(Text('Done'))],
      ),
    ),
  );
}
