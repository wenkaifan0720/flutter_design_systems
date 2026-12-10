/// A fieldset: one legend, help and error for a set of controls; and a
/// checkbox group in one.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../helpers/controls.dart' show minimalTapTargetHeight;
import '../helpers/field.dart';
import '../helpers/message_reveal.dart';
import '../localizations.dart';
import '../theme.dart';
import 'check.dart';

/// Controls that answer one question together, as shadcn/ui's FieldSet: the
/// [labelText] over them as the legend (a quiet asterisk after it when
/// [required]), the [helperText] under the legend in the muted colour, the
/// [children] in a column (or a row, [direction]) 12 px apart, and the
/// [errorText] under them in the destructive colour.
///
/// A screen reader hears the legend as the group's name, the error and help
/// as its hint, and the group invalid while [errorText] is set; each control
/// keeps its own node. The error marks every control inside wrong too (each
/// checkbox's edge in the destructive colour), as shadcn/ui marks each
/// control `aria-invalid`. The behaviour is ui_core's ([RawInputDecorator]).
///
/// ```dart
/// MinimalFieldset(labelText: 'Notify me', children: [MinimalSwitch(value: mail, onChanged: setMail, label: Text('By email')), MinimalSwitch(value: push, onChanged: setPush, label: Text('By push'))])
/// ```
class MinimalFieldset extends StatelessWidget {
  /// A fieldset round [children].
  const MinimalFieldset({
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

  /// A quiet line under the legend.
  final String? helperText;

  /// What is wrong with the set, or null.
  final String? errorText;

  /// Whether an answer is required: an asterisk, and "required" said after
  /// the legend.
  final bool required;

  /// Whether the controls take input; the words dim with them.
  final bool enabled;

  /// Down (the default) or along, wrapping.
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final words = MinimalLocalizations.of(context);
    final set = direction == Axis.vertical
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: MinimalSpacing.s12,
            children: children,
          )
        : Wrap(
            spacing: MinimalSpacing.s24,
            runSpacing: MinimalSpacing.s12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: children,
          );
    final field = RawInputDecorator(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      requiredHint: words.required,
      builder: (context, parts) {
        final legend = parts.label;
        final help = parts.helper;
        final wrong = parts.error;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (legend != null)
              DefaultTextStyle(
                style: t.body.medium.c(t.foreground),
                child: Row(
                  children: [
                    Flexible(child: legend),
                    if (parts.required)
                      ExcludeSemantics(
                        child: Text(
                          ' *',
                          style: t.body.medium.c(t.textTertiary),
                        ),
                      ),
                  ],
                ),
              ),
            if (help != null)
              Padding(
                padding: const EdgeInsets.only(top: MinimalSpacing.s4),
                child: DefaultTextStyle(
                  style: t.bodySmall.c(t.mutedForeground),
                  child: help,
                ),
              ),
            if (legend != null || help != null)
              const SizedBox(height: MinimalSpacing.s12),
            MinimalFieldErrorScope(
              wrong: parts.isError,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: parts.control,
              ),
            ),
            // The line grows open and fades in (and out), never jumps.
            MinimalMessageReveal(
              id: parts.errorText,
              child: wrong == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(top: MinimalSpacing.s12),
                      child: DefaultTextStyle(
                        style: t.bodySmall.c(t.destructiveText),
                        child: wrong,
                      ),
                    ),
            ),
          ],
        );
      },
      child: set,
    );
    return enabled ? field : Opacity(opacity: t.disabledOpacity, child: field);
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
/// [MinimalFieldset]: the legend ([labelText]), help and error for the set,
/// and a [MinimalCheckbox] per option with its label beside it (a tap on the
/// label checks it too). With [selectAllLabel], a parent checkbox heads the
/// set, the options indented under it: checked while every option is,
/// clear while none is, and mixed between; a press checks every option that
/// takes one, or clears them once all are checked.
///
/// The options checked are [value], the page's, or the group's own from
/// [initialValue]; [onChanged] hears each change in the options' order, and
/// a null [onChanged] turns every box off ([isEnabled] turns off one).
/// Each box is a tab stop and Space checks it, as shadcn/ui's checkboxes.
/// The behaviour is ui_core's ([RawCheckboxGroup]).
///
/// ```dart
/// MinimalCheckboxGroup<String>(labelText: 'Sidebar', options: const ['Recents', 'Home'], labelOf: (o) => o, value: shown, onChanged: setShown)
/// ```
class MinimalCheckboxGroup<T> extends StatelessWidget {
  /// A checkbox per option in [options], in a fieldset.
  const MinimalCheckboxGroup({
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

  /// A quiet line under the legend.
  final String? helperText;

  /// What is wrong with the set, or null: every box's edge turns the
  /// destructive colour.
  final String? errorText;

  /// Whether an answer is required.
  final bool required;

  /// Whether an option takes a press; null: all do.
  final bool Function(T option)? isEnabled;

  /// The words of a parent checkbox over the options ("Select all"); null:
  /// none.
  final String? selectAllLabel;

  /// Down (the default) or along, wrapping.
  final Axis direction;

  /// What a screen reader calls the group when it has no [labelText].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final legend = labelText != null || helperText != null || errorText != null;
    return MinimalFieldset(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: onChanged != null,
      children: [
        RawCheckboxGroup<T>(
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
                _MinimalCheckLine(
                  label: labelOf(item.value),
                  value: item.checked,
                  onChanged: item.onChanged,
                  invalid: group.isError,
                ),
            ];
            // Each line stands as tall as its press target: the targets
            // meet, and the lines need no space of their own between them.
            final set = direction == Axis.vertical
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: boxes,
                  )
                : Wrap(spacing: MinimalSpacing.s24, children: boxes);
            if (all == null) return set;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _MinimalCheckLine(
                  label: all,
                  value: group.allChecked ?? false,
                  mixed: group.allChecked == null,
                  onChanged: group.onAllChanged,
                  invalid: group.isError,
                ),
                // The options stand under the parent, indented by its box
                // and gap.
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: 16 + MinimalSpacing.s12,
                  ),
                  child: set,
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(IterableProperty<T>('value', value, defaultValue: null))
      ..add(IterableProperty<T>('initialValue', initialValue))
      ..add(
        ObjectFlagProperty<String Function(T option)>.has('labelOf', labelOf),
      )
      ..add(
        ObjectFlagProperty<bool Function(T option)?>.has(
          'isEnabled',
          isEnabled,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has('onChanged', onChanged),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(
        StringProperty('selectAllLabel', selectAllLabel, defaultValue: null),
      )
      ..add(
        EnumProperty<Axis>('direction', direction, defaultValue: Axis.vertical),
      );
  }
}

// One option: its box, and its words beside it (a tap on them checks it
// too), the box centred on the words' first line.
class _MinimalCheckLine extends StatelessWidget {
  const _MinimalCheckLine({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.invalid,
    this.mixed = false,
  });

  final String label;
  final bool value;
  final bool mixed;
  final ValueChanged<bool?>? onChanged;
  final bool invalid;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final onChanged = this.onChanged;
    final style = t.body.c(onChanged == null ? t.textTertiary : t.foreground);
    final line = MediaQuery.textScalerOf(context)
        .scale((style.fontSize ?? 14) * (style.height ?? 1.4));
    // The box's target is taller than the box and grows toward the end, over
    // the words' start: the words stand 12 after the box itself, and the box
    // centres on their first line.
    final target = minimalTapTargetHeight(context);
    final box = MinimalCheckbox(
      value: value,
      mixed: mixed,
      semanticLabel: label,
      invalid: invalid,
      onChanged: onChanged == null ? null : (next) => onChanged(next),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: target),
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: 16 + MinimalSpacing.s12,
              top: math.max(0, (target - line) / 2),
            ),
            child: ExcludeSemantics(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onChanged == null ? null : () => onChanged(!value),
                child: Text(label, style: style),
              ),
            ),
          ),
          PositionedDirectional(
            start: 0,
            top: math.max(0, (line - target) / 2),
            child: box,
          ),
        ],
      ),
    );
  }
}
