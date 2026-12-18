import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import 'colors.dart';
import 'dye.dart';
import 'effects.dart';
import '../material/merge.dart';

/// The typeface Polariscope sets its words in, Archivo, bundled with the
/// package.
const String polariscopeFontFamily = 'Archivo';

/// The package Archivo comes from.
const String polariscopeFontPackage = 'polariscope_ui';

/// Polariscope's type: an engineering grotesque printed on the plastic.
///
/// {@category Theme}
@immutable
class PolariscopeTextTheme with Diagnosticable {
  /// A text theme of the given styles.
  const PolariscopeTextTheme({
    required this.display,
    required this.title,
    required this.heading,
    required this.body,
    required this.label,
    required this.small,
    required this.caption,
  });

  /// Polariscope's type in [colors], set in [fontFamily] (from
  /// [fontPackage]) when given.
  factory PolariscopeTextTheme.from(
    PolariscopeColors colors, {
    String? fontFamily,
    String? fontPackage,
  }) {
    final family = fontFamily ?? polariscopeFontFamily;
    final package = fontFamily == null ? polariscopeFontPackage : fontPackage;
    TextStyle face(
      double size,
      double line,
      FontWeight weight, {
      double tracking = 0,
      Color? color,
    }) => TextStyle(
      inherit: false,
      fontFamily: family,
      package: package,
      fontSize: size,
      height: line / size,
      fontWeight: weight,
      fontVariations: [FontVariation.weight(weight.value.toDouble())],
      letterSpacing: tracking * size,
      color: color ?? colors.ink,
      leadingDistribution: TextLeadingDistribution.even,
      decoration: TextDecoration.none,
      textBaseline: TextBaseline.alphabetic,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return PolariscopeTextTheme(
      display: face(28, 34, FontWeight.w600, tracking: -0.02),
      title: face(20, 26, FontWeight.w600, tracking: -0.015),
      heading: face(16.5, 22, FontWeight.w600, tracking: -0.01),
      body: face(15, 22, FontWeight.w400),
      label: face(15, 20, FontWeight.w500),
      small: face(13, 18, FontWeight.w500, color: colors.inkSoft),
      caption: face(
        12,
        16,
        FontWeight.w500,
        tracking: 0.01,
        color: colors.inkSoft,
      ),
    );
  }

  /// A screen's headline.
  final TextStyle display;

  /// A dialog's or a section's title.
  final TextStyle title;

  /// A card's heading.
  final TextStyle heading;

  /// Running text.
  final TextStyle body;

  /// A control's label.
  final TextStyle label;

  /// Supporting text.
  final TextStyle small;

  /// Captions and axis labels.
  final TextStyle caption;

  @override
  bool operator ==(Object other) =>
      other is PolariscopeTextTheme &&
      other.display == display &&
      other.title == title &&
      other.heading == heading &&
      other.body == body &&
      other.label == label &&
      other.small == small &&
      other.caption == caption;

  @override
  int get hashCode =>
      Object.hash(display, title, heading, body, label, small, caption);
}

/// The corner radii of Polariscope's parts.
///
/// {@category Theme}
@immutable
class PolariscopeShapes with Diagnosticable {
  /// Radii of the given sizes.
  const PolariscopeShapes({
    this.control = 14,
    this.small = 10,
    this.field = 10,
    this.plate = 18,
    this.dialog = 22,
  }) : assert(control >= 0),
       assert(small >= 0),
       assert(field >= 0),
       assert(plate >= 0),
       assert(dialog >= 0);

  /// Buttons, segmented controls, tab bars, menus, toasts.
  final double control;

  /// Small buttons, text buttons.
  final double small;

  /// Text fields and selects.
  final double field;

  /// Cards and sheets.
  final double plate;

  /// Dialogs.
  final double dialog;

  @override
  bool operator ==(Object other) =>
      other is PolariscopeShapes &&
      other.control == control &&
      other.small == small &&
      other.field == field &&
      other.plate == plate &&
      other.dialog == dialog;

