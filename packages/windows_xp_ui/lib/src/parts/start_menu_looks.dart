import 'dart:ui';

import '../grid/sign.dart';
import '../grid/surface.dart';
import '../theme/colors.dart';
import 'near.dart';
import 'window_looks.dart';

const int _bar = 0x245DDB;

/// The head of the start menu, in the blue of the bar below and round at its
/// upper corners. Its last row is a dark line.
WinXpSurface winXpStartHeadLook(WinXpColors c, {Color? surface}) =>
    WinXpSurface([
      WinXpCut(
        WinXpShade.grid(
          columns: const [
            0, 1, 2, 3, 4, 6, 12, 24, 38, //
            -16, -8, -6, -4, -3, -2, -1,
          ],
          rows: const [0, 1, 2, 3, 4, 6, 12, 20, 32, 46, -2, -1],
          colors: winXpNearAll(surface ?? c.taskbar, _bar, _head),
        ),
        radius: 7,
        corner: winXpTitleCorner,
        onTop: true,
      ),
    ]);

/// The foot of the start menu. Its first row is a dark line.
WinXpSurface winXpStartFootLook(WinXpColors c, {Color? surface}) =>
    WinXpSurface([
      WinXpLayer(
        WinXpShade.grid(
          columns: const [0, 1, 2, 5, 9, 16, 30, -9, -5, -3, -2, -1],
          rows: const [0, 1, 8, 16, 22, 30, 36, -1],
          colors: winXpNearAll(surface ?? c.taskbar, _bar, _foot),
        ),
      ),
    ]);

/// The first column of the start menu, with its edge at the start.
WinXpSurface winXpStartColumnLook(WinXpColors c, {Color? surface}) {
  final bar = surface ?? c.taskbar;
  final edge = winXpNear(bar, _bar, 0x1854C2);
  final light = winXpNear(bar, _bar, 0x91A4DA);
  final dark = winXpNear(bar, _bar, 0x738BD0);
  return WinXpSurface([
    WinXpLayer(
      WinXpShade.grid(
        columns: const [0, 1, 2],
        rows: const [0, -30, -29, -1],
        colors: [
          edge, light, c.field, //
          edge, light, c.field,
          edge, dark, c.field,
          edge, dark, c.field,
        ],
      ),
    ),
  ]);
}

/// The column of the places in the start menu, with the line before it and its
/// edge at the end.
WinXpSurface winXpStartPlacesLook(WinXpColors c, {Color? surface}) {
  final ground = winXpStartPlaces(c);
  return WinXpSurface([
    WinXpLayer(
      WinXpShade.grid(
        columns: const [0, 1, -8, -7, -6, -5, -4, -3, -2, -1],
        rows: const [0],
        colors: [
          ...winXpNearAll(ground, _places, const [
            0x95BDEE, _places, _places, 0xD2E4FA, //
            0xCFE2F8, 0xC5DAF4, 0xB8D0EE, 0xA6C2E6,
          ]),
          ...winXpNearAll(surface ?? c.taskbar, _bar, const [
            0x2B6DD1, 0x1854C2, //
          ]),
        ],
      ),
    ),
  ]);
}

const int _places = 0xD3E5FA;

/// The ground of the places in the start menu.
Color winXpStartPlaces(WinXpColors c) =>
    winXpNear(c.sidebarBox, 0xD6DFF7, _places);

/// The words of a place there.
Color winXpStartPlaceText(WinXpColors c) =>
    winXpNear(c.onSidebarBox, 0x215DC6, 0x0A246A);

/// The words of an app in the first column.
Color winXpStartAppText(WinXpColors c) =>
    winXpNear(c.fieldText, 0x000000, 0x373738);

/// The second line of an app there.
Color winXpStartDetailText(WinXpColors c) =>
    winXpNear(c.secondaryText, 0x4F5865, 0x808080);

