/// A field for several values.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../editing.dart';
import '../../parts/field_frame.dart';
import '../../parts/option_paper.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../text-field/text_field.dart';

import '../../parts/end_glyph.dart';
import '../../style.dart';
import '../../parts/styled.dart';
import '../../parts/corners.dart';

/// A field for several values, such as categories, shown as tags. It suggests
/// options as one types.
///
/// ```dart
/// LedgerMultiSelect<String>(labelText: 'Split with', values: const ['Maren'], options: const ['Maren', 'Theo', 'Ana'], onChanged: (v) {})
/// ```
class LedgerMultiSelect<T extends Object> extends StatefulWidget {
  /// A field holding [values].
  const LedgerMultiSelect({
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.displayStringForOption,
    this.onCreate,
    this.maxTags,
    this.enabled = true,
    this.focusNode,
    this.style,
    super.key,
  }) : assert(maxTags == null || maxTags >= 1);

  /// The chosen values.
  final List<T> values;

  /// Called with the new values.
  final ValueChanged<List<T>> onChanged;

  /// The options it suggests.
  final Iterable<T> options;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// The text of a value; null takes its `toString`.
  final String Function(T value)? displayStringForOption;

  /// Makes a value from a text that isn't an option; null allows only options.
  final T? Function(String text)? onCreate;

  /// The most values it takes; null for no limit.
  final int? maxTags;

  /// Whether it can be used.
  final bool enabled;

  /// {@macro ledger.focusNode}
  final FocusNode? focusNode;

