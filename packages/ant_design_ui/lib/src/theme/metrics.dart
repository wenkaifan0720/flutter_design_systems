import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawDevice;

/// Which of Ant Design's sets of components an app shows: the one for a
/// desktop, the same in its large size for a tablet, or Ant Design Mobile.
///
/// It sets the sizes, the corners and the colours, and whether a choice opens
/// as a menu or from the bottom of the screen. A finger or a mouse still decides
/// how a component answers.
///
/// ## Example
///
/// Each device shows its own:
///
/// ```dart
/// class FilmsApp extends StatelessWidget {
///   const FilmsApp({super.key});
///
///   @override
///   Widget build(BuildContext context) => AntApp(
///     device: AntDevice.adaptive(context),
///     home: const Text('Films'),
///   );
/// }
/// ```
///
/// {@category Theme}
enum AntDevice {
  /// Ant Design, for a mouse: buttons and fields 32 high, text of 14.
  desktop,

  /// Ant Design in its large size, for a finger: buttons and fields 40 high
  /// with text of 16, the rest as on a [desktop]. An [AntSize.small] is as large
  /// as a desktop's [AntSize.middle].
  tablet,

  /// Ant Design Mobile: buttons 40 high, rows with text of 17, and choices from
  /// the bottom of the screen.
  mobile;

  /// The one for the device at [context]: [mobile] on a phone, also one held
  /// sideways or its browser, [tablet] on a tablet and [desktop] on a computer,
  /// however small the window is.
  ///
  /// [context] is rebuilt when the answer changes.
  static AntDevice adaptive(BuildContext context) =>
      switch (RawDevice.of(context)) {
        RawDevice.phone => mobile,
        RawDevice.tablet => tablet,
        RawDevice.desktop => desktop,
      };
}

/// The old choice between two sets of components. [AntDevice] has one for a
/// tablet too.
///
/// {@category Theme}
@Deprecated('Use AntDevice. It goes in 2.0.')
enum AntFormFactor {
  /// The set for a desktop: buttons 32 high, text of 14.
  desktop,

  /// The set for a phone: buttons 40 high, rows with text of 17.
  mobile;

  /// The window width from which the desktop set is used.
  static const double breakpoint = 600;

  /// The set for the window of [context]: [mobile] below [breakpoint].
  static AntFormFactor of(BuildContext context) =>
      MediaQuery.sizeOf(context).width < breakpoint ? mobile : desktop;
}

/// How close together the components of a desktop and a tablet are. A phone has
/// only one density.
///
/// {@category Theme}
enum AntDensity {
  /// Buttons 32 high, text of 14.
  standard,

  /// Buttons 28 high, text of 12 and less space, for tools that show a lot.
  compact,
}

/// The sizes of a button, a field and other controls.
///
/// {@category Theme}
enum AntSize {
  /// 24 high on a desktop, 32 on a tablet.
  small,

  /// 32 high on a desktop, 40 on a tablet; the default.
  middle,

  /// 40 high on a desktop and a tablet.
  large,
}

/// The heights of the controls and the spaces between things.
///
/// {@category Theme}
@immutable
class AntMetrics with Diagnosticable {
  /// Sizes with every value given.
  const AntMetrics({
    required this.controlHeight,
    required this.controlHeightSmall,
    required this.controlHeightLarge,
    required this.edge,
    required this.xxs,
    required this.xs,
    required this.sm,
    required this.base,
    required this.md,
    required this.lg,
    required this.xl,
    required this.xxl,
  });

  /// The sizes of a desktop, from the height of a control at
  /// [AntDensity.standard].
  factory AntMetrics.desktop({
    double controlHeight = 32,
    AntDensity density = AntDensity.standard,
  }) {
    final compact = density == AntDensity.compact;
    final height = compact ? controlHeight - 4 : controlHeight;
    return AntMetrics(
      controlHeight: height,
      controlHeightSmall: height * 0.75,
      controlHeightLarge: height * 1.25,
      edge: compact ? 12 : 16,
      xxs: 4,
      xs: compact ? 4 : 8,
      sm: compact ? 8 : 12,
      base: compact ? 8 : 16,
      md: compact ? 16 : 20,
      lg: compact ? 16 : 24,
      xl: 32,
      xxl: 48,
    );
  }

  /// The sizes of a phone.
  static const AntMetrics mobile = AntMetrics(
    controlHeight: 39.8,
    controlHeightSmall: 29,
    controlHeightLarge: 49.2,
    edge: 13,
    xxs: 4,
    xs: 8,
    sm: 12,
    base: 12,
    md: 16,
    lg: 20,
    xl: 32,
    xxl: 48,
  );

  /// These for a tablet: a small control as high as the usual one is here, and
  /// that as high as a large one.
  AntMetrics get forTablet => AntMetrics(
    controlHeight: controlHeightLarge,
    controlHeightSmall: controlHeight,
    controlHeightLarge: controlHeightLarge,
    edge: edge,
    xxs: xxs,
    xs: xs,
    sm: sm,
    base: base,
    md: md,
    lg: lg,
    xl: xl,
    xxl: xxl,
  );

  /// The height of a control.
  final double controlHeight;

  /// The height of a small control.
  final double controlHeightSmall;

  /// The height of a large control.
  final double controlHeightLarge;

  /// The space between the edge of a button and its text: 16, or 12 when
  /// compact.
  final double edge;

  /// The smallest space: 4.
  final double xxs;

  /// The space between an icon and its text: 8, or 4 when compact.
  final double xs;

  /// A space of 12, or 8 when compact.
  final double sm;

  /// The usual space: 16, or 8 when compact.
  final double base;

  /// A space of 20, or 16 when compact.
  final double md;

  /// The space inside a card: 24, or 16 when compact.
  final double lg;

  /// A space of 32.
  final double xl;

  /// A space of 48.
  final double xxl;

  /// The height of a control of [size].
  double height(AntSize size) => switch (size) {
    AntSize.small => controlHeightSmall,
    AntSize.middle => controlHeight,
    AntSize.large => controlHeightLarge,
  };

  List<double> get _all => [
    controlHeight,
    controlHeightSmall,
    controlHeightLarge,
    edge,
    xxs,
    xs,
    sm,
    base,
    md,
    lg,
    xl,
    xxl,
  ];

  @override
  bool operator ==(Object other) =>
      other is AntMetrics && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('controlHeight', controlHeight))
      ..add(DoubleProperty('base', base));
  }
}
