import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// An accent dyed into the plastic: tinted transparent resin, not paint, so
/// the stress still shows through it.
///
/// Polariscope's own is [clear]: clear plastic and neutral ink. A dye goes on
/// the states that carry meaning: the ink of primary actions and selections
/// (derived from the dye by night and by day, its words held at 4.5:1 or
/// better), a switch that is on and a chosen radio (moulded of the dyed
/// resin), the focus glow (seen through the dye), links and a chart's first
/// series. On a dyed face the fringes show as bands deeper or paler in the
/// dye's own colour, never another hue. Neutral parts stay clear, and danger
/// keeps its red.
///
/// [amber] and [blue] are ready; any colour makes one:
///
/// ```dart
/// PolariscopeThemeData.day(dye: PolariscopeDye.amber)
/// PolariscopeThemeData.night(dye: const PolariscopeDye(Color(0xFF2FB38A)))
/// ```
///
/// {@category Theme}
@immutable
class PolariscopeDye with Diagnosticable {
  /// A dye of [color], the resin's tint.
  const PolariscopeDye(Color this.color);

  const PolariscopeDye._clear() : color = null;

  /// Clear plastic, no dye: Polariscope's own.
  static const PolariscopeDye clear = PolariscopeDye._clear();

  /// A warm dye: amber resin.
  static const PolariscopeDye amber = PolariscopeDye(Color(0xFFFFA826));

  /// A cool dye: blue resin.
  static const PolariscopeDye blue = PolariscopeDye(Color(0xFF3D8BFF));

  /// The resin's tint, or null for [clear].
  final Color? color;

  /// Whether this is clear plastic.
  bool get isClear => color == null;

  static const Color _dark = Color(0xFF0B0D10);
  static const Color _light = Color(0xFFFFFFFF);

  /// The ink printed in this dye in [brightness] and the words on it, or
  /// null for [clear]. By night the ink is the dye lifted to a light tone
  /// under dark words; by day a light dye keeps its tone under dark words and
  /// a darker one deepens until white words read at 4.5:1.
  (Color ink, Color words)? inkFor(Brightness brightness) {
    final c = color;
    if (c == null) return null;
    final base = c.withValues(alpha: 1);
    if (brightness == Brightness.dark) {
      final ink = _toward(base, _light, (x) => x.computeLuminance() >= 0.45);
      return (ink, _dark);
    }
    if (base.computeLuminance() >= 0.4) return (base, _dark);
    final ink = _toward(
      base,
      const Color(0xFF000000),
      (x) => _contrast(x, _light) >= 4.6,
    );
    return (ink, _light);
  }

  /// The least mix of [from] toward [to] for which [ok] holds.
  static Color _toward(Color from, Color to, bool Function(Color) ok) {
    if (ok(from)) return from;
    var lo = 0.0;
    var hi = 1.0;
    for (var i = 0; i < 24; i++) {
      final mid = (lo + hi) / 2;
      if (ok(Color.lerp(from, to, mid)!)) {
        hi = mid;
      } else {
        lo = mid;
      }
    }
    return Color.lerp(from, to, hi)!;
  }

  static double _contrast(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
  }

  @override
  bool operator ==(Object other) =>
      other is PolariscopeDye && other.color == color;

  @override
  int get hashCode => color.hashCode;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ColorProperty('color', color, defaultValue: null));
  }
}

/// How a selected row of a list shows.
///
/// {@category Theme}
enum PolariscopeRowSelection {
  /// The whole row printed in the key ink, its words on it.
  solid,

  /// Only a short bar of the key ink at the row's starting edge; the row
  /// stays clear and its words keep the plastic's ink.
  edge,
}

/// The hue of [c] in degrees, and whether it has one (enough chroma).
(double, bool) polariscopeHueOf(Color c) {
  final hsl = HSLColor.fromColor(c);
  return (hsl.hue, hsl.saturation > 0.25 && hsl.lightness > 0.08);
}

/// Whether two hues lie within [degrees] of each other.
bool polariscopeHuesNear(double a, double b, [double degrees = 35]) {
  final d = (a - b).abs() % 360;
  return math.min(d, 360 - d) < degrees;
}
