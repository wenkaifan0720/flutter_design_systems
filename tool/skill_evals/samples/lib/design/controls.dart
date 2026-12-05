import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'face.dart';
import 'theme.dart';

/// A box that is ticked or not ([value]), or partly when [tristate] and
/// [value] is null. A null [onChanged] disables it.
///
/// ```dart
/// TendCheckbox(value: true, onChanged: (value) {}, label: 'Email me')
/// ```
class TendCheckbox extends StatelessWidget {
  /// A checkbox showing [value].
  const TendCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.label,
  }) : assert(tristate || value != null);

  /// Whether it is ticked; null is partly, when [tristate].
  final bool? value;

  /// Called with the next value; null disables the box.
  final ValueChanged<bool?>? onChanged;

  /// Whether null is a value of its own.
  final bool tristate;

  /// The words beside the box, part of its tap target and its name.
  final String? label;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final theme = TendTheme.of(context);
    final c = theme.colors;
    final change = onChanged;
    return RawTapTargetPadding(
      alignment: AlignmentDirectional.centerStart,
      child: RawButton(
        onPressed: change == null ? null : () => change(_next),
        // A checkbox is a checkbox to a screen reader, never also a button.
        role: RawButtonRole.checkbox,
        checked: value ?? false,
        mixed: value == null,
        builder: (context, states, _) {
          final on = value != false;
          final focused = states.contains(WidgetState.focused);
          final off = states.contains(WidgetState.disabled);
          final box = AnimatedTendSurface(
            face: TendFace(
              fill: on ? (off ? c.mutedInk : c.accent) : c.surface,
              rule: focused ? c.ink : (on ? c.accent : c.rule),
              ruleWidth: focused ? 2 : 1,
              foreground: c.onAccent,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(theme.radius / 2),
            ),
            child: SizedBox.square(
              dimension: 20,
              child: CustomPaint(painter: _Tick(value, c.onAccent)),
            ),
          );
          if (label == null) return box;
          return MetaData(
            behavior: HitTestBehavior.opaque,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                box,
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    label!,
                    style: theme.body.copyWith(color: off ? c.mutedInk : c.ink),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<bool?>>.has('onChanged', onChanged))
      ..add(FlagProperty('tristate', value: tristate, ifTrue: 'tristate'));
  }
}

class _Tick extends CustomPainter {
  _Tick(this.value, this.color);

  final bool? value;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (value == false) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    if (value == null) {
      canvas.drawLine(
        Offset(size.width * .28, size.height / 2),
        Offset(size.width * .72, size.height / 2),
        paint,
      );
      return;
    }
    canvas.drawPath(
      Path()
        ..moveTo(size.width * .26, size.height * .52)
        ..lineTo(size.width * .43, size.height * .69)
        ..lineTo(size.width * .75, size.height * .33),
      paint,
    );
  }

  @override
  bool shouldRepaint(_Tick old) => old.value != value || old.color != color;
}

/// An on or off switch. A null [onChanged] disables it.
///
/// ```dart
/// TendSwitch(value: true, onChanged: (value) {}, semanticLabel: 'Wi-Fi')
/// ```
class TendSwitch extends StatelessWidget {
  /// A switch showing [value].
  const TendSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  /// Whether it is on.
  final bool value;

  /// Called with the next value; null disables the switch.
  final ValueChanged<bool>? onChanged;

