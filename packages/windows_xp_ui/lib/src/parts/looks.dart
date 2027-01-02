import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/painting.dart'
    show Axis, AxisDirection, axisDirectionIsReversed, axisDirectionToAxis;

import '../grid/canvas.dart';
import '../grid/sign.dart';
import '../grid/surface.dart';
import '../theme/colors.dart';
import 'near.dart';

const WinXpInset _none = (start: 0, top: 0, end: 0, bottom: 0);

/// The light beside a dark line, which makes a groove or a ridge of the two.
Color winXpLight(WinXpColors c) =>
    c.isDark ? Color.lerp(c.face, c.text, .12)! : const Color(0xFFFFFFFF);

/// What a button shows round its text.
enum WinXpRing {
  /// Nothing.
  none,

  /// That Enter presses it, or that it has the focus.
  accent,

  /// That the pointer is over it.
  hover,
}

/// The line of a push button, its face, and the [ring] in it. The outermost
/// pixel is the soft light round the button. One that is [chosen] stays pressed.
WinXpSurface winXpButtonLook(
  WinXpColors c, {
  WinXpRing ring = WinXpRing.none,
  bool pressed = false,
  bool chosen = false,
  bool disabled = false,
  Color? surface,
}) {
  if (disabled) {
    return WinXpSurface([
      WinXpLayer.inside(WinXpShade.plain(c.disabledLine), 1, radius: _round),
      WinXpLayer.inside(
        WinXpShade.plain(c.disabledButton),
        2,
        radius: _round - 1,
      ),
    ]);
  }
  const dark = Color(0x123C2D00), side = Color(0x0F3C2D00);
  final end = Color(c.isDark ? 0x0AFFFFFF : 0x36FFFFFF);
  final foot = Color(c.isDark ? 0x17FFFFFF : 0xA1FFFFFF);
  final face = surface ?? c.button;
  final lines = switch (ring) {
    WinXpRing.none => null,
    WinXpRing.accent => winXpNearRows(c.accent, 0xA2C0ED, const {
      0: 0xCEE7FF,
      1: 0xBCD4F6,
      -2: 0x89ADE4,
      -1: 0x6982EE,
    }),
    WinXpRing.hover => winXpNearRows(c.hover, 0xF8B330, const {
      0: 0xFFF0CF,
      1: 0xFDD889,
      -2: 0xF8B330,
      -1: 0xE59700,
    }),
  };
  return WinXpSurface([
    WinXpLayer(
      WinXpShade.grid(
        columns: const [0, 1, -2, -1],
        rows: const [0, 1, -2, -1],
        colors: [
          dark, dark, dark, dark, //
          side, side, end, end,
          side, side, end, end,
          foot, foot, foot, foot,
        ],
      ),
      radius: _round + 1,
    ),
    WinXpLayer.inside(WinXpShade.plain(c.buttonLine), 1, radius: _round),
    WinXpLayer.inside(
      chosen && !pressed
          ? WinXpShade.rows(
              c.isDark
                  ? winXpNearRows(face, 0x434855, const {
                      0: 0x171A21,
                      4: 0x20242D,
                      -1: 0x262B35,
                    })
                  : winXpNearRows(face, 0xF4F4F0, const {
                      0: 0xCDCABD,
                      3: 0xDCDACE,
                      8: 0xE3E1D6,
                      -1: 0xEEECE3,
                    }),
            )
          : pressed
          ? WinXpShade.rows(
              winXpNearRows(face, 0xF4F4F0, const {
                0: 0xCDCAC3,
                1: 0xD8D6CF,
                3: 0xE3E3DB,
                -3: 0xE5E5DE,
                -1: 0xF2F2F1,
              }),
            )
          : WinXpShade.grid(
              columns: const [0, -4, -3, -2, -1],
              rows: const [0, 1, 5, -4, -3, -2, -1],
              colors: winXpNearAll(face, 0xF4F4F0, _buttonFace),
            ),
      2,
      radius: _round - 1,
    ),
    if (lines != null && !pressed)
      WinXpLayer.inside(WinXpShade.rows(lines), 2, radius: _round - 1, line: 2),
    if (ring == WinXpRing.accent && !pressed)
      _Corners(
        WinXpShade.plain(c.buttonLine.withValues(alpha: .7)),
        inset: const (start: 2, top: 2, end: 2, bottom: 2),
      ),
  ]);
}

// The pixel in each corner inside the line, which is darker where a pixel is
// one dot of the screen.
class _Corners extends WinXpLayer {
  const _Corners(super.shade, {required super.inset});

  @override
  double get reach => 1;

  @override
  double cover(double x, double y, int w, int h, int steps) =>
      steps == 1 && math.min(x, w - x) == .5 && math.min(y, h - y) == .5
      ? 1
      : 0;
}

const double _round = 3.2;

const List<int> _buttonFace = [
  0xFFFFFF, 0xFFFFFF, 0xFFFFFF, 0xFAF8F6, 0xF5F1EC, //
  0xFEFEFE, 0xFEFEFE, 0xFDFDFC, 0xF9F7F5, 0xF4F0EB,
  0xF6F6F3, 0xF6F6F3, 0xF6F6F2, 0xF1EFEB, 0xECE8E1,
  0xF0F0EA, 0xF0F0EA, 0xF0F0E9, 0xEBE9E2, 0xE6E2D8,
  0xECEBE6, 0xECEBE6, 0xECEBE5, 0xE7E4DE, 0xE2DDD4,
  0xE2DFD6, 0xE2DFD6, 0xE2DFD5, 0xDED9CE, 0xDAD2C6,
  0xD6D0C5, 0xD6D0C5, 0xD6D0C4, 0xD3CBBF, 0xCFC5B7,
];

/// Draws the box of a field over the whole [canvas]. Its last [button] pixels
/// belong to the button that opens its list.
void winXpFieldBox(
  WinXpCanvas canvas,
  WinXpColors c, {
  int button = 0,
  bool disabled = false,
  Color? surface,
}) {
  final w = canvas.width, h = canvas.height, text = w - button;
  canvas
    ..outline(0, 0, w, h, disabled ? c.disabledLine : c.fieldLine)
    ..rect(1, 1, w - 2, h - 2, disabled ? c.field : surface ?? c.field);
  if (disabled) {
    canvas
      ..outline(1, 1, text - 2, h - 2, c.disabledButton)
      ..rect(3, 3, text - 6, h - 6, surface ?? c.face);
  }
}

