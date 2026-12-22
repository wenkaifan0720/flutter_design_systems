import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ChooseInk extends StatefulWidget {
  const ChooseInk({super.key});

  @override
  State<ChooseInk> createState() => _ChooseInkState();
}

class _ChooseInkState extends State<ChooseInk> {
  Color color = const Color(0xff32628c);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              const Text('Ink'),
              GlassColorWell(
                value: color,
                title: 'Ink',
                onChanged: (next) => setState(() => color = next),
              ),
            ],
          ),
          GlassColorPicker(
            value: color,
            onChanged: (next) => setState(() => color = next),
          ),
        ],
      ),
    ),
  );
}
