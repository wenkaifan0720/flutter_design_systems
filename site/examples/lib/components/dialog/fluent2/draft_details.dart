import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => Fluent2Button(
    appearance: Fluent2ButtonAppearance.primary,
    onPressed: () => showFluent2Dialog<void>(
      context,
      builder: (dialogContext) => Fluent2Dialog(
        title: Text('Draft details'),
        message: Text('Only visible to you until you publish'),
        actions: [
          Fluent2Button(
            appearance: Fluent2ButtonAppearance.primary,
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Done'),
          ),
        ],
      ),
    ),
    child: Text('View draft details'),
  );
}
