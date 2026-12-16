import 'package:flutter/foundation.dart';

import 'bands.dart';

/// How strongly Polariscope's material shows: the interference colours of the
/// stress in every part, at rest and under a touch.
///
/// The presets run from [vivid] (thick, strongly birefringent plastic: several
/// orders of colour under a press) through [standard] (the default) and
/// [quiet] (thin plastic: first and second order only) down to [plain], where
/// stress shows as greys of the first order alone. Text stays solid and its
/// contrast holds in every preset: labels sit on relieved material.
///
/// ```dart
/// PolariscopeThemeData.night(effects: PolariscopeEffects.quiet)
/// ```
///
/// {@category Theme}
@immutable
class PolariscopeEffects with Diagnosticable {
  /// Every knob given explicitly; the defaults are [standard]'s.
  const PolariscopeEffects({
    this.orders = 2.4,
    this.residual = 1.0,
    this.press = 1.0,
    this.silhouette = 1.0,
    this.bands = const PolariscopeBands(),
  }) : assert(orders >= 0),
       assert(residual >= 0),
       assert(press >= 0),
       assert(silhouette >= 0 && silhouette <= 1);

  /// Thick, strongly birefringent plastic: a press shows five orders of colour.
  static const PolariscopeEffects vivid = PolariscopeEffects(
    orders: 5.0,
    bands: PolariscopeBands.rich,
  );

  /// Polariscope's default: about two and a half orders under a press.
  static const PolariscopeEffects standard = PolariscopeEffects();

  /// Thin plastic: first and second order only, softer moulding stress.
  static const PolariscopeEffects quiet = PolariscopeEffects(
    orders: 1.2,
    residual: 0.8,
    bands: PolariscopeBands.calm,
  );

  /// Stress as greys of the first order: no interference colours, outlines
  /// and touches still shown.
  static const PolariscopeEffects plain = PolariscopeEffects(
    orders: 0.42,
    residual: 1.4,
    silhouette: 1.0,
    bands: PolariscopeBands.none,
  );

  /// Fringe orders a full press produces: birefringence times thickness.
  ///
  /// The colour of a retardation follows the Michel-Levy chart: up to about
  /// 0.5 order greys and whites, then yellow, red and blue of the first and
  /// second orders, paler pinks and greens beyond.
  final double orders;

  /// The moulding stress left in every part (a skin along its edges and
  /// pockets in its corners), relative to Polariscope's own.
  final double residual;

  /// The load a touch puts on a part, relative to Polariscope's own.
  final double press;

  /// How strongly a part's moulded edge refracts a thin line, 0 to 1.
  final double silhouette;

  /// The bands of colour each piece holds at rest.
  final PolariscopeBands bands;

  /// A copy with the given knobs replaced.
  PolariscopeEffects copyWith({
    double? orders,
    double? residual,
    double? press,
    double? silhouette,
    PolariscopeBands? bands,
  }) => PolariscopeEffects(
    orders: orders ?? this.orders,
    residual: residual ?? this.residual,
    press: press ?? this.press,
    silhouette: silhouette ?? this.silhouette,
    bands: bands ?? this.bands,
  );

  /// Interpolates every knob.
  static PolariscopeEffects lerp(
    PolariscopeEffects a,
    PolariscopeEffects b,
    double t,
  ) => PolariscopeEffects(
    orders: a.orders + (b.orders - a.orders) * t,
    residual: a.residual + (b.residual - a.residual) * t,
    press: a.press + (b.press - a.press) * t,
    silhouette: a.silhouette + (b.silhouette - a.silhouette) * t,
    bands: PolariscopeBands.lerp(a.bands, b.bands, t),
  );

  @override
  bool operator ==(Object other) =>
      other is PolariscopeEffects &&
      other.orders == orders &&
      other.residual == residual &&
      other.press == press &&
      other.silhouette == silhouette &&
      other.bands == bands;

  @override
  int get hashCode => Object.hash(orders, residual, press, silhouette, bands);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('orders', orders))
      ..add(DoubleProperty('residual', residual))
      ..add(DoubleProperty('press', press))
      ..add(DoubleProperty('silhouette', silhouette))
      ..add(DiagnosticsProperty<PolariscopeBands>('bands', bands));
  }
}
