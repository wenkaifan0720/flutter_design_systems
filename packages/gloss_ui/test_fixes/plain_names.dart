// The names gloss_ui 4.0.0 says in plain words: a face is a surface's decoration, ink is a text colour.
// plain_names.dart calls them as before `dart fix --apply`, plain_names.dart.expect as after.
// ignore_for_file: avoid_print, unused_local_variable, not_enough_positional_arguments, missing_required_argument
import 'package:flutter/widgets.dart';
import 'package:gloss_ui/gloss_parts.dart';

void calls(GlossColors colors, GlossThemeData theme, Canvas canvas, Rect rect) {
  final GlossFace pearl = GlossFace.pearl(colors);
  final surface = GlossSurface(face: pearl);
  print(surface.face);
  final moving = AnimatedGlossSurface(face: pearl);
  print(moving.face);
  final well = GlossEntryWell(
    face: glossEntryFace(theme, {}),
    child: const SizedBox(),
  );
  print(well.face);
  final lit = GlossGlazePointerSurface(
    face: glossPanelFace(colors),
    enabled: true,
  );
  print(lit.face);
  print(glossKeyFace);
  print(glossStyledFace);
  print(paintGlossFace);
  print(glossToneInk);
  print(glossBeadInk(colors));
  print([colors.ink, colors.inkSecondary, colors.inkDisabled, colors.jadeInk]);
  final copy = colors.copyWith(
    ink: colors.jade,
    inkSecondary: colors.jade,
    inkDisabled: colors.jade,
    jadeInk: colors.jade,
  );
}
