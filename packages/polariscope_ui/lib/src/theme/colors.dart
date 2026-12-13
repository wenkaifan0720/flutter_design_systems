import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Polariscope's palette: the neutral body of the plastic (the lamp's light
/// leaking through it) and the ink printed on it.
///
/// Interference colours are not in the palette: they are the material's, and
/// follow the stress. Night is the dark field (crossed polarisers), day the
/// light field (parallel ones).
///
/// {@category Theme}
@immutable
class PolariscopeColors with Diagnosticable {
  /// A palette of the given colours.
  const PolariscopeColors({
    required this.brightness,
    required this.stage,
    required this.plate,
    required this.raised,
    required this.ink,
    required this.inkSoft,
    required this.inkFaint,
    required this.rule,
    required this.key,
    required this.onKey,
    required this.info,
    required this.success,
    required this.warning,
    required this.danger,
    required this.onDanger,
    required this.annealed,
    required this.annealedInk,
    required this.scrim,
    required this.selection,
  });

  /// Night: the dark field. Plastic is black until stress lights it.
  const PolariscopeColors.night()
    : brightness = Brightness.dark,
      stage = const Color(0xFF050607),
      plate = const Color(0xFF0B0D0F),
      raised = const Color(0xFF0F1114),
      ink = const Color(0xFFEEF1F4),
      inkSoft = const Color(0xFFA6AEB7),
      inkFaint = const Color(0xFF6F7780),
      rule = const Color(0xFF22262B),
      key = const Color(0xFFE9EDF1),
      onKey = const Color(0xFF0B0D10),
      info = const Color(0xFF8CC8FF),
      success = const Color(0xFF79DFB0),
      warning = const Color(0xFFFFCF7A),
      danger = const Color(0xFFFF8F8F),
      onDanger = const Color(0xFF1B0B0D),
      annealed = const Color(0xFF191C20),
      annealedInk = const Color(0xFF6C737C),
      scrim = const Color(0xAA000000),
      selection = const Color(0x10FFFFFF);

  /// Day: the light field. Plastic is white until stress colours it.
  const PolariscopeColors.day()
    : brightness = Brightness.light,
      stage = const Color(0xFFEBEAE5),
      plate = const Color(0xFFFBFBF9),
      raised = const Color(0xFFFFFFFF),
      ink = const Color(0xFF14171A),
      inkSoft = const Color(0xFF525A63),
      inkFaint = const Color(0xFF7D848C),
      rule = const Color(0xFFDAD9D3),
      key = const Color(0xFF16191C),
      onKey = const Color(0xFFFBFBF9),
      info = const Color(0xFF1459A0),
      success = const Color(0xFF0B6A4F),
      warning = const Color(0xFF8A5100),
      danger = const Color(0xFFB0233A),
      onDanger = const Color(0xFFFFFFFF),
      annealed = const Color(0xFFE2E2DE),
      annealedInk = const Color(0xFF8B9096),
      scrim = const Color(0x88111111),
      selection = const Color(0x0B000000);

  /// A palette built from a few colours: [key] is the printed ink of primary
  /// actions and selections; the body follows [brightness] unless given.
  factory PolariscopeColors.from({
    required Brightness brightness,
    Color? key,
    Color? onKey,
    Color? stage,
    Color? plate,
    Color? ink,
    Color? danger,
  }) {
    final base = brightness == Brightness.dark
        ? const PolariscopeColors.night()
        : const PolariscopeColors.day();
    return base.copyWith(
      key: key,
      onKey: onKey ?? (key == null ? null : _onColor(key)),
      stage: stage,
      plate: plate,
      raised: plate,
      ink: ink,
      danger: danger,
    );
  }

  static Color _onColor(Color c) => c.computeLuminance() > 0.35
      ? const Color(0xFF0B0D10)
      : const Color(0xFFFBFBF9);

  /// Night or day.
  final Brightness brightness;

  /// The page: the bench under the specimens.
  final Color stage;

  /// A plate: cards, sheets, dialogs, bars.
  final Color plate;

  /// A part on a plate: a button, a chip.
  final Color raised;

  /// Text and icons.
  final Color ink;

  /// Secondary text.
  final Color inkSoft;

  /// Hints and disabled text on the plate.
  final Color inkFaint;

  /// Hairlines between rows.
  final Color rule;

  /// The printed face of a primary action or a selection.
  final Color key;

  /// Text on [key].
  final Color onKey;

  /// Information.
  final Color info;

  /// Success.
  final Color success;

  /// Warning.
  final Color warning;

  /// Errors and destructive actions.
  final Color danger;

  /// Text on [danger].
  final Color onDanger;

  /// A disabled part's body: annealed plastic, no stress left.
  final Color annealed;

  /// Text on [annealed].
  final Color annealedInk;

  /// Under a dialog.
  final Color scrim;

  /// A selected row's wash.
  final Color selection;

  /// Whether this is the light field.
  bool get isDay => brightness == Brightness.light;

  /// A copy with the given colours replaced.
  PolariscopeColors copyWith({
    Brightness? brightness,
    Color? stage,
    Color? plate,
    Color? raised,
    Color? ink,
    Color? inkSoft,
    Color? inkFaint,
    Color? rule,
    Color? key,
    Color? onKey,
    Color? info,
    Color? success,
    Color? warning,
    Color? danger,
    Color? onDanger,
    Color? annealed,
    Color? annealedInk,
    Color? scrim,
    Color? selection,
  }) => PolariscopeColors(
    brightness: brightness ?? this.brightness,
    stage: stage ?? this.stage,
    plate: plate ?? this.plate,
    raised: raised ?? this.raised,
    ink: ink ?? this.ink,
    inkSoft: inkSoft ?? this.inkSoft,
    inkFaint: inkFaint ?? this.inkFaint,
    rule: rule ?? this.rule,
    key: key ?? this.key,
    onKey: onKey ?? this.onKey,
    info: info ?? this.info,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
    onDanger: onDanger ?? this.onDanger,
    annealed: annealed ?? this.annealed,
    annealedInk: annealedInk ?? this.annealedInk,
    scrim: scrim ?? this.scrim,
    selection: selection ?? this.selection,
  );

  @override
  bool operator ==(Object other) =>
      other is PolariscopeColors &&
      other.brightness == brightness &&
      other.stage == stage &&
      other.plate == plate &&
      other.raised == raised &&
      other.ink == ink &&
      other.inkSoft == inkSoft &&
      other.inkFaint == inkFaint &&
      other.rule == rule &&
      other.key == key &&
      other.onKey == onKey &&
      other.info == info &&
      other.success == success &&
      other.warning == warning &&
      other.danger == danger &&
      other.onDanger == onDanger &&
      other.annealed == annealed &&
      other.annealedInk == annealedInk &&
      other.scrim == scrim &&
      other.selection == selection;

  @override
  int get hashCode => Object.hashAll([
    brightness,
    stage,
    plate,
    raised,
    ink,
    inkSoft,
    inkFaint,
    rule,
    key,
    onKey,
    info,
    success,
    warning,
    danger,
    onDanger,
    annealed,
    annealedInk,
    scrim,
    selection,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('stage', stage))
      ..add(ColorProperty('plate', plate))
      ..add(ColorProperty('ink', ink))
      ..add(ColorProperty('key', key));
  }
}
