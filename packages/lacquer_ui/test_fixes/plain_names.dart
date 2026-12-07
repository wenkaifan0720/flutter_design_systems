// The names lacquer_ui 4.1.0 says in plain words: the ground is the background, ink a text colour, a control's face
// its indicator, a wash an overlay, a lit row a highlighted one. plain_names.dart calls them as before
// `dart fix --apply`, plain_names.dart.expect as after.
// ignore_for_file: avoid_print, unused_local_variable
import 'package:lacquer_ui/lacquer_parts.dart';

void colors(LacquerColors c) {
  final made = c.copyWith(
    ground: const Color(0xFF0E0B09),
    ink: const Color(0xFFF2E8D8),
    inkMuted: const Color(0xFFB8A990),
    inkDisabled: const Color(0xFF6D655A),
    inkOutside: const Color(0xFF6D655A),
  );
  print([c.ground, c.ink, c.inkMuted, c.inkDisabled, c.inkOutside, c.wash]);
  final night = LacquerColors.from(
    brightness: Brightness.dark,
    ground: const Color(0xFF0E0B09),
  );
  final theme = LacquerThemeData.from(
    brightness: Brightness.dark,
    ground: const Color(0xFF0E0B09),
  );
}

void parts(
  LacquerThemeData theme,
  Canvas canvas,
  Rect rect,
  TextEditingController controller,
  FocusNode node,
) {
  const states = <WidgetState>{};
  const check = LacquerCheckFace(states: states, value: true);
  const radio = LacquerRadioFace(states: states, chosen: true);
  const toggle = LacquerSwitchFace(states: states, value: false);
  final entry = LacquerEntryText(
    controller: controller,
    focusNode: node,
    words: const TextStyle(),
  );
  print(entry.words);
  const row = LacquerMenuRow(label: Text('Rename'), lit: true);
  print(row.lit);
  print([lacquerMonogramFace(theme.colors), lacquerMonogramInk(theme.colors)]);
  final text = lacquerWords(const Text('Save'), style: const TextStyle());
  print(lacquerWordsOf(const Text('Save')));
  lacquerPaintCheck(canvas, rect, theme.colors.ink, 1, night: true);
  const v = LacquerStateValues(hover: 0, press: 0, focus: 0, select: 1);
  final plate = lacquerSelectionPlate(
    theme,
    v,
    off: false,
    shape: const RoundedRectangleBorder(),
    rim: false,
  );
  final plaque = lacquerPlaque(
    theme,
    v,
    shape: const RoundedRectangleBorder(),
    ink: theme.colors.ink,
  );
  lacquerPaintWash(canvas, rect, LacquerWashShape.band, theme.colors.wash, 1);
  LacquerGroupRadioFace? builder;
}
