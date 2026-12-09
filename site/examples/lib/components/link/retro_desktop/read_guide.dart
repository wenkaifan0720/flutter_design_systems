import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: RetroDesktopLink(
      Text('Reading guide'),
      onPressed: () => Navigator.of(context).push<void>(
        RetroDesktopPageRoute<void>(
          builder: (context) => Padding(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Borrow a book for up to three weeks.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  RetroDesktopLink(
                    Text('Back to library'),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
