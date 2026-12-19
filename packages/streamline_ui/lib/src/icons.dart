import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// A Streamline icon: one stroked outline on a 24 by 24 grid.
///
/// {@category Icons}
@immutable
class StreamlineIconData {
  /// An icon drawn by [path], SVG path data on a 24 by 24 grid, stroked.
  const StreamlineIconData(this.path, {this.directional = false});

  /// SVG path data on a 24 by 24 grid.
  final String path;

  /// Whether it points along the reading direction and so mirrors right to
  /// left.
  final bool directional;

  @override
  bool operator ==(Object other) =>
      other is StreamlineIconData &&
      other.path == path &&
      other.directional == directional;

  @override
  int get hashCode => Object.hash(path, directional);
}

/// Streamline's icons: even strokes with round ends and soft corners, no fills
/// but dots, like lines engraved in chrome or printed on enamel.
///
/// {@category Icons}
abstract final class StreamlineIcons {
  /// The sun: day.
  static const sun = StreamlineIconData(
    'M12 2v2m0 16v2M2 12h2m16 0h2M5 5l1.4 1.4M17.6 17.6 19 19M5 19l1.4-1.4M17.6 6.4 19 5M17 12a5 5 0 1 1-10 0 5 5 0 1 1 10 0',
  );

  /// The moon: night.
  static const moon = StreamlineIconData(
    'M20.7 14a9 9 0 0 1-11-11A9.3 9.3 0 1 0 20.7 14Z',
  );

  /// A check.
  static const check = StreamlineIconData('m4 12 5 5L20 6');

  /// Plus.
  static const plus = StreamlineIconData('M5 12h14M12 5v14');

  /// Minus.
  static const minus = StreamlineIconData('M5 12h14');

  /// A cross.
  static const close = StreamlineIconData('M6 6l12 12M6 18 18 6');

  /// A chevron to the end.
  static const chevronEnd = StreamlineIconData(
    'm9 5 7 7-7 7',
    directional: true,
  );

  /// A chevron to the start.
  static const chevronStart = StreamlineIconData(
    'm15 5-7 7 7 7',
    directional: true,
  );

  /// A chevron down.
  static const chevronDown = StreamlineIconData('m6 9 6 6 6-6');

  /// A chevron up.
  static const chevronUp = StreamlineIconData('m6 15 6-6 6 6');

  /// An arrow back.
  static const back = StreamlineIconData(
    'M20 12H4m6-6-6 6 6 6',
    directional: true,
  );

  /// An arrow forward.
  static const forward = StreamlineIconData(
    'M4 12h16m-6-6 6 6-6 6',
    directional: true,
  );

  /// An arrow up.
  static const arrowUp = StreamlineIconData('M12 19V5m-6 6 6-6 6 6');

  /// An arrow down.
  static const arrowDown = StreamlineIconData('M12 5v14m-6-6 6 6 6-6');

  /// A clock.
  static const clock = StreamlineIconData(
    'M21 12a9 9 0 1 1-18 0 9 9 0 1 1 18 0M12 7v5l3 2',
  );

  /// Repeat.
  static const repeat = StreamlineIconData(
    'M4 11V9a3 3 0 0 1 3-3h13m-3-3 3 3-3 3M20 13v2a3 3 0 0 1-3 3H4m3-3-3 3 3 3',
  );

  /// A calendar.
  static const calendar = StreamlineIconData(
    'M3 6q0-2 2-2h14q2 0 2 2v13q0 2-2 2H5q-2 0-2-2ZM7 2v4m10-4v4M3 9h18',
  );

  /// Information.
  static const info = StreamlineIconData(
    'M21 12a9 9 0 1 1-18 0 9 9 0 1 1 18 0M12 11v5m0-9v.6',
  );

  /// Success.
  static const success = StreamlineIconData(
    'M21 12a9 9 0 1 1-18 0 9 9 0 1 1 18 0M8 12l3 3 5-6',
  );

