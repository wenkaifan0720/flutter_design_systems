// The names comic_ui 4.0.0 says in plain words: a face, ink, ground or wash in a name is its box, colour, background or
// tint. plain_names.dart calls them as before `dart fix --apply`, plain_names.dart.expect as after.
// ignore_for_file: avoid_print, unused_local_variable, not_enough_positional_arguments, missing_required_argument
import 'package:comic_ui/comic_ui.dart';

void calls(
  ComicColors colors,
  ComicTypeface typeface,
  Animation<double> animation,
  ComicHighlight highlight,
) {
  const member = ComicFace(initials: 'AB');
  final group = ComicAvatarGroup([member]);
  print(group.faces);
  final tip = ComicTooltipFace(message: 'Save');
  final ComicSceneInks scene = colors.scene;
  print(colors.unlit);
  print(colors.artGround(1));
  final copy = colors.copyWith(unlit: colors.paper);
  final panel = ComicPanel(ground: ComicPanelFill.dots);
  print(panel.ground);
  final band = ComicArtBand(ground: 2);
  final lines = ComicActionLines(ground: colors.paper);
  final bar = ComicBar(value: 1, of: 2, ink: ComicBarFill.dots);
  print(bar.ink);
  final scrim = ComicScreenScrim(animation: animation, ink: colors.scrim);
  final press = ComicPressable(wash: false, washColor: colors.text);
  print(press.wash);
  print(highlight.washColor);
  const print_ = ComicPrint(focusInk: Color(0xFF000000));
  print(print_.focusInk);
  print(typeface.faces);
}
