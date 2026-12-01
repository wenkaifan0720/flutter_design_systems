/// Text measurements, Appliance's own line glyphs and the theme's glyph set
/// at a part's size.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../lists.dart' show ApplianceChevronPainter;
import '../theme.dart';

/// A lens drawn with the stroke the look's glyphs use.
class ApplianceLensPainter extends CustomPainter {
  /// A lens in [color].
  ApplianceLensPainter(this.color);

  /// Its colour.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawCircle(Offset(s * 0.44, s * 0.44), s * 0.3, paint)
      ..drawLine(Offset(s * 0.66, s * 0.66), Offset(s * 0.88, s * 0.88), paint);
  }

  @override
  bool shouldRepaint(ApplianceLensPainter old) => old.color != color;
}

/// A cross drawn with the stroke the look's glyphs use.
class ApplianceCrossPainter extends CustomPainter {
  /// A cross in [color].
  ApplianceCrossPainter(this.color);

  /// Its colour.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(Offset(s * 0.25, s * 0.25), Offset(s * 0.75, s * 0.75), paint)
      ..drawLine(Offset(s * 0.75, s * 0.25), Offset(s * 0.25, s * 0.75), paint);
  }

  @override
  bool shouldRepaint(ApplianceCrossPainter old) => old.color != color;
}

/// The legend at the end of a field that opens a list (a select's key, a
/// combobox's well): a small chevron up over one down.
class ApplianceUpDownPainter extends CustomPainter {
  /// The legend in [color].
  ApplianceUpDownPainter(this.color);

  /// The legend's box.
  static const Size size = Size(10, 16);

  /// Its colour.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawPath(
        Path()
          ..moveTo(1, h * 0.38)
          ..lineTo(w / 2, h * 0.12)
          ..lineTo(w - 1, h * 0.38),
        paint,
      )
      ..drawPath(
        Path()
          ..moveTo(1, h * 0.62)
          ..lineTo(w / 2, h * 0.88)
          ..lineTo(w - 1, h * 0.62),
        paint,
      );
  }

  @override
  bool shouldRepaint(ApplianceUpDownPainter old) => old.color != color;
}

/// An eye, open or struck through.
class _EyePainter extends CustomPainter {
  _EyePainter(this.color, {required this.struck});

