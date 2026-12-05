part of '../checks.dart';

/// One palette's status tones, by day or by night, as a design system's theme
/// gives them: what [DesignToneCheck] reads.
@immutable
class DesignToneSet {
  /// The [tones] of [palette] in [brightness].
  const DesignToneSet({
    required this.palette,
    required this.brightness,
    required this.tones,
  });

  /// The palette's name, for messages ("Mint").
  final String palette;

  /// Day or night.
  final Brightness brightness;

  /// Each status tone by its name, as the design system paints it (a badge's
  /// foreground, a lamp, a banner's mark): info, success, warning, danger and
  /// the design system's own.
  final Map<String, Color> tones;
}

/// Whether a design system's status tones stay apart in each of its palettes,
/// by day and by night, so that a reader tells a success from a warning by its
/// colour.
///
/// Two tones are held at least [minDistance] apart in Material's HCT colour
/// space, the distance counting tone (light to dark, 0 to 100) and the
/// chroma along the hue as one straight line, so that two greens of one
/// lightness are near while a red and an orange are not (Material's error
/// red and an orange 600 stand about 25 apart): `Mint by day: signal
/// (#1F8A70) and ready (#2E8540) are 23 apart (at least 24)`.
///
/// A test lists each palette's tones by day and by night, from the design
/// system's theme, then:
///
/// ```dart
/// const DesignToneCheck(label: 'Mine').check([
///   for (final palette in ['warm', 'mint'])
///     for (final brightness in Brightness.values)
///       DesignToneSet(
///         palette: palette,
///         brightness: brightness,
///         tones: MyTones.of(palette, brightness),
///       ),
/// ]).verify();
/// ```
@immutable
class DesignToneCheck {
  /// A check whose messages name [label].
  const DesignToneCheck({
    String? label,
    @Deprecated(_renamedToLabel) String? look,
    this.minDistance = 24,
  }) : label = label ?? look ?? '';

  /// What the check's messages call what it checks: the design system, the
  /// screen or the part.
  final String label;

  /// [label]'s former name.
  @Deprecated(_renamedToLabel)
  String get look => label;

  /// The least distance two tones keep, in HCT's units.
  final double minDistance;

  /// The distance between [a] and [b]: their tones and their chromas along
  /// their hues, in HCT, as one straight line.
  static double distance(Color a, Color b) {
    final x = RawHct.fromColor(a);
    final y = RawHct.fromColor(b);
    final dt = x.tone - y.tone;
    final da =
        x.chroma * math.cos(x.hue * math.pi / 180) -
        y.chroma * math.cos(y.hue * math.pi / 180);
    final db =
        x.chroma * math.sin(x.hue * math.pi / 180) -
        y.chroma * math.sin(y.hue * math.pi / 180);
    return math.sqrt(dt * dt + da * da + db * db);
  }

  /// Checks each set's tones, two by two.
  DesignReport check(Iterable<DesignToneSet> sets) {
    final found = <String>[];
    for (final set in sets) {
      final when = set.brightness == Brightness.dark ? 'by night' : 'by day';
      final names = set.tones.keys.toList();
      for (var i = 0; i < names.length; i++) {
        for (var j = i + 1; j < names.length; j++) {
          final a = set.tones[names[i]]!;
          final b = set.tones[names[j]]!;
          final d = distance(a, b);
          if (d >= minDistance) continue;
          found.add(
            '${set.palette} $when: ${names[i]} (${_hex(a)}) and ${names[j]} '
            '(${_hex(b)}) are ${d.round()} apart (at least '
            '${_px(minDistance)})',
          );
        }
      }
    }
    return DesignReport(label, found);
  }

  static String _hex(Color c) {
    final rgb = (c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
    return '#${rgb.toUpperCase()}';
  }
}
