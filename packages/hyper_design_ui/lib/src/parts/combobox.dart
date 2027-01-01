import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'select.dart';
import 'text_field.dart';

/// A text field with a list of the options that match what is typed. For a few
/// options, use a [HyperSelect].
///
/// ```dart
/// HyperCombobox<City>(
///   labelText: 'City',
///   options: cities,
///   displayStringForOption: (city) => city.name,
///   value: city,
///   onSelected: (next) => setState(() => city = next),
/// )
/// ```
///
/// {@category Inputs}
class HyperCombobox<T extends Object> extends StatelessWidget {
  /// A field for one of [options].
  const HyperCombobox({
    super.key,
    required this.options,
    required this.displayStringForOption,
    required this.onSelected,
    this.value,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.requireSelection = false,
    this.isOptionEnabled,
    this.controller,
    this.focusNode,
    this.style,
    this.menuStyle,
  });

  /// The options.
  final Iterable<T> options;

  /// The text of an option. What is typed is compared with it.
  final String Function(T option) displayStringForOption;

  /// Called with the chosen option; null disables it.
  final ValueChanged<T>? onSelected;

  /// The chosen option.
  final T? value;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// Whether a text that is no option is replaced by the last chosen one when
  /// the field loses the focus.
  final bool requireSelection;

  /// Whether an option can be chosen; null allows all.
  final bool Function(T option)? isOptionEnabled;

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [HyperThemeData.textFieldStyle]: the background, the
  /// outline, the text, the corners, the space inside and the smallest size.
  final HyperStyle? style;

  /// The style of the list, over [HyperThemeData.menuStyle].
  final HyperStyle? menuStyle;

  @override
  Widget build(BuildContext context) {
    final theme = HyperTheme.of(context);
    final part = HyperPart(
      context,
      [style, theme.textFieldStyle],
      {if (!enabled) WidgetState.disabled},
    );
    return RawCombobox<T>(
      options: options,
      value: value,
      onSelected: onSelected,
      displayStringForOption: displayStringForOption,
      requireSelection: requireSelection,
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      isOptionEnabled: isOptionEnabled,
      controller: controller,
      focusNode: focusNode,
      semanticLabel: labelText,
      fieldBuilder: (context, field) => HyperTextField(
        controller: field.controller,
        focusNode: field.focusNode,
        labelText: labelText,
        hintText: hintText,
        helperText: helperText,
        errorText: errorText,
        required: required,
        enabled: enabled,
        onEditingComplete: field.submit,
        style: style,
        // As a select's, and where that one stands: 2 nearer to the edge than
        // another icon.
        trailing: Align(
          alignment: AlignmentDirectional.centerStart,
          // The sign is 11 wide.
          widthFactor: 9 / 11,
          heightFactor: 1,
          child: HyperIcon(
            HyperIcons.updown,
            size: 17,
            weight: 1.5,
            color: part.iconInk(theme.colors.mark),
            applyTextScaling: false,
          ),
        ),
      ),
      optionBuilder: (context, option, states) => HyperMenuRow(
        label: Text(displayStringForOption(option)),
        states: states,
        chosen: option == value,
        underField: true,
        style: menuStyle,
      ),
      motion: HyperMotion.menu,
      closeMotion: HyperMotion.menuOut,
      surfaceBuilder: (context, list) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: HyperMenuPanel(
          animation: RawCombobox.animationOf(context),
          style: menuStyle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: list,
          ),
        ),
      ),
      emptyBuilder: (context) => Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 10,
          vertical: HyperPart(context, const [], const {}).room(11),
        ),
        child: Text(
          RawWidgetsLocalizations.of(context).noResultsLabel,
          style: theme.textTheme.body.copyWith(color: theme.colors.inkMuted),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
