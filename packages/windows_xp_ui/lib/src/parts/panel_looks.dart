import 'dart:math' as math;
import 'dart:ui';

import '../grid/sign.dart';
import '../grid/surface.dart';
import '../theme/colors.dart';
import 'near.dart';
import 'window_looks.dart';

// What a desktop of those years didn't have yet: a switch, a chat, a chart. Each
// of them is made of what it had, such as the boxes at the side of a window and
// the green of a progress bar.

const Color _white = Color(0xFFFFFFFF);

// The colour [light].$2, which belongs to a [color] of [light].$1, or in dark mode
// [dark].$2, which belongs to [dark].$1.
Color _near(WinXpColors c, Color color, (int, int) light, (int, int) dark) {
  final (own, part) = c.isDark ? dark : light;
  return winXpNear(color, own, part);
}

WinXpShade _rows(
  WinXpColors c,
  Color color, {
  required (int, Map<int, int>) light,
  required (int, Map<int, int>) dark,
}) {
  final (own, parts) = c.isDark ? dark : light;
  return WinXpShade.rows(winXpNearRows(color, own, parts));
}

/// The month above the days of a calendar, [height] pixels high.
WinXpSurface winXpMonthHeadLook(WinXpColors c, int height) => WinXpSurface([
  WinXpLayer(
    _rows(
      c,
      c.selection,
      light: (0x316AC5, {0: 0x5B82DC, height * 3 ~/ 5: 0x3A5FC0, -1: 0x4068C8}),
      dark: (0x2F62B8, const {0: 0x2A4E98, -1: 0x24468F}),
    ),
  ),
]);

/// The triangle that goes to the month before or after. Its area
/// is 4 pixels wide and 7 high, or with [large] 6 and 11.
WinXpSurface winXpTurnSign(
  Color color, {
  required bool isNext,
  bool large = false,
}) {
  final half = large ? 5 : 3, w = half + 1, h = 2 * half + 1;
  final wide = w.toDouble(), high = h.toDouble(), middle = h / 2;
  return WinXpSurface([
    WinXpSign(
      WinXpShade.plain(color),
      bitmap: [
        for (var y = 0; y < h; y++)
          isNext
              ? ('#' * (w - (y - half).abs())).padRight(w, '.')
              : ('#' * (w - (y - half).abs())).padLeft(w, '.'),
      ],
      corners: isNext
          ? [(0, 0), (wide, middle), (0, high)]
          : [(wide, 0), (0, middle), (wide, high)],
    ),
  ]);
}

/// Behind the days of a range.
Color winXpRangeGround(WinXpColors c) =>
    _near(c, c.sidebarBox, (0xD6DFF7, 0xD6DFF7), (0x1D2540, 0x233A6E));

/// The ring round today.
Color winXpTodayRing(WinXpColors c) =>
    _near(c, c.error, (0xC01000, 0xD02A18), (0xFF9486, 0xFF8D84));

/// The columns of a chart.
Color winXpColumnColor(WinXpColors c) =>
    _near(c, c.selection, (0x316AC5, 0x5F86E0), (0x2F62B8, 0x5F86E0));

/// A column of a chart in [color], which is lighter at its start side.
WinXpSurface winXpColumnLook(Color color, int width) {
  const black = Color(0xFF000000);
  return WinXpSurface([
    WinXpLayer(WinXpShade.plain(Color.lerp(color, black, .3)!)),
    WinXpLayer(
      WinXpShade.columns({
        0: Color.lerp(color, _white, .4)!,
        width * 45 ~/ 100: color,
        -1: Color.lerp(color, black, .14)!,
      }),
      inset: const (start: 1, top: 1, end: 1, bottom: 0),
    ),
  ]);
}

/// In the place of something that is loading, where one sees the ground through
/// it.
WinXpSurface winXpSkeletonLook(
  WinXpColors c, {
  Color? color,
  double radius = 2,
}) => WinXpSurface([
  WinXpLayer(
    WinXpShade.plain(
      color ??
          (c.isDark
              ? c.text.withValues(alpha: .13)
              : winXpNear(
                  c.sidebarEnd,
                  0x6375D6,
                  0x465FAA,
                ).withValues(alpha: .22)),
    ),
    radius: radius,
  ),
]);

