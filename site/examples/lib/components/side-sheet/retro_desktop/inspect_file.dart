import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: RetroDesktopButton(
      Text('File details'),
      onPressed: () => showRetroDesktopSheet<void>(
        context,
        title: 'File details',
        builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
      ),
    ),
  );
}