/// The face of a checkbox or of a radio button: a field with a shadow in the
/// corner that the light comes from.
WinXpShade winXpBoxShade(
  WinXpColors c, {
  required bool pressed,
  Color? surface,
}) {
  final parts = pressed
      ? const [0xB0B0A7, 0xB7B7AE, 0xBFBFB6, 0xC8C7BD, 0xD0CFC3, 0xD7D6C9]
      : const [
          0xE0E0DA, 0xE3E3DF, 0xEAEAE6, 0xF1F1EF, 0xF7F7F6, 0xFCFCFB, //
          0xFFFFFF, 0xFFFFFF,
        ];
  // In dark mode a field has no room below it for the shadow.
  final ground = surface ?? c.field;
  return WinXpShade.diagonal(
    winXpNearAll(
      c.isDark ? Color.lerp(ground, c.text, .08)! : ground,
      0xFFFFFF,
      parts,
    ),
  );
}

/// The box of a checkbox, with a smaller one in it when it [isMixed].
WinXpSurface winXpTickBoxLook(
  WinXpColors c, {
  bool isMixed = false,
  bool hovered = false,
  bool pressed = false,
  bool disabled = false,
  Color? surface,
  Color? ink,
}) {
  return WinXpSurface([
    WinXpLayer(WinXpShade.plain(disabled ? c.disabledLine : c.boxLine)),
    WinXpLayer.inside(
      disabled
          ? WinXpShade.plain(surface ?? c.field)
          : winXpBoxShade(c, pressed: pressed, surface: surface),
      1,
    ),
    if (hovered && !pressed && !disabled)
      WinXpLayer.inside(_hoverShade(c), 1, line: 2),
    if (isMixed)
      WinXpLayer.inside(
        WinXpShade.plain(ink ?? (disabled ? c.disabledLine : c.mark)),
        3,
      ),
  ]);
}

/// The tick of a checkbox, on a surface of the size of its box.
WinXpSurface winXpTickSign(Color color) => WinXpSurface([
  WinXpSign(WinXpShade.plain(color), bitmap: _tick, corners: _tickCorners),
]);

/// The colour of a tick that stands on a button, where it needs to be darker.
Color winXpTickOnFace(WinXpColors c) =>
    c.isDark ? c.mark : winXpNear(c.mark, 0x21A121, 0x178A17);

WinXpShade _hoverShade(WinXpColors c) => WinXpShade.diagonal(
  winXpNearAll(c.hover, 0xF8B330, const [0xFFF0CF, 0xFDD889, 0xF8B330]),
);

const List<String> _tick = [
  '',
  '',
  '',
  '.........#',
  '........##',
  '...#...###',
  '...##.###.',
  '...#####..',
  '....###...',
  '.....#....',
];

const List<(double, double)> _tickCorners = [
  (3, 5),
  (5.5, 7.5),
  (10, 3),
  (10, 6),
  (5.5, 10.5),
  (3, 8),
];

/// A radio button.
WinXpSurface winXpRadioLook(
  WinXpColors c, {
  bool chosen = false,
  bool hovered = false,
  bool pressed = false,
  bool disabled = false,
  Color? surface,
  Color? dot,
}) {
  final mark = dot ?? (disabled ? c.disabledLine : c.mark);
  return WinXpSurface([
    WinXpLayer.inside(
      disabled
          ? WinXpShade.plain(surface ?? c.field)
          : winXpBoxShade(c, pressed: pressed, surface: surface),
      1,
      radius: 5.5,
    ),
    if (hovered && !pressed && !disabled)
      WinXpLayer.inside(_hoverShade(c), 1, radius: 5.5, line: 2),
    _Round(
      WinXpShade.plain(
        disabled ? c.disabledLine : winXpNear(c.boxLine, 0x1C5180, 0x215582),
      ),
      inset: _none,
      radius: 6.5,
      line: 1,
      covers: _ringCovers,
    ),
    if (chosen)
      _Round(
        disabled
            ? WinXpShade.plain(mark)
            : WinXpShade.grid(
                columns: const [1, 2, 3],
                rows: const [1, 2, 3],
                colors: winXpNearAll(mark, 0x21A121, const [
                  0x55D551, 0x43C33F, 0x29A826, //
                  0x42C33F, 0x38B935, 0x21A121,
                  0x2AA827, 0x22A220, 0x139210,
                ]),
              ),
        inset: (start: 4, top: 4, end: 4, bottom: 4),
        radius: 2.5,
        covers: _dotCovers,
      ),
  ]);
}

// How much of each pixel a small circle covers where a pixel is one dot of the
// screen: from its middle outwards, along one side and then the other.
class _Round extends WinXpLayer {
  const _Round(
    super.shade, {
    required super.inset,
    required super.radius,
    super.line,
    required this.covers,
  });

  final List<List<double>> covers;

  @override
  double cover(double x, double y, int w, int h, int steps) {
    final i = (x - w / 2).abs().round(), j = (y - h / 2).abs().round();
    return steps == 1 && math.max(i, j) < covers.length
        ? covers[math.max(i, j)][math.min(i, j)]
        : super.cover(x, y, w, h, steps);
  }
}

const List<List<double>> _ringCovers = [
  [0],
  [0, 0],
  [0, 0, 0],
  [0, 0, 0, 0],
  [0, 0, 0, .3, .75],
  [.03, .28, .67, 1, .31, 0],
  [.985, .73, .385, .11, 0, 0, 0],
];

const List<List<double>> _dotCovers = [
  [1],
  [1, 1],
  [.94, .43, 0],
];

/// The button that opens the list of a field.
WinXpSurface winXpArrowLook(
  WinXpColors c, {
  bool hovered = false,
  bool pressed = false,
  bool disabled = false,
}) => WinXpSurface([
  WinXpLayer(
    _arrowShade(
      c,
      disabled ? _arrowOff : _arrow,
      const [0, 1, 7, -2, -1],
      const [0, 1, 8, -2, -1],
      hovered: hovered,
      pressed: pressed,
      disabled: disabled,
    ),
  ),
]);

/// One of the two small buttons of a number field: the upper one, or the one
/// below it.
WinXpSurface winXpStepLook(
  WinXpColors c, {
  required bool up,
  bool hovered = false,
  bool pressed = false,
  bool disabled = false,
}) => WinXpSurface([
  WinXpLayer(
    _arrowShade(
      c,
      disabled ? _arrowOff : (up ? _stepUp : _stepDown),
      const [0, 1, 7, -2, -1],
      disabled ? const [0, 1, 4, -2, -1] : const [0, 1, 4, -2, -1],
      hovered: hovered,
      pressed: pressed,
      disabled: disabled,
    ),
  ),
]);

