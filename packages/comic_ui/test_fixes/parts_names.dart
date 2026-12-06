// The parts' names comic_ui 4.0.0 says in plain words: a route's screen colour is screenColor, the box a glyph sits
// in is ComicGlyphBox. parts_names.dart calls them as before `dart fix --apply`, parts_names.dart.expect as after.
// ignore_for_file: avoid_print, unused_local_variable
import 'package:comic_ui/comic_parts.dart';

void calls(ComicColors colors, ComicScreenedRoute<void> screened) {
  final dialog = ComicDialogRoute<void>(
    screenInk: colors.scrim,
    builder: (context) => const Text('Saved'),
  );
  final sheet = ComicBottomSheetRoute<void>(
    screenInk: colors.scrim,
    builder: (context) => const Text('Saved'),
  );
  print(screened.screenInk);
  const glyph = ComicGlyphSlot(Icon(ComicGlyphs.add));
}
