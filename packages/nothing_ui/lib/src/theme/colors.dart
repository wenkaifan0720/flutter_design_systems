import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The colours of Nothing OS: black, white and greys, with [accent] for the one
/// thing that matters most and [danger] for errors.
///
/// ```dart
/// NothingThemeData.dark().copyWith(
///   colors: NothingColors.dark.copyWith(page: const Color(0xFF000000)),
/// )
/// ```
///
/// {@category Theme}
@immutable
class NothingColors with Diagnosticable {
  /// All colours.
  const NothingColors({
    required this.brightness,
    required this.page,
    required this.card,
    required this.panel,
    required this.menu,
    required this.disc,
    required this.line,
    required this.rim,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.main,
    required this.onMain,
    required this.pick,
    required this.onPick,
    required this.plate,
    required this.onPlate,
    required this.band,
    required this.onBand,
    required this.accent,
    required this.onAccent,
    required this.track,
    required this.trackOn,
    required this.knob,
    required this.knobOn,
    required this.dotOff,
    required this.bar,
    required this.tick,
    required this.glass,
    required this.onGlass,
    required this.danger,
    Color? dangerText,
    required this.success,
    required this.warning,
    required this.scrim,
  }) : dangerText = dangerText ?? danger;

  /// The colours of light mode.
  static const NothingColors light = NothingColors(
    brightness: Brightness.light,
    page: Color(0xFFF1F1F1),
    card: Color(0xFFFCFCFC),
    panel: Color(0xFFE8E8E8),
    menu: Color(0xFFFCFCFC),
    disc: Color(0xFFD4D4D4),
    line: Color(0xFFE3E3E3),
    rim: Color(0xFFC6C6C6),
    ink: Color(0xFF1B1B1B),
    inkMuted: Color(0xFF757575),
    inkFaint: Color(0xFFB3B3B3),
    main: Color(0xFF000000),
    onMain: Color(0xFFF1F1F1),
    pick: Color(0xFF5F5F5F),
    onPick: Color(0xFFFCFCFC),
    plate: Color(0xFF3B3B3B),
    onPlate: Color(0xFFFFFFFF),
    band: Color(0xFF000000),
    onBand: Color(0xFFE2E2E2),
    accent: Color(0xFFFEC700),
    onAccent: Color(0xFF1C1C1C),
    track: Color(0xFFC6C6C6),
    trackOn: Color(0xFF5E5E5E),
    knob: Color(0xFFFFFFFF),
    knobOn: Color(0xFFFFFFFF),
    dotOff: Color(0xFFE0E0E0),
    bar: Color(0xFF343434),
    tick: Color(0xFFA9A9A9),
    glass: Color(0x9EF2F2F2),
    onGlass: Color(0xFFFCFCFC),
    danger: Color(0xFFD71921),
    success: Color(0xFF1F9D57),
    warning: Color(0xFF8A6200),
    scrim: Color(0x99000000),
  );

  /// The colours of dark mode.
  static const NothingColors dark = NothingColors(
    brightness: Brightness.dark,
    page: Color(0xFF1B1B1B),
    card: Color(0xFF303030),
    panel: Color(0xFF2A2A2A),
    menu: Color(0xFF2A2A2A),
    disc: Color(0xFF474747),
    line: Color(0xFF404040),
    rim: Color(0xFF474747),
    ink: Color(0xFFF1F1F1),
    inkMuted: Color(0xFF929292),
    inkFaint: Color(0xFF686868),
    main: Color(0xFFFFFFFF),
    onMain: Color(0xFF1B1B1B),
    pick: Color(0xFFF1F1F1),
    onPick: Color(0xFF1C1C1C),
    plate: Color(0xFFD4D4D4),
    onPlate: Color(0xFF000000),
    band: Color(0xFF555555),
    onBand: Color(0xFFF1F1F1),
    accent: Color(0xFFFEC700),
    onAccent: Color(0xFF1C1C1C),
    track: Color(0xFF474747),
    trackOn: Color(0xFFE2E2E2),
    knob: Color(0xFF1B1B1B),
    knobOn: Color(0xFF1B1B1B),
    dotOff: Color(0xFF434343),
    bar: Color(0xFFECECEC),
    tick: Color(0xFF7D7D7D),
    glass: Color(0x99343434),
    onGlass: Color(0x1BFFFFFF),
    danger: Color(0xFFEC232B),
    dangerText: Color(0xFFFF7075),
    success: Color(0xFF3DDB84),
    warning: Color(0xFFFEC700),
    scrim: Color(0x99000000),
  );

  /// Whether they are for light or dark mode.
  final Brightness brightness;

  /// The background of a page.
  final Color page;

