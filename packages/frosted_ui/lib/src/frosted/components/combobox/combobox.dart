import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../glyphs.dart';
import '../../localizations.dart';
import '../../parts/field_words.dart';
import '../../parts/bare_field.dart';
import '../../parts/cap.dart';
import '../../parts/face.dart';
import '../../parts/hit_slop.dart';
import '../../parts/panel.dart';
import '../../parts/searching.dart';
import '../../parts/well.dart';
import '../../theme.dart';
import '../forms/forms.dart';
import '../../parts/styled.dart';

String _plain(Object option) => '$option';

// ---------------------------------------------------------------------------
// Combobox
// ---------------------------------------------------------------------------

/// A text field with a list of [options] that match what is typed.
///
/// The arrow keys move through the list, Enter or a press selects, and Escape closes it. The list is below the field,
/// or above it where there is more space.
///
/// With [requireSelection] only an option can stay in the field. [search] finds the options elsewhere, as on a server.
///
/// ```dart
/// FrostedCombobox<String>(labelText: 'Country', options: countries, value: country, onSelected: (v) => setState(() => country = v))
/// ```
class FrostedCombobox<T extends Object> extends StatefulWidget {
  /// A field for [options].
  const FrostedCombobox({
    this.labelText,
    this.label,
    this.options = const [],
    this.search,
    this.debounceDuration,
    this.value,
    this.onSelected,
    this.isOptionEnabled,
    this.displayStringForOption = _plain,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.requireSelection = false,
    this.controller,
    this.focusNode,
    this.maxListHeight = 300,
    this.autofocus = false,
    this.style,
    super.key,
  }) : assert(
         labelText != null || label != null,
         'A field is named by labelText, label or both.',
       );

  /// The label above the field.
  final String? labelText;

  /// The label as a widget, instead of [labelText]. A screen reader reads [labelText], or the text of a [Text].
  final Widget? label;

  /// The options.
  final Iterable<T> options;

  /// {@template frosted.search}
  /// Finds the options for a query, instead of filtering [options]. The list says when it is loading, and when it fails
  /// it has a button to try again.
  /// {@endtemplate}
  final FutureOr<Iterable<T>> Function(String query)? search;

  /// {@template frosted.debounceDuration}
  /// How long to wait after the last key before [search] is called; null calls it at every change.
  /// {@endtemplate}
  final Duration? debounceDuration;

  /// The selected option.
  final T? value;

  /// Called with the selected option.
  final ValueChanged<T>? onSelected;

  /// {@template frosted.isOptionEnabled}
  /// Whether an option can be selected; null for all. The others are pale, and the arrow keys pass over them.
  /// {@endtemplate}
  final bool Function(T option)? isOptionEnabled;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// The label of an option.
  final String Function(T option) displayStringForOption;

  /// The hint in the empty field.
  final String? hintText;

  /// The hint as a widget, instead of [hintText].
  final Widget? hint;

  /// {@template frosted.helper}
  /// The help text below it.
  /// {@endtemplate}
  final String? helperText;

  /// The help text as a widget, instead of [helperText]. A screen reader reads [helperText], or the text of a [Text].
  final Widget? helper;

  /// {@template frosted.error}
  /// The error message below it, instead of [helperText].
  /// {@endtemplate}
  final String? errorText;

  /// The error message as a widget, instead of [errorText]. A screen reader reads [errorText], or the text of a [Text].
  final Widget? error;

  /// Whether only an option can stay in the field.
  final bool requireSelection;

  /// The controller of the text; null uses its own.
  final TextEditingController? controller;

  /// The focus node; null uses its own.
  final FocusNode? focusNode;

  /// The greatest height of the list, before it scrolls.
  final double maxListHeight;

  /// Its style, over [FrostedComponentThemes.combobox], for the surface round it, its text and its icons.
  final FrostedStyle? style;

