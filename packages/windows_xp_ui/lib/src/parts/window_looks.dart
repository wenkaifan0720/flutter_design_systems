import 'dart:math' as math;
import 'dart:ui';

import '../grid/sign.dart';
import '../grid/surface.dart';
import '../theme/colors.dart';
import 'near.dart';

const Color _white = Color(0xFFFFFFFF);

/// An area whose corners, or with [onTop] only the two upper ones, have a look of
/// their own where a pixel is one dot of the screen.
class WinXpCut extends WinXpLayer {
  /// An area in the colours of [shade] with the corners [corner].
  const WinXpCut(
    super.shade, {
    super.inset,
    required super.radius,
    required this.corner,
    this.onTop = false,
  });

  /// How much of each pixel is covered, row by row from the corner.
  final List<List<double>> corner;

  /// Whether only the two upper corners are cut.
  final bool onTop;

  @override
  double get reach => math.max(super.reach, corner.length.toDouble());

  @override
  double cover(double x, double y, int w, int h, int steps) {
    if (x < 0 || y < 0 || x > w || y > h) return 0;
    if (steps > 1) {
      return onTop && y > radius ? 1 : super.cover(x, y, w, h, steps);
    }
    final row = (onTop ? y : math.min(y, h - y)).floor();
    final at = math.min(x, w - x).floor();
    return row < corner.length && at < corner[row].length ? corner[row][at] : 1;
  }

  @override
  bool operator ==(Object other) =>
      super == other &&
      other is WinXpCut &&
      other.corner == corner &&
      other.onTop == onTop;

  @override
  int get hashCode => Object.hash(super.hashCode, corner, onTop);
}

/// The upper corners of a window.
const List<List<double>> winXpTitleCorner = [
  [0, 0, 0, 0, 0],
  [0, 0, 0],
  [0, 0],
  [0],
  [0],
];

const List<List<double>> _headCorner = [
  [0, 0],
  [0],
];

const List<List<double>> _ringCorner = [
  [0, .39, .9],
  [.39],
  [.9],
];

const List<List<double>> _faceCorner = [
  [.14],
];

/// The title bar of a window, round at its upper corners.
WinXpSurface winXpTitleLook(WinXpColors c, {required bool isActive}) =>
    WinXpSurface([
      WinXpCut(
        isActive
            ? WinXpShade.grid(
                columns: const [0, 1, 4, 6, 14, -36, -8, -6, -3, -1],
                rows: const [0, 1, 2, 3, 4, 5, 7, -5, -3, -2],
                colors: winXpNearAll(c.title, 0x0055E5, _title),
              )
            : WinXpShade.grid(
                columns: const [0, 1, 4, 6, 14, -24, -7, -5, -4, -2, -1],
                rows: const [0, 1, 3, 5, -4, -1],
                colors: winXpNearAll(c.inactiveTitle, 0x7A96DF, _titleBehind),
              ),
        radius: 7,
        corner: winXpTitleCorner,
        onTop: true,
      ),
    ]);

/// The shadow of the words in the title bar of the window in front.
Color winXpTitleShadow(WinXpColors c) => winXpNear(c.title, 0x0055E5, 0x0F1089);

/// The edge of a window below its title bar, round its [face]: four pixels, or
/// three for a dialog.
WinXpSurface winXpFrameLook(
  WinXpColors c, {
  required bool isActive,
  required bool isDialog,
  required Color face,
}) {
  final edge = isDialog ? 3 : 4;
  final parts = isActive ? _frame : _frameBehind;
  const across = 11;
  return WinXpSurface([
    WinXpLayer(
      WinXpShade.grid(
        columns: const [0, 1, 2, 3, 4, 5, -5, -4, -3, -2, -1],
        rows: isDialog
            ? const [0, -4, -3, -2, -1]
            : const [0, -5, -4, -3, -2, -1],
        colors: winXpNearAll(
          isActive ? c.title : c.inactiveTitle,
          isActive ? 0x0055E5 : 0x7A96DF,
          [
            // Down the sides, then the rows at the foot. A dialog has one pixel
            // less of each.
            if (isDialog) ...[
              ...parts.sublist(1, 5),
              ...parts.sublist(4, 6),
              parts[7],
              ...parts.sublist(7, 11),
            ] else
              ...parts.sublist(0, across),
            if (isDialog) ...[
              ...parts.sublist(1, 5),
              ...parts.sublist(4, 6),
              parts[7],
              ...parts.sublist(7, 11),
            ] else
              ...parts.sublist(0, across),
            ...parts.sublist(across, across * 2),
            if (!isDialog) ...parts.sublist(across * 2, across * 3),
            ...parts.sublist(across * 3),
          ],
        ),
      ),
    ),
    WinXpLayer(
      WinXpShade.plain(face),
      inset: (start: edge, top: 0, end: edge, bottom: edge),
    ),
  ]);
}

