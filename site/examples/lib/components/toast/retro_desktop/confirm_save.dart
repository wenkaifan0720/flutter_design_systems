import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: RetroDesktopButton(
      Text('Save draft'),
      onPressed: () =>
          showRetroDesktopSnackBar(context, 'Revision ${++revision} saved'),
    ),
  );
}
