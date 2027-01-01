import 'dart:math' show max, min;

import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawCorner, RawCornerScale, RawShapeRanges;

/// One setting of a design system that the documentation lets a reader change
/// while its app runs. [T] is what the design system's app takes: its theme.
///
/// It has no default of its own: [read] takes the value from the theme, so a
/// style sets it by itself. A value is written as an address has it.
@immutable
sealed class LookSetting<T> {
  const LookSetting({
    required this.id,
    required this.name,
    this.note,
    this.where,
    this.goneWith,
  });

  /// Its name in an address, in letters alone: `wobble-40`.
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// One short line under it: what it leaves as it is, or what goes with it.
  final String? note;

  /// Where it is seen, if a page seldom shows it, in a line of its own. A
  /// component's page has no need of it: it shows only what is seen there.
  final String? where;

  /// The setting, by its id, and its value with which this one does nothing and
  /// goes away: how high a light stands with no light.
  final (String id, String value)? goneWith;

  /// Every value a reader can give it. The first and the last are its ends; all
  /// are something an app could ship.
  List<String> get values;

  /// What a page writes for [value], as adjust.js does.
  String words(String value);

  /// The value in a theme.
  String read(T theme);

  /// The theme with the value.
  T set(T theme, String value);
}

/// A slider.
final class LookSlider<T> extends LookSetting<T> {
  const LookSlider({
    required super.id,
    required super.name,
    required this.from,
    required this.to,
    required this.step,
    required this._read,
    required this._set,
    this.unit = '',
    this.first,
    this.last,
    super.note,
    super.where,
    super.goneWith,
  });

  final double from, to, step;

  /// What stands after a value: ` px`, `%`.
  final String unit;

  /// The words that stand for the first and the last value.
  final String? first, last;

  final double Function(T theme) _read;
  final T Function(T theme, double value) _set;

  @override
  List<String> get values => [
    for (var i = 0; from + i * step <= to + step / 2; i++)
      _shortNumber(from + i * step),
  ];

  @override
  String words(String value) => switch (value) {
    _ when value == values.first => first ?? '$value$unit',
    _ when value == values.last => last ?? '$value$unit',
    _ => '$value$unit',
  };

  @override
  String read(T theme) => _shortNumber(_read(theme));

  @override
  T set(T theme, String value) => switch (double.tryParse(value)) {
    final value? when value.isFinite => _set(theme, value.clamp(from, to)),
    _ => theme,
  };
}

/// A switch.
final class LookSwitch<T> extends LookSetting<T> {
  const LookSwitch({
    required super.id,
    required super.name,
    required this._read,
    required this._set,
    super.note,
    super.where,
    super.goneWith,
  });

  final bool Function(T theme) _read;
  final T Function(T theme, bool on) _set;

  @override
  List<String> get values => const ['off', 'on'];

  @override
  String words(String value) => value == 'on' ? 'On' : 'Off';

  @override
  String read(T theme) => _read(theme) ? 'on' : 'off';

  @override
  T set(T theme, String value) =>
      values.contains(value) ? _set(theme, value == 'on') : theme;
}

/// One of two to six things by name.
final class LookChoice<T> extends LookSetting<T> {
  const LookChoice({
    required super.id,
    required super.name,
    required this.options,
    required this._read,
    required this._set,
    this.inOrder = false,
    this.styleOnly = const {},
    super.note,
    super.where,
    super.goneWith,
  });

  /// Each value, in letters alone, with its name as a person reads it.
  final Map<String, String> options;

  /// Whether [options] go from the least to the most of one thing: they are the
  /// stops of a slider then, each by its name.
  final bool inOrder;

  /// Those of [options] that a style alone has, as a frame drawn for it: a page
  /// says it by its name and offers it to nobody, so that none of the others
  /// is marked. [inOrder], it lies between its neighbours.
  final Set<String> styleOnly;

  final String Function(T theme) _read;
  final T Function(T theme, String value) _set;

  @override
  List<String> get values => [
    for (final value in options.keys)
      if (!styleOnly.contains(value)) value,
  ];

