/// Keycap's combobox, tag input, chip, area for files and colour picker.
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
import 'localizations.dart';
import 'parts/backlight.dart';
import 'parts/search_lines.dart';
import 'select.dart';
import 'fields.dart' show KeycapField;
import 'text_field.dart';
import 'theme.dart';

// The ui_core types these parts' APIs take, through the look's barrel.
export 'package:ui_core/ui_core.dart' show RawColorController;
export 'package:ui_core/ui_core.dart' show RawOptionSearch;

/// The recessed surface of a field in its [states], as in a [KeycapTextField].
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
    borderColor: focused ? keycapFocusLight(c) : null,
    clip: false,
    padding: padding,
    child: child,
  );
}

/// A text input without a surface, for a component that has one round it.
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

  /// Whether it is an item of its own for a screen reader.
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

/// The panel with the options of a field.
Widget _panel(BuildContext context, Widget list) => Padding(
  padding: const EdgeInsets.symmetric(vertical: KeycapSpacing.tight + 2),
  child: KeycapMenuReveal(
    animation: RawCombobox.animationOf(context),
    below: RawCombobox.sideOf(context) != RawPopoverSide.above,
    child: KeycapMenuPanel(scroll: false, child: list),
  ),
);

// As the list of a KeycapSelect.
RawMotion _listMotion(BuildContext context) {
  final spring = KeycapTheme.of(context).motion.panelSpring;
  return RawMotion.spring(
    dampingRatio: spring.dampingRatio,
    stiffness: spring.stiffness,
  );
}

/// The row of an option.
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
    inset: keycapListInset(theme),
    chosen: chosen,
    enabled: enabled,
    highlighted:
        enabled &&
        (states.contains(WidgetState.focused) ||
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed)),
  );
}

/// The row that says that nothing matches.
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

/// A text field that suggests options as the user types. The arrow keys move through the list and Enter chooses one.
/// With [requireSelection] it can hold no other text.
///
/// ```dart
/// KeycapCombobox<String>(labelText: 'Folder', options: const ['Ideas', 'Work', 'Home'], onSelected: move)
/// ```
class KeycapCombobox<T extends Object> extends StatefulWidget {
  /// A combobox over [options].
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

  /// The options, in order.
  final List<T> options;

  /// Finds the options for what is typed, in place of [options], such as on a server. The list says while it is
  /// loading, and offers to try again when it fails.
  final RawOptionSearch<T>? search;

  /// How long to wait after typing before [search] is called; null doesn't wait.
  final Duration? debounceDuration;

  /// Called with the option the user chose.
  final ValueChanged<T>? onSelected;

  /// The chosen option.
  final T? value;

  /// The text of an option; null uses its `toString`.
  final String Function(T option)? displayStringForOption;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Shown while it is empty.
  final String? hintText;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The name for a screen reader, if there is no [labelText].
  final String? semanticLabel;

  /// Shown if nothing matches; null says "No results" in the user's language.
  final Widget? empty;

  /// Whether it can only hold an option, and not other text.
  final bool requireSelection;

  /// Whether it can be used.
  final bool enabled;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The style; it overrides [KeycapThemeData.textFieldStyle]. It is for the field.
  ///
  /// Doesn't use `foregroundColor`, `overlayColor`, `depth` and `shadows`.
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
      Size(
        0,
        KeycapMetrics.grown(
          context,
          sized.minimumSize?.height ?? theme.controlHeight,
          theme.textTheme.body,
        ),
      ),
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
        loadingBuilder: keycapSearching,
        errorBuilder: keycapSearchFailed,
        value: widget.value,
        onSelected: widget.onSelected,
        displayStringForOption: _words,
        requireSelection: widget.requireSelection,
        highlightFollowsPointer: true,
        focusedByKeysOnly: true,
        controller: widget.controller,
        focusNode: _focus,
        semanticLabel:
            widget.semanticLabel ??
            widget.labelText ??
            keycapTextOf(widget.label),
        motion: _listMotion(context),
        closeMotion: keycapListCloses(context),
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
              // A press on the sign, or beside the words, is the field's.
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: widget.enabled ? field.focusNode.requestFocus : null,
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
                      child: KeycapListArrow(
                        open: field.isOpen,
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
      ),
    );
  }
}

