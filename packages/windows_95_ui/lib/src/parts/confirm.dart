import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'tone.dart';
import 'work_mark.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

/// A slide that does something which can't be taken back, once its knob is at
/// the end.
///
/// ```dart
/// Win95SlideToConfirm(
///   label: r'Slide to pay $48.00',
///   workingLabel: 'Paying',
///   doneLabel: 'Paid',
///   onConfirm: pay,
/// )
/// ```
///
/// If [onConfirm] gives a [Future], the slide shows [workingLabel] until it
/// completes, and then [doneLabel]. If it throws, the knob goes back.
///
/// From the keyboard and with a screen reader it is a button that asks for a
/// second press.
///
/// {@category Buttons}
class Win95SlideToConfirm extends StatelessWidget {
  /// Does [onConfirm] when it is slid to the end.
  const Win95SlideToConfirm({
    super.key,
    required this.label,
    required this.onConfirm,
    this.workingLabel,
    this.doneLabel,
    this.isDestructiveAction = false,
    this.onError,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// What the slide does.
  final String label;

  /// Called at the end. Null switches the slide off.
  final RawConfirmCallback? onConfirm;

  /// What it says while the [Future] of [onConfirm] runs.
  final String? workingLabel;

  /// What it says when that is done.
  final String? doneLabel;

  /// Whether something is lost by it: the slide is red.
  final bool isDestructiveAction;

  /// Called if [onConfirm] throws.
  final RawConfirmErrorCallback? onError;

  /// The focus of the slide.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it appears.
  final bool autofocus;

  /// Its style, over [Win95ThemeData.confirmStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final touched = Win95Theme.isTouched(context);
    final knob = touched ? 44 : 28;
    return RawSlideToConfirm(
      label: label,
      workingLabel: workingLabel,
      doneLabel: doneLabel,
      onConfirm: onConfirm,
      onError: onError,
      focusNode: focusNode,
      autofocus: autofocus,
      thumbExtent: Win95Grid.of(context).size(knob + 4),
      builder: (context, details) => _draw(context, details, knob),
    );
  }

  Widget _draw(BuildContext context, RawConfirmDetails details, int knob) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final failed = details.state == RawWorkState.failed;
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final states = {...details.states, if (failed) WidgetState.error};
    final look = Win95StyleOf([style, theme.confirmStyle], states);
    final disabled = states.contains(WidgetState.disabled);
    final touched = Win95Theme.isTouched(context);
    final words = look.text(theme.textTheme.body);
    final atEnd = settled || details.isArmed && details.progress > .5;
    return Win95Paint(
      minSize:
          look.pixelMinimumSize(Win95Grid.of(context)) ??
          (160, touched ? 44 : 26),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        final at = 2 + ((w - knob - 4) * details.progress).round();
        canvas.rect(
          0,
          0,
          w,
          h,
          disabled ? c.face : look.backgroundColor ?? c.field,
        );
        if (!disabled) {
          canvas.rect(0, 0, at + knob ~/ 2, h, _fill(c, isDestructiveAction));
        }
        canvas.edge(Win95Edge.field, c);
      },
      foregroundPainter: (canvas) {
        final w = canvas.width, h = canvas.height;
        final x = 2 + ((w - knob - 4) * details.progress).round();
        canvas
          ..rect(x, 2, knob, h - 4, c.face)
          ..edge(Win95Edge.button, c, area: (x: x, y: 2, w: knob, h: h - 4));
        // Ribs to hold it by.
        final count = touched ? 4 : 3, high = touched ? 18 : 10;
        final first = x + (knob - 4 * count + 2) ~/ 2, top = (h - high) ~/ 2;
        for (var i = 0; i < count; i++) {
          canvas
            ..rect(first + 4 * i, top, 1, high, disabled ? c.shadow : c.light)
            ..rect(first + 4 * i + 1, top, 1, high, c.shadow);
        }
        if (states.contains(WidgetState.focused)) {
          canvas.dots(x + 3, 5, knob - 6, h - 10, c.text);
        }
      },
      child: win95Padding(
        context,
        Win95Align(
          child: _Words(
            details.label,
            style: words,
            color: disabled
                ? c.disabledText
                : look.foregroundColor ?? (failed ? c.error : c.text),
            state: details.state == RawWorkState.waiting ? null : details.state,
          ),
        ),
        start: atEnd ? 8 : knob + 8,
        top: 5,
        end: atEnd ? knob + 8 : 8,
        bottom: 5,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(
        FlagProperty('enabled', value: onConfirm != null, ifFalse: 'disabled'),
      );
  }
}

/// A button that does something which can't be taken back, once it has been
/// held for a while.
///
/// ```dart
/// Win95HoldToConfirm(
///   label: 'Hold to Delete',
///   isDestructiveAction: true,
///   onConfirm: delete,
/// )
/// ```
///
/// From the keyboard and with a screen reader it asks for a second press.
///
/// {@category Buttons}
class Win95HoldToConfirm extends StatelessWidget {
  /// Does [onConfirm] after it was held for [duration].
  const Win95HoldToConfirm({
    super.key,
    required this.label,
    required this.onConfirm,
    this.duration = const Duration(milliseconds: 1100),
    this.workingLabel,
    this.doneLabel,
    this.isDestructiveAction = false,
    this.onError,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// What the button does.
  final String label;

  /// Called at the end. Null switches the button off.
  final RawConfirmCallback? onConfirm;

  /// How long it is held.
  final Duration duration;

  /// What it says while the [Future] of [onConfirm] runs.
  final String? workingLabel;

  /// What it says when that is done.
  final String? doneLabel;

  /// Whether something is lost by it: it fills in red.
  final bool isDestructiveAction;

  /// Called if [onConfirm] throws.
  final RawConfirmErrorCallback? onError;

  /// The focus of the button.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it appears.
  final bool autofocus;

  /// Its style, over [Win95ThemeData.confirmStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) => RawHoldToConfirm(
    label: label,
    workingLabel: workingLabel,
    doneLabel: doneLabel,
    duration: duration,
    onConfirm: onConfirm,
    onError: onError,
    focusNode: focusNode,
    autofocus: autofocus,
    builder: (context, details) =>
        RawTapTargetPadding(child: _draw(context, details)),
  );

  Widget _draw(BuildContext context, RawConfirmDetails details) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final failed = details.state == RawWorkState.failed;
    final states = {...details.states, if (failed) WidgetState.error};
    final look = Win95StyleOf([style, theme.confirmStyle], states);
    final disabled = states.contains(WidgetState.disabled);
    final touched = Win95Theme.isTouched(context);
    final words = look.text(theme.textTheme.body);
    final color = disabled
        ? c.disabledText
        : look.foregroundColor ??
              (failed || isDestructiveAction ? c.error : c.text);
    final state = details.state == RawWorkState.waiting ? null : details.state;
    final pressed = states.contains(WidgetState.pressed);
    return Win95Paint(
      minSize:
          look.pixelMinimumSize(Win95Grid.of(context)) ??
          (touched ? (80, 40) : (75, 23)),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas.rect(0, 0, w, h, look.backgroundColor ?? c.face);
        final done = state == null ? ((w - 4) * details.progress).round() : 0;
        if (done > 0) {
          canvas.rect(2, 2, done, h - 4, _fill(c, isDestructiveAction));
        }
        canvas.edge(pressed ? Win95Edge.pressed : Win95Edge.button, c);
        if (states.contains(WidgetState.focused)) {
          canvas.dots(4, 4, w - 8, h - 8, c.text);
        }
      },
      child: Win95Align(
        child: win95Padding(
          context,
          // As wide as the longest of its words.
          Stack(
            alignment: Alignment.center,
            children: [
              Visibility.maintain(
                visible: false,
                child: ExcludeSemantics(
                  child: _Words(label, style: words, color: color),
                ),
              ),
              _Words(details.label, style: words, color: color, state: state),
            ],
          ),
          start: 12,
          top: 2,
          end: 12,
          bottom: 2,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(
        FlagProperty('enabled', value: onConfirm != null, ifFalse: 'disabled'),
      );
  }
}

// Behind what the user has gone of the way.
Color _fill(Win95Colors c, bool isDestructive) =>
    win95ToneColors(c, isDestructive ? Win95Tone.critical : Win95Tone.info).$1;

// The words, with the mark of what has come of it.
class _Words extends StatelessWidget {
  const _Words(
    this.text, {
    required this.style,
    required this.color,
    this.state,
  });

  final String text;
  final TextStyle style;
  final Color color;
  final RawWorkState? state;

  @override
  Widget build(BuildContext context) {
    final words = ExcludeSemantics(
      child: win95Label(
        context,
        Text(text),
        style: style,
        color: color,
        maxLines: null,
        textAlign: TextAlign.center,
        alignment: Alignment.center,
      ),
    );
    final state = this.state;
    if (state == null) return words;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Win95WorkMark(state: state, semanticLabel: ''),
        SizedBox(
          width: Win95Grid.of(context)
              .size(math.max(4, 6 * win95TimesOf(context, style))),
        ),
        Flexible(child: words),
      ],
    );
  }
}
