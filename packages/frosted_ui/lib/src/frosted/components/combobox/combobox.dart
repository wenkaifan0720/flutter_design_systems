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
import '../../parts/well.dart';
import '../../theme.dart';
import '../forms/forms.dart';
import '../../parts/styled.dart';
import '../../parts/words.dart';

String _plain(Object option) => '$option';

// ---------------------------------------------------------------------------
// Combobox
// ---------------------------------------------------------------------------

/// A search's list while it runs, on the panel: the text that it is
/// loading, where the empty list says nothing matches.
Widget _searching(BuildContext context) {
  final t = context.frostedTheme;
  return Padding(
    padding: const EdgeInsets.all(FrostedSpacing.s24),
    child: Text(
      RawWidgetsLocalizations.of(context).loadingLabel,
      textAlign: TextAlign.center,
      style: t.textTheme.titleMedium.c(t.colorScheme.textTertiary),
    ),
  );
}

/// A failed search's list, on the panel: what went wrong, in the empty
/// list's words, over a Try again row, under the tint while the keys hold
/// it.
Widget _searchFailed(BuildContext context, RawSearchError failure) {
  final t = context.frostedTheme;
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(
          FrostedSpacing.s24,
          FrostedSpacing.s24,
          FrostedSpacing.s24,
          FrostedSpacing.s12,
        ),
        child: Text(
          words.searchFailedMessage,
          textAlign: TextAlign.center,
          style: t.textTheme.titleMedium.c(t.colorScheme.textTertiary),
        ),
      ),
      Semantics(
        button: true,
        label: words.retryButtonLabel,
        onTap: failure.retry,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: failure.retry,
          child: FrostedPanelRow(
            label: Text(words.retryButtonLabel),
            checkable: false,
            states: {if (failure.focused) WidgetState.focused},
          ),
        ),
      ),
    ],
  );
}

/// A text field that narrows a list as you type and takes one of its
/// [options] (Material's Autocomplete, shadcn's Combobox): the field in
/// [FrostedTextField]'s well with a chevron at its end, the options on the
/// look's panel under it (above it when there is more space there), the chosen one on
/// the chosen plate, the one row the arrow keys or the pointer last held
/// under the tint (a pointer moving over a row moves the keys' place there,
/// and the keys go on from it); words no option fits say so on the panel. Opened before the text
/// are edited, the list shows every option, the chosen one held; once they
/// are edited, the options they match. The arrows go round the ends (on a
/// closed list they open it), Return or a press takes the held row, Escape
/// closes the list. With
/// [requireSelection] text that is not an option is put back. [search]
/// fetches matches from elsewhere (a server). ui_core's [RawCombobox] is
/// the behaviour.
///
/// ```dart
/// FrostedCombobox<String>(labelText: 'Country', options: countries, value: country, onSelected: (v) => setState(() => country = v))
/// ```
class FrostedCombobox<T extends Object> extends StatelessWidget {
  /// A combobox named [labelText] over [options].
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

  /// The field's name, over its well.
  final String? labelText;

  /// [labelText] as a widget of the app's own, drawn in its place in the
  /// label's type and text colour; [labelText] (or a [Text]'s words) is the name a
  /// screen reader hears.
  final Widget? label;

  /// What it offers.
  final Iterable<T> options;

  /// {@template frosted.search}
  /// Fetches the matches for a query, in place of filtering [options].
  /// While it runs the list says it is loading; when it fails, it says so
  /// over a Try again row (Down moves the keys there, Return runs it).
  /// {@endtemplate}
  final FutureOr<Iterable<T>> Function(String query)? search;

  /// {@template frosted.debounceDuration}
  /// How long typing rests before [search] runs: a search per pause, not
  /// per letter. Null runs it at every change.
  /// {@endtemplate}
  final Duration? debounceDuration;

  /// The chosen option.
  final T? value;

  /// Called with the option taken.
  final ValueChanged<T>? onSelected;

