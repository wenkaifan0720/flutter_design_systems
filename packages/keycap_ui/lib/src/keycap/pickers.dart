/// Keycap's pickers: [KeycapCombobox] (a field that suggests as it is
/// typed in), [KeycapTagInput] (choices set in the well as small caps),
/// [KeycapChip] (a small key that latches, or carries a remove key),
/// [KeycapDropZone] (a well a file is dropped in) and [KeycapColorPicker].
library;

import 'editing.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'cap.dart';
import 'feedback.dart';
import 'parts/spring_value.dart';
import 'select.dart';
import 'fields.dart' show KeycapField;
import 'text_field.dart';
import 'theme.dart';

// The ui_core types these parts' APIs take, through the look's barrel.
export 'package:ui_core/ui_core.dart' show RawColorController;
export 'package:ui_core/ui_core.dart' show RawOptionSearch;

/// A field's well, as [KeycapTextField] draws it, for [states].
Widget _fieldWell(
  KeycapThemeData theme,
  Set<WidgetState> states,
  KeycapStyle? style, {
  required bool hasErrorWidget,
  required Widget child,
  EdgeInsetsGeometry padding = EdgeInsets.zero,
}) {
  final c = theme.colors;
  final layered = RawStyleOf([style, theme.textFieldStyle], states);
  final focused = states.contains(WidgetState.focused);
  final wrong = states.contains(WidgetState.error);
  final off = states.contains(WidgetState.disabled);
  return KeycapWell(
    outlineStyle: hasErrorWidget
        ? layered.at({...states, WidgetState.error})
        : layered,
    radius: BorderRadius.circular(theme.radius(RawCorner.small)),
    style: keycapWellStyle(layered),
    backgroundColor:
        layered.backgroundColor ??
        (off ? Color.lerp(c.well, c.background, 0.6) : null),
    borderColor: focused
        ? (wrong ? c.dangerText : c.focus)
        : wrong
        ? c.dangerText.withValues(alpha: 0.55)
        : null,
    borderWidth: focused ? KeycapMetrics.focusWidth : 1,
    clip: false,
    padding: padding,
    child: child,
  );
}

/// An entry with no well of its own, for a part that draws one round it.
class _BareField extends StatelessWidget {
  const _BareField({
    required this.controller,
    required this.focusNode,
    required this.minHeight,
    required this.enabled,
    required this.onEditingComplete,
    this.hint,
    this.semanticLabel,
    this.ownNode = true,
    this.textStyle,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final double minHeight;
  final bool enabled;
  final VoidCallback onEditingComplete;
  final Widget? hint;
  final String? semanticLabel;

  /// Whether the entry is a node of its own; false where ui_core gives it
  /// one (a tag input's entry, which carries the field's text).
  final bool ownNode;

  // The field's words over the body style ([RawStyle.textStyle]).
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final words = theme.textTheme.body
        .merge(textStyle)
        .copyWith(color: enabled ? c.text : c.textDisabled);
    return Semantics(
      container: ownNode,
      label: semanticLabel,
      child: RawTextEntryBox(
        minHeight: minHeight,
        controller: controller,
        hint: hint == null
            ? null
            : keycapText(
                hint!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: words.copyWith(color: c.textMuted),
              ),
        child: RawTextField(
          controller: controller,
          focusNode: focusNode,
          // What Material's field laid under the look's words, the words winning.
          style: _materialBody.merge(words),
          cursorColor: c.accent.top,
          cursorWidth: 2,
          enabled: enabled,
          onEditingComplete: onEditingComplete,
          keyboardAppearance: c.brightness,
          contextMenuBuilder: KeycapTextContextMenu.editable,
          selectionControls: KeycapTextSelectionControls.of(
            defaultTargetPlatform,
          ),
          magnifierConfiguration: KeycapTextMagnifier.configuration,
        ),
      ),
    );
  }
}

/// The panel an open list of suggestions stands on.
Widget _panel(BuildContext context, Widget list) =>
    KeycapMenuPanel(scroll: false, child: list);

/// A suggestion's row.
Widget _row(
  BuildContext context,
  String label,
  Set<WidgetState> states, {
  required bool chosen,
}) {
  final theme = KeycapTheme.of(context);
  final enabled = !states.contains(WidgetState.disabled);
  return KeycapMenuRow(
    label: Text(label),
    height: theme.controlHeight - KeycapSpacing.tight,
    // On the well's words: the well's inset, less the panel's own.
    inset:
        KeycapSpacing.medium +
        theme.density.paddingDelta / 2 -
        KeycapSpacing.tight,
    chosen: chosen,
    enabled: enabled,
    highlighted:
        enabled &&
        (states.contains(WidgetState.focused) ||
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed)),
  );
}