WinXpShade _arrowShade(
  WinXpColors c,
  List<int> parts,
  List<int> columns,
  List<int> rows, {
  required bool hovered,
  required bool pressed,
  required bool disabled,
}) {
  return _faceShade(
    c,
    disabled ? c.disabledButton : c.arrowButton,
    disabled ? 0xF5F4EA : 0xC6D5FC,
    parts,
    columns,
    rows,
    hovered: hovered,
    pressed: pressed,
  );
}

WinXpShade _faceShade(
  WinXpColors c,
  Color color,
  int own,
  List<int> parts,
  List<int> columns,
  List<int> rows, {
  required bool hovered,
  required bool pressed,
}) {
  Color state(Color color) => pressed
      ? Color.lerp(color, c.arrow, .28)!
      : hovered
      ? Color.lerp(color, const Color(0xFFFFFFFF), c.isDark ? .16 : .42)!
      : color;
  return WinXpShade.grid(
    columns: columns,
    rows: rows,
    colors: [for (final part in winXpNearAll(color, own, parts)) state(part)],
  );
}

const List<int> _arrow = [
  0xE6EEFC, 0xCDDCFB, 0xB9CBF5, 0xB1C6F5, 0xDCE6F9, //
  0xCEDCFA, 0xDAE7FD, 0xC9D7FC, 0xBDCEFB, 0xBBCBF3,
  0xB6C9F6, 0xCBD8FC, 0xBDD1FC, 0xB5CCFC, 0xBACCF4,
  0xAAC1F5, 0xBBCDFB, 0xBED4FC, 0xAACBF9, 0xAFC5F3,
  0xDBE3F8, 0xB9C8F1, 0xB7C9F4, 0xAFC6F3, 0xD9E3F6,
];

const List<int> _stepUp = [
  0xE6EEFC, 0xCDDAFA, 0xB9CBF6, 0xB2C6F5, 0xDCE5F9, //
  0xD1DEFC, 0xDEE9FE, 0xCDDBFD, 0xBFD0FA, 0xBACAF3,
  0xB7CAF5, 0xCAD8FB, 0xBBCFFB, 0xB5CCFB, 0xBACCF3,
  0xB7CAF5, 0xC9D7FB, 0xBDD1FB, 0xB4CDFB, 0xB9CBF3,
  0xB7CAF5, 0xCAD7FB, 0xBCD1FB, 0xB4CDFB, 0xB9CBF3,
];

const List<int> _stepDown = [
  0xB8CBF7, 0xCDDAFD, 0xBCD1FB, 0xBED1FC, 0xBACBF4, //
  0xB7CAF5, 0xCAD7FB, 0xB9CFFB, 0xBAD0FB, 0xB9CBF3,
  0xB9CBF6, 0xCAD8FC, 0xC4D7FC, 0xBBCFFC, 0xBACBF4,
  0xABC1F4, 0xBACCF9, 0xB9CFFB, 0xB1CAF8, 0xAFC4F2,
  0xDBE3F8, 0xB9C8F1, 0xB6C9F4, 0xB3C6F2, 0xD9E3F6,
];

const List<int> _arrowOff = [
  0xF7F7F4, 0xEFEFE8, 0xEBEBE3, 0xE4E4DA, 0xF3F3EE, //
  0xEEEEE8, 0xF5F5F1, 0xF1F1EC, 0xECECE5, 0xE7E7DF,
  0xE8E8DF, 0xF1F1EB, 0xEEEEE7, 0xEAEAE2, 0xE6E6DC,
  0xE3E3D8, 0xEDEDE6, 0xEBEBE3, 0xE8E8DF, 0xE5E5DA,
  0xF2F2ED, 0xE6E6DC, 0xE6E6DC, 0xE5E5DB, 0xF1F1EB,
];

/// The arrow of a field that opens a list, 9 by 6 pixels.
WinXpSurface winXpArrowSign(Color color) =>
    winXpBarSign(color, AxisDirection.down);

/// The arrows of a number field, 7 by 4 pixels.
WinXpSurface winXpStepSign(Color color, {required bool up}) => WinXpSurface([
  WinXpSign(
    WinXpShade.plain(color),
    bitmap: up ? _up : [..._up.reversed],
    corners: up ? _upCorners : [for (final (x, y) in _upCorners) (x, 4 - y)],
  ),
]);

const List<String> _up = ['...#...', '..###..', '.#####.', '###.###'];

const List<(double, double)> _upCorners = [
  (3.5, 0),
  (0, 3.5),
  (.5, 4),
  (3, 4),
  (3.5, 3.5),
  (4, 4),
  (6.5, 4),
  (7, 3.5),
];

/// The way in which the thumb of a scroll bar moves, drawn from the top or
/// from the start side.
WinXpSurface winXpTrackLook(
  WinXpColors c, {
  required Axis axis,
  bool pressed = false,
}) {
  final shade = WinXpShade.columns(
    winXpNearRows(
      c.track,
      0xF3F1EC,
      const {
        0: 0xEEEDE5,
        1: 0xF3F1EC,
        2: 0xF4F1EC,
        6: 0xF7F7F3,
        9: 0xFBFBF8,
        13: 0xFEFEFB,
        -2: 0xFEFEFB,
        -1: 0xEEEDE5,
      }.map((column, own) => MapEntry(column, pressed ? own - 0x202018 : own)),
    ),
  );
  return WinXpSurface([
    WinXpLayer(axis == Axis.vertical ? shade : _turned(shade)),
  ]);
}

/// A button of a scroll bar, or its thumb, with the line below it. The first
/// pixel of the bar isn't part of it.
WinXpSurface winXpBarBoxLook(
  WinXpColors c, {
  required Axis axis,
  bool isThumb = false,
  bool hovered = false,
  bool pressed = false,
  bool disabled = false,
  Color? surface,
}) {
  final own = disabled ? 0xF5F4EA : 0xC6D5FC;
  final color = disabled ? c.disabledButton : surface ?? c.arrowButton;
  final line = winXpNear(c.track, 0xF3F1EC, 0xEEEDE5);
  // A thumb that moves sideways is the other one, turned.
  final turns = isThumb && axis == Axis.horizontal;
  final foot = disabled ? _footOff : (isThumb ? _thumbFoot : _foot);
  final side = disabled ? _sideOff : (isThumb ? _thumbSide : _side);
  final white = c.isDark
      ? Color.lerp(c.track, color, .3)!
      : const Color(0xFFFFFFFF);
  Color edge(int column, int row) {
    if (column == -1 && !side.containsKey(row)) return line;
    if (row == -1) return winXpNear(color, own, foot[column]!);
    if (column == -1) return winXpNear(color, own, side[row]!);
    if (row != -2 || column != 0 && column != -2) return white;
    final corner = column == 0
        ? (disabled
              ? 0xCFCFBC
              : isThumb
              ? 0x5784C5
              : 0x9BB7D7)
        : (disabled ? 0xC1C1AC : 0x789DD4);
    return winXpNear(color, own, corner);
  }

  final columns = [...foot.keys, -1], rows = [0, ...side.keys, -2, -1];
  final shadow = WinXpShade.grid(
    columns: columns,
    rows: rows,
    colors: [
      for (final row in rows)
        for (final column in columns) edge(column, row),
    ],
  );
  final face = isThumb && !disabled
      ? _faceShade(
          c,
          color,
          own,
          _thumbFace,
          const [0, 1, 2, 7, 10, -2, -1],
          const [0, 1, 2, -2, -1],
          hovered: hovered,
          pressed: pressed,
        )
      : _faceShade(
          c,
          color,
          own,
          disabled ? _barOff : _barButton,
          const [0, 1, 7, -2, -1],
          const [0, 1, 8, -2, -1],
          hovered: hovered,
          pressed: pressed,
        );
  return WinXpSurface([
    WinXpLayer(turns ? _turned(shadow) : shadow),
    WinXpLayer(
      WinXpShade.plain(white),
      inset: const (start: 0, top: 0, end: 1, bottom: 1),
      radius: 2,
    ),
    WinXpLayer(
      turns ? _turned(face) : face,
      inset: const (start: 1, top: 1, end: 2, bottom: 2),
    ),
  ]);
}