  /// {@template frosted.isOptionEnabled}
  /// Whether an option can be taken; null: every one can. One that cannot
  /// stands dimmed in the list: the arrow keys pass over it, and neither a
  /// press nor Return takes it.
  /// {@endtemplate}
  final bool Function(T option)? isOptionEnabled;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// An option's words.
  final String Function(T option) displayStringForOption;

  /// The placeholder.
  final String? hintText;

  /// [hintText] as a widget of the app's own, drawn in the empty field in
  /// its place.
  final Widget? hint;

  /// {@template frosted.helper}
  /// The help line under the well.
  /// {@endtemplate}
  final String? helperText;

  /// [helperText] as a widget of the app's own, drawn in its place in the
  /// help's type and text colour; [helperText] (or a [Text]'s words) is what a screen
  /// reader hears.
  final Widget? helper;

  /// {@template frosted.error}
  /// What is wrong, in place of the help line.
  /// {@endtemplate}
  final String? errorText;

  /// [errorText] as a widget of the app's own, drawn in its place in the
  /// over text colour; the field is wrong while either is given, and [errorText] (or
  /// a [Text]'s words) is what a screen reader hears.
  final Widget? error;

  /// Whether only an option may stand in the field.
  final bool requireSelection;

  /// The text's controller, when the caller holds it.
  final TextEditingController? controller;

  /// The field's focus.
  final FocusNode? focusNode;

  /// The tallest the list stands before it scrolls.
  final double maxListHeight;

  /// This part's style, over the theme's `components.combobox`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.combobox],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    // Like a text field, it takes its column's width at every size.
    return RawCombobox<T>(
      options: options,
      search: search,
      debounceDuration: debounceDuration,
      loadingBuilder: _searching,
      errorBuilder: _searchFailed,
      value: value,
      onSelected: onSelected,
      isOptionEnabled: isOptionEnabled,
      // The pointer's row and the keys' row are the same wash in Frosted:
      // one place, so the list never shows two held rows.
      highlightFollowsPointer: true,
      displayStringForOption: displayStringForOption,
      requireSelection: requireSelection,
      controller: controller,
      focusNode: focusNode,
      optionsMaxHeight: maxListHeight,
      semanticLabel: labelText ?? frostedPlainText(label),
      // The entry says whether its list stands open, and the chevron
      // turns with it.
      fieldBuilder: (context, field) => FrostedEntryOpen(
        open: field.isOpen,
        child: FrostedTextField(
          autofocus: autofocus,
          labelText: labelText,
          label: label,
          controller: field.controller,
          focusNode: field.focusNode,
          // Enter takes the option and the field keeps the focus: through
          // onEditingComplete, never onSubmitted, or in a browser the
          // typing after it goes nowhere.
          onEditingComplete: field.submit,
          hintText: hintText,
          hint: hint,
          helperText: helperText,
          helper: helper,
          errorText: errorText,
          error: error,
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
      ),
      optionBuilder: (context, option, states) => FrostedPanelRow(
        label: Text(displayStringForOption(option)),
        states: states,
      ),
      surfaceBuilder: (context, list) => FrostedPanel(child: list),
      emptyBuilder: (context) => Padding(
        padding: const EdgeInsets.all(FrostedSpacing.s24),
        child: Text(
          RawWidgetsLocalizations.of(context).noResultsLabel,
          textAlign: TextAlign.center,
          style: t.textTheme.titleMedium.c(t.colorScheme.textTertiary),
        ),
      ),
    );
  }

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

// ---------------------------------------------------------------------------
// Multi-select
// ---------------------------------------------------------------------------

/// Several of a list's [options] taken as chips in one well (shadcn's
/// multi-select, a tag input): each chosen value a chip with its own ✕,
/// the text after them narrowing the list under the well. Return or a
/// press takes the highlighted option (lit by the keys or, as the combobox's, by a
/// pointer moving over it: one place); Backspace in an empty field lights the last
/// chip and a second removes it; the arrow keys walk the chips. With
/// [onCreate] what is typed becomes a value of its own (a new tag); [maxTags]
/// stops taking more. ui_core's [RawTagInput] is the behaviour.
///
/// ```dart
/// FrostedMultiSelect<String>(labelText: 'Tags', options: tags, values: chosen, onChanged: (v) => setState(() => chosen = v))
/// ```
class FrostedMultiSelect<T extends Object> extends StatefulWidget {
  /// A multi-select named [labelText] holding [values].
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

