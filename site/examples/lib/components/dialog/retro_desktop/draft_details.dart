import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: RetroDesktopButton(
      Text('View draft details'),
      onPressed: () => showRetroDesktopDialog(
        context,
        builder: (_) => const RetroDesktopDialog(
          title: Text('Draft details'),
          message: Text('Only visible to you until you publish'),
          actions: [
            RetroDesktopDialogAction(Text('Done'), isDefaultAction: true),
          ],
        ),
      ),
    ),
  );
}