/// The bar of one step of a longer task.
WinXpSurface winXpPlanLook(
  WinXpColors c, {
  required bool isDone,
  Color? surface,
  Color? ink,
}) => WinXpSurface([
  WinXpLayer(
    WinXpShade.plain(
      _near(c, c.disabledText, (0xA1A192, 0x8B8B8B), (0x7F8797, 0x5D6578)),
    ),
    radius: 3,
  ),
  WinXpLayer.inside(
    isDone
        ? _rows(
            c,
            ink ?? c.progress,
            light: (
              0x2ED330,
              const {0: 0xACEDAD, 3: 0x2ED330, -4: 0x2ED330, -1: 0x8CE58D},
            ),
            dark: (
              0x2FAE2F,
              const {0: 0x5F9C5F, 3: 0x2FAE2F, -4: 0x2FAE2F, -1: 0x59B559},
            ),
          )
        : WinXpShade.plain(surface ?? c.field),
    1,
    radius: 2,
  ),
]);

/// What a switch says with its colour: the side that its thumb leaves open.
/// [height] is that of the switch.
WinXpSurface winXpSwitchLook(
  WinXpColors c,
  int height, {
  required bool isOn,
  bool disabled = false,
  Color? surface,
}) {
  final inside = height - 2;
  return WinXpSurface([
    WinXpLayer(
      WinXpShade.plain(
        disabled
            ? c.disabledLine
            : _near(
                c,
                c.buttonLine,
                (0x003C74, 0x003C74),
                (0x0C0F16, 0x6E83AC),
              ),
      ),
      radius: 4,
    ),
    WinXpLayer.inside(
      disabled
          ? WinXpShade.plain(c.disabledButton)
          : isOn
          ? _rows(
              c,
              surface ?? c.progress,
              light: (
                0x2ED330,
                {
                  0: 0x8FDC8A,
                  inside * 3 ~/ 10: 0x3FC43F,
                  inside * 3 ~/ 5: 0x27B227,
                  -1: 0x7FDC7A,
                },
              ),
              dark: (
                0x2FAE2F,
                {0: 0x1F6A1F, inside * 3 ~/ 5: 0x2A8A2A, -1: 0x36A036},
              ),
            )
          : _rows(
              c,
              c.field,
              light: (
                0xFFFFFF,
                {0: 0xDEDCD2, inside * 2 ~/ 5: 0xF3F2EC, -1: 0xFFFFFF},
              ),
              dark: (0x181A21, {0: 0x101218, inside * 2 ~/ 5: 0x15171D}),
            ),
      1,
      radius: 3,
    ),
  ]);
}

/// The word on a switch that is on.
Color winXpSwitchWord(WinXpColors c) =>
    c.isDark ? c.onSelection : winXpNear(c.mark, 0x21A121, 0x0B3D0B);

/// The thumb of a switch, [height] pixels high.
WinXpSurface winXpSwitchThumbLook(
  WinXpColors c,
  int height, {
  bool disabled = false,
  bool hovered = false,
}) {
  final inside = height - 2;
  return WinXpSurface([
    WinXpLayer(
      WinXpShade.plain(
        disabled
            ? c.disabledLine
            : _near(
                c,
                c.buttonLine,
                (0x003C74, 0x003C74),
                (0x0C0F16, 0x6E83AC),
              ),
      ),
      radius: 4,
    ),
    WinXpLayer.inside(
      disabled
          ? WinXpShade.plain(c.disabledButton)
          : _rows(
              c,
              c.button,
              light: (
                0xF4F4F0,
                {
                  0: 0xFFFFFF,
                  inside * 3 ~/ 10: 0xF5F5F1,
                  inside * 4 ~/ 5: 0xF0F0EA,
                  -1: 0xD6D0C5,
                },
              ),
              dark: (
                0x434855,
                {0: 0x4A5163, inside * 7 ~/ 10: 0x343A48, -1: 0x2A2F3B},
              ),
            ),
      1,
      radius: 3,
    ),
    if (hovered && !disabled)
      WinXpLayer.inside(
        WinXpShade.rows(
          winXpNearRows(c.hover, 0xF8B330, const {
            0: 0xFFF0CF,
            1: 0xFDD889,
            -2: 0xF8B330,
            -1: 0xE59700,
          }),
        ),
        1,
        radius: 3,
        line: 2,
      ),
  ]);
}