/// The line below the head, which is orange in the middle and fades out to both
/// sides, two pixels high.
WinXpSurface winXpStartRuleLook(WinXpColors c) {
  final orange = winXpNear(c.hover, 0xF8B330, 0xFF8716);
  List<Color> places(List<int> parts) =>
      winXpNearAll(winXpStartPlaces(c), _places, parts);
  final [first, ...ground] = places(const [
    0xCFD5DF, 0xCFD5DF, 0xCED5DF, 0xCBD3DF, //
    0xC4CEDC, 0xB9C6D8, 0xABBAD3,
  ]);
  return WinXpSurface([
    WinXpLayer(
      WinXpShade.columns({
        -38: first.withValues(alpha: 0),
        -16: first,
        for (final (i, color) in ground.indexed) i - 6: color,
      }),
      inset: const (start: 0, top: 0, end: 2, bottom: 0),
    ),
    WinXpLayer(
      WinXpShade.columns({
        for (final (at, part) in const [
          (36, 0.0),
          (50, .094),
          (66, .25),
          (80, .41),
          (100, .65),
          (120, .86),
          (135, .966),
          (150, 1.0),
          (-210, .98),
          (-190, .93),
          (-160, .82),
          (-120, .62),
          (-80, .39),
          (-45, .2),
          (-25, .06),
          (-18, 0.0),
        ])
          at: orange.withValues(alpha: part),
      }),
    ),
  ]);
}

/// The line between two groups in the first column, which fades out to both
/// sides.
WinXpSurface winXpStartLineLook(WinXpColors c) {
  final line = winXpNear(c.line, 0xACA899, 0xD3D3C8);
  const parts = [
    (16, 0.0),
    (22, .136),
    (28, .295),
    (38, .568),
    (48, .77),
    (58, .886),
    (80, 1.0),
  ];
  return WinXpSurface([
    WinXpLayer(
      WinXpShade.columns({
        for (final (at, part) in parts) at: line.withValues(alpha: part),
        for (final (at, part) in parts.reversed)
          3 - at: line.withValues(alpha: part),
      }),
    ),
  ]);
}

/// The line between two groups of places: a blue row and a light one.
WinXpSurface winXpStartPlacesLineLook(WinXpColors c) {
  final ground = winXpStartPlaces(c);
  final blue = winXpNear(ground, _places, 0x81B6FF);
  final light = winXpNear(ground, _places, 0xEDEDED);
  const parts = [
    (27, 0.0),
    (28, .33),
    (34, .488),
    (40, .634),
    (46, .756),
    (52, .85),
    (58, .915),
    (64, .95),
    (77, 1.0),
  ];
  WinXpLayer row(Color color, int top) => WinXpLayer(
    WinXpShade.columns({
      for (final (at, part) in parts) at: color.withValues(alpha: part),
      for (final (at, part) in parts.reversed)
        1 - at: color.withValues(alpha: part),
    }),
    inset: (start: 0, top: top, end: 0, bottom: 1 - top),
  );
  return WinXpSurface([row(blue, 0), row(light, 1)]);
}

/// The frame of the picture in the head, 52 by 52 pixels, with a shadow that
/// takes four more at the end and below.
WinXpSurface winXpStartFrameLook(WinXpColors c) => WinXpSurface([
  _FrameShadow(WinXpShade.plain(const Color(0xFF000000))),
  WinXpCut(
    WinXpShade.plain(const Color(0xFFCCD6EB)),
    inset: const (start: 0, top: 0, end: 4, bottom: 4),
    radius: 3.5,
    corner: _frameCorner,
  ),
]);

const List<List<double>> _frameCorner = [
  [0, .1, .45, .45, .75, .97],
  [.1, .63],
  [.45],
  [.45],
  [.75],
  [.97],
];

class _FrameShadow extends WinXpLayer {
  const _FrameShadow(super.shade);

  @override
  double get reach => 8;

  @override
  bool get isSoft => true;

  @override
  double cover(double x, double y, int w, int h, int steps) =>
      _along(x, w) * _along(y, h) * .25;

  // It begins below the corner at the start, and fades out at the end.
  static double _along(double at, int length) {
    final left = length - at;
    final out = left >= 3.5
        ? 1.0
        : left >= 2.5
        ? .72 + (left - 2.5) * .28
        : left >= 1.5
        ? .34 + (left - 1.5) * .38
        : left * .34 / 1.5;
    return out.clamp(0.0, 1.0) * ((at - 2) / 4).clamp(0.0, 1.0);
  }
}