  @override
  int get hashCode => Object.hash(control, small, field, plate, dialog);
}

/// Polariscope's theme: its [colors], [textTheme], [shapes], how strongly the
/// material shows ([effects]), the accent [dye] and the glyphs ui_core's
/// parts draw ([glyphs]).
///
/// ```dart
/// PolariscopeApp(
///   theme: PolariscopeThemeData.day(),
///   darkTheme: PolariscopeThemeData.night(),
///   home: const Today(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class PolariscopeThemeData with Diagnosticable {
  /// A theme of the given parts; Polariscope's own by night where one is null.
  PolariscopeThemeData({
    PolariscopeColors? colors,
    PolariscopeTextTheme? textTheme,
    this.shapes = const PolariscopeShapes(),
    this.effects = PolariscopeEffects.standard,
    this.dye = PolariscopeDye.clear,
    RawGlyphs? glyphs,
    this.merges = const PolariscopeMerges(),
  }) : colors = colors ?? const PolariscopeColors.night(),
       textTheme =
           textTheme ??
           PolariscopeTextTheme.from(colors ?? const PolariscopeColors.night()),
       glyphs = glyphs ?? polariscopeGlyphs;

  /// The dark field: black plastic lit by its stress; with a [dye], its key
  /// ink is the dye's.
  factory PolariscopeThemeData.night({
    PolariscopeEffects effects = PolariscopeEffects.standard,
    PolariscopeDye dye = PolariscopeDye.clear,
  }) => PolariscopeThemeData(
    colors: _dyed(const PolariscopeColors.night(), dye),
    effects: effects,
    dye: dye,
  );

  /// The light field: white plastic coloured by its stress; with a [dye], its
  /// key ink is the dye's.
  factory PolariscopeThemeData.day({
    PolariscopeEffects effects = PolariscopeEffects.standard,
    PolariscopeDye dye = PolariscopeDye.clear,
  }) => PolariscopeThemeData(
    colors: _dyed(const PolariscopeColors.day(), dye),
    effects: effects,
    dye: dye,
  );

  /// A theme from a few colours, as [PolariscopeColors.from] makes them. With
  /// a [dye] and no [key], the key ink is the dye's.
  factory PolariscopeThemeData.from({
    required Brightness brightness,
    Color? key,
    Color? onKey,
    Color? stage,
    Color? plate,
    Color? ink,
    Color? danger,
    PolariscopeEffects effects = PolariscopeEffects.standard,
    PolariscopeDye dye = PolariscopeDye.clear,
  }) {
    final dyed = key == null ? dye.inkFor(brightness) : null;
    return PolariscopeThemeData(
      colors: PolariscopeColors.from(
        brightness: brightness,
        key: key ?? dyed?.$1,
        onKey: onKey ?? dyed?.$2,
        stage: stage,
        plate: plate,
        ink: ink,
        danger: danger,
      ),
      effects: effects,
      dye: dye,
    );
  }

  // [colors] with the key ink of [dye]; clear gives back the field's own.
  static PolariscopeColors _dyed(PolariscopeColors colors, PolariscopeDye dye) {
    final dyed = dye.inkFor(colors.brightness);
    final own = colors.isDay
        ? const PolariscopeColors.day()
        : const PolariscopeColors.night();
    return colors.copyWith(
      key: dyed?.$1 ?? own.key,
      onKey: dyed?.$2 ?? own.onKey,
    );
  }

  /// The palette.
  final PolariscopeColors colors;

  /// The type.
  final PolariscopeTextTheme textTheme;

  /// The corner radii.
  final PolariscopeShapes shapes;

  /// How strongly the material shows.
  final PolariscopeEffects effects;

  /// The accent dyed into the plastic; [PolariscopeDye.clear] for none.
  final PolariscopeDye dye;

  /// The glyphs ui_core's parts draw.
  final RawGlyphs glyphs;

