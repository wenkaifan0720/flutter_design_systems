/// A cathode-ray screen's look over the app: [TermCrt] (`TermCrtScreen` draws it).
library;

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// How a cathode-ray screen shows the app: light bleeding round bright text ([glow], [glowRadius]), dark lines
/// across it ([scanlines], every [scanlinePitch] pixels), a phosphor's colour over it ([tint]) and corners in shade
/// ([vignette]). [TermHost] and [TermApp] draw the theme's over the whole app; `TermCrtScreen` draws one over any
/// part. Off by default: the glow redraws the screen behind it every frame. On a light theme the glow is left out
/// and the lines are half as dark: a bright background blooming into dark text would thin them.
///
/// ```dart
/// final theme = TermThemeData.dark().copyWith(crt: TermCrt.phosphor);
/// const faint = TermCrt(glow: 0.15, scanlines: 0.06);
/// ```
@immutable
class TermCrt with Diagnosticable {
  /// A screen of your own; each effect 0 is off.
  const TermCrt({
    this.glow = 0,
    this.glowRadius = 3,
    this.scanlines = 0,
    this.scanlinePitch = 3,
    this.tint,
    this.vignette = 0,
  });

  /// No effect: Terminal's own.
  static const off = TermCrt();

  /// A little glow and faint lines, the app's colours kept.
  static const subtle = TermCrt(glow: 0.25, scanlines: 0.1, vignette: 0.12);

  /// A green phosphor's screen.
  static const phosphor = TermCrt(
    glow: 0.5,
    scanlines: 0.15,
    tint: Color(0xFF8CFFA8),
    vignette: 0.3,
  );

  /// An amber phosphor's screen.
  static const amber = TermCrt(
    glow: 0.5,
    scanlines: 0.15,
    tint: Color(0xFFFFC870),
    vignette: 0.3,
  );

  /// How strongly bright text bleed light round them, 0 to 1.
  final double glow;

  /// How far the glow reaches, in logical pixels.
  final double glowRadius;

  /// How dark the lines across the screen are, 0 to 1.
  final double scanlines;

  /// The lines' pitch, in logical pixels: one line every this many.
  final double scanlinePitch;

  /// The phosphor's colour: the screen turns to its shades, each colour as bright as it was; null keeps the app's
  /// colours.
  final Color? tint;

  /// How much the corners fall into shade, 0 to 1.
  final double vignette;

  /// Whether nothing is drawn.
  bool get isOff =>
      glow <= 0 && scanlines <= 0 && tint == null && vignette <= 0;

  /// A copy with the given fields replaced.
  TermCrt copyWith({
    double? glow,
    double? glowRadius,
    double? scanlines,
    double? scanlinePitch,
    Color? tint,
    double? vignette,
  }) => TermCrt(
    glow: glow ?? this.glow,
    glowRadius: glowRadius ?? this.glowRadius,
    scanlines: scanlines ?? this.scanlines,
    scanlinePitch: scanlinePitch ?? this.scanlinePitch,
    tint: tint ?? this.tint,
    vignette: vignette ?? this.vignette,
  );

  /// Between [a] and [b] at [t].
  static TermCrt lerp(TermCrt a, TermCrt b, double t) => TermCrt(
    glow: ui.lerpDouble(a.glow, b.glow, t)!,
    glowRadius: ui.lerpDouble(a.glowRadius, b.glowRadius, t)!,
    scanlines: ui.lerpDouble(a.scanlines, b.scanlines, t)!,
    scanlinePitch: t < 0.5 ? a.scanlinePitch : b.scanlinePitch,
    tint: a.tint == null && b.tint == null
        ? null
        : Color.lerp(
            a.tint ?? const Color(0xFFFFFFFF),
            b.tint ?? const Color(0xFFFFFFFF),
            t,
          ),
    vignette: ui.lerpDouble(a.vignette, b.vignette, t)!,
  );

  @override
  bool operator ==(Object other) =>
      other is TermCrt &&
      other.glow == glow &&
      other.glowRadius == glowRadius &&
      other.scanlines == scanlines &&
      other.scanlinePitch == scanlinePitch &&
      other.tint == tint &&
      other.vignette == vignette;

  @override
  int get hashCode =>
      Object.hash(glow, glowRadius, scanlines, scanlinePitch, tint, vignette);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('glow', glow, defaultValue: 0))
      ..add(DoubleProperty('glowRadius', glowRadius, defaultValue: 3))
      ..add(DoubleProperty('scanlines', scanlines, defaultValue: 0))
      ..add(DoubleProperty('scanlinePitch', scanlinePitch, defaultValue: 3))
      ..add(ColorProperty('tint', tint, defaultValue: null))
      ..add(DoubleProperty('vignette', vignette, defaultValue: 0));
  }
}
