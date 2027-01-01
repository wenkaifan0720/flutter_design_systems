/// Components to choose or add something: [ApplianceCombobox],
/// [ApplianceTagInput], [ApplianceChip], [ApplianceDropZone] and
/// [ApplianceColorPicker].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'finish.dart';
import 'localizations.dart';
import 'material.dart';
import 'select.dart';
import 'shared/bare_field.dart';
import 'shared/control_light.dart';
import 'shared/corners.dart';
import 'shared/field_frame.dart';
import 'shared/field_rows.dart';
import 'shared/glyphs.dart';
import 'shared/option_row.dart';
import 'shared/slot.dart';
import 'shared/search_lines.dart';
import 'text_field.dart' show ApplianceFieldMessage;
import 'theme.dart';

// The ui_core types this part's API takes, through the look's barrel.
export 'package:ui_core/ui_core.dart' show RawColorController;
export 'package:ui_core/ui_core.dart' show RawOptionSearch;

/// The surface of a text field in [states].
ApplianceSurfaceDecoration _wellFace(
  ApplianceThemeData theme,
  Set<WidgetState> states, {
  bool error = false,
}) {
  final c = theme.colors;
  final disabled = states.contains(WidgetState.disabled);
  return ApplianceSurfaceDecoration.well(c, radius: theme.radiusWell).copyWith(
    lift: disabled ? -0.5 : -1,
    focus: states.contains(WidgetState.focused)
        ? c.focus
        : c.focus.withValues(alpha: 0),
  );
}

/// The panel of a list of suggestions.
// As far from its field as a select's, over it and under it.
Widget _plate(BuildContext context, Widget list) => Padding(
  padding: const EdgeInsets.symmetric(vertical: ApplianceSpacing.tight + 2),
  child: ApplianceMenuReveal(
    animation: RawCombobox.animationOf(context),
    below: RawCombobox.sideOf(context) != RawPopoverSide.above,
    child: ApplianceMenuPlate(
      scroll: false,
      child: ApplianceFieldRows(child: list),
    ),
  ),
);

// As a select's list.
RawMotion _listMotion(BuildContext context) =>
    ApplianceTheme.of(context).motion.lid;

// An option of a list that opens under a field, as a select's.
Widget _option(
  BuildContext context,
  String words,
  Set<WidgetState> states, {
  required bool chosen,
}) => ApplianceOptionRow(
  label: Text(words),
  height: applianceOptionHeight(
    applianceGrownHeight(context, ApplianceTheme.of(context).controlHeight),
  ),
  chosen: chosen,
  lit:
      !states.contains(WidgetState.disabled) &&
      (states.contains(WidgetState.hovered) ||
          states.contains(WidgetState.focused) ||
          states.contains(WidgetState.pressed)),
  states: states,
);

/// A text field with a list of suggestions, which gets shorter while the user
/// types. The arrow keys move in the list, and Enter chooses.
///
/// Give the [options], or a [search] that finds them, also on a server: while
/// it runs the list says so, and when it fails there is a row to try again.
/// With [requireSelection] the text goes back to the chosen option when the
/// user leaves the field.
///
/// ```dart
/// ApplianceCombobox<String>(labelText: 'Town', options: const ['Leith', 'Portobello'], onSelected: (town) {})
/// ```
class ApplianceCombobox<T extends Object> extends StatefulWidget {
  /// A field with suggestions from [options] or [search].
  const ApplianceCombobox({
    super.key,
    this.options = const [],
    this.search,
    this.debounceDuration,
    this.value,
    this.onSelected,
    this.displayStringForOption,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.semanticLabel,
    this.emptyLabel,
    this.requireSelection = false,
    this.enabled = true,
    this.controller,
    this.focusNode,
    this.style,
  });

  /// The options.
  final List<T> options;

  /// Finds the options for the text, in place of a filter over [options].
  final RawOptionSearch<T>? search;

  /// How long the user must stop typing before [search] runs; null runs it at
  /// once.
  final Duration? debounceDuration;

  /// The chosen option, which has its light on in the list.
  final T? value;

  /// Called with the option the user chose.
  final ValueChanged<T>? onSelected;

