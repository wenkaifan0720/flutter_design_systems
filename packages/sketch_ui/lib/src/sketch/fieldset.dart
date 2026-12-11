/// A fieldset and a checkbox group in Sketch's hand.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'choices.dart';
import 'parts/field_box.dart' show SketchOwnFocus;
import 'text_field.dart';
import 'theme.dart';

/// Controls that answer one question together, as a [SketchField] stands
/// round one: the legend ([labelText]) over them in the hand, the
/// [children] down a column (or along a line, [direction]), and under them
/// the [helperText], or in its place the [errorText] after the pencil's
/// warning mark in the danger colour. Each control shows its own focus, so
/// the legend draws no zigzag.
///
/// A screen reader hears the legend as the group's name, the error and help
/// as its hint, and the group invalid while [errorText] is set; each control
/// keeps its own node, and the error marks every control inside as wrong.
/// Built on ui_core's RawInputDecorator.
///
/// ```dart
/// SketchFieldset(labelText: 'Reminders', children: [SketchCheckbox(label: Text('By email'), value: mail, onChanged: setMail)])
/// ```
///
/// {@category Forms}
class SketchFieldset extends StatelessWidget {
  /// A fieldset round [children].
  const SketchFieldset({
    super.key,
    required this.children,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.direction = Axis.vertical,
  });

  /// The controls.
  final List<Widget> children;

  /// The legend: what the controls answer.
  final String? labelText;

  /// A note under the controls.
  final String? helperText;

  /// What is wrong with the set, in the note's place, or null.
  final String? errorText;

  /// Whether an answer is required: a mark after the legend, "required"
  /// spoken.
  final bool required;

  /// Whether the controls take input.
  final bool enabled;

  /// Down (the default) or along, wrapping.
  final Axis direction;

  @override
  Widget build(BuildContext context) => SketchField(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    required: required,
    enabled: enabled,
    child: SketchOwnFocus(
      child: direction == Axis.vertical
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            )
          : Wrap(
              spacing: SketchSpacing.large,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: children,
            ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        EnumProperty<Axis>('direction', direction, defaultValue: Axis.vertical),
      );
  }
}

/// Checkboxes that answer one question, any number of them checked, in a
/// [SketchFieldset]: a [SketchCheckbox] with its words per option, the
/// legend ([labelText]) over them and the note or error under them. With
/// [selectAllLabel], a parent box heads the set, the options indented under
/// it: ticked while every option is, empty while none is, and marked with
/// the pencil's dash between; a press ticks every option that takes one, or
/// clears them once all are ticked.
///
/// The options ticked are [value], the page's, or the group's own from
/// [initialValue]; [onChanged] hears each change in the options' order, and
/// a null [onChanged] turns every box off ([isEnabled] turns off one). Each
/// box is a tab stop and Space ticks it. Built on ui_core's
/// RawCheckboxGroup.
///
/// ```dart
/// SketchCheckboxGroup<String>(labelText: 'Bring', options: const ['Pencils', 'Paper'], labelOf: (o) => o, value: bring, onChanged: setBring)
/// ```
///
/// {@category Forms}
class SketchCheckboxGroup<T> extends StatelessWidget {
  /// A checkbox per option in [options], in a fieldset.
  const SketchCheckboxGroup({
    super.key,
    required this.options,
    required this.labelOf,
    this.value,
    this.initialValue = const {},
    this.onChanged,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.isEnabled,
    this.selectAllLabel,
    this.direction = Axis.vertical,
    this.semanticLabel,
  });

  /// The options, in order.
  final List<T> options;

  /// The words beside an option's box.
  final String Function(T option) labelOf;

  /// The options ticked, the page's; null keeps them here, from
  /// [initialValue].
  final Set<T>? value;

  /// The options ticked at first while [value] is null.
  final Set<T> initialValue;

  /// Told the options ticked, in the options' order; null turns every box
  /// off.
  final ValueChanged<Set<T>>? onChanged;

  /// The legend: the question the boxes answer.
  final String? labelText;

  /// A note under the boxes.
  final String? helperText;

  /// What is wrong with the set, or null: every box is drawn wrong.
  final String? errorText;

  /// Whether an answer is required.
  final bool required;

  /// Whether an option takes a press; null: all do.
  final bool Function(T option)? isEnabled;

  /// The words of a parent box over the options ("Select all"); null: none.
  final String? selectAllLabel;

  /// Down (the default) or along, wrapping.
  final Axis direction;

  /// What a screen reader calls the group when it has no [labelText].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final legend = labelText != null || helperText != null || errorText != null;
    final group = RawCheckboxGroup<T>(
      options: options,
      value: value,
      initialValue: initialValue,
      onChanged: onChanged,
      isEnabled: isEnabled,
      semanticLabel: legend ? null : semanticLabel,
      builder: (context, group) {
        final all = selectAllLabel;
        final boxes = [
          for (final item in group.items)
            SketchCheckbox(
              label: Text(labelOf(item.value)),
              value: item.checked,
              isError: group.isError,
              onChanged: item.onChanged,
            ),
        ];
        final set = direction == Axis.vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: boxes,
              )
            : Wrap(spacing: SketchSpacing.large, children: boxes);
        if (all == null) return set;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SketchCheckbox(
              label: Text(all),
              value: group.allChecked,
              tristate: true,
              isError: group.isError,
              onChanged: group.onAllChanged,
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: SketchSpacing.large,
              ),
              child: set,
            ),
          ],
        );
      },
    );
    return SketchFieldset(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: onChanged != null,
      children: [group],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(ObjectFlagProperty<String Function(T)>.has('labelOf', labelOf))
      ..add(IterableProperty<T>('value', value, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initialValue',
          initialValue,
          defaultValue: const <Never>{},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has('onChanged', onChanged),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(ObjectFlagProperty<bool Function(T)>.has('isEnabled', isEnabled))
      ..add(
        StringProperty('selectAllLabel', selectAllLabel, defaultValue: null),
      )
      ..add(
        EnumProperty<Axis>('direction', direction, defaultValue: Axis.vertical),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
