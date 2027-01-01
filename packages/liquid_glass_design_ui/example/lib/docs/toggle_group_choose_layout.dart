import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ChooseLayout extends StatefulWidget {
  const ChooseLayout({super.key});

  @override
  State<ChooseLayout> createState() => _ChooseLayoutState();
}

class _ChooseLayoutState extends State<ChooseLayout> {
  String layout = 'List';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassToggleGroup<String>(
        semanticLabel: 'Layout',
        values: {layout},
        onChanged: (next) {
          // The one that was off takes over; the one that is on stays on.
          final pressed = next.difference({layout});
          if (pressed.isNotEmpty) setState(() => layout = pressed.single);
        },
        children: const {'List': Text('List'), 'Grid': Text('Grid')},
      ),
      const SizedBox(height: 12),
      Text('Layout: $layout'),
    ],
  );
}
