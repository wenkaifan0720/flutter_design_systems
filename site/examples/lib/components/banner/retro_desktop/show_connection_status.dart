import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ShowConnectionStatus extends StatefulWidget {
  const ShowConnectionStatus({super.key});
  @override
  State<ShowConnectionStatus> createState() => _ShowConnectionStatusState();
}

class _ShowConnectionStatusState extends State<ShowConnectionStatus> {
  bool offline = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (offline) ...[
            const RetroDesktopBanner(
              title: Text('Sync paused'),
              message: Text('Edits will sync when you reconnect.'),
            ),
            const SizedBox(height: 12),
          ],
          RetroDesktopButton(
            Text(offline ? 'Reconnect' : 'Go offline'),
            onPressed: () => setState(() => offline = !offline),
          ),
        ],
      ),
    ),
  );
}