  /// A warning.
  static const warning = StreamlineIconData(
    'M10.4 4a1.85 1.85 0 0 1 3.2 0l8 14a1.9 1.9 0 0 1-1.6 2.7H4A1.9 1.9 0 0 1 2.4 18ZM12 9v4m0 3v.3',
  );

  /// An error.
  static const error = StreamlineIconData(
    'M21 12a9 9 0 1 1-18 0 9 9 0 1 1 18 0M12 8v5m0 3v.3',
  );

  /// Search.
  static const search = StreamlineIconData(
    'M17 10.5a6.5 6.5 0 1 1-13 0 6.5 6.5 0 1 1 13 0M15 15l6 6',
  );

  /// More actions.
  static const more = StreamlineIconData(
    'M5 11a1 1 0 1 0 .001 0M12 11a1 1 0 1 0 .001 0M19 11a1 1 0 1 0 .001 0',
  );

  /// A menu.
  static const menu = StreamlineIconData('M4 6h16M4 12h16M4 18h16');

  /// A bookmark.
  static const bookmark = StreamlineIconData(
    'M6 5q0-2 2-2h8q2 0 2 2v16l-6-4-6 4Z',
  );

  /// A book.
  static const book = StreamlineIconData(
    'M12 6C9 4 5 4 2 5v14q5-2 10 1 5-3 10-1V5q-5-2-10 1v14',
  );

  /// A bin.
  static const trash = StreamlineIconData(
    'M3 6h18M9 6V3h6v3M6 6l1 15h10l1-15M10 10v7m4-7v7',
  );

  /// Settings.
  static const settings = StreamlineIconData(
    'M3 7h3m5 0h10M3 17h10m5 0h3M11 7a2.5 2.5 0 1 1-5 0 2.5 2.5 0 1 1 5 0M18 17a2.5 2.5 0 1 1-5 0 2.5 2.5 0 1 1 5 0',
  );

  /// A list.
  static const list = StreamlineIconData(
    'M3 6h.5M8 6h13M3 12h.5M8 12h13M3 18h.5M8 18h13',
  );

  /// Home.
  static const home = StreamlineIconData('m3 11 9-8 9 8v9H3ZM10 20v-6h4v6');

  /// Work.
  static const work = StreamlineIconData(
    'M3 6h18v14H3ZM9 6V3h6v3M3 11q9 4 18 0M12 12v3',
  );

  /// Edit.
  static const edit = StreamlineIconData('m15 5 4 4M4 16l13-13 4 4-13 13-5 1Z');

  /// A grid.
  static const grid = StreamlineIconData(
    'M3 3h7v7H3Zm11 0h7v7h-7ZM3 14h7v7H3Zm11 0h7v7h-7Z',
  );

  /// A bell.
  static const bell = StreamlineIconData(
    'M4 17h16q-2-2-2-7a6 6 0 0 0-12 0q0 5-2 7M10 20q2 3 4 0',
  );

  /// A star.
  static const star = StreamlineIconData(
    'm12 2 3 6.5 7 .8-5.1 5 1.4 7.1L12 18l-6.3 3.4 1.4-7.1-5.1-5 7-.8Z',
  );

  /// Send.
  static const send = StreamlineIconData('m21 3-7 18-3-8-8-3ZM11 13 21 3');

  /// A chart.
  static const chart = StreamlineIconData('M4 4v16h16M8 15l4-5 3 2 5-7');

  /// A filter.
  static const filter = StreamlineIconData('M3 5h18M6 12h12m-9 7h6');

  /// A person.
  static const user = StreamlineIconData(
    'M16 8a4 4 0 1 1-8 0 4 4 0 1 1 8 0M4 21q0-6 8-6t8 6',
  );

  /// A timer.
  static const timer = StreamlineIconData(
    'M10 2h4M12 14V9M20 14a8 8 0 1 1-16 0 8 8 0 1 1 16 0',
  );

  /// Play.
  static const play = StreamlineIconData('M7 4v16l13-8Z');

  /// Stop.
  static const stop = StreamlineIconData('M6 6h12v12H6Z');

  /// Copy.
  static const copy = StreamlineIconData('M8 8h12v12H8ZM4 16V4h12');

