import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Keeps a chat or a log at its end while rows arrive. Once the user has
/// scrolled away it shows a button that leads back, with how many are new.
///
/// ```dart
/// Win95FollowEnd(
///   controller: scrolls,
///   newCount: unread,
///   child: ListView(controller: scrolls, children: messages),
/// )
/// ```
///
/// {@category Lists}
class Win95FollowEnd extends StatelessWidget {
  /// Creates a list that stays at its end.
  const Win95FollowEnd({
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

  /// How its button differs from the theme's [Win95ThemeData.followEndStyle].
  final Win95Style? style;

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
          Win95Theme.of(context).followEndStyle?.motion ??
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
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final layers = [style, theme.followEndStyle, theme.buttonStyle];
    final touched = Win95Theme.isTouched(context);
    return RawTapTargetPadding(
      child: RawButton(
        onPressed: details.toEnd,
        semanticLabel: count == null ? name : '$count, $name',
        excludeSemantics: true,
        mouseCursor: win95Cursor(layers),
        builder: (context, own, _) {
          final states = own;
          final look = Win95StyleOf(layers, states);
          final pressed = states.contains(WidgetState.pressed);
          final ink = look.foregroundColor ?? c.text;
          final text = look.text(theme.textTheme.body);
          final times = win95TimesOf(context, text);
          final least = touched ? 32 : 23;
          final shift = pressed ? 1 : 0;
          return Win95Paint(
            minSize: look.pixelMinimumSize(grid) ?? (least, least),
            painter: (canvas) {
              final w = canvas.width, h = canvas.height;
              canvas
                ..rect(0, 0, w, h, look.backgroundColor ?? c.face)
                ..edge(pressed ? Win95Edge.pressed : Win95Edge.button, c);
              if (states.contains(WidgetState.focused)) {
                canvas.dots(3, 3, w - 6, h - 6, c.text);
              }
            },
            child: win95Padding(
              context,
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Win95Paint(
                    size: (7 * times, 4 * times),
                    painter: (canvas) =>
                        canvas.bitmap(win95ArrowDown, 0, 0, ink, times: times),
                  ),
                  if (count != null) ...[
                    SizedBox(width: grid.size(6)),
                    win95Label(context, Text(count), style: text, color: ink),
                  ],
                ],
              ),
              start: (count == null ? 7 : 10) + shift,
              top: 2 * shift,
              end: (count == null ? 7 : 10) - shift,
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
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
