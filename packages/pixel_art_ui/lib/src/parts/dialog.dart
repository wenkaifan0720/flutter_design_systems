import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/motion.dart';
import '../theme/materials.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A dialog's window: a double frame, [title], [content] and [actions] at
/// its end, with the same room on every side.
///
/// ```dart
/// showPixelDialog<bool>(
///   context: context,
///   builder: (context) => PixelDialog(
///     title: const Text('Delete book?'),
///     content: const Text('Its notes go with it.'),
///     actions: [
///       PixelButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep')),
///       PixelButton.primary(isDestructiveAction: true, onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
///     ],
///   ),
/// )
/// ```
///
/// {@category Overlays}
class PixelDialog extends StatelessWidget {
  /// A dialog reading [title].
  const PixelDialog({
    super.key,
    required this.title,
    this.content,
    this.actions = const [],
    this.semanticLabel,
  });

  /// Its title: usually a [Text].
  final Widget title;

  /// What it says.
  final Widget? content;

  /// Its buttons, the main one last.
  final List<Widget> actions;

  /// What a screen reader calls it, when the title is not enough.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final drop = theme.effects.light ? 2 : 0;
    final words = content;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: grid.art(200)),
      child: PixelPaint(
        painter: (canvas) =>
            canvas.window(colors: c, effects: theme.effects, double: true),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            grid.art(8),
            grid.art(7),
            grid.art(8),
            grid.art(7 + drop),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The title and the words scroll when the window has no room
              // for them (a phone on its side, large text); the actions stay.
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: pixelLabel(
                          title,
                          style: theme.textTheme.title,
                          color: c.text,
                          maxLines: null,
                        ),
                      ),
                      if (words != null) ...[
                        const PixelGapY(4),
                        pixelLabel(
                          words,
                          style: theme.textTheme.body,
                          color: c.textMuted,
                          maxLines: null,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (actions.isNotEmpty) ...[
                const PixelGapY(8),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: grid.art(4),
                  runSpacing: grid.art(3),
                  children: actions,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('actions', actions.length));
  }
}

/// Shows [builder]'s dialog over a dithered scrim (never a tinted veil),
/// unrolling from a bar to its full height in four frames (at once under
/// Reduce Motion). Escape, back or a tap on the scrim closes it unless
/// [barrierDismissible] is false.
///
/// {@category Overlays}
Future<T?> showPixelDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool? barrierDismissible,
  bool isAlert = false,
  String? semanticLabel,
}) {
  final theme = PixelTheme.of(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      motion: theme.motion.travel(4),
      isAlert: isAlert,
      semanticLabel: semanticLabel,
      barrierDismissible: barrierDismissible,
      barrierBuilder: (context, animation) =>
          PixelScrim(animation: animation, theme: theme),
      builder: (context, details) => PixelTheme(
        data: theme,
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(PixelGrid.of(context).art(8)),
              child: PixelUnroll(
                animation: details.animation,
                child: Builder(builder: builder),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The screen behind a dialog: an ordered dither of the shadow colour, half
/// its pixels once the dialog is open, stepped in with it.
///
/// {@category Overlays}
class PixelScrim extends StatelessWidget {
  /// A scrim following [animation].
  const PixelScrim({super.key, required this.animation, required this.theme});

  /// The dialog's travel.
  final Animation<double> animation;

  /// The theme it takes its colour from.
  final PixelThemeData theme;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    builder: (context, _) {
      final level =
          (const PixelSteps(4).transform(animation.value.clamp(0.0, 1.0)) * 8)
              .round();
      return PixelPaint(
        painter: (canvas) => canvas.dither(
          0,
          0,
          canvas.width,
          canvas.height,
          theme.colors.shadow,
          level,
        ),
        child: const SizedBox.expand(),
      );
    },
  );
}

/// A window unrolling from a bar to its full height over [animation], in
/// whole frames: the dialog's open.
///
/// {@category Overlays}
class PixelUnroll extends StatelessWidget {
  /// Unrolls [child] over [animation].
  const PixelUnroll({super.key, required this.animation, required this.child});

  /// The travel, 0 to 1.
  final Animation<double> animation;

  /// The window.
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    child: child,
    builder: (context, child) {
      final t = animation.value.clamp(0.0, 1.0);
      if (t >= 1 || PixelMotion.reducedIn(context)) return child!;
      final frame = (t * 4).floor();
      return PixelUnrollFrame(frame: frame, child: child!);
    },
  );
}

/// [child]'s window at [frame] (0 to 3) of its unroll: a bar, a third, two
/// thirds, then whole. For motion strips.
///
/// {@category Overlays}
class PixelUnrollFrame extends StatelessWidget {
  /// [child] at [frame].
  const PixelUnrollFrame({super.key, required this.frame, required this.child});

  /// The frame, 0 to 3; 3 and on is whole.
  final int frame;

  /// The window.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (frame >= 3) return child;
    final theme = PixelTheme.of(context);
    return PixelPaint(
      painter: (canvas) {
        final full = canvas.height;
        final h = switch (frame) {
          0 => 6,
          1 => (full * 0.35).round(),
          _ => (full * 0.7).round(),
        };
        canvas.window(
          colors: theme.colors,
          effects: theme.effects,
          y: (full - h) ~/ 2,
          h: h,
          double: h > 12,
        );
      },
      child: Visibility(
        visible: false,
        maintainSize: true,
        maintainAnimation: true,
        maintainState: true,
        child: child,
      ),
    );
  }
}