const List<int> _frame = [
  0x0019CF,
  0x0831D9,
  0x166AEE,
  0x0855DD,
  0x0855DD,
  0x0855DD,
  0x0048F1,
  0x0048F1,
  0x003DDC,
  0x001DA0,
  0x00138C, //
  0x0019CF,
  0x0831D9,
  0x1252E5,
  0x166AEE,
  0x0855DD,
  0x074FEA,
  0x0048F1,
  0x003DDC,
  0x002DBE,
  0x001DA0,
  0x00138C,
  0x0019CF,
  0x0831D9,
  0x0D47DA,
  0x1054DF,
  0x0A49D9,
  0x0441D8,
  0x003DDC,
  0x0037D0,
  0x002CBC,
  0x001EA3,
  0x00138C,
  0x0016AE,
  0x001EA0,
  0x001EA0,
  0x001EA1,
  0x001EA0,
  0x001EA0,
  0x001EA0,
  0x001EA3,
  0x001EA1,
  0x001B9B,
  0x00138C,
  0x001499,
  0x00138C,
  0x00138C,
  0x00138C,
  0x00138C,
  0x00138C,
  0x00138C,
  0x00138C,
  0x00138C,
  0x00138C,
  0x00138C,
];

const List<int> _frameBehind = [
  0x5B68CD,
  0x7480DC,
  0x758CDD,
  0x758CDC,
  0x758CDC,
  0x758CDC,
  0x7586DC,
  0x7586DC,
  0x7587DD,
  0x6D74CD,
  0x4F53BC, //
  0x5B68CD,
  0x7480DC,
  0x7589DE,
  0x758CDD,
  0x758CDC,
  0x7586DC,
  0x7586DC,
  0x7587DD,
  0x7382D9,
  0x6D74CD,
  0x4F53BC,
  0x5B68CD,
  0x7480DC,
  0x7589DE,
  0x758CDD,
  0x7587DD,
  0x7587DD,
  0x7587DD,
  0x7587DD,
  0x7382D9,
  0x6D74CD,
  0x4F53BC,
  0x5B68CD,
  0x6D74CD,
  0x6D74CD,
  0x6D74CD,
  0x6D74CD,
  0x6D74CD,
  0x6D74CD,
  0x6D74CD,
  0x6D74CD,
  0x6D74CD,
  0x4F53BC,
  0x5B68CD,
  0x4F53BC,
  0x4F53BC,
  0x4F53BC,
  0x4F53BC,
  0x4F53BC,
  0x4F53BC,
  0x4F53BC,
  0x4F53BC,
  0x4F53BC,
  0x4F53BC,
];

/// What a button in a title bar does, which its sign says.
enum WinXpTitleSign {
  /// A bar at the foot.
  minimize,

  /// A window.
  maximize,

  /// Two windows, one over the other.
  restore,

  /// A question mark.
  help,

  /// A cross, on a red button.
  close,
}

