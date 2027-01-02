import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A small triangle with a [title] that shows and hides [child] below it.
///
/// ```dart
/// MacOsXDisclosure(
///   title: const Text('More choices'),
///   child: const MoreChoices(),
/// )
/// ```
///
/// {@category Containers}
class MacOsXDisclosure extends StatelessWidget {
  /// A [title] that shows and hides [child].
  const MacOsXDisclosure({
    super.key,
    required this.title,
    this.isOpen,
    this.startsOpen = false,
    this.onChanged,
    this.style,
    required this.child,
  });

  /// What is shown with it, usually a [Text].
  final Widget title;

  /// Whether it is open; null lets it keep that itself.
  final bool? isOpen;

  /// Whether it is open at first, when [isOpen] is null.
  final bool startsOpen;

  /// Called with whether it opens, when it is pressed.
  final ValueChanged<bool>? onChanged;

  /// Its style, over [MacOsXThemeData.disclosureStyle].
  ///
  /// Uses only `foregroundColor`, `textStyle` and `mouseCursor`.
  final MacOsXStyle? style;

  /// What it shows.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.disclosureStyle];
    final touched = MacOsXTheme.isTouched(context);
    final back = Directionality.of(context) == TextDirection.rtl;
    return RawDisclosure(
      expanded: isOpen,
      initiallyExpanded: startsOpen,
      onExpansionChanged: onChanged,
      // It turns in three steps of a sixtieth of a second each; what it shows
      // is there at once.
      motion: const RawMotion.timed(
        duration: Duration(milliseconds: 100),
        curve: Curves.linear,
        exact: true,
      ),
      headerBuilder: (context, details) => RawButton(
        onPressed: details.toggle,
        mouseCursor: macOsXCursor(layers),
        builder: (context, states, _) {
          final look = RawStyleOf(layers, states);
          final words = theme.textTheme.body.merge(look.textStyle);
          final line = macOsXLineOf(context, words);
          final scale = macOsXScaleOf(context, words);
          return ConstrainedBox(
            constraints: BoxConstraints(minHeight: touched ? 40 : line),
            child: Row(
              spacing: 4 * scale,
              children: [
                AnimatedBuilder(
                  animation: details.animation,
                  builder: (context, _) => MacOsXPaint(
                    minSize: Size(13 * scale, line),
                    painter: (canvas) {
                      final x = canvas.size.width / 2;
                      final y = canvas.size.height / 2;
                      final turn =
                          details.animation.value.clamp(0, 1) * math.pi / 2;
                      canvas.fill(
                        _triangle(scale).transform(
                          (Matrix4.translationValues(
                            x,
                            y,
                            0,
                          )..rotateZ(back ? math.pi - turn : turn)).storage,
                        ),
                        states.contains(WidgetState.pressed)
                            ? c.disclosurePressed
                            : c.disclosure,
                      );
                      if (states.contains(WidgetState.focused)) {
                        canvas.ring(
                          0,
                          1,
                          canvas.size.width,
                          canvas.size.height - 2,
                          MacOsXRing(c.focus, radius: 3, scale: scale),
                        );
                      }
                    },
                  ),
                ),
                Flexible(
                  child: macOsXLabel(
                    title,
                    style: words,
                    color: look.foregroundColor ?? c.text,
                    maxLines: null,
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bodyBuilder: (context, details) => child,
    );
  }

  // Its tip is at the right.
  static Path _triangle(double scale) => Path()
    ..moveTo(4.5 * scale, 0)
    ..lineTo(-4.5 * scale, 5 * scale)
    ..lineTo(-4.5 * scale, -5 * scale)
    ..close();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          'isOpen',
          value: isOpen,
          ifTrue: 'open',
          ifFalse: 'closed',
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}
