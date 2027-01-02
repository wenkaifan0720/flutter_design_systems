import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A recorded sound as bars, such as in a voice message. What has been heard is
/// in the accent colour; a press or the arrow keys go to another place.
///
/// ```dart
/// MacOs9SoundBars(
///   levels: levels,
///   position: position,
///   duration: const Duration(seconds: 24),
///   onSeek: player.seek,
/// )
/// ```
///
/// {@category Status}
class MacOs9SoundBars extends StatelessWidget {
  /// Creates the bars of a sound that is [duration] long.
  const MacOs9SoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    this.onSeek,
    this.semanticLabel,
    this.style,
  }) : level = null;

  /// Creates the bars of a recording that goes on, with the [level] of now.
  const MacOs9SoundBars.recording(
    double this.level, {
    super.key,
    this.semanticLabel,
    this.style,
  }) : levels = const [],
       position = Duration.zero,
       duration = Duration.zero,
       onSeek = null;

  /// How loud the sound is along its length, from 0 to 1.
  final List<double> levels;

  /// How much of it has been heard.
  final Duration position;

  /// How long it is.
  final Duration duration;

  /// Called with the place the user goes to.
  final ValueChanged<Duration>? onSeek;

  /// How loud it is now, from 0 to 1, while it is recorded.
  final double? level;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// How it differs from the theme's [MacOs9ThemeData.soundBarsStyle].
  final MacOs9Style? style;

  Widget _bars(BuildContext context, RawSoundBarsDetails details) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final look = MacOs9StyleOf([style, theme.soundBarsStyle], details.states);
    final count = details.bars.length;
    return MacOs9Paint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        final each = count == 0 ? 0.0 : w / count;
        final heard = (w * details.played).round();
        for (final (i, level) in details.bars.indexed) {
          final x = ((i - details.shift) * each).round();
          final tall = math.max(2, 2 * (h * level / 2).round());
          final y = (h - tall) ~/ 2;
          for (var line = math.max(0, x); line < math.min(w, x + 3); line++) {
            canvas.rect(
              line,
              y,
              1,
              tall,
              line < heard
                  ? look.foregroundColor ??
                        (c.isDark ? c.accent.base : c.accent.deep)
                  : look.backgroundColor ?? c.shades[c.isDark ? 15 : 7],
            );
          }
        }
        if (onSeek != null || heard > 0) {
          canvas.rect(math.min(w - 1, heard), 0, 1, h, c.text);
        }
        if (details.states.contains(WidgetState.focused)) {
          macOs9FocusLines(canvas, 0, 0, w, h, c.focus);
        }
      },
      child: const SizedBox.expand(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final extent = MacOs9Grid.of(context).size(5);
    return switch (level) {
      final level? => RawSoundBars.recording(
        level: level,
        barExtent: extent,
        semanticLabel: semanticLabel,
        builder: _bars,
      ),
      null => RawSoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
        barExtent: extent,
        semanticLabel: semanticLabel,
        builder: _bars,
      ),
    };
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Duration>('position', position))
      ..add(DiagnosticsProperty<Duration>('duration', duration))
      ..add(DoubleProperty('level', level, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