  /// Its style, over [LedgerComponentThemes.select].
  ///
  /// Doesn't use `overlayColor` and `iconSize`. Also uses `tapTargetSize`.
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
    properties.add(ObjectFlagProperty<Object?>.has('onCreate', onCreate));
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(
        ObjectFlagProperty<ValueChanged<List<T>>>.has('onChanged', onChanged),
      )
      ..add(IterableProperty<T>('options', options))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(IntProperty('maxTags', maxTags, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifTrue: 'enabled'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      );
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  State<LedgerMultiSelect<T>> createState() => _LedgerMultiSelectState<T>();
}

class _LedgerMultiSelectState<T extends Object>
    extends State<LedgerMultiSelect<T>> {
  FocusNode? _ownFocus;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void dispose() {
    _ownFocus?.dispose();
    super.dispose();
  }

  String _words(T value) =>
      widget.displayStringForOption?.call(value) ?? value.toString();

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final enabled = widget.enabled;
    final so = LedgerStyleOf(
      [widget.style, t.components.select],
      {
        if (!enabled) WidgetState.disabled,
        if (widget.errorText != null || RawInputDecorator.isErrorOf(context))
          WidgetState.error,
      },
    );
    final words = so.textStyleIn(
      LedgerTextField.textStyleOf(t),
      so.foregroundColor ?? t.textPrimary,
    );
    final floor = RawTapTargets.of(context).sizeOn();
    // A tag's run: the pill, or the floor where it is taller.
    final pill = _Tag._pillOf(context);
    final row = math.max(floor.height, pill);
    // The line that is typed, where the reader's letters make it the higher one.
    final line =
        MediaQuery.textScalerOf(context).scale(words.fontSize ?? 16) *
        (words.height ?? 1.2);
    final input = RawTagInput<T>(
      values: widget.values,
      // One row is current, the pointer's or the keyboard's: its words
      // underlined, on the double rule once an arrow key has moved it. Only
      // the chosen option stands on the menu's paper, ticked.
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      onChanged: enabled ? widget.onChanged : (_) {},
      options: widget.options,
      displayStringForOption: _words,
      onCreate: widget.onCreate,
      maxTags: widget.maxTags,
      focusNode: _focus,
      semanticLabel: widget.labelText,
      optionsMaxHeight: _paper,
      fieldBuilder: (context, field) => Semantics(
        label: widget.labelText,
        // Whether its list of suggestions stands open.
        expanded: field.isOpen,
        child: RawTextField(
          controller: field.controller,
          focusNode: field.focusNode,
          enabled: enabled,
          // What Material's field laid under the look's words, the words winning.
          style: _materialBody.merge(words),
          cursorColor: t.textPrimary,
          cursorWidth: 1.5,
          maxLines: 1,
          // Enter adds the lit tag and the field keeps the focus for the
          // next: in onEditingComplete, never onSubmitted, whose submit
          // restarts the text input of a field that keeps the focus (a
          // browser's then takes no typing).
          onEditingComplete: field.submit,
          keyboardAppearance: t.brightness,
          contextMenuBuilder: LedgerTextContextMenu.editable,
          selectionControls: LedgerTextSelectionControls.of(
            RawPlatformScope.of(context),
          ),
          magnifierConfiguration: LedgerTextMagnifier.configuration,
        ),
      ),
      optionBuilder: (context, option, states) =>
          LedgerOptionRow(label: Text(_words(option)), states: states),
      motion: ledgerListMotion,
      surfaceBuilder: ledgerFieldPaper,
      tagBuilder: (context, value, tag) => _Tag(
        words: _words(value),
        focused: tag.focused,
        enabled: enabled,
        onDeleted: enabled ? tag.onDeleted : null,
        tapTarget: so.tapTargetSize,
      ),
      // The line's ground: a press between the tags, or past the last, writes in
      // the field, so a tap reaches the whole line a screen reader outlines.
      // It spans the field's rule, so the suggestions open at the field's
      // width, not the tags' and the entry's.
      layoutBuilder: (context, tags, field) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: enabled ? _focus.requestFocus : null,
        child: ConstrainedBox(
          constraints: so.sized(
            BoxConstraints(
              minWidth: double.infinity,
              minHeight: ledgerGrownHeight(
                context,
                LedgerTextField.heightOf(t),
              ),
            ),
          ),
          // A pill taller than the floor (a pointer's) fills its run, so the
          // runs part by the tags' gap, as pills beside each other do; on
          // touch the floor's room around a pill already parts them. The
          // runs stand in the field's line as one run does, centred in it,
          // so the first and the last keep one room from the label and the
          // rule whatever the count.
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: widget.values.isEmpty
                  ? 0
                  : math.max(
                      0,
                      (ledgerGrownHeight(context, LedgerTextField.heightOf(t)) -
                              math.max(row, line.ceilToDouble())) /
                          2,
                    ),
            ),
            child: Wrap(
              runAlignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: LedgerSpacing.s6,
              runSpacing: math.max(0, LedgerSpacing.s6 - (row - pill)),
              children: [
                ...tags,
                ConstrainedBox(
                  // Under the tags, the entry's line is as tall as a tag's
                  // (the touch floor): on a run of its own it is a run of the
                  // ruled paper like theirs, and a target to tap.
                  constraints: BoxConstraints(
                    minWidth: _fieldMin,
                    minHeight: widget.values.isEmpty ? 0 : floor.height,
                  ),
                  child: IntrinsicWidth(
                    child: Stack(
                      alignment: AlignmentDirectional.centerStart,
                      children: [
                        if (widget.values.isEmpty && widget.hintText != null)
                          ExcludeSemantics(
                            child: Text(
                              widget.hintText!,
                              maxLines: 1,
                              style: words
                                  .copyWith(fontWeight: FontWeight.w400)
                                  .colored(t.textTertiary),
                            ),
                          ),
                        field,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return RawInputDecorator(
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: enabled,
      focusNode: _focus,
      builder: (context, parts) => LedgerFieldFrame(
        parts: parts,
        displayLabel: widget.labelText,
        focusNode: _focus,
        labelCursor: SystemMouseCursors.text,
        line: parts.control,
        style: ledgerLayered(widget.style, t.components.select),
      ),
      child: input,
    );
  }

  static const double _paper = 5 * 48 + 8;
  static const double _fieldMin = 96;
}

/// A value in the field, with its remove button.
class _Tag extends StatelessWidget {
  const _Tag({
    required this.words,
    required this.focused,
    required this.enabled,
    required this.onDeleted,
    this.tapTarget,
  });

  final String words;
  final bool focused;
  final bool enabled;
  final VoidCallback? onDeleted;

  // The cross's least target, from the select's style.
  final Size? tapTarget;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final floor = RawTapTargets.of(context).sizeOn();
    final so = LedgerStyleOf(
      [t.components.chip],
      {if (focused) WidgetState.focused, if (!enabled) WidgetState.disabled},
    );
    final ink =
        so.foregroundColor ?? (enabled ? t.textPrimary : t.textTertiary);
    final remove = RawWidgetsLocalizations.of(context).deleteButtonTooltip;
    final height = _pillOf(context);
    final pill = so.paper(
      BoxDecoration(
        color: t.surface,
        borderRadius: ledgerOwnRadius(
          t,
          so,
          RawCorner.full,
          BorderRadius.circular(height / 2),
        ),
        border: Border.all(color: focused ? t.textPrimary : t.border),
      ),
    );
    return SizedBox(
      height: math.max(floor.height, height),
      child: Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [
          // The pill, drawn behind the words and the cross's target.
          Positioned.fill(
            child: Center(
              child: AnimatedContainer(
                duration: LedgerMotion.of(context).fastDuration,
                height: height,
                decoration: pill,
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(width: _pad),
              Text(
                upperCaseFor(words, Localizations.maybeLocaleOf(context)),
                semanticsLabel: words,
                maxLines: 1,
                style: so.textStyleIn(t.meta.medium, ink),
              ),
              RawTapTargetPadding(
                minSize:
                    tapTarget ??
                    so.tapTargetSize ??
                    Size(floor.height, floor.height),
                child: LedgerPressable(
                  onTap: onDeleted,
                  semanticLabel: '$remove $words',
                  borderRadius: BorderRadius.circular(_cross / 2),
                  child: SizedBox(
                    width: _cross,
                    height: _cross,
                    child: LedgerRoleGlyph(
                      RawGlyph.clear,
                      LucideIcons.x,
                      size: _glyph,
                      color: enabled ? t.textSecondary : t.textTertiary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // The pill's height, taller as its words grow.
  static double _pillOf(BuildContext context) => RawControlBox.grownHeight(
    context,
    _pill,
    context.ledgerTheme.meta.medium,
  );

  static const double _pill = 28;
  static const double _pad = LedgerSpacing.s12;
  static const double _cross = 20;
  static const double _glyph = 14;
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
