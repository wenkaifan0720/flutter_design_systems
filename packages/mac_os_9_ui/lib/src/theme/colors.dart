import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The colour of what is chosen, opened or moved, such as the thumb of a scroll
/// bar, in six steps from light to dark.
///
/// ```dart
/// MacOs9Colors.light(accent: MacOs9Accent.from(const Color(0xFF66CC99)))
/// ```
///
/// {@category Theme}
@immutable
class MacOs9Accent with Diagnosticable {
  /// An accent with every step given.
  const MacOs9Accent({
    required this.light,
    required this.base,
    required this.dark,
    required this.deep,
    required this.deeper,
    required this.deepest,
  });

  /// An accent round [base]: each step a fifth of the way to white or black, as
  /// that time's 216 colours went.
  factory MacOs9Accent.from(Color base) {
    Color step(int by) {
      int part(double value) =>
          ((value * 255).round() + by * 0x33).clamp(0, 255);
      return Color.fromARGB(255, part(base.r), part(base.g), part(base.b));
    }

    return MacOs9Accent(
      light: step(1),
      base: base,
      dark: step(-1),
      deep: step(-2),
      deeper: Color.lerp(step(-2), step(-3), 0.5)!,
      deepest: step(-3),
    );
  }

  /// The red of an alert.
  static const MacOs9Accent red = MacOs9Accent(
    light: Color(0xFFFFCCCC),
    base: Color(0xFFFF9999),
    dark: Color(0xFFFF6666),
    deep: Color(0xFFCC3333),
    deeper: Color(0xFF990000),
    deepest: Color(0xFF660000),
  );

  // The red of an alert in dark mode.
  static const MacOs9Accent _darkRed = MacOs9Accent(
    light: Color(0xFF6A3034),
    base: Color(0xFF542428),
    dark: Color(0xFF34100F),
    deep: Color(0xFFFF9999),
    deeper: Color(0xFFCC6666),
    deepest: Color(0xFF993333),
  );

  /// This package's own, a light violet.
  static const MacOs9Accent violet = MacOs9Accent(
    light: Color(0xFFCCCCFF),
    base: Color(0xFF9999FF),
    dark: Color(0xFF6666CC),
    deep: Color(0xFF333399),
    deeper: Color(0xFF000088),
    deepest: Color(0xFF000055),
  );

  /// The edge on the side of the light, and what is selected in a text.
  final Color light;

  /// The surface of a thumb or a knob.
  final Color base;

  /// The edge on the side of the shadow.
  final Color dark;

  /// The middle of a bar that fills, at its edges.
  final Color deep;

  /// The edge of that surface on the side of the shadow.
  final Color deeper;

  /// The darkest line, on a thumb while it is moved.
  final Color deepest;

  /// The accent between [a] and [b].
  static MacOs9Accent lerp(MacOs9Accent a, MacOs9Accent b, double t) =>
      identical(a, b)
      ? a
      : MacOs9Accent(
          light: Color.lerp(a.light, b.light, t)!,
          base: Color.lerp(a.base, b.base, t)!,
          dark: Color.lerp(a.dark, b.dark, t)!,
          deep: Color.lerp(a.deep, b.deep, t)!,
          deeper: Color.lerp(a.deeper, b.deeper, t)!,
          deepest: Color.lerp(a.deepest, b.deepest, t)!,
        );

  @override
  bool operator ==(Object other) =>
      other is MacOs9Accent &&
      other.light == light &&
      other.base == base &&
      other.dark == dark &&
      other.deep == deep &&
      other.deeper == deeper &&
      other.deepest == deepest;

  @override
  int get hashCode => Object.hash(light, base, dark, deep, deeper, deepest);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('light', light))
      ..add(ColorProperty('base', base))
      ..add(ColorProperty('dark', dark))
      ..add(ColorProperty('deep', deep))
      ..add(ColorProperty('deeper', deeper))
      ..add(ColorProperty('deepest', deepest));
  }
}

/// This package's colours: sixteen greys that every surface and its edges are made of,
/// one accent, and the colours of text.
///
/// {@category Theme}
@immutable
class MacOs9Colors with Diagnosticable {
  /// Colours with every value given.
  const MacOs9Colors({
    required this.shades,
    required this.accent,
    required this.text,
    required this.disabledText,
    required this.onPressed,
    required this.field,
    required this.fieldText,
    required this.error,
    required this.alert,
  });

  /// This package's own colours in light mode, with the given [accent].
  const MacOs9Colors.light({MacOs9Accent accent = MacOs9Accent.violet})
    : this(
        shades: const [
          Color(0xFF000000),
          Color(0xFF111111),
          Color(0xFF222222),
          Color(0xFF333333),
          Color(0xFF444444),
          Color(0xFF555555),
          Color(0xFF666666),
          Color(0xFF777777),
          Color(0xFF888888),
          Color(0xFF999999),
          Color(0xFFAAAAAA),
          Color(0xFFBBBBBB),
          Color(0xFFCCCCCC),
          Color(0xFFDDDDDD),
          Color(0xFFEEEEEE),
          Color(0xFFFFFFFF),
        ],
        accent: accent,
        text: const Color(0xFF000000),
        disabledText: const Color(0xFF777777),
        onPressed: const Color(0xFFFFFFFF),
        field: const Color(0xFFFFFFFF),
        fieldText: const Color(0xFF000000),
        error: const Color(0xFF990000),
        alert: MacOs9Accent.red,
      );