/// A button in a title bar, 21 by 21 pixels, with its sign.
WinXpSurface winXpTitleBoxLook(
  WinXpColors c, {
  required WinXpTitleSign sign,
  required bool isActive,
  bool hovered = false,
  bool pressed = false,
  bool disabled = false,
}) {
  final isClose = sign == WinXpTitleSign.close;
  Color state(Color color) => pressed
      ? Color.lerp(color, const Color(0xFF000000), .16)!
      : hovered
      ? Color.lerp(color, _white, .2)!
      : color;
  final own = isClose ? 0xE35F3B : 0x4172F4;
  final color = isClose ? c.closeButton : c.titleButton;
  List<Color> face(List<int> parts) => [
    for (final part in winXpNearAll(color, own, parts)) state(part),
  ];
  final WinXpShade shade;
  if (disabled && isActive) {
    shade = WinXpShade.grid(
      columns: const [0, 1, 4, -3, -1],
      rows: const [0, 2, -3, -1],
      colors: face(_boxOff),
    );
  } else if (isActive) {
    shade = isClose
        ? WinXpShade.grid(
            columns: const [0, 1, 2, -9, -5, -3, -2, -1],
            rows: const [0, 1, 2, 7, -3, -1],
            colors: face(_closeBox),
          )
        : WinXpShade.grid(
            columns: const [0, 1, 2, 9, -4, -2, -1],
            rows: const [0, 1, 2, 4, -3, -1],
            colors: face(_box),
          );
  } else {
    shade = WinXpShade.grid(
      columns: isClose ? const [0, 1, -4, -1] : const [0, 1, -3, -1],
      rows: const [0, 1, -3, -1],
      colors: face(isClose ? _closeBoxBehind : _boxBehind),
    );
  }
  final ink = WinXpShade.plain(
    disabled ? _white.withValues(alpha: .42) : _white,
  );
  WinXpLayer part(int x, int y, int w, int h, {int line = 0}) => WinXpLayer(
    ink,
    inset: (start: x, top: y, end: 21 - x - w, bottom: 21 - y - h),
    line: line,
  );
  return WinXpSurface([
    WinXpCut(
      WinXpShade.plain(
        disabled || !isActive ? _white.withValues(alpha: .52) : _white,
      ),
      radius: 3.4,
      corner: _ringCorner,
    ),
    WinXpCut(
      shade,
      inset: const (start: 1, top: 1, end: 1, bottom: 1),
      radius: 2.6,
      corner: _faceCorner,
    ),
    ...switch (sign) {
      WinXpTitleSign.minimize => [part(5, 13, 7, 3)],
      WinXpTitleSign.maximize => [
        part(5, 5, 11, 3),
        part(5, 8, 1, 7),
        part(15, 8, 1, 7),
        part(5, 15, 11, 1),
      ],
      WinXpTitleSign.restore => [
        part(8, 5, 8, 2),
        part(8, 7, 1, 1),
        part(15, 7, 1, 5),
        part(13, 12, 3, 1),
        part(5, 8, 8, 2),
        part(5, 10, 1, 5),
        part(12, 10, 1, 5),
        part(5, 15, 8, 1),
      ],
      WinXpTitleSign.help => [_Question(ink), part(9, 15, 2, 2)],
      WinXpTitleSign.close => [
        WinXpSign(
          ink,
          inset: const (start: 5, top: 5, end: 5, bottom: 5),
          bitmap: _cross,
          corners: _crossCorners,
        ),
      ],
    },
  ]);
}

const List<String> _cross = [
  '+#.......#+',
  '###.....###',
  '.###...###.',
  '..###.###..',
  '...#####...',
  '....###....',
  '...#####...',
  '..###.###..',
  '.###...###.',
  '###.....###',
  '+#.......#+',
];

const List<(double, double)> _crossCorners = [
  (1.5, 0),
  (5.5, 4),
  (9.5, 0),
  (11, 1.5),
  (7, 5.5),
  (11, 9.5),
  (9.5, 11),
  (5.5, 7),
  (1.5, 11),
  (0, 9.5),
  (4, 5.5),
  (0, 1.5),
];

// The hook of a question mark: a line of 2 pixels along [_hook].
class _Question extends WinXpLayer {
  const _Question(super.shade);

  static const List<(double, double)> _hook = [
    (7, 7),
    (7.6, 5.9),
    (9, 5.1),
    (10.8, 4.9),
    (12.9, 5.5),
    (13.9, 7.2),
    (13.7, 8.7),
    (12.3, 10),
    (10.8, 11.2),
    (10, 12.6),
    (10, 13),
  ];

  @override
  double get reach => double.infinity;

