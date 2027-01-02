import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The colours of this design system, by what they are for.
///
/// Every surface is [face], with lines in [light], [shadow] and [darkShadow] that
/// make it stand out or sink in.
///
/// {@category Theme}
@immutable
class Win95Colors with Diagnosticable {
  /// Colours with every value given.
  const Win95Colors({
    required this.face,
    required this.light,
    required this.innerLight,
    required this.shadow,
    required this.darkShadow,
    required this.text,
    required this.disabledText,
    required this.field,
    required this.fieldText,
    required this.selection,
    required this.onSelection,
    required this.focusOnSelection,
    required this.link,
    required this.progress,
    required this.title,
    required this.titleEnd,
    required this.onTitle,
    required this.inactiveTitle,
    required this.inactiveTitleEnd,
    required this.onInactiveTitle,
    required this.tooltip,
    required this.onTooltip,
    required this.desktop,
    required this.secondaryText,
    required this.error,
    required this.divider,
  });

  /// The design system's own colours in light mode.
  const Win95Colors.light()
    : this(
        face: const Color(0xFFC0C0C0),
        light: const Color(0xFFFFFFFF),
        innerLight: const Color(0xFFDFDFDF),
        shadow: const Color(0xFF808080),
        darkShadow: const Color(0xFF000000),
        text: const Color(0xFF000000),
        disabledText: const Color(0xFF808080),
        field: const Color(0xFFFFFFFF),
        fieldText: const Color(0xFF000000),
        selection: const Color(0xFF000080),
        onSelection: const Color(0xFFFFFFFF),
        focusOnSelection: const Color(0xFFFFFF7F),
        link: const Color(0xFF0000FF),
        progress: const Color(0xFF000080),
        title: const Color(0xFF000080),
        titleEnd: const Color(0xFF1084D0),
        onTitle: const Color(0xFFFFFFFF),
        inactiveTitle: const Color(0xFF808080),
        inactiveTitleEnd: const Color(0xFFB5B5B5),
        onInactiveTitle: const Color(0xFFC0C0C0),
        tooltip: const Color(0xFFFFFFE1),
        onTooltip: const Color(0xFF000000),
        desktop: const Color(0xFF008080),
        secondaryText: const Color(0xFF404040),
        error: const Color(0xFF980000),
        divider: const Color(0xFFDCDCDC),
      );

  /// The design system's own colours in dark mode.
  const Win95Colors.dark()
    : this(
        face: const Color(0xFF3B3B3D),
        light: const Color(0xFF77777B),
        innerLight: const Color(0xFF3B3B3D),
        shadow: const Color(0xFF1D1D1F),
        darkShadow: const Color(0xFF000000),
        text: const Color(0xFFEDEDEE),
        disabledText: const Color(0xFF929296),
        field: const Color(0xFF1B1B1D),
        fieldText: const Color(0xFFEDEDEE),
        selection: const Color(0xFF1A5FB4),
        onSelection: const Color(0xFFFFFFFF),
        focusOnSelection: const Color(0xFFFFFF7F),
        link: const Color(0xFF86B4FF),
        progress: const Color(0xFF3584E4),
        title: const Color(0xFF000080),
        titleEnd: const Color(0xFF1084D0),
        onTitle: const Color(0xFFFFFFFF),
        inactiveTitle: const Color(0xFF4A4A4E),
        inactiveTitleEnd: const Color(0xFF5D5D62),
        onInactiveTitle: const Color(0xFFBEBEC2),
        tooltip: const Color(0xFF3D3A24),
        onTooltip: const Color(0xFFFFF6C8),
        desktop: const Color(0xFF0B3536),
        secondaryText: const Color(0xFFBCBCC0),
        error: const Color(0xFFFF8F86),
        divider: const Color(0xFF2E2E31),
      );

  /// Whether these are colours for dark mode: light text on a dark [face].
  bool get isDark => face.computeLuminance() < .18;

  /// The colour of windows, buttons and bars.
  final Color face;

  /// The line on the side of the light.
  final Color light;

  /// The line inside [light], on a raised surface.
  final Color innerLight;

  /// The line on the side of the shadow.
  final Color shadow;

  /// The line outside [shadow], and the frame of the default button.
  final Color darkShadow;

  /// The text on [face].
  final Color text;

  /// The text of something that is switched off.
  final Color disabledText;

  /// The surface of fields and lists.
  final Color field;

  /// The text on [field].
  final Color fieldText;

  /// The surface of what is chosen in a list, a menu or a text.
  final Color selection;

