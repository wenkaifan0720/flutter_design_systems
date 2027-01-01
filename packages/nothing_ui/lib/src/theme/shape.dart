import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The corners of Nothing OS's components.
///
/// ```dart
/// // Everything square but the switches and the knobs.
/// NothingThemeData.light(corners: const NothingCorners.all(0))
/// ```
///
/// {@category Theme}
@immutable
class NothingCorners with Diagnosticable {
  /// Corners from single values; the defaults are those of Nothing OS.
  const NothingCorners({
    this.control = double.infinity,
    this.field = 11,
    this.group = 16,
    this.inner = 4,
    this.card = 24,
    this.dialog = 28,
    this.menu = 16,
    this.sheet = 24,
  });

  /// The same [radius] for all components.
  const NothingCorners.all(double radius)
    : control = radius,
      field = radius,
      group = radius,
      inner = radius,
      card = radius,
      dialog = radius,
      menu = radius,
      sheet = radius;

  /// A button, a chip, segments and a search field.
  final double control;

  /// A text field.
  final double field;

  /// The outer corners of a group of rows.
  final double group;

  /// The corners between two rows of a group.
  final double inner;

  /// A card.
  final double card;

  /// A dialog.
  final double dialog;

  /// A menu.
  final double menu;

  /// The upper corners of a sheet.
  final double sheet;

  List<double> get _all => [
    control,
    field,
    group,
    inner,
    card,
    dialog,
    menu,
    sheet,
  ];

  /// Between [a] and [b] at [t].
  static NothingCorners lerp(NothingCorners a, NothingCorners b, double t) {
    if (a == b) return a;
    double l(double x, double y) =>
        x.isFinite && y.isFinite ? lerpDouble(x, y, t)! : (t < 0.5 ? x : y);
    return NothingCorners(
      control: l(a.control, b.control),
      field: l(a.field, b.field),
      group: l(a.group, b.group),
      inner: l(a.inner, b.inner),
      card: l(a.card, b.card),
      dialog: l(a.dialog, b.dialog),
      menu: l(a.menu, b.menu),
      sheet: l(a.sheet, b.sheet),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NothingCorners && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('control', control))
      ..add(DoubleProperty('field', field))
      ..add(DoubleProperty('group', group))
      ..add(DoubleProperty('inner', inner))
      ..add(DoubleProperty('card', card))
      ..add(DoubleProperty('dialog', dialog))
      ..add(DoubleProperty('menu', menu))
      ..add(DoubleProperty('sheet', sheet));
  }
}

/// The device that the components are made for. It sets their [density] and the
/// least size that can be pressed, and nothing else.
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
///   Widget build(BuildContext context) => NothingApp(
///     device: NothingDevice.adaptive(context),
///     home: const Text('Films'),
///   );
/// }
/// ```
///
/// {@category Theme}
enum NothingDevice {
  /// A computer: fields 44 high, rows 42.
  desktop(NothingDensity.compact),

  /// A phone or a tablet: fields and rows 56 high. On a computer that is used with
  /// a finger, such as a till, a mouse gets the same room.
  mobile(NothingDensity.standard);

  const NothingDevice(this.density);

  /// How large the components are.
  final NothingDensity density;

  /// The one for the device at [context]: [mobile] on a phone and a tablet, also
  /// in their browsers, and [desktop] on a computer, however small the window
  /// is.
  ///
  /// [context] is rebuilt when the answer changes.
  static NothingDevice adaptive(BuildContext context) =>
      RawInput.forPlatform(RawPlatformScope.of(context)) == RawInput.pointer
      ? desktop
      : mobile;
}

/// How large components and their text are. [NothingDevice] sets it.
///
/// {@category Theme}
enum NothingDensity {
  /// The sizes for a phone and a tablet, with rows 52 high.
  standard,

  /// The sizes for a desktop, with rows 44 high.
  compact;

  /// The density if a theme has none and no device: [compact] on a computer,
  /// [standard] on a phone and a tablet.
  static NothingDensity of(BuildContext context) =>
      NothingDevice.adaptive(context).density;
}
