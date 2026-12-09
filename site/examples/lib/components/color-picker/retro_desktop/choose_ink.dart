import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ChooseInk extends StatefulWidget {
  const ChooseInk({super.key});
  @override
  State<ChooseInk> createState() => _ChooseInkState();
}

class _ChooseInkState extends State<ChooseInk> {
  final color = RawColorController(const Color(0xff32628c));
  @override
  void dispose() {
    color.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RetroDesktopColorPicker(controller: color),
            const SizedBox(height: 12),
            ListenableBuilder(
              listenable: color,
              builder: (context, _) => Text(
                "Colour: #${(color.color.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0').toUpperCase()}",
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