/// Says, in the list's panel, that nothing fits the text typed.
Widget _nothing(BuildContext context, Widget words) {
  final theme = KeycapTheme.of(context);
  return SizedBox(
    height: theme.controlHeight - KeycapSpacing.tight,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: KeycapSpacing.medium),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: keycapText(
          words,
          style: theme.textTheme.body.copyWith(color: theme.colors.textMuted),
        ),
      ),
    ),
  );
}

/// Says, in the list's panel, that a search is looking.
Widget _looking(BuildContext context) {
  final theme = KeycapTheme.of(context);
  return SizedBox(
    height: theme.controlHeight - KeycapSpacing.tight,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: KeycapSpacing.medium),
      child: Row(
        children: [
          const ExcludeSemantics(child: KeycapSpinner(size: 16)),
          const SizedBox(width: KeycapSpacing.small),
          Text(
            RawWidgetsLocalizations.of(context).loadingLabel,
            style: theme.textTheme.body.copyWith(color: theme.colors.textMuted),
          ),
        ],
      ),
    ),
  );
}

/// Says, in the list's panel, that a search failed, over a row to try
/// again, lit while the keys are on it.
Widget _failed(BuildContext context, RawSearchError error) {
  final theme = KeycapTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      // ui_core's node already says the failure.
      ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            KeycapSpacing.medium,
            KeycapSpacing.small,
            KeycapSpacing.medium,
            KeycapSpacing.tight,
          ),
          child: Text(
            words.searchFailedMessage,
            style: theme.textTheme.secondary.copyWith(
              color: theme.colors.dangerText,
            ),
          ),
        ),
      ),
      // The keys reach it from the field (Down), never by Tab.
      ExcludeFocus(
        child: RawButton(
          onPressed: error.retry,
          semanticLabel: words.retryButtonLabel,
          excludeSemantics: true,
          builder: (context, states, _) => KeycapMenuRow(
            label: Text(words.retryButtonLabel),
            height: theme.controlHeight - KeycapSpacing.tight,
            leading: keycapGlyph(context, KeycapGlyph.retry),
            highlighted:
                error.focused ||
                states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed),
          ),
        ),
      ),
    ],
  );
}

/// A field that suggests as it is typed in: the [options] that fit the
/// text (or what [search] finds) open in a panel under it, the highlighted row a
/// plate inset in the panel, the chosen one ticked. The arrows move the highlighted
/// row; Enter takes it. It ends in a [KeycapSelect]'s chevron, the sign of
/// a field that opens a list. Built on ui_core's `RawCombobox`.
///
/// ```dart
/// KeycapCombobox<String>(labelText: 'Folder', options: const ['Ideas', 'Work', 'Home'], onSelected: move)
/// ```
class KeycapCombobox<T extends Object> extends StatefulWidget {
  /// A combobox over [options] or [search].
  const KeycapCombobox({
    super.key,
    this.options = const [],
    this.search,
    this.debounceDuration,
    this.onSelected,
    this.value,
    this.displayStringForOption,
    this.labelText,
    this.label,
    this.helper,
    this.error,
    this.hintText,
    this.hint,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.empty,
    this.requireSelection = false,
    this.enabled = true,
    this.controller,
    this.focusNode,
    this.style,
  });

  /// What can be chosen.
  final List<T> options;

  /// Looks the text up instead of filtering [options].
  final RawOptionSearch<T>? search;

  /// How long the typing rests before [search] runs; null runs it at once.
  final Duration? debounceDuration;

  /// Called with the option taken.
  final ValueChanged<T>? onSelected;

  /// The option chosen, ticked in the list.
  final T? value;

  /// An option's text; `toString` otherwise.
  final String Function(T option)? displayStringForOption;

  /// The text over the well.
  final String? labelText;

  /// The label as a widget, in place of [labelText]'s text.
  final Widget? label;

  /// Help as a widget, in place of [helperText]'s.
  final Widget? helper;

  /// What is wrong as a widget, in place of [errorText]'s.
  final Widget? error;

  /// What the well says while empty.
  final String? hintText;

  /// The hint as a widget, in place of [hintText]'s text.
  final Widget? hint;

  /// Help under the well.
  final String? helperText;

  /// What is wrong, under the well.
  final String? errorText;

  /// The field's name for a screen reader, when [labelText] is not shown.
  final String? semanticLabel;

  /// What the list says when nothing fits; Keycap's "No results" when
  /// null.
  final Widget? empty;

  /// Whether leaving the field puts back the chosen option's text.
  final bool requireSelection;

  /// Whether the field takes text.
  final bool enabled;

  /// The text's controller; one you give is yours to dispose.
  final TextEditingController? controller;

