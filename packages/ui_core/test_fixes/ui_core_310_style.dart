// The renames ui_core 3.1.0 makes to RawStyle's colour slots; dart fix makes them (ui_core_310_style.dart.expect).
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

const blue = WidgetStatePropertyAll<Color?>(Color(0xFF2563EB));

const style = RawStyle(fill: blue, foreground: blue, edge: blue, overlay: blue);

final made = RawStyle.from(
  fill: const Color(0xFF2563EB),
  foreground: const Color(0xFFFFFFFF),
  edge: const Color(0xFF1E40AF),
  disabledFill: const Color(0x1F000000),
  disabledForeground: const Color(0x61000000),
);

RawStyle changed(RawStyle style) =>
    style.copyWith(fill: blue, foreground: blue, edge: blue, overlay: blue);

List<Object?> read(RawStyle style) => [
  style.fill,
  style.foreground,
  style.edge,
  style.overlay,
];

List<Object?> readAt(RawStyleOf look) => [
  look.fill,
  look.foreground,
  look.edge,
  look.overlay,
];
