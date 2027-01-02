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

/// A message that stays on the page until what it speaks of is over.
///
/// A message that comes and goes is a toast, see [showMacOs9Toast]; one that
/// has to be answered is a [MacOs9Alert].
///
/// ```dart
/// MacOs9Banner(
///   tone: MacOs9Tone.caution,
///   title: const Text('Sync paused'),
///   message: const Text('Edits will sync when you reconnect.'),
/// )
/// ```
///
/// {@category Status}
class MacOs9Banner extends StatelessWidget {
  /// Draws a message across the width there is.
  const MacOs9Banner({
    super.key,
    this.tone = MacOs9Tone.info,
    this.title,
    required this.message,
    this.icon,
    this.actions = const [],
    this.onDismiss,
    this.style,
  });

  /// What the message is about; its colour and its sign follow.
  final MacOs9Tone tone;

  /// A short title above the [message].
  final Widget? title;

  /// What there is to say.
  final Widget message;

  /// A picture instead of the sign of the [tone], 16 pixels wide and high.
  final Widget? icon;

  /// What can be done about it, usually a [MacOs9Button].
  final List<Widget> actions;

  /// Called when the close box is pressed. Null leaves the box out.
  final VoidCallback? onDismiss;

  /// How it looks where it differs from [MacOs9ThemeData.bannerStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final touched = MacOs9Theme.isTouched(context);
    final look = MacOs9StyleOf([style, theme.bannerStyle], const {});
    final (ground, strong) = macOs9ToneColors(c, tone);
    final ink = look.foregroundColor ?? c.text;
    final heading = look.text(theme.textTheme.body);
    final times = macOs9TimesOf(context, heading);
    final side = touched ? 12 : 8;
    final room =
        look.pixelPadding(grid, Directionality.of(context)) ??
        (left: side, top: side, right: side, bottom: side);
    return Semantics(
      container: true,
      liveRegion: true,
      child: MacOs9Paint(
        painter: (canvas) {
          final w = canvas.width, h = canvas.height;
          canvas
            ..rect(0, 0, w, h, strong)
            ..rect(1, 1, w - 2, h - 2, look.backgroundColor ?? ground)
            ..rect(1, 1, 3, h - 2, strong);
        },
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            grid.size(room.left),
            grid.size(room.top),
            grid.size(room.right),
            grid.size(room.bottom),
          ),
          child: macOs9Padding(
            context,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: macOs9Icon(
                    context,
                    icon ?? MacOs9ToneSign(tone),
                    times: times,
                  ),
                ),
                SizedBox(width: grid.size(8)),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (title case final title?)
                        macOs9Label(
                          title,
                          style: heading,
                          color: ink,
                          maxLines: null,
                        ),
                      macOs9Padding(
                        context,
                        macOs9Label(
                          message,
                          style: theme.textTheme.list,
                          color: ink,
                          maxLines: null,
                        ),
                        top: 1,
                      ),
                      if (actions.isNotEmpty)
                        macOs9Padding(
                          context,
                          Wrap(
                            spacing: grid.size(12),
                            runSpacing: grid.size(8),
                            children: actions,
                          ),
                          top: touched ? 10 : 8,
                        ),
                    ],
                  ),
                ),
                if (onDismiss case final close?)
                  macOs9Padding(
                    context,
                    MacOs9IconButton(
                      onPressed: close,
                      icon: const MacOs9Icon(MacOs9Icons.close),
                      semanticLabel: RawWidgetsLocalizations.of(context)
                          .closeButtonLabel,
                    ),
                    start: 8,
                  ),
              ],
            ),
            start: 3,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<MacOs9Tone>('tone', tone))
      ..add(ObjectFlagProperty<VoidCallback>.has('onDismiss', onDismiss))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