/// The green arrow of the row that opens all the apps, 16 by 24 pixels.
WinXpSurface winXpStartArrowLook(WinXpColors c) {
  List<Color> green(List<int> parts) =>
      winXpNearAll(c.startButton, 0x44A645, parts);
  return WinXpSurface([
    WinXpSign(
      WinXpShade.plain(green(const [0x207420]).single),
      bitmap: _arrow,
      corners: _arrowCorners,
    ),
    WinXpSign(
      WinXpShade.grid(
        columns: const [0, 1, 2, 4, 7, 10, 13],
        rows: const [0, 1, 2, 3, 5, 6, 8, 9, 11, 13, 15, 17, 19],
        colors: green(_arrowFace),
      ),
      inset: const (start: 1, top: 2, end: 1, bottom: 2),
      bitmap: _arrowInside,
      corners: _arrowInsideCorners,
    ),
  ]);
}

// It points to the end, and its lower half mirrors the upper one.
const List<String> _arrow = [
  '.21.............',
  '6#94............',
  '####71..........',
  '#####92.........',
  '#######4........',
  '########71......',
  '#########92.....',
  '###########4....',
  '############71..',
  '#############92.',
  '##############91',
  '###############5',
  '###############5',
  '##############91',
  '#############92.',
  '############71..',
  '###########4....',
  '#########92.....',
  '########71......',
  '#######4........',
  '#####92.........',
  '####71..........',
  '6#94............',
  '.21.............',
];

const List<(double, double)> _arrowCorners = [
  (0, 1.4), (.5, .9), (1.6, .8), (2.4, 1.2), (15.6, 11.3), (15.6, 12.7), //
  (2.4, 22.8), (1.6, 23.2), (.5, 23.1), (0, 22.6),
];

const List<String> _arrowInside = [
  '#81...........',
  '##93..........',
  '####6.........',
  '#####91.......',
  '#######3......',
  '########6.....',
  '#########91...',
  '###########3..',
  '############6.',
  '#############5',
  '#############5',
  '############6.',
  '###########3..',
  '#########91...',
  '########6.....',
  '#######3......',
  '#####91.......',
  '####6.........',
  '##93..........',
  '#81...........',
];

const List<(double, double)> _arrowInsideCorners = [
  (0, 0), (1.2, 0), (13.6, 9.6), (13.6, 10.4), (1.2, 20), (0, 20), //
];

const List<int> _arrowFace = [
  0x27B827, 0x3CC43C, 0x3CC43C, 0x3CC43C, 0x3CC43C, 0x3CC43C, 0x3CC43C, //
  0x48C548, 0x5ACA5A, 0x50C650, 0x3CBD3C, 0x3CBD3C, 0x3CBD3C, 0x3CBD3C,
  0x45C445, 0x6FD06F, 0x76D276, 0x48C048, 0x3CBD3C, 0x3CBD3C, 0x3CBD3C,
  0x41C241, 0x7ED57E, 0xA2E0A2, 0x76D276, 0x3CBD3C, 0x3CBD3C, 0x3CBD3C,
  0x36C036, 0x79D379, 0xBBE8BB, 0xB5E6B5, 0x6BCF6B, 0x3CBD3C, 0x3CBD3C,
  0x35C035, 0x74D174, 0xB5E6B5, 0xB5E6B5, 0x81D581, 0x38BD38, 0x24B824,
  0x35C035, 0x5ECB5E, 0x93DB93, 0xA4E1A4, 0x81D581, 0x43C343, 0x0CB00C,
  0x34C034, 0x57C957, 0x80D580, 0x93DB93, 0x78D378, 0x47C447, 0x0EB00E,
  0x38C138, 0x53C853, 0x6BCF6B, 0x67CE67, 0x45C445, 0x1CB91C, 0x04B004,
  0x3AC13A, 0x4BC64B, 0x4CC64C, 0x3CC13C, 0x1CB91C, 0x04B004, 0x04B004,
  0x36C036, 0x35C035, 0x25BB25, 0x11B711, 0x00B000, 0x00B000, 0x00B000,
  0x0BB60B, 0x04B404, 0x00B400, 0x00B000, 0x00B000, 0x00B000, 0x00B000,
  0x02B002, 0x00B000, 0x00B000, 0x00B000, 0x00B000, 0x00B000, 0x00B000,
];

