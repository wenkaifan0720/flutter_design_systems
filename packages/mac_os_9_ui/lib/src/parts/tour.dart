import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'frame.dart';
import 'window_scope.dart';

/// A step of a [MacOs9Tour].
///
/// {@category Windows}
@immutable
class MacOs9TourStep {
  /// Creates a step that shows [target], or nothing but its text.
  const MacOs9TourStep({
    this.target,
    required this.title,
    this.body,
    this.semanticLabel,
    this.targetInteractive = false,
  });

  /// The key of the widget that the step is about.
  final GlobalKey? target;

  /// What the step is about, in the title of its window.
  final Widget title;

  /// What there is to know about it.
  final Widget? body;

  /// What a screen reader calls the step.
  final String? semanticLabel;

  /// Whether the user can press [target] during the step.
  final bool targetInteractive;
}

/// A tour of a screen: a small window for each step, and a ring round what it
/// is about.
///
/// ```dart
/// MacOs9Tour(
///   steps: [
///     MacOs9TourStep(
///       target: search,
///       title: const Text('Search'),
///       body: const Text('Finds tasks by any word in them.'),
///     ),
///   ],
///   step: step,
///   onStepChanged: (value) => setState(() => step = value),
///   child: page,
/// )
/// ```
///
/// {@category Windows}
class MacOs9Tour extends StatelessWidget {
  /// Creates a tour over [child].
  const MacOs9Tour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    this.onFinish,
    this.onSkip,
    this.width = 260,
    this.style,
    required this.child,
  });

  /// The steps, in order.
  final List<MacOs9TourStep> steps;

  /// The step that shows, or null while there is no tour.
  final int? step;

  /// Called with the next step, or with null at the end.
  final ValueChanged<int?> onStepChanged;

  /// Called when the user has seen the last step.
  final VoidCallback? onFinish;

  /// Called when the user closes the window before the last step.
  final VoidCallback? onSkip;

  /// The width of a step's window.
  final double width;

  /// How the tour differs from the theme's [MacOs9ThemeData.tourStyle].
  final MacOs9Style? style;

  /// The screen.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final layers = [style, theme.tourStyle, theme.windowStyle];
    final times = macOs9TimesOf(context, theme.textTheme.body);
    return RawTour(
      steps: [
        for (final step in steps)
          RawTourStep(
            target: step.target,
            semanticLabel: step.semanticLabel,
            targetInteractive: step.targetInteractive,
            padding: EdgeInsets.all(6 * theme.pixelSize),
            radius: 0,
            placement: RawPopoverPlacement(
              side: RawPopoverSide.below,
              align: RawPopoverAlign.start,
              gap: 12,
              margin: 8,
              matchAnchorWidth: false,
              maxWidth: width * times,
            ),
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      motion: RawMotion.none,
      barrierBuilder: (context, hole, _) => MacOs9Theme(
        data: theme,
        child: hole == null
            ? const SizedBox.expand()
            : Stack(
                children: [
                  Positioned.fromRect(
                    rect: hole,
                    child: IgnorePointer(child: _Ring(layers: layers)),
                  ),
                ],
              ),
      ),
      cardBuilder: (context, details) => MacOs9Theme(
        data: theme,
        child: MacOs9WindowScope(
          isActive: true,
          child: _Step(
            step: steps[details.step],
            details: details,
            layers: layers,
          ),
        ),
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('step', step))
      ..add(IntProperty('steps', steps.length))
      ..add(DoubleProperty('width', width, defaultValue: 260))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

/// The ring round what a step is about, as if drawn with a marker.
class _Ring extends StatelessWidget {
  const _Ring({required this.layers});

  final List<MacOs9Style?> layers;

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    final ink =
        MacOs9StyleOf(layers, const {}).foregroundColor ??
        (c.isDark ? const Color(0xFFFF6666) : const Color(0xFFDD0000));
    return MacOs9Paint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas
          ..rect(4, 0, w - 8, 3, ink)
          ..rect(4, h - 3, w - 8, 3, ink)
          ..rect(0, 4, 3, h - 8, ink)
          ..rect(w - 3, 4, 3, h - 8, ink);
        for (final (x, y) in [(1, 1), (w - 5, 1), (1, h - 5), (w - 5, h - 5)]) {
          canvas
            ..rect(x + 1, y, 2, 4, ink)
            ..rect(x, y + 1, 4, 2, ink);
        }
      },
      child: const SizedBox.expand(),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.step,
    required this.details,
    required this.layers,
  });

  final MacOs9TourStep step;
  final RawTourDetails details;
  final List<MacOs9Style?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final grid = MacOs9Grid.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final look = MacOs9StyleOf(layers, const {});
    return MacOs9Frame(
      title: step.title,
      onClose: details.skip,
      layers: layers,
      child: macOs9Padding(
        context,
        RawScrollingBody(
          key: ValueKey(details.step),
          minChildHeight: grid.size(40),
          bottom: macOs9Padding(
            context,
            Row(
              children: [
                Expanded(
                  child: macOs9Label(
                    Text(details.stepLabel),
                    style: theme.textTheme.caption,
                    color: theme.colors.secondaryText,
                    maxLines: null,
                  ),
                ),
                if (details.back case final back?) ...[
                  MacOs9Button(
                    onPressed: back,
                    child: Text(words.backButtonTooltip),
                  ),
                  SizedBox(width: grid.size(8)),
                ],
                MacOs9Button(
                  isDefault: true,
                  autofocus: true,
                  onPressed: details.next,
                  child: Text(
                    details.isLast
                        ? words.doneButtonLabel
                        : words.tourNextButtonLabel,
                  ),
                ),
              ],
            ),
            top: 12,
          ),
          child: step.body == null
              ? const SizedBox.shrink()
              : DefaultTextStyle.merge(
                  style: look
                      .text(theme.textTheme.caption)
                      .copyWith(
                        color: look.foregroundColor ?? theme.colors.text,
                      ),
                  child: step.body!,
                ),
        ),
        start: 12,
        top: 10,
        end: 12,
        bottom: 12,
      ),
    );
  }
}