  @override
  double cover(double x, double y, int w, int h, int steps) {
    var away = double.infinity;
    for (var i = 1; i < _hook.length; i++) {
      final (ax, ay) = _hook[i - 1];
      final dx = _hook[i].$1 - ax, dy = _hook[i].$2 - ay;
      final at = (((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy)).clamp(
        0.0,
        1.0,
      );
      final ex = x - ax - at * dx, ey = y - ay - at * dy;
      away = math.min(away, math.sqrt(ex * ex + ey * ey));
    }
    return (.5 - (away - 1) * steps).clamp(0.0, 1.0);
  }
}

/// The blue ground at the side of a window.
WinXpSurface winXpSidebarLook(WinXpColors c) => WinXpSurface([
  WinXpLayer(WinXpShade.rows({0: c.sidebar, -1: c.sidebarEnd})),
]);

// The ground of a sidebar in dark mode with [light] on it.
Color _lit(WinXpColors c, double light) =>
    Color.lerp(c.sidebar, c.onSidebarBox, light)!;

/// The head of a box on that ground, [width] pixels wide: white up to the
/// middle.
WinXpSurface winXpSideHeadLook(WinXpColors c, int width) {
  final end = c.isDark
      ? Color.lerp(c.sidebarBox, c.sidebar, .6)!
      : winXpNear(c.sidebarBox, 0xD6DFF7, 0xC6D3F7);
  final light = c.isDark ? _lit(c, .08) : _white;
  return WinXpSurface([
    WinXpCut(
      WinXpShade.columns({
        for (final (at, part) in const [(.45, 0.0), (.54, .12), (.87, .8)])
          (at * width).round(): Color.lerp(light, end, part)!,
        -1: end,
      }),
      radius: 3,
      corner: _headCorner,
      onTop: true,
    ),
  ]);
}

/// The colour of a link in such a box while the pointer is on it.
Color winXpLinkOver(WinXpColors c) =>
    winXpNear(c.onSidebarBox, 0x215DC6, 0x428EFF);

/// The body of such a box, with a light line round it.
WinXpSurface winXpSideBodyLook(WinXpColors c, {Color? surface}) =>
    WinXpSurface([
      WinXpLayer(WinXpShade.plain(c.isDark ? _lit(c, .1) : _white)),
      WinXpLayer(
        WinXpShade.plain(surface ?? c.sidebarBox),
        inset: const (start: 1, top: 0, end: 1, bottom: 1),
      ),
    ]);

/// The round button in the head of such a box, 26 by 25 pixels with its shadow.
/// Its arrows point up when the box is open.
WinXpSurface winXpSideArrowLook(
  WinXpColors c, {
  required bool isOpen,
  bool hovered = false,
  bool pressed = false,
}) {
  final shadow = WinXpShade.plain(
    winXpNear(c.sidebarEnd, 0x6375D6, 0x6478BE).withValues(alpha: .26),
  );
  final ring = WinXpShade.plain(
    winXpNear(c.sidebarEnd, 0x6375D6, 0x969EC6).withValues(alpha: .76),
  );
  final ink = WinXpShade.plain(
    hovered ? c.onSidebarBox : winXpNear(c.onSidebarBox, 0x215DC6, 0x003CA5),
  );
  return WinXpSurface([
    _Disc(shadow, x: 13.04, y: 13.5, radius: 8.51, edge: 3.36),
    _Disc(ring, x: 11.77, y: 11.16, radius: 8.35, edge: 1.44),
    _Disc(
      WinXpShade.plain(
        c.isDark
            ? _lit(c, pressed ? .1 : .22)
            : pressed
            ? winXpNear(c.sidebarBox, 0xD6DFF7, 0xE3E9F8)
            : _white,
      ),
      x: 11.82,
      y: 11.18,
      radius: 7.17,
      edge: 1.77,
    ),
    for (final top in isOpen ? const [7, 11] : const [6, 10])
      WinXpSign(
        ink,
        inset: (start: 8, top: top, end: 0, bottom: 0),
        bitmap: isOpen ? _chevron : [..._chevron.reversed],
        corners: isOpen
            ? _chevronCorners
            : [for (final (x, y) in _chevronCorners) (x, 4 - y)],
      ),
  ]);
}

const List<String> _chevron = ['...#...', '..###..', '.##.##.', '##...##'];

const List<(double, double)> _chevronCorners = [
  (3.5, 0),
  (7, 3.3),
  (6.1, 4.2),
  (3.5, 1.8),
  (.9, 4.2),
  (0, 3.3),
];

// A round area whose middle is at [x], [y]. Its rim fades over [edge] pixels.
class _Disc extends WinXpLayer {
  const _Disc(
    super.shade, {
    required this.x,
    required this.y,
    required super.radius,
    required this.edge,
  });