/// The button before the words in the foot, 24 by 24 pixels: red to turn the
/// computer off, yellow to leave it.
WinXpSurface winXpStartOffLook(WinXpColors c, {required bool turnsOff}) {
  final white = WinXpShade.plain(const Color(0xFFFFFFFF));
  return WinXpSurface([
    WinXpCut(white, radius: 3.4, corner: _offCorner),
    WinXpCut(
      WinXpShade.grid(
        columns: const [0, 1, 3, 11, 18, 20, 21],
        rows: const [0, 1, 3, 11, 18, 20, 21],
        colors: turnsOff
            ? winXpNearAll(c.closeButton, 0xE35F3B, _turnOff)
            : winXpNearAll(c.hover, 0xF8B330, _logOff),
      ),
      inset: const (start: 1, top: 1, end: 1, bottom: 1),
      radius: 2.4,
      corner: _offFaceCorner,
    ),
    if (turnsOff)
      WinXpSign(
        white,
        inset: const (start: 5, top: 5, end: 5, bottom: 5),
        bitmap: _power,
        corners: _powerCorners,
      )
    else
      WinXpSign(
        white,
        inset: const (start: 5, top: 6, end: 5, bottom: 5),
        bitmap: _leave,
        corners: _leaveCorners,
      ),
  ]);
}

const List<List<double>> _offCorner = [
  [0, .06, .74],
  [.06],
  [.74],
];

const List<List<double>> _offFaceCorner = [
  [.12],
];

// A circle that is open at the top, with a bar in the gap.
const List<String> _power = [
  '......##......',
  '......##......',
  '..##..##..##..',
  '.###..##..###.',
  '###...##...###',
  '##....##....##',
  '##....##....##',
  '##....##....##',
  '##..........##',
  '##..........##',
  '###........###',
  '.###......###.',
  '..##########..',
  '....######....',
];

const List<(double, double)> _powerCorners = [
  // The bar, and from its foot to the circle and back along the same way.
  (6, 0), (8, 0), (8, 8), (6, 8), (6, 0), //
  (4, 1.9), (4, 4.3), (2.6, 5.6), (2, 7.2), (2, 8.6), (2.7, 10.2), (3.9, 11.4),
  (5.4, 12), (8.6, 12), (10.1, 11.4), (11.3, 10.2), (12, 8.6), (12, 7.2),
  (11.4, 5.6), (10, 4.3), (10, 1.9), (12, 3.2), (13.5, 5.2), (14, 7.4),
  (13.7, 9.6), (12.5, 11.8), (10.7, 13.3), (8.5, 14), (5.5, 14), (3.3, 13.3),
  (1.5, 11.8), (.3, 9.6), (0, 7.4), (.5, 5.2), (2, 3.2), (4, 1.9),
];

// An open door with an arrow out of it.
const List<String> _leave = [
  '######........',
  '######........',
  '##......##....',
  '##......###...',
  '##......####..',
  '##..#########.',
  '##..##########',
  '##..#########.',
  '##......####..',
  '##......###...',
  '##......##....',
  '######........',
  '######........',
];

const List<(double, double)> _leaveCorners = [
  (0, 0), (6, 0), (6, 2), (2, 2), (2, 11), (6, 11), (6, 13), (0, 13), (0, 0), //
  (4, 5), (8, 5), (8, 1.8), (9.2, 1.8), (14, 6.5), (9.2, 11.2), (8, 11.2),
  (8, 8), (4, 8), (4, 5),
];

