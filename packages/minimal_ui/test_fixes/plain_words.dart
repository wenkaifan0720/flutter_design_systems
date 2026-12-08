// The names minimal_ui 4.1.0 says in plain words: ink is a text colour, ground a background, a face a box, a
// wash an overlay, the tap floor the tap target height. plain_words.dart calls them as before `dart fix --apply`,
// plain_words.dart.expect as after.
// ignore_for_file: avoid_print, unused_local_variable
import 'package:minimal_ui/minimal_parts.dart';

void theme(MinimalThemeData theme, MinimalColors light, MinimalColors dark) {
  final colors = theme.colors.copyWith(
    primaryInk: const Color(0xFF3E63DD),
    successInk: const Color(0xFF1E7A4C),
    warningInk: const Color(0xFFA15F00),
    destructiveInk: const Color(0xFFC62828),
  );
  print([
    colors.primaryInk,
    colors.successInk,
    colors.warningInk,
    colors.destructiveInk,
  ]);
  print([
    theme.primaryInk,
    theme.successInk,
    theme.warningInk,
    theme.destructiveInk,
  ]);
  final thicker = theme.copyWith(rim: 2);
  final fresh = MinimalThemeData(colors: light, rim: 1.5);
  print(thicker.rim);
  final text = theme.text.reinked(light, dark);
}

void pages(BuildContext context, MinimalPage<void> page, MinimalNavItem item) {
  const media = MinimalGround.media;
  final scope = MinimalGroundScope(
    ground: MinimalGround.media,
    child: const SizedBox(),
  );
  final feed = MinimalPage<void>(
    ground: MinimalGround.media,
    child: const SizedBox(),
  );
  final tab = MinimalNavItem.iconOnly(
    const SizedBox(),
    semanticLabel: 'Watch',
    ground: MinimalGround.media,
  );
  print([page.ground, item.ground, scope.ground, MinimalGround.of(context)]);
  print(MinimalCard.groundOf(context));
}

void press(
  BuildContext context,
  MinimalThemeData t,
  OutlinedBorder shape,
  Set<WidgetState> states,
  RawStyleOf so,
  MinimalButtonPaint paint,
) {
  final pressable = MinimalPressable(
    face: t.primary,
    ink: t.primaryForeground,
    onPressed: () {},
    child: const Text('Save'),
  );
  print([pressable.face, pressable.ink]);
  final feedback = MinimalPressFeedback(
    states: states,
    enabled: true,
    pressed: false,
    focused: false,
    face: t.primary,
    ink: t.primaryForeground,
    child: const SizedBox(),
  );
  print([feedback.face, feedback.ink]);
  final overlay = minimalPressInk(
    t,
    face: t.primary,
    faceInk: t.primaryForeground,
  );
  final layer = minimalStateLayer(
    t,
    shape,
    states,
    face: t.primary,
    faceInk: t.primaryForeground,
    ground: minimalGround(context),
  );
  final frame = minimalRingFrame(shape, wash: overlay, ground: t.background);
  final mark = minimalTodayMark(
    figure: const Text('6'),
    ink: t.foreground,
    today: true,
  );
  print([
    so.wash,
    so.pressWash,
    so.rim(t.border, t.rim),
    so.faceSize(Size.zero),
    so.faceBox(),
  ]);
  final button = paint.face(
    context,
    states,
    content: (so, ink) => const Text('Save'),
  );
}

void parts(
  BuildContext context,
  MinimalNavItem item,
  MinimalFace box,
  MinimalTapBand band,
) {
  final table = MinimalTableGround(
    // A class 5.0 removed, after an explicit `const` or `new`, is one dart fix
    // can't match (creation_with_non_type takes no data-driven fix): on 5.0 it
    // stays as written; `dart fix --apply` on 4.1.1 renames it.
    child: const MinimalTableGroundRow(header: true),
  );
  print(MinimalTableGround.of(context));
  const clip = MinimalRingRoom();
  final filled = MinimalGroundFill(
    fill: const Color(0xFFFFFFFF),
    child: const SizedBox(),
  );
  final animated = MinimalFace(
    ink: const Color(0xFF000000),
    builder: (context, ink) => const SizedBox(),
  );
  print(box.ink);
  final tabCell = MinimalTabFace(item: item, selected: true);
  final railCell = MinimalRailFace(item: item, selected: true, width: 80);
  final sidebarRow = MinimalSidebarFace(item: item, selected: true);
  final tapBand = MinimalTapBand(face: 32, across: 32, child: const SizedBox());
  print([band.face, band.across]);
  print([
    minimalTapFloor(context),
    minimalBandFloor(context),
    minimalFieldWordsStart(context, null),
  ]);
  final label = minimalWords(const Text('Inbox'));
  final padding = minimalLineAir(height: 40, rim: 1, line: 20);
  final delegate = minimalDirectionWords;
}
