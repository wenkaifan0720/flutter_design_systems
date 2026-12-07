// The names keycap_ui 4.1.0 says in plain words: the case's ground is the background, ink is a text colour, a
// cap's face its decoration, a well's floor and rim its background and border, a lit row a highlighted one.
// plain_names.dart calls them as before `dart fix --apply`, plain_names.dart.expect as after.
// ignore_for_file: avoid_print, unused_local_variable
import 'package:keycap_ui/keycap_parts.dart';

void colors(KeycapColors c) {
  final made = c.copyWith(
    ground: const Color(0xFFCDD2DA),
    ink: const Color(0xFF1B1F26),
    inkMuted: const Color(0xFF3C434C),
    inkDisabled: const Color(0xFF7F8794),
    accentInk: const Color(0xFF1F3F96),
    dangerInk: const Color(0xFF84231A),
    inkOutside: const Color(0xFF6E7683),
  );
  print([
    c.ground,
    c.ink,
    c.inkMuted,
    c.inkDisabled,
    c.accentInk,
    c.dangerInk,
    c.inkOutside,
  ]);
  final teal = KeycapColors.from(
    brightness: Brightness.light,
    ground: const Color(0xFFCDD2DA),
  );
  final theme = KeycapThemeData.from(
    brightness: Brightness.dark,
    ground: const Color(0xFF1C1F24),
  );
}

void parts(KeycapThemeData theme, RawStyleOf style) {
  final KeycapFace face = keycapKeyFace(theme, KeycapKind.alpha, const {});
  const walls = (back: 2.0, front: 6.0, side: 3.0);
  final cap = KeycapCap(face: face, walls: walls);
  final animated = AnimatedKeycapCap(face: face, walls: walls);
  print([cap.face, animated.face]);
  final well = KeycapWell(
    floor: theme.colors.well,
    rim: theme.colors.focus,
    rimWidth: 2,
    rimStyle: style,
  );
  print([well.floor, well.rim, well.rimWidth, well.rimStyle]);
  final row = KeycapMenuRow(
    label: const Text('Markdown'),
    height: 40,
    lit: true,
  );
  print(row.lit);
  print(keycapFaceSize(style, const Size.square(24)));
  print(keycapWordsOf(const Text('Save')));
  final text = keycapWords(const Text('Save'));
  print(KeycapTone.success.inkIn(theme.colors));
  print(keycapStateSide(style, ground: theme.colors.ground));
  KeycapRadioFace? builder;
  const item = KeycapSelectItem(value: 'md', label: Text('Markdown'));
  const place = KeycapDestination(icon: SizedBox(), label: Text('Notes'));
  print([item.words, place.words]);
}
