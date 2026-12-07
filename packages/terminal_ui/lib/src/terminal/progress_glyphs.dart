/// What Terminal's spinner and bars are drawn in: [TermSpinnerFrames] and [TermBarGlyphs].
library;

import 'package:flutter/foundation.dart';

/// The frames a [TermSpinner] steps through, one cell each, and how long each shows. A braille frame (U+2800 to
/// U+28FF) is painted as its dots, so every platform shows the same; any other is set in the theme's font.
///
/// ```dart
/// final theme = TermThemeData.dark().copyWith(spinner: TermSpinnerFrames.line);
/// const bounce = TermSpinnerFrames(['.', 'o', 'O', 'o'], interval: Duration(milliseconds: 120));
/// ```
@immutable
class TermSpinnerFrames with Diagnosticable {
  /// [frames], each for [interval].
  const TermSpinnerFrames(
    this.frames, {
    this.interval = const Duration(milliseconds: 80),
  });

  /// A dot running round a braille cell, `⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏`: Terminal's own.
  static const braille = TermSpinnerFrames([
    '⠋',
    '⠙',
    '⠹',
    '⠸',
    '⠼',
    '⠴',
    '⠦',
    '⠧',
    '⠇',
    '⠏',
  ]);

  /// A gap running round a full braille cell, `⣾⣽⣻⢿⡿⣟⣯⣷`.
  static const dots = TermSpinnerFrames([
    '⣾',
    '⣽',
    '⣻',
    '⢿',
    '⡿',
    '⣟',
    '⣯',
    '⣷',
  ]);

  /// The classic line, `| / - \\`.
  static const line = TermSpinnerFrames([
    '|',
    '/',
    '-',
    r'\',
  ], interval: Duration(milliseconds: 130));

  /// A dot that swells and shrinks, `· • ● •`.
  static const pulse = TermSpinnerFrames([
    '·',
    '•',
    '●',
    '•',
  ], interval: Duration(milliseconds: 160));

  /// The frames, in order; at least one.
  final List<String> frames;

  /// How long each frame shows.
  final Duration interval;

  /// A copy with the given fields replaced.
  TermSpinnerFrames copyWith({List<String>? frames, Duration? interval}) =>
      TermSpinnerFrames(
        frames ?? this.frames,
        interval: interval ?? this.interval,
      );

  @override
  bool operator ==(Object other) =>
      other is TermSpinnerFrames &&
      other.interval == interval &&
      listEquals(other.frames, frames);

  @override
  int get hashCode => Object.hash(interval, Object.hashAll(frames));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('frames', frames))
      ..add(DiagnosticsProperty<Duration>('interval', interval));
  }
}

/// What a progress bar and a meter are drawn in: Terminal's painted blocks (eighths of a cell, `█▉▊▋▌▍▎▏`, the
/// cells left dotted), or a [full] glyph for each filled cell, an [empty] one for each cell left and, between them,
/// the [partials] from least to most. A braille glyph is painted as its dots.
///
/// ```dart
/// final theme = TermThemeData.dark().copyWith(bars: TermBarGlyphs.shades);
/// const arrows = TermBarGlyphs(full: '=', empty: ' ', partials: ['>']);
/// ```
@immutable
class TermBarGlyphs with Diagnosticable {
  /// [full], [empty] and [partials] of your own.
  const TermBarGlyphs({
    required String this.full,
    required String this.empty,
    this.partials = const [],
  });

  const TermBarGlyphs._blocks()
    : full = null,
      empty = null,
      partials = const [];

  /// Painted blocks in eighths of a cell, a dot in each cell left: Terminal's own.
  static const blocks = TermBarGlyphs._blocks();

  /// `████░░░░`.
  static const shades = TermBarGlyphs(full: '█', empty: '░');

  /// `####....`.
  static const ascii = TermBarGlyphs(full: '#', empty: '.');

  /// `⣿⣿⣿⣦⣀⣀⣀`: braille, a cell filling dot by dot.
  static const braille = TermBarGlyphs(
    full: '⣿',
    empty: '⣀',
    partials: ['⣄', '⣤', '⣦', '⣶', '⣷'],
  );

  /// `●●●●○○○○`.
  static const dots = TermBarGlyphs(full: '●', empty: '○');

  /// A filled cell's glyph; null for the painted [blocks].
  final String? full;

  /// A cell left's glyph; null for the painted [blocks].
  final String? empty;

  /// The glyphs of a cell part filled, from least to most.
  final List<String> partials;

  /// Whether this is the painted [blocks].
  bool get isPainted => full == null;

  /// A copy with the given glyphs replaced.
  TermBarGlyphs copyWith({
    String? full,
    String? empty,
    List<String>? partials,
  }) => TermBarGlyphs(
    full: full ?? this.full ?? '█',
    empty: empty ?? this.empty ?? '·',
    partials: partials ?? this.partials,
  );

  @override
  bool operator ==(Object other) =>
      other is TermBarGlyphs &&
      other.full == full &&
      other.empty == empty &&
      listEquals(other.partials, partials);

  @override
  int get hashCode => Object.hash(full, empty, Object.hashAll(partials));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('full', full, defaultValue: null))
      ..add(StringProperty('empty', empty, defaultValue: null))
      ..add(IterableProperty<String>('partials', partials));
  }
}
