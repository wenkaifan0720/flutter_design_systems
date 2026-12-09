import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class StartList extends StatefulWidget {
  const StartList({super.key});
  @override
  State<StartList> createState() => _StartListState();
}

class _StartListState extends State<StartList> {
  bool added = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: added
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('A Field Guide'),
                  const SizedBox(height: 12),
                  RetroDesktopButton(
                    Text('Remove book'),
                    onPressed: () => setState(() => added = false),
                  ),
                ],
              )
            : RetroDesktopEmptyState(
                title: Text('No books yet'),
                message: Text('Books you save will appear here.'),
                action: RetroDesktopButton(
                  Text('Add book'),
                  onPressed: () => setState(() => added = true),
                ),
              ),
      ),
    ),
  );
}