  /// The text of an option; null uses its `toString`.
  final String Function(T option)? displayStringForOption;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText]; with one the field has an error. A
  /// screen reader still reads [errorText].
  final Widget? error;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// The text of the list when nothing fits; null says "No results" in the
  /// user's language.
  final String? emptyLabel;

  /// Whether the text goes back to that of the chosen option when the user
  /// leaves the field.
  final bool requireSelection;

  /// Whether it can be used.
  final bool enabled;

  /// The controller for the text; null creates one. You dispose the one you
  /// give.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Its style, over [ApplianceThemeData.textFieldStyle].
  final ApplianceStyle? style;

  @override
  State<ApplianceCombobox<T>> createState() => _ApplianceComboboxState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _ApplianceComboboxState<T extends Object>
    extends State<ApplianceCombobox<T>> {
  FocusNode? _own;

  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'ApplianceCombobox'));

  @override
  void initState() {
    super.initState();
    _focus.addListener(_changed);
  }

  @override
  void didUpdateWidget(ApplianceCombobox<T> old) {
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
    final theme = ApplianceTheme.of(context);
    // Its own error, or that of a field round it.
    final error =
        widget.errorText != null ||
        widget.error != null ||
        RawInputDecorator.isErrorOf(context);
    return applianceFieldFrame(
      labelText: widget.labelText,
      semanticLabel: widget.semanticLabel,
      helperText: widget.helperText,
      errorText: widget.errorText,
      label: widget.label,
      helper: widget.helper,
      error: widget.error,
      enabled: widget.enabled,
      control: RawCombobox<T>(
        options: widget.options,
        search: widget.search,
        debounceDuration: widget.debounceDuration,
        loadingBuilder: applianceSearching,
        errorBuilder: applianceSearchFailed,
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
            applianceTextOf(widget.label),
        motion: _listMotion(context),
        closeMotion: applianceListCloses(ApplianceTheme.of(context).motion),
        surfaceBuilder: _plate,
        emptyBuilder: (context) => applianceNothing(
          context,
          widget.emptyLabel ??
              RawWidgetsLocalizations.of(context).noResultsLabel,
        ),
        optionBuilder: (context, option, states) => _option(
          context,
          _words(option),
          states,
          chosen: option == widget.value,
        ),
        fieldBuilder: (context, field) {
          final states = <WidgetState>{
            if (!widget.enabled) WidgetState.disabled,
            if (field.focusNode.hasFocus) WidgetState.focused,
            if (error) WidgetState.error,
          };
          final layered = RawStyleOf([
            widget.style,
            theme.textFieldStyle,
          ], states);
          return MouseRegion(
            cursor: widget.enabled
                ? SystemMouseCursors.text
                : SystemMouseCursors.basic,
            // The well's ground: a press anywhere in it (its inset before
            // the words included) is the words', as a text field's is.
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: widget.enabled ? field.focusNode.requestFocus : null,
              // A style's sizes hold the well, as a text field's.
              child: layered.constrain(
                AnimatedApplianceSurface(
                  decoration: layered.on(
                    _wellFace(theme, states, error: error),
                    colors: theme.colors,
                  ),
                  child: Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        const EdgeInsetsDirectional.only(
                          start: ApplianceSpacing.medium,
                        ),
                    child: Row(
                      children: [
                        Expanded(
                          child: RawCapCenter(
                            capHeightFactor: theme.capHeightFactor,
                            child: ApplianceBareField(
                              controller: field.controller,
                              focusNode: field.focusNode,
                              minHeight: applianceGrownHeight(
                                context,
                                theme.controlHeight,
                              ),
                              textStyle: layered.textStyle,
                              hint: widget.hintText,
                              hintWidget: widget.hint,
                              semanticLabel:
                                  widget.semanticLabel ??
                                  widget.labelText ??
                                  applianceTextOf(widget.label),
                              expanded: field.isOpen,
                              enabled: widget.enabled,
                              onEditingComplete: field.submit,
                            ),
                          ),
                        ),
                        _ListLegend(field: field, enabled: widget.enabled),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The arrows at the end of a field with suggestions, which open the list.
class _ListLegend extends StatelessWidget {
  const _ListLegend({required this.field, required this.enabled});

  final RawComboboxField field;
  final bool enabled;

  void _open(BuildContext context) {
    if (!field.focusNode.hasFocus) {
      field.focusNode.requestFocus();
      return;
    }
    // A closed list opens without moving its highlight.
    Actions.maybeInvoke<Intent>(context, const AutocompleteNextOptionIntent());
  }

  @override
  Widget build(BuildContext context) {
    final c = ApplianceTheme.of(context).colors;
    return ExcludeSemantics(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => _open(context) : null,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: ApplianceSpacing.small,
            end: ApplianceSpacing.medium,
          ),
          child: applianceGlyph(
            context,
            RawGlyph.dropdown,
            size: 16,
            color: enabled ? c.textMuted : c.textDisabled,
          ),
        ),
      ),
    );
  }
}

/// A text field that holds several options, each as a small button that can be
/// removed. It suggests [options] while the user types.
///
/// Enter or a comma adds the highlighted option, or the text itself when
/// [onCreate] makes an option of it. Backspace in an empty field removes the
/// last one.
///
/// ```dart
/// ApplianceTagInput<String>(labelText: 'Rooms', values: const ['Kitchen'], options: const ['Kitchen', 'Hall', 'Garden'], onChanged: (rooms) {})
/// ```
class ApplianceTagInput<T extends Object> extends StatefulWidget {
  /// A field with [values].
  const ApplianceTagInput({
    super.key,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.search,
    this.debounceDuration,
    this.onCreate,
    this.displayStringForOption,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.semanticLabel,
    this.deleteLabel,
    this.maxTags,
    this.style,
  });

  /// The chosen options, in order.
  final List<T> values;

  /// Called with the options after a change; null disables it.
  final ValueChanged<List<T>>? onChanged;

  /// The options to choose from.
  final List<T> options;

  /// Finds the options for the text, in place of a filter over [options].
  final RawOptionSearch<T>? search;

  /// How long the user must stop typing before [search] runs; null runs it at
  /// once.
  final Duration? debounceDuration;

  /// Makes an option from a text that isn't one of [options]; null allows only
  /// those.
  final T? Function(String text)? onCreate;

  /// The text of an option; null uses its `toString`.
  final String Function(T option)? displayStringForOption;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText]; with one the field has an error. A
  /// screen reader still reads [errorText].
  final Widget? error;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// The name of the button that removes an option, for a screen reader; null
  /// says "Remove" in the user's language.
  final String? deleteLabel;

  /// The largest number of options; null has no limit.
  final int? maxTags;

  /// Its style, over [ApplianceThemeData.textFieldStyle].
  ///
  /// Also uses `tapTargetSize`.
  final ApplianceStyle? style;

  @override
  State<ApplianceTagInput<T>> createState() => _ApplianceTagInputState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _ApplianceTagInputState<T extends Object>
    extends State<ApplianceTagInput<T>> {
  final FocusNode _focus = FocusNode(debugLabel: 'ApplianceTagInput');
  bool _within = false;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  bool get _enabled => widget.onChanged != null;

  void _keep(List<T> values) {}

  String _words(T option) =>
      widget.displayStringForOption?.call(option) ?? option.toString();

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    // Its own error, or that of a field round it.
    final error =
        widget.errorText != null ||
        widget.error != null ||
        RawInputDecorator.isErrorOf(context);
    final states = <WidgetState>{
      if (!_enabled) WidgetState.disabled,
      if (_within) WidgetState.focused,
      if (error) WidgetState.error,
    };
    final layered = RawStyleOf([widget.style, theme.textFieldStyle], states);
    return applianceFieldFrame(
      labelText: widget.labelText,
      semanticLabel: widget.semanticLabel,
      helperText: widget.helperText,
      errorText: widget.errorText,
      label: widget.label,
      helper: widget.helper,
      error: widget.error,
      enabled: _enabled,
      control: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (inside) => setState(() => _within = inside),
        child: RawTagInput<T>(
          values: widget.values,
          onChanged: _enabled ? widget.onChanged! : _keep,
          options: widget.options,
          search: widget.search,
          debounceDuration: widget.debounceDuration,
          loadingBuilder: applianceSearching,
          errorBuilder: applianceSearchFailed,
          onCreate: widget.onCreate,
          displayStringForOption: _words,
          highlightFollowsPointer: true,
          focusedByKeysOnly: true,
          maxTags: widget.maxTags,
          focusNode: _focus,
          semanticLabel:
              widget.semanticLabel ??
              widget.labelText ??
              applianceTextOf(widget.label),
          deleteLabel: widget.deleteLabel,
          motion: _listMotion(context),
          closeMotion: applianceListCloses(ApplianceTheme.of(context).motion),
          surfaceBuilder: _plate,
          optionBuilder: (context, option, states) => _option(
            context,
            _words(option),
            states,
            chosen: widget.values.contains(option),
          ),
          layoutBuilder: (context, tags, field) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            // The tags and the entry say what they are; the box's tap
            // only focuses the entry (as a button it took their names).
            excludeFromSemantics: true,
            onTap: _enabled ? _focus.requestFocus : null,
            child: MouseRegion(
              cursor: _enabled
                  ? SystemMouseCursors.text
                  : SystemMouseCursors.basic,
              child: AnimatedApplianceSurface(
                decoration: layered.on(
                  _wellFace(theme, states, error: error),
                  colors: theme.colors,
                ),
                child: ConstrainedBox(
                  constraints: layered.boxOf(
                    BoxConstraints(
                      minHeight: applianceGrownHeight(
                        context,
                        theme.controlHeight,
                      ),
                    ),
                  ),
                  // A run of tags is the field's row high, never under the
                  // touch floor (the keys drawn smaller in it), so the
                  // well's inset is the rest.
                  child: Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(
                          horizontal: ApplianceSpacing.small,
                          vertical: ApplianceSpacing.nudge,
                        ),
                    child: RawChipGroup(
                      spacing: ApplianceSpacing.small,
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
                          // The inset beside the entry is the well's ground,
                          // outside the entry's node: the node is what a
                          // tap on the words reaches.
                          child: IntrinsicWidth(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: ApplianceSpacing.tight,
                              ),
                              child: field,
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
          tagBuilder: (context, value, tag) => _TagKey(
            look: layered,
            label: _words(value),
            focused: tag.focused,
            enabled: _enabled,
            removeLabel:
                '${widget.deleteLabel ?? RawWidgetsLocalizations.of(context).tagInputDeleteLabel} ${_words(value)}',
            onRemove: _enabled ? tag.onDeleted : null,
          ),
          fieldBuilder: (context, field) => ApplianceBareField(
            controller: field.controller,
            focusNode: field.focusNode,
            minHeight: _tagRow(context, theme),
            textStyle: layered.textStyle,
            hint: widget.values.isEmpty ? widget.hintText : null,
            hintWidget: widget.values.isEmpty ? widget.hint : null,
            semanticLabel:
                widget.semanticLabel ??
                widget.labelText ??
                applianceTextOf(widget.label),
            expanded: field.isOpen,
            enabled: _enabled,
            onEditingComplete: field.submit,
          ),
        ),
      ),
    );
  }
}

/// The height of a row of options in the field, which grows with the text.
double _tagRow(BuildContext context, ApplianceThemeData theme) => math.max(
  applianceGrownHeight(context, theme.controlHeight) -
      2 * ApplianceSpacing.nudge,
  RawTapTargets.of(context).sizeOn().height,
);

/// An option in the field, with a button to remove it.
class _TagKey extends StatelessWidget {
  const _TagKey({
    required this.look,
    required this.label,
    required this.focused,
    required this.enabled,
    required this.removeLabel,
    required this.onRemove,
  });

  // The tag input's style: its words' style and the remove key's target.
  final RawStyleOf look;
  final String label;
  final bool focused;
  final bool enabled;
  final String removeLabel;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final key = ApplianceSurfaceDecoration.key(
      c,
      radius: theme.radiusWell - ApplianceSpacing.small,
    );
    final face = (enabled ? key.copyWith(lift: 0.8) : key.asDisabled(c))
        .copyWith(
          foreground: enabled ? c.text : c.textDisabled,
          focus: focused ? c.focus : c.focus.withValues(alpha: 0),
        );
    // The key is drawn in the run's middle, as far in from the well's top as
    // from its start, and the remove key reaches the run's whole height.
    final row = _tagRow(context, theme);
    const inset = ApplianceSpacing.small - ApplianceSpacing.nudge;
    return SizedBox(
      height: row,
      child: Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [
          Positioned.fill(
            top: inset,
            bottom: inset,
            child: AnimatedApplianceSurface(
              decoration: face,
              child: const SizedBox.expand(),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: ApplianceSpacing.medium,
              end: ApplianceSpacing.tight,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                RawCapCenter(
                  capHeightFactor: theme.capHeightFactor,
                  child: Text(
                    label,
                    style: look.text(
                      theme.textTheme.secondary.copyWith(
                        color: face.foreground,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: ApplianceSpacing.tight),
                RawButton(
                  onPressed: onRemove,
                  semanticLabel: removeLabel,
                  excludeSemantics: true,
                  builder: (context, states, _) => applianceTapTarget(
                    context,
                    look,
                    child: SizedBox.square(
                      dimension: 24,
                      child: applianceGlyph(
                        context,
                        RawGlyph.clear,
                        size: 24,
                        color: states.contains(WidgetState.pressed)
                            ? c.text
                            : enabled
                            ? c.textMuted
                            : c.textDisabled,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A small button, as for a filter. With [selected] or [onSelected] it stays
/// down when selected, with its light on, as Material's `FilterChip`. With
/// [onDeleted] it has a button to remove it. Without any of them it only shows
/// its label.
///
/// ```dart
/// ApplianceChip(const Text('In stock'), selected: true, onSelected: (on) {})
/// ```
class ApplianceChip extends StatelessWidget {
  /// A chip with [label].
  const ApplianceChip(
    this.label, {
    super.key,
    this.selected,
    this.onSelected,
    this.onDeleted,
    this.deleteLabel,
    this.icon,
    this.focusNode,
    this.style,
  });

  /// The label: a [Text] or any widget.
  final Widget label;

  /// Whether it is selected. With null it can't be selected, unless
  /// [onSelected] is given.
  final bool? selected;

  /// Called with the new state when it is pressed. With null it can't be
  /// pressed; one with [selected] is then disabled.
  final ValueChanged<bool>? onSelected;

  /// Called by the button to remove it; null shows no button.
  final VoidCallback? onDeleted;

  /// The name of the button that removes it, for a screen reader; null says
  /// "Remove" in the user's language, with [label].
  final String? deleteLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// An icon before the label.
  final Widget? icon;

  /// Its style, over [ApplianceThemeData.chipStyle].
  ///
  /// Also uses `iconSize` and `tapTargetSize`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    // A chip's face holds its words whole as the text grows.
    final named = applianceTextOf(label);
    final words = TextPainter(
      text: TextSpan(
        text: named ?? '',
        style: RawStyleOf([
          style,
          theme.chipStyle,
        ], const {}).text(theme.textTheme.secondary),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final height = math.max(
      theme.controlHeight - ApplianceSpacing.regular,
      words.height + 2 * ApplianceSpacing.tight,
    );
    words.dispose();
    // A chip given its state keeps its latched key even when it takes no
    // presses.
    final latches = onSelected != null || this.selected != null;
    final selected = this.selected ?? false;
    Widget body(Set<WidgetState> states) {
      final layered = RawStyleOf([style, theme.chipStyle], states);
      // A style's sizes hold the face: its height (its round ends with it),
      // and a width of its own.
      final box = layered.sizeOf(Size(0, height));
      final h = box.height;
      final width = (layered.fixedSize?.width.isFinite ?? false)
          ? box.width
          : null;
      final down =
          (latches && selected) || states.contains(WidgetState.pressed);
      final disabled = states.contains(WidgetState.disabled);
      // Round ends, or as round as the theme's scale lets them be.
      final corner = math.min(
        h / 2,
        theme.shapeScheme.corners.fullMaxRadius ?? double.infinity,
      );
      final base = down
          ? ApplianceSurfaceDecoration.keyDown(c, radius: corner)
          : ApplianceSurfaceDecoration.key(c, radius: corner);
      final face = layered.on(
        (disabled && !down ? base.asDisabled(c) : base).copyWith(
          foreground: disabled ? c.textDisabled : c.text,
          // Focus lights a latching chip's bezel, selected or not: the
          // lamp means selected, and a half-lit lamp would read as half
          // selected.
          focus: applianceLitFocus(c, states, lit: latches && !disabled),
        ),
        colors: c,
      );
      final content = Padding(
        padding:
            layered.padding(Directionality.of(context)) ??
            EdgeInsetsDirectional.only(
              start: ApplianceSpacing.medium,
              end: onDeleted != null
                  ? ApplianceSpacing.tight
                  : ApplianceSpacing.medium,
            ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (latches) ...[
              // Out of use, a selected chip's lamp stays lit in the disabled
              // print, as a radio's does.
              ApplianceControlLamp(
                lit: selected,
                states: states.difference(const {WidgetState.focused}),
                size: ApplianceTheme.of(context).lamp.size - 2,
                color: disabled ? c.textDisabled : null,
              ),
              const SizedBox(width: ApplianceSpacing.small),
            ],
            if (icon != null) ...[
              // The glyph grows with the words beside it.
              IconTheme.merge(
                data: IconThemeData(
                  size: MediaQuery.textScalerOf(context)
                      .scale(layered.iconSize ?? 16),
                  color: face.foreground,
                ),
                child: icon!,
              ),
              const SizedBox(width: ApplianceSpacing.small),
            ],
            Flexible(
              child: applianceSlot(
                label,
                layered.text(
                  theme.textTheme.secondary.copyWith(color: face.foreground),
                ),
                (words, style) => RawCapCenter(
                  capHeightFactor: theme.capHeightFactor,
                  child: Text(
                    words,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: style,
                  ),
                ),
                maxLines: 1,
              ),
            ),
            if (onDeleted != null) ...[
              const SizedBox(width: ApplianceSpacing.tight),
              RawButton(
                onPressed: onDeleted,
                semanticLabel:
                    deleteLabel ??
                    [
                      RawWidgetsLocalizations.of(context).tagInputDeleteLabel,
                      ?named,
                    ].join(' '),
                excludeSemantics: true,
                builder: (context, s, _) => RawTapTargetPadding(
                  child: SizedBox.square(
                    dimension: 24,
                    child: applianceGlyph(
                      context,
                      RawGlyph.clear,
                      size: 24,
                      color: s.contains(WidgetState.pressed)
                          ? c.text
                          : c.textMuted,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
      if (onDeleted == null) {
        return SizedBox(
          width: width,
          height: h,
          child: AnimatedApplianceSurface(decoration: face, child: content),
        );
      }
      // A remove key reaches a finger's height: the chip stands in a row that
      // tall, its face drawn in the middle (as a tag in a tag input's well).
      final row = math.max(theme.controlHeight - 2 * ApplianceSpacing.nudge, h);
      final inset = (row - h) / 2;
      return SizedBox(
        width: width,
        height: row,
        child: Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            Positioned.fill(
              top: inset,
              bottom: inset,
              child: AnimatedApplianceSurface(
                decoration: face,
                child: const SizedBox.expand(),
              ),
            ),
            content,
          ],
        ),
      );
    }

    if (!latches) {
      return Semantics(
        container: true,
        label: named,
        child: ExcludeSemantics(
          excluding: onDeleted == null && named != null,
          child: body(const {}),
        ),
      );
    }
    return RawButton(
      focusNode: focusNode,
      onPressed: onSelected == null ? null : () => onSelected!(!selected),
      selected: selected,
      // A button that is selected, as a Material filter chip reads.
      semanticSelected: selected,
      semanticLabel: named,
      excludeSemantics: named != null,
      builder: (context, states, _) => applianceTapTarget(
        context,
        RawStyleOf([style, theme.chipStyle], states),
        child: body(states),
      ),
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
      ..add(
        FlagProperty(
          'selected',
          value: selected,
          ifTrue: 'selected',
          ifFalse: 'not selected',
        ),
      );
  }
}

/// An area to drop a file on, with a button to choose one. It only shows the
/// area: your app opens the file picker in [onPressed], puts a drop target
/// round it and sets [active] while a file is over it.
///
/// ```dart
/// ApplianceDropZone(label: const Text('Drop a photo of the receipt'), buttonLabel: 'Choose a file', onPressed: () {})
/// ```
class ApplianceDropZone extends StatelessWidget {
  /// An area with [label].
  const ApplianceDropZone({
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

  /// The label, which says what to drop: a [Text] or any widget.
  final Widget label;

  /// Called by the button to choose a file; null disables it.
  final VoidCallback? onPressed;

  /// The label of the button; null uses
  /// [ApplianceLocalizations.chooseFileLabel], "Choose a file".
  final String? buttonLabel;

  /// A text below the label, as "PNG or JPG, up to 10 MB".
  final Widget? hint;

  /// The icon above the label; null shows one for an upload.
  final Widget? icon;

  /// Whether a file is held over it; its light is then on.
  final bool active;

  /// The error text under it.
  final String? errorText;

  /// Its style, over [ApplianceThemeData.panelStyle].
  ///
  /// Doesn't use `foregroundColor`. Also uses `iconSize` and `tapTargetSize`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final error = errorText;
    // The zone, its error under it, as a field's: as wide as the zone, or
    // its message. The key says the error, so the zone's words are read as
    // they are without one.
    return IntrinsicWidth(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _zone(context),
          ApplianceFieldMessage(
            RawInputDecoratorDetails(
              control: const SizedBox.shrink(),
              labelText: null,
              helperText: null,
              errorText: error,
              label: null,
              helper: null,
              // Out of the tree where the platform takes announcements (the
              // key announces it), else a live region, as a field's line.
              error: error == null
                  ? null
                  : MediaQuery.supportsAnnounceOf(context)
                  ? ExcludeSemantics(child: Text(error))
                  : Semantics(
                      container: true,
                      liveRegion: true,
                      child: Text(error),
                    ),
              required: false,
              enabled: onPressed != null,
              focused: false,
              isError: error != null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _zone(BuildContext context) {
    // Its own error, or that of a field round it.
    final wrong = errorText != null || RawInputDecorator.isErrorOf(context);
    final look = RawStyleOf(
      [style, ApplianceTheme.of(context).panelStyle],
      {if (onPressed == null) WidgetState.disabled},
    );
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final enabled = onPressed != null;
    final direction = Directionality.of(context);
    return look.constrain(
      ApplianceSurface(
        // A style's corners shape the well; its key keeps its own.
        decoration: applianceCornersOn(
          look
              .borderOn(
                ApplianceSurfaceDecoration.well(
                  c,
                  radius: theme.radiusPanel,
                  fill: look.backgroundColor ?? c.trough,
                ),
                colors: c,
              )
              .copyWith(
                lift: look.depth ?? -1.4,
                // The zone's window lights its backlight while a file is
                // over it or the keys are on it; an error is said by the
                // message and its red lamp, no edge.
                focus: active ? c.signal : c.signal.withValues(alpha: 0),
              ),
          look,
        ),
        child: Padding(
          padding:
              look.padding(direction) ??
              const EdgeInsets.all(ApplianceSpacing.large),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ApplianceLamp(lit: active),
                  const SizedBox(width: ApplianceSpacing.small),
                  IconTheme.merge(
                    data: IconThemeData(
                      size: look.iconSize ?? 24,
                      color: enabled ? c.textMuted : c.textDisabled,
                    ),
                    child: icon ?? applianceUploadGlyph(context),
                  ),
                ],
              ),
              const SizedBox(height: ApplianceSpacing.small),
              applianceSlot(
                label,
                look.text(
                  t.body.copyWith(color: enabled ? c.text : c.textDisabled),
                ),
                (words, style) =>
                    Text(words, textAlign: TextAlign.center, style: style),
              ),
              if (hint case final hint?) ...[
                const SizedBox(height: ApplianceSpacing.tight),
                applianceSlot(
                  hint,
                  t.secondary.copyWith(
                    color: enabled ? c.textMuted : c.textDisabled,
                  ),
                  (words, style) =>
                      Text(words, textAlign: TextAlign.center, style: style),
                ),
              ],
              const SizedBox(height: ApplianceSpacing.regular),
              // The key says the zone's error, and that it is wrong.
              RawInputDecorator(
                errorText: errorText,
                isError: errorText != null,
                enabled: enabled,
                builder: (context, parts) => parts.control,
                child: RawButton(
                  onPressed: onPressed,
                  isError: wrong,
                  semanticLabel:
                      buttonLabel ??
                      ApplianceLocalizations.of(context).chooseFileLabel,
                  excludeSemantics: true,
                  builder: (context, states, _) {
                    final pressed = states.contains(WidgetState.pressed);
                    final key =
                        ApplianceSurfaceDecoration.key(
                          c,
                          radius: theme.radiusKey,
                        ).copyWith(
                          lift: pressed ? -0.7 : 1,
                          travel: pressed ? 1 : 0,
                        );
                    final face = (enabled ? key : key.asDisabled(c)).copyWith(
                      foreground: enabled ? c.text : c.textDisabled,
                      focus: states.contains(WidgetState.focused)
                          ? c.focus
                          : c.focus.withValues(alpha: 0),
                    );
                    return applianceTapTarget(
                      context,
                      look,
                      child: SizedBox(
                        height: theme.controlHeight,
                        child: AnimatedApplianceSurface(
                          decoration: face,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: ApplianceSpacing.large,
                            ),
                            child: Center(
                              widthFactor: 1,
                              child: RawCapCenter(
                                capHeightFactor: theme.capHeightFactor,
                                child: Text(
                                  buttonLabel ??
                                      ApplianceLocalizations.of(context)
                                          .chooseFileLabel,
                                  style: t.label.copyWith(
                                    color: face.foreground,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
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
      ..add(FlagProperty('active', value: active, ifTrue: 'active'));
  }
}

/// Draws the saturation and brightness of a hue.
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

/// Draws the colours of a slider.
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

/// A colour picker: an area for saturation and brightness, with a slider for
/// the hue below and one for the opacity with [showAlpha].
///
/// Without a [controller] it begins with black and keeps the colour itself.
///
/// ```dart
/// ApplianceColorPicker(onChanged: (colour) {})
/// ```
class ApplianceColorPicker extends StatefulWidget {
  /// A picker for the colour of [controller].
  const ApplianceColorPicker({
    super.key,
    this.controller,
    this.onChanged,
    this.showAlpha = false,
    this.areaHeight = 160,
    this.style,
  });

  /// The controller for the colour, which you create and dispose; null creates
  /// one that begins with black.
  final RawColorController? controller;

  /// Called with the colour each time it changes, also through [controller].
  final ValueChanged<Color>? onChanged;

  /// Whether there is a slider for the opacity.
  final bool showAlpha;

  /// The height of the area.
  final double areaHeight;

  /// The style of the area, over [ApplianceThemeData.displayStyle].
  ///
  /// Doesn't use `foregroundColor` and `textStyle`.
  final ApplianceStyle? style;

  @override
  State<ApplianceColorPicker> createState() => _ApplianceColorPickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('showAlpha', value: showAlpha, ifTrue: 'alpha'),
    );
  }
}

class _ApplianceColorPickerState extends State<ApplianceColorPicker> {
  // The picker's own controller, while none is handed in.
  RawColorController? _own;

  RawColorController get _controller => widget.controller ?? _own!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) _own = RawColorController();
    _controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(ApplianceColorPicker old) {
    super.didUpdateWidget(old);
    if (widget.controller == old.controller) return;
    (old.controller ?? _own)?.removeListener(_changed);
    if (widget.controller == null) {
      _own = RawColorController();
    } else {
      _own?.dispose();
      _own = null;
    }
    _controller.addListener(_changed);
  }

  @override
  void dispose() {
    _controller.removeListener(_changed);
    _own?.dispose();
    super.dispose();
  }

  void _changed() => widget.onChanged?.call(_controller.color);

  @override
  Widget build(BuildContext context) {
    final look = RawStyleOf([
      widget.style,
      ApplianceTheme.of(context).displayStyle,
    ], const {});
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final direction = Directionality.of(context);
    final rtl = direction == TextDirection.rtl;
    // The area is laid out left to right whatever the reading; its corners
    // stand where the app's reading puts them, so they are laid here.
    final outer = applianceOuterCorners(
      theme,
      look,
      theme.radiusWell,
      direction,
    );
    return RawColorPicker(
      controller: _controller,
      showAlpha: widget.showAlpha,
      // A style's sizes hold the area's height.
      areaHeight: look.sizeOf(Size(0, widget.areaHeight)).height,
      layoutBuilder: (context, parts) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, part) in parts.indexed) ...[
            if (i > 0) const SizedBox(height: ApplianceSpacing.medium),
            part,
          ],
        ],
      ),
      areaBuilder: (context, area) => ApplianceSurface(
        decoration: look
            .borderOn(
              ApplianceSurfaceDecoration.well(
                c,
                radius: theme.radiusWell,
                fill: look.backgroundColor ?? c.display,
              ),
            )
            .copyWith(
              borderRadius: outer?.resolve(direction),
              focus: area.states.contains(WidgetState.focused)
                  ? c.focus
                  : c.focus.withValues(alpha: 0),
            ),
        child: Padding(
          padding:
              look.padding(direction) ??
              const EdgeInsets.all(ApplianceMetrics.capInset),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              theme.radiusWell - ApplianceMetrics.capInset,
            ),
            clipper: applianceWindowClip(
              outer,
              theme.radiusWell - ApplianceMetrics.capInset,
              inset: ApplianceMetrics.capInset,
              direction: direction,
            ),
            child: CustomPaint(
              painter: _AreaPainter(area.color.hue),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
      areaThumbBuilder: (context, area) => Container(
        width: 18,
        height: 18,
        decoration: RawBoxDecoration(
          shape: BoxShape.circle,
          color: area.color.toColor(),
          border: Border.all(color: const Color(0xFFFFFFFF), width: 2),
          boxShadow: [
            BoxShadow(
              color: c.shade.withValues(alpha: 0.4),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
      ),
      trackBuilder: (context, channel, color) => SizedBox(
        height: 14,
        child: CustomPaint(painter: _ChannelPainter(channel, color, rtl: rtl)),
      ),
      thumbBuilder: (context, states) {
        final focused = states.contains(WidgetState.focused);
        return SizedBox(
          width: 20,
          height: 28,
          child: ApplianceSurface(
            decoration:
                ApplianceSurfaceDecoration.key(
                  c,
                  radius: ApplianceSpacing.tight,
                ).copyWith(
                  lift: states.contains(WidgetState.pressed) ? 0.6 : 1,
                  focus: focused ? c.focus : c.focus.withValues(alpha: 0),
                ),
            child: Center(
              child: Container(width: 2, height: 12, color: c.text),
            ),
          ),
        );
      },
    );
  }
}
