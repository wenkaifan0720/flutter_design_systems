import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../material/throw.dart';
import '../material/touch.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A control with its words beside it, all one target.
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

/// A check box as a push-latch: a chrome cap with a jewel lamp, set in a
/// dark gap. Checked, the cap is latched a step down in its gap and the
/// jewel is lit; unchecked, it stands proud with the jewel dark. Mixed
/// ([tristate] and a null [value]), it rests half way and its jewel is dark
/// but for a lit dash.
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
  /// A latch showing [value].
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
  }) : assert(tristate || value != null);

  /// Checked, unchecked, or mixed (null, with [tristate]).
  final bool? value;

  /// Called with the next value when pressed; null turns it off.
  final ValueChanged<bool?>? onChanged;

  /// Whether a press goes on from checked to mixed.
  final bool tristate;

  /// Whether the choice is in error: an error mark stands after the label.
  final bool isError;

  /// The words beside the latch, part of its target.
  final Widget? label;

  /// What a screen reader hears; the label's words when null.
  final String? semanticLabel;

  /// The focus node.
  final FocusNode? focusNode;

  /// Whether it takes the focus when first shown.
  final bool autofocus;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return RawButton(
      role: RawButtonRole.checkbox,
      checked: value ?? false,
      mixed: value == null,
      isError: isError,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel ?? wordsOf(label),
      onPressed: change == null ? null : () => change(_next),
      builder: (context, states, _) {
        final m = Metal.of(context);
        final t = switch (value) {
          true => 1.0,
          false => 0.0,
          null => 0.5,
        };
        final latch = SizedBox.square(
          dimension: 44,
          child: MetalPart(
            states: states,
            on: t,
            onCurve: Curves.easeOutBack,
            // Mixed: the cap rests half way and the jewel is dark but for a
            // lit dash, so it reads apart from checked even in greyscale.
            paint: (c, s, v) => m.latch(
              c,
              s,
              v,
              v.on,
              lit: value == true ? v.on : 0,
              mixed: value == null ? 1 : 0,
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

/// A radio button as a round catalin key with a jewel. Chosen, the key is
/// latched down and its jewel lit; choosing another pops it back up.
///
/// Inside a Flutter `RadioGroup` it takes the group's value and arrow keys;
/// on its own it reads [groupValue] and calls [onChanged].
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
  /// A radio key for [value].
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
  });

  /// The value this key stands for.
  final T value;

  /// The chosen value, outside a `RadioGroup`.
  final T? groupValue;

  /// Called with [value] when chosen, outside a `RadioGroup`; null turns it
  /// off there.
  final ValueChanged<T>? onChanged;

  /// Whether it takes input; inside a group, true when null.
  final bool? enabled;

  /// The words beside the key, part of its target.
  final Widget? label;

  /// What a screen reader hears; the label's words when null.
  final String? semanticLabel;

  /// The focus node.
  final FocusNode? focusNode;

  /// Whether it takes the focus when first shown.
  final bool autofocus;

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
  Widget build(BuildContext context) {
    final group = RadioGroup.maybeOf<T>(context);
    if (group == null) {
      final change = widget.onChanged;
      final on = widget.value == widget.groupValue;
      return RawButton(
        role: RawButtonRole.radio,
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
      child: RawRadio<T>(
        value: widget.value,
        mouseCursor: WidgetStateMouseCursor.clickable,
        toggleable: false,
        focusNode: _node,
        autofocus: widget.autofocus,
        groupRegistry: group,
        enabled: widget.enabled ?? true,
        builder: (context, radio) {
          Widget face = Listener(
            // Hit all over, between the key and its label too.
            behavior: HitTestBehavior.opaque,
            child: _face(context, {
              ...radio.states,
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

/// A switch as a rocker seen from above: one chrome paddle in a dark well.
/// The half it is set to is pressed in, sunk and shaded; the other is raised
/// into the light; on, the I is lit from behind.
///
/// Its throw resists, snaps over centre with a haptic tick and settles with
/// one small overshoot. Tap it, press Space, or drag the paddle sideways:
/// past centre it snaps over, short of it it springs back. Right to left
/// mirrors it, light and all. With Reduce Motion it just goes.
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
  /// A rocker showing [value].
  const StreamlineSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  /// On or off.
  final bool value;

  /// Called with the new value; null turns it off.
  final ValueChanged<bool>? onChanged;

  /// The words beside the switch, part of its target.
  final Widget? label;

  /// What a screen reader hears; the label's words when null.
  final String? semanticLabel;

  /// The focus node.
  final FocusNode? focusNode;

  /// Whether it takes the focus when first shown.
  final bool autofocus;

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
  Widget build(BuildContext context) {
    final StreamlineSwitch(:value, :label) = widget;
    final live = widget.onChanged != null;
    return RawButton(
      role: RawButtonRole.toggleSwitch,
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