  /// What a screen reader calls it, when no label beside it names it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = TendTheme.of(context);
    final c = theme.colors;
    final change = onChanged;
    return RawTapTargetPadding(
      child: RawButton(
        onPressed: change == null
            ? null
            : () => change(
                !value,
              ), // A switch is heard on or off, never as a button.
        role: RawButtonRole.toggleSwitch,
        checked: value,
        semanticLabel: semanticLabel,
        builder: (context, states, _) {
          final focused = states.contains(WidgetState.focused);
          return AnimatedTendSurface(
            face: TendFace(
              fill: value ? c.accent : c.surface,
              rule: focused ? c.ink : (value ? c.accent : c.rule),
              ruleWidth: focused ? 2 : 1,
              foreground: value ? c.onAccent : c.mutedInk,
            ),
            shape: const StadiumBorder(),
            child: SizedBox(
              width: 40,
              height: 24,
              child: TendSpringBuilder(
                value: value ? 1 : 0,
                builder: (context, travel, thumb) => Align(
                  alignment: AlignmentDirectional.lerp(
                    AlignmentDirectional.centerStart,
                    AlignmentDirectional.centerEnd,
                    travel,
                  )!,
                  child: thumb,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Builder(
                    builder: (context) => DecoratedBox(
                      decoration: ShapeDecoration(
                        color: DefaultTextStyle.of(context).style.color,
                        shape: const CircleBorder(),
                      ),
                      child: const SizedBox.square(dimension: 16),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('value', value: value, ifTrue: 'on', ifFalse: 'off'))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged));
  }
}

/// One choice of a [TendRadioGroup].
@immutable
class TendRadioOption<T> {
  /// A choice standing for [value], saying [label].
  const TendRadioOption({
    required this.value,
    required this.label,
    this.enabled = true,
  });

  /// What choosing it chooses.
  final T value;

  /// What it says.
  final String label;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A set of choices of which one is chosen: Flutter's [RadioGroup], a
/// [RawRadio] per choice drawn in the design's hand, and ui_core's
/// [RawRadioGroupTraversal] round them, so Tab, the arrows, right-to-left
/// rows and a chosen choice turned off answer as Flutter's own fixes make
/// them.
///
/// ```dart
/// TendRadioGroup<String>(
///   value: 'day',
///   onChanged: (value) {},
///   options: const [
///     TendRadioOption(value: 'day', label: 'Day'),
///     TendRadioOption(value: 'week', label: 'Week'),
///   ],
/// )
/// ```
class TendRadioGroup<T> extends StatelessWidget {
  /// A group choosing [value] among [options].
  const TendRadioGroup({
    super.key,
    required this.value,
    required this.onChanged,
    required this.options,
  });

  /// The chosen value, or null for none yet.
  final T? value;

  /// Called with the value chosen; null shows the choice without offering
  /// it.
  final ValueChanged<T>? onChanged;

  /// The choices, in reading order.
  final List<TendRadioOption<T>> options;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return RadioGroup<T>(
      groupValue: value,
      onChanged: (next) {
        if (change == null || next == null || next == value) return;
        // The design's haptic for a choice, from the table an app can swap.
        RawHaptics.of(context).selectionChanged?.call();
        change(next);
      },
      child: RawRadioGroupTraversal<T>(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final option in options)
              _TendRadio<T>(
                key: ValueKey<T>(option.value),
                option: option,
                enabled: change != null && option.enabled,
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged));
  }
}

class _TendRadio<T> extends StatefulWidget {
  const _TendRadio({super.key, required this.option, required this.enabled});

  final TendRadioOption<T> option;
  final bool enabled;

  @override
  State<_TendRadio<T>> createState() => _TendRadioState<T>();
}

class _TendRadioState<T> extends State<_TendRadio<T>> {
  // RawRadio takes a node of its own; the radio owns it and disposes it.
  final FocusNode _node = FocusNode(debugLabel: 'TendRadio');

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = TendTheme.of(context);
    final c = theme.colors;
    return RawTapTargetPadding(
      alignment: AlignmentDirectional.centerStart,
      // One node: the radio and its words.
      child: MergeSemantics(
        child: RawRadio<T>(
          value: widget.option.value,
          mouseCursor: WidgetStateMouseCursor.clickable,
          toggleable: false,
          focusNode: _node,
          autofocus: false,
          groupRegistry: RadioGroup.maybeOf<T>(context),
          enabled: widget.enabled,
          builder: (context, radio) {
            final states = radio.states;
            final chosen = radio.value ?? false;
            final focused = states.contains(WidgetState.focused);
            final off = states.contains(WidgetState.disabled);
            // The whole choice takes the press, the gap between the mark
            // and the words too: the box a tap reaches is the box a screen
            // reader outlines.
            return MetaData(
              behavior: HitTestBehavior.opaque,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedTendSurface(
                    face: TendFace(
                      fill: c.surface,
                      rule: focused ? c.ink : (chosen ? c.accent : c.rule),
                      ruleWidth: focused || chosen ? 2 : 1,
                      foreground: off ? c.mutedInk : c.accent,
                    ),
                    shape: const CircleBorder(),
                    child: SizedBox.square(
                      dimension: 20,
                      child: Center(
                        child: TendSpringBuilder(
                          value: chosen ? 1 : 0,
                          builder: (context, scale, dot) =>
                              Transform.scale(scale: scale, child: dot),
                          child: Builder(
                            builder: (context) => DecoratedBox(
                              decoration: ShapeDecoration(
                                color: DefaultTextStyle.of(context).style.color,
                                shape: const CircleBorder(),
                              ),
                              child: const SizedBox.square(dimension: 10),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      widget.option.label,
                      style: theme.body.copyWith(
                        color: off ? c.mutedInk : c.ink,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