/// The lines by which a finger finds the thumb of a switch.
Color winXpThumbGrip(WinXpColors c) =>
    _near(c, c.button, (0xF4F4F0, 0xB9B5A5), (0x434855, 0x6A7386));

/// The head of a card that asks for an answer: dark, [width] pixels wide.
WinXpSurface winXpMainHeadLook(WinXpColors c, int width) {
  final (own, start, end) = c.isDark
      ? (0x043B9C, 0x1F3F8F, 0x3862C0)
      : (0x0055E5, 0x00309C, 0x2867D2);
  return WinXpSurface([
    WinXpCut(
      WinXpShade.columns({
        0: winXpNear(c.title, own, start),
        -1: winXpNear(c.title, own, end),
      }),
      radius: 3,
      corner: const [
        [0, 0],
        [0],
      ],
      onTop: true,
    ),
  ]);
}

/// The two lines between the rows on a box: the darker one and the light below
/// it.
(Color, Color) winXpRowLines(WinXpColors c) => (
  _near(c, c.sidebarBox, (0xD6DFF7, 0xB9C6EC), (0x1D2540, 0x37467A)),
  _near(c, c.sidebarBox, (0xD6DFF7, 0xF1F4FD), (0x1D2540, 0x151B31)),
);

/// A box of its own with round corners.
WinXpSurface winXpBoxLook(WinXpColors c, {Color? surface}) => WinXpSurface([
  WinXpLayer(
    WinXpShade.plain(
      c.isDark ? Color.lerp(c.sidebar, c.onSidebarBox, .1)! : _white,
    ),
    radius: 5,
  ),
  WinXpLayer.inside(WinXpShade.plain(surface ?? c.sidebarBox), 1, radius: 4),
]);

/// How far the shadow of a message reaches below it, in pixels.
const int winXpBubbleShadow = 2;

/// A message in a chat with its shadow: one of the user's [own], or another.
WinXpSurface winXpBubbleLook(
  WinXpColors c, {
  required bool own,
  Color? surface,
}) => _raised(
  line: own
      ? _near(c, c.selection, (0x316AC5, 0x8FA9E6), (0x2F62B8, 0x4A72C6))
      : _near(c, c.fieldLine, (0x7F9DB9, 0xB5C2DC), (0x667DA5, 0x3A4560)),
  face:
      surface ??
      (own
          ? _near(c, c.sidebarBox, (0xD6DFF7, 0xD6DFF7), (0x1D2540, 0x2A4F9C))
          : c.field),
  radius: 5,
);

/// A balloon with its shadow, which reaches as far as that of a message.
WinXpSurface winXpBalloonLook({required Color line, required Color face}) =>
    _raised(line: line, face: face, radius: 6);

WinXpSurface _raised({
  required Color line,
  required Color face,
  required double radius,
}) => WinXpSurface([
  WinXpLayer(
    WinXpShade.plain(const Color(0x1414205A)),
    inset: const (start: 0, top: 2, end: 0, bottom: 0),
    radius: radius,
  ),
  WinXpLayer(
    WinXpShade.plain(const Color(0x2414205A)),
    inset: const (start: 0, top: 1, end: 0, bottom: 1),
    radius: radius,
  ),
  WinXpLayer(
    WinXpShade.plain(line),
    inset: const (start: 0, top: 0, end: 0, bottom: 2),
    radius: radius,
  ),
  WinXpLayer(
    WinXpShade.plain(face),
    inset: const (start: 1, top: 1, end: 1, bottom: 3),
    radius: radius - 1,
  ),
]);

/// How far the point of a balloon reaches below it, in pixels.
const int winXpBalloonPoint = 15;

/// The point below a balloon, which covers the line above it. Its area is
/// [winXpBalloonPoint] pixels wide and one more high.
WinXpSurface winXpPointLook({required Color line, required Color face}) {
  const size = winXpBalloonPoint;
  WinXpSign sign(Color color, int inset) {
    final long = size - 2 * inset;
    return WinXpSign(
      WinXpShade.plain(color),
      inset: (start: inset, top: 0, end: 0, bottom: 0),
      bitmap: [for (var i = 0; i <= long; i++) '#' * math.max(1, long - i)],
      corners: [
        (0, 0),
        (long.toDouble(), 0),
        (long.toDouble(), 1),
        (.8, long + 1.0),
        (0, long + 1.0),
      ],
    );
  }

  return WinXpSurface([sign(line, 0), sign(face, 1)]);
}