  /// An archive.
  static const archive = StreamlineIconData('M3 4h18v4H3ZM5 8v12h14V8M10 12h4');

  /// Reveal (an open eye).
  static const reveal = StreamlineIconData(
    'M2 12q4-7 10-7t10 7q-4 7-10 7T2 12ZM15 12a3 3 0 1 1-6 0 3 3 0 1 1 6 0',
  );

  /// Conceal (an eye struck through).
  static const conceal = StreamlineIconData(
    'M3 3l18 18M10.6 5.1Q11.3 5 12 5q6 0 10 7-1.2 2.1-2.8 3.6M6.6 6.6Q4 8.3 2 12q4 7 10 7 2.6 0 4.8-1.4M9.9 9.9a3 3 0 0 0 4.2 4.2',
  );

  /// A drag handle.
  static const dragHandle = StreamlineIconData(
    'M9 5a1 1 0 1 0 .001 0M15 5a1 1 0 1 0 .001 0M9 11a1 1 0 1 0 .001 0M15 11a1 1 0 1 0 .001 0M9 17a1 1 0 1 0 .001 0M15 17a1 1 0 1 0 .001 0',
  );

  /// Upload.
  static const upload = StreamlineIconData(
    'M12 15V4m-5 5 5-5 5 5M4 15v4q0 1 1 1h14q1 0 1-1v-4',
  );

  /// Save: a disk.
  static const save = StreamlineIconData(
    'M5 3h11l3 3v14a1 1 0 0 1-1 1H6a1 1 0 0 1-1-1ZM8 3v5h7V3M8 21v-7h8v7',
  );

  /// Log out: through a door.
  static const logOut = StreamlineIconData(
    'M10 4H5a1 1 0 0 0-1 1v14a1 1 0 0 0 1 1h5M15 8l4 4-4 4M19 12H9',
    directional: true,
  );

  /// A comment: a speech bubble.
  static const comment = StreamlineIconData('M4 5h16v11H9l-5 4Z');

  /// Refresh: a turning arrow.
  static const refresh = StreamlineIconData(
    'M20 12a8 8 0 1 1-2.34-5.66M20 3v4h-4',
  );

  /// Offline: a cloud struck through.
  static const offline = StreamlineIconData(
    'M3 3l18 18M17.5 18H7a4 4 0 0 1-.6-8A6 6 0 0 1 9 6.3M13 6a6 6 0 0 1 4.6 4.4A4 4 0 0 1 20.8 16',
  );

  /// A hash: a number or a tag.
  static const hash = StreamlineIconData(
    'M5 9h15M4 15h15M10 3 8 21M16 3l-2 18',
  );

  /// A folder.
  static const folder = StreamlineIconData(
    'M3 6a1 1 0 0 1 1-1h5l2 2h9a1 1 0 0 1 1 1v10a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1Z',
  );

  /// A file.
  static const file = StreamlineIconData('M6 3h8l5 5v13H6ZM14 3v5h5');

  /// A picture: a frame round a sun over hills. For a file that is an image,
  /// where [file] would say only "a file".
  static const image = StreamlineIconData(
    'M4 5h16v14H4ZM4 16l5-5 5 5 2-2 4 4M17 9a1.5 1.5 0 1 1-3 0 1.5 1.5 0 1 1 3 0',
  );

  /// A document: [file] with lines of text on it.
  static const document = StreamlineIconData(
    'M6 3h8l5 5v13H6ZM14 3v5h5M9 13h6M9 17h6',
  );

  /// The command key.
  static const command = StreamlineIconData(
    'M15 6v12a3 3 0 1 0 3-3H6a3 3 0 1 0 3 3V6a3 3 0 1 0-3 3h12a3 3 0 1 0-3-3',
  );

  /// Busy: an open ring.
  static const busy = StreamlineIconData('M21 12a9 9 0 1 1-9-9');

  /// Sortable.
  static const sortable = StreamlineIconData('M8 9l4-4 4 4M8 15l4 4 4-4');

  /// Clear: a cross in a ring.
  static const clear = StreamlineIconData(
    'M21 12a9 9 0 1 1-18 0 9 9 0 1 1 18 0M9 9l6 6M15 9l-6 6',
  );
}