  /// The text on [selection]. In a text field the selected letters have the
  /// opposite of their own colour.
  final Color onSelection;

  /// The dots round what has the focus on [selection], with black ones between.
  final Color focusOnSelection;

  /// A link, and the number behind an item of a tree.
  final Color link;

  /// The blocks of a progress bar.
  final Color progress;

  /// The title bar of the active window, at its start.
  final Color title;

  /// The title bar of the active window, at its end.
  final Color titleEnd;

  /// The text on [title].
  final Color onTitle;

  /// The title bar of any other window, at its start.
  final Color inactiveTitle;

  /// The title bar of any other window, at its end.
  final Color inactiveTitleEnd;

  /// The text on [inactiveTitle].
  final Color onInactiveTitle;

  /// The surface of a tooltip.
  final Color tooltip;

  /// The text and the frame of a tooltip.
  final Color onTooltip;

  /// What lies behind the windows.
  final Color desktop;

  /// What is less important, such as a second line, on [face] and on [field].
  final Color secondaryText;

  /// A text that says what is wrong.
  final Color error;

  /// The line between two rows of a [Win95List].
  final Color divider;

  /// These colours with [accent] instead of blue: on the title bar of the active
  /// window, on what is chosen and in progress bars.
  ///
  /// White text is on the first two, so a light [accent] is made darker for them.
  ///
  /// ```dart
  /// const Win95Colors.light().withAccent(const Color(0xFF800000))
  /// ```
  Win95Colors withAccent(Color accent) {
    final hsl = HSLColor.fromColor(accent);
    double contrast(Color a, Color b) {
      final x = a.computeLuminance() + .05, y = b.computeLuminance() + .05;
      return x > y ? x / y : y / x;
    }

    // The colour of [accent] on which white text has the contrast [ratio], no
    // darker than it has to be.
    Color under(double ratio, {required double from}) {
      var lightness = from;
      Color color() => hsl.withLightness(lightness).toColor();
      while (lightness > 0 && contrast(color(), onTitle) < ratio) {
        lightness = math.max(0, lightness - .005);
      }
      return color();
    }

    // The colour of [accent] that can be seen on a dark [field].
    Color onDark() {
      var lightness = math.max(hsl.lightness, .5);
      Color color() => hsl.withLightness(lightness).toColor();
      while (lightness < 1 && contrast(color(), field) < 3.4) {
        lightness = math.min(1, lightness + .005);
      }
      return color();
    }

    final chosen = under(4.6, from: isDark ? .55 : hsl.lightness);
    final title = under(4.6, from: math.min(hsl.lightness, .25));
    // As Windows inverts it.
    final inverted = Color.from(
      alpha: 1,
      red: 1 - chosen.r,
      green: 1 - chosen.g,
      blue: 1 - chosen.b,
    );
    return copyWith(
      title: title,
      titleEnd: under(3.9, from: .6),
      selection: chosen,
      onSelection: const Color(0xFFFFFFFF),
      focusOnSelection: isDark
          ? focusOnSelection
          : contrast(inverted, chosen) < 3
          ? onTitle
          : inverted,
      progress: isDark ? onDark() : chosen,
    );
  }

  /// A copy with the given colours replaced.
  Win95Colors copyWith({
    Color? face,
    Color? light,
    Color? innerLight,
    Color? shadow,
    Color? darkShadow,
    Color? text,
    Color? disabledText,
    Color? field,
    Color? fieldText,
    Color? selection,
    Color? onSelection,
    Color? focusOnSelection,
    Color? link,
    Color? progress,
    Color? title,
    Color? titleEnd,
    Color? onTitle,
    Color? inactiveTitle,
    Color? inactiveTitleEnd,
    Color? onInactiveTitle,
    Color? tooltip,
    Color? onTooltip,
    Color? desktop,
    Color? secondaryText,
    Color? error,
    Color? divider,
  }) => Win95Colors(
    face: face ?? this.face,
    light: light ?? this.light,
    innerLight: innerLight ?? this.innerLight,
    shadow: shadow ?? this.shadow,
    darkShadow: darkShadow ?? this.darkShadow,
    text: text ?? this.text,
    disabledText: disabledText ?? this.disabledText,
    field: field ?? this.field,
    fieldText: fieldText ?? this.fieldText,
    selection: selection ?? this.selection,
    onSelection: onSelection ?? this.onSelection,
    focusOnSelection: focusOnSelection ?? this.focusOnSelection,
    link: link ?? this.link,
    progress: progress ?? this.progress,
    title: title ?? this.title,
    titleEnd: titleEnd ?? this.titleEnd,
    onTitle: onTitle ?? this.onTitle,
    inactiveTitle: inactiveTitle ?? this.inactiveTitle,
    inactiveTitleEnd: inactiveTitleEnd ?? this.inactiveTitleEnd,
    onInactiveTitle: onInactiveTitle ?? this.onInactiveTitle,
    tooltip: tooltip ?? this.tooltip,
    onTooltip: onTooltip ?? this.onTooltip,
    desktop: desktop ?? this.desktop,
    secondaryText: secondaryText ?? this.secondaryText,
    error: error ?? this.error,
    divider: divider ?? this.divider,
  );