/// The first letters of a name stand on this, in [color].
WinXpSurface winXpAvatarLook(Color color) => WinXpSurface([
  WinXpLayer(
    WinXpShade.rows({
      0: Color.lerp(color, _white, .2)!,
      -1: Color.lerp(color, const Color(0xFF000000), .2)!,
    }),
    radius: 3,
  ),
]);

/// The lines over the edge of a picture of a person.
WinXpSurface winXpAvatarEdge() => _avatarEdge;

final WinXpSurface _avatarEdge = WinXpSurface([
  WinXpLayer(WinXpShade.plain(const Color(0x59000000)), radius: 3, line: 1),
  WinXpLayer.inside(
    WinXpShade.plain(const Color(0x80FFFFFF)),
    1,
    radius: 2,
    line: 1,
  ),
]);

/// A small computer, [size] pixels high and wide, with [screen] for its colour.
/// It has a face while nothing is written on it.
WinXpSurface winXpComputerLook(
  int size, {
  Color screen = const Color(0xFF2F62C4),
  required bool hasFace,
}) {
  int at(double part) => (part * size / 32).round();
  WinXpLayer box(
    WinXpShade shade,
    double left,
    double top,
    double right,
    double foot, {
    int inset = 0,
    double radius = 0,
  }) => WinXpLayer(
    shade,
    inset: (
      start: at(left) + inset,
      top: at(top) + inset,
      end: size - at(right) + inset,
      bottom: size - at(foot) + inset,
    ),
    radius: radius,
  );
  final line = WinXpShade.plain(const Color(0xFF565F6D));
  final silver = WinXpShade.rows(const {
    0: Color(0xFFF7F8FA),
    -1: Color(0xFFBCC3CF),
  });
  final glass = WinXpShade.rows({
    0: Color.lerp(screen, _white, .36)!,
    -1: Color.lerp(screen, const Color(0xFF000000), .12)!,
  });
  // A line round its screen would leave nothing of the case.
  final isSmall = size < 24;
  final eye = WinXpShade.plain(_white);
  final thick = math.max(1.2, size / 16);
  return WinXpSurface([
    box(line, 12, 20, 20, 27),
    box(silver, 12, 20, 20, 27, inset: 1),
    box(line, 7, 25, 25, 29, radius: 1),
    box(silver, 7, 25, 25, 29, inset: 1),
    box(line, 4, 3, 28, 22, radius: 2.4),
    box(silver, 4, 3, 28, 22, inset: 1, radius: 1.4),
    if (isSmall)
      box(glass, 8, 6, 24, 18)
    else ...[
      box(
        WinXpShade.plain(Color.lerp(screen, const Color(0xFF000000), .45)!),
        7,
        6,
        25,
        19,
        radius: 1.4,
      ),
      box(glass, 7, 6, 25, 19, inset: 1, radius: .6),
    ],
    if (hasFace)
      for (final x in const [12.4, 19.6])
        WinXpStroke(eye, [
          (x * size / 32, 10.6 * size / 32),
          (x * size / 32, 13.4 * size / 32),
        ], width: thick),
  ]);
}

/// The sign that something is said for the user to know: an i in a blue disc,
/// [size] pixels wide and high.
WinXpSurface winXpInfoSign(int size) {
  final times = size / 16, middle = size / 2;
  final white = WinXpShade.plain(_white);
  return WinXpSurface([
    WinXpDisc(
      WinXpShade.plain(const Color(0xFF6F8FC9)),
      center: (middle, middle),
      radius: middle,
    ),
    WinXpDisc(
      WinXpShade.rows({
        0: const Color(0xFF8FB4F8),
        middle.floor(): const Color(0xFF3C6FE0),
        -1: const Color(0xFF1E4BC0),
      }),
      center: (middle, middle),
      radius: middle - 1,
    ),
    WinXpDisc(white, center: (middle, 4.4 * times), radius: 1.2 * times),
    WinXpStroke(white, [
      (middle, 7.4 * times),
      (middle, 11.6 * times),
    ], width: 2 * times),
  ]);
}

