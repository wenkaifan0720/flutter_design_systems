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
/// Win95RefreshIndicator(
///   onRefresh: load,
///   child: ListView(children: rows),
/// )
/// ```
///
/// {@category Lists}
class Win95RefreshIndicator extends StatelessWidget {
  /// Creates a list that loads anew.
  const Win95RefreshIndicator({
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
  /// [Win95ThemeData.refreshIndicatorStyle].
  final Win95Style? style;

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
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final look = Win95StyleOf([style, theme.refreshIndicatorStyle], const {});
    final ink = look.foregroundColor ?? c.progress;
    final times = win95TimesOf(context, theme.textTheme.body);
    final sign = switch (details.mode) {
      RawRefreshIndicatorMode.refresh => const ExcludeSemantics(
        child: Win95WorkMark(state: RawWorkState.working),
      ),
      RawRefreshIndicatorMode.done => ExcludeSemantics(
        child: Win95WorkMark(
          state: RawWorkState.done,
          color: look.foregroundColor,
        ),
      ),
      // An arrow that fills from the top as the user pulls.
      _ => Win95Paint(
        size: const (16, 16),
        painter: (canvas) {
          final full = details.mode == RawRefreshIndicatorMode.armed;
          final filled = full
              ? 13
              : (13 * details.progress.clamp(0.0, 1.0)).floor();
          for (var y = 0; y < 13; y++) {
            final half = y < 6 ? 2 : math.max(0, 12 - y);
            final color = y < filled ? ink : c.shadow;
            canvas.rect(8 - half - 1, 1 + y, 2 * half + 1, 1, color);
          }
        },
      ),
    };
    return Win95GridScope(
      grid: times == 1
          ? Win95Grid.of(context)
          : Win95Grid.of(context).enlarged(times),
      child: Center(child: sign),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
    );
  }
}
