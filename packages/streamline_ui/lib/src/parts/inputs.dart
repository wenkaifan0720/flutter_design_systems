import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../material/throw.dart';
import '../material/touch.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'common.dart';
import 'latch.dart';

/// A control with its label beside it, which can be pressed too.
class _Labelled extends StatelessWidget {
  const _Labelled({
    required this.control,
    required this.label,
    required this.disabled,
    this.error = false,
  });

  final Widget control;
  final Widget? label;
  final bool disabled;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final l = label;
    if (l == null && !error) return control;
    final theme = StreamlineTheme.of(context);
    final c = theme.colors;
    // A mouse over the words lights the control's part, as a press on them
    // presses it.
    return PartHover(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          control,
          if (l != null) ...[
            const Gap(10),
            Flexible(
              child: DefaultTextStyle.merge(
                style: theme.textTheme.body.copyWith(
                  color: disabled ? c.inkSoft : c.ink,
                ),
                child: l,
              ),
            ),
          ],
          if (error) ...[
            Gap(l == null ? 2 : 8),
            StreamlineIcon(StreamlineIcons.error, size: 17, color: c.error),
          ],
        ],
      ),
    );
  }
}

/// A checkbox. It goes down when checked, and a light on it goes on. When
/// [value] is null, which [tristate] allows, it shows a dash.
///
/// ```dart
/// StreamlineCheckbox(
///   value: insured,
///   onChanged: (v) => setState(() => insured = v!),
///   label: const Text('Travel insurance'),
/// )
/// ```
///
/// {@category Inputs}
class StreamlineCheckbox extends StatelessWidget {
  /// A checkbox with [value].
  const StreamlineCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.isError = false,
    this.label,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : assert(tristate || value != null);

  /// Whether it is checked; null is neither, with [tristate].
  final bool? value;

  /// Called with the next value when pressed; null disables it.
  final ValueChanged<bool?>? onChanged;

  /// Whether a press on a checked one makes it null before it is unchecked.
  final bool tristate;

  /// Whether it shows an error, with a mark after the label.
  final bool isError;

  /// The label beside it, which can be pressed too.
  final Widget? label;

  /// The name for a screen reader; null uses the text of [label].
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  /// Its style, over [StreamlineThemeData.checkboxStyle]. Uses
  /// `backgroundColor` for the light when checked, `foregroundColor`,
  /// `textStyle`, `mouseCursor` and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).checkboxStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final change = onChanged;
    return RawButton(
      role: RawButtonRole.checkbox,
      mouseCursor: cursorOf([style, StreamlineTheme.of(context).checkboxStyle]),
      checked: value ?? false,
      mixed: value == null,
      isError: isError,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel ?? wordsOf(label),
      onPressed: change == null ? null : () => change(_next),
      builder: (context, states, _) {
        // As wide as a radio beside its words, so the two line up in a form;
        // 44 high, and 44 wide alone, for a finger.
        final latch = SizedBox(
          width: label == null ? 44 : 40,
          height: 44,
          child: Center(
            child: LatchFace(
              on: switch (value) {
                true => 1,
                false => 0,
                null => 0.5,
              },
              states: states,
            ),
          ),
        );
        return _Labelled(
          control: latch,
          label: label,
          disabled: states.contains(WidgetState.disabled),
          error: isError,
        );
      },
    );
  }
}

