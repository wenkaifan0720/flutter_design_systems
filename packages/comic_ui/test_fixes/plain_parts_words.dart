// The names comic_ui 4.1.0 says in plain words, in the parts library: text for words, padding for room, a highlight
// for a lit row. plain_parts_words.dart calls them as before `dart fix --apply`, plain_parts_words.dart.expect as after.
// ignore_for_file: avoid_print, unused_local_variable
import 'package:comic_ui/comic_parts.dart';

void calls(
  BuildContext context,
  ComicThemeData theme,
  RawStyleOf look,
  ComicBalloon balloon,
  ComicTrack track,
  ComicRowLit row,
  ComicRowLights lights,
  ComicRowFrame frame,
) {
  final style = comicWordsStyle(const TextStyle(), look);
  final text = comicWordsOf(const Text('Pow'));
  final padding = comicBalloonFormRoom(ComicBalloonForm.oval);
  final listStart = comicFieldListWords(theme);
  final start = comicFieldWordsAt(theme);
  const keyline = comicFieldWords;
  const scale = comicScaleWordsMost;
  final height = comicWordsRoom(context, const TextStyle(), 2.5);
  final colors = comicOwnWords(theme.colors);
  const labelPadding = ComicSegments.air;
  const limited = ComicButtonRoom(child: SizedBox());
  final newLights = ComicRowLights();
  final newRow = ComicRowLit(
    lights: lights,
    lit: true,
    child: const SizedBox(),
  );
  print([row.lights, row.lit]);
  const newBalloon = ComicBalloon(Text('Pow'), room: false);
  print(balloon.room);
  final newTrack = ComicTrack(
    shape: const RoundedRectangleBorder(),
    side: BorderSide.none,
    fill: theme.colors.card,
    cells: const [],
    lit: 0,
  );
  print(track.lit);
  final newFrame = ComicRowFrame(
    shape: const RoundedRectangleBorder(),
    lights: lights,
    child: const SizedBox(),
  );
  print([frame.lights, ComicRowFrame.lightsOf(context)]);
}