  /// The field's focus node.
  final FocusNode? focusNode;

  /// Overrides for the well, over [KeycapThemeData.textFieldStyle].
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final KeycapStyle? style;

  @override
  State<KeycapCombobox<T>> createState() => _KeycapComboboxState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _KeycapComboboxState<T extends Object> extends State<KeycapCombobox<T>> {
  FocusNode? _own;

  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'KeycapCombobox'));

  @override
  void initState() {
    super.initState();
    _focus.addListener(_changed);
  }

  @override
  void didUpdateWidget(KeycapCombobox<T> old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _own)?.removeListener(_changed);
      _focus.addListener(_changed);
    }
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_changed);
    _own?.dispose();
    super.dispose();
  }

  String _words(T option) =>
      widget.displayStringForOption?.call(option) ?? option.toString();

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final pad = KeycapSpacing.medium + theme.density.paddingDelta / 2;
    final sized = RawStyleOf([widget.style, theme.textFieldStyle], const {});
    final tall = keycapControlSize(
      sized,
      Size(0, sized.minimumSize?.height ?? theme.controlHeight),
    ).height;
    return KeycapField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      label: widget.label,
      helper: widget.helper,
      error: widget.error,
      enabled: widget.enabled,
      focusNode: _focus,
      child: RawCombobox<T>(
        options: widget.options,
        search: widget.search,
        debounceDuration: widget.debounceDuration,
        loadingBuilder: _looking,
        errorBuilder: _failed,
        value: widget.value,
        onSelected: widget.onSelected,
        displayStringForOption: _words,
        requireSelection: widget.requireSelection,
        highlightFollowsPointer: true,
        controller: widget.controller,
        focusNode: _focus,
        semanticLabel:
            widget.semanticLabel ??
            widget.labelText ??
            keycapTextOf(widget.label),
        surfaceBuilder: _panel,
        emptyBuilder: (context) => _nothing(
          context,
          widget.empty ??
              Text(RawWidgetsLocalizations.of(context).noResultsLabel),
        ),
        optionBuilder: (context, option, states) => _row(
          context,
          _words(option),
          states,
          chosen: option == widget.value,
        ),
        fieldBuilder: (context, field) => MouseRegion(
          cursor: widget.enabled
              ? SystemMouseCursors.text
              : SystemMouseCursors.basic,
          child: keycapSized(
            sized,
            _fieldWell(
              theme,
              {
                if (!widget.enabled) WidgetState.disabled,
                if (field.focusNode.hasFocus) WidgetState.focused,
                // Its own error, or the error of a field round it.
                if (widget.errorText != null ||
                    RawInputDecorator.isErrorOf(context))
                  WidgetState.error,
              },
              widget.style,
              hasErrorWidget: widget.error != null,
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding:
                          sized.padding(Directionality.of(context)) ??
                          EdgeInsetsDirectional.only(start: pad),
                      child: RawCapCenter(
                        // Whether the options show under it.
                        child: Semantics(
                          expanded: field.isOpen,
                          child: _BareField(
                            controller: field.controller,
                            focusNode: field.focusNode,
                            minHeight: tall,
                            textStyle: sized.textStyle,
                            hint:
                                widget.hint ??
                                (widget.hintText == null
                                    ? null
                                    : Text(widget.hintText!)),
                            semanticLabel:
                                widget.semanticLabel ??
                                widget.labelText ??
                                keycapTextOf(widget.label),
                            enabled: widget.enabled,
                            onEditingComplete: field.submit,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // The select's sign: a field that opens a list ends in it,
                  // turned up while the list shows.
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: pad),
                    child: KeycapSpringValue(
                      value: field.isOpen ? 0.5 : 0,
                      spring: KeycapTheme.of(context).motion.panel,
                      builder: (context, turns, chevron) => Transform.rotate(
                        angle: turns * 2 * math.pi,
                        child: chevron,
                      ),
                      child: keycapGlyph(
                        context,
                        RawGlyph.dropdown,
                        size: 18,
                        color: widget.enabled ? c.textMuted : c.textDisabled,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Choices set in a well as small caps, each with its own remove key, the
/// text typed after them. Suggestions open in a panel under it; Enter (or
/// a comma) takes the highlighted one, or makes one from the text when [onCreate]
/// does, and the field keeps the focus for the next. Backspace in an empty
/// field removes the last. Built on ui_core's `RawTagInput`.
///
/// ```dart
/// KeycapTagInput<String>(labelText: 'Tags', values: tags, options: const ['draft', 'work', 'recipe'], onChanged: setTags)
/// ```
class KeycapTagInput<T extends Object> extends StatefulWidget {
  /// A tag input holding [values].
  const KeycapTagInput({
    super.key,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.search,
    this.debounceDuration,
    this.onCreate,
    this.displayStringForOption,
    this.labelText,
    this.label,
    this.helper,
    this.error,
    this.hintText,
    this.hint,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.deleteLabel,
    this.maxTags,
    this.enabled = true,
    this.style,
  });

  /// The choices made.
  final List<T> values;

  /// Called with the choices after a change.
  final ValueChanged<List<T>> onChanged;

  /// What can be chosen.
  final List<T> options;

  /// Looks the text up instead of filtering [options].
  final RawOptionSearch<T>? search;

  /// How long the typing rests before [search] runs.
  final Duration? debounceDuration;

  /// Makes a choice of text that match no option; null: options only.
  final T? Function(String text)? onCreate;

  /// An option's text; `toString` otherwise.
  final String Function(T option)? displayStringForOption;

  /// The text over the well.
  final String? labelText;

  /// The label as a widget, in place of [labelText]'s text.
  final Widget? label;

  /// Help as a widget, in place of [helperText]'s.
  final Widget? helper;

  /// What is wrong as a widget, in place of [errorText]'s.
  final Widget? error;

  /// What the well says while empty.
  final String? hintText;

  /// The hint as a widget, in place of [hintText]'s text.
  final Widget? hint;

  /// Help under the well.
  final String? helperText;

  /// What is wrong, under the well.
  final String? errorText;

  /// The field's name for a screen reader, when [labelText] is not shown.
  final String? semanticLabel;

  /// A remove key's name for a screen reader; Keycap's "Delete" when null.
  final String? deleteLabel;

  /// The most choices.
  final int? maxTags;

  /// Whether it takes choices.
  final bool enabled;

  /// Overrides for the well, over [KeycapThemeData.textFieldStyle].
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `depth`
  /// and `shadows`.
  final KeycapStyle? style;

  @override
  State<KeycapTagInput<T>> createState() => _KeycapTagInputState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _KeycapTagInputState<T extends Object> extends State<KeycapTagInput<T>> {
  final FocusNode _focus = FocusNode(debugLabel: 'KeycapTagInput');
  bool _within = false;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  String _words(T option) =>
      widget.displayStringForOption?.call(option) ?? option.toString();

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final remove =
        widget.deleteLabel ??
        RawWidgetsLocalizations.of(context).deleteButtonTooltip;
    final states = <WidgetState>{
      if (!widget.enabled) WidgetState.disabled,
      if (_within) WidgetState.focused,
      // Its own error, or the error of a field round it.
      if (widget.errorText != null || RawInputDecorator.isErrorOf(context))
        WidgetState.error,
    };
    // The well's inset above and below. A run of tags stands at the touch
    // floor, so with the rest of the field's height above and below it a
    // run of tags alone sits as far in from the well's top as from its
    // start; the entry takes the field's height less the inset.
    final sized = RawStyleOf([widget.style, theme.textFieldStyle], const {});
    final tall = keycapControlSize(
      sized,
      Size(0, sized.minimumSize?.height ?? theme.controlHeight),
    ).height;
    final inset = math.max(
      KeycapSpacing.hairline,
      (tall - RawTapTargets.of(context).touch.height) / 2,
    );
    return KeycapField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      label: widget.label,
      helper: widget.helper,
      error: widget.error,
      enabled: widget.enabled,
      focusNode: _focus,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (inside) => setState(() => _within = inside),
        child: RawTagInput<T>(
          values: widget.values,
          onChanged: widget.onChanged,
          options: widget.options,
          search: widget.search,
          debounceDuration: widget.debounceDuration,
          loadingBuilder: _looking,
          errorBuilder: _failed,
          onCreate: widget.onCreate,
          displayStringForOption: _words,
          highlightFollowsPointer: true,
          maxTags: widget.maxTags,
          focusNode: _focus,
          semanticLabel:
              widget.semanticLabel ??
              widget.labelText ??
              keycapTextOf(widget.label),
          deleteLabel: remove,
          surfaceBuilder: _panel,
          optionBuilder: (context, option, states) => _row(
            context,
            _words(option),
            states,
            chosen: widget.values.contains(option),
          ),
          layoutBuilder: (context, tags, field) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: widget.enabled ? _focus.requestFocus : null,
            child: MouseRegion(
              cursor: widget.enabled
                  ? SystemMouseCursors.text
                  : SystemMouseCursors.basic,
              child: keycapSized(
                sized,
                _fieldWell(
                  theme,
                  states,
                  widget.style,
                  hasErrorWidget: widget.error != null,
                  padding:
                      sized.padding(Directionality.of(context)) ??
                      EdgeInsets.symmetric(
                        horizontal: KeycapSpacing.small,
                        vertical: inset,
                      ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: tall - 2 * inset),
                    child: RawChipGroup(
                      spacing: KeycapMetrics.keyGap,
                      runSpacing: KeycapMetrics.keyGap,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ...tags,
                        ConstrainedBox(
                          constraints: const BoxConstraints(
                            minWidth: 96,
                            maxWidth: 240,
                          ),
                          child: IntrinsicWidth(child: field),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          tagBuilder: (context, value, tag) => _TagCap(
            label: _words(value),
            focused: tag.focused,
            enabled: widget.enabled,
            removeLabel: '$remove ${_words(value)}',
            onRemove: widget.enabled ? tag.onDeleted : null,
            depth: sized.depth,
            shadows: sized.shadows,
          ),
          fieldBuilder: (context, field) => Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: KeycapSpacing.tight,
            ),
            // Whether the suggestions show under it.
            child: Semantics(
              expanded: field.isOpen,
              child: _BareField(
                controller: field.controller,
                focusNode: field.focusNode,
                minHeight: tall - 2 * inset,
                textStyle: sized.textStyle,
                hint: widget.values.isNotEmpty
                    ? null
                    : widget.hint ??
                          (widget.hintText == null
                              ? null
                              : Text(widget.hintText!)),
                // Its node is the one ui_core gives the field's label, help
                // and error, beside the tags' own.
                semanticLabel: widget.semanticLabel,
                ownNode: false,
                enabled: widget.enabled,
                onEditingComplete: field.submit,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A choice made, standing in a tag input's well: a small alpha cap with
/// its text and a remove glyph that takes it out.
class _TagCap extends StatelessWidget {
  const _TagCap({
    required this.label,
    required this.focused,
    required this.enabled,
    required this.removeLabel,
    required this.onRemove,
    this.depth,
    this.shadows,
  });

  final String label;
  final bool focused;
  final bool enabled;
  final String removeLabel;
  final VoidCallback? onRemove;
  // The field style's [RawStyle.depth] and [RawStyle.shadows] for its tags.
  final double? depth;
  final List<BoxShadow>? shadows;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final h = KeycapMetrics.grown(context, 32, theme.textTheme.secondary);
    return RawButton(
      onPressed: onRemove,
      semanticLabel: removeLabel,
      excludeSemantics: true,
      builder: (context, states, _) {
        var face = keycapKeyDecoration(theme, KeycapKind.alpha, {
          ...states,
          if (focused) WidgetState.focused,
          if (!enabled) WidgetState.disabled,
        }, radius: theme.radius(RawCorner.extraSmall));
        if (depth case final deep?) face = face.copyWith(depth: deep);
        if (shadows case final cast?) face = face.copyWith(shadows: cast);
        return RawTapTargetPadding(
          child: SizedBox(
            height: h,
            child: AnimatedKeycapCap(
              decoration: face,
              walls: theme.profile.walls(h),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: KeycapSpacing.small + 2,
                  end: KeycapSpacing.small,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: RawCapCenter(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.secondary.copyWith(
                            color: face.legend,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: KeycapSpacing.tight + 2),
                    keycapGlyph(
                      context,
                      RawGlyph.close,
                      size: 14,
                      color: face.legend,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A chip: a small key. With [onSelected] it latches (a filter, a
/// choice): part way down, in the modifier plastic, until pressed again.
/// With [onDeleted] it carries a remove key. A chip with neither is shown
/// only, and is printed rather than moulded (it is not pressed): see
/// [KeycapTag].
///
/// ```dart
/// KeycapChip(const Text('Pinned'), selected: pinnedOnly, onSelected: (on) => setState(() => pinnedOnly = on))
/// ```
class KeycapChip extends StatelessWidget {
  /// A chip reading [label].
  const KeycapChip(
    this.label, {
    super.key,
    this.selected = false,
    this.onSelected,
    this.onDeleted,
    this.deleteLabel,
    this.semanticLabel,
    this.icon,
    this.enabled = true,
    this.style,
  });

  /// Its text.
  final Widget label;

  /// What a screen reader calls it: [label]'s text when it is a [Text].
  final String? semanticLabel;

  /// Whether it is latched.
  final bool selected;

  /// Called with its new state when pressed; null: it does not latch.
  final ValueChanged<bool>? onSelected;

  /// Called by its remove key; no remove key when null.
  final VoidCallback? onDeleted;

  /// The remove key's name for a screen reader.
  final String? deleteLabel;

  /// A glyph before the text.
  final Widget? icon;

  /// Whether it takes presses.
  final bool enabled;

  /// Overrides, over [KeycapThemeData.tagStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`, `depth`, `shadows`
  /// and `motion`.
  final KeycapStyle? style;

  /// A chip's height.
  static const double height = 36;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    Widget cap(Set<WidgetState> states, {required bool latched}) {
      final layered = RawStyleOf([style, theme.tagStyle], states);
      var face = keycapKeyDecoration(
        theme,
        KeycapKind.alpha,
        states,
        latched: latched,
        radius: theme.radius(RawCorner.extraSmall),
      );
      face = layered.on(face, theme.shapeScheme.corners);
      final h = keycapControlSize(
        layered,
        Size(
          0,
          KeycapMetrics.grown(
            context,
            layered.minimumSize?.height ?? height,
            theme.textTheme.secondary,
          ),
        ),
      ).height;
      return keycapSized(
        layered,
        SizedBox(
          height: h,
          child: AnimatedKeycapCap(
            motion: layered.motion,
            decoration: face,
            walls: theme.profile.walls(h),
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  EdgeInsetsDirectional.only(
                    start: KeycapSpacing.medium,
                    end: onDeleted != null
                        ? KeycapSpacing.small
                        : KeycapSpacing.medium,
                  ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (latched || icon != null) ...[
                    IconTheme.merge(
                      data: IconThemeData(
                        size: layered.iconSize ?? 16,
                        color: face.legend,
                      ),
                      child: latched && icon == null
                          ? keycapGlyph(context, RawGlyph.check)
                          : icon!,
                    ),
                    const SizedBox(width: KeycapSpacing.tight + 2),
                  ],
                  Flexible(
                    child: RawCapCenter(
                      child: keycapText(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.secondary
                            .merge(layered.textStyle)
                            .copyWith(
                              color: face.legend,
                              fontWeight: latched
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                      ),
                    ),
                  ),
                  if (onDeleted != null) ...[
                    const SizedBox(width: KeycapSpacing.tight),
                    ExcludeSemantics(
                      child: keycapGlyph(
                        context,
                        RawGlyph.close,
                        size: 14,
                        color: face.legend,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }

    final name = semanticLabel ?? keycapTextOf(label) ?? '';
    if (onSelected == null && onDeleted == null) {
      return Semantics(
        label: name,
        excludeSemantics: true,
        child: cap({if (!enabled) WidgetState.disabled}, latched: selected),
      );
    }
    if (onSelected == null) {
      return RawButton(
        mouseCursor: keycapCursor([style, theme.tagStyle]),
        onPressed: enabled ? onDeleted : null,
        semanticLabel: '${deleteLabel ?? words.deleteButtonTooltip} $name',
        excludeSemantics: true,
        builder: (context, states, _) =>
            RawTapTargetPadding(child: cap(states, latched: selected)),
      );
    }
    final chip = RawButton(
      mouseCursor: keycapCursor([style, theme.tagStyle]),
      onPressed: enabled ? () => onSelected!(!selected) : null,
      semanticLabel: name,
      // A button, selected while latched, as a selectable chip is.
      semanticSelected: selected,
      selected: selected,
      excludeSemantics: true,
      builder: (context, states, _) =>
          RawTapTargetPadding(child: cap(states, latched: selected)),
    );
    if (onDeleted == null) return chip;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        chip,
        const SizedBox(width: KeycapMetrics.keyGap),
        KeycapIconButton(
          icon: keycapGlyph(context, RawGlyph.close),
          semanticLabel: '${deleteLabel ?? words.deleteButtonTooltip} $name',
          onPressed: enabled ? onDeleted : null,
          style: const KeycapStyle(
            minimumSize: WidgetStatePropertyAll(Size.square(height)),
            iconSize: WidgetStatePropertyAll(14),
          ),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'));
  }
}

/// A well a file is dropped in: cut deeper than a field, a glyph and the
/// text saying what goes in it, and a key to choose one instead. While a
/// file is dragged over it ([active]) its border lights in the focus band.
/// It draws the well; the app picks or receives the file (a picker on
/// [onPressed], a drop target round it).
///
/// ```dart
/// KeycapDropZone(label: const Text('Drop an image to attach it'), buttonLabel: const Text('Choose an image'), onPressed: pickImage)
/// ```
class KeycapDropZone extends StatelessWidget {
  /// A drop zone.
  const KeycapDropZone({
    super.key,
    required this.label,
    required this.onPressed,
    this.buttonLabel,
    this.hint,
    this.icon,
    this.active = false,
    this.style,
    this.errorText,
  });

  /// What is wrong, under the zone in the danger ink as a field writes it: the zone's well takes the danger edge and
  /// a screen reader hears it as invalid, the words as its hint. Inside a [KeycapField], leave it null and give the
  /// field the error.
  final String? errorText;

  /// Overrides, over [KeycapThemeData.dropZoneStyle], per state (a file
  /// held over it is hovered): [RawStyle.backgroundColor] the well's background,
  /// [RawStyle.sideColor] its border, [RawStyle.foregroundColor] the glyph's colour,
  /// [RawStyle.textStyle] the text, [RawStyle.padding] the space inside.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle` and `iconSize`.
  final KeycapStyle? style;

  /// What goes in it.
  final Widget label;

  /// Opens a file picker; null turns it off.
  final VoidCallback? onPressed;

  /// The key's text: what it chooses (Choose a file, Add a photo). Null
  /// says Choose a file, in English: give the text in the app's language.
  final Widget? buttonLabel;

  /// Smaller text under [label] (the kinds and size it takes).
  final Widget? hint;

  /// The glyph; an upload arrow when null.
  final Widget? icon;

  /// Whether a file is being dragged over it.
  final bool active;

  @override
  Widget build(BuildContext context) {
    final errorText = this.errorText;
    if (errorText == null) return _zone(context);
    // The field writes the message under the zone and says it as the zone's hint; the zone is heard as invalid. Its
    // button is a helper and stays as it is.
    return KeycapField(
      errorText: errorText,
      enabled: onPressed != null,
      mergeSemantics: false,
      child: Builder(builder: _zone),
    );
  }

  // The zone's well, watching the focus inside it (its button's): in error its edge takes the full danger ink while
  // the focus is in it, as a field's does.
  Widget _zone(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    child: Builder(builder: _well),
  );

  Widget _well(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final enabled = onPressed != null;
    // Its own error, or the error of a field round it.
    final wrong = enabled && RawInputDecorator.isErrorOf(context);
    final layered = RawStyleOf(
      [style, theme.dropZoneStyle],
      {
        if (active) WidgetState.hovered,
        if (!enabled) WidgetState.disabled,
        if (wrong) WidgetState.error,
      },
    );
    // In error the zone is heard as invalid; its button is a helper and is not.
    return Semantics(
      validationResult: wrong
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      child: keycapSized(
        layered,
        KeycapWell(
          outlineStyle: layered,
          backgroundColor:
              layered.backgroundColor ?? (active ? c.wellPressed : null),
          // In error the well takes the danger edge, as a field's does; a file held over it still shows the focus.
          borderColor:
              layered.sideColor ??
              (active
                  ? c.focus
                  : wrong
                  ? (Focus.of(context).hasFocus
                        ? c.dangerText
                        : c.dangerText.withValues(alpha: 0.55))
                  : null),
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.symmetric(
                horizontal: KeycapSpacing.large,
                vertical: KeycapSpacing.large,
              ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: IconTheme.merge(
                  data: IconThemeData(
                    size: layered.iconSize ?? 28,
                    color:
                        layered.foregroundColor ??
                        (enabled ? c.textMuted : c.textDisabled),
                  ),
                  child: icon ?? keycapGlyph(context, RawGlyph.upload),
                ),
              ),
              const SizedBox(height: KeycapSpacing.medium),
              keycapText(
                label,
                textAlign: TextAlign.center,
                style: theme.textTheme.body
                    .merge(layered.textStyle)
                    .copyWith(
                      color: enabled ? c.text : c.textDisabled,
                      fontWeight:
                          layered.textStyle?.fontWeight ?? FontWeight.w500,
                    ),
              ),
              if (hint != null)
                Padding(
                  padding: const EdgeInsets.only(top: KeycapSpacing.tight),
                  child: keycapText(
                    hint!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.secondary,
                  ),
                ),
              const SizedBox(height: KeycapSpacing.regular),
              KeycapButton(
                onPressed: onPressed,
                child: buttonLabel ?? const Text('Choose a file'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(FlagProperty('active', value: active, ifTrue: 'active'))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

/// A colour picked by hand: a square of saturation and brightness in a
/// well, a slot for the hue (and the alpha) under it, each with a small cap
/// riding it. The arrows move each. Built on ui_core's `RawColorPicker`.
///
/// ```dart
/// KeycapColorPicker(controller: RawColorController(const Color(0xFF2F59CF)))
/// ```
class KeycapColorPicker extends StatelessWidget {
  /// A colour picker over [controller].
  const KeycapColorPicker({
    super.key,
    required this.controller,
    this.showAlpha = false,
    this.areaHeight = 160,
    this.style,
  });

  /// Overrides for the channels' thumbs, over
  /// [KeycapThemeData.colorPickerStyle], per state, as a key's: fill (its
  /// top), foreground (its mark), edge, side, shape.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `depth`, `shadows` and `motion`.
  final KeycapStyle? style;

  /// The colour.
  final RawColorController controller;

  /// Whether it has an alpha slot.
  final bool showAlpha;

  /// The square's height.
  final double areaHeight;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    const inset = KeycapSpacing.tight;
    final sized = RawStyleOf([style, theme.colorPickerStyle], const {});
    final pad =
        sized.padding(Directionality.of(context)) ??
        const EdgeInsets.all(inset);
    return RawColorPicker(
      controller: controller,
      showAlpha: showAlpha,
      areaHeight: areaHeight,
      layoutBuilder: (context, parts) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, part) in parts.indexed) ...[
            if (i > 0) const SizedBox(height: KeycapSpacing.medium),
            part,
          ],
        ],
      ),
      areaBuilder: (context, area) => KeycapWell(
        borderColor: area.states.contains(WidgetState.focused) ? c.focus : null,
        padding: pad,
        // The hues sit concentric in the well: its radius less the inset.
        child: ClipRRect(
          borderRadius: BorderRadius.circular(
            math.max(0, theme.radius(RawCorner.medium) - pad.top),
          ),
          child: CustomPaint(
            painter: _AreaPainter(area.color.hue),
            child: const SizedBox.expand(),
          ),
        ),
      ),
      areaThumbBuilder: (context, area) => Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: area.color.toColor(),
          border: Border.all(color: const Color(0xFFFFFFFF), width: 2),
          boxShadow: [
            BoxShadow(
              color: c.shadow.withValues(alpha: 0.45),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
      ),
      trackBuilder: (context, channel, color) => SizedBox(
        height: 16,
        child: KeycapWell(
          radius: BorderRadius.circular(8),
          padding: const EdgeInsets.all(KeycapSpacing.hairline),
          child: CustomPaint(
            painter: _ChannelPainter(channel, color, rtl: rtl),
            child: const SizedBox.expand(),
          ),
        ),
      ),
      thumbBuilder: (context, states) {
        final face = RawStyleOf([style, theme.colorPickerStyle], states).on(
          keycapKeyDecoration(theme, KeycapKind.alpha, states, radius: 5),
          theme.shapeScheme.corners,
          RawCorner.extraSmall,
        );
        final thumb = keycapControlSize(
          RawStyleOf([style, theme.colorPickerStyle], states),
          const Size(20, 30),
        );
        return SizedBox.fromSize(
          size: thumb,
          child: AnimatedKeycapCap(
            motion: RawStyleOf([style, theme.colorPickerStyle], states).motion,
            decoration: face,
            walls: theme.profile.walls(thumb.height),
            child: Center(
              child: SizedBox(
                width: 2,
                height: 10,
                child: ColoredBox(color: face.legend),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('showAlpha', value: showAlpha, ifTrue: 'alpha'),
    );
  }
}

class _AreaPainter extends CustomPainter {
  _AreaPainter(this.hue);

  final double hue;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            colors: [
              const Color(0xFFFFFFFF),
              HSVColor.fromAHSV(1, hue, 1, 1).toColor(),
            ],
          ).createShader(rect),
      )
      ..drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x00000000), Color(0xFF000000)],
          ).createShader(rect),
      );
  }

  @override
  bool shouldRepaint(_AreaPainter old) => old.hue != hue;
}

class _ChannelPainter extends CustomPainter {
  _ChannelPainter(this.channel, this.color, {required this.rtl});

  final RawColorChannel channel;
  final HSVColor color;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final colours = switch (channel) {
      RawColorChannel.hue => [
        for (var h = 0; h <= 360; h += 60)
          HSVColor.fromAHSV(1, h.toDouble(), 1, 1).toColor(),
      ],
      RawColorChannel.saturation => [
        color.withSaturation(0).toColor(),
        color.withSaturation(1).toColor(),
      ],
      RawColorChannel.brightness => [
        color.withValue(0).toColor(),
        color.withValue(1).toColor(),
      ],
      RawColorChannel.alpha => [
        color.withAlpha(0).toColor(),
        color.withAlpha(1).toColor(),
      ],
    };
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(size.height / 2)),
      Paint()
        ..shader = LinearGradient(
          colors: rtl ? colours.reversed.toList() : colours,
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_ChannelPainter old) =>
      old.channel != channel || old.color != color || old.rtl != rtl;
}

// What Material's text field laid under a style it was given (its theme's
// body text): every value the given style sets wins over it.
const TextStyle _materialBody = TextStyle(
  inherit: false,
  fontSize: 16,
  fontWeight: FontWeight.w400,
  letterSpacing: .5,
  height: 1.5,
  textBaseline: TextBaseline.alphabetic,
  leadingDistribution: TextLeadingDistribution.even,
  decoration: TextDecoration.none,
);
