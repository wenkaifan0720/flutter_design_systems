// The names brutal_ui 4.1.0 says in plain words: ink is the foreground (or text) colour, a face is a surface's
// decoration or a typeface. plain_names_410.dart calls them as before `dart fix --apply`, plain_names_410.dart.expect as after.
// ignore_for_file: avoid_print, unused_local_variable, not_enough_positional_arguments, missing_required_argument
import 'package:brutal_ui/brutal_parts.dart';

void calls(
  BrutalColors a0,
  BrutalThemeData a1,
  BrutalTextTheme a2,
  BrutalSurface a3,
  AnimatedBrutalSurface a4,
  Widget a5,
) {
  print(a0.ink);
  print(a0.copyWith(ink: a0.foreground));
  print(BrutalColors(ink: a0.foreground));
  print(a0.inkMuted);
  print(a0.copyWith(inkMuted: a0.textMuted));
  print(BrutalColors(inkMuted: a0.textMuted));
  print(a1.ruleInk);
  print(a1.shadowInk);
  print(a1.focusInk);
  final m0 = a1.focusInkOn;
  final m = BrutalColors.wordsOn;
  final m1 = a2.inFace;
  print(a3.face);
  print(BrutalSurface(face: a3.decoration));
  print(a4.face);
  print(AnimatedBrutalSurface(face: a4.decoration));
  print(brutalToSides(a5, 1, keepsRoom: true));
  final f2 = brutalWordsOf;
  print(brutalWidgetsWords);
  print(brutalWidgetsLocalizationsDelegate);
  // After `const` or `new`, a removed class is one dart fix can't rename
  // on 5.0 (the analyzer resolves no constructor): run dart fix on 4.1.1.
  print(
    const BrutalFace(
      fill: Color(0xFFFFFFFF),
      border: Color(0xFF000000),
      foreground: Color(0xFF000000),
    ),
  );
  BrutalFace? t3;
}