  @override
  State<FrostedCombobox<T>> createState() => _FrostedComboboxState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('labelText', labelText))
      ..add(IterableProperty<T>('options', options, defaultValue: const []))
      ..add(
        ObjectFlagProperty<FutureOr<Iterable<T>> Function(String query)>.has(
          'search',
          search,
        ),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'debounceDuration',
          debounceDuration,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onSelected', onSelected))
      ..add(
        ObjectFlagProperty<bool Function(T option)>.has(
          'isOptionEnabled',
          isOptionEnabled,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        ObjectFlagProperty<String Function(T option)>.has(
          'displayStringForOption',
          displayStringForOption,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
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
      ..add(DoubleProperty('maxListHeight', maxListHeight, defaultValue: 300));
  }
}

// Whether the list of a field stands open, for the words round the field.
mixin _ListOpen<W extends StatefulWidget> on State<W> {
  bool _open = false;

  // The list says so as the field builds: what is round it follows once the
  // frame is done.
  void _tell({required bool open}) {
    if (open == _open) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && open != _open) setState(() => _open = open);
    });
  }
}

class _FrostedComboboxState<T extends Object> extends State<FrostedCombobox<T>>
    with _ListOpen {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [widget.style, FrostedTheme.of(context).components.combobox],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final fw = FrostedFieldLabels(
      label: widget.label,
      labelText: widget.labelText,
      helper: widget.helper,
      helperText: widget.helperText,
      error: widget.error,
      errorText: widget.errorText,
    );
    // Like a text field, it takes its column's width at every size. Its words
    // stand round it, so the list hangs from the well alone.
    return RawInputDecorator(
      labelText: fw.labelPlainText,
      helperText: fw.helperPlainText,
      errorText: fw.errorPlainText,
      isError: fw.hasError,
      focusNode: _focus,
      builder: (context, parts) =>
          _wordsRound(context, fw.drawn(parts), open: _open),
      child: RawCombobox<T>(
        options: widget.options,
        search: widget.search,
        debounceDuration: widget.debounceDuration,
        loadingBuilder: frostedSearching,
        errorBuilder: frostedSearchFailed,
        value: widget.value,
        onSelected: widget.onSelected,
        isOptionEnabled: widget.isOptionEnabled,
        // The pointer's row and the keys' row are the same wash in Frosted:
        // one place, so the list never shows two held rows.
        highlightFollowsPointer: true,
        focusedByKeysOnly: true,
        displayStringForOption: widget.displayStringForOption,
        requireSelection: widget.requireSelection,
        controller: widget.controller,
        focusNode: _focus,
        optionsMaxHeight: widget.maxListHeight,
        semanticLabel: fw.labelPlainText,
        // The entry says whether its list stands open, and the chevron
        // turns with it.
        fieldBuilder: (context, field) {
          _tell(open: field.isOpen);
          return FrostedEntryOpen(
            open: field.isOpen,
            child: FrostedTextField(
              autofocus: widget.autofocus,
              labelText: widget.labelText,
              label: widget.label,
              controller: field.controller,
              focusNode: field.focusNode,
              // Enter takes the option and the field keeps the focus: through
              // onEditingComplete, never onSubmitted, or in a browser the
              // typing after it goes nowhere.
              onEditingComplete: field.submit,
              hintText: widget.hintText,
              hint: widget.hint,
              trailing: ExcludeSemantics(
                child: AnimatedRotation(
                  turns: field.isOpen ? .5 : 0,
                  duration: FrostedMotion.of(context).base,
                  curve: FrostedMotion.of(context).curve,
                  child: FrostedGlyph(
                    RawGlyph.dropdown,
                    size: FrostedIconSize.i18,
                    color: t.colorScheme.textTertiary,
                  ),
                ),
              ),
            ),
          );
        },
        optionBuilder: (context, option, states) =>
            _option(Text(widget.displayStringForOption(option)), states),
        motion: _listMotion,
        surfaceBuilder: _hungList,
        emptyBuilder: (context) => Padding(
          padding: const EdgeInsets.all(FrostedSpacing.s24),
          child: Text(
            RawWidgetsLocalizations.of(context).noResultsLabel,
            textAlign: TextAlign.center,
            style: t.textTheme.titleMedium.c(t.colorScheme.textTertiary),
          ),
        ),
      ),
    );
  }
}

// The panel of a field's list, as far from its well as a select's, over it and
// under it.
Widget _hungList(BuildContext context, Widget list) => Padding(
  padding: const EdgeInsets.symmetric(vertical: FrostedSpacing.s4),
  child: FrostedPanel(
    presence: RawCombobox.animationOf(context),
    // Half a gap less: each row brings its own.
    padding: const EdgeInsets.symmetric(
      horizontal: FrostedChromeMetrics.menuInset,
      vertical: FrostedChromeMetrics.menuInset - _halfGap,
    ),
    child: list,
  ),
);

