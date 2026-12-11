/// A fieldset (a group box round controls that answer one question) and a checkbox group in one.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'controls.dart';
import 'parts/face.dart';
import 'theme.dart';
import 'tokens.dart';

/// Controls that answer one question together, in the machine's own fieldset: a [RetroDesktopGroupBox], its etched
/// frame named by [labelText] (the legend) standing in the line, the [children] inside it down a column (or along a
/// row, [direction]), and under them the [helperText] in the meta grey, or in its place the [errorText] after the
/// warning sign. With no [labelText] the controls and their note stand without a frame.
///
/// A screen reader hears the legend as the group's name, the error and help as its hint, and the group invalid while
/// [errorText] is set; each control keeps its own node, and the error marks every control inside as wrong. Built on
/// ui_core's RawInputDecorator.
///
/// ```dart
/// RetroDesktopFieldset(labelText: 'Startup', children: [RetroDesktopCheckRow(label: Text('Sync on start'), value: sync, onChanged: setSync)])
/// ```
class RetroDesktopFieldset extends StatelessWidget {
  /// A fieldset round [children].
  const RetroDesktopFieldset({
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

  /// The legend: what the controls answer, in the frame's line.
  final String? labelText;

  /// A note under the controls.
  final String? helperText;

  /// What is wrong with the set, in the note's place, or null.
  final String? errorText;

  /// Whether an answer is required: a mark after the legend, "required" spoken.
  final bool required;

  /// Whether the controls take input.
  final bool enabled;

  /// Down (the default) or along, wrapping.
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final gap = RetroDesktopSpacing.s8 * t.density.horizontal;
    return RawInputDecorator(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      builder: (context, parts) {
        final note = parts.isError && parts.errorText != null
            ? retroDesktopFieldNote(t, Text(parts.errorText!), error: true)
            : parts.helperText != null
            ? retroDesktopFieldNote(t, Text(parts.helperText!), error: false)
            : null;
        final body = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            parts.control,
            if (note != null)
              Padding(
                padding: const EdgeInsets.only(top: RetroDesktopSpacing.s6),
                child: ExcludeSemantics(child: note),
              ),
          ],
        );
        final legend = parts.labelText;
        if (legend == null) return body;
        return RetroDesktopGroupBox(
          // The frame's name is the group's: heard once, on the group.
          title: ExcludeSemantics(
            child: Text(parts.required ? '$legend *' : legend),
          ),
          child: body,
        );
      },
      child: direction == Axis.vertical
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            )
          : Wrap(
              spacing: gap * 2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: children,
            ),
    );
  }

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

/// Checkboxes that answer one question, any number of them checked, in a [RetroDesktopFieldset]: a
/// [RetroDesktopCheckRow] per option, the legend ([labelText]) in the group box's line and the note or error under
/// them. With [selectAllLabel], a parent row heads the set, the options indented under it: checked while every option
/// is, clear while none is, and mixed (the grey mark) between; a press checks every option that takes one, or clears
/// them once all are checked.
///
/// The options checked are [value], the page's, or the group's own from [initialValue]; [onChanged] hears each change
/// in the options' order, and a null [onChanged] turns every row off ([isEnabled] turns off one). Each row is a tab stop
/// and Space checks it. Built on ui_core's RawCheckboxGroup.
///
/// ```dart
/// RetroDesktopCheckboxGroup<String>(labelText: 'Show', options: const ['Hidden files', 'Extensions'], labelOf: (o) => o, value: shown, onChanged: setShown)
/// ```
class RetroDesktopCheckboxGroup<T> extends StatelessWidget {
  /// A check row per option in [options], in a fieldset.
  const RetroDesktopCheckboxGroup({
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

  /// The options checked, the page's; null keeps them here, from [initialValue].
  final Set<T>? value;

  /// The options checked at first while [value] is null.
  final Set<T> initialValue;

  /// Told the options checked, in the options' order; null turns every row off.
  final ValueChanged<Set<T>>? onChanged;

  /// The legend: the question the rows answer.
  final String? labelText;

  /// A note under the rows.
  final String? helperText;

  /// What is wrong with the set, or null: every box is marked wrong.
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
            RetroDesktopCheckRow(
              label: Text(labelOf(item.value)),
              value: item.checked,
              isError: group.isError,
              onChanged: switch (item.onChanged) {
                final change? => (next) => change(next),
                null => null,
              },
            ),
        ];
        final set = direction == Axis.vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rows,
              )
            : Wrap(spacing: RetroDesktopSpacing.s16, children: rows);
        if (all == null) return set;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RetroDesktopCheckRow(
              label: Text(all),
              value: group.allChecked ?? false,
              mixed: group.allChecked == null,
              isError: group.isError,
              onChanged: switch (group.onAllChanged) {
                final change? => (next) => change(next),
                null => null,
              },
            ),
            // The options a branch in, as the machine's own trees stand.
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: RetroDesktopSpacing.s24,
              ),
              child: set,
            ),
          ],
        );
      },
    );
    return RetroDesktopFieldset(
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