/// A field for several values, each a tag with a button to remove it. It suggests [options] as the user types. With
/// [onCreate], Enter or a comma makes a new value from the text. Backspace in the empty field goes to the last tag, and
/// once more removes it.
///
/// ```dart
/// KeycapTagInput<String>(labelText: 'Tags', values: tags, options: const ['draft', 'work', 'recipe'], onChanged: setTags)
/// ```
class KeycapTagInput<T extends Object> extends StatefulWidget {
  /// A field with [values].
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

  /// The values, in order.
  final List<T> values;

  /// Called with the new values.
  final ValueChanged<List<T>> onChanged;

  /// The options to suggest.
  final List<T> options;

  /// Finds the options for the text, in place of a filter over [options].
  final RawOptionSearch<T>? search;

  /// How long the user must stop typing before [search] runs; null runs it at once.
  final Duration? debounceDuration;

  /// Makes a new value from the text; null allows only [options].
  final T? Function(String text)? onCreate;

  /// Returns the text of an option; null uses its `toString`.
  final String Function(T option)? displayStringForOption;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Shown while it is empty.
  final String? hintText;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The name for a screen reader, if there is no [labelText].
  final String? semanticLabel;

  /// The name of the button that removes a value, for a screen reader; null uses a text in the user's language.
  final String? deleteLabel;

  /// How many values it can hold; null sets no limit.
  final int? maxTags;

  /// Whether it can be used.
  final bool enabled;

