import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/list_option.dart';
import '../../parts/paint.dart';
import '../../parts/list_open.dart';
import '../../theme.dart';
import '../text-field/text_field.dart';
import '../../parts/glyph_slot.dart';

/// A text field that finds one option of a long list while the user types.
///
/// Give the [options], or a [search] that loads them. For a few options use a
/// [CivicSelect] or a [CivicRadioGroup].
///
/// ```dart
/// CivicCombobox<String>(
///   labelText: 'Street',
///   options: streets,
///   onSelected: (value) => setState(() => street = value),
/// )
/// ```
class CivicCombobox<T extends Object> extends StatelessWidget {
  /// A field that finds one of the [options].
  const CivicCombobox({
    super.key,
    this.options = const [],
    this.search,
    this.displayStringForOption,
    this.value,
    this.onSelected,
    this.labelText,
    this.helperText,
    this.errorText,
    this.hintText,
    this.controller,
    this.focusNode,
    this.enabled = true,
    this.style,
  });

  /// The options, in order. Not used with a [search].
  final Iterable<T> options;

  /// Finds the options for the typed text, such as on a server. The list shows
  /// "Loading" meanwhile, and a button to try again after an error.
  final RawOptionSearch<T>? search;

  /// The text of an option; its `toString` when null.
  final String Function(T option)? displayStringForOption;

  /// The selected option.
  final T? value;

  /// Called with the option that was selected.
  final ValueChanged<T>? onSelected;

  /// The label.
  final String? labelText;

  /// The help text under the label.
  final String? helperText;

  /// The error text; null when there is no error.
  final String? errorText;

  /// Shown while it is empty.
  final String? hintText;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// Whether it can be used.
  final bool enabled;

  /// Its style, over [CivicThemeData.textFieldStyle].
  final CivicStyle? style;

  String _say(T option) =>
      displayStringForOption?.call(option) ?? option.toString();

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    return RawCombobox<T>(
      options: options,
      search: search,
      displayStringForOption: _say,
      value: value,
      onSelected: onSelected,
      controller: controller,
      focusNode: focusNode,
      semanticLabel: labelText,
      optionsMaxHeight: _listMost,
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      fieldBuilder: (context, field) => CivicListOpen(
        open: field.isOpen,
        child: CivicTextField(
          controller: field.controller,
          focusNode: field.focusNode,
          labelText: labelText,
          helperText: helperText,
          errorText: errorText,
          hintText: hintText,
          enabled: enabled,
          textInputAction: TextInputAction.done,
          // The return key takes the lit answer and the field keeps the
          // focus: taken in onEditingComplete, with no onSubmitted, so
          // Flutter never restarts the field's text input (in a browser the
          // restarted input would take no more typing).
          onEditingComplete: field.submit,
          // It ends in the select's chevron, as far in: a box that opens a
          // list, as a select is. A press on it reaches the box.
          suffixIcon: IgnorePointer(
            child: ExcludeSemantics(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: CivicSpacing.s8,
                  ),
                  // Up while the list is open, as the select's.
                  child: CivicGlyph(
                    field.isOpen ? RawGlyph.collapse : RawGlyph.dropdown,
                    size:
                        RawStyleOf([
                          style,
                          t.textFieldStyle,
                        ], const {}).iconSize ??
                        24,
                    color: enabled ? t.textPrimary : t.textDisabled,
                  ),
                ),
              ),
            ),
          ),
          style: style,
        ),
      ),
      motion: civicOptionsMotion,
      surfaceBuilder: (context, list) => Padding(
        // On both sides: the list may open upwards.
        padding: const EdgeInsets.symmetric(vertical: CivicSpacing.s8),
        child: civicOptionsFade(
          context,
          CivicOptionSurface(field: [style, t.textFieldStyle], child: list),
        ),
      ),
      emptyBuilder: (context) =>
          _Note(RawWidgetsLocalizations.of(context).noResultsLabel),
      // The words say it is looking: nothing spins.
      loadingBuilder: (context) =>
          _Note(RawWidgetsLocalizations.of(context).loadingLabel),
      errorBuilder: (context, failure) {
        final words = RawWidgetsLocalizations.of(context);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The list's own node says it as it appears.
            ExcludeSemantics(
              child: _Note(words.searchFailedMessage, color: t.danger),
            ),
            RawButton(
              onPressed: failure.retry,
              semanticLabel: words.retryButtonLabel,
              builder: (context, states, _) => CivicListOption(
                label: words.retryButtonLabel,
                chosen: false,
                hovered: states.contains(WidgetState.hovered),
                pressed: states.contains(WidgetState.pressed),
                focused: failure.focused,
              ),
            ),
          ],
        );
      },
      optionBuilder: (context, option, states) => CivicListOption(
        label: _say(option),
        chosen: states.contains(WidgetState.selected),
        hovered: states.contains(WidgetState.hovered),
        pressed: states.contains(WidgetState.pressed),
        focused: states.contains(WidgetState.focused),
      ),
    );
  }

  /// The greatest height of the list, five and a half rows.
  static const double _listMost = CivicMetrics.controlHeight * 5.5;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(ObjectFlagProperty<RawOptionSearch<T>>.has('search', search))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onSelected', onSelected))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

// A line of words in the list where its options would be: no matches, the
// search looking, or its failure.
class _Note extends StatelessWidget {
  const _Note(this.words, {this.color});

  final String words;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    // As wide as the list (the field's width), its words at the start.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: civicListInset(t),
          vertical: CivicSpacing.s12,
        ),
        child: Text(
          words,
          style: context.civicText.body.copyWith(
            color: color ?? t.textSecondary,
          ),
        ),
      ),
    );
  }
}
