// The plumbing names comic_ui 4.0.0 shares across its parts: a tile's tap is onTap, a full-width button expands, a
// destructive row is isDestructiveAction. plumbing_names.dart calls them as before `dart fix --apply`,
// plumbing_names.dart.expect as after.
// ignore_for_file: avoid_print, unused_local_variable
import 'package:comic_ui/comic_parts.dart';
import 'package:comic_ui/comic_ui.dart';

void calls(VoidCallback open, ComicListTile tile, ComicButton button) {
  final row = ComicListTile(title: const Text('Issue 12'), onPressed: open);
  print(tile.onPressed);
  final save = ComicButton.filled(
    onPressed: open,
    wide: true,
    child: const Text('Save'),
  );
  final plain = ComicButton(
    onPressed: open,
    wide: true,
    child: const Text('Back'),
  );
  final more = ComicButton.text(
    onPressed: open,
    wide: true,
    child: const Text('More'),
  );
  print(button.wide);
  final delete = ComicMenuRowBox(
    states: const {},
    label: 'Delete',
    danger: true,
  );
  print(delete.danger);
}