  final double x, y, edge;

  @override
  double get reach => double.infinity;

  @override
  double cover(double x, double y, int w, int h, int steps) {
    final dx = x - this.x, dy = y - this.y;
    return (.5 - (math.sqrt(dx * dx + dy * dy) - radius) / edge).clamp(
      0.0,
      1.0,
    );
  }

  @override
  bool operator ==(Object other) =>
      super == other &&
      other is _Disc &&
      other.x == x &&
      other.y == y &&
      other.edge == edge;

  @override
  int get hashCode => Object.hash(super.hashCode, x, y, edge);
}

/// The line below the title of a part of a page, which fades out.
WinXpSurface winXpRuleLook(WinXpColors c, Color ground) => WinXpSurface([
  WinXpLayer(WinXpShade.columns({0: c.rule, 299: ground})),
]);

/// The bar at the foot of the screen.
WinXpSurface winXpTaskbarLook(WinXpColors c, {Color? surface}) => WinXpSurface([
  WinXpLayer(
    WinXpShade.rows(
      winXpNearRows(surface ?? c.taskbar, 0x245DDB, const {
        0: 0x3168D5,
        1: 0x3888E9,
        2: 0x4993E6,
        3: 0x307BE5,
        4: 0x286ADD,
        5: 0x245DD7,
        7: 0x2257D5,
        10: 0x2157D7,
        15: 0x245DDB,
        -5: 0x2663E0,
        -4: 0x2561DE,
        -3: 0x235BD9,
        -2: 0x1E50C4,
        -1: 0x1941A5,
      }),
    ),
  ),
]);

/// The button at the start of that bar. Its end is a part of a circle.
WinXpSurface winXpStartLook(
  WinXpColors c, {
  bool hovered = false,
  bool pressed = false,
  Color? surface,
}) => WinXpSurface([
  _Start(WinXpShade.plain(winXpNear(c.taskbar, 0x245DDB, 0x286AE0)), beyond: 1),
  _Start(
    WinXpShade.grid(
      columns: const [0, 1, 3, 5, -20, -6, -1],
      rows: const [0, 1, 2, 6, 10, -6, -1],
      colors: [
        for (final part in winXpNearAll(
          surface ?? c.startButton,
          0x44A645,
          _startFace,
        ))
          pressed
              ? Color.lerp(part, const Color(0xFF000000), .22)!
              : hovered
              ? Color.lerp(part, _white, .1)!
              : part,
      ],
    ),
  ),
]);

class _Start extends WinXpLayer {
  const _Start(super.shade, {this.beyond = 0})
    : super(inset: const (start: 0, top: 0, end: 1, bottom: 0));

  final int beyond;

  @override
  double get reach => 24;

  // How far the end is from the last pixel of the middle row.
  static double _bow(double y, int h) {
    final half = h / 2, radius = half * 26.6 / 15, from = y - half;
    return radius - math.sqrt(math.max(radius * radius - from * from, 0));
  }

  // The colours follow the end.
  @override
  double shift(double x, double y, int w, int h) =>
      _bow(y, h) * ((x - w + 37) / 20).clamp(0.0, 1.0);

  @override
  double cover(double x, double y, int w, int h, int steps) =>
      x < 0 || y < 0 || y > h
      ? 0
      : (.5 - (x - (w + beyond - _bow(y, h))) * steps).clamp(0.0, 1.0);

  @override
  bool operator ==(Object other) =>
      super == other && other is _Start && other.beyond == beyond;