  /// The field's name, over its well.
  final String? labelText;

  /// [labelText] as a widget of the app's own, drawn in its place in the
  /// label's type and text colour; [labelText] (or a [Text]'s words) is the name a
  /// screen reader hears.
  final Widget? label;

  /// What is chosen, in order.
  final List<T> values;

  /// Called with the values after a change.
  final ValueChanged<List<T>> onChanged;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// What it offers.
  final Iterable<T> options;

  /// {@macro frosted.search}
  final FutureOr<Iterable<T>> Function(String query)? search;

  /// {@macro frosted.debounceDuration}
  final Duration? debounceDuration;

  /// {@macro frosted.isOptionEnabled}
  final bool Function(T option)? isOptionEnabled;

  /// A value's words.
  final String Function(T value) displayStringForOption;

  /// Turns typed text into a value of its own; null takes only [options].
  final T? Function(String text)? onCreate;

  /// The most values it takes.
  final int? maxTags;

  /// The placeholder, while nothing is typed.
  final String? hintText;

  /// [hintText] as a widget of the app's own, drawn in the empty field in
  /// its place.
  final Widget? hint;

  /// {@macro frosted.helper}
  final String? helperText;

  /// [helperText] as a widget of the app's own, drawn in its place in the
  /// help's type and text colour; [helperText] (or a [Text]'s words) is what a screen
  /// reader hears.
  final Widget? helper;

  /// {@macro frosted.error}
  final String? errorText;

  /// [errorText] as a widget of the app's own, drawn in its place in the
  /// over text colour; the field is wrong while either is given, and [errorText] (or
  /// a [Text]'s words) is what a screen reader hears.
  final Widget? error;

  /// The field's focus.
  final FocusNode? focusNode;

  /// The tallest the list stands before it scrolls.
  final double maxListHeight;

  /// This part's style, over the theme's `components.combobox`: its own surface's
  /// fill, edge or side, outline, shadows, depth and space
  /// ([FrostedStyled.isSurface]), its size, and its text and glyphs.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `depth` and
  /// `shadows`.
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
    extends State<FrostedMultiSelect<T>> {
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
      builder: fw.builder(frostedFieldColumn),
      child: RawTagInput<T>(
        values: widget.values,
        onChanged: widget.onChanged,
        options: widget.options,
        search: widget.search,
        debounceDuration: widget.debounceDuration,
        loadingBuilder: _searching,
        errorBuilder: _searchFailed,
        isOptionEnabled: widget.isOptionEnabled,
        // One held row, as the combobox's.
        highlightFollowsPointer: true,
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
        fieldBuilder: (context, field) => ConstrainedBox(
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
        ),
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
          return ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: t.controlHeights.atDensity(t.density).medium,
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
                vertical: math.max(0.0, FrostedSpacing.s8 - past / 2),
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
        optionBuilder: (context, option, states) => FrostedPanelRow(
          label: Text(widget.displayStringForOption(option)),
          states: states,
        ),
        surfaceBuilder: (context, list) => FrostedPanel(child: list),
      ),
    );
  }
}

/// A multi-select's tag: a small pane of glass holding its [name] and its
/// remove key. The key draws no surface of its own (no disc round the x):
/// while the keys hold the tag or its key, the tag's frost clears and its rim
/// catches more light, as every part's does, and under a pointer on the key
/// the tag clears a little; the x itself only darkens.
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

/// Tags in runs, the last child (the field) filling what is left of the
/// last run, or a run of its own where less than [fieldMin] is left: a tag
/// input's line follows its tags. Each run stands as tall as its tallest
/// child, the others centred in it; mirrored right to left.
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
        RenderBoxContainerDefaultsMixin<RenderBox, _TagFlowData> {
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

  /// Each child's size and offset (start-relative, mirrored at the end),
  /// and the flow's size, at [constraints]' width.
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
