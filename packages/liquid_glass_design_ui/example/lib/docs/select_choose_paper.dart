import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ChoosePaper extends StatefulWidget {
  const ChoosePaper({super.key});

  @override
  State<ChoosePaper> createState() => _ChoosePaperState();
}

class _ChoosePaperState extends State<ChoosePaper> {
  String paper = 'A4';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          // Room for the keyboard's ring round the picker.
          spacing: 16,
          children: [
            const Text('Paper size'),
            GlassMenuPicker<String>(
              semanticLabel: 'Paper size',
              value: paper,
              options: const ['A4', 'A5', 'Letter'],
              onChanged: (value) => setState(() => paper = value),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text('Print on $paper'),
      ],
    ),
  );
}
