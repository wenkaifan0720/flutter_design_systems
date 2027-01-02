import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'choices.dart';
import 'common.dart';
import 'field.dart';

/// Checkboxes that answer one question, of which any number can be checked.
///
/// ```dart
/// Win95CheckboxGroup<String>(
///   labelText: 'Show in the list:',
///   options: const ['Size', 'Date', 'Owner'],
///   labelOf: (column) => column,
///   value: columns,
///   onChanged: (next) => setState(() => columns = next),
/// )
/// ```
///
/// {@category Choices}
class Win95CheckboxGroup<T> extends StatelessWidget {
  /// Lets the user check some of [options].
  const Win95CheckboxGroup({
    super.key,
    required this.options,
    required this.labelOf,
    required this.value,
    required this.onChanged,
    this.isEnabled,
    this.direction = Axis.vertical,
    this.labelText,
    this.helperText,
    this.errorText,
    this.selectAllLabel,
    this.style,
  });

  /// The answers.
  final List<T> options;

  /// The label of an answer.
  final String Function(T value) labelOf;

  /// Those that are checked.
  final Set<T> value;

  /// Called with those that are checked now. Null switches the group off.
  final ValueChanged<Set<T>>? onChanged;

  /// Says which answers can be changed; null says all.
  final bool Function(T value)? isEnabled;

  /// Whether the boxes stand under each other or side by side.
  final Axis direction;

  /// The question, above the boxes.
  final String? labelText;

  /// What helps to answer, below the boxes.
  final String? helperText;

  /// What is wrong with the answer, in red under the boxes.
  final String? errorText;

  /// The label of a box that checks all others, which stand indented under it.
  final String? selectAllLabel;

  /// Its style, over [Win95ThemeData.checkboxStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    return Win95Field(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: onChanged != null,
      child: RawCheckboxGroup<T>(
        options: options,
        value: value,
        onChanged: onChanged,
        isEnabled: isEnabled,
        semanticLabel: labelText == null ? selectAllLabel : null,
        builder: (context, group) {
          final boxes = RawChipGroup(
            direction: direction,
            spacing: grid.size(
              direction == Axis.vertical
                  ? 4
                  : touched
                  ? 20
                  : 12,
            ),
            runSpacing: grid.size(4),
            children: [
              for (final item in group.items)
                Win95Checkbox(
                  value: item.checked,
                  onChanged: item.onChanged,
                  label: Text(labelOf(item.value)),
                  style: style,
                ),
            ],
          );
          final all = selectAllLabel;
          if (all == null) return boxes;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: grid.size(4),
            children: [
              Win95Checkbox(
                value: group.allChecked,
                tristate: true,
                onChanged: group.onAllChanged,
                label: Text(all),
                style: style,
              ),
              win95Padding(
                context,
                boxes,
                start:
                    (win95TickBoxSize(context) + (touched ? 7 : 4)) *
                    win95TimesOf(
                      context,
                      Win95Theme.of(context).textTheme.body,
                    ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}