  /// A card, a row in a group and a field.
  final Color card;

  /// A dialog and a side sheet.
  final Color panel;

  /// A menu.
  final Color menu;

  /// A round icon button, the background of segments, and what is empty of a
  /// slider.
  final Color disc;

  /// A line between two things.
  final Color line;

  /// The outline of a button or a field.
  final Color rim;

  /// Text and icons.
  final Color ink;

  /// Text that is less important, such as a second line or a label.
  final Color inkMuted;

  /// The ring of an option that isn't chosen.
  final Color inkFaint;

  /// The main button, and what is on or chosen.
  final Color main;

  /// Text and icons on [main].
  final Color onMain;

  /// The ring of a chosen radio button.
  final Color pick;

  /// Text and icons on [pick]. No component uses it.
  @Deprecated(
    'Nothing stands on pick. This has no effect. '
    'This was deprecated in nothing_ui 1.2.0 and goes in 2.0.',
  )
  final Color onPick;

  /// The switch that a page is about, and the chosen row of a short list.
  final Color plate;

  /// Text and icons on [plate].
  final Color onPlate;

  /// The band with the day above a date picker.
  final Color band;

  /// Text on [band].
  final Color onBand;

  /// The accent colour, for the one thing that matters most on a page, such as
  /// a running timer.
  final Color accent;

  /// Text and icons on [accent].
  final Color onAccent;

  /// A switch that is off.
  final Color track;

  /// A switch that is on.
  final Color trackOn;

  /// The knob of a switch that is off.
  final Color knob;

  /// The knob of a switch that is on.
  final Color knobOn;

  /// A dot or a step that isn't reached.
  final Color dotOff;

  /// A step that is reached, and a line of a chart.
  final Color bar;

  /// A line on a dial.
  final Color tick;

  /// The navigation bar of a phone. The page can be seen through it.
  final Color glass;

  /// The circle behind the open destination in that bar.
  final Color onGlass;

  /// An error, and an action that deletes something.
  final Color danger;

  /// [danger] for text and icons, which is paler in dark mode. If it isn't
  /// given, it is [danger].
  final Color dangerText;

  /// Something that went well.
  final Color success;

  /// Something to be careful about.
  final Color warning;

  /// What dims the page behind a dialog.
  final Color scrim;

  /// Whether they are for dark mode.
  bool get isDark => brightness == Brightness.dark;

  /// The text of a disabled component.
  Color get inkOff => ink.withValues(alpha: ink.a * 0.38);

  /// [color] when it is hovered.
  Color hovered(Color color) => Color.lerp(color, ink, 0.04)!;

  /// [color] when it is pressed.
  Color pressed(Color color) => Color.lerp(color, ink, 0.09)!;

  /// A copy with [color] as the accent colour, and black or white on it,
  /// whichever is easier to read.
  NothingColors withAccent(Color color) => copyWith(
    accent: color,
    onAccent: color.computeLuminance() > 0.3
        ? const Color(0xFF1C1C1C)
        : const Color(0xFFFFFFFF),
  );

  /// These colours for the system setting for more contrast.
  NothingColors get strong {
    Color toInk(double share) => Color.lerp(page, ink, share)!;
    return copyWith(
      line: toInk(0.5),
      rim: toInk(0.62),
      inkMuted: toInk(0.86),
      inkFaint: toInk(0.66),
      track: toInk(0.6),
      dotOff: toInk(0.34),
      tick: toInk(0.66),
      glass: card,
      danger: Color.lerp(danger, ink, isDark ? 0.68 : 0.54),
      dangerText: Color.lerp(dangerText, ink, 0.54),
      success: Color.lerp(success, ink, 0.54),
      warning: Color.lerp(warning, ink, 0.54),
    );
  }