const double _halfGap = FrostedChromeMetrics.menuItemsGap / 2;

// As a popover's.
const RawMotion _listMotion = RawMotion.spring(
  dampingRatio: 1,
  stiffness: 1400,
);

// An option of a field's list, as a select's: as tall as a control, the menu's
// gap to the next, and one row held, the pointer's or the keys'.
Widget _option(Widget label, Set<WidgetState> states) => Padding(
  padding: const EdgeInsets.symmetric(vertical: _halfGap),
  child: FrostedPanelRow(
    label: label,
    height: 0,
    states: {
      ...states,
      if (states.contains(WidgetState.hovered)) WidgetState.focused,
    },
  ),
);

// A field's words round it. The line under the well fades out while the list
// hangs over it, as a select's does.
Widget _wordsRound(
  BuildContext context,
  RawInputDecoratorDetails parts, {
  required bool open,
}) => frostedFieldColumn(
  context,
  parts,
  hintBuilder: (hint) => AnimatedOpacity(
    opacity: open ? 0 : 1,
    duration: FrostedMotion.of(context).fast,
    child: hint,
  ),
);

// ---------------------------------------------------------------------------
// Multi-select
// ---------------------------------------------------------------------------

/// A text field for several values, each shown as a chip that can be removed.
///
/// The list below it has the [options] that match what is typed. Enter or a press adds one, and Backspace in the empty
/// field marks the last chip and then removes it. The arrow keys move between the chips.
///
/// With [onCreate] a typed text becomes a new value, and [maxTags] limits how many there are.
///
/// ```dart
/// FrostedMultiSelect<String>(labelText: 'Tags', options: tags, values: chosen, onChanged: (v) => setState(() => chosen = v))
/// ```
class FrostedMultiSelect<T extends Object> extends StatefulWidget {
  /// A field with [values].
  const FrostedMultiSelect({
    this.labelText,
    this.label,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.search,
    this.debounceDuration,
    this.isOptionEnabled,
    this.displayStringForOption = _plain,
    this.onCreate,
    this.maxTags,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.focusNode,
    this.maxListHeight = 300,
    this.autofocus = false,
    this.style,
    super.key,
  }) : assert(
         labelText != null || label != null,
         'A field is named by labelText, label or both.',
       );

  /// The label above the field.
  final String? labelText;

  /// The label as a widget, instead of [labelText]. A screen reader reads [labelText], or the text of a [Text].
  final Widget? label;

  /// The selected values.
  final List<T> values;

  /// Called with the values after a change.
  final ValueChanged<List<T>> onChanged;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// The options.
  final Iterable<T> options;

  /// {@macro frosted.search}
  final FutureOr<Iterable<T>> Function(String query)? search;

  /// {@macro frosted.debounceDuration}
  final Duration? debounceDuration;

  /// {@macro frosted.isOptionEnabled}
  final bool Function(T option)? isOptionEnabled;

  /// The label of a value.
  final String Function(T value) displayStringForOption;

  /// Makes a value of a typed text; null allows only [options].
  final T? Function(String text)? onCreate;

  /// How many values there can be.
  final int? maxTags;

  /// The hint in the empty field.
  final String? hintText;

  /// The hint as a widget, instead of [hintText].
  final Widget? hint;

  /// {@macro frosted.helper}
  final String? helperText;

  /// The help text as a widget, instead of [helperText]. A screen reader reads [helperText], or the text of a [Text].
  final Widget? helper;

  /// {@macro frosted.error}
  final String? errorText;

  /// The error message as a widget, instead of [errorText]. A screen reader reads [errorText], or the text of a [Text].
  final Widget? error;

  /// The focus node; null uses its own.
  final FocusNode? focusNode;

  /// The greatest height of the list, before it scrolls.
  final double maxListHeight;

  /// Its style, over [FrostedComponentThemes.combobox], for its surface, its size, its text and its icons.
  ///
  /// Also uses `overlayColor`.
  final FrostedStyle? style;

