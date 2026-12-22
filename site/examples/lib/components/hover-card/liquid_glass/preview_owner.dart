import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class PreviewOwner extends StatefulWidget {
  const PreviewOwner({super.key});

  @override
  State<PreviewOwner> createState() => _PreviewOwnerState();
}

class _PreviewOwnerState extends State<PreviewOwner> {
  bool showProfile = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassHoverCard(
        semanticLabel: 'Mara Chen',
        content: (_) => const Padding(
          padding: EdgeInsets.all(16),
          child: Text('Design lead in Toronto.'),
        ),
        onPressed: () => setState(() => showProfile = !showProfile),
        child: const Text('Mara Chen'),
      ),
      const SizedBox(height: 12),
      if (showProfile) const Text('Mara Chen · Design lead in Toronto.'),
    ],
  );
}
