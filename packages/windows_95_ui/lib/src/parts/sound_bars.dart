import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';

/// A recorded sound as bars, such as in a voice message. What has been heard is
/// in the accent colour; a press or the arrow keys go to another place.
///
/// ```dart
/// Win95SoundBars(
///   levels: levels,
///   position: position,
///   duration: const Duration(seconds: 24),
///   onSeek: player.seek,
/// )
/// ```
///
/// {@category Status}
class Win95SoundBars extends StatelessWidget {
  /// Creates the bars of a sound that is [duration] long.
  const Win95SoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    this.onSeek,
    this.semanticLabel,
    this.style,
  }) : level = null;

  /// Creates the bars of a recording that goes on, with the [level] of now.
  const Win95SoundBars.recording(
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

  /// How it differs from the theme's [Win95ThemeData.soundBarsStyle].
  final Win95Style? style;

  Widget _bars(BuildContext context, RawSoundBarsDetails details) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final look = Win95StyleOf([style, theme.soundBarsStyle], details.states);
    final count = details.bars.length;
    // Green on black, as on the screen of an oscilloscope.
    final lit = look.foregroundColor ?? const Color(0xFF00FF00);
    final dim = Color.lerp(lit, const Color(0xFF000000), .5)!;
    return Win95Paint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas
          ..rect(0, 0, w, h, look.backgroundColor ?? const Color(0xFF000000))
          ..edge(Win95Edge.field, c);
        final each = count == 0 ? 0.0 : w / count;
        final heard = (w * details.played).round();
        for (final (i, level) in details.bars.indexed) {
          final x = ((i - details.shift) * each).round();
          final tall = math.max(2, 2 * ((h - 8) * level / 2).round());
          final y = (h - tall) ~/ 2;
          for (
            var line = math.max(2, x);
            line < math.min(w - 2, x + 3);
            line++
          ) {
            canvas.rect(
              line,
              y,
              1,
              tall,
              line < heard || this.level != null ? lit : dim,
            );
          }
        }
        if (onSeek != null || heard > 0) {
          canvas.rect(
            math.max(2, math.min(w - 3, heard)),
            2,
            1,
            h - 4,
            const Color(0xFFFFFFFF),
          );
        }
        if (details.states.contains(WidgetState.focused)) {
          canvas.dots(2, 2, w - 4, h - 4, const Color(0xFFFFFF7F));
        }
      },
      child: const SizedBox.expand(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final extent = Win95Grid.of(context).size(5);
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
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