  @override
  State<FrostedMultiSelect<T>> createState() => _FrostedMultiSelectState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('labelText', labelText))
      ..add(IterableProperty<T>('values', values))
      ..add(
        ObjectFlagProperty<ValueChanged<List<T>>>.has('onChanged', onChanged),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(IterableProperty<T>('options', options, defaultValue: const []))
      ..add(
        ObjectFlagProperty<FutureOr<Iterable<T>> Function(String query)>.has(
          'search',
          search,
        ),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'debounceDuration',
          debounceDuration,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<bool Function(T option)>.has(
          'isOptionEnabled',
          isOptionEnabled,
        ),
      )
      ..add(
        ObjectFlagProperty<String Function(T value)>.has(
          'displayStringForOption',
          displayStringForOption,
        ),
      )
      ..add(
        ObjectFlagProperty<T? Function(String text)>.has('onCreate', onCreate),
      )
      ..add(IntProperty('maxTags', maxTags, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('maxListHeight', maxListHeight, defaultValue: 300));
  }
}

class _FrostedMultiSelectState<T extends Object>
    extends State<FrostedMultiSelect<T>>
    with _ListOpen {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_changed);
  }

  @override
  void didUpdateWidget(FrostedMultiSelect<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _own)?.removeListener(_changed);
      _focus.addListener(_changed);
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_changed);
    _own?.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [widget.style, FrostedTheme.of(context).components.combobox],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final words = FrostedLocalizations.of(context);
    final fw = FrostedFieldLabels(
      label: widget.label,
      labelText: widget.labelText,
      helper: widget.helper,
      helperText: widget.helperText,
      error: widget.error,
      errorText: widget.errorText,
    );
    // Like a text field, it takes its column's width at every size.
    return RawInputDecorator(
      labelText: fw.labelPlainText,
      helperText: fw.helperPlainText,
      errorText: fw.errorPlainText,
      isError: fw.hasError,
      focusNode: _focus,
      builder: (context, parts) =>
          _wordsRound(context, fw.drawn(parts), open: _open),
      child: RawTagInput<T>(
        values: widget.values,
        onChanged: widget.onChanged,
        options: widget.options,
        search: widget.search,
        debounceDuration: widget.debounceDuration,
        loadingBuilder: frostedSearching,
        errorBuilder: frostedSearchFailed,
        isOptionEnabled: widget.isOptionEnabled,
        // One held row, as the combobox's.
        highlightFollowsPointer: true,
        focusedByKeysOnly: true,
        displayStringForOption: widget.displayStringForOption,
        onCreate: widget.onCreate,
        maxTags: widget.maxTags,
        focusNode: _focus,
        optionsMaxHeight: widget.maxListHeight,
        semanticLabel: fw.labelPlainText,
        deleteLabel: words.remove,
        // ui_core reads the field's words on the entry, on one node
        // round this box: the box is the entry's lane, a touch target
        // tall, its line in the middle, so the node a screen reader
        // outlines is the lane a tap reaches. The line names nothing
        // itself, so the name is read once.
        fieldBuilder: (context, field) {
          _tell(open: field.isOpen);
          return ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: 96,
              minHeight: FrostedBreakpoints.hitTargetOf(context),
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: FrostedEntryOpen(
                open: field.isOpen,
                child: FrostedBareField(
                  controller: field.controller,
                  focusNode: field.focusNode,
                  autofocus: widget.autofocus,
                  ownNode: false,
                  hintText: widget.values.isEmpty ? widget.hintText : null,
                  hint: widget.values.isEmpty ? widget.hint : null,
                  // Enter adds the tag and the field keeps the focus for
                  // the next, as the combobox's.
                  onEditingComplete: field.submit,
                ),
              ),
            ),
          );
        },
        layoutBuilder: (context, tags, field) {
          // A tag stands in its touch target's lane (the floor, 40);
          // the lane takes what it reaches past the tag from
          // the well's padding and the gap between runs, so one run of
          // tags keeps the field's height wherever the lane allows.
          final tag = frostedGrownHeight(context, 28, t.textTheme.labelLarge);
          final past = math.max(
            0.0,
            FrostedBreakpoints.hitTargetOf(context) - tag,
          );
          // A press at the well's edge, or between the runs, is the field's.
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: _focus.requestFocus,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: frostedFieldHeight(context),
              ),
              child: FrostedWell(
                focused: _focus.hasFocus,
                error: fw.hasError || RawInputDecorator.isErrorOf(context),
                // In by a field's inset, so its words (the first tag's
                // face, the typed words, the hint) start where every
                // field's words do and its list lies as every field's
                // list (ui_core's lists sweep: 4 px in short of them).
                padding: EdgeInsets.symmetric(
                  horizontal: FrostedChromeMetrics.fieldInset,
                  // One run of tags is as high as the field.
                  vertical: math.max(
                    0.0,
                    (frostedFieldHeight(context) - (tag + past)) / 2,
                  ),
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _TagFlow(
                    spacing: FrostedSpacing.s6,
                    runSpacing: math.max(0.0, FrostedSpacing.s6 - past),
                    fieldMin: 96,
                    children: [
                      ...tags,
                      // The field fills the rest of the last run, in a
                      // lane a touch target tall that its line answers
                      // across, beside the tags rather than under them.
                      FrostedFieldLineBox(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: FrostedBreakpoints.hitTargetOf(context),
                          ),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            heightFactor: 1,
                            child: field,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
        tagBuilder: (context, value, tag) {
          final name = widget.displayStringForOption(value);
          return FrostedTargetLane(
            child: _TagPane(
              name: name,
              held: tag.focused,
              onDeleted: tag.onDeleted,
              removeLabel: '${words.remove} $name',
            ),
          );
        },
        optionBuilder: (context, option, states) =>
            _option(Text(widget.displayStringForOption(option)), states),
        motion: _listMotion,
        surfaceBuilder: _hungList,
      ),
    );
  }
}