/// ui_core's glyph roles drawn as Streamline icons.
final RawGlyphs streamlineGlyphs = RawGlyphs({
  for (final MapEntry(:key, :value) in const {
    RawGlyph.back: StreamlineIcons.back,
    RawGlyph.forward: StreamlineIcons.forward,
    RawGlyph.close: StreamlineIcons.close,
    RawGlyph.menu: StreamlineIcons.menu,
    RawGlyph.more: StreamlineIcons.more,
    RawGlyph.expand: StreamlineIcons.chevronDown,
    RawGlyph.collapse: StreamlineIcons.chevronUp,
    RawGlyph.dropdown: StreamlineIcons.chevronDown,
    RawGlyph.chevronStart: StreamlineIcons.chevronStart,
    RawGlyph.chevronEnd: StreamlineIcons.chevronEnd,
    RawGlyph.check: StreamlineIcons.check,
    RawGlyph.indeterminate: StreamlineIcons.minus,
    RawGlyph.search: StreamlineIcons.search,
    RawGlyph.clear: StreamlineIcons.clear,
    RawGlyph.calendar: StreamlineIcons.calendar,
    RawGlyph.clock: StreamlineIcons.clock,
    RawGlyph.reveal: StreamlineIcons.reveal,
    RawGlyph.conceal: StreamlineIcons.conceal,
    RawGlyph.sortAscending: StreamlineIcons.arrowUp,
    RawGlyph.sortDescending: StreamlineIcons.arrowDown,
    RawGlyph.sortable: StreamlineIcons.sortable,
    RawGlyph.dragHandle: StreamlineIcons.dragHandle,
    RawGlyph.add: StreamlineIcons.plus,
    RawGlyph.remove: StreamlineIcons.minus,
    RawGlyph.upload: StreamlineIcons.upload,
    RawGlyph.busy: StreamlineIcons.busy,
    RawGlyph.info: StreamlineIcons.info,
    RawGlyph.success: StreamlineIcons.success,
    RawGlyph.warning: StreamlineIcons.warning,
    RawGlyph.error: StreamlineIcons.error,
  }.entries)
    // The set mirrors a directional role itself.
    key: (context) => StreamlineIcon(StreamlineIconData(value.path)),
});

/// Draws a [StreamlineIconData] in the [IconTheme]'s size and colour.
///
/// {@category Icons}
class StreamlineIcon extends StatelessWidget {
  /// Draws [icon]; [semanticLabel] null leaves it out of the semantics tree.
  const StreamlineIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
    this.applyTextScaling,
  });

  /// The icon.
  final StreamlineIconData icon;

  /// Its size; the [IconTheme]'s when null.
  final double? size;

  /// Its colour; the [IconTheme]'s when null.
  final Color? color;

  /// What a screen reader hears.
  final String? semanticLabel;

  /// Whether it grows with the reader's text size; the [IconTheme]'s when
  /// null (in a [StreamlineApp], it does).
  final bool? applyTextScaling;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final base = size ?? theme.size ?? 20;
    final s = (applyTextScaling ?? theme.applyTextScaling ?? false)
        ? MediaQuery.textScalerOf(context).scale(base)
        : base;
    final c = color ?? theme.color ?? const Color(0xFF888888);
    final mirror =
        icon.directional &&
        Directionality.maybeOf(context) == TextDirection.rtl;
    Widget glyph = CustomPaint(
      size: Size.square(s),
      painter: _IconPainter(_parse(icon.path), c),
    );
    if (mirror) {
      glyph = Transform.flip(flipX: true, child: glyph);
    }
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel == null,
      child: SizedBox.square(dimension: s, child: glyph),
    );
  }
}

final Map<String, Path> _paths = <String, Path>{};

Path _parse(String d) => _paths[d] ??= svgPath(d);

class _IconPainter extends CustomPainter {
  _IconPainter(this.path, this.color);