  /// The style; it overrides [KeycapThemeData.textFieldStyle]. It is for the field.
  ///
  /// Doesn't use `foregroundColor` and `overlayColor`.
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
      Size(
        0,
        KeycapMetrics.grown(
          context,
          sized.minimumSize?.height ?? theme.controlHeight,
          theme.textTheme.body,
        ),
      ),
    ).height;
    final least = keycapControlSize(
      sized,
      Size(0, sized.minimumSize?.height ?? theme.controlHeight),
    ).height;
    final inset = math.max(
      KeycapSpacing.hairline,
      (least - RawTapTargets.of(context).touch.height) / 2,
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
          loadingBuilder: keycapSearching,
          errorBuilder: keycapSearchFailed,
          onCreate: widget.onCreate,
          displayStringForOption: _words,
          highlightFollowsPointer: true,
          focusedByKeysOnly: true,
          maxTags: widget.maxTags,
          focusNode: _focus,
          semanticLabel:
              widget.semanticLabel ??
              widget.labelText ??
              keycapTextOf(widget.label),
          deleteLabel: remove,
          motion: _listMotion(context),
          closeMotion: keycapListCloses(context),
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
                      runAlignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ...tags,
                        ConstrainedBox(
                          // The hint of an empty field has the whole line.
                          constraints: tags.isEmpty
                              ? const BoxConstraints(minWidth: double.infinity)
                              : const BoxConstraints(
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
            // Without tags the text starts where a text field's does.
            padding: EdgeInsets.symmetric(
              horizontal: widget.values.isEmpty
                  ? math.max(
                      0,
                      KeycapSpacing.medium +
                          theme.density.paddingDelta / 2 -
                          KeycapSpacing.small,
                    )
                  : KeycapSpacing.tight,
            ),
            // Whether the suggestions show under it.
            child: Semantics(
              expanded: field.isOpen,
              child: _BareField(
                controller: field.controller,
                focusNode: field.focusNode,
                // Beside tags it is as high as they are: the rows stand
                // equally far apart.
                minHeight: widget.values.isEmpty
                    ? tall - 2 * inset
                    : math.max(
                        _TagCap.heightOf(context),
                        RawTapTargets.of(context).sizeOn().height,
                      ),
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

/// A value in a tag input, with a button to remove it.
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

  static double heightOf(BuildContext context) => KeycapMetrics.grown(
    context,
    32,
    KeycapTheme.of(context).textTheme.secondary,
  );

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final h = heightOf(context);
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
              walls: keycapWalls(theme, h),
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

/// A small button with a short text, such as a filter. With [onSelected] it can be switched on and off, and with
/// [onDeleted] it has a button to remove it. For a label that can't be pressed, use a [KeycapTag].
///
/// ```dart
/// KeycapChip(const Text('Pinned'), selected: pinnedOnly, onSelected: (on) => setState(() => pinnedOnly = on))
/// ```
class KeycapChip extends StatelessWidget {
  /// A chip with [label].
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
    this.focusNode,
    this.style,
  });

  /// The label.
  final Widget label;

  /// The name for a screen reader; null uses the text of [label].
  final String? semanticLabel;

  /// Whether it is selected.
  final bool selected;

  /// Called with the new value when it is pressed; null for a chip that isn't switched on and off.
  final ValueChanged<bool>? onSelected;

  /// Called when its remove button is pressed; null shows none.
  final VoidCallback? onDeleted;

  /// The name of the remove button for a screen reader; null uses a text in the user's language.
  final String? deleteLabel;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The style; it overrides [KeycapThemeData.tagStyle].
  ///
  /// Also uses `iconSize`, `mouseCursor` and `motion`.
  final KeycapStyle? style;

  /// The height.
  static const double height = 36;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    Widget cap(Set<WidgetState> states, {required bool latched}) {
      final layered = RawStyleOf([style, theme.tagStyle], states);
      final strength = keycapStrengthOf(theme, layered);
      var face = keycapKeyDecoration(
        theme,
        KeycapKind.alpha,
        states,
        latched: latched,
        radius: theme.radius(RawCorner.extraSmall),
        strength: strength,
        ground: KeycapGroundScope.of(context),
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
            walls: keycapWalls(theme, h, strength),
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
      focusNode: focusNode,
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
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'));
  }
}

/// An area to drop a file on, with a button to choose one. It only shows the area: your app opens the file picker in
/// [onPressed], puts a drop target round it and sets [active] while a file is over it.
///
/// ```dart
/// KeycapDropZone(label: const Text('Drop an image to attach it'), buttonLabel: const Text('Choose an image'), onPressed: pickImage)
/// ```
class KeycapDropZone extends StatelessWidget {
  /// An area with [label].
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

  /// The error text under it. In a [KeycapField], set the error there.
  final String? errorText;

  /// The style; it overrides [KeycapThemeData.dropZoneStyle]. `backgroundColor` and `sideColor` are for the area, and
  /// `foregroundColor` is for the icon.
  ///
  /// Doesn't use `side`, `overlayColor`, `shape`, `borderRadius`, `corners`, `depth` and `shadows`. Also uses
  /// `iconSize`.
  final KeycapStyle? style;

  /// What the area takes, usually a [Text].
  final Widget label;

  /// Called by the button to choose a file; null disables it.
  final VoidCallback? onPressed;

  /// The label of the button; null says "Choose a file", or the text of your own `KeycapLocalizations`.
  final Widget? buttonLabel;

  /// A text below the [label], such as "PNG or JPG, up to 10 MB".
  final Widget? hint;

  /// The icon above the label; null shows one for an upload.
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
          // A file held over it lights the well from under; in error the
          // well stays a well and the message says what is wrong.
          borderColor: active ? keycapFocusLight(c) : null,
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
                child:
                    buttonLabel ??
                    Text(KeycapLocalizations.of(context).chooseFileLabel),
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

/// A colour picker: an area for brightness and saturation, a slider for the hue and, with [showAlpha], one for the
/// opacity. The arrow keys move the knobs too.
///
/// ```dart
/// KeycapColorPicker(controller: RawColorController(const Color(0xFF2F59CF)))
/// ```
class KeycapColorPicker extends StatelessWidget {
  /// A picker with [controller].
  const KeycapColorPicker({
    super.key,
    required this.controller,
    this.showAlpha = false,
    this.areaHeight = 160,
    this.style,
  });

  /// The style; it overrides [KeycapThemeData.colorPickerStyle]. It is for the knobs.
  ///
  /// Doesn't use `textStyle`. Also uses `motion`.
  final KeycapStyle? style;

  /// Holds the colour. You create it and dispose it.
  final RawColorController controller;

  /// Whether it has a slider for the opacity.
  final bool showAlpha;

  /// The height of the area.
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
        borderColor: area.states.contains(WidgetState.focused)
            ? keycapFocusLight(c)
            : null,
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
        decoration: RawBoxDecoration(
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
          keycapKeyDecoration(
            theme,
            KeycapKind.alpha,
            states,
            radius: keycapSmallCorner(theme, 20),
          ),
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
            walls: keycapWalls(theme, thumb.height),
            seated: false,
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
          ..shader = RawLinearGradient(
            colors: [
              const Color(0xFFFFFFFF),
              HSVColor.fromAHSV(1, hue, 1, 1).toColor(),
            ],
          ).createShader(rect),
      )
      ..drawRect(
        rect,
        Paint()
          ..shader = const RawLinearGradient(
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
        ..shader = RawLinearGradient(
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
