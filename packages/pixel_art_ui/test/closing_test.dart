// What a button opens goes as it came: with a movement if it came with one, and
// without standing still first.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/closing.dart';

void main() => testClosing(
  app: (home) => PixelApp(home: home),
  parts: {
    'a dialog': () => Builder(
      builder: (context) => PixelButton(
        onPressed: () => showPixelDialog<void>(
          context: context,
          builder: (context) => const PixelDialog(
            title: Text('Draft details'),
            content: Text('Only visible to you until you publish'),
          ),
        ),
        child: const Text('Details'),
      ),
    ),
    'a command palette': () => Builder(
      builder: (context) => PixelButton(
        onPressed: () => showPixelCommandPalette(
          context,
          commands: [PixelCommand(label: 'Review note', onPressed: () {})],
        ),
        child: const Text('Commands'),
      ),
    ),
  },
);
