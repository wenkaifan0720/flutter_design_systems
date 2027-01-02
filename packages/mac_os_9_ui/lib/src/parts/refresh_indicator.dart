import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'work_mark.dart';

/// Loads a list anew when the user pulls it down.
///
/// ```dart
/// MacOs9RefreshIndicator(
///   onRefresh: load,
///   child: ListView(children: rows),
/// )
/// ```
///
/// {@category Lists}
class MacOs9RefreshIndicator extends StatelessWidget {
  /// Creates a list that loads anew.
  const MacOs9RefreshIndicator({
    super.key,
    required this.onRefresh,
    this.refreshLabel,
    this.style,
    required this.child,
  });

  /// Loads the list. The sign stays until it is done.
  final Future<void> Function() onRefresh;

  /// What a screen reader calls the action.
  final String? refreshLabel;

  /// How it differs from the theme's
  /// [MacOs9ThemeData.refreshIndicatorStyle].
  final MacOs9Style? style;

  /// The list.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawRefreshIndicator(
    onRefresh: onRefresh,
    refreshLabel: refreshLabel,
    triggerDistance: 80,
    restExtent: 40,
    indicatorBuilder: (context, details) => SizedBox(
      height: details.extent,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.bottomCenter,
          minHeight: 0,
          maxHeight: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: _sign(context, details),
          ),
        ),
      ),
    ),
    child: child,
  );

  Widget _sign(BuildContext context, RawRefreshIndicatorDetails details) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final look = MacOs9StyleOf([style, theme.refreshIndicatorStyle], const {});
    final ink = look.foregroundColor ?? c.accent.deep;
    final times = macOs9TimesOf(context, theme.textTheme.body);
    final sign = switch (details.mode) {
      RawRefreshIndicatorMode.refresh => const ExcludeSemantics(
        child: MacOs9WorkMark(state: RawWorkState.working),
      ),
      RawRefreshIndicatorMode.done => ExcludeSemantics(
        child: MacOs9WorkMark(
          state: RawWorkState.done,
          color: look.foregroundColor,
        ),
      ),
      // An arrow that fills from the top as the user pulls.
      _ => MacOs9Paint(
        size: const (16, 16),
        painter: (canvas) {
          final full = details.mode == RawRefreshIndicatorMode.armed;
          final filled = full
              ? 13
              : (13 * details.progress.clamp(0.0, 1.0)).floor();
          for (var y = 0; y < 13; y++) {
            final half = y < 6 ? 2 : math.max(0, 12 - y);
            final color = y < filled ? ink : c.shades[10];
            canvas.rect(8 - half - 1, 1 + y, 2 * half + 1, 1, color);
          }
        },
      ),
    };
    return MacOs9GridScope(
      grid: times == 1
          ? MacOs9Grid.of(context)
          : MacOs9Grid.of(context).enlarged(times),
      child: Center(child: sign),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
    );
  }
}
