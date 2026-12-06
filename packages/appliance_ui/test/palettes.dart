// Appliance's six palettes as the docs site gives them, for the tests that look at
// every palette: the package's own (warm) and five more, each the warm
// plastic moulded toward a finish with a signal of its own, built with the
// public API (ApplianceColors.from). The package holds warm only; an app
// builds its own palette the same way.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core/ui_core.dart';

/// A palette: its name and swatches, its finish and its signal.
class AppliancePalette {
  /// [named], moulded toward [finish] with [signal]; neither, warm.
  const AppliancePalette(this.named, {this.finish, this.signal});

  /// Its name and swatches, as a palette picker lists them.
  final RawNamedPalette named;

  /// The plastic's tint.
  final Color? finish;

  /// The main key's colour.
  final Color? signal;

  /// [named]'s id.
  String get id => named.id;

  /// Its colours by [brightness].
  ApplianceColors colors(Brightness brightness) => ApplianceColors.from(
    brightness: brightness,
    finish: finish,
    signal: signal,
  );

  /// Its theme by [brightness].
  ApplianceThemeData theme(Brightness brightness, {RawDensity? density}) =>
      ApplianceThemeData(colors: colors(brightness), density: density);
}

/// Warm: warm-white plastic, an orange signal (the package's own).
const warm = AppliancePalette(ApplianceThemeData.defaultPalette);

/// Mint plastic, a petrol signal (not green: the ready lamp is green).
const mint = AppliancePalette(
  RawNamedPalette(
    id: 'mint',
    label: 'Mint',
    swatches: [Color(0xFF0F7C8C), Color(0xFFE7FBF2)],
    darkSwatches: [Color(0xFF0F7C8C), Color(0xFF323836)],
  ),
  finish: Color(0xFFD9EDE4),
  signal: Color(0xFF0F7C8C),
);

/// Cream plastic, a grape signal (not red: the danger lamp is red).
const butter = AppliancePalette(
  RawNamedPalette(
    id: 'butter',
    label: 'Butter',
    swatches: [Color(0xFF7A4FB0), Color(0xFFFFF6DC)],
    darkSwatches: [Color(0xFF7A4FB0), Color(0xFF3A372D)],
  ),
  finish: Color(0xFFF3E7C2),
  signal: Color(0xFF7A4FB0),
);

/// Powder-blue plastic, a blue signal.
const powder = AppliancePalette(
  RawNamedPalette(
    id: 'powder',
    label: 'Powder',
    swatches: [Color(0xFF2F6BC2), Color(0xFFF0F7FF)],
    darkSwatches: [Color(0xFF2F6BC2), Color(0xFF33373B)],
  ),
  finish: Color(0xFFD5E2EF),
  signal: Color(0xFF2F6BC2),
);

/// Pink plastic, a berry signal.
const blush = AppliancePalette(
  RawNamedPalette(
    id: 'blush',
    label: 'Blush',
    swatches: [Color(0xFFA63A8F), Color(0xFFFFF3F4)],
    darkSwatches: [Color(0xFFA63A8F), Color(0xFF3F3436)],
  ),
  finish: Color(0xFFF2DADD),
  signal: Color(0xFFA63A8F),
);

/// Cool grey plastic, an amber signal.
const slate = AppliancePalette(
  RawNamedPalette(
    id: 'slate',
    label: 'Slate',
    swatches: [Color(0xFFF0A81C), Color(0xFFF2F6FD)],
    darkSwatches: [Color(0xFFF0A81C), Color(0xFF33383B)],
  ),
  finish: Color(0xFFCDD2D8),
  signal: Color(0xFFF0A81C),
);

/// All six, warm first.
const appliancePalettes = [warm, mint, butter, powder, blush, slate];

/// The palette [id].
AppliancePalette paletteNamed(String id) =>
    appliancePalettes.firstWhere((p) => p.id == id);
