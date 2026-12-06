/// Semantic colours kept separate from the comic's dramatic accent.
library;

import 'package:flutter/widgets.dart';

import 'theme.dart' show comicLightTones, comicDarkTones;

/// Meaning expressed by both a colour and a distinct mark.
enum ComicTone {
  /// Information.
  info,

  /// A successful result.
  success,

  /// Something needs attention.
  warning,

  /// A destructive action or error.
  danger,
}

/// Four semantic colours, each legible on the current panel background.
@immutable
class ComicTones {
  /// Creates semantic colours.
  const ComicTones({
    required this.info,
    required this.success,
    required this.warning,
    required this.danger,
  });

  /// Information colour.
  final Color info;

  /// Success colour.
  final Color success;

  /// Warning colour.
  final Color warning;

  /// Danger colour.
  final Color danger;

  /// Colours for light newsprint.
  static const light = comicLightTones;

  /// Colours for dark panels.
  static const dark = comicDarkTones;

  /// The colour corresponding to a meaning.
  Color of(ComicTone tone) => switch (tone) {
    ComicTone.info => info,
    ComicTone.success => success,
    ComicTone.warning => warning,
    ComicTone.danger => danger,
  };

  /// Changes only the supplied colours.
  ComicTones copyWith({
    Color? info,
    Color? success,
    Color? warning,
    Color? danger,
  }) => ComicTones(
    info: info ?? this.info,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
  );

  /// Blends all four colours.
  static ComicTones lerp(ComicTones a, ComicTones b, double t) => ComicTones(
    info: Color.lerp(a.info, b.info, t)!,
    success: Color.lerp(a.success, b.success, t)!,
    warning: Color.lerp(a.warning, b.warning, t)!,
    danger: Color.lerp(a.danger, b.danger, t)!,
  );
  @override
  bool operator ==(Object other) =>
      other is ComicTones &&
      other.info == info &&
      other.success == success &&
      other.warning == warning &&
      other.danger == danger;
  @override
  int get hashCode => Object.hash(info, success, warning, danger);
}
