import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../components/pressable.dart';
import '../component_themes.dart';
import '../localizations.dart';
import '../theme.dart';
import 'slots.dart';
import 'styled.dart';

/// The steps of a `MinimalStepProgress` or a `MinimalWizard`: a circle for
/// each, and their names or, in a narrow space, the name of the current one.
class MinimalStepRow extends StatelessWidget {
  /// The steps called [names], as far as [statuses] says.
  const MinimalStepRow({
    super.key,
    required this.names,
    required this.statuses,
    required this.current,
    required this.onPressed,
    this.pressable = true,
    this.labelBuilder,
    this.style,
  });

  /// The names of the steps.
  final List<String> names;

  /// How far each step is.
  final List<RawWizardStepStatus> statuses;

  /// The index of the current step; the number of steps when all are done.
  final int current;

  /// What a press on a step does; null for one that can't be pressed.
  final VoidCallback? Function(int index) onPressed;

  /// Whether steps can be pressed at all, which gives each its tap target.
  final bool pressable;

  /// Builds something in place of a step's name.
  final Widget Function(BuildContext context, int index)? labelBuilder;

  /// The style of a step, over `MinimalComponentThemes.stepProgress`.
  final MinimalStyle? style;

  static const double _mark = 22;

  // The least room for a step with its name, at the normal text size.
  static const double _room = 96;

  // The size of a step: its circle, or its tap target where that is larger and
  // steps can be pressed.
  Size _targetOf(BuildContext context, RawStyleOf so, double mark) {
    if (!pressable) return Size.square(mark);
    final target =
        minimalRaisedTarget(context, so.tapTargetSize) ??
        RawTapTargets.of(context).sizeOn();
    return Size(math.max(mark, target.width), math.max(mark, target.height));
  }

  static Set<WidgetState> _statesOf(RawWizardStepStatus status) => {
    if (status == RawWizardStepStatus.current) WidgetState.selected,
    if (status == RawWizardStepStatus.upcoming) WidgetState.disabled,
    if (status == RawWizardStepStatus.error) WidgetState.error,
  };

  String _labelOf(BuildContext context, int i) {
    final l = MinimalLocalizations.of(context);
    final shared = RawWidgetsLocalizations.of(context);
    return [
      l.stepOf(i + 1, names.length),
      names[i],
      ...switch (statuses[i]) {
        RawWizardStepStatus.done => [l.completed],
        RawWizardStepStatus.skipped => [shared.skippedLabel],
        RawWizardStepStatus.current => [l.current],
        RawWizardStepStatus.error => [shared.errorLabel],
        RawWizardStepStatus.upcoming => const <String>[],
      },
    ].join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final l = MinimalLocalizations.of(context);
    final styles = [style, t.components.stepProgress];
    final so = RawStyleOf(styles, const {});
    final mark = so.boxSize(const Size.square(_mark)).shortestSide;
    final air =
        so.paddingIn(context) ??
        const EdgeInsets.symmetric(horizontal: MinimalSpacing.s4);
    final target = _targetOf(context, so, mark);
    final n = names.length;
    return LayoutBuilder(
      builder: (context, box) {
        final size = t.caption.fontSize!;
        final grown = MediaQuery.textScalerOf(context).scale(size) / size;
        final roomy = box.maxWidth >= n * _room * grown;
        // The circles stand at the run's ends and evenly between, each in the
        // middle of its tap target, which reaches past it: nothing moves when a
        // step can be pressed.
        final pitch = n < 2 ? 0.0 : (box.maxWidth - mark) / (n - 1);
        final row = SizedBox(
          height: target.height,
          child: Stack(
            children: [
              for (var i = 1; i < n; i++)
                // The line stands on a whole pixel: centred in the marks'
                // even height, a 1 px line straddles two pixels and prints as
                // a faint 2 px smear (the track fainter than any hairline,
                // the done stretch a mid grey).
                PositionedDirectional(
                  start: (i - 1) * pitch + mark + air.left,
                  width: math.max(0, pitch - mark - air.horizontal),
                  top: ((target.height - t.hairline) / 2).floorToDouble(),
                  height: t.hairline,
                  child: ColoredBox(
                    color: statuses[i] == RawWizardStepStatus.upcoming
                        ? t.border
                        : t.foreground,
                  ),
                ),
              for (var i = 0; i < n; i++)
                PositionedDirectional(
                  start: i == 0
                      ? 0
                      : i == n - 1
                      ? null
                      : i * pitch + (mark - target.width) / 2,
                  end: i > 0 && i == n - 1 ? 0 : null,
                  top: 0,
                  width: target.width,
                  height: target.height,
                  child: _StepMark(
                    number: i + 1,
                    status: statuses[i],
                    size: mark,
                    alignment: i == 0
                        ? AlignmentDirectional.centerStart
                        : i == n - 1
                        ? AlignmentDirectional.centerEnd
                        : AlignmentDirectional.center,
                    styles: styles,
                    states: _statesOf(statuses[i]),
                    label: _labelOf(context, i),
                    onPressed: onPressed(i),
                  ),
                ),
            ],
          ),
        );
        // Each name stands under its own circle: centred on it, in the room
        // halfway to each neighbour's; the first starts with the run and
        // the last ends with it.
        Widget name(int i) {
          final named = RawStyleOf(styles, _statesOf(statuses[i]));
          return ExcludeSemantics(
            child: minimalText(
              labelBuilder?.call(context, i) ?? Text(names[i]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: i == 0
                  ? TextAlign.start
                  : i == n - 1
                  ? TextAlign.end
                  : TextAlign.center,
              style: named.text(
                i == current ? t.caption.medium : t.caption,
                named.foregroundColor ??
                    switch (statuses[i]) {
                      RawWizardStepStatus.current => t.foreground,
                      RawWizardStepStatus.error => t.destructiveText,
                      _ => t.mutedForeground,
                    },
              ),
            ),
          );
        }

        final Widget labels;
        if (roomy) {
          labels = Stack(
            clipBehavior: Clip.none,
            children: [
              // The first name, in flow, gives the line its height.
              SizedBox(
                width: n < 2 ? box.maxWidth : pitch / 2 + mark / 2,
                child: name(0),
              ),
              for (var i = 1; i < n; i++)
                i == n - 1
                    ? PositionedDirectional(
                        end: 0,
                        top: 0,
                        width: pitch / 2 + mark / 2,
                        child: name(i),
                      )
                    : PositionedDirectional(
                        start: mark / 2 + i * pitch - pitch / 2,
                        top: 0,
                        width: pitch,
                        child: name(i),
                      ),
            ],
          );
        } else {
          final chosen = RawStyleOf(styles, const {WidgetState.selected});
          labels = ExcludeSemantics(
            child: Text(
              '${l.stepOf((current + 1).clamp(1, n), n)}'
              ' · ${names[current.clamp(0, n - 1)]}',
              style: chosen.text(
                t.caption.medium,
                chosen.foregroundColor ?? t.foreground,
              ),
            ),
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            row,
            SizedBox(
              height: math.max(
                0,
                MinimalSpacing.s8 - (target.height - mark) / 2,
              ),
            ),
            labels,
          ],
        );
      },
    );
  }
}

class _StepMark extends StatelessWidget {
  const _StepMark({
    required this.number,
    required this.status,
    required this.size,
    required this.alignment,
    required this.label,
    required this.onPressed,
    required this.styles,
    required this.states,
  });

