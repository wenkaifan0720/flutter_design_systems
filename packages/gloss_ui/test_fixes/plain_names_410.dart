// The names gloss_ui 4.1.0 says in plain words: a rim is a border, words are text, a lit row is highlighted.
// plain_names_410.dart calls them as before `dart fix --apply`, plain_names_410.dart.expect as after.
// ignore_for_file: avoid_print, unused_local_variable, not_enough_positional_arguments, missing_required_argument
import 'package:gloss_ui/gloss_parts.dart';

void calls(GlossButton a0, GlossColors a1) {
  print(GlossMetrics.rimRoom);
  print(GlossMetrics.frameRim);
  final f0 = glossSocketRim;
  print(a0.isWordsOnly);
  print(glossRowPlate(a1, lit: true, pressed: false));
  print(glossRowGlaze(a1, lit: 1));
}
