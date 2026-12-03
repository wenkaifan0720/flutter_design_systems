// The docs site's color picker example for Civic (docs/color-picker/civic/), as it is shown there.
import 'package:civic_ui/civic_ui.dart';

class ChooseInk extends StatefulWidget {
  const ChooseInk({super.key});
  @override
  State<ChooseInk> createState() => _ChooseInkState();
}

class _ChooseInkState extends State<ChooseInk> {
  final ink = RawColorController(const Color(0xFF1D70B8));
  @override
  void dispose() {
    ink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        CivicColorPicker(labelText: 'Ink', controller: ink),
        ValueListenableBuilder(
          valueListenable: ink,
          builder: (context, _, _) {
            final rgb = ink.color.toARGB32() & 0xFFFFFF;
            return Text(
              'Ink: #${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}',
            );
          },
        ),
      ],
    ),
  );
}
