// The docs site's color picker example for Sketch (docs/color-picker/sketch/), as it is shown there.
import 'package:sketch_ui/sketch_ui.dart';

class ChooseInk extends StatefulWidget {
  const ChooseInk({super.key});
  @override
  State<ChooseInk> createState() => _ChooseInkState();
}

class _ChooseInkState extends State<ChooseInk> {
  Color ink = const Color(0xff32628c);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: SingleChildScrollView(
      // The picker prints the chosen colour's hex under its plane.
      child: SketchColorPicker(
        value: ink,
        onChanged: (next) => setState(() => ink = next),
      ),
    ),
  );
}
