import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import 'colors.dart';
import 'effects.dart';
import 'fonts.dart';
import 'merge.dart';

/// Streamline's type: Jost, a geometric sans of the period's posters and
/// dials, printed on enamel and engraved in chrome.
///
/// {@category Theme}
@immutable
class StreamlineTextTheme with Diagnosticable {
  /// A type scale with every style given.
  const StreamlineTextTheme({
    required this.display,
    required this.title,
    required this.heading,
    required this.body,
    required this.label,
    required this.small,
    required this.overline,
    required this.legend,
    this.capitals = true,
  });

  /// Streamline's type scale in [colors]' inks.
  factory StreamlineTextTheme.from(StreamlineColors colors) {
    TextStyle jost(
      double size,
      FontWeight weight,
      Color color, {
      double? height,
      double? tracking,
    }) => TextStyle(
      fontFamily: streamlineFontFamily,
      fontFamilyFallback: streamlineFontFamilyFallback,
      package: streamlineFontPackage,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: tracking,
      color: color,
    );
    return StreamlineTextTheme(
      display: jost(
        25,
        FontWeight.w600,
        colors.ink,
        height: 1.15,
        tracking: 2.4,
      ),
      title: jost(21, FontWeight.w600, colors.ink, height: 1.25, tracking: 0.6),
      heading: jost(
        17,
        FontWeight.w600,
        colors.ink,
        height: 1.3,
        tracking: 0.3,
      ),
      body: jost(15.5, FontWeight.w400, colors.ink, height: 1.35),
      label: jost(14, FontWeight.w500, colors.ink, height: 1.3),
      small: jost(13, FontWeight.w400, colors.inkSoft, height: 1.35),
      overline: jost(
        11.5,
        FontWeight.w600,
        colors.inkSoft,
        height: 1.3,
        tracking: 2.2,
      ),
      legend: jost(
        13.5,
        FontWeight.w600,
        colors.ink,
        height: 1.2,
        tracking: 1.5,
      ),
    );
  }

  /// Hero numbers and page names, in capitals.
  final TextStyle display;

  /// Screen and dialog titles.
  final TextStyle title;

  /// Section headings.
  final TextStyle heading;

  /// Running text.
  final TextStyle body;

  /// Field labels, list rows, menu rows.
  final TextStyle label;

  /// Help, captions and secondary text.
  final TextStyle small;

  /// Small headings over a group, in capitals.
  final TextStyle overline;

  /// The words on keys, in capitals.
  final TextStyle legend;

  /// Whether [legend], [overline] and [display] words print in capitals.
  ///
  /// Capitals follow the language, as [upperCaseFor] prints them: a Turkish
  /// `i` keeps its dot, and Greek drops its accents.
  final bool capitals;

  /// [text] as a legend, overline or display line prints it: in capitals
  /// for [locale] when [capitals] is on.
  String caps(String text, Locale? locale) =>
      capitals ? upperCaseFor(text, locale) : text;

  /// A copy with the given styles replaced.
  StreamlineTextTheme copyWith({
    TextStyle? display,
    TextStyle? title,
    TextStyle? heading,
    TextStyle? body,
    TextStyle? label,
    TextStyle? small,
    TextStyle? overline,
    TextStyle? legend,
    bool? capitals,
  }) => StreamlineTextTheme(
    display: display ?? this.display,
    title: title ?? this.title,
    heading: heading ?? this.heading,
    body: body ?? this.body,
    label: label ?? this.label,
    small: small ?? this.small,
    overline: overline ?? this.overline,
    legend: legend ?? this.legend,
    capitals: capitals ?? this.capitals,
  );

  @override
  bool operator ==(Object other) =>
      other is StreamlineTextTheme &&
      other.display == display &&
      other.title == title &&
      other.heading == heading &&
      other.body == body &&
      other.label == label &&
      other.small == small &&
      other.overline == overline &&
      other.legend == legend &&
      other.capitals == capitals;

  @override
  int get hashCode => Object.hash(
    display,
    title,
    heading,
    body,
    label,
    small,
    overline,
    legend,
    capitals,
  );
}

/// The corner radii and bezel widths of Streamline's parts. Keys and chips
/// are stadiums.
///
/// {@category Theme}
@immutable
class StreamlineShapes with Diagnosticable {
  /// Shapes with the given radii and widths; the defaults are Streamline's.
  const StreamlineShapes({
    this.field = 14,
    this.card = 22,
    this.menu = 16,
    this.row = 12,
    this.dialog = 24,
    this.bezel = 3,
  });

  /// A text field's window.
  final double field;

  /// A card's chrome frame.
  final double card;

  /// A menu's plate.
  final double menu;

  /// A highlighted row in a menu or list.
  final double row;

  /// A dialog's chrome frame.
  final double dialog;

  /// The width of a card's chrome bezel; keys and fields scale from it.
  final double bezel;

  /// A copy with the given values replaced.
  StreamlineShapes copyWith({
    double? field,
    double? card,
    double? menu,
    double? row,
    double? dialog,
    double? bezel,
  }) => StreamlineShapes(
    field: field ?? this.field,
    card: card ?? this.card,
    menu: menu ?? this.menu,
    row: row ?? this.row,
    dialog: dialog ?? this.dialog,
    bezel: bezel ?? this.bezel,
  );

  @override
  bool operator ==(Object other) =>
      other is StreamlineShapes &&
      other.field == field &&
      other.card == card &&
      other.menu == menu &&
      other.row == row &&
      other.dialog == dialog &&
      other.bezel == bezel;

  @override
  int get hashCode => Object.hash(field, card, menu, row, dialog, bezel);
}

