import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'icon.dart';
import 'icon_button.dart';
import 'tone.dart';

/// A message across a page that stays until it is settled, such as that there is
/// no connection.
///
/// ```dart
/// Win95Banner(
///   tone: Win95Tone.caution,
///   message: const Text('You are working offline.'),
///   actions: [Win95Button(onPressed: retry, child: const Text('Retry'))],
///   onDismiss: hide,
/// )
/// ```
///
/// {@category Status}
class Win95Banner extends StatelessWidget {
  /// A message across the width there is.
  const Win95Banner({
    super.key,
    this.tone = Win95Tone.info,
    this.title,
    required this.message,
    this.icon,
    this.actions = const [],
    this.onDismiss,
    this.style,
  });

  /// What the message is about; its sign says so.
  final Win95Tone tone;

  /// A short title above the [message].
  final Widget? title;

  /// What there is to say.
  final Widget message;

  /// An icon instead of the sign of the [tone], 16 pixels wide and high.
  final Widget? icon;

  /// What can be done about it, usually [Win95Button]s.
  final List<Widget> actions;

  /// Called when its close button is pressed; null for no such button.
  final VoidCallback? onDismiss;

  /// Its style, over [Win95ThemeData.bannerStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `padding` and `textStyle`.
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    final look = Win95StyleOf([style, theme.bannerStyle], const {});
    final ink = look.foregroundColor ?? c.onTooltip;
    final words = look.text(theme.textTheme.body);
    final side = touched ? 12 : 8;
    final room =
        look.pixelPadding(grid, Directionality.of(context)) ??
        (
          left: side,
          top: touched ? 10 : 6,
          right: side,
          bottom: touched ? 10 : 7,
        );
    final times = win95TimesOf(context, words);
    final line = win95LineOf(context, words);
    // The first line is beside the middle of the close button, or of the sign.
    final beside = onDismiss == null
        ? 16 * times
        : touched
        ? 40
        : 23 * times;
    final lift = math.max(0, (beside - line) ~/ 2);
    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title case final title?)
          win95Label(
            context,
            title,
            style: words.copyWith(fontWeight: FontWeight.w700),
            color: ink,
            maxLines: null,
          ),
        win95Label(context, message, style: words, color: ink, maxLines: null),
        if (actions.isNotEmpty)
          win95Padding(
            context,
            Wrap(
              spacing: grid.size(6),
              runSpacing: grid.size(6),
              children: actions,
            ),
            top: 8,
          ),
      ],
    );
    return Semantics(
      container: true,
      liveRegion: true,
      child: Win95Paint(
        painter: (canvas) => canvas
          ..rect(
            0,
            0,
            canvas.width,
            canvas.height,
            look.backgroundColor ?? c.tooltip,
          )
          ..edge(Win95Edge.status, c),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            grid.size(room.left),
            grid.size(room.top),
            grid.size(room.right),
            grid.size(room.bottom),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              win95Padding(
                context,
                ExcludeSemantics(
                  child: win95Icon(
                    context,
                    icon ?? Win95ToneSign(tone),
                    times: times,
                    color: ink,
                  ),
                ),
                top: math.max(0, lift - (16 * times - line) ~/ 2),
              ),
              SizedBox(width: grid.size(8)),
              Expanded(child: win95Padding(context, text, top: lift)),
              if (onDismiss case final close?)
                win95Padding(
                  context,
                  Win95IconButton(
                    onPressed: close,
                    icon: const Win95Icon(Win95Icons.close),
                    semanticLabel: RawWidgetsLocalizations.of(context)
                        .closeButtonLabel,
                  ),
                  start: 8,
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Win95Tone>('tone', tone))
      ..add(ObjectFlagProperty<VoidCallback>.has('onDismiss', onDismiss))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