  /// Whether a part inside a piece of plastic (a key in a dialog, a field on
  /// a card, a card on a sheet) is cut from that piece and shows its bands
  /// running on across its outline ([PolariscopeMerge.merge]), or is a piece
  /// of its own laid on it ([PolariscopeMerge.separate]), by kind of part:
  /// the part's widget type, such as `PolariscopeCard`. Every part merges by
  /// default. A [PolariscopeMergeScope] round a part or a subtree comes
  /// first; a part given bands of its own is always a piece of its own, and
  /// so is a part with no piece round it.
  ///
  /// ```dart
  /// final theme = PolariscopeThemeData(
  ///   merges: const PolariscopeMerges(
  ///     byKind: {PolariscopeCard: PolariscopeMerge.separate},
  ///   ),
  /// );
  /// ```
  final PolariscopeMerges merges;

  /// Night or day.
  Brightness get brightness => colors.brightness;

  /// A copy with the given parts replaced. A new [dye] brings its key ink
  /// unless [colors] are given too.
  PolariscopeThemeData copyWith({
    PolariscopeColors? colors,
    PolariscopeTextTheme? textTheme,
    PolariscopeShapes? shapes,
    PolariscopeEffects? effects,
    PolariscopeDye? dye,
    RawGlyphs? glyphs,
    PolariscopeMerges? merges,
  }) {
    final palette =
        colors ??
        (dye != null && dye != this.dye ? _dyed(this.colors, dye) : null);
    return PolariscopeThemeData(
      colors: palette ?? this.colors,
      textTheme:
          textTheme ??
          (palette != null && palette != this.colors
              ? PolariscopeTextTheme.from(palette)
              : this.textTheme),
      shapes: shapes ?? this.shapes,
      effects: effects ?? this.effects,
      dye: dye ?? this.dye,
      glyphs: glyphs ?? this.glyphs,
      merges: merges ?? this.merges,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PolariscopeThemeData &&
      other.colors == colors &&
      other.textTheme == textTheme &&
      other.shapes == shapes &&
      other.effects == effects &&
      other.dye == dye &&
      other.glyphs == glyphs &&
      other.merges == merges;

  @override
  int get hashCode =>
      Object.hash(colors, textTheme, shapes, effects, dye, glyphs, merges);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<PolariscopeColors>('colors', colors))
      ..add(DiagnosticsProperty<PolariscopeEffects>('effects', effects))
      ..add(DiagnosticsProperty<PolariscopeDye>('dye', dye))
      ..add(
        DiagnosticsProperty<PolariscopeMerges>(
          'merges',
          merges,
          defaultValue: const PolariscopeMerges(),
        ),
      );
  }
}

/// Gives the parts below it a [PolariscopeThemeData].
///
/// {@category Theme}
class PolariscopeTheme extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  /// Gives [data] to [child].
  const PolariscopeTheme({super.key, required this.data, required super.child});

  /// The theme.
  final PolariscopeThemeData data;

  /// Polariscope's minimum tap targets: 32 by 32 for a finger, the height of its small button and its chips, and
  /// 24 by 24 for a pointer. A part drawn smaller (a checkbox's box, a page
  /// dot, a field's key, a wheel's column) takes a tap over that much round
  /// its face; a part drawn at least that size keeps its size and spacing.
  /// [PolariscopeHost] (in [PolariscopeApp]) declares them round the app unless a `RawTapTargetScope` above it
  /// declares the app's own, so an app raises them to a platform's
  /// guideline round its app:
  ///
  /// ```dart
  /// RawTapTargetScope(targets: RawTapTargets.material, child: PolariscopeApp(...))
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets(touch: Size.square(32));

  static final PolariscopeThemeData _fallback = PolariscopeThemeData();

  /// The nearest theme, or Polariscope's night theme when there is none.
  static PolariscopeThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PolariscopeTheme>()?.data ??
      _fallback;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      PolariscopeTheme(data: data, child: child);

  @override
  bool updateShouldNotify(PolariscopeTheme oldWidget) => data != oldWidget.data;
}
