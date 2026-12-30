import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:stint_core/stint_core.dart' show LookSettings, LookSlider;

/// What the documentation lets a reader change in Ant Design, by the names its
/// makers gave it: three of the values from which they work out all others.
final siteSettings = LookSettings<AntThemeData>([
  LookSlider(
    id: 'corner',
    name: 'Base Border Radius',
    from: 0,
    to: 12,
    step: 1,
    unit: ' px',
    read: (theme) => theme.desktop.corners.base,
    set: (theme, value) {
      // Under the makers' own corner the round ends go along, from 24, half of
      // the tallest usual control.
      final own = theme.desktop.corners.base;
      final most = value < own ? 24 * value / own : null;
      return theme.copyWith(
        desktop: theme.desktop.copyWith(
          corners: AntCorners.desktop(value).copyWith(fullMaxRadius: most),
        ),
        mobile: theme.mobile.copyWith(
          corners: AntCorners.mobile(value).copyWith(fullMaxRadius: most),
        ),
      );
    },
  ),
  LookSlider(
    id: 'text',
    name: 'Default Font Size',
    from: 12,
    to: 16,
    step: 1,
    unit: ' px',
    read: (theme) => theme.desktop.textTheme.base.fontSize!,
    set: (theme, value) => theme.copyWith(
      desktop: theme.desktop.copyWith(
        textTheme: AntTextTheme.desktop(
          theme.desktop.colors,
          fontSize: value,
          density: _density(theme),
        ),
      ),
      mobile: theme.mobile.copyWith(
        textTheme: AntTextTheme.mobile(theme.mobile.colors, fontSize: value),
      ),
    ),
  ),
  LookSlider(
    id: 'height',
    name: 'Base Control Height',
    where: 'On a computer',
    from: 28,
    to: 40,
    step: 2,
    unit: ' px',
    read: (theme) =>
        theme.desktop.metrics.controlHeight +
        (_density(theme) == AntDensity.compact ? 4 : 0),
    set: (theme, value) => theme.copyWith(
      desktop: theme.desktop.copyWith(
        metrics: AntMetrics.desktop(
          controlHeight: value,
          density: _density(theme),
        ),
      ),
    ),
  ),
]);

/// The theme is made at a density and doesn't say at which.
AntDensity _density(AntThemeData theme) =>
    theme.desktop.metrics.edge < AntMetrics.desktop().edge
    ? AntDensity.compact
    : AntDensity.standard;