// The line below a box of a scroll bar, by its columns, and the one at its end,
// by its rows.
const Map<int, int> _foot = {
  0: 0xEDF1F3, 1: 0xAAC0E1, 2: 0x94B1D9, 3: 0x88A7D8, 5: 0x7DA0D4, //
  7: 0x7C9FD3, -5: 0x7DA0D4, -4: 0x82A4D6, -3: 0x94B0DD, -2: 0xECF2F7,
};
const Map<int, int> _side = {
  1: 0xDFE2E1, 2: 0xCFD7DD, 3: 0xBDCBDA, 4: 0xB1C2D5, 5: 0xA8BBD4, //
  7: 0xA0B5D3, 9: 0x9FB5D2, -4: 0xA0B5D3, -3: 0xAEC0D6,
};
const Map<int, int> _thumbFoot = {
  0: 0xEDF1F3, 1: 0x94AFD9, 2: 0x83A4D3, 4: 0x7C9FD3, -6: 0x7C9FD3, //
  -5: 0x7EA1D5, -4: 0x85A4D5, -3: 0x94B0DD, -2: 0xECF2F7,
};
const Map<int, int> _thumbSide = {
  1: 0xE7E7E3, 2: 0xC6D1DC, 3: 0x9FB5D2, -4: 0x9FB5D2, -3: 0xB6C4D7, //
};
const Map<int, int> _footOff = {
  0: 0xF3F3EE, 1: 0xD7D7C8, 2: 0xCCCCBA, 3: 0xC9C9B6, 5: 0xC4C4AF, //
  7: 0xC4C4AF, -5: 0xC4C4B0, -4: 0xC6C6B3, -3: 0xD0D0BF, -2: 0xF5F5F1,
};
const Map<int, int> _sideOff = {
  1: 0xE5E5DB, 2: 0xDFDFD2, 3: 0xD8D8C9, 4: 0xD3D3C2, 5: 0xCFCFBE, //
  7: 0xCCCCBA, 9: 0xCCCCB9, -4: 0xCCCCBA, -3: 0xD2D2C1,
};

const List<int> _barButton = [
  0xE6EEFC, 0xCDDBFA, 0xB7CAF5, 0xB1C6F5, 0xDCE6F9, //
  0xCDDBFA, 0xDCE7FD, 0xC6D5FC, 0xBECEFB, 0xBCCBF3,
  0xB2C6F5, 0xC7D5FC, 0xBAD1FC, 0xB3CCFB, 0xB7CAF4,
  0xAAC0F4, 0xBCCDFB, 0xB9D2FB, 0xAAC8F8, 0xAFC4F3,
  0xDBE3F8, 0xB9C8F1, 0xB6C9F4, 0xAFC5F3, 0xD9E3F6,
];

const List<int> _thumbFace = [
  0xE6EEFC, 0xD0DFFC, 0xC8D5F8, 0xBBCDF6, 0xB5C8F5, 0xAFC5F4, 0xDCE6F9, //
  0xD0DFFC, 0xE1EAFE, 0xD7E4FD, 0xCFDCFD, 0xC4D5FC, 0xBCCEFA, 0xB9C9F3,
  0xB7CAF5, 0xC8D6FB, 0xC8D7FB, 0xC3D4FD, 0xB6CFFB, 0xB6CDFB, 0xB8CBF3,
  0xB6CAF6, 0xC7D6FC, 0xC9D7FC, 0xC3D5FC, 0xB6CFFC, 0xB7CDFB, 0xB8CAF3,
  0xDBE3F8, 0xB7C6F1, 0xB9C9F3, 0xB9C9F3, 0xB1C7F4, 0xB0C4F2, 0xD9E3F6,
];

const List<int> _barOff = [
  0xF7F7F4, 0xF0F0EA, 0xE8E8E0, 0xE4E4DA, 0xF3F3EE, //
  0xF0F0EA, 0xF6F6F2, 0xF0F0EB, 0xECECE5, 0xE6E6DD,
  0xE6E6DD, 0xF0F0EA, 0xEDEDE6, 0xEBEBE3, 0xE7E7DE,
  0xE2E2D7, 0xECECE4, 0xEBEBE3, 0xE7E7DE, 0xE4E4D9,
  0xF2F2ED, 0xE6E6DC, 0xE6E6DC, 0xE4E4DA, 0xF1F1EB,
];

/// The lines on the thumb of a scroll bar, [length] pixels long: a light one and
/// a dark one, four times.
List<(WinXpArea, Color)> winXpGrip(
  WinXpColors c,
  Axis axis,
  int from,
  int length, {
  Color? surface,
}) {
  final color = surface ?? c.arrowButton;
  final light = winXpNear(color, 0xC6D5FC, 0xEEF4FE);
  final dark = winXpNear(color, 0xC6D5FC, 0x8CB0F8);
  final first = from + (length - 8) ~/ 2;
  return [
    for (var i = 0; i < 8; i++)
      (
        axis == Axis.vertical
            ? (x: 5 + i % 2, y: first + i, w: 6, h: 1)
            : (x: first + i, y: 5 + i % 2, w: 1, h: 6),
        i.isEven ? light : dark,
      ),
  ];
}