/// A radio button. The chosen one stays down, with its light on.
///
/// In a Flutter `RadioGroup` it follows the group's value and arrow keys.
/// Without one it reads [groupValue] and calls [onChanged].
///
/// ```dart
/// RadioGroup<Fare>(
///   groupValue: fare,
///   onChanged: (f) => setState(() => fare = f!),
///   child: const Column(children: [
///     StreamlineRadio(value: Fare.economy, label: Text('Economy')),
///     StreamlineRadio(value: Fare.first, label: Text('First')),
///   ]),
/// )
/// ```
///
/// {@category Inputs}
class StreamlineRadio<T> extends StatefulWidget {
  /// A radio button for [value].
  const StreamlineRadio({
    super.key,
    required this.value,
    this.groupValue,
    this.onChanged,
    this.enabled,
    this.label,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The value it stands for.
  final T value;

  /// The chosen value, when it isn't in a `RadioGroup`.
  final T? groupValue;

  /// Called with [value] when chosen, when it isn't in a `RadioGroup`; null
  /// disables it there.
  final ValueChanged<T>? onChanged;

  /// Whether it can be used. Null is true in a `RadioGroup`; outside one it
  /// needs an [onChanged].
  final bool? enabled;

  /// The label beside it, which can be pressed too.
  final Widget? label;

  /// The name for a screen reader; null uses the text of [label].
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [StreamlineThemeData.radioStyle]. Uses `backgroundColor`
  /// for the light when chosen, `foregroundColor`, `textStyle`, `mouseCursor`
  /// and its effects ([StreamlineFinishStyle.asStyle],
  /// [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  State<StreamlineRadio<T>> createState() => _RadioState<T>();
}

class _RadioState<T> extends State<StreamlineRadio<T>> {
  FocusNode? _own;

  FocusNode get _node => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  String? get _words => widget.semanticLabel ?? wordsOf(widget.label);

  @override
  Widget build(BuildContext context) => dressed(context, [
    widget.style,
    StreamlineTheme.of(context).radioStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final group = RadioGroup.maybeOf<T>(context);
    final cursor = cursorOf([
      widget.style,
      StreamlineTheme.of(context).radioStyle,
    ]);
    if (group == null) {
      final change = widget.onChanged;
      final on = widget.value == widget.groupValue;
      return RawButton(
        role: RawButtonRole.radio,
        mouseCursor: cursor,
        checked: on,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        semanticLabel: _words,
        onPressed: change == null || widget.enabled == false
            ? null
            : () => change(widget.value),
        builder: (context, states, _) => _face(context, states, on),
      );
    }
    final words = _words;
    return MergeSemantics(
      child: RawRadioButton<T>(
        value: widget.value,
        mouseCursor: cursor ?? WidgetStateMouseCursor.clickable,
        focusNode: _node,
        autofocus: widget.autofocus,
        groupRegistry: group,
        enabled: widget.enabled ?? true,
        builder: (context, radio, radioStates) {
          Widget face = Listener(
            // Hit all over, between the key and its label too.
            behavior: HitTestBehavior.opaque,
            child: _face(context, {
              ...radioStates,
              if (radio.downPosition != null) WidgetState.pressed,
            }, radio.value ?? false),
          );
          if (words != null) {
            face = Semantics(
              label: words,
              child: ExcludeSemantics(child: face),
            );
          }
          return face;
        },
      ),
    );
  }

  Widget _face(BuildContext context, Set<WidgetState> states, bool on) {
    final m = Metal.of(context);
    final seated = streamlineSeated(context, StreamlineRadio);
    final key = SizedBox.square(
      dimension: 40,
      child: Center(
        child: SizedBox.square(
          dimension: 30,
          child: MetalPart(
            states: states,
            on: on ? 1 : 0,
            onDuration: const Duration(milliseconds: 260),
            onCurve: Curves.easeInOutCubic,
            paint: (c, s, v) {
              final t = v.on;
              final face = m.frame(
                c,
                stadium(Offset.zero & s),
                3.2,
                seated,
                focus: v.focus,
              );
              // The lamp's reflection lies over the key and its jewel.
              m
                ..catalin(
                  c,
                  face,
                  m.neutral,
                  PV(press: v.press, focus: v.focus, enabled: v.enabled),
                  latch: 1.8 * t,
                )
                ..jewel(
                  c,
                  s.center(Offset(0, 1.6 * v.press + 2.2 * t)),
                  5.4,
                  t.clamp(0.0, 1.0),
                )
                ..streak(c, face, v, gloss: true);
            },
          ),
        ),
      ),
    );
    return _Labelled(
      control: key,
      label: widget.label,
      disabled: states.contains(WidgetState.disabled),
    );
  }
}

/// A switch, with I for on and O for off. The side it is set to is pressed in,
/// and the I is lit when it is on.
///
/// Tap it, press Space or drag it sideways past its middle; it gives a short
/// vibration as it turns. It is mirrored where text runs from right to left.
/// With Reduce Motion it turns at once.
///
/// ```dart
/// StreamlineSwitch(
///   value: windowSeat,
///   onChanged: (v) => setState(() => windowSeat = v),
///   label: const Text('Window seat'),
/// )
/// ```
///
/// {@category Inputs}
class StreamlineSwitch extends StatefulWidget {
  /// A switch with [value].
  const StreamlineSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// Whether it is on.
  final bool value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// The label beside it, which can be pressed too.
  final Widget? label;

  /// The name for a screen reader; null uses the text of [label].
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [StreamlineThemeData.switchStyle]. Uses `backgroundColor`
  /// for the light of the I when on, `foregroundColor`, `textStyle`,
  /// `mouseCursor` and its effects ([StreamlineFinishStyle.asStyle],
  /// [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  State<StreamlineSwitch> createState() => _StreamlineSwitchState();
}

class _StreamlineSwitchState extends State<StreamlineSwitch> {
  // Whether the next throw is the user's own, which ticks in the hand; one
  // the app makes by itself does not.
  bool _mine = false;

  void _flip(bool on) {
    _mine = true;
    widget.onChanged?.call(on);
  }

  void _crossed() {
    if (_mine) unawaited(HapticFeedback.selectionClick());
    _mine = false;
  }

  @override
  Widget build(BuildContext context) => dressed(context, [
    widget.style,
    StreamlineTheme.of(context).switchStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final StreamlineSwitch(:value, :label) = widget;
    final live = widget.onChanged != null;
    return RawButton(
      role: RawButtonRole.toggleSwitch,
      mouseCursor: cursorOf([
        widget.style,
        StreamlineTheme.of(context).switchStyle,
      ]),
      checked: value,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      semanticLabel: widget.semanticLabel ?? wordsOf(label),
      onPressed: live ? () => _flip(!value) : null,
      builder: (context, states, _) {
        final m = Metal.of(context);
        final rtl = Directionality.of(context) == TextDirection.rtl;
        final off = states.contains(WidgetState.disabled);
        final rocker = SwitchThrow(
          on: value,
          onChanged: off ? null : _flip,
          onCross: _crossed,
          rtl: rtl,
          builder: (context, lean) => SizedBox(
            width: 72,
            height: 48,
            child: MetalPart(
              states: states,
              paint: (c, s, v) => m.rocker(c, s, v, lean, rtl),
            ),
          ),
        );
        return _Labelled(control: rocker, label: label, disabled: off);
      },
    );
  }
}