const List<int> _head = [
  0x5082D3,
  0x4F82D2,
  0x4C7FD2,
  0x467AD0,
  0x3B71CD,
  0x4075CD,
  0x4075CD,
  0x3C72CC,
  0x245DC5,
  0x205AC4,
  0x1A59BE,
  0x185EB3,
  0x2566B9,
  0x2867B9,
  0x2665B7,
  0x2463B6,
  0x5183D3,
  0x5183D3,
  0x5082D3,
  0x4A7DD1,
  0x5F8ED7,
  0x80A9E1,
  0x85AEE5,
  0x8BBAEB,
  0x69A4E8,
  0x63A0E5,
  0x3A75BE,
  0x3171C2,
  0x2E6DBF,
  0x2C6BBB,
  0x2665B7,
  0x2262B4,
  0x5284D3,
  0x5385D4,
  0x598AD5,
  0x7FA4DD,
  0x80A6DF,
  0x8CB1E4,
  0x89B1E5,
  0x91BDEB,
  0x77ADE9,
  0x71A8E6,
  0x447BBE,
  0x447DC4,
  0x3D77C1,
  0x3671BD,
  0x2463B6,
  0x1C5CB0,
  0x5285D3,
  0x5183D3,
  0x7EA4DD,
  0x769ADB,
  0x739BDD,
  0x7099DD,
  0x5687D6,
  0x558FDB,
  0x3A81DA,
  0x387ED7,
  0x2666BA,
  0x2368BE,
  0x2061BA,
  0x1D5EB8,
  0x1859B5,
  0x0F50A5,
  0x5487D4,
  0x5183D2,
  0x6489D4,
  0x648AD6,
  0x628CD9,
  0x497AD3,
  0x2C69CE,
  0x2B70D3,
  0x1B6AD2,
  0x1968D0,
  0x1358B3,
  0x1059B8,
  0x0D54B2,
  0x0C50AF,
  0x0A4DAC,
  0x003C8A,
  0x386FCB,
  0x6282D1,
  0x5C7DD0,
  0x567DD2,
  0x4876D4,
  0x366BD1,
  0x195BCD,
  0x1964D1,
  0x1364CD,
  0x1262CB,
  0x0D54B1,
  0x0C54B4,
  0x0A4FAE,
  0x094CAA,
  0x0849A9,
  0x1854C2,
  0x1854C2,
  0x6E8BD5,
  0x6184D3,
  0x527CD3,
  0x4277D4,
  0x2965D0,
  0x1E62D0,
  0x1763D0,
  0x0B5FCB,
  0x0B5EC9,
  0x0A55B6,
  0x0A56B9,
  0x0950B2,
  0x084DAE,
  0x0849AA,
  0x1854C2,
  0x1854C2,
  0x6F8DD6,
  0x6084D4,
  0x507DD5,
  0x4074D5,
  0x2464D2,
  0x2166D2,
  0x1B67D2,
  0x1264CE,
  0x1264CC,
  0x105DBF,
  0x115DC1,
  0x0F57BA,
  0x0F53B5,
  0x0D4EB1,
  0x1854C2,
  0x1854C2,
  0x6F8FD8,
  0x6186D6,
  0x517FD6,
  0x4278D7,
  0x2968D4,
  0x256BD6,
  0x236ED7,
  0x1C6FD6,
  0x1C6DD4,
  0x1A67C7,
  0x1A67C9,
  0x1861C2,
  0x165BBD,
  0x1456B8,
  0x1854C2,
  0x1854C2,
  0x7393D9,
  0x658AD7,
  0x5583D9,
  0x467DDA,
  0x2E6ED7,
  0x2970DA,
  0x2D79DF,
  0x2D7EE3,
  0x2C7DE0,
  0x2A75D1,
  0x2A76D4,
  0x266ECC,
  0x2368C7,
  0x2063C2,
  0x1854C2,
  0x1854C2,
  0x7998DB,
  0x6C90DB,
  0x5E8ADC,
  0x5085DE,
  0x3776DC,
  0x246DDC,
  0x3D88E9,
  0x4893ED,
  0x4892EB,
  0x448ADE,
  0x458BE1,
  0x3E81D8,
  0x397AD2,
  0x3473CD,
  0x1854C2,
  0x1854C2,
  0x7997DB,
  0x1969D0,
  0x1969D0,
  0x1969D0,
  0x1969D0,
  0x1B6BD1,
  0x1C6BD1,
  0x1C6BD1,
  0x1B6BD1,
  0x1B6BD1,
  0x1A69CF,
  0x1968CE,
  0x1866CC,
  0x1765CA,
  0x1854C2,
];

