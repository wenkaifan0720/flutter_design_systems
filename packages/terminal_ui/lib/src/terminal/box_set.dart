/// The box drawing a frame is drawn in: [TermBoxSet], its line ([TermBoxLine]), its corners ([TermCorners]) and, for a
/// set drawn in characters, its glyphs ([TermBoxGlyphs]).
library;

import 'package:flutter/foundation.dart';

/// The corners of the box frames: box drawing's square corners (`┌ ┐ └ ┘`) or its arcs (`╭ ╮ ╰ ╯`). Both turn on a
/// cell's middle, so a frame keeps its whole cells either way.
enum TermCorners {
  /// Square corners: Terminal's own.
  square,

  /// Arcs half a cell across, as a terminal draws `╭`.
  rounded,
}

/// How a box line runs: one line (`─`), two (`═`), or broken (`┄`).
enum TermBoxLine {
  /// One line: Terminal's own.
  single,

  /// Two lines a third of a cell apart, as a font's `═` draws them.
  doubled,

  /// One line broken into dashes, as `┄ ┆` draw it.
  dashed,
}

/// A frame set in characters, cell by cell, in place of painted lines: ASCII's `+ - |`, or any an app picks.
@immutable
class TermBoxGlyphs with Diagnosticable {
  /// Each corner cell shows [corner], each cell along the top and bottom [horizontal], each line down the sides
  /// [vertical].
  const TermBoxGlyphs({
    required this.corner,
    required this.horizontal,
    required this.vertical,
  });

  /// What each corner cell shows.
  final String corner;

  /// What each cell along the top and the bottom shows.
  final String horizontal;

  /// What each line down the sides shows.
  final String vertical;

  @override
  bool operator ==(Object other) =>
      other is TermBoxGlyphs &&
      other.corner == corner &&
      other.horizontal == horizontal &&
      other.vertical == vertical;

  @override
  int get hashCode => Object.hash(corner, horizontal, vertical);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('corner', corner))
      ..add(StringProperty('horizontal', horizontal))
      ..add(StringProperty('vertical', vertical));
  }
}

/// The box drawing every frame and rule is drawn in: its line's [weight], whether it runs single, doubled or dashed
/// ([line]), its [corners], or [glyphs] in place of lines. Painted on the grid, so the lines join exactly whatever the
/// set.
///
/// ```dart
/// final theme = TermThemeData.dark(box: TermBoxSet.rounded);
/// final heavyRounded = TermBoxSet.heavy.copyWith(corners: TermCorners.rounded);
/// ```
@immutable
class TermBoxSet with Diagnosticable {
  /// A set of your own.
  const TermBoxSet({
    this.weight = 1,
    this.line = TermBoxLine.single,
    this.corners = TermCorners.square,
    this.glyphs,
  });

  /// Light lines (`─ │ ┌`): Terminal's own.
  static const light = TermBoxSet();

  /// Heavy lines (`━ ┃ ┏`), two logical pixels at the normal size.
  static const heavy = TermBoxSet(weight: 2);

  /// Double lines (`═ ║ ╔`).
  static const doubled = TermBoxSet(line: TermBoxLine.doubled);

  /// Light lines with arcs at the corners (`╭ ╮ ╰ ╯`).
  static const rounded = TermBoxSet(corners: TermCorners.rounded);

  /// Dashed light lines (`┄ ┆`).
  static const dashed = TermBoxSet(line: TermBoxLine.dashed);

  /// ASCII's characters: `+` at the corners, `-` along, `|` down.
  static const ascii = TermBoxSet(
    glyphs: TermBoxGlyphs(corner: '+', horizontal: '-', vertical: '|'),
  );

  /// A line's width at the normal text size, in logical pixels: 1 light, 2 heavy, or any other.
  final double weight;

  /// Whether the lines run single, doubled or dashed.
  final TermBoxLine line;

  /// The frames' corners: square or arcs.
  final TermCorners corners;

  /// Characters set cell by cell in place of the lines; null, lines.
  final TermBoxGlyphs? glyphs;

  /// Whether the frames' corners are arcs.
  bool get isRounded => corners == TermCorners.rounded;

  /// A copy with the given fields replaced.
  TermBoxSet copyWith({
    double? weight,
    TermBoxLine? line,
    TermCorners? corners,
    TermBoxGlyphs? glyphs,
  }) => TermBoxSet(
    weight: weight ?? this.weight,
    line: line ?? this.line,
    corners: corners ?? this.corners,
    glyphs: glyphs ?? this.glyphs,
  );

  @override
  bool operator ==(Object other) =>
      other is TermBoxSet &&
      other.weight == weight &&
      other.line == line &&
      other.corners == corners &&
      other.glyphs == glyphs;

  @override
  int get hashCode => Object.hash(weight, line, corners, glyphs);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('weight', weight, defaultValue: 1))
      ..add(
        EnumProperty<TermBoxLine>(
          'line',
          line,
          defaultValue: TermBoxLine.single,
        ),
      )
      ..add(
        EnumProperty<TermCorners>(
          'corners',
          corners,
          defaultValue: TermCorners.square,
        ),
      )
      ..add(
        DiagnosticsProperty<TermBoxGlyphs>(
          'glyphs',
          glyphs,
          defaultValue: null,
        ),
      );
  }
}