/// A chip of a selected value with its remove button. While the chip or its button has the focus, or the pointer is
/// over the button, the whole chip is lighter.
class _TagPane extends StatefulWidget {
  const _TagPane({
    required this.name,
    required this.held,
    required this.onDeleted,
    required this.removeLabel,
  });

  final String name;
  final bool held;
  final VoidCallback? onDeleted;
  final String removeLabel;

  @override
  State<_TagPane> createState() => _TagPaneState();
}

class _TagPaneState extends State<_TagPane> {
  Set<WidgetState> _key = const {};

  void _keyStates(Set<WidgetState> states) {
    if (setEquals(states, _key)) return;
    setState(() => _key = {...states});
  }

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final type = t.textTheme.labelLarge;
    final radius = t.corner(RawCorner.small, FrostedCorners.r10);
    final keyed = widget.held || _key.contains(WidgetState.focused);
    final pointed =
        _key.contains(WidgetState.hovered) ||
        _key.contains(WidgetState.pressed);
    return FrostedCleared(
      level: keyed
          ? 1
          : pointed
          ? FrostedClearing.hover
          : 0,
      lit: keyed
          ? 1
          : pointed
          ? .5
          : 0,
      outline: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
      ),
      child: FrostedGlass(
        material: FrostedMaterial.paint,
        radius: BorderRadius.circular(radius),
        color: t.glass.fillHigh,
        ring: t.glass.edge,
        padding: const EdgeInsetsDirectional.only(start: FrostedSpacing.s10)
            .resolve(Directionality.of(context)),
        // Large text grows the tag by its words' extra line: held to its 28
        // remover, at 200% the words stood out of the glass above and below.
        child: SizedBox(
          height: frostedGrownHeight(context, 28, type),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(widget.name, style: type.c(t.colorScheme.textPrimary)),
              // Its node spans the tag's lane, as its tap does.
              FrostedLaneKey(
                child: RawButton(
                  onPressed: widget.onDeleted,
                  semanticLabel: widget.removeLabel,
                  excludeSemantics: true,
                  onStatesChanged: _keyStates,
                  builder: (context, states, _) => FrostedHitSlop(
                    child: SizedBox(
                      width: 28,
                      height: 28,
                      child: FrostedGlyph(
                        RawGlyph.close,
                        size: 14,
                        color: keyed || pointed
                            ? t.colorScheme.textPrimary
                            : t.colorScheme.textTertiary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The layout of the chips, in lines. The text field is the last child and takes the rest of the last line, or a line
/// of its own when less than [fieldMin] is left.
class _TagFlow extends MultiChildRenderObjectWidget {
  const _TagFlow({
    required this.spacing,
    required this.runSpacing,
    required this.fieldMin,
    required super.children,
  });

  final double spacing;
  final double runSpacing;
  final double fieldMin;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTagFlow(spacing, runSpacing, fieldMin, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderTagFlow)
      ..spacing = spacing
      ..runSpacing = runSpacing
      ..fieldMin = fieldMin
      ..textDirection = Directionality.of(context);
  }
}

class _TagFlowData extends ContainerBoxParentData<RenderBox> {}

class _RenderTagFlow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TagFlowData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TagFlowData>
    implements RawPaintsNothing {
  _RenderTagFlow(
    this._spacing,
    this._runSpacing,
    this._fieldMin,
    this._textDirection,
  );

  double _spacing;
  set spacing(double value) {
    if (value == _spacing) return;
    _spacing = value;
    markNeedsLayout();
  }

  double _runSpacing;
  set runSpacing(double value) {
    if (value == _runSpacing) return;
    _runSpacing = value;
    markNeedsLayout();
  }

  double _fieldMin;
  set fieldMin(double value) {
    if (value == _fieldMin) return;
    _fieldMin = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TagFlowData) child.parentData = _TagFlowData();
  }

  /// The size of the layout, and the size and the place of each child from the start.
  (Size, List<(RenderBox, Size, Offset)>) _flow(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints c) measure,
  ) {
    final bounded = constraints.hasBoundedWidth;
    final width = bounded ? constraints.maxWidth : double.infinity;
    final runs = <List<(RenderBox, Size, double)>>[[]];
    var x = 0.0;
    var widest = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final field = child == lastChild;
      final start = x == 0 ? 0.0 : x + _spacing;
      Size size;
      double at;
      if (field) {
        final left = bounded ? width - start : _fieldMin;
        if (x > 0 && left < math.min(_fieldMin, width)) {
          runs.add([]);
          size = measure(child, BoxConstraints.tightFor(width: width));
          at = 0;
        } else {
          size = measure(
            child,
            BoxConstraints.tightFor(width: math.max(0.0, left)),
          );
          at = start;
        }
      } else {
        size = measure(child, BoxConstraints(maxWidth: width));
        if (x > 0 && start + size.width > width) {
          runs.add([]);
          at = 0;
        } else {
          at = start;
        }
      }
      runs.last.add((child, size, at));
      x = at + size.width;
      widest = math.max(widest, x);
    }
    final across = bounded ? width : widest;
    final placed = <(RenderBox, Size, Offset)>[];
    var y = 0.0;
    for (final (i, run) in runs.indexed) {
      if (run.isEmpty) continue;
      if (i > 0 && placed.isNotEmpty) y += _runSpacing;
      final tall = run.fold(0.0, (h, e) => math.max(h, e.$2.height));
      for (final (child, size, at) in run) {
        final dx = _textDirection == TextDirection.rtl
            ? across - at - size.width
            : at;
        placed.add((child, size, Offset(dx, y + (tall - size.height) / 2)));
      }
      y += tall;
    }
    return (constraints.constrain(Size(across, y)), placed);
  }

  @override
  void performLayout() {
    final (size, placed) = _flow(constraints, (child, c) {
      child.layout(c, parentUsesSize: true);
      return child.size;
    });
    for (final (child, _, offset) in placed) {
      (child.parentData! as _TagFlowData).offset = offset;
    }
    this.size = size;
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _flow(constraints, (child, c) => child.getDryLayout(c)).$1;

  Size _intrinsic(RenderBox child, BoxConstraints c) {
    final w = c.hasTightWidth
        ? c.maxWidth
        : math.min(child.getMaxIntrinsicWidth(double.infinity), c.maxWidth);
    return Size(w, child.getMaxIntrinsicHeight(w));
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    var widest = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      widest = math.max(
        widest,
        child == lastChild ? _fieldMin : child.getMinIntrinsicWidth(height),
      );
    }
    return widest;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    var sum = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (sum > 0) sum += _spacing;
      sum += child == lastChild
          ? _fieldMin
          : child.getMaxIntrinsicWidth(height);
    }
    return sum;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _flow(BoxConstraints(maxWidth: width), _intrinsic).$1.height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