  /// A copy with the given values replaced. A [danger] without a [dangerText]
  /// is for both.
  NothingColors copyWith({
    Brightness? brightness,
    Color? page,
    Color? card,
    Color? panel,
    Color? menu,
    Color? disc,
    Color? line,
    Color? rim,
    Color? ink,
    Color? inkMuted,
    Color? inkFaint,
    Color? main,
    Color? onMain,
    Color? pick,
    @Deprecated(
      'Nothing stands on pick. This has no effect. '
      'This was deprecated in nothing_ui 1.2.0 and goes in 2.0.',
    )
    Color? onPick,
    Color? plate,
    Color? onPlate,
    Color? band,
    Color? onBand,
    Color? accent,
    Color? onAccent,
    Color? track,
    Color? trackOn,
    Color? knob,
    Color? knobOn,
    Color? dotOff,
    Color? bar,
    Color? tick,
    Color? glass,
    Color? onGlass,
    Color? danger,
    Color? dangerText,
    Color? success,
    Color? warning,
    Color? scrim,
  }) => NothingColors(
    brightness: brightness ?? this.brightness,
    page: page ?? this.page,
    card: card ?? this.card,
    panel: panel ?? this.panel,
    menu: menu ?? this.menu,
    disc: disc ?? this.disc,
    line: line ?? this.line,
    rim: rim ?? this.rim,
    ink: ink ?? this.ink,
    inkMuted: inkMuted ?? this.inkMuted,
    inkFaint: inkFaint ?? this.inkFaint,
    main: main ?? this.main,
    onMain: onMain ?? this.onMain,
    pick: pick ?? this.pick,
    onPick: onPick ?? this.onPick,
    plate: plate ?? this.plate,
    onPlate: onPlate ?? this.onPlate,
    band: band ?? this.band,
    onBand: onBand ?? this.onBand,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    track: track ?? this.track,
    trackOn: trackOn ?? this.trackOn,
    knob: knob ?? this.knob,
    knobOn: knobOn ?? this.knobOn,
    dotOff: dotOff ?? this.dotOff,
    bar: bar ?? this.bar,
    tick: tick ?? this.tick,
    glass: glass ?? this.glass,
    onGlass: onGlass ?? this.onGlass,
    danger: danger ?? this.danger,
    dangerText: dangerText ?? danger ?? this.dangerText,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    scrim: scrim ?? this.scrim,
  );

  List<Color> get _all => [
    page,
    card,
    panel,
    menu,
    disc,
    line,
    rim,
    ink,
    inkMuted,
    inkFaint,
    main,
    onMain,
    pick,
    onPick,
    plate,
    onPlate,
    band,
    onBand,
    accent,
    onAccent,
    track,
    trackOn,
    knob,
    knobOn,
    dotOff,
    bar,
    tick,
    glass,
    onGlass,
    danger,
    dangerText,
    success,
    warning,
    scrim,
  ];

  /// Between [a] and [b] at [t].
  static NothingColors lerp(NothingColors a, NothingColors b, double t) {
    if (identical(a, b) || a == b) return a;
    Color l(Color x, Color y) => Color.lerp(x, y, t)!;
    return NothingColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      page: l(a.page, b.page),
      card: l(a.card, b.card),
      panel: l(a.panel, b.panel),
      menu: l(a.menu, b.menu),
      disc: l(a.disc, b.disc),
      line: l(a.line, b.line),
      rim: l(a.rim, b.rim),
      ink: l(a.ink, b.ink),
      inkMuted: l(a.inkMuted, b.inkMuted),
      inkFaint: l(a.inkFaint, b.inkFaint),
      main: l(a.main, b.main),
      onMain: l(a.onMain, b.onMain),
      pick: l(a.pick, b.pick),
      onPick: l(a.onPick, b.onPick),
      plate: l(a.plate, b.plate),
      onPlate: l(a.onPlate, b.onPlate),
      band: l(a.band, b.band),
      onBand: l(a.onBand, b.onBand),
      accent: l(a.accent, b.accent),
      onAccent: l(a.onAccent, b.onAccent),
      track: l(a.track, b.track),
      trackOn: l(a.trackOn, b.trackOn),
      knob: l(a.knob, b.knob),
      knobOn: l(a.knobOn, b.knobOn),
      dotOff: l(a.dotOff, b.dotOff),
      bar: l(a.bar, b.bar),
      tick: l(a.tick, b.tick),
      glass: l(a.glass, b.glass),
      onGlass: l(a.onGlass, b.onGlass),
      danger: l(a.danger, b.danger),
      dangerText: l(a.dangerText, b.dangerText),
      success: l(a.success, b.success),
      warning: l(a.warning, b.warning),
      scrim: l(a.scrim, b.scrim),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NothingColors &&
      other.brightness == brightness &&
      listEquals(other._all, _all);

  @override
  int get hashCode => Object.hash(brightness, Object.hashAll(_all));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('page', page))
      ..add(ColorProperty('card', card))
      ..add(ColorProperty('ink', ink))
      ..add(ColorProperty('main', main))
      ..add(ColorProperty('accent', accent));
  }
}

/// What a banner, a badge or a tag means. It decides the colour.
///
/// {@category Theme}
enum NothingTone {
  /// No special meaning.
  neutral,

  /// Something went well.
  success,

  /// Something to be careful about.
  warning,

  /// Something is wrong, or deletes something.
  danger;

  /// Its colour in [colors], which for [neutral] is that of text.
  Color of(NothingColors colors) => switch (this) {
    neutral => colors.ink,
    success => colors.success,
    warning => colors.warning,
    danger => colors.dangerText,
  };
}