/// The arrow of a scroll bar that points to [direction], 9 by 6 pixels, or 6 by
/// 9.
WinXpSurface winXpBarSign(Color color, AxisDirection direction) {
  final turns = axisDirectionToAxis(direction) == Axis.horizontal;
  final flips = axisDirectionIsReversed(direction);
  final rows = flips ? [..._open.reversed] : _open;
  return WinXpSurface([
    WinXpSign(
      WinXpShade.plain(color),
      bitmap: turns
          ? [
              for (var x = 0; x < 9; x++)
                [for (final row in rows) row[x]].join(),
            ]
          : rows,
      corners: [
        for (final (x, y) in _openCorners)
          turns ? (flips ? 6 - y : y, x) : (x, flips ? 6 - y : y),
      ],
    ),
  ]);
}

const List<String> _open = [
  '.#.....#.',
  '###...###',
  '.###.###.',
  '..#####..',
  '...###...',
  '....#....',
];

const List<(double, double)> _openCorners = [
  (1.5, 0),
  (0, 1.5),
  (4.5, 6),
  (9, 1.5),
  (7.5, 0),
  (4.5, 3),
];

// The same colours with the columns as rows.
WinXpShade _turned(WinXpShade shade) {
  final n = shade.columns.length;
  return WinXpShade.grid(
    columns: shade.rows,
    rows: shade.columns,
    colors: [
      for (var column = 0; column < n; column++)
        for (var row = 0; row < shade.rows.length; row++)
          shade.colors[row * n + column],
    ],
  );
}

/// The bar with the menus: lighter at the start side, with two lines at its foot.
WinXpSurface winXpMenuBarLook(WinXpColors c) {
  final foot = winXpNear(c.face, 0xECE9D8, 0xD8D2BD);
  final light = winXpLight(c);
  return WinXpSurface([
    WinXpLayer(
      WinXpShade.grid(
        columns: const [0, -1],
        rows: const [0, -3, -2, -1],
        colors: [
          ...winXpNearAll(c.face, 0xECE9D8, const [
            0xF3F5F7, 0xEFEBDA, //
            0xF3F5F7, 0xEFEBDA,
          ]),
          foot, foot, light, light, //
        ],
      ),
    ),
  ]);
}

/// The shadow of a menu on the page, [winXpShadowReach] pixels beyond the
/// foot and the end side of the menu.
WinXpSurface winXpMenuShadow() => _menuShadow;

final WinXpSurface _menuShadow = WinXpSurface([
  _Shadow(WinXpShade.plain(const Color(0x66000000))),
]);

/// How far the shadow of a menu reaches, in pixels.
const int winXpShadowReach = 4;

class _Shadow extends WinXpLayer {
  const _Shadow(super.shade);

  @override
  double get reach => winXpShadowReach + 2;

  @override
  bool get isSoft => true;

  @override
  double cover(double x, double y, int w, int h, int steps) =>
      _along(x, w) * _along(y, h);

  // It begins a little way from the corner at the start, and fades out.
  static double _along(double at, int length) =>
      (math.min(at - 2, length - at) / winXpShadowReach).clamp(0.0, 1.0);
}

/// The dot of a chosen row in a menu, 6 by 6 pixels.
WinXpSurface winXpMenuDot(Color color) =>
    WinXpSurface([WinXpLayer(WinXpShade.plain(color), radius: 3)]);

/// The arrow of a row with a submenu, 4 by 7 pixels, or with [isBack] the one to
/// the other side.
WinXpSurface winXpSubmenuSign(Color color, {bool isBack = false}) =>
    WinXpSurface([
      WinXpSign(
        WinXpShade.plain(color),
        bitmap: isBack
            ? const ['...#', '..##', '.###', '####', '.###', '..##', '...#']
            : const ['#...', '##..', '###.', '####', '###.', '##..', '#...'],
        corners: isBack
            ? const [(4, 0), (4, 7), (0, 3.5)]
            : const [(0, 0), (4, 3.5), (0, 7)],
      ),
    ]);

/// The bar with the tools: lighter at the top at the start side, with a soft
/// shadow at its foot.
WinXpSurface winXpToolbarLook(WinXpColors c) => WinXpSurface([
  WinXpLayer(
    WinXpShade.grid(
      columns: const [0, -1],
      rows: const [0, -5, -4, -3, -2, -1],
      colors: winXpNearAll(c.face, 0xECE9D8, const [
        0xF3F5F4, 0xEEEAD6, //
        0xEEEEE7, 0xEAE6D0,
        0xEDECE5, 0xE9E5CF,
        0xE8E8DE, 0xE6E2CC,
        0xE1E0D2, 0xDDDAC3,
        0xCDCABB, 0xCDCABB,
      ]),
    ),
  ),
]);

/// The line between two groups of a tool bar.
Color winXpToolLine(WinXpColors c) => winXpNear(c.face, 0xECE9D8, 0xCAC6AF);

/// A button on a tool bar: one that is [chosen], or that is pressed or under the
/// pointer.
WinXpSurface winXpToolLook(
  WinXpColors c, {
  bool chosen = false,
  bool pressed = false,
  Color? surface,
}) => WinXpSurface([
  WinXpLayer(
    WinXpShade.plain(
      chosen
          ? winXpNear(c.fieldLine, 0x7F9DB9, 0x7A98AF)
          : winXpNear(c.disabledLine, 0xC9C7BA, 0xCECEC3),
    ),
    radius: 3.7,
  ),
  WinXpLayer.inside(
    surface != null
        ? WinXpShade.plain(surface)
        : chosen
        ? WinXpShade.plain(c.field)
        : WinXpShade.rows(
            winXpNearRows(
              c.button,
              0xF4F4F0,
              pressed
                  ? const {0: 0xDEDDD3, 2: 0xE4E3DB, -1: 0xE9E8E1}
                  : const {0: 0xFDFDFC, -6: 0xF3F3EF, -1: 0xE9E8E1},
            ),
          ),
    1,
    radius: 2.4,
  ),
]);

/// The names of the columns above a list: [hovered] for one under the pointer.
WinXpSurface winXpHeadLook(
  WinXpColors c, {
  bool hovered = false,
  bool pressed = false,
}) {
  final foot = hovered && !pressed
      ? winXpNearRows(c.hover, 0xF8B330, const {
          -3: 0xF8B330,
          -2: 0xF2A722,
          -1: 0xE49A1E,
        })
      : winXpNearRows(c.face, 0xECE9D8, const {
          -3: 0xE2DECD,
          -2: 0xD6D2C2,
          -1: 0xCBC7B8,
        });
  final ground = pressed
      ? 0xDEDBCC
      : hovered
      ? 0xFAF9F4
      : 0xEBEADB;
  final middle = winXpNear(c.face, 0xECE9D8, ground);
  return WinXpSurface([
    WinXpLayer(WinXpShade.rows({0: middle, -4: middle, ...foot})),
  ]);
}

