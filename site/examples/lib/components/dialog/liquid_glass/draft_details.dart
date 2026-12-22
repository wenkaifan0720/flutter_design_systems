import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => GlassButton(
    tint: GlassScope.accentOf(context),
    onPressed: () => showGlassAlert(
      context,
      title: 'Draft details',
      message: 'Only visible to you until you publish.',
      actions: [GlassAlertAction(label: 'Done', onPressed: () {})],
    ),
    child: const Text('View draft details'),
  );
}