  final Path path;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 24;
    // An even, round-capped stroke on the 24 grid, a little heavier when
    // drawn small so it keeps its weight.
    final stroke = 1.9 * math.max(1.0, 20 / size.width).clamp(1.0, 1.3);
    canvas
      ..save()
      ..scale(k)
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = stroke
          ..color = color,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.path != path || old.color != color;
}

/// Parses SVG path data (all commands but none of the shorthands' errors).
@visibleForTesting
Path svgPath(String d) {
  final path = Path();
  final tokens = RegExp(
    r'[MmLlHhVvCcSsQqTtAaZz]|-?(?:\d+\.?\d*|\.\d+)(?:e-?\d+)?',
  ).allMatches(d).map((m) => m.group(0)!).toList();
  var i = 0;
  var cmd = 'M';
  var x = 0.0, y = 0.0, sx = 0.0, sy = 0.0;
  var cx = 0.0, cy = 0.0; // the last control point
  var last = '';
  bool isCmd(String t) => RegExp(r'^[A-Za-z]$').hasMatch(t);
  double n() => double.parse(tokens[i++]);
  // Arc flags may be written together ("a1 1 0 1 0 .001 0").
  double flag() {
    final t = tokens[i];
    if (t.length > 1 &&
        (t.startsWith('0') || t.startsWith('1')) &&
        !t.contains('.')) {
      tokens[i] = t.substring(1);
      return double.parse(t[0]);
    }
    i++;
    return double.parse(t);
  }

  while (i < tokens.length) {
    if (isCmd(tokens[i])) cmd = tokens[i++];
    final rel = cmd == cmd.toLowerCase();
    final ox = rel ? x : 0.0;
    final oy = rel ? y : 0.0;
    switch (cmd.toUpperCase()) {
      case 'M':
        x = ox + n();
        y = oy + n();
        path.moveTo(x, y);
        sx = x;
        sy = y;
        cmd = rel ? 'l' : 'L';
        last = 'M';
        continue;
      case 'L':
        x = ox + n();
        y = oy + n();
        path.lineTo(x, y);
      case 'H':
        x = ox + n();
        path.lineTo(x, y);
      case 'V':
        y = oy + n();
        path.lineTo(x, y);
      case 'C':
        final x1 = ox + n(), y1 = oy + n(), x2 = ox + n(), y2 = oy + n();
        x = ox + n();
        y = oy + n();
        path.cubicTo(x1, y1, x2, y2, x, y);
        cx = x2;
        cy = y2;
      case 'S':
        final x1 = last == 'C' || last == 'S' ? 2 * x - cx : x;
        final y1 = last == 'C' || last == 'S' ? 2 * y - cy : y;
        final x2 = ox + n(), y2 = oy + n();
        x = ox + n();
        y = oy + n();
        path.cubicTo(x1, y1, x2, y2, x, y);
        cx = x2;
        cy = y2;
      case 'Q':
        final x1 = ox + n(), y1 = oy + n();
        x = ox + n();
        y = oy + n();
        path.quadraticBezierTo(x1, y1, x, y);
        cx = x1;
        cy = y1;
      case 'T':
        final x1 = last == 'Q' || last == 'T' ? 2 * x - cx : x;
        final y1 = last == 'Q' || last == 'T' ? 2 * y - cy : y;
        x = ox + n();
        y = oy + n();
        path.quadraticBezierTo(x1, y1, x, y);
        cx = x1;
        cy = y1;
      case 'A':
        final rx = n(), ry = n(), rot = n();
        final large = flag() != 0, sweep = flag() != 0;
        x = ox + n();
        y = oy + n();
        path.arcToPoint(
          Offset(x, y),
          radius: Radius.elliptical(rx, ry),
          rotation: rot,
          largeArc: large,
          clockwise: sweep,
        );
      case 'Z':
        path.close();
        x = sx;
        y = sy;
        // A close takes no numbers: one after it would never be consumed.
        if (i < tokens.length && !isCmd(tokens[i])) {
          throw FormatException('A number after a close', d);
        }
      default:
        throw FormatException('Not a path command: $cmd', d);
    }
    last = cmd.toUpperCase();
  }
  return path;
}
