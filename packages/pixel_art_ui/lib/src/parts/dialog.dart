import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/motion.dart';
import '../grid/shape.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field_room.dart';
import 'route_theme.dart';

/// A dialog with a [title], [content] and [actions]. Long content scrolls, and
/// buttons that don't fit go to the next line.
///
/// Show it with [showPixelDialog].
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
  /// A dialog with [title].
  const PixelDialog({
    super.key,
    required this.title,
    this.content,
    this.actions = const [],
    this.semanticLabel,
    this.style,
  });

  /// The title.
  final Widget title;

  /// What it says, or a form.
  final Widget? content;

  /// The buttons, with the main one last.
  final List<Widget> actions;

  /// The name for a screen reader; [title] when null.
  final String? semanticLabel;

  /// Its style, over [PixelThemeData.dialogStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `corners`,
  /// `padding`, `maximumSize`, `textStyle`, `depth` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final look = PixelStyleOf([style, theme.dialogStyle], const {});
    final drop = look.band(look.relief(theme.relief).drop);
    final room =
        look.artPadding(grid, Directionality.of(context)) ??
        (left: 8, top: 7, right: 8, bottom: 7);
    // The frame's double line: what scrolls stays off it.
    final lines = math.min(3, math.min(room.top, room.bottom));
    final widest = look.maximumSize?.width;
    final words = content;
    final Widget window = ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: widest == null || widest.isInfinite
            ? grid.art(200)
            : grid.art(grid.floor(widest)),
      ),
      child: PixelPaint(
        painter: (canvas) => canvas.window(
          colors: c,
          effects: look.relief(theme.relief),
          ramp: look.ramp(c.surface),
          edge: look.sideColor,
          corner: look.cornerSteps(
            PixelCorners.large,
            height: canvas.height - drop,
          ),
          raised: drop > 0,
          double: true,
        ),
        child: Padding(
          padding: EdgeInsets.only(
            top: grid.art(lines),
            bottom: grid.art(lines + drop),
          ),
          child: RawScrollingBody(
            padding: EdgeInsets.fromLTRB(
              grid.art(room.left),
              grid.art(room.top - lines),
              grid.art(room.right),
              grid.art(room.bottom - lines),
            ),
            minChildHeight: pixelFieldRoom(context),
            bottom: actions.isEmpty
                ? null
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const PixelGapY(8),
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: grid.art(4),
                        runSpacing: grid.art(3),
                        children: actions,
                      ),
                    ],
                  ),
            // The title and the words scroll when the window has no room
            // for them (a phone on its side, large text); the actions stay.
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  namesRoute: semanticLabel == null,
                  child: pixelLabel(
                    title,
                    style: look.text(theme.textTheme.title),
                    color: look.words(c.text),
                    maxLines: null,
                  ),
                ),
                if (words != null) ...[
                  const PixelGapY(4),
                  pixelLabel(
                    words,
                    style: theme.textTheme.body,
                    color: look.words(c.textMuted),
                    maxLines: null,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    return semanticLabel == null
        ? window
        : Semantics(
            namesRoute: true,
            explicitChildNodes: true,
            label: semanticLabel,
            child: window,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('actions', actions.length));
  }
}

/// Shows the dialog that [builder] builds. Escape and back close it, and so
/// does a press outside unless [barrierDismissible] is false, which it is for
/// an [isAlert] dialog. Use that one for a question that needs an answer; a
/// screen reader reads it as an alert.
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
  final dressed = pixelRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    PixelModalRoute<T>(
      motion: theme.motion.travel(4),
      isAlert: isAlert,
      semanticLabel: semanticLabel,
      barrierDismissible: barrierDismissible,
      barrierBuilder: (context, animation) => dressed(
        Builder(
          builder: (context) =>
              PixelScrim(animation: animation, theme: PixelTheme.of(context)),
        ),
      ),
      builder: (context, details) => dressed(
        RawAboveKeyboard(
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
    ),
  );
}

/// The dots over the page behind a dialog.
///
/// {@category Overlays}
class PixelScrim extends StatelessWidget {
  /// Dots that appear with [animation].
  const PixelScrim({super.key, required this.animation, required this.theme});

  /// The animation of the dialog, from 0 to 1.
  final Animation<double> animation;

  /// The theme with the colour of the dots.
  final PixelThemeData theme;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    builder: (context, _) {
      final level = (pixelOpening(4, animation.value) * 8).round();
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

/// Opens a dialog in steps: its box grows from a bar to the full height.
///
/// {@category Overlays}
class PixelUnroll extends StatefulWidget {
  /// Opens [child] with [animation].
  const PixelUnroll({super.key, required this.animation, required this.child});

  /// The animation, from 0 to 1.
  final Animation<double> animation;

  /// The dialog.
  final Widget child;

  @override
  State<PixelUnroll> createState() => _PixelUnrollState();
}

class _PixelUnrollState extends State<PixelUnroll> {
  // The dialog keeps its state from the bar to the whole box.
  final GlobalKey _key = GlobalKey();

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.animation,
    child: KeyedSubtree(key: _key, child: widget.child),
    builder: (context, child) {
      final t = widget.animation.value.clamp(0.0, 1.0);
      if (t >= 1 || PixelMotion.reducedIn(context)) return child!;
      final frame = (t * 4).floor();
      return PixelUnrollFrame(frame: frame, child: child!);
    },
  );
}

/// A dialog as it looks at one step of its animation.
///
/// {@category Overlays}
class PixelUnrollFrame extends StatelessWidget {
  /// [child] at [frame].
  const PixelUnrollFrame({super.key, required this.frame, required this.child});

  /// The step, from 0 to 3; at 3 it is fully open.
  final int frame;

  /// The dialog.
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
          effects: theme.relief,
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
        // A field with autofocus has the keyboard from the first step.
        maintainFocusability: true,
        child: child,
      ),
    );
  }
}