/// Everything a Streamline part reads: palette, type, shapes, effects and
/// the glyphs ui_core's parts draw.
///
/// ```dart
/// StreamlineApp(
///   theme: StreamlineThemeData.day(),
///   darkTheme: StreamlineThemeData.night(),
///   home: const Today(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class StreamlineThemeData with Diagnosticable {
  /// A theme of the given parts; Streamline's own by day where one is null.
  StreamlineThemeData({
    StreamlineColors? colors,
    StreamlineTextTheme? textTheme,
    this.shapes = const StreamlineShapes(),
    this.effects = StreamlineEffects.standard,
    RawGlyphs? glyphs,
    this.merges = const StreamlineMerges(),
  }) : colors = colors ?? const StreamlineColors.day(),
       textTheme =
           textTheme ??
           StreamlineTextTheme.from(colors ?? const StreamlineColors.day()),
       glyphs = glyphs ?? streamlineGlyphs;

  /// Cream enamel and silver chrome.
  factory StreamlineThemeData.day({
    StreamlineEffects effects = StreamlineEffects.standard,
  }) => StreamlineThemeData(
    colors: const StreamlineColors.day(),
    effects: effects,
  );

  /// The Space night: navy enamel, chrome reflecting a dark sky and warm lamps.
  factory StreamlineThemeData.night({
    StreamlineEffects effects = StreamlineEffects.standard,
  }) => StreamlineThemeData(
    colors: const StreamlineColors.night(),
    effects: effects,
  );

  /// A theme from a few colours, as [StreamlineColors.from] makes them.
  factory StreamlineThemeData.from({
    required Brightness brightness,
    Color? accent,
    Color? enamel,
    Color? page,
    Color? ink,
    StreamlineEffects effects = StreamlineEffects.standard,
  }) => StreamlineThemeData(
    colors: StreamlineColors.from(
      brightness: brightness,
      accent: accent,
      enamel: enamel,
      page: page,
      ink: ink,
    ),
    effects: effects,
  );

  /// The palette.
  final StreamlineColors colors;

  /// The type.
  final StreamlineTextTheme textTheme;

  /// Radii and bezel widths.
  final StreamlineShapes shapes;

  /// Finish, reflections, ornament and lamp glow.
  final StreamlineEffects effects;

  /// The glyphs ui_core's parts draw.
  final RawGlyphs glyphs;

  /// How each kind of part relates to the surface it stands on
  /// ([StreamlineMerge]): every part sits in a seat on a card, a dialog or a
  /// bar unless given. A [StreamlineMergeScope] stands over it.
  ///
  /// ```dart
  /// StreamlineThemeData.day().copyWith(
  ///   merges: const StreamlineMerges(
  ///     byKind: {StreamlineButton: StreamlineMerge.separate},
  ///   ),
  /// )
  /// ```
  final StreamlineMerges merges;

  /// Day or Space night.
  Brightness get brightness => colors.brightness;

  /// A copy with the given parts replaced. New [colors] bring the type's inks
  /// unless [textTheme] is given too.
  StreamlineThemeData copyWith({
    StreamlineColors? colors,
    StreamlineTextTheme? textTheme,
    StreamlineShapes? shapes,
    StreamlineEffects? effects,
    RawGlyphs? glyphs,
    StreamlineMerges? merges,
  }) => StreamlineThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (colors != null && colors != this.colors
            ? StreamlineTextTheme.from(colors)
                  .copyWith(capitals: this.textTheme.capitals)
            : this.textTheme),
    shapes: shapes ?? this.shapes,
    effects: effects ?? this.effects,
    glyphs: glyphs ?? this.glyphs,
    merges: merges ?? this.merges,
  );

  @override
  bool operator ==(Object other) =>
      other is StreamlineThemeData &&
      other.colors == colors &&
      other.textTheme == textTheme &&
      other.shapes == shapes &&
      other.effects == effects &&
      other.glyphs == glyphs &&
      other.merges == merges;

  @override
  int get hashCode =>
      Object.hash(colors, textTheme, shapes, effects, glyphs, merges);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<StreamlineColors>('colors', colors))
      ..add(DiagnosticsProperty<StreamlineEffects>('effects', effects))
      ..add(
        DiagnosticsProperty<StreamlineMerges>(
          'merges',
          merges,
          defaultValue: const StreamlineMerges(),
        ),
      );
  }
}

/// Gives the parts below it a [StreamlineThemeData].
///
/// {@category Theme}
class StreamlineTheme extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  /// Gives [data] to [child].
  const StreamlineTheme({super.key, required this.data, required super.child});

  /// The theme.
  final StreamlineThemeData data;

  /// Streamline's minimum tap targets: 36 by 36 for a finger, the height of its small button and its chips, and
  /// 24 by 24 for a pointer. A part drawn smaller (a checkbox's box, a page
  /// dot, a field's key, a wheel's column) takes a tap over that much round
  /// its face; a part drawn at least that size keeps its size and spacing.
  /// [StreamlineHost] (in [StreamlineApp]) declares them round the app unless a `RawTapTargetScope` above it
  /// declares the app's own, so an app raises them to a platform's
  /// guideline round its app:
  ///
  /// ```dart
  /// RawTapTargetScope(targets: RawTapTargets.material, child: StreamlineApp(...))
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets(touch: Size.square(36));

  static final StreamlineThemeData _fallback = StreamlineThemeData();

  /// The nearest theme, or Streamline's day theme when there is none.
  static StreamlineThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StreamlineTheme>()?.data ??
      _fallback;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      StreamlineTheme(data: data, child: child);

  @override
  bool updateShouldNotify(StreamlineTheme oldWidget) => data != oldWidget.data;
}