const List<int> _foot = [
  0x1854C2,
  0x506CC4,
  0x1A65CD,
  0x1865CD,
  0x1865CD,
  0x1865CD,
  0x1865CD,
  0x1B69CD,
  0x1A67CC,
  0x1865C9,
  0x1763C8,
  0x1854C2,
  0x1854C2,
  0x4E69C2,
  0x3D72D8,
  0x2C70DE,
  0x2A73E0,
  0x2B78E2,
  0x438BE4,
  0x438AE2,
  0x3D7ED1,
  0x3472C6,
  0x2E69BF,
  0x205EC9,
  0x1854C2,
  0x4C68C2,
  0x3D72D8,
  0x286EDE,
  0x236DDE,
  0x2876E2,
  0x3D88E4,
  0x428AE3,
  0x387BD0,
  0x3371C6,
  0x2E69BF,
  0x205EC9,
  0x1854C2,
  0x4460BD,
  0x366CD5,
  0x2368D9,
  0x1A65DA,
  0x1F6DDE,
  0x2F7EE4,
  0x317DDE,
  0x2B71CD,
  0x2669C5,
  0x2465C2,
  0x1D5CC8,
  0x1854C2,
  0x3B58B9,
  0x2F66D1,
  0x1E62D5,
  0x135FD5,
  0x1564D9,
  0x2074DF,
  0x2274DC,
  0x1D67C9,
  0x1C62C2,
  0x1A60C0,
  0x1C5AC5,
  0x1854C2,
  0x3451B5,
  0x2D61CD,
  0x165BCF,
  0x0C58CF,
  0x0F5AD1,
  0x166AD9,
  0x1569D5,
  0x145EC4,
  0x115ABD,
  0x0F58BA,
  0x1757C6,
  0x1854C2,
  0x2D4AB2,
  0x2459C6,
  0x1656C6,
  0x0852C6,
  0x0B56CA,
  0x1164D2,
  0x1164D1,
  0x1158BA,
  0x0E53B4,
  0x0D50B1,
  0x1757C7,
  0x1854C2,
  0x1D3BAB,
  0x1A4EBD,
  0x0949BA,
  0x0847B9,
  0x074ABC,
  0x0C57C2,
  0x0C58C2,
  0x0C4FAD,
  0x0A4BAA,
  0x0B4BA9,
  0x1654C1,
];

const List<int> _logOff = [
  0xE3AE61,
  0xE4AF62,
  0xDEA34E,
  0xDB9938,
  0xD68E24,
  0xC27A0E,
  0xAF6D0B,
  0xE2AD60,
  0xF0D2A7,
  0xE7BC7C,
  0xE1A958,
  0xDC9B3C,
  0xC68017,
  0x9C6108,
  0xE0A755,
  0xE9C084,
  0xEECE9F,
  0xDEAB5E,
  0xD3973C,
  0xC1832B,
  0xA0691A,
  0xD99530,
  0xDEA24A,
  0xE1A85A,
  0xDB9A3D,
  0xDA9F30,
  0xC88C20,
  0xA56E15,
  0xD3840E,
  0xD68D1F,
  0xDB9A37,
  0xE0A92C,
  0xE3AE08,
  0xC88600,
  0xA36600,
  0xBD7408,
  0xC2790B,
  0xBD7C20,
  0xC5881C,
  0xC88701,
  0xB27002,
  0x915804,
  0xAC6905,
  0x9B5F03,
  0x9B6311,
  0xA26A0F,
  0xA56700,
  0x915702,
  0x915803,
];

const List<int> _turnOff = [
  0xE97C61,
  0xE87D62,
  0xE66B4E,
  0xE35A38,
  0xDF4924,
  0xCB350E,
  0xB72F0B,
  0xE97B60,
  0xF3B6A5,
  0xED957F,
  0xE8775C,
  0xE4613F,
  0xCE3C16,
  0xA42808,
  0xE77155,
  0xEE9D89,
  0xEE9B86,
  0xE67258,
  0xE35D3D,
  0xCB4A2B,
  0xA6361A,
  0xE25330,
  0xE56849,
  0xE7765E,
  0xE45B33,
  0xE64D1C,
  0xD14822,
  0xAB3415,
  0xDC380E,
  0xDF461F,
  0xE25A39,
  0xE86236,
  0xEB4205,
  0xD02E00,
  0xAA2200,
  0xC62E08,
  0xC9320A,
  0xC74121,
  0xCD421C,
  0xD13101,
  0xBC2802,
  0x982004,
  0xB42905,
  0xA22403,
  0xA22E11,
  0xA92F0F,
  0xAB2400,
  0x992002,
  0x992003,
];
