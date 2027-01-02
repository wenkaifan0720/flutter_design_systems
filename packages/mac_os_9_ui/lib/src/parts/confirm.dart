import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'work_mark.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

/// A slide that does something which can't be taken back, once its knob is at
/// the end.
///
/// ```dart
/// MacOs9SlideToConfirm(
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
class MacOs9SlideToConfirm extends StatelessWidget {
  /// Does [onConfirm] when it is slid to the end.
  const MacOs9SlideToConfirm({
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

  /// Its style, over [MacOs9ThemeData.confirmStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final touched = MacOs9Theme.isTouched(context);
    final knob = touched ? 44 : 28;
    return RawSlideToConfirm(
      label: label,
      workingLabel: workingLabel,
      doneLabel: doneLabel,
      onConfirm: onConfirm,
      onError: onError,
      focusNode: focusNode,
      autofocus: autofocus,
      thumbExtent: MacOs9Grid.of(context).size(knob + 4),
      builder: (context, details) => _draw(context, details, knob),
    );
  }

  Widget _draw(BuildContext context, RawConfirmDetails details, int knob) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors, s = c.shades;
    final failed = details.state == RawWorkState.failed;
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final states = {...details.states, if (failed) WidgetState.error};
    final look = MacOs9StyleOf([style, theme.confirmStyle], states);
    final disabled = states.contains(WidgetState.disabled);
    final touched = MacOs9Theme.isTouched(context);
    final a = isDestructiveAction ? c.alert : c.accent;
    final words = look.text(theme.textTheme.body);
    final atEnd = settled || details.isArmed && details.progress > .5;
    return MacOs9Paint(
      minSize:
          look.pixelMinimumSize(MacOs9Grid.of(context)) ??
          (160, touched ? 44 : 26),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        final at = ((w - knob - 2) * details.progress).round();
        canvas
          ..rect(0, 0, w - 1, h - 1, s[8])
          ..rect(1, 1, w - 1, h - 1, s[15])
          ..rect(1, 1, w - 2, h - 2, disabled ? s[8] : macOs9BoxLine(c))
          ..rect(2, 2, w - 4, h - 4, disabled ? c.face : s[11]);
        if (!disabled) {
          final fill =
              look.backgroundColor ??
              (isDestructiveAction ? c.alert.light : c.selection);
          canvas
            ..rect(2, 2, at + 2, h - 4, fill)
            ..rect(2, 2, w - 4, 1, s[7])
            ..rect(2, 2, 1, h - 4, s[7]);
        }
        if (states.contains(WidgetState.focused)) {
          macOs9FocusLines(canvas, 1, 1, w - 2, h - 2, c.focus);
        }
      },
      foregroundPainter: (canvas) {
        final w = canvas.width, h = canvas.height;
        final x = 1 + ((w - knob - 2) * details.progress).round();
        if (disabled) {
          canvas
            ..rect(x, 1, knob, h - 2, s[8])
            ..rect(x + 1, 2, knob - 2, h - 4, c.face);
          return;
        }
        final (face, light, shade, rib) = details.progress > 0
            ? (a.base, a.light, a.dark, a.deep)
            : (c.face, s[15], s[9], s[7]);
        canvas
          ..rect(x, 1, knob, h - 2, macOs9BoxLine(c))
          ..rect(x + 1, 2, knob - 2, h - 4, face)
          ..rect(x + 1, 2, knob - 3, 1, light)
          ..rect(x + 1, 2, 1, h - 5, light)
          ..rect(x + knob - 2, 3, 1, h - 5, shade)
          ..rect(x + 2, h - 3, knob - 3, 1, shade);
        final count = touched ? 6 : 4, high = touched ? 16 : 10;
        final first = x + (knob - 3 * count + 1) ~/ 2, top = (h - high) ~/ 2;
        for (var i = 0; i < count; i++) {
          canvas
            ..rect(first + i * 3, top - 1, 1, high, light)
            ..rect(first + i * 3 + 1, top, 1, high, rib);
        }
      },
      child: macOs9Padding(
        context,
        MacOs9Align(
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
/// MacOs9HoldToConfirm(
///   label: 'Hold to Delete',
///   isDestructiveAction: true,
///   onConfirm: delete,
/// )
/// ```
///
/// From the keyboard and with a screen reader it asks for a second press.
///
/// {@category Buttons}
class MacOs9HoldToConfirm extends StatelessWidget {
  /// Does [onConfirm] after it was held for [duration].
  const MacOs9HoldToConfirm({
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

  /// Its style, over [MacOs9ThemeData.confirmStyle].
  final MacOs9Style? style;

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
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final failed = details.state == RawWorkState.failed;
    final states = {...details.states, if (failed) WidgetState.error};
    final look = MacOs9StyleOf([style, theme.confirmStyle], states);
    final disabled = states.contains(WidgetState.disabled);
    final touched = MacOs9Theme.isTouched(context);
    final words = look.text(theme.textTheme.body);
    final color = disabled
        ? c.disabledText
        : look.foregroundColor ??
              (failed || isDestructiveAction ? c.error : c.text);
    final state = details.state == RawWorkState.waiting ? null : details.state;
    return MacOs9Paint(
      minSize:
          look.pixelMinimumSize(MacOs9Grid.of(context)) ??
          (59, touched ? macOs9TouchHeight : 20),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        macOs9ButtonFace(
          canvas,
          0,
          0,
          w,
          h,
          theme,
          states.difference(const {WidgetState.pressed}),
          color: look.backgroundColor,
        );
        final done = state == null ? ((w - 6) * details.progress).round() : 0;
        if (done > 0) {
          final a = isDestructiveAction ? c.alert : c.accent;
          canvas
            ..rect(
              3,
              3,
              done,
              h - 6,
              isDestructiveAction ? a.light : c.selection,
            )
            ..rect(2 + done, 3, 1, h - 6, a.dark);
        }
      },
      child: MacOs9Align(
        child: macOs9Padding(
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
      child: macOs9Label(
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
    return MacOs9Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        MacOs9WorkMark(state: state, semanticLabel: ''),
        SizedBox(
          width: MacOs9Grid.of(context)
              .size(math.max(4, 6 * macOs9TimesOf(context, style))),
        ),
        Flexible(child: words),
      ],
    );
  }
}