  final Color color;
  final bool struck;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final eye = Path()
      ..moveTo(s * 0.08, s * 0.5)
      ..quadraticBezierTo(s * 0.5, s * 0.08, s * 0.92, s * 0.5)
      ..quadraticBezierTo(s * 0.5, s * 0.92, s * 0.08, s * 0.5)
      ..close();
    canvas
      ..drawPath(eye, paint)
      ..drawCircle(Offset(s * 0.5, s * 0.5), s * 0.14, paint);
    if (struck) {
      canvas.drawLine(
        Offset(s * 0.18, s * 0.82),
        Offset(s * 0.82, s * 0.18),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_EyePainter old) =>
      old.color != color || old.struck != struck;
}

/// [glyph] from the theme's set ([ApplianceThemeData.glyphs]) at [size], in
/// [color] (the ambient icon colour when null): what a part draws for a
/// close, a chevron, search.
Widget applianceGlyph(
  BuildContext context,
  RawGlyph glyph, {
  required double size,
  Color? color,
}) => IconTheme.merge(
  data: IconThemeData(size: size, color: color),
  child: ApplianceTheme.of(context).glyphs.build(context, glyph),
);

/// The size of a single unwrapped label at the current text scale.
Size applianceLabelSize(BuildContext context, String value, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: value, style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final size = painter.size;
  painter.dispose();
  return size;
}

// Appliance's own glyphs, each a WidgetBuilder for its RawGlyphs: a painted
// one fills a square of the IconTheme's size in its colour; the rest are
// Lucide's, as an Icon draws them.
Widget _painted(BuildContext context, CustomPainter Function(Color) painter) {
  final icons = IconTheme.of(context);
  return SizedBox.square(
    dimension: icons.size ?? 24,
    child: CustomPaint(
      painter: painter(icons.color ?? const Color(0xFF000000)),
    ),
  );
}

/// Appliance's painted cross: a field's clear, a chip's remove, a
/// popover's dismiss.
Widget applianceCrossGlyph(BuildContext context) =>
    _painted(context, ApplianceCrossPainter.new);

/// A lens: search.
Widget applianceLensGlyph(BuildContext context) =>
    _painted(context, ApplianceLensPainter.new);

/// An up-and-down mark: a select's legend, a sortable column; as high as
/// the icon size and ten sixteenths as wide.
Widget applianceUpDownGlyph(BuildContext context) {
  final icons = IconTheme.of(context);
  final size = icons.size ?? 24;
  return SizedBox(
    width: size * 10 / 16,
    height: size,
    child: CustomPaint(
      painter: ApplianceUpDownPainter(icons.color ?? const Color(0xFF000000)),
    ),
  );
}

/// A chevron to the end side (mirrored right to left by its glyph set).
Widget applianceChevronGlyph(BuildContext context) =>
    _painted(context, ApplianceChevronPainter.new);

/// A chevron to the start side.
Widget applianceChevronStartGlyph(BuildContext context) =>
    Transform.flip(flipX: true, child: applianceChevronGlyph(context));

/// Show a password: an eye.
Widget applianceEyeGlyph(BuildContext context) =>
    _painted(context, (color) => _EyePainter(color, struck: false));

/// Hide a password: the eye struck through.
Widget applianceStruckEyeGlyph(BuildContext context) =>
    _painted(context, (color) => _EyePainter(color, struck: true));

/// Back: Lucide's arrow.
Widget applianceBackGlyph(BuildContext context) =>
    const Icon(LucideIcons.arrowLeft);

/// A menu.
Widget applianceMenuGlyph(BuildContext context) => const Icon(LucideIcons.menu);

/// More.
Widget applianceMoreGlyph(BuildContext context) =>
    const Icon(LucideIcons.ellipsis);

/// Open a group, a menu key's mark: the chevron turned down.
Widget applianceExpandGlyph(BuildContext context) =>
    RotatedBox(quarterTurns: 1, child: applianceChevronGlyph(context));

/// Close a group, a step up: the chevron turned up.
Widget applianceCollapseGlyph(BuildContext context) =>
    RotatedBox(quarterTurns: 3, child: applianceChevronGlyph(context));

/// A close key's cross: Lucide's.
Widget applianceCloseGlyph(BuildContext context) => const Icon(LucideIcons.x);

/// A tick.
Widget applianceCheckGlyph(BuildContext context) =>
    const Icon(LucideIcons.check);

/// A dash: neither, remove.
Widget applianceMinusGlyph(BuildContext context) =>
    const Icon(LucideIcons.minus);

/// A calendar.
Widget applianceCalendarGlyph(BuildContext context) =>
    const Icon(LucideIcons.calendar);

/// A clock.
Widget applianceClockGlyph(BuildContext context) =>
    const Icon(LucideIcons.clock);

/// Sorted up.
Widget applianceSortUpGlyph(BuildContext context) =>
    const Icon(LucideIcons.arrowUp);

/// Sorted down.
Widget applianceSortDownGlyph(BuildContext context) =>
    const Icon(LucideIcons.arrowDown);

/// A grip.
Widget applianceGripGlyph(BuildContext context) =>
    const Icon(LucideIcons.gripVertical);

/// Add.
Widget appliancePlusGlyph(BuildContext context) => const Icon(LucideIcons.plus);

/// Upload.
Widget applianceUploadGlyph(BuildContext context) =>
    const Icon(LucideIcons.upload);

/// Busy.
Widget applianceBusyGlyph(BuildContext context) =>
    const Icon(LucideIcons.loader);

/// Information.
Widget applianceInfoGlyph(BuildContext context) => const Icon(LucideIcons.info);

/// Done.
Widget applianceSuccessGlyph(BuildContext context) =>
    const Icon(LucideIcons.circleCheck);

/// A warning.
Widget applianceWarningGlyph(BuildContext context) =>
    const Icon(LucideIcons.triangleAlert);

/// An error.
Widget applianceErrorGlyph(BuildContext context) =>
    const Icon(LucideIcons.circleAlert);
