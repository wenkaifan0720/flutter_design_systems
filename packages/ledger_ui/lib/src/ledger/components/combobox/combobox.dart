/// A text field that suggests options.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../parts/option_paper.dart';
import '../../theme.dart';
import '../../parts/entry_open.dart';
import '../text-field/text_field.dart';

import '../../parts/end_glyph.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// A text field that suggests options as one types.
///
/// [search] finds them instead of [options], such as on a server. Any text is allowed unless [requireSelection] is
/// true.
///
/// ```dart
/// LedgerCombobox<String>(labelText: 'Payee', options: const ['Blue Fern Café', 'Corner Market'], onSelected: (v) {})
/// ```
class LedgerCombobox<T extends Object> extends StatelessWidget {
  /// A field that suggests from [options].
  const LedgerCombobox({
    this.options = const [],
    this.search,
    this.debounceDuration,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.value,
    this.displayStringForOption,
    this.noteOf,
    this.onSelected,
    this.requireSelection = false,
    this.controller,
    this.focusNode,
    this.enabled = true,
    this.style,
    super.key,
  });

  /// The options, without a [search].
  final Iterable<T> options;

  /// Finds the options for the text; it can take time and fail.
  final RawOptionSearch<T>? search;

  /// How long to wait after the last letter before [search] is called; null doesn't wait.
  final Duration? debounceDuration;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// The chosen option, which has a check mark in the list.
  final T? value;

  /// The text of an option; null takes its `toString`.
  final String Function(T option)? displayStringForOption;

  /// A note at the end of an option; null shows none.
  final String? Function(T option)? noteOf;

  /// Called with the option that is chosen.
  final ValueChanged<T>? onSelected;

  /// Whether the text must be that of an option.
  final bool requireSelection;

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// {@macro ledger.focusNode}
  final FocusNode? focusNode;

  /// Whether it can be used.
  final bool enabled;

  String _words(T option) =>
      displayStringForOption?.call(option) ?? option.toString();

  /// Its style, over [LedgerComponentThemes.select].
  ///
  /// Doesn't use `overlayColor`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      ObjectFlagProperty<Object?>.has(
        'displayStringForOption',
        displayStringForOption,
      ),
    );
    properties.add(ObjectFlagProperty<Object?>.has('noteOf', noteOf));
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(ObjectFlagProperty<RawOptionSearch<T>>.has('search', search))
      ..add(
        DiagnosticsProperty<Duration>(
          'debounceDuration',
          debounceDuration,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onSelected', onSelected))
      ..add(
        FlagProperty(
          'requireSelection',
          value: requireSelection,
          ifTrue: 'requireSelection',
        ),
      )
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
      ..add(FlagProperty('enabled', value: enabled, ifTrue: 'enabled'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    return RawCombobox<T>(
      options: options,
      search: search,
      debounceDuration: debounceDuration,
      // One row is current, the pointer's or the keyboard's: its words
      // underlined, on the double rule once an arrow key has moved it. Only
      // the chosen option stands on the menu's paper, ticked.
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      value: value,
      displayStringForOption: _words,
      onSelected: onSelected,
      requireSelection: requireSelection,
      controller: controller,
      focusNode: focusNode,
      semanticLabel: labelText,
      optionsMaxHeight: _paper,
      // The entry says whether its list stands open. Its sign (the two
      // chevrons, up and down) stands the same either way.
      fieldBuilder: (context, field) => LedgerEntryOpen(
        open: field.isOpen,
        child: LedgerTextField(
          style: ledgerLayered(style, t.components.select),
          controller: field.controller,
          focusNode: field.focusNode,
          labelText: labelText,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          enabled: enabled,
          // Enter takes the lit option and the field keeps the focus: in
          // onEditingComplete, never onSubmitted, whose submit restarts the text input of a field that
          // keeps the focus (a browser's then takes no typing).
          onEditingComplete: field.submit,
          trailing: ExcludeSemantics(
            child: LedgerEndGlyph(
              LucideIcons.chevronsUpDown,
              role: RawGlyph.dropdown,
              size:
                  LedgerStyleOf([
                    style,
                    t.components.select,
                  ], const {}).iconSize ??
                  _glyph,
              color: enabled ? t.textSecondary : t.textTertiary,
            ),
          ),
        ),
      ),
      optionBuilder: (context, option, states) => LedgerOptionRow(
        label: Text(_words(option)),
        note: switch (noteOf?.call(option)) {
          final words? => Text(words),
          null => null,
        },
        states: states,
      ),
      motion: ledgerListMotion,
      surfaceBuilder: ledgerFieldPaper,
      // "No results" on the same paper at the field's width, as its options
      // stand: a slip as wide as its words read as a different list.
      emptyBuilder: (context) => SizedBox(
        width: double.infinity,
        child: LedgerNoOption(
          Text(RawWidgetsLocalizations.of(context).noResultsLabel),
        ),
      ),
      // Looking, and a failed look, on the same paper at the same width.
      loadingBuilder: (context) => SizedBox(
        width: double.infinity,
        child: LedgerNoOption(
          Text(RawWidgetsLocalizations.of(context).loadingLabel),
        ),
      ),
      errorBuilder: (context, failed) {
        final words = RawWidgetsLocalizations.of(context);
        return SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ExcludeSemantics(
                child: LedgerNoOption(Text(words.searchFailedMessage)),
              ),
              // "Try again" stands as an option: lit as the keys' line
              // while they are on it, underlined under the pointer.
              RawButton(
                onPressed: failed.retry,
                semanticLabel: words.retryButtonLabel,
                builder: (context, states, _) => LedgerOptionRow(
                  label: Text(words.retryButtonLabel),
                  states: {
                    ...states.where((s) => s != WidgetState.focused),
                    if (failed.focused) WidgetState.focused,
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // The paper five lines tall at most; the chevron 18.
  static const double _paper = 5 * 48 + 8;
  static const double _glyph = 18;
}
