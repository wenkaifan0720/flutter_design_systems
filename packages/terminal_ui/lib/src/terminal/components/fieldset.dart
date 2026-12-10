/// A fieldset: one legend, help and error for a set of controls, as a
/// program's form prints them; and a checkbox group in one.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'selection.dart';

/// Controls that answer one question together, as a terminal form prints
/// them: the [labelText] (the legend) in bold on its own line, the
/// [children] under it (or along the line, [direction]), and under them the
/// [helperText] dim, or in its place a `✗` and the [errorText] in the
/// danger colour, as every Terminal field's note.
///
/// A screen reader hears the legend as the group's name, the error and help
/// as its hint, and the group invalid while [errorText] is set; each control
/// keeps its own node, and the error marks every control inside with its
/// `✗`. Built on ui_core's RawInputDecorator.
///
/// ```dart
/// TermFieldset(labelText: 'deploy', children: [TermSwitch(value: dryRun, onChanged: setDryRun, label: Text('dry run'))])
/// ```
class TermFieldset extends StatelessWidget {
  /// A fieldset round [children].
  const TermFieldset({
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

  /// Whether an answer is required: a `*` after the legend, and a screen
  /// reader says so.
  final bool required;

  /// Whether the controls are on.
  final bool enabled;

  /// Down (the default) or along the line, a cell apart, wrapping.
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final set = direction == Axis.vertical
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          )
        : Wrap(
            spacing: grid.cols(2),
            crossAxisAlignment: WrapCrossAlignment.center,
            children: children,
          );
    return RawInputDecorator(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      builder: (context, parts) {
        final legend = parts.label;
        final wrong = parts.error;
        final note = parts.isError && wrong != null
            ? DefaultTextStyle(
                style: theme.textStyle.copyWith(color: theme.danger),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // The mark on the note's first line, as a terminal
                    // prints it.
                    ExcludeSemantics(
                      child: Text('${context.termGlyphs.cross} '),
                    ),
                    Flexible(child: wrong),
                  ],
                ),
              )
            : parts.helper == null
            ? null
            : DefaultTextStyle(style: theme.dimStyle, child: parts.helper!);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (legend != null)
              DefaultTextStyle(
                style: theme.boldStyle.copyWith(
                  color: parts.enabled ? theme.foreground : theme.rule,
                ),
                child: Row(
                  children: [
                    Flexible(child: legend),
                    if (parts.required)
                      ExcludeSemantics(
                        child: Text(
                          ' *',
                          style: theme.textStyle.copyWith(color: theme.danger),
                        ),
                      ),
                  ],
                ),
              ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: parts.control,
            ),
            ?note,
          ],
        );
      },
      child: set,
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

/// Checkboxes that answer one question, any number of them checked, in a
/// [TermFieldset]: a `[x] option` line per option, the legend
/// ([labelText]) over them and the help or error under them. With
/// [selectAllLabel], a parent line heads the set, the options indented
/// under it as a tree's: `[x]` while every option is checked, `[ ]` while
/// none is, and `[-]` (mixed) between; a press checks every option that
/// takes one, or clears them once all are checked.
///
/// The options checked are [value], the page's, or the group's own from
/// [initialValue]; [onChanged] hears each change in the options' order, and
/// a null [onChanged] turns every box off ([isEnabled] turns off one). Each
/// box is a tab stop and Space checks it. Built on ui_core's
/// RawCheckboxGroup.
///
/// ```dart
/// TermCheckboxGroup<String>(labelText: 'targets', options: const ['linux', 'macos'], labelOf: (o) => o, value: targets, onChanged: setTargets)
/// ```
class TermCheckboxGroup<T> extends StatelessWidget {
  /// A checkbox line per option in [options], in a fieldset.
  const TermCheckboxGroup({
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

  /// The words after an option's box.
  final String Function(T option) labelOf;

  /// The options checked, the page's; null keeps them here, from
  /// [initialValue].
  final Set<T>? value;

  /// The options checked at first while [value] is null.
  final Set<T> initialValue;

  /// Told the options checked, in the options' order; null turns every box
  /// off.
  final ValueChanged<Set<T>>? onChanged;

  /// The legend: the question the boxes answer.
  final String? labelText;

  /// A note under the boxes.
  final String? helperText;

  /// What is wrong with the set, or null: every box shows its `✗`.
  final String? errorText;

  /// Whether an answer is required.
  final bool required;

  /// Whether an option takes a press; null: all do.
  final bool Function(T option)? isEnabled;

  /// The words of a parent line over the options ("all"); null: none.
  final String? selectAllLabel;

  /// Down (the default) or along the line, wrapping.
  final Axis direction;

  /// What a screen reader calls the group when it has no [labelText].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid;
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
            TermCheckbox(
              value: item.checked,
              label: Text(labelOf(item.value)),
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
            : Wrap(spacing: grid.cols(2), children: boxes);
        if (all == null) return set;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TermCheckbox(
              value: group.allChecked,
              tristate: true,
              label: Text(all),
              isError: group.isError,
              onChanged: group.onAllChanged,
            ),
            // The options under the parent, its box's width in, as a tree
            // indents.
            Padding(
              padding: EdgeInsetsDirectional.only(start: grid.cols(4)),
              child: set,
            ),
          ],
        );
      },
    );
    return TermFieldset(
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
