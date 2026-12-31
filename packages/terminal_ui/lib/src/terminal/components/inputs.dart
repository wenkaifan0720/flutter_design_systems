/// Fields for a password, a code, a number, a choice while typing, and tags.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid.dart';
import '../primitives/frame_edge.dart';
import '../primitives/list_open.dart';
import '../primitives/box.dart';
import '../primitives/control.dart';
import '../primitives/menu.dart';
import '../primitives/reveal.dart';
import '../primitives/spring.dart';
import '../primitives/words.dart';
import '../primitives/searching.dart';
import '../primitives/style_slots.dart';
import '../style.dart';
import '../theme.dart';
import '../localizations.dart';
import 'button.dart';
import 'chips.dart';
import 'pane.dart';
import 'text_field.dart';

/// A text field for a password, with a button that shows it.
///
/// ```dart
/// TermPasswordField(labelText: 'token', controller: token)
/// ```
class TermPasswordField extends StatelessWidget {
  /// A field for a password.
  const TermPasswordField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
    this.style,
  });

  /// Its style, over [TermComponentThemes.textField].
  ///
  /// Doesn't use `backgroundColor` and `alignment`.
  final TermStyle? style;

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// {@macro term.focusNode}
  final FocusNode? focusNode;

  /// The label, in the top of the frame.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Called with the text when Enter is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// {@macro term.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) => RawPasswordReveal(
    focusNode: focusNode,
    builder: (context, password) => TermTextField(
      controller: controller,
      focusNode: focusNode,
      labelText: labelText,
      hintText: hintText,
      helperText: helperText,
      errorText: errorText,
      label: label,
      hint: hint,
      helper: helper,
      error: error,
      onSubmitted: onSubmitted,
      enabled: enabled,
      autofocus: autofocus,
      autocorrect: false,
      obscureText: password.obscured,
      keyboardType: TextInputType.visiblePassword,
      style: style,
      autofillHints: const [AutofillHints.password],
      // The reveal is a toggle button: a button, selected while the
      // password shows, as IconButton(isSelected:) is.
      suffix: Semantics(
        label: password.toggleLabel,
        button: true,
        selected: !password.obscured,
        excludeSemantics: true,
        child: TermButton(
          label: Text(
            password.obscured
                ? TermLocalizations.of(context).showLabel
                : TermLocalizations.of(context).hideLabel,
          ),
          onPressed: enabled ? password.toggle : null,
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

/// A field for a code that was sent to the user, with a cell for each
/// character.
///
/// A phone can offer the code from its messages.
///
/// ```dart
/// TermOtpField(onCompleted: (code) => verify(code))
/// ```
class TermOtpField extends StatelessWidget {
  /// A field for a code of [length] characters.
  const TermOtpField({
    super.key,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onCompleted,
    this.autofocus = false,
    this.enabled = true,
    this.errorText,
    this.obscureText = false,
    this.semanticLabel,
    this.style,
  });

  /// Its style, over [TermComponentThemes.otpField]. `sideColor` is the colour
  /// of the brackets.
  ///
  /// Doesn't use `backgroundColor`, `padding` and `alignment`.
  final TermStyle? style;

  /// How many characters the code has.
  final int length;

  /// The code; null creates one. Dispose one that you give.
  final RawOtpController? controller;

  /// {@macro term.focusNode}
  final FocusNode? focusNode;

  /// Called with the new code.
  final ValueChanged<String>? onChanged;

  /// Called with the code when it is complete.
  final ValueChanged<String>? onCompleted;

  /// {@macro term.autofocus}
  final bool autofocus;

  /// Whether it can be used.
  final bool enabled;

  /// The error text under it.
  final String? errorText;

  /// Whether the characters are hidden.
  final bool obscureText;

  /// The name for a screen reader; null takes
  /// [TermLocalizations.oneTimeCodeLabel].
  final String? semanticLabel;

  // The code grows with the reader's text to twice its size, and never
  // past the width it is given: past that a six-character code runs off a
  // phone.
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final cells = length * 3 + (length.isEven ? 3 : 0);
      final whole = TermTheme.of(context).grid.cols(cells);
      final fits = box.hasBoundedWidth ? box.maxWidth / whole : 2.0;
      final code = MediaQuery.withClampedTextScaling(
        maxScaleFactor: math.max(1, math.min(2, fits)),
        child: Builder(builder: _code),
      );
      if (errorText == null) return code;
      // The note grows with the reader's text, as a field's does.
      final theme = TermTheme.of(context);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          code,
          Text(
            '${context.termGlyphs.cross} $errorText',
            semanticsLabel: errorText,
            style: theme.textStyle.copyWith(color: theme.danger),
          ),
        ],
      );
    },
  );

  Widget _code(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final stroke = termStrokeWidth(theme, grid);
    // The code is one line; what a tap reaches is the floor's height (two
    // lines under a finger), the cells in its middle.
    return TermTapTarget(
      alignment: AlignmentDirectional.centerStart,
      child: RawOtpField(
        mouseCursor: termStateCursor([
          style,
          TermTheme.of(context).components.otpField,
        ], standard: WidgetStateMouseCursor.textable),
        length: length,
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        onCompleted: onCompleted,
        autofocus: autofocus,
        enabled: enabled,
        isError: errorText != null,
        obscureText: obscureText,
        semanticLabel:
            semanticLabel ?? TermLocalizations.of(context).oneTimeCodeLabel,
        slotBuilder: (context, slot) {
          final focus = slot.active && slot.focused ? 1.0 : 0.0;
          final own = RawStyleOf(
            [style, theme.components.otpField],
            {
              if (slot.active && slot.focused) WidgetState.focused,
              if (!slot.enabled) WidgetState.disabled,
              if (slot.isError) WidgetState.error,
            },
          );
          // An error's or a turned-off slot's ink, under a plain line from
          // the app; a line that answers the state is the app's.
          final kept = termKeepsStateColor(own);
          final edge = kept && !slot.enabled
              ? theme.rule.withValues(alpha: 0.6)
              : kept && slot.isError
              ? theme.danger
              : Color.lerp(own.sideColor ?? theme.rule, theme.accent, focus)!;
          final shown = slot.filled
              ? (slot.obscured ? '*' : slot.character)
              : '';
          final side = termSideGiven(own);
          final box = termControlSize(own, Size(grid.cols(3), grid.lineHeight));
          return CustomPaint(
            // The cell the keys are in: its brackets heavy in the accent,
            // its caret the block; one line round it, as round the rest.
            painter: TermBracketPainter(
              brackets: theme.brackets.cell,
              glyphStyle: theme.textStyle,
              cursorShape: theme.cursor.shape,
              grid: grid,
              color: side == null || kept
                  ? edge
                  : Color.lerp(side.color, theme.accent, focus)!,
              stroke:
                  (side == null
                      ? stroke
                      : side.style == BorderStyle.none
                      ? 0
                      : side.width) *
                  (1 + focus),
              spansHeight: termSizes(own),
              outline: termOutlineOf(own),
              textDirection: Directionality.of(context),
            ),
            child: SizedBox(
              width: box.width,
              height: box.height,
              child: Center(
                child: slot.active && slot.focused && !slot.filled
                    ? ColoredBox(
                        color: theme.accent,
                        child: SizedBox(
                          width: grid.cellWidth,
                          height: grid.fontSize * 1.25,
                        ),
                      )
                    : Text(
                        shown,
                        style: theme.boldStyle
                            .merge(own.textStyle)
                            .copyWith(
                              color: slot.enabled
                                  ? own.foregroundColor ?? theme.foreground
                                  : theme.rule,
                            ),
                      ),
              ),
            ),
          );
        },
        layoutBuilder: (context, slots) {
          final half = length.isEven && length >= 6 ? length ~/ 2 : -1;
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, slot) in slots.indexed) ...[
                if (i == half)
                  SizedBox(
                    width: grid.cols(3),
                    height: grid.lineHeight,
                    child: Center(
                      child: ExcludeSemantics(
                        child: Text('-', style: theme.dimStyle),
                      ),
                    ),
                  ),
                slot,
              ],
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
      ..add(IntProperty('length', length))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

/// A whole number with a minus and a plus button.
///
/// ```dart
/// TermNumberField(
///   semanticLabel: 'replicas',
///   value: replicas,
///   min: 1,
///   max: 9,
///   onChanged: (v) => setState(() => replicas = v),
/// )
/// ```
class TermNumberField extends StatelessWidget {
  /// A number from [min] to [max].
  const TermNumberField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.min = 0,
    this.max = 99,
    this.step = 1,
    this.unit,
    this.style,
    this.errorText,
  });

  /// Its style, over [TermComponentThemes.iconButton]. It is that of the two
  /// buttons.
  final TermStyle? style;

  /// The number.
  final int value;

  /// Called with the new number; null disables it.
  final ValueChanged<int>? onChanged;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The least number.
  final int min;

  /// The greatest number.
  final int max;

  /// How much a button or an arrow key changes it.
  final int step;

  /// The unit after the number, such as "GB".
  final String? unit;

  /// The error text under it.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final l = RawWidgetsLocalizations.of(context);
    final change = onChanged;
    final wrong = errorText != null || RawInputDecorator.isErrorOf(context);
    final down = change != null && value > min
        ? () => change(math.max(min, value - step))
        : null;
    final up = change != null && value < max
        ? () => change(math.min(max, value + step))
        : null;
    String figure(int v) => l.formatDecimal(v);
    final shown = figure(value);
    final width = math.max(
      grid.widthOf(figure(min)),
      grid.widthOf(figure(max)),
    );
    // The keys are the pointer's: the number holds the keyboard and says
    // what they do, so they need no words of their own.
    Widget key(String glyph, VoidCallback? onPressed) => ExcludeSemantics(
      child: ExcludeFocus(
        child: TermIconButton(
          glyph: Text(glyph),
          semanticLabel: glyph,
          onPressed: onPressed,
          style: style,
        ),
      ),
    );
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        key('-', down),
        Semantics(
          label: semanticLabel,
          validationResult: wrong
              ? SemanticsValidationResult.invalid
              : SemanticsValidationResult.none,
          value: unit == null ? shown : '$shown $unit',
          increasedValue: up == null
              ? null
              : figure(math.min(max, value + step)),
          decreasedValue: down == null
              ? null
              : figure(math.max(min, value - step)),
          onIncrease: up,
          onDecrease: down,
          child: _TermNumberFocus(
            enabled: change != null,
            onStep: {
              LogicalKeyboardKey.arrowUp: up,
              LogicalKeyboardKey.arrowDown: down,
              LogicalKeyboardKey.home: change == null || value == min
                  ? null
                  : () => change(min),
              LogicalKeyboardKey.end: change == null || value == max
                  ? null
                  : () => change(max),
            },
            builder: (context, focus) => TermCursorCells(
              focus: focus,
              child: SizedBox(
                width: width + grid.cols(2),
                height: grid.lineHeight,
                child: Center(
                  child: Text(
                    shown,
                    textAlign: TextAlign.center,
                    style: theme.boldStyle
                        .merge(RawStyleOf([style], const {}).textStyle)
                        .copyWith(
                          color: TermCursorCells.textColorOf(
                            context,
                            change == null
                                ? theme.rule
                                : wrong
                                ? theme.danger
                                : theme.foreground,
                            focus,
                          ),
                        ),
                  ),
                ),
              ),
            ),
          ),
        ),
        key('+', up),
        // In error a `✗` in the danger colour a cell after it, outside the
        // cursor, as a checkbox's: the error still reads while it is focused.
        if (wrong) ...[
          SizedBox(width: grid.cellWidth),
          ExcludeSemantics(
            child: Text(
              context.termGlyphs.cross,
              style: theme.textStyle.copyWith(color: theme.danger),
            ),
          ),
        ],
        if (unit != null) ...[
          SizedBox(width: grid.cellWidth),
          // Where the line ends first (larger text on a phone), the unit is
          // cut with an ellipsis; the number and its keys stay whole.
          Flexible(
            child: ExcludeSemantics(
              child: Text(
                unit!,
                style: theme.dimStyle,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ],
    );
    final message = errorText;
    if (message == null) return row;
    // The note under the number, as a field's error and the code's.
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        row,
        Text(
          '${context.termGlyphs.cross} $message',
          semanticsLabel: message,
          style: theme.textStyle.copyWith(color: theme.danger),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('value', value))
      ..add(IntProperty('min', min))
      ..add(IntProperty('max', max))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

// The number's keyboard stop: Up, Down, Home and End run their [onStep]
// (null: nothing to do there), its focus shown on the keyboard's spring.
class _TermNumberFocus extends StatelessWidget {
  const _TermNumberFocus({
    required this.enabled,
    required this.onStep,
    required this.builder,
  });

  final bool enabled;
  final Map<LogicalKeyboardKey, VoidCallback?> onStep;
  final Widget Function(BuildContext context, double focus) builder;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: enabled,
    skipTraversal: !enabled,
    // The number's node says when the number holds the focus, so a screen
    // reader follows Tab onto it; the figures under it say nothing more.
    includeSemantics: true,
    onKeyEvent: (node, event) {
      if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
        return KeyEventResult.ignored;
      }
      if (!onStep.containsKey(event.logicalKey)) return KeyEventResult.ignored;
      onStep[event.logicalKey]?.call();
      return KeyEventResult.handled;
    },
    child: Builder(
      builder: (context) => TermStateSprings(
        pressed: false,
        focused: Focus.of(context).hasFocus,
        builder: (context, _, focus) =>
            ExcludeSemantics(child: builder(context, focus)),
      ),
    ),
  );
}

/// A text field with a list of options that match what is typed.
///
/// It filters [options], or asks your [search]. To choose from a short list
/// without typing, use a [TermSelect].
///
/// ```dart
/// TermCombobox<String>(
///   labelText: 'branch',
///   options: branches,
///   onSelected: (b) => setState(() => branch = b),
/// )
/// ```
class TermCombobox<T extends Object> extends StatelessWidget {
  /// A field with [options].
  const TermCombobox({
    super.key,
    required this.options,
    this.displayStringForOption,
    this.onSelected,
    this.value,
    this.isOptionEnabled,
    this.labelText,
    this.hintText,
    this.helperText,
    this.label,
    this.hint,
    this.helper,
    this.prompt,
    this.emptyText,
    this.search,
    this.debounceDuration,
    this.loadingText,
    this.searchFailedText,
    this.retryText,
    this.controller,
    this.focusNode,
    this.style,
    this.errorText,
  });

  /// Its style, over [TermComponentThemes.textField]. The rows of the list take
  /// [TermComponentThemes.menu].
  ///
  /// Doesn't use `backgroundColor` and `alignment`.
  final TermStyle? style;

  /// The options, for a field without [search].
  final List<T> options;

  /// Finds the options for the typed text, such as on a server.
  final RawOptionSearch<T>? search;

  /// How long the typing must stop before [search] is called; null calls it
  /// after every change.
  final Duration? debounceDuration;

  /// Shown while [search] runs; null takes [TermLocalizations.searchingLabel].
  final String? loadingText;

  /// Shown when [search] fails; null takes
  /// [TermLocalizations.searchFailedLabel].
  final String? searchFailedText;

  /// The label of the row that searches again; null takes
  /// [TermLocalizations.retryLabel].
  final String? retryText;

  /// The text of an option; null takes its `toString`.
  final String Function(T option)? displayStringForOption;

  /// Called with the option that is chosen.
  final ValueChanged<T>? onSelected;

  /// The chosen option; null for none.
  final T? value;

  /// Whether an option can be chosen; null allows all.
  final bool Function(T option)? isOptionEnabled;

  /// The label, in the top of the frame.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// What is before the text, such as an icon.
  final Widget? prompt;

  /// Shown when nothing matches; null takes [TermLocalizations.noMatchLabel].
  final String? emptyText;

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// {@macro term.focusNode}
  final FocusNode? focusNode;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final show = displayStringForOption ?? (T option) => '$option';
    // The list goes over a field with too little room under it, as a
    // select's does: its frame and the lines of a failed search, or four
    // options.
    return TermListSide(
      wanted: grid.lines(6),
      builder: (context, above, watch) =>
          _combobox(theme, grid, show, above, watch),
    );
  }

  Widget _combobox(
    TermThemeData theme,
    TermGrid grid,
    String Function(T) show,
    bool above,
    Widget Function(TextEditingController, FocusNode, Widget) watch,
  ) => RawCombobox<T>(
    optionsViewOpenDirection: above
        ? OptionsViewOpenDirection.up
        : OptionsViewOpenDirection.down,
    options: options,
    search: search,
    debounceDuration: debounceDuration,
    loadingBuilder: (context) => TermSearching(
      text: loadingText ?? TermLocalizations.of(context).searchingLabel,
    ),
    errorBuilder: (context, error) => TermSearchFailed(
      error: error,
      text: searchFailedText ?? TermLocalizations.of(context).searchFailedLabel,
      retryText: retryText ?? TermLocalizations.of(context).retryLabel,
    ),
    displayStringForOption: show,
    onSelected: onSelected,
    value: value,
    isOptionEnabled: isOptionEnabled,
    // One row is current, the pointer's or the keys': it takes the accent,
    // and the cursor once a key has moved it.
    highlightFollowsPointer: true,
    focusedByKeysOnly: true,
    controller: controller,
    focusNode: focusNode,
    semanticLabel: labelText ?? termTextOf(label),
    optionsMaxHeight: grid.lines(8),
    // While its list is up, the field stands on the list's ground, and its
    // input says the list is expanded.
    fieldBuilder: (context, field) => watch(
      field.controller,
      field.focusNode,
      TermListOpen(
        open: field.isOpen,
        child: TermTextField(
          controller: field.controller,
          focusNode: field.focusNode,
          labelText: labelText,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          prompt: prompt,
          label: label,
          hint: hint,
          helper: helper,
          autocorrect: false,
          style: style,
          // As a select's: a list opens from it.
          suffix: Builder(
            builder: (context) => ExcludeSemantics(
              child: Text(
                context.termGlyphs.dropdown,
                style: theme.textStyle.copyWith(color: theme.accent),
              ),
            ),
          ),
          // Return takes the lit option and keeps the focus: no
          // onSubmitted, whose restarted input would take no more typing in
          // a browser.
          onEditingComplete: field.submit,
        ),
      ),
    ),
    optionBuilder: (context, option, states) =>
        TermMenuRow(label: Text(show(option)), states: states),
    // As wide as its field: the field's width is the list's most, and a
    // pane left to itself takes whole cells, short of the field's edge.
    motion: _listMotion(theme),
    surfaceBuilder: (context, list) => TermOnFieldEdge(
      side: RawCombobox.sideOf(context),
      hasWords: (helperText ?? errorText ?? helper) != null,
      list: TermReveal(
        presence: RawCombobox.animationOf(context),
        above: RawCombobox.sideOf(context) == RawPopoverSide.above,
        child: SizedBox(
          width: double.infinity,
          child: TermPane(
            raised: true,
            focused: true,
            // The rows' own cell is all the room: their words stand in the
            // column of the field's, and the keys' block a cell before them.
            padding: EdgeInsets.zero,
            child: list,
          ),
        ),
      ),
    ),
    emptyBuilder: (context) => Padding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: grid.cellWidth),
      child: Text(
        emptyText ?? TermLocalizations.of(context).noMatchLabel,
        style: theme.dimStyle,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('options', options.length))
      ..add(
        ObjectFlagProperty<bool Function(T)>.has(
          'isOptionEnabled',
          isOptionEnabled,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

/// A text field that collects several values as tags.
///
/// Enter or a comma adds a tag, Backspace in an empty field removes the last
/// one. With [onCreate] one can add values that aren't in [options].
///
/// ```dart
/// TermTagInput<String>(
///   labelText: 'regions',
///   values: regions,
///   options: allRegions,
///   onChanged: (v) => setState(() => regions = v),
/// )
/// ```
class TermTagInput<T extends Object> extends StatelessWidget {
  /// A field with the tags [values].
  const TermTagInput({
    super.key,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.displayStringForOption,
    this.isOptionEnabled,
    this.onCreate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.label,
    this.hint,
    this.helper,
    this.maxTags,
    this.search,
    this.debounceDuration,
    this.loadingText,
    this.searchFailedText,
    this.retryText,
    this.style,
    this.errorText,
  });

  /// Finds the options for the typed text, such as on a server.
  final RawOptionSearch<T>? search;

  /// How long the typing must stop before [search] is called; null calls it
  /// after every change.
  final Duration? debounceDuration;

  /// Shown while [search] runs; null takes [TermLocalizations.searchingLabel].
  final String? loadingText;

  /// Shown when [search] fails; null takes
  /// [TermLocalizations.searchFailedLabel].
  final String? searchFailedText;

  /// The label of the row that searches again; null takes
  /// [TermLocalizations.retryLabel].
  final String? retryText;

  /// Its style, over [TermComponentThemes.textField]. The tags take
  /// [TermComponentThemes.tag], the rows of the list
  /// [TermComponentThemes.menu].
  ///
  /// Doesn't use `backgroundColor`.
  final TermStyle? style;

  /// The values.
  final List<T> values;

  /// Called with the new values.
  final ValueChanged<List<T>> onChanged;

  /// The options, for a field without [search].
  final List<T> options;

  /// The text of a value; null takes its `toString`.
  final String Function(T value)? displayStringForOption;

  /// Whether an option can be chosen; null allows all.
  final bool Function(T option)? isOptionEnabled;

  /// Makes a value from a text that isn't among the options; null allows only
  /// [options].
  final T? Function(String text)? onCreate;

  /// The label, in the top of the frame.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The greatest number of tags; null has no limit.
  final int? maxTags;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid;
    final show = displayStringForOption ?? (T value) => '$value';
    // While its list is up, the frame stands on the list's ground.
    return TermListUp(
      builder: (context, up, mark) => TermListOpen(
        open: up,
        child: _tagInput(context.termTheme, grid, show, mark),
      ),
    );
  }

  Widget _tagInput(
    TermThemeData theme,
    TermGrid grid,
    String Function(T) show,
    Widget Function(Widget list) mark,
  ) => RawTagInput<T>(
    values: values,
    onChanged: onChanged,
    options: options,
    search: search,
    debounceDuration: debounceDuration,
    loadingBuilder: (context) => TermSearching(
      text: loadingText ?? TermLocalizations.of(context).searchingLabel,
    ),
    errorBuilder: (context, error) => TermSearchFailed(
      error: error,
      text: searchFailedText ?? TermLocalizations.of(context).searchFailedLabel,
      retryText: retryText ?? TermLocalizations.of(context).retryLabel,
    ),
    displayStringForOption: show,
    isOptionEnabled: isOptionEnabled,
    // One row is current, the pointer's or the keys': it takes the accent,
    // and the cursor once a key has moved it.
    highlightFollowsPointer: true,
    focusedByKeysOnly: true,
    onCreate: onCreate,
    maxTags: maxTags,
    semanticLabel: labelText ?? termTextOf(label),
    optionsMaxHeight: grid.lines(8),
    // Its input says whether the list is expanded.
    fieldBuilder: (context, field) => TermListOpen(
      open: field.isOpen,
      child: TermTextField(
        controller: field.controller,
        focusNode: field.focusNode,
        labelText: labelText,
        hintText: hintText,
        hint: hint,
        // Read on the words' node, as the label is; the frame draws both.
        helperText: helperText,
        errorText: errorText,
        autocorrect: false,
        style: style,
        framed: false,
        // Return adds a tag and keeps the focus for the next: no
        // onSubmitted, whose restarted input would take no more typing in a
        // browser.
        onEditingComplete: field.submit,
      ),
    ),
    optionBuilder: (context, option, states) =>
        TermMenuRow(label: Text(show(option)), states: states),
    tagBuilder: (context, value, tag) => TermTag(
      label: Text(show(value)),
      focused: tag.focused,
      onDeleted: tag.onDeleted,
    ),
    // On whole cells, as its frame is: the frame round the tags and the
    // words is the field the list hangs from.
    motion: _listMotion(theme),
    surfaceBuilder: (context, list) => mark(
      TermOnFieldEdge(
        side: RawCombobox.sideOf(context),
        hasWords: (helperText ?? errorText ?? helper) != null,
        list: TermReveal(
          presence: RawCombobox.animationOf(context),
          above: RawCombobox.sideOf(context) == RawPopoverSide.above,
          child: TermPane(
            raised: true,
            focused: true,
            // The rows' own cell is all the room, as in a combobox's list.
            padding: EdgeInsets.zero,
            child: list,
          ),
        ),
      ),
    ),
    // One frame round the tags and the words typed after them, the label
    // cut into its top line and the help into its bottom, as a field's;
    // heavy in the accent while the words have the keyboard.
    layoutBuilder: (context, tags, field) => _TagFrame(
      label: labelText ?? termTextOf(label),
      helper: helperText ?? termTextOf(helper),
      error: errorText,
      wrong: errorText != null || RawInputDecorator.isErrorOf(context),
      labelWidget: labelText == null && termTextOf(label) == null
          ? label
          : null,
      helperWidget: helperText == null && termTextOf(helper) == null
          ? helper
          : null,
      style: RawStyleOf(
        [style, TermTheme.of(context).components.textField],
        {
          if (errorText != null || RawInputDecorator.isErrorOf(context))
            WidgetState.error,
        },
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (tags.isNotEmpty)
            RawChipGroup(
              spacing: grid.cellWidth,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: tags,
            ),
          field,
        ],
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('values', values.length))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

/// The frame around the tags and the text.
class _TagFrame extends StatefulWidget {
  const _TagFrame({
    required this.label,
    required this.helper,
    this.labelWidget,
    this.helperWidget,
    this.error,
    this.wrong = false,
    required this.style,
    required this.child,
  });

  final String? label;
  final String? helper;

  // The error, after a `✗` in the help's place, and whether the frame is in
  // error (its own, or a field's round it): the line in the danger colour.
  final String? error;
  final bool wrong;

  // A label or help that is a widget with no words: the label laid out in
  // the top line, the line cut round it; the help under the frame.
  final Widget? labelWidget;
  final Widget? helperWidget;

  // The field's style at rest: its edge, outline, side, size and padding.
  final RawStyleOf style;
  final Widget child;

  @override
  State<_TagFrame> createState() => _TagFrameState();
}

class _TagFrameState extends State<_TagFrame> {
  bool _focused = false;
  final _labelWidth = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    _labelWidth.addListener(_relayout);
  }

  void _relayout() => SchedulerBinding.instance.addPostFrameCallback((_) {
    if (mounted) setState(() {});
  });

  @override
  void dispose() {
    _labelWidth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final cw = grid.cellWidth;
    final lh = grid.lineHeight;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth.isFinite
              ? grid.cols(grid.colsIn(constraints.maxWidth))
              : grid.cols(40);
          final room = math.max(0.0, width - cw * 4);
          final label = widget.label == null
              ? null
              : grid.fit(widget.label!, room);
          final error = widget.error;
          final helper = error == null
              ? widget.helper
              : '${context.termGlyphs.cross} $error';
          final noteStyle = error == null
              ? theme.dimStyle
              : theme.textStyle.copyWith(color: theme.danger);
          // The help in the bottom line, where it fits there.
          final inLine = helper != null && grid.widthOf(helper) <= room
              ? helper
              : null;
          TermGap gap(String text) => (
            start: cw * 1.5,
            end: math.min(
              cw * 2 + grid.widthOf(text) + cw / 2,
              width - cw * 1.5,
            ),
          );
          Widget words(String text, TextStyle style) => SizedBox(
            height: lh,
            child: ExcludeSemantics(
              child: Text(
                text,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            ),
          );
          final frame = TermSpring(
            target: _focused ? 1 : 0,
            token: context.termTheme.motion.move,
            focus: true,
            builder: (context, t, child) => Stack(
              children: [
                // While the list is up, the field stands on its ground out
                // to where the list's frame has its outer edge, so the two
                // read as one block, edge on edge; its frame stays drawn on
                // it.
                if (TermListOpen.of(context))
                  Positioned(
                    left: termRaisedEdge(grid, termStrokeWidth(theme, grid)),
                    right: termRaisedEdge(grid, termStrokeWidth(theme, grid)),
                    top: lh / 2,
                    bottom: lh / 2,
                    child: termFrameBackground(
                      theme.surface,
                      rounded: theme.box.isRounded,
                      grid: grid,
                      inset: termRaisedEdge(grid, termStrokeWidth(theme, grid)),
                      outline: termOutlineOf(widget.style),
                    ),
                  ),
                CustomPaint(
                  painter: TermFramePainter(
                    box: theme.box,
                    glyphStyle: theme.textStyle,
                    grid: grid,
                    color:
                        termSideGiven(widget.style)?.color ??
                        widget.style.sideColor ??
                        (widget.wrong
                            ? theme.danger
                            : Color.lerp(
                                theme.rule,
                                theme.accent,
                                t.clamp(0, 1),
                              )!),
                    stroke:
                        termSideOf(
                          widget.style,
                          theme.rule,
                          termStrokeWidth(theme, grid),
                        ).width *
                        (1 + t.clamp(0.0, 1.0)),
                    outline: termOutlineOf(widget.style),
                    topGaps: [
                      if (label != null) gap(label),
                      if (label == null &&
                          widget.labelWidget != null &&
                          _labelWidth.value > 0)
                        (
                          start: cw * 1.5,
                          end: math.min(
                            cw * 2.5 + _labelWidth.value,
                            width - cw * 1.5,
                          ),
                        ),
                    ],
                    bottomGaps: [if (inLine != null) gap(inLine)],
                    textDirection: Directionality.of(context),
                  ),
                  child: child,
                ),
              ],
            ),
            child: termSized(
              widget.style,
              SizedBox(
                width: width,
                child: Stack(
                  children: [
                    Padding(
                      padding:
                          widget.style.padding(Directionality.of(context)) ??
                          EdgeInsets.symmetric(
                            horizontal: cw * 2,
                            vertical: lh,
                          ),
                      child: widget.child,
                    ),
                    if (label != null)
                      PositionedDirectional(
                        top: 0,
                        start: cw * 2,
                        end: cw * 2,
                        child: words(label, theme.textStyle),
                      ),
                    if (label == null && widget.labelWidget != null)
                      PositionedDirectional(
                        top: 0,
                        start: cw * 2,
                        end: cw * 2,
                        height: lh,
                        child: ExcludeSemantics(
                          child: ClipRect(
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: TermReportWidth(
                                width: _labelWidth,
                                child: termLabel(
                                  context,
                                  widget.labelWidget!,
                                  style: theme.textStyle,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (inLine != null)
                      PositionedDirectional(
                        bottom: 0,
                        start: cw * 2,
                        end: cw * 2,
                        child: words(inLine, noteStyle),
                      ),
                  ],
                ),
              ),
            ),
          );
          return Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: 1,
            widthFactor: termSizes(widget.style) ? 1 : null,
            child:
                (helper == null || inLine != null) &&
                    (widget.helperWidget == null || error != null)
                ? frame
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      frame,
                      Padding(
                        padding: EdgeInsetsDirectional.symmetric(
                          horizontal: cw * 2,
                        ),
                        child: termLabel(
                          context,
                          error == null
                              ? widget.helperWidget ?? Text(helper!)
                              : Text(helper!),
                          style: noteStyle,
                        ),
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }
}

// As the list of a TermSelect.
RawMotion _listMotion(TermThemeData theme) => RawMotion.spring(
  dampingRatio: theme.motion.reveal.dampingRatio,
  stiffness: theme.motion.reveal.stiffness,
);
