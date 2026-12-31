// What a button or a field opens goes as it came: with a movement if it came with
// one, and without standing still first.
import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core_test/closing.dart';

void main() => testClosing(
  app: (home) => ComicApp(home: home),
  parts: {
    'a dialog': () => Builder(
      builder: (context) => ComicButton(
        onPressed: () => showComicDialog<void>(
          context,
          builder: (context) => ComicDialog(title: const Text('Draft details')),
        ),
        child: const Text('Details'),
      ),
    ),
    'a sheet': () => Builder(
      builder: (context) => ComicButton(
        onPressed: () => showComicBottomSheet<void>(
          context,
          builder: (context) =>
              const ComicBottomSheet(child: Text('Delivered on Friday')),
        ),
        child: const Text('Delivery'),
      ),
    ),
  },
);
