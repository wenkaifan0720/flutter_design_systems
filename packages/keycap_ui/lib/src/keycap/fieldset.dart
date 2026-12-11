/// A fieldset: one label, help and error for a set of controls; and a
/// checkbox group in one.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'choices.dart';
import 'fields.dart';
import 'theme.dart';

/// Controls that answer one question together, set as every Keycap field
/// is: the [labelText] (the legend) over them, the [children] down a column
/// (or along a row, [direction]), and under them the [helperText], or in
/// its place the [errorText] in the danger text colour. A [KeycapField]
/// round a group.
///
/// A screen reader hears the legend as the group's name, the error and help
/// as its hint, and the group invalid while [errorText] is set; each control
/// keeps its own node, and the error rings every key inside in the danger
/// colour. Built on ui_core's RawInputDecorator.
///
/// ```dart
/// KeycapFieldset(labelText: 'Sync', children: [KeycapSwitch(value: wifiOnly, onChanged: setWifiOnly, semanticLabel: 'Only on Wi-Fi')])
/// ```
class KeycapFieldset extends StatelessWidget {
  /// A fieldset round [children].
  const KeycapFieldset({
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
  Widget build(BuildContext context) => KeycapField(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    required: required,
    enabled: enabled,
    child: direction == Axis.vertical
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: KeycapSpacing.small,
            children: children,
          )
        : Wrap(
            spacing: KeycapSpacing.large,
            runSpacing: KeycapSpacing.small,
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
/// [KeycapFieldset]: a [KeycapCheckbox] key per option with its words beside
/// it (a press on the words latches the key too), the legend ([labelText])
/// over them and the help or error under them. With [selectAllLabel], a
/// parent key heads the set, the options indented under it: latched with a
/// tick while every option is, up while none is, and latched with a bar
/// (mixed) between; a press latches every option that takes one, or lets
/// them all up once all are latched.
///
/// The options checked are [value], the page's, or the group's own from
/// [initialValue]; [onChanged] hears each change in the options' order, and
/// a null [onChanged] turns every key off ([isEnabled] turns off one). Each
/// key is a tab stop and Space presses it. Built on ui_core's
/// RawCheckboxGroup.
///
/// ```dart
/// KeycapCheckboxGroup<String>(labelText: 'Export', options: const ['PNG', 'SVG'], labelOf: (o) => o, value: formats, onChanged: setFormats)
/// ```
class KeycapCheckboxGroup<T> extends StatelessWidget {
  /// A checkbox per option in [options], in a fieldset.
  const KeycapCheckboxGroup({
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

  /// The words beside an option's key.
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

  /// What is wrong with the set, or null: every key is ringed in the danger
  /// colour.
  final String? errorText;

  /// Whether an answer is required.
  final bool required;

  /// Whether an option takes a press; null: all do.
  final bool Function(T option)? isEnabled;

  /// The words of a parent key over the options ("Select all"); null: none.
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
        final lines = [
          for (final item in group.items)
            _KeycapCheckLine(
              label: labelOf(item.value),
              value: item.checked,
              isError: group.isError,
              onChanged: item.onChanged,
            ),
        ];
        final set = direction == Axis.vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: KeycapSpacing.small,
                children: lines,
              )
            : Wrap(
                spacing: KeycapSpacing.large,
                runSpacing: KeycapSpacing.small,
                children: lines,
              );
        if (all == null) return set;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: KeycapSpacing.small,
          children: [
            _KeycapCheckLine(
              label: all,
              value: group.allChecked,
              tristate: true,
              isError: group.isError,
              onChanged: group.onAllChanged,
            ),
            // The options under the parent's words: its key and gap in.
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: KeycapCheckbox.size + KeycapSpacing.small,
              ),
              child: set,
            ),
          ],
        );
      },
    );
    return KeycapFieldset(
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

// A checkbox key and its words: the key is the control (named by the
// words), a press on the words latches it too.
class _KeycapCheckLine extends StatelessWidget {
  const _KeycapCheckLine({
    required this.label,
    required this.value,
    required this.isError,
    required this.onChanged,
    this.tristate = false,
  });

  final String label;
  final bool? value;
  final bool isError;
  final ValueChanged<bool?>? onChanged;
  final bool tristate;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final change = onChanged;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        KeycapCheckbox(
          value: value,
          tristate: tristate,
          semanticLabel: label,
          isError: isError,
          onChanged: change,
        ),
        const SizedBox(width: KeycapSpacing.small),
        Flexible(
          child: ExcludeSemantics(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: change == null
                  ? null
                  : () => change(switch (value) {
                      true => tristate ? null : false,
                      false => true,
                      null => false,
                    }),
              child: Text(
                label,
                style: theme.textTheme.body.copyWith(
                  color: change == null
                      ? theme.colors.textMuted
                      : theme.colors.text,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
