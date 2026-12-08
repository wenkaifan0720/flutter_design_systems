// The names comic_ui 4.1.0 says in plain words: a border is a side and its width borderWidth, where text starts is
// textStart. plain_words.dart calls them as before `dart fix --apply`, plain_words.dart.expect as after.
// ignore_for_file: avoid_print, unused_local_variable
import 'package:comic_ui/comic_parts.dart';

void calls(
  ComicThemeData theme,
  ComicStyleOf look,
  ComicTrack track,
  ComicTrough trough,
  ComicCaption caption,
  ComicMenu<String> menu,
  ComicChoiceBox box,
  ComicBeside beside,
) {
  final colors = theme.colors.copyWith(
    currentUserTint: const Color(0xFFFFC6DE),
  );
  print(colors.currentUserTint);
  final width = theme.rim(2);
  final side = comicRim(theme, look, colors.outline);
  final filled = comicFilledRim(theme, look, colors.outline);
  final disabled = comicDisabledRowSide(theme, look, ink: colors.divider);
  final newTrack = ComicTrack(
    shape: const RoundedRectangleBorder(),
    rim: side,
    fill: colors.card,
    cells: const [],
  );
  final newTrough = ComicTrough(
    shape: const RoundedRectangleBorder(),
    rim: side,
    fill: colors.card,
    child: const SizedBox(),
  );
  print([track.rim, trough.rim]);
  const newCaption = ComicCaption(Text('Meanwhile'), wordsAt: 12);
  print(caption.wordsAt);
  final newMenu = ComicMenu<String>(items: const [], wordsAt: 12);
  print(menu.wordsAt);
  final newBox = ComicChoiceBox(wordsAt: 12, child: const Text('Mild'));
  print(box.wordsAt);
  final newBeside = ComicBeside(
    object: const SizedBox(),
    minWords: 120,
    child: const Text('Text beside'),
  );
  print(beside.minWords);
  const delegate = comicWidgetsWordsDelegate;
  const delegate2 = comicWidgetsLocalizationsDelegate;
}