/// The line between two columns, and the light beside it.
(Color, Color) winXpColumnLines(WinXpColors c) =>
    (winXpNear(c.face, 0xECE9D8, 0xC7C5B2), winXpLight(c));

/// The ground of the column that the rows are sorted by.
Color winXpSortedGround(Color field) => winXpNear(field, 0xFFFFFF, 0xF7F7F7);

/// The triangle beside the name of that column, 9 by 5 pixels.
WinXpSurface winXpSortSign(Color color, {required bool ascending}) =>
    WinXpSurface([
      WinXpSign(
        WinXpShade.plain(color),
        bitmap: ascending ? _sorted : [..._sorted.reversed],
        corners: ascending
            ? const [(4.5, 0), (9, 5), (0, 5)]
            : const [(0, 0), (9, 0), (4.5, 5)],
      ),
    ]);

const List<String> _sorted = [
  '....#....',
  '...###...',
  '..#####..',
  '.#######.',
  '#########',
];

/// The box that opens an item of a tree, 9 by 9 pixels, with its plus or minus.
WinXpSurface winXpTreeBoxLook(WinXpColors c, {required bool isOpen}) =>
    WinXpSurface([
      WinXpLayer(
        WinXpShade.plain(winXpNear(c.fieldLine, 0x7F9DB9, 0x7898B5)),
        radius: 1.3,
      ),
      WinXpLayer.inside(
        WinXpShade.grid(
          columns: const [0, 1, 4, 5, 6],
          rows: const [0, 1, 2, 4, 5, 6],
          colors: winXpNearAll(c.field, 0xFFFFFF, const [
            0xFFFFFF, 0xFFFFFF, 0xFFFFFF, 0xFFFFFF, 0xFFFFFF, //
            0xFCFCFB, 0xFDFDFB, 0xFCFCFB, 0xFCFCFA, 0xF7F6F3,
            0xF7F7F5, 0xF7F7F5, 0xF6F6F4, 0xF1F0EB, 0xE5E1DA,
            0xF2F2EE, 0xF0F0EC, 0xEAE9E3, 0xE3E0D9, 0xDBD6CC,
            0xE4E1D9, 0xDCD8CF, 0xD6D1C6, 0xD2CCC0, 0xCFC8BB,
            0xD2CCBF, 0xC6BEAE, 0xC1B8A7, 0xC0B7A6, 0xC3BAAA,
          ]),
        ),
        1,
      ),
      WinXpLayer(
        WinXpShade.plain(c.fieldText),
        inset: const (start: 2, top: 4, end: 2, bottom: 4),
      ),
      if (!isOpen)
        WinXpLayer(
          WinXpShade.plain(c.fieldText),
          inset: const (start: 4, top: 2, end: 4, bottom: 2),
        ),
    ]);

/// The line at the foot of a window that says what goes on: a little lighter at
/// the start side.
WinXpSurface winXpStatusLook(WinXpColors c) => WinXpSurface([
  WinXpLayer(
    WinXpShade.grid(
      columns: const [0, 50],
      rows: const [0, 1, 2, 3, 4, 5, -10, -9, -7, -6, -5, -4, -3, -2, -1],
      colors: winXpNearAll(c.face, 0xECE9D8, const [
        0x9A988A, 0x959385, //
        0xCBCCC9, 0xBFBDB0,
        0xDEDFDA, 0xD7D4C5,
        0xE9EAE6, 0xE8E5D4,
        0xEFF0EB, 0xEEEBD9,
        0xEFEFE8, 0xECE9D8,
        0xEFEFE8, 0xECE9D8,
        0xEDEDE6, 0xEBE8D6,
        0xECECE3, 0xEBE8D4,
        0xEBEAE2, 0xEAE6D3,
        0xE9E9DC, 0xE7E4D1,
        0xE5E3D6, 0xE3E1CD,
        0xDFDED0, 0xDDDBC7,
        0xDBD9CA, 0xD9D6C0,
        0xDFDDCF, 0xDFDCCA,
      ]),
    ),
  ),
]);

/// The dots at the corner by which a window is made larger.
Color winXpGripDot(WinXpColors c) => winXpNear(c.face, 0xECE9D8, 0xB8B4A2);

/// A progress bar with [blocks] of them done, from the one that is [first].
WinXpSurface winXpProgressLook(
  WinXpColors c, {
  required int blocks,
  int first = 0,
  Color? surface,
  Color? ink,
}) => WinXpSurface([
  WinXpLayer(
    WinXpShade.plain(winXpNear(c.disabledText, 0xA1A192, 0x686868)),
    radius: 4,
  ),
  WinXpLayer.inside(
    WinXpShade.rows(
      winXpNearRows(surface ?? c.field, 0xFFFFFF, const {
        0: 0xD2D2D2,
        1: 0xEEEEEE,
        2: 0xFFFFFF,
      }),
    ),
    1,
    radius: 3,
  ),
  if (blocks > 0)
    _Blocks(
      WinXpShade.rows(
        winXpNearRows(ink ?? c.progress, 0x2ED330, const {
          0: 0xACEDAD,
          1: 0x7BE47D,
          3: 0x2ED330,
          -3: 0x2ED330,
          -2: 0x76E275,
          -1: 0x8FE791,
        }),
      ),
      first: first,
      count: blocks,
    ),
]);

/// How wide a block of a progress bar is, and how far it is to the next one.
const int winXpBlockWidth = 8, winXpBlockStep = 10;

// A row of blocks. The last one ends with the bar.
class _Blocks extends WinXpLayer {
  const _Blocks(super.shade, {required this.first, required this.count})
    : super(inset: const (start: 3, top: 3, end: 3, bottom: 3));

  final int first, count;

  @override
  double get reach => double.infinity;

  @override
  double cover(double x, double y, int w, int h, int steps) {
    if (x < 0 || y < 0 || x > w || y > h) return 0;
    final block = x ~/ winXpBlockStep;
    return block >= first &&
            block < first + count &&
            x % winXpBlockStep < winXpBlockWidth
        ? 1
        : 0;
  }

  @override
  bool operator ==(Object other) =>
      super == other &&
      other is _Blocks &&
      other.first == first &&
      other.count == count;

  @override
  int get hashCode => Object.hash(super.hashCode, first, count);
}

