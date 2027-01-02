import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'bevel_button.dart';
import 'common.dart';
import 'joint.dart';
import 'window_scope.dart';

/// Keeps a chat or a log at its end while rows arrive. Once the user has
/// scrolled away it shows a button that leads back, with how many are new.
///
/// ```dart
/// MacOs9FollowEnd(
///   controller: scrolls,
///   newCount: unread,
///   child: ListView(controller: scrolls, children: messages),
/// )
/// ```
///
/// {@category Lists}
class MacOs9FollowEnd extends StatelessWidget {
  /// Creates a list that stays at its end.
  const MacOs9FollowEnd({
    super.key,
    required this.controller,
    this.keepInView,
    this.alignment = Alignment.bottomCenter,
    this.newCount = 0,
    this.newLabel,
    this.onFollowingChanged,
    this.semanticLabel,
    this.style,
    required this.child,
  });

  /// The scroll position of the list.
  final ScrollController controller;

  /// The key of a row that must not leave the view, such as the question that
  /// a long answer belongs to.
  final GlobalKey? keepInView;

  /// Where the button stands.
  final AlignmentGeometry alignment;

  /// How many rows came since the user scrolled away.
  final int newCount;

  /// Writes [newCount], if it isn't to be "3 new".
  final String Function(int count)? newLabel;

  /// Called when the list begins or ceases to stay at its end.
  final ValueChanged<bool>? onFollowingChanged;

  /// What a screen reader calls the button.
  final String? semanticLabel;

  /// How its button differs from the theme's [MacOs9ThemeData.followEndStyle].
  final MacOs9Style? style;

  /// The list.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final name = semanticLabel ?? words.followEndLabel;
    final count = newCount > 0
        ? (newLabel ?? words.newCountLabel)(newCount)
        : null;
    return RawFollowEnd(
      controller: controller,
      keepInView: keepInView,
      alignment: alignment,
      onFollowingChanged: onFollowingChanged,
      motion:
          style?.motion ??
          MacOs9Theme.of(context).followEndStyle?.motion ??
          const RawMotion.timed(duration: Duration(milliseconds: 200)),
      builder: (context, details, list) => Stack(
        fit: StackFit.passthrough,
        children: [
          list,
          if (!details.isFollowing)
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Align(
                  alignment: details.alignment,
                  child: _button(context, details, name, count),
                ),
              ),
            ),
        ],
      ),
      child: child,
    );
  }

  Widget _button(
    BuildContext context,
    RawFollowEndDetails details,
    String name,
    String? count,
  ) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final layers = [style, theme.followEndStyle, theme.bevelButtonStyle];
    final touched = MacOs9Theme.isTouched(context);
    return RawTapTargetPadding(
      child: RawButton(
        onPressed: details.toEnd,
        semanticLabel: count == null ? name : '$count, $name',
        excludeSemantics: true,
        mouseCursor: macOs9Cursor(layers),
        builder: (context, own, _) {
          final states = macOs9Shown(context, own);
          final look = MacOs9StyleOf(layers, states);
          final pressed = states.contains(WidgetState.pressed);
          final ink = look.foregroundColor ?? (pressed ? c.onPressed : c.text);
          final text = look.text(theme.textTheme.body);
          final times = macOs9TimesOf(context, text);
          final least = touched ? 32 : 22;
          return MacOs9Paint(
            minSize: look.pixelMinimumSize(grid) ?? (least, least),
            painter: (canvas) {
              final w = canvas.width, h = canvas.height;
              canvas
                ..rect(2, h, w - 2, 1, const Color(0x55000000))
                ..rect(w, 2, 1, h - 2, const Color(0x55000000));
              macOs9BevelFace(canvas, c, pressed: pressed);
              if (look.backgroundColor case final color?) {
                canvas.rect(3, 3, w - 6, h - 6, color);
              }
              if (states.contains(WidgetState.focused)) {
                macOs9BevelFocus(canvas, c, MacOs9Joint.none);
              }
            },
            child: macOs9Padding(
              context,
              MacOs9Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MacOs9Paint(
                    size: (7 * times, 4 * times),
                    painter: (canvas) => canvas.picture(
                      macOs9ArrowDown,
                      0,
                      0,
                      c,
                      color: ink,
                      times: times,
                    ),
                  ),
                  if (count != null) ...[
                    SizedBox(width: grid.size(6)),
                    macOs9Label(Text(count), style: text, color: ink),
                  ],
                ],
              ),
              start: count == null ? 7 : 10,
              end: count == null ? 7 : 10,
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('newCount', newCount, defaultValue: 0))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: Alignment.bottomCenter,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