  /// This package's own colours in dark mode, with the given [accent]: the same one as
  /// in light mode, which takes other steps of it.
  const MacOs9Colors.dark({MacOs9Accent accent = MacOs9Accent.violet})
    : this(
        shades: const [
          Color(0xFF000000),
          Color(0xFF000000),
          Color(0xFF050505),
          Color(0xFF080808),
          Color(0xFF101011),
          Color(0xFF141416),
          Color(0xFF1A1A1C),
          Color(0xFF1E1E20),
          Color(0xFF242426),
          Color(0xFF2A2A2C),
          Color(0xFF323234),
          Color(0xFF39393C),
          Color(0xFF3E3E41),
          Color(0xFF48484B),
          Color(0xFF606064),
          Color(0xFF77777C),
        ],
        accent: accent,
        text: const Color(0xFFEDEDEE),
        disabledText: const Color(0xFF8E8E94),
        onPressed: const Color(0xFFFFFFFF),
        field: const Color(0xFF1C1C1E),
        fieldText: const Color(0xFFEDEDEE),
        error: const Color(0xFFFFA199),
        alert: MacOs9Accent._darkRed,
      );

  /// The greys from the darkest to the lightest, sixteen of them.
  ///
  /// A raised surface is [face], with the lightest grey on the side of the light
  /// and darker ones on the side of the shadow. While something is pressed, its
  /// surface is the seventh one.
  final List<Color> shades;

  /// The colour of what is chosen, opened or moved, and of the focus.
  final MacOs9Accent accent;

  /// The text on a surface, and the signs on buttons.
  final Color text;

  /// The text of something that is switched off.
  final Color disabledText;

  /// The text on a button while it is pressed.
  final Color onPressed;

  /// The surface of a field to write in.
  final Color field;

  /// The text on [field].
  final Color fieldText;

  /// A text that says what is wrong.
  final Color error;

  /// The frame of an alert, whose title is in its light step.
  final MacOs9Accent alert;

  /// The colour of windows, buttons, menus and bars, one of the [shades].
  Color get face => shades[13];

  /// The colour of a window's frame, one of the [shades].
  Color get frame => shades[12];

  /// The colour of the page of a tab, one of the [shades].
  Color get page => shades[isDark ? 11 : 14];

  /// The colour of lists and tables, one of the [shades].
  Color get list => shades[isDark ? 8 : 14];

  /// Whether these are colours for dark mode.
  bool get isDark => face.computeLuminance() < .18;

  /// The surface of a chosen command in a menu, of a badge, and of a switch that
  /// is on; text on it is [onPressed].
  Color get highlight =>
      isDark ? Color.lerp(accent.deep, accent.dark, .6)! : accent.deep;

  /// The lines round what has the focus.
  Color get focus => isDark ? accent.base : accent.dark;

  /// Text that says more about the one before it, such as the second line of a
  /// row.
  Color get secondaryText => Color.lerp(text, face, .31)!;

  /// Behind a selected text, and behind a chosen row of a list.
  Color get selection =>
      isDark ? Color.lerp(accent.base, shades[0], .45)! : accent.light;

  /// Behind the windows, and behind the tabs of a [MacOs9NavigationBar].
  Color get desktop => isDark
      ? Color.lerp(accent.base, shades[0], .74)!
      : Color.lerp(accent.base, shades[9], .5)!;

  /// A copy with the given colours replaced.
  MacOs9Colors copyWith({
    List<Color>? shades,
    MacOs9Accent? accent,
    Color? text,
    Color? disabledText,
    Color? onPressed,
    Color? field,
    Color? fieldText,
    Color? error,
    MacOs9Accent? alert,
  }) => MacOs9Colors(
    shades: shades ?? this.shades,
    accent: accent ?? this.accent,
    text: text ?? this.text,
    disabledText: disabledText ?? this.disabledText,
    onPressed: onPressed ?? this.onPressed,
    field: field ?? this.field,
    fieldText: fieldText ?? this.fieldText,
    error: error ?? this.error,
    alert: alert ?? this.alert,
  );

  /// The colours between [a] and [b].
  static MacOs9Colors lerp(MacOs9Colors a, MacOs9Colors b, double t) {
    if (identical(a, b)) return a;
    Color mix(Color x, Color y) => Color.lerp(x, y, t)!;
    return MacOs9Colors(
      shades: [for (var i = 0; i < 16; i++) mix(a.shades[i], b.shades[i])],
      accent: MacOs9Accent.lerp(a.accent, b.accent, t),
      text: mix(a.text, b.text),
      disabledText: mix(a.disabledText, b.disabledText),
      onPressed: mix(a.onPressed, b.onPressed),
      field: mix(a.field, b.field),
      fieldText: mix(a.fieldText, b.fieldText),
      error: mix(a.error, b.error),
      alert: MacOs9Accent.lerp(a.alert, b.alert, t),
    );
  }

  List<Object> get _all => [
    ...shades,
    accent,
    text,
    disabledText,
    onPressed,
    field,
    fieldText,
    error,
    alert,
  ];

  @override
  bool operator ==(Object other) =>
      other is MacOs9Colors && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<Color>('shades', shades))
      ..add(DiagnosticsProperty<MacOs9Accent>('accent', accent))
      ..add(ColorProperty('text', text))
      ..add(ColorProperty('disabledText', disabledText))
      ..add(ColorProperty('onPressed', onPressed))
      ..add(ColorProperty('field', field))
      ..add(ColorProperty('fieldText', fieldText))
      ..add(ColorProperty('error', error))
      ..add(DiagnosticsProperty<MacOs9Accent>('alert', alert));
  }
}