/// A tab: the chosen one, which is drawn larger than its cell and over the line
/// of the page, or another one, with the pixel between it and the next.
WinXpSurface winXpTabLook(
  WinXpColors c, {
  required bool chosen,
  bool hovered = false,
  Color? surface,
}) {
  if (!chosen) {
    final ground = WinXpShade.plain(winXpNear(c.face, 0xECE9D8, 0xF1EFDF));
    final cap = WinXpShade.rows(_cap(c.hover));
    return WinXpSurface([
      WinXpLayer(ground),
      WinXpLayer(
        hovered
            ? WinXpShade.rows({..._capLine(c.hover), 3: c.tabLine})
            : WinXpShade.plain(c.tabLine),
        inset: (start: 0, top: 0, end: 1, bottom: -4),
        radius: 3.5,
      ),
      WinXpLayer(
        WinXpShade.grid(
          columns: const [0, -4, -3, -2, -1],
          rows: const [0, 1, 5, 15, 16],
          colors: winXpNearAll(surface ?? c.button, 0xF4F4F0, _tabFace),
        ),
        inset: (start: 1, top: 1, end: 2, bottom: 0),
      ),
      WinXpLayer(
        WinXpShade.plain(c.tabLine),
        inset: (start: 0, top: 0, end: 1, bottom: -4),
        radius: 3.5,
        line: 1,
      ),
      if (hovered)
        WinXpLayer(
          cap,
          inset: (start: 1, top: 1, end: 2, bottom: -4),
          radius: 2.5,
        ),
    ]);
  }
  final page = surface ?? c.page;
  return WinXpSurface([
    WinXpLayer(
      WinXpShade.rows({..._capLine(c.hover), 3: c.pageLine}),
      inset: (start: 0, top: 0, end: 0, bottom: -4),
      radius: 3.5,
    ),
    WinXpLayer(
      WinXpShade.rows({..._cap(c.hover), 2: page}),
      inset: (start: 1, top: 1, end: 1, bottom: -4),
      radius: 2.5,
    ),
  ]);
}

Map<int, Color> _capLine(Color color) =>
    winXpNearRows(color, 0xF8B330, const {0: 0xE68B2C, 2: 0xD78A29});

Map<int, Color> _cap(Color color) =>
    winXpNearRows(color, 0xF8B330, const {0: 0xFFC83C, 1: 0xFFC73C});

const List<int> _tabFace = [
  0xFFFFFF, 0xFFFFFF, 0xFFFFFF, 0xFDFDFD, 0xF8F8F6, //
  0xFEFEFE, 0xFEFEFE, 0xFEFEFE, 0xFCFBFA, 0xF5F4F2,
  0xF6F6F3, 0xF6F6F3, 0xF5F5F2, 0xF1F0EB, 0xEBE8E2,
  0xF0F0EA, 0xF0F0EA, 0xEFEEE8, 0xEAE8E1, 0xE4E2D9,
  0xECEBE6, 0xECEBE6, 0xE9E8E1, 0xE4E2DA, 0xE0DDD4,
];

/// The page of a tab, with its soft shadow at the end and at the foot.
WinXpSurface winXpPageLook(WinXpColors c, {Color? surface}) => WinXpSurface([
  for (final (own, parts, inset) in const [
    (0xECE9D8, [0xE3E0D0, 0xE6E4D3, 0xE9E6D5, 0xEBE8D7], 0),
    (0xECE9D8, [0xD0CEBF, 0xD4D1C2, 0xD9D7C7, 0xE3E0D0], 1),
    (0x919B9C, [0x919B9C, 0x919B9C, 0x96A0A0, 0xA0AAAA], 2),
  ])
    WinXpLayer(
      _cornered(own == 0x919B9C ? c.pageLine : c.face, own, parts),
      inset: (start: 0, top: inset == 2 ? 0 : 1, end: inset, bottom: inset),
    ),
  if (surface == null) ...[
    WinXpLayer(
      WinXpShade.plain(c.page),
      inset: (start: 1, top: 1, end: 3, bottom: 3),
    ),
    WinXpLayer(
      WinXpShade.rows({0: c.page, -1: c.pageEnd}),
      inset: (start: 2, top: 2, end: 4, bottom: 4),
    ),
  ] else
    WinXpLayer(
      WinXpShade.plain(surface),
      inset: (start: 1, top: 1, end: 3, bottom: 3),
    ),
]);

// A line that gets lighter in the corner at the foot: its colour, and those of
// the pixels two and one before the corner and in it.
WinXpShade _cornered(Color color, int own, List<int> parts) {
  final [line, near, next, last] = winXpNearAll(color, own, parts);
  return WinXpShade.grid(
    columns: const [-4, -3, -2, -1],
    rows: const [-4, -3, -2, -1],
    colors: [
      line, line, line, line, //
      line, line, line, near,
      line, line, line, next,
      line, near, next, last,
    ],
  );
}

/// The rounded corners of the line round a group, at one of its four corners.
WinXpSurface winXpGroupCorner(
  Color color, {
  required bool start,
  required bool top,
}) => WinXpSurface([
  _GroupLine(
    WinXpShade.plain(color),
    inset: (
      start: start ? 0 : -8,
      top: top ? 0 : -8,
      end: start ? -8 : 0,
      bottom: top ? -8 : 0,
    ),
    radius: 4,
    line: 1,
  ),
]);

// Cut in steps where a pixel is one dot of the screen.
class _GroupLine extends WinXpLayer {
  const _GroupLine(
    super.shade, {
    required super.inset,
    required super.radius,
    required super.line,
  });

  static const List<String> _steps = ['..##', '.##.', '##..', '#...'];

  @override
  double cover(double x, double y, int w, int h, int steps) {
    final i = math.min(x, w - x).floor(), j = math.min(y, h - y).floor();
    if (steps > 1 || i < 0 || j < 0 || i > 3 || j > 3) {
      return super.cover(x, y, w, h, steps);
    }
    return _steps[j][i] == '#' ? 1 : 0;
  }
}

/// The groove that the thumb of a slider runs in, 4 pixels high.
WinXpSurface winXpGrooveLook(WinXpColors c) => WinXpSurface([
  WinXpLayer(
    WinXpShade.grid(
      columns: const [0, 1, 2, -3, -2, -1],
      rows: const [0, 1, 2, 3],
      colors: winXpNearAll(c.face, 0xECE9D8, const [
        0xDDDCD5, 0xC0C0BC, 0x9D9C99, 0x9D9C99, 0xF8F8F4, 0xF5F4EE, //
        0xB2B1AD, 0xCECDC7, 0xF2F1E9, 0xF2F1E9, 0xF7F6F1, 0xFAFAF7,
        0x9C9C99, 0xD6D6D5, 0xF0EDE0, 0xF0EDE0, 0xF7F6F1, 0xFAFAF7,
        0xD4D3CF, 0xC3C2BD, 0xFFFFFF, 0xFFFFFF, 0xF8F8F4, 0xF5F4EE,
      ]),
    ),
  ),
]);

