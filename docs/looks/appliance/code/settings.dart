import 'package:appliance_ui/appliance_ui.dart';
import 'package:stint_core/stint_core.dart'
    show LookChoice, LookSettings, LookSlider, cornersAt;
import 'package:ui_core/ui_core.dart' show RawCorner, RawCornerScale;

/// What the documentation lets a reader change in Appliance.
final siteSettings = LookSettings<ApplianceThemeData>([
  LookSlider(
    id: 'corner',
    name: 'Corner radius',
    from: 6,
    to: 14,
    step: 1,
    unit: ' px',
    read: (theme) => theme.shapeScheme.corners.small,
    set: (theme, value) => theme.copyWith(
      shapeScheme: theme.shapeScheme.copyWith(corners: _corners(theme, value)),
    ),
  ),
  LookSlider(
    id: 'relief',
    name: 'Relief',
    from: 30,
    to: 240,
    step: 10,
    unit: '%',
    read: (theme) => theme.moulding.light * 100,
    set: (theme, value) =>
        theme.copyWith(moulding: theme.moulding.copyWith(light: value / 100)),
  ),
  LookChoice(
    id: 'surface',
    name: 'Surface',
    options: const {
      'smooth': 'Smooth',
      'grain': 'Grain',
      'ribbed': 'Ribbed',
      'perforated': 'Perforated',
    },
    read: _surface,
    set: (theme, value) => value == _surface(theme)
        ? theme
        : theme.copyWith(
            texture: ApplianceTexture(
              kind: ApplianceTextureKind.values.byName(value),
              strength: _loud.contains(value) ? .6 : 1,
            ),
          ),
  ),
]);

/// Under words these are drawn weaker.
const _loud = {'ribbed', 'perforated'};

/// What a style's surface looks like from where a reader sits: a stipple is a
/// grain, and satin is smooth.
String _surface(ApplianceThemeData theme) => switch (theme.texture.kind) {
  ApplianceTextureKind.stipple => 'grain',
  ApplianceTextureKind.satin => 'smooth',
  final kind => kind.name,
};

RawCornerScale _corners(ApplianceThemeData theme, double value) => cornersAt(
  theme.shapeScheme.corners,
  value,
  step: RawCorner.small,
  ranges: ApplianceThemeData.shapeRanges,
);