  @override
  int get hashCode => Object.hash(super.hashCode, beyond);
}

/// The button of a window on that bar, pressed in for the one in front.
WinXpSurface winXpTaskLook(
  WinXpColors c, {
  required bool isActive,
  bool hovered = false,
  bool pressed = false,
  Color? surface,
}) {
  final down = isActive || pressed;
  final shade = down
      ? WinXpShade.grid(
          columns: const [0, 1, 2, -5, -2, -1],
          rows: const [0, 1, 2, 6, -4, -3, -2, -1],
          colors: winXpNearAll(surface ?? c.taskbar, 0x245DDB, _taskDown),
        )
      : WinXpShade.grid(
          columns: const [0, 1, 2, 3, -6, -3, -2, -1],
          rows: const [0, 1, 2, 6, -3, -2, -1],
          colors: winXpNearAll(surface ?? c.taskbar, 0x245DDB, _task),
        );
  return WinXpSurface([
    WinXpLayer(
      hovered && !pressed
          ? WinXpShade.grid(
              columns: shade.columns,
              rows: shade.rows,
              colors: [
                for (final color in shade.colors)
                  Color.lerp(color, _white, .14)!,
              ],
            )
          : shade,
    ),
  ]);
}

/// The end of that bar, with the clock.
WinXpSurface winXpTrayLook(WinXpColors c) => WinXpSurface([
  WinXpLayer(
    WinXpShade.grid(
      columns: const [0, 1, 2, 3, 19],
      rows: const [0, 1, 2, 3, 6, -6, -3, -2, -1],
      colors: winXpNearAll(c.tray, 0x1290E8, _tray),
    ),
  ),
]);

// The colours that were measured, for the pixels named above.
const List<int> _title = [
  0x004FCD,
  0x004FCD,
  0x004FCD,
  0x0147CD,
  0x0052E7,
  0x005BEB,
  0x0048E7,
  0x0040D7,
  0x0040D7,
  0x0040D7, //
  0x0148C6,
  0x0148C6,
  0x014ED5,
  0x0A77FF,
  0x3B94FF,
  0x4097FF,
  0x2E8AFF,
  0x0367F8,
  0x000EA5,
  0x000EA5,
  0x0040C3,
  0x0040C3,
  0x0367F3,
  0x0B75FD,
  0x2A90FF,
  0x2B90FF,
  0x1880FF,
  0x0977FF,
  0x0042DB,
  0x0042DB,
  0x0042CF,
  0x0042CF,
  0x0163EA,
  0x0066EB,
  0x0574FF,
  0x016FFF,
  0x0059EB,
  0x005FEF,
  0x0048D7,
  0x0032E1,
  0x0043C9,
  0x0043C9,
  0x005CE0,
  0x005FE4,
  0x0369F2,
  0x0365F1,
  0x004DDC,
  0x004CDA,
  0x003ACD,
  0x000089,
  0x0036C5,
  0x0046D2,
  0x0054D8,
  0x005ADF,
  0x005EEB,
  0x005CE9,
  0x0036C6,
  0x003DCE,
  0x0037C4,
  0x001AAB,
  0x001CAB,
  0x0031C2,
  0x0050D9,
  0x0059E1,
  0x0053E1,
  0x004CDC,
  0x002AC2,
  0x0032C8,
  0x0021BD,
  0x00127E,
  0x001EDA,
  0x0040EA,
  0x0062F8,
  0x0264FB,
  0x026AFE,
  0x0166FF,
  0x0049F6,
  0x0051F8,
  0x003FF0,
  0x001995,
  0x0019CD,
  0x003EE2,
  0x0056E6,
  0x0059E7,
  0x0264F8,
  0x005EFB,
  0x0043EB,
  0x004AEF,
  0x003EEB,
  0x00168C,
  0x001ACF,
  0x003CE4,
  0x0045D3,
  0x0144CF,
  0x014AD9,
  0x0045D8,
  0x003FD4,
  0x003DD1,
  0x0038E5,
  0x001991,
];

const List<int> _titleBehind = [
  0x3D56C8,
  0x3D56C8,
  0x3D56C8,
  0x5D80DA,
  0x678CE0,
  0x688DE0,
  0x6182DB,
  0x3954C7,
  0x3954C7,
  0x3954C7,
  0x3954C7, //
  0x2329B8,
  0x2329B8,
  0x6381D8,
  0x80A5E4,
  0x9BB4E9,
  0x9CB5E9,
  0x8CAAE7,
  0x6481D9,
  0x4D62CB,
  0x293ABE,
  0x293ABE,
  0x4F69CF,
  0x4F69CF,
  0x83A7E3,
  0x7CA3E3,
  0x8EB2EA,
  0x8BADE8,
  0x81A0E4,
  0x7E9FE2,
  0x7F95DD,
  0x4B5ACA,
  0x4B5ACA,
  0x5B68CD,
  0x7076D1,
  0x758AD8,
  0x758FD9,
  0x7994DD,
  0x7692DD,
  0x6F7BD4,
  0x747AD4,
  0x7176D2,
  0x6D6CC6,
  0x5B5EC5,
  0x5B68CD,
  0x7B8AE0,
  0x7FA2E6,
  0x82A8E8,
  0x82A9E9,
  0x81A2E7,
  0x7D91E3,
  0x7E95E5,
  0x7D93E3,
  0x7378D3,
  0x5C5EC5,
  0x5B68CD,
  0x7681D9,
  0x758CD9,
  0x778FDC,
  0x7A94DE,
  0x788EDD,
  0x7787DC,
  0x7684DA,
  0x7788DC,
  0x6F74CE,
  0x5357BF,
];

const List<int> _box = [
  0x739AF8, 0x739AF8, 0x5886F6, 0x3C72F5, 0x2965F5, 0x2E63E2, 0x2E63E2, //
  0x769CF8, 0x90AFF9, 0x88AAF9, 0x5D8AF7, 0x457AF6, 0x225CE5, 0x305CC5,
  0x638FF7, 0x98B4F9, 0x91B1F9, 0x5F8BF7, 0x497CF7, 0x265EE5, 0x1445B9,
  0x5382F6, 0x789EF8, 0x799EF9, 0x4172F4, 0x2D6AF6, 0x3468E6, 0x214FBD,
  0x0E51F1, 0x1C5BF2, 0x2F68F5, 0x3078F8, 0x076CFA, 0x0053E8, 0x003DBE,
  0x426BCD, 0x2252C5, 0x1143BC, 0x1247C0, 0x003EC6, 0x1546BB, 0x3F5FB2,
];

const List<int> _closeBox = [
  0xEB8B73,
  0xEB8B73,
  0xE87458,
  0xE35A38,
  0xE25431,
  0xDC451F,
  0xD05334,
  0xD05334, //
  0xEC8D76,
  0xEFA390,
  0xEE9C88,
  0xE77458,
  0xE66B4C,
  0xE05532,
  0xD04623,
  0xB64B30,
  0xE97B61,
  0xEFA692,
  0xEFA28E,
  0xE8755A,
  0xE66D4F,
  0xE05736,
  0xD14B2A,
  0xAA3518,
  0xE56242,
  0xE9795F,
  0xE97C62,
  0xE35F3B,
  0xE0542E,
  0xE15229,
  0xD54F2B,
  0xB03A1D,
  0xDB370D,
  0xDE441D,
  0xE15331,
  0xE6572A,
  0xE9440C,
  0xE53B01,
  0xD62F00,
  0xAF2300,
  0xBF5B43,
  0xB63F22,
  0xAB3012,
  0xB33311,
  0xB62903,
  0xB22500,
  0xAC371A,
  0xA75541,
];

const List<int> _boxOff = [
  0x4982EE, 0x407AEB, 0x2C69EA, 0x1654E2, 0x1E51CB, //
  0x336AE6, 0x4D7CE7, 0x4577E8, 0x2155E1, 0x123FC2,
  0x0752F3, 0x0E56F3, 0x2065F3, 0x0257F5, 0x0143D9,
  0x2368E3, 0x0D54DC, 0x0C50DA, 0x014ADC, 0x1B52D0,
];

const List<int> _boxBehind = [
  0x6C90EA, 0x6C90EA, 0x4C73E5, 0x5C77D3, //
  0x6F8EE9, 0x839DEA, 0x5575E5, 0x4D67CB,
  0x4474EB, 0x537DEC, 0x427CEE, 0x3F67D3,
  0x6288DB, 0x4E76D2, 0x406DD5, 0x5978CB,
];

const List<int> _closeBoxBehind = [
  0xB1879E, 0xB1879E, 0xAB6A7F, 0xA06884, //
  0xB086A1, 0xB297B4, 0xB0738D, 0x955E7D,
  0xAD6778, 0xAE7388, 0xB9707C, 0x9B5A70,
  0x9F8196, 0x976D81, 0x996073, 0x936C85,
];

const List<int> _startFace = [
  0x227559, 0x3A7C3A, 0x3A7C3A, 0x3B7C3B, 0x378337, 0x378438, 0x2F822F, //
  0x1D6750, 0x3B873B, 0x5BA05B, 0x61A161, 0x59A259, 0x479747, 0x3C8E3C,
  0x227558, 0x569C56, 0x81B981, 0x9AC69B, 0x7FB97F, 0x60AB60, 0x489548,
  0x1D6650, 0x60A260, 0x89BE88, 0x74B173, 0x489E47, 0x348A34, 0x297B29,
  0x1B654C, 0x4F9750, 0x60A460, 0x449246, 0x44A645, 0x2D842E, 0x185E18,
  0x196343, 0x29802C, 0x2D8E2D, 0x309E2A, 0x50B94C, 0x368E35, 0x1B5C1A,
  0x196447, 0x206724, 0x22662C, 0x20742A, 0x377840, 0x2C7137, 0x1E5E24,
];

const List<int> _task = [
  0x307BE5,
  0x2D74EC,
  0x2D6DD7,
  0x3274DA,
  0x2F6ED9,
  0x2A69D4,
  0x286DE5,
  0x307BE5, //
  0x266AEC,
  0x2C6AE8,
  0x519AF6,
  0x4C95F6,
  0x4691F7,
  0x3B82F4,
  0x2B64E0,
  0x265EC4,
  0x3067DD,
  0x6FA5F5,
  0x71ADF9,
  0x5E9DF4,
  0x4186F5,
  0x4386F3,
  0x3672EA,
  0x2750AD,
  0x3067DD,
  0x70A7F8,
  0x4E8EF2,
  0x3E84F3,
  0x387DF3,
  0x387AF2,
  0x3673EA,
  0x2650AD,
  0x3069E0,
  0x518EF2,
  0x357EF7,
  0x3980F5,
  0x3980F5,
  0x397DF4,
  0x3675EB,
  0x2652AF,
  0x215CE4,
  0x2556D2,
  0x316FE8,
  0x316CE4,
  0x316FE8,
  0x316DE5,
  0x2556D2,
  0x2557CA,
  0x235BD9,
  0x245BDA,
  0x2652BC,
  0x2653B8,
  0x2652BD,
  0x2652BC,
  0x245BDA,
  0x235BD9,
];

const List<int> _taskDown = [
  0x307BE5, 0x1666EC, 0x2065D4, 0x1B61D1, 0x125BD8, 0x307BE5, //
  0x115BE9, 0x0F358A, 0x123C92, 0x123D95, 0x10388D, 0x0F4AB9,
  0x08296F, 0x143F95, 0x174AAE, 0x184EAF, 0x1B4FAD, 0x0D399C,
  0x08296F, 0x144096, 0x164DBB, 0x1A51B9, 0x1A51BA, 0x0D3A9D,
  0x092B72, 0x143D95, 0x194FB7, 0x1B51B7, 0x275BB6, 0x0E3DA2,
  0x08296F, 0x143E95, 0x1D54B8, 0x2156B7, 0x2B5EB6, 0x0D3B9D,
  0x0D4EDE, 0x133E90, 0x2056B8, 0x2156B7, 0x1E57B8, 0x0E44BF,
  0x235BD9, 0x0E4BD1, 0x0C3CAA, 0x0C3CAE, 0x0D46C4, 0x235BD9,
];

const List<int> _tray = [
  0x095BC9, 0x095BC9, 0x095BC9, 0x095BC9, 0x095BC9, //
  0x26405A, 0x1CC8F7, 0x18CBF7, 0x16AEF1, 0x16ADF0,
  0x2E475C, 0x1CC8F7, 0x1CC8F7, 0x19BDF5, 0x19B9F3,
  0x153253, 0x1BCAF9, 0x1BC8F7, 0x14AAF2, 0x149FED,
  0x092E51, 0x23B9E5, 0x23C5F4, 0x169DEE, 0x1280DE,
  0x0A2F51, 0x21BDE6, 0x21C7F5, 0x10A8F3, 0x0C98EF,
  0x0C2D5C, 0x18D4F3, 0x17DAFB, 0x16BCF4, 0x1395E5,
  0x0E2857, 0x1BC9EE, 0x1CC7F5, 0x1693E0, 0x1581DA,
  0x095BC9, 0x095BC9, 0x095BC9, 0x095BC9, 0x095BC9,
];