  final int number;
  final RawWizardStepStatus status;
  final double size;
  final AlignmentDirectional alignment;
  final List<MinimalStyle?> styles;
  final Set<WidgetState> states;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf(styles, states);
    final shape = so.outlineOr(t, RawCorner.full, const CircleBorder());
    final done = status == RawWizardStepStatus.done;
    final current = status == RawWizardStepStatus.current;
    final wrong = status == RawWizardStepStatus.error;
    final ink =
        so.foregroundColor ??
        // An upcoming step's number is read: the secondary ink.
        (wrong
            ? t.destructiveText
            : current
            ? t.foreground
            : t.mutedForeground);
    final mark = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: minimalFrame(
        shape,
        fill: so.backgroundColor ?? (done ? t.foreground : t.card),
        side:
            so.side ??
            BorderSide(
              color:
                  so.sideColor ??
                  (wrong
                      ? t.destructive
                      : done || current
                      ? t.foreground
                      : t.input),
              width: current ? t.focusWidth * 0.75 : t.borderWidth,
            ),
        shadows: so.lift(t, null),
      ),
      child: switch (status) {
        // The tick on Lucide's own full stroke, not the look's lighter
        // cut: a hair of dark on the light disc of a dark theme thins to
        // grey, so the tick is drawn heavier than a row's glyph.
        RawWizardStepStatus.done => Icon(
          LucideIcons.check,
          size: so.iconSize ?? MinimalIconSize.i14,
          color: so.iconColor ?? t.card,
        ),
        RawWizardStepStatus.skipped => Icon(
          LucideIcons.minus,
          size: so.iconSize ?? MinimalIconSize.i14,
          color: so.iconColor ?? t.mutedForeground,
        ),
        _ => Text(
          wrong
              ? '!'
              : RawWidgetsLocalizations.of(context).formatDecimal(number),
          style: so.text(t.mono.copyWith(fontSize: 11), ink),
        ),
      },
    );
    // A step of its own for a screen reader, not merged into the run's other
    // words.
    if (onPressed == null) {
      return Semantics(
        container: true,
        label: label,
        child: ExcludeSemantics(
          child: Align(alignment: alignment, child: mark),
        ),
      );
    }
    return Align(
      alignment: alignment,
      child: MinimalPressable(
        onPressed: onPressed,
        shape: shape,
        style: so.press,
        tapAlignment: alignment,
        semanticLabel: label,
        child: ExcludeSemantics(child: mark),
      ),
    );
  }
}