  /// The colours between [a] and [b].
  static Win95Colors lerp(Win95Colors a, Win95Colors b, double t) {
    if (identical(a, b)) return a;
    Color mix(Color x, Color y) => Color.lerp(x, y, t)!;
    return Win95Colors(
      face: mix(a.face, b.face),
      light: mix(a.light, b.light),
      innerLight: mix(a.innerLight, b.innerLight),
      shadow: mix(a.shadow, b.shadow),
      darkShadow: mix(a.darkShadow, b.darkShadow),
      text: mix(a.text, b.text),
      disabledText: mix(a.disabledText, b.disabledText),
      field: mix(a.field, b.field),
      fieldText: mix(a.fieldText, b.fieldText),
      selection: mix(a.selection, b.selection),
      onSelection: mix(a.onSelection, b.onSelection),
      focusOnSelection: mix(a.focusOnSelection, b.focusOnSelection),
      link: mix(a.link, b.link),
      progress: mix(a.progress, b.progress),
      title: mix(a.title, b.title),
      titleEnd: mix(a.titleEnd, b.titleEnd),
      onTitle: mix(a.onTitle, b.onTitle),
      inactiveTitle: mix(a.inactiveTitle, b.inactiveTitle),
      inactiveTitleEnd: mix(a.inactiveTitleEnd, b.inactiveTitleEnd),
      onInactiveTitle: mix(a.onInactiveTitle, b.onInactiveTitle),
      tooltip: mix(a.tooltip, b.tooltip),
      onTooltip: mix(a.onTooltip, b.onTooltip),
      desktop: mix(a.desktop, b.desktop),
      secondaryText: mix(a.secondaryText, b.secondaryText),
      error: mix(a.error, b.error),
      divider: mix(a.divider, b.divider),
    );
  }

  List<Color> get _all => [
    face,
    light,
    innerLight,
    shadow,
    darkShadow,
    text,
    disabledText,
    field,
    fieldText,
    selection,
    onSelection,
    focusOnSelection,
    link,
    progress,
    title,
    titleEnd,
    onTitle,
    inactiveTitle,
    inactiveTitleEnd,
    onInactiveTitle,
    tooltip,
    onTooltip,
    desktop,
    secondaryText,
    error,
    divider,
  ];

  @override
  bool operator ==(Object other) =>
      other is Win95Colors && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('face', face))
      ..add(ColorProperty('light', light))
      ..add(ColorProperty('innerLight', innerLight))
      ..add(ColorProperty('shadow', shadow))
      ..add(ColorProperty('darkShadow', darkShadow))
      ..add(ColorProperty('text', text))
      ..add(ColorProperty('disabledText', disabledText))
      ..add(ColorProperty('field', field))
      ..add(ColorProperty('fieldText', fieldText))
      ..add(ColorProperty('selection', selection))
      ..add(ColorProperty('onSelection', onSelection))
      ..add(ColorProperty('focusOnSelection', focusOnSelection))
      ..add(ColorProperty('link', link))
      ..add(ColorProperty('progress', progress))
      ..add(ColorProperty('title', title))
      ..add(ColorProperty('titleEnd', titleEnd))
      ..add(ColorProperty('onTitle', onTitle))
      ..add(ColorProperty('inactiveTitle', inactiveTitle))
      ..add(ColorProperty('inactiveTitleEnd', inactiveTitleEnd))
      ..add(ColorProperty('onInactiveTitle', onInactiveTitle))
      ..add(ColorProperty('tooltip', tooltip))
      ..add(ColorProperty('onTooltip', onTooltip))
      ..add(ColorProperty('desktop', desktop))
      ..add(ColorProperty('secondaryText', secondaryText))
      ..add(ColorProperty('error', error))
      ..add(ColorProperty('divider', divider));
  }
}
