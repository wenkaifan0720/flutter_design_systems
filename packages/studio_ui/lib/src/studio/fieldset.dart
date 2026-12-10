/// A fieldset: one legend, help and error for a set of controls; and a
/// checkbox group in one.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'choices.dart';
import 'entry.dart' show StudioFormField;
import 'theme.dart';

/// Controls that answer one question together: the [labelText] printed
/// over them as a field's label is (the legend), the [children] down a
/// column (or along a row, [direction]), and under them the [helperText],
/// or in its place the [errorText] beside a lit danger lamp, as every Studio
/// field draws them.
///
/// A screen reader hears the legend as the group's name, the error and help
/// as its hint, and the group invalid while [errorText] is set; each control
/// keeps its own node, and the error lights every key inside in the danger
/// colour. Built on ui_core's RawInputDecorator.
///
/// ```dart
/// StudioFieldset(labelText: 'Monitor', children: [StudioSwitch(value: talkback, onChanged: setTalkback, semanticLabel: 'Talkback')])
/// ```
class StudioFieldset extends StatelessWidget {
  /// A fieldset round [children].
  const StudioFieldset({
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

  /// Whether an answer is required (a screen reader says so).
  final bool required;

  /// Whether the controls are on.
  final bool enabled;

  /// Down (the default) or along, wrapping.
  final Axis direction;

  @override
  Widget build(BuildContext context) => StudioFormField(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    isRequired: required,
    enabled: enabled,
    child: direction == Axis.vertical
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          )
        : Wrap(
            spacing: StudioSpacing.large,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: children,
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
/// [StudioFieldset]: a [StudioCheckRow] per option (the whole row one key),
/// the legend ([labelText]) over them and the help or error under them.
/// With [selectAllLabel], a parent row heads the set, the options indented
/// under it: latched while every option is, out while none is, and mixed (a
/// lit dash) between; a press latches every option that takes one, or
/// releases them once all are in.
///
/// The options checked are [value], the page's, or the group's own from
/// [initialValue]; [onChanged] hears each change in the options' order, and
/// a null [onChanged] turns every key off ([isEnabled] turns off one). Each
/// row is a tab stop and Space latches it. Built on ui_core's
/// RawCheckboxGroup.
///
/// ```dart
/// StudioCheckboxGroup<String>(labelText: 'Export', options: const ['MP3', 'WAV'], labelOf: (o) => o, value: formats, onChanged: setFormats)
/// ```
class StudioCheckboxGroup<T> extends StatelessWidget {
  /// A checkbox row per option in [options], in a fieldset.
  const StudioCheckboxGroup({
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

  /// The words on an option's row.
  final String Function(T option) labelOf;

  /// The options checked, the page's; null keeps them here, from
  /// [initialValue].
  final Set<T>? value;

  /// The options checked at first while [value] is null.
  final Set<T> initialValue;

  /// Told the options checked, in the options' order; null turns every key
  /// off.
  final ValueChanged<Set<T>>? onChanged;

  /// The legend: the question the keys answer.
  final String? labelText;

  /// A note under the keys.
  final String? helperText;

  /// What is wrong with the set, or null: every key's edge lights in the
  /// danger colour.
  final String? errorText;

  /// Whether an answer is required.
  final bool required;

  /// Whether an option takes a press; null: all do.
  final bool Function(T option)? isEnabled;

  /// The words of a parent row over the options ("Select all"); null: none.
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
        final rows = [
          for (final item in group.items)
            StudioCheckRow(
              label: Text(labelOf(item.value)),
              value: item.checked,
              isError: group.isError,
              onChanged: item.onChanged,
            ),
        ];
        final set = direction == Axis.vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rows,
              )
            : Wrap(spacing: StudioSpacing.large, children: rows);
        if (all == null) return set;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StudioCheckRow(
              label: Text(all),
              value: group.allChecked ?? false,
              mixed: group.allChecked == null,
              isError: group.isError,
              onChanged: group.onAllChanged,
            ),
            // The options stand under the parent, indented by its key and
            // gap.
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: StudioCheckbox.size + StudioSpacing.medium,
              ),
              child: set,
            ),
          ],
        );
      },
    );
    return StudioFieldset(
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
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        StringProperty('selectAllLabel', selectAllLabel, defaultValue: null),
      )
      ..add(
        EnumProperty<Axis>('direction', direction, defaultValue: Axis.vertical),
      );
  }
}
