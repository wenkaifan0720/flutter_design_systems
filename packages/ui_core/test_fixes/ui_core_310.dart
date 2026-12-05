// The renames ui_core 3.1.0 makes, each used once; dart fix makes them (ui_core_310.dart.expect).
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

Size touch(RawTapTargets targets) => targets.floorFor(RawInput.touch);

Size here(RawTapTargets targets) => targets.floorOn();

Rect visible(RenderBox box) => RenderTapTargetPadding.faceRectOf(box);

Rect? laidOut(RenderTapTargetPadding box) => box.faceRect;

const place = RawSelectOpenPlace.unlitChosen;

const blue = RawAccentFill(fill: Color(0xFF2563EB), ink: Color(0xFFFFFFFF));

Color label(RawAccentFill accent) => accent.ink;

RawAccentFill gold() => RawPalette.accentFill(
  const Color(0xFFC9A227),
  brightness: Brightness.light,
  lightInk: const Color(0xFFFFFFFF),
  darkInk: const Color(0xFF111111),
  ratio: 3,
);