  @override
  String words(String value) => options[value]!;

  @override
  String read(T theme) => _read(theme);

  @override
  T set(T theme, String value) =>
      values.contains(value) ? _set(theme, value) : theme;
}

/// The settings of a design system the documentation offers.
@immutable
class LookSettings<T> {
  const LookSettings(this.all, {this.computers});

  /// In the order they stand.
  final List<LookSetting<T>> all;

  /// Its designs for a computer where it has several, the usual one first. A
  /// page offers them among its devices, in place of Desktop, and not under
  /// Adjust. In an address this is `device-windows`.
  final LookChoice<T>? computers;

  /// [theme] with [values], by the settings' ids.
  T apply(T theme, Map<String, String> values) {
    var changed = theme;
    for (final setting in [?computers, ...all]) {
      if (values[setting.id] case final value?) {
        changed = setting.set(changed, value);
      }
    }
    return changed;
  }

  /// [theme] with what the page round the app has changed ([LookAdjustments]).
  T on(BuildContext context, T theme) =>
      apply(theme, LookAdjustments.of(context));
}

/// What a reader has changed on the page round the app, for the design
/// system's theme below.
class LookAdjustments extends InheritedWidget {
  const LookAdjustments({
    required this.values,
    required super.child,
    super.key,
  });

  /// The changed settings alone, by their ids.
  final Map<String, String> values;

  static Map<String, String> of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LookAdjustments>()?.values ??
      const {};

  /// The values of an address: `corner-12_surface-grain`.
  static Map<String, String> parse(String? text) => {
    for (final part in (text ?? '').split('_'))
      if (part.indexOf('-') case final at when at > 0)
        part.substring(0, at): part.substring(at + 1),
  };

  @override
  bool updateShouldNotify(LookAdjustments old) =>
      !mapEquals(values, old.values);
}

/// [own], a theme's corners, with the corner of [step] at [value]: every step
/// goes along. Down to 0 they shrink alike. Upwards each grows as much, to the
/// end of its range in [ranges]; one above [step] never stays under it, and one
/// that is past its range already stays. [extraSmall] is that step's end where
/// its range's would make a tick box round.
///
/// Round ends go along: from [step]'s own value on a pill is a pill, under it
/// its corner shrinks as the others do, from 24, half of the tallest usual
/// control, so that the first step down changes nothing abruptly.
RawCornerScale cornersAt(
  RawCornerScale own,
  double value, {
  required RawCorner step,
  required RawShapeRanges ranges,
  double? extraSmall,
}) {
  final from = own.radius(step);
  double at(RawCorner corner, double most) {
    final radius = own.radius(corner);
    if (corner == step) return value;
    if (value <= from) {
      return from == 0
          ? radius
          : (radius * value / from * 2).roundToDouble() / 2;
    }
    final end = [
      radius,
      most,
      if (corner.index > step.index) value,
    ].reduce(max);
    return min(radius + value - from, end);
  }

  return own.copyWith(
    fullMaxRadius: value < from
        ? (own.fullMaxRadius ?? _roundEnd) * value / from
        : null,
    extraSmall: at(RawCorner.extraSmall, extraSmall ?? ranges.extraSmall.max),
    small: at(RawCorner.small, ranges.small.max),
    medium: at(RawCorner.medium, ranges.medium.max),
    large: at(RawCorner.large, ranges.large.max),
    extraLarge: at(RawCorner.extraLarge, ranges.extraLarge.max),
  );
}

/// Half of the tallest usual control: what a round end reaches before
/// [cornersAt] holds it.
const double _roundEnd = 24;

/// A corner that is no step of the scale [corners], a row's or a mark's:
/// [radius], as much smaller as [cornersAt] makes a round end.
double cornerWith(RawCornerScale corners, double radius) =>
    radius * min(1, (corners.fullMaxRadius ?? _roundEnd) / _roundEnd);

/// [value] without zeros at its end: 12, 0.5.
String _shortNumber(double value) =>
    value.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