/// The glass of a search field, 16 pixels wide and high.
WinXpSurface winXpGlassSign(WinXpColors c) => c.isDark
    ? _glass(const Color(0xFFB9C4DD), const Color(0xFF3B5A86))
    : _glass(const Color(0xFF5A6B85), const Color(0xFFCFE6FB));

WinXpSurface _glass(Color rim, Color glass) => WinXpSurface([
  WinXpStroke(WinXpShade.plain(const Color(0xFF8A5A1E)), const [
    (10.6, 10.6),
    (14, 14),
  ], width: 3.2),
  WinXpStroke(WinXpShade.plain(const Color(0xFFE0A04A)), const [
    (10.8, 10.4),
    (13.8, 13.4),
  ], width: 1.2),
  WinXpDisc(WinXpShade.plain(glass), center: const (6.5, 6.5), radius: 5),
  WinXpDisc(
    WinXpShade.plain(rim),
    center: const (6.5, 6.5),
    radius: 5.6,
    ring: 1.4,
  ),
]);

/// The cross that clears or removes something, 9 pixels wide and high.
WinXpSurface winXpCrossSign(Color color) => WinXpSurface([
  for (final line in const <List<(double, double)>>[
    [(1.5, 1.5), (7.5, 7.5)],
    [(7.5, 1.5), (1.5, 7.5)],
  ])
    WinXpStroke(WinXpShade.plain(color), line, width: 1.8),
]);

/// A question mark for some work that waits for the user, in an area of 16
/// pixels.
WinXpSurface winXpQuestionSign(Color color) {
  final ink = WinXpShade.plain(color);
  return WinXpSurface([
    WinXpStroke(ink, const [
      (5, 5.2),
      (5.6, 3.6),
      (7, 2.9),
      (8.9, 2.9),
      (10.4, 3.7),
      (10.9, 5.2),
      (10.3, 6.7),
      (8.8, 7.8),
      (8, 9),
      (8, 9.8),
    ], width: 1.9),
    WinXpDisc(ink, center: const (8, 12.9), radius: 1.2),
  ]);
}

/// The tick of some work that is done, in an area of 16 pixels.
WinXpSurface winXpDoneSign(Color color) => WinXpSurface([
  WinXpStroke(WinXpShade.plain(color), const [
    (3.2, 8.4),
    (6.6, 11.8),
    (13, 4.4),
  ], width: 2.6),
]);

/// The cross of some work that has failed, in an area of 16 pixels.
WinXpSurface winXpFailedSign(Color color) => WinXpSurface([
  for (final line in const <List<(double, double)>>[
    [(4, 4), (12, 12)],
    [(12, 4), (4, 12)],
  ])
    WinXpStroke(WinXpShade.plain(color), line, width: 2.4),
]);

/// How many spokes the wheel of some work has that goes on.
const int winXpSpokes = 12;

/// That wheel, in an area of 16 pixels. The spoke [first] is the darkest.
WinXpSurface winXpWheelSign(Color color, int first) =>
    WinXpSurface([_Spokes(WinXpShade.plain(color), first)]);

class _Spokes extends WinXpLayer {
  const _Spokes(super.shade, this.first);

  final int first;

  @override
  double get reach => double.infinity;

  @override
  double cover(double x, double y, int w, int h, int steps) {
    final dx = x - w / 2, dy = y - h / 2;
    const turn = 2 * math.pi / winXpSpokes;
    final spoke = (math.atan2(dx, -dy) / turn).round();
    final side = math.sin(spoke * turn), up = -math.cos(spoke * turn);
    final along = (dx * side + dy * up).clamp(3.4, 6.6);
    final ax = dx - along * side, ay = dy - along * up;
    final away = math.sqrt(ax * ax + ay * ay);
    final behind = (first - spoke) % winXpSpokes;
    return (.5 - (away - .75) * steps).clamp(0.0, 1.0) *
        (1 - .8 * behind / (winXpSpokes - 1));
  }

  @override
  bool operator ==(Object other) =>
      super == other && other is _Spokes && other.first == first;

  @override
  int get hashCode => Object.hash(super.hashCode, first);
}