/// The marks below a slider.
Color winXpSliderMark(WinXpColors c) =>
    c.isDark ? c.disabledText : winXpNear(c.face, 0xECE9D8, 0xA1A192);

/// The thumb of a slider, 11 by 21 pixels, which points down at the marks.
WinXpSurface winXpThumbLook(
  WinXpColors c, {
  bool hovered = false,
  bool pressed = false,
  bool disabled = false,
  Color? surface,
}) {
  const body = (start: 1, top: 1, end: 1, bottom: 0);
  if (disabled) {
    final cap = winXpNearAll(c.disabledLine, 0xC9C7BA, const [
      0xD8D5CB, 0xD2D0C6, 0xCAC7BA, //
      0xD3D2C7, 0xCECCC0, 0xC0BEB2,
    ]);
    return WinXpSurface([
      _Thumb(
        WinXpShade.grid(
          columns: const [0, 6, 9, 10],
          rows: const [0, 1, 13, 16],
          colors: winXpNearAll(c.disabledLine, 0xC9C7BA, const [
            0xD6D4C6, 0xD6D4C6, 0xD5D2C4, 0xD1CEBF, //
            0xD6D4C6, 0xD6D4C6, 0xBFBCAD, 0xBFBCAD,
            0xD6D4C6, 0xD6D4C6, 0xBFBCAD, 0xBFBCAD,
            0xCCC9BA, 0xBBB8A9, 0xBBB8A9, 0xBBB8A9,
          ]),
        ),
      ),
      _Thumb(
        WinXpShade.columns(
          winXpNearRows(c.disabledButton, 0xF5F4EA, const {
            0: 0xF7F6EE,
            1: 0xF5F4EA,
            6: 0xF5F4EA,
            7: 0xECEBE2,
            8: 0xE3E2D9,
          }),
        ),
        inset: body,
        edge: 19,
      ),
      _Thumb(
        WinXpShade.grid(
          columns: const [0, 4, 8],
          rows: const [0, 1],
          colors: cap,
        ),
        inset: body,
        edge: 19,
        cap: 2,
      ),
    ]);
  }
  final mark = hovered ? c.hover : c.mark, own = hovered ? 0xE59700 : 0x21A121;
  return WinXpSurface([
    _Thumb(
      WinXpShade.grid(
        columns: const [0, 6, 9, 10],
        rows: const [0, 1, 13, 16],
        colors: winXpNearAll(c.fieldLine, 0x7F9DB9, const [
          0xB5C4CD, 0xB5C4CD, 0xAFBFC8, 0x9FB2BE, //
          0xB5C4CD, 0xB5C4CD, 0x778892, 0x778892,
          0xB5C4CD, 0xB5C4CD, 0x778892, 0x778892,
          0x91A6B2, 0x6E7E88, 0x6E7E88, 0x6E7E88,
        ]),
      ),
    ),
    // The two sides of the point, with the face over them.
    _Thumb(
      WinXpShade.columns(
        winXpNearRows(mark, own, const {
          0: 0x4BC549,
          1: 0x21B81F,
          4: 0x1DA21B,
          5: 0x1A9118,
        }),
      ),
      inset: body,
      edge: _soft,
    ),
    _Thumb(
      WinXpShade.columns(
        winXpNearRows(
          surface ?? c.button,
          0xF4F4F0,
          pressed
              ? const {0: 0xE3E3DB, 6: 0xE3E3DB, 7: 0xD2D2CC, 8: 0xBDBDB8}
              : const {
                  0: 0xF7F7F4,
                  1: 0xF5F5F2,
                  2: 0xF3F3EF,
                  6: 0xF3F3EF,
                  7: 0xDCDCD9,
                  8: 0xC3C3C0,
                },
        ),
      ),
      inset: body,
      edge: 18.1,
    ),
    if (!pressed)
      for (final (shade, rows) in const [
        (0xE6E6E2, ['.......#', '......#.', '.....#..', '........']),
        (0xD0D0CC, ['........#', '.......#.', '......#..', '.....#...']),
      ])
        WinXpSign(
          WinXpShade.plain(winXpNear(surface ?? c.button, 0xF4F4F0, shade)),
          inset: const (start: 0, top: 14, end: 0, bottom: 0),
          bitmap: rows,
          corners: const [],
        ),
    _Thumb(
      WinXpShade.grid(
        columns: const [0, 1, 2, 6, 7, 8],
        rows: const [0, 1, 2],
        colors: winXpNearAll(mark, own, const [
          0x8CD38E, 0x6FD16E, 0x67CE65, 0x62CD61, 0x45C343, 0x45B33F, //
          0x6FD16E, 0x63CD62, 0x49C547, 0x45C343, 0x21B71F, 0x1DA41C,
          0x67CE65, 0x49C547, 0x25B923, 0x21B81F, 0x1EA71C, 0x1B9619,
        ]),
      ),
      inset: body,
      edge: _soft,
      cap: 3,
    ),
  ]);
}

// Where the point ends inside the line of the thumb: half a pixel is mixed.
const double _soft = 21 - math.sqrt2;

// The shape of the thumb: as far as its line goes, or less far down when its
// point ends at [edge], or only the rows of the [cap] at its top.
class _Thumb extends WinXpLayer {
  const _Thumb(super.shade, {super.inset, this.edge = 21, this.cap = 0});

  final double edge;
  final int cap;

  @override
  double get reach => double.infinity;

  @override
  double cover(double x, double y, int w, int h, int steps) {
    if (x < 0 || y < 0 || x > w || y > h || cap > 0 && y > cap) return 0;
    final from = inset.start, side = math.min(x, w - x);
    // How far it is from the middle and from the top: a line of 45 degrees.
    final along = (x + from - 5.5).abs() + y + from;
    if (steps == 1) {
      if (side < 1 && y < 1) return from == 0 ? 0 : .4;
      if (from == 0 && side + y == 2) return .9;
      return edge == _soft && along == 19.5 ? .45 : (along < edge ? 1 : 0);
    }
    final covers = (.5 - (along - edge) * math.sqrt1_2 * steps).clamp(0.0, 1.0);
    final round = 1.6 - from, dx = round - side, dy = round - y;
    if (dx <= 0 || dy <= 0) return covers;
    final away = math.sqrt(dx * dx + dy * dy) - round;
    return covers * (.5 - away * steps).clamp(0.0, 1.0);
  }

  @override
  bool operator ==(Object other) =>
      super == other &&
      other is _Thumb &&
      other.edge == edge &&
      other.cap == cap;

  @override
  int get hashCode => Object.hash(super.hashCode, edge, cap);
}
