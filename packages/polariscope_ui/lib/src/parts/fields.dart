import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../icons.dart';
import '../material/moulding.dart';
import '../material/relief.dart';
import '../material/surface.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'button.dart';
import 'common.dart';
import 'field.dart';
import 'field_rows.dart';
import 'kit.dart';

/// A text field for a number, with buttons for less and more.
///
/// The up and down arrow keys change it by [step], Page Up and Page Down by
/// [pageStep].
///
/// ```dart
/// PolariscopeNumberField(
///   label: 'Hours',
///   value: hours,
///   min: 0,
///   max: 24,
///   step: 0.5,
///   fractionDigits: 1,
///   onChanged: (v) => setState(() => hours = v),
/// )
/// ```
///
/// {@category Inputs}
class PolariscopeNumberField extends StatelessWidget {
  /// A number from [min] to [max], at [value].
  const PolariscopeNumberField({
    super.key,
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.step = 1,
    this.pageStep,
    this.fractionDigits,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.style,
  });

  /// The number; null while the field is empty.
  final double? value;

  /// Called with the new number, or null when the field is cleared; null
  /// disables it.
  final ValueChanged<double?>? onChanged;

  /// The lowest number.
  final double? min;

  /// The highest number.
  final double? max;

  /// How much a button or an arrow key changes it.
  final double step;

  /// How much Page Up and Page Down change it; ten times [step] when null.
  final double? pageStep;

  /// The most decimals of a number; as many as [step] has when null.
  final int? fractionDigits;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The label above it.
  final String? label;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it; null when there is no error.
  final String? errorText;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// Writes a number for a screen reader.
  final String Function(double value)? semanticFormatterCallback;

  /// Its style, over [PolariscopeThemeData.numberFieldStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle`, `borderRadius` and
  /// `minimumSize`, and [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `minimumSize` sets the height.
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).numberFieldStyle],
    _build,
    ground: DressedGround.window,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final look = RawStyleOf([style, theme.numberFieldStyle], const {});
    final room = fieldRoom(theme.density);
    final enabled = onChanged != null;
    // The number's node, for a tap on the box round it.
    FocusNode? line;
    final error = errorText != null;
    return PolariscopeField(
      labelText: label,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      child: RawNumberField(
        value: value,
        onChanged: onChanged,
        min: min,
        max: max,
        step: step,
        pageStep: pageStep,
        fractionDigits: fractionDigits,
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel ?? label,
        semanticFormatterCallback: semanticFormatterCallback,
        fieldBuilder: (context, field) {
          line = field.focusNode;
          return PaneText(
            controller: field.controller,
            focusNode: field.focusNode,
            keyboardType: field.keyboardType,
            inputFormatters: field.inputFormatters,
            onEditingComplete: field.onEditingComplete,
            hintText: hintText,
            enabled: enabled,
          );
        },
        buttonBuilder: (context, button) => FieldKey(
          icon: PolariscopeIcon(
            button.isIncrement ? PolariscopeIcons.plus : PolariscopeIcons.minus,
          ),
          states: button.states,
        ),
        layoutBuilder: (context, field, decrement, increment) => MouseRegion(
          cursor: enabled ? SystemMouseCursors.text : MouseCursor.defer,
          // A tap beside, over or under the number is the number's.
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: enabled ? () => line?.requestFocus() : null,
            child: FocusWithin(
              typing: true,
              builder: (context, focused) => FieldWindow(
                kind: PolariscopeNumberField,
                focused: focused,
                typing: true,
                enabled: enabled,
                error: error,
                minHeight: oneLineField(context, look),
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    error ? kFieldNotchRoom : 14,
                    0,
                    8,
                    0,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        // The room over and under the number is its own: the keys
                        // are as high as the window lets them.
                        child: Padding(
                          // Its line is 2 higher than a text field's, about the same
                          // middle.
                          padding: EdgeInsets.symmetric(
                            vertical: math.max(0, room - 2),
                          ),
                          child: field,
                        ),
                      ),
                      const Gap(8),
                      decrement,
                      const Gap(4),
                      increment,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A field for a one-time code, with a place for each character.
///
/// A phone can fill in the code from a message.
///
/// {@category Inputs}
class PolariscopeOtpField extends StatelessWidget {
  /// A code of [length] characters.
  const PolariscopeOtpField({
    super.key,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onCompleted,
    this.label,
    this.helperText,
    this.errorText,
    this.obscureText = false,
    this.enabled = true,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
  });

  /// The number of characters.
  final int length;

  /// The controller of the code; null creates one.
  final RawOtpController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Called when the code changes.
  final ValueChanged<String>? onChanged;

  /// Called with the code when it is complete.
  final ValueChanged<String>? onCompleted;

  /// The label above it.
  final String? label;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether the characters are hidden.
  final bool obscureText;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// Its style, over [PolariscopeThemeData.otpFieldStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle`, `borderRadius` and
  /// `minimumSize`, and [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `minimumSize` sets the height.
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).otpFieldStyle],
    _build,
    ground: DressedGround.window,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final error = errorText != null;
    final scaler = MediaQuery.textScalerOf(context);
    final tall = math.max(
      heightOf(
        context,
        RawStyleOf([this.style, theme.otpFieldStyle], const {}),
        52,
      ),
      scaler.scale(22) + 24,
    );
    final cellWide = math.max(36.0, scaler.scale(20) + 18);
    final style = theme.textTheme.title.copyWith(
      color: enabled ? c.ink : c.annealedInk,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return PolariscopeField(
      labelText: label,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      child: LayoutBuilder(
        builder: (context, box) {
          // The cells narrow, never past a glyph's room, to fit the width.
          final room =
              box.maxWidth - (error ? kFieldNotchRoom : 8) - 8 - (length - 1);
          final cell = math.max(
            scaler.scale(20) * 0.8,
            math.min(cellWide, room / length),
          );
          // The cells start under the label; a tap on the rest of the row
          // reaches them, as a screen reader outlines the whole row.
          return RawTapTargetPadding(
            minSize: Size(box.maxWidth, 0),
            alignment: AlignmentDirectional.centerStart,
            child: FocusWithin(
              typing: true,
              builder: (context, focused) => FieldWindow(
                kind: PolariscopeOtpField,
                focused: focused,
                typing: true,
                enabled: enabled,
                error: error,
                minHeight: tall,
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    error ? kFieldNotchRoom : 8,
                    0,
                    8,
                    0,
                  ),
                  child: RawOtpField(
                    length: length,
                    controller: controller,
                    focusNode: focusNode,
                    onChanged: onChanged,
                    onCompleted: onCompleted,
                    enabled: enabled,
                    isError: error,
                    obscureText: obscureText,
                    autofocus: autofocus,
                    semanticLabel: semanticLabel ?? label,
                    textDirection: TextDirection.ltr,
                    layoutBuilder: (context, slots) => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < slots.length; i++) ...[
                          // The rules say how many characters the code
                          // takes: faint ink, not the hairline rule.
                          if (i > 0)
                            _CellRule(height: cell * 0.7, color: c.inkFaint),
                          slots[i],
                        ],
                      ],
                    ),
                    slotBuilder: (context, slot) => SizedBox(
                      width: cell,
                      height: tall,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          ReliefText(
                            slot.obscured && slot.filled ? '•' : slot.character,
                            style: style,
                          ),
                          if (slot.active && slot.focused && !slot.filled)
                            Container(
                              width: 2,
                              height: cell * 0.6,
                              color: c.ink,
                            ),
                          if (slot.active && slot.focused && slot.filled)
                            Positioned(
                              left: 8,
                              right: 8,
                              bottom: 10,
                              child: Container(height: 2, color: c.ink),
                            ),
                        ],
                      ),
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

class _CellRule extends StatelessWidget {
  const _CellRule({required this.height, required this.color});

  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: height, color: color);
}

/// A text field for several values, each shown as a tag.
///
/// Enter or one of the [separators] ends a tag. Backspace in the empty field
/// goes to the last one.
///
/// {@category Inputs}
class PolariscopeTagInput<T extends Object> extends StatelessWidget {
  /// A field with [values].
  const PolariscopeTagInput({
    super.key,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.displayStringForOption = _words,
    this.onCreate,
    this.maxTags,
    this.separators = const [','],
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.style,
  });

  static String _words(Object option) => option.toString();

  /// The tags.
  final List<T> values;

  /// Called with the new list of tags.
  final ValueChanged<List<T>> onChanged;

  /// The options that are suggested while the user types.
  final Iterable<T> options;

  /// The text of a tag or an option.
  final String Function(T value) displayStringForOption;

  /// Makes a tag of the typed text. When null, only [options] can be chosen.
  final T? Function(String text)? onCreate;

  /// The most tags it holds.
  final int? maxTags;

  /// The characters that end a tag, besides Enter.
  final List<String> separators;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? label;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether it can be used.
  final bool enabled;

  /// Its style, over [PolariscopeThemeData.tagInputStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle`, `borderRadius` and
  /// `minimumSize`, and [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `minimumSize` sets the height.
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).tagInputStyle],
    _build,
    ground: DressedGround.window,
  );

  Widget _build(BuildContext context) {
    final look = RawStyleOf([
      style,
      PolariscopeTheme.of(context).tagInputStyle,
    ], const {});
    final error = errorText != null;
    return PolariscopeField(
      labelText: label,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      child: IgnorePointer(
        ignoring: !enabled,
        child: RawTagInput<T>(
          highlightFollowsPointer: true,
          focusedByKeysOnly: true,
          values: values,
          onChanged: onChanged,
          options: options,
          displayStringForOption: displayStringForOption,
          onCreate: onCreate,
          maxTags: maxTags,
          separators: separators,
          controller: controller,
          focusNode: focusNode,
          semanticLabel: label,
          fieldBuilder: (context, field) => RawTapTargetPadding(
            alignment: AlignmentDirectional.centerStart,
            child: PaneText(
              controller: field.controller,
              focusNode: field.focusNode,
              hintText: values.isEmpty ? hintText : null,
              enabled: enabled,
              onEditingComplete: field.submit,
            ),
          ),
          tagBuilder: (context, value, tag) => tag.withRemoveTarget(
            _Tag(
              label: displayStringForOption(value),
              focused: tag.focused,
              enabled: enabled,
              onDeleted: tag.onDeleted,
            ),
          ),
          optionBuilder: (context, option, states) => PolariscopeMenuItem(
            label: displayStringForOption(option),
            states: states,
          ),
          motion: const RawMotion.spring(dampingRatio: 1, stiffness: 1400),
          surfaceBuilder: (context, list) => Padding(
            // On both sides: the list may open upwards.
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: AppContent(
              child: PolariscopeMenuSurface(
                animation: RawCombobox.animationOf(context),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: PolariscopeFieldRows(child: list),
                ),
              ),
            ),
          ),
          layoutBuilder: (context, tags, field) => FocusWithin(
            typing: true,
            builder: (context, focused) => FieldWindow(
              kind: PolariscopeTagInput,
              minHeight: oneLineField(context, look),
              focused: focused,
              typing: true,
              enabled: enabled,
              error: error,
              child: Padding(
                // The line's box is 2 taller than a tag and the window's room 1
                // less each side, so a finger reaches the line at
                // Polariscope's floor and the field stays a text field's height.
                padding: EdgeInsetsDirectional.fromSTEB(
                  error ? kFieldNotchRoom : 10,
                  7,
                  10,
                  7,
                ),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ...tags,
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        // The hint of an empty field has the whole line.
                        minWidth: tags.isEmpty ? double.infinity : 96,
                        minHeight: oneLineField(context, look) - 14,
                      ),
                      child: IntrinsicWidth(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(start: 4),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            widthFactor: 1,
                            child: field,
                          ),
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

class _Tag extends StatelessWidget {
  const _Tag({
    required this.label,
    required this.focused,
    required this.enabled,
    required this.onDeleted,
  });

  final String label;
  final bool focused;
  final bool enabled;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final ink = enabled ? c.ink : c.annealedInk;
    final scaler = MediaQuery.textScalerOf(context);
    final h = math.max(30.0, scaler.scale(14) + 14);
    return SizedBox(
      height: h,
      child: Moulding(
        mould: Mould(
          ground: groundOf(context),
          radius: roundEnd(theme, h / 2),
          residual: 0.6,
        ),
        focused: focused,
        enabled: enabled,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: ReliefText(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.label.copyWith(
                    color: ink,
                    fontSize: 14,
                  ),
                ),
              ),
              const Gap(2),
              // The screen reader removes a tag with its action: the cross
              // is for the pointer alone.
              MouseRegion(
                cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTap: enabled ? onDeleted : null,
                  child: SizedBox.square(
                    dimension: h - 6,
                    child: Center(
                      child: PolariscopeIcon(
                        PolariscopeIcons.close,
                        size: 14,
                        color: enabled ? c.inkSoft : c.annealedInk,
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

/// A place to choose files, with a button and a list of the chosen [files].
///
/// It doesn't open a file picker and doesn't take a drop by itself. Open the
/// picker in [onPressed]; for a drop, use a package and set [dragging].
///
/// {@category Inputs}
class PolariscopeFileUpload extends StatelessWidget {
  /// A place for files, with a button labelled [buttonLabel].
  const PolariscopeFileUpload({
    super.key,
    required this.onPressed,
    required this.buttonLabel,
    this.files = const [],
    this.onRemoved,
    this.label,
    this.message,
    this.helperText,
    this.errorText,
    this.dragging = false,
    this.style,
  });

  /// Called when the button is pressed, to open a file picker; null disables
  /// it.
  final VoidCallback? onPressed;

  /// The label of the button.
  final String buttonLabel;

  /// The names of the chosen files.
  final List<String> files;

  /// Called with the index of the file to remove; null shows no remove buttons.
  final ValueChanged<int>? onRemoved;

  /// The label above it.
  final String? label;

  /// A text beside the button, such as "PDF or PNG, up to 10 MB".
  final String? message;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether a dragged file is over it.
  final bool dragging;

  /// Its style, over [PolariscopeThemeData.fileUploadStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle`, `sideColor` and
  /// `borderRadius`, and [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).fileUploadStyle],
    _build,
    ground: DressedGround.window,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final enabled = onPressed != null;
    final error = errorText != null;
    final remove = RawWidgetsLocalizations.of(context).deleteButtonTooltip;
    return PolariscopeField(
      labelText: label,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      child: Semantics(
        container: true,
        label: label,
        child: FieldWindow(
          kind: PolariscopeFileUpload,
          // A dragged file over it lights it as focus does, from a pointer
          // as much as from a key.
          focused: dragging && enabled,
          typing: dragging && enabled,
          enabled: enabled,
          error: error,
          minHeight: 96,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              error ? kFieldNotchRoom : 16,
              16,
              16,
              16,
            ),
            // Centred down the well's least height, so a well with no files
            // has no empty band under its key.
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    PolariscopeIcon(
                      PolariscopeIcons.upload,
                      size: 22,
                      color: enabled ? c.inkSoft : c.annealedInk,
                    ),
                    if (message != null)
                      ReliefText(
                        message!,
                        style: theme.textTheme.small.copyWith(
                          color: enabled ? c.inkSoft : c.annealedInk,
                        ),
                      ),
                    PolariscopeButton(
                      onPressed: onPressed,
                      icon: const PolariscopeIcon(PolariscopeIcons.plus),
                      child: Text(buttonLabel),
                    ),
                  ],
                ),
                for (var i = 0; i < files.length; i++) ...[
                  if (i == 0)
                    const Gap(12)
                  else
                    Container(height: 1, color: c.rule),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 40),
                    child: Row(
                      children: [
                        Expanded(
                          child: ReliefText(
                            files[i],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.body.copyWith(color: c.ink),
                          ),
                        ),
                        if (onRemoved != null)
                          RawButton(
                            onPressed: () => onRemoved!(i),
                            semanticLabel: '$remove ${files[i]}',
                            builder: (context, states, _) =>
                                RawTapTargetPadding(
                                  child: FieldKey(
                                    icon: const PolariscopeIcon(
                                      PolariscopeIcons.close,
                                    ),
                                    states: states,
                                  ),
                                ),
                          ),
                      ],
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
}

/// A rating with stars, to choose or only to show.
///
/// A press, a drag or the arrow keys set it. With [readOnly] it can't be
/// changed.
///
/// {@category Inputs}
class PolariscopeRating extends StatelessWidget {
  /// A rating of [value] out of [count] stars.
  const PolariscopeRating({
    super.key,
    required this.value,
    required this.onChanged,
    this.count = 5,
    this.allowHalf = false,
    this.readOnly = false,
    this.size = 28,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The number of filled stars. A part of a star is shown too, such as for an
  /// average.
  final double value;

  /// Called with the new rating; null disables it.
  final ValueChanged<double>? onChanged;

  /// The number of stars.
  final int count;

  /// Whether half stars can be given.
  final bool allowHalf;

  /// Whether it only shows [value].
  final bool readOnly;

  /// The width of a star.
  final double size;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [PolariscopeThemeData.ratingStyle].
  ///
  /// Uses `backgroundColor`, and [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `backgroundColor` is the colour of the stars.
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).ratingStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final c = PolariscopeTheme.of(context).colors;
    final enabled = onChanged != null && !readOnly;
    return FocusWithin(
      builder: (context, focused) => RawRating(
        value: value,
        onChanged: onChanged,
        itemCount: count,
        allowHalf: allowHalf,
        readOnly: readOnly,
        semanticLabel: semanticLabel,
        focusNode: focusNode,
        autofocus: autofocus,
        layoutBuilder: (context, items) {
          final row = Row(mainAxisSize: MainAxisSize.min, children: items);
          if (readOnly) return row;
          // A rating that can change is a strip of plastic the stars are
          // printed on: it takes the press and the focus.
          return Moulding(
            kind: PolariscopeRating,
            mould: Mould(
              ground: onChanged == null ? c.annealed : groundOf(context),
              radius: roundEnd(PolariscopeTheme.of(context), size / 2 + 6),
              residual: 0.5,
              annealed: onChanged == null,
            ),
            focused: focused,
            enabled: enabled,
            child: Padding(padding: const EdgeInsets.all(6), child: row),
          );
        },
        itemBuilder: (context, item) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: CustomPaint(
            size: Size.square(size),
            painter: _StarPainter(
              fill: item.fill,
              ink: onChanged == null && !readOnly ? c.annealedInk : c.key,
              outline: onChanged == null && !readOnly
                  ? c.annealedInk
                  : c.inkSoft,
              preview: item.isPreview,
              rtl: Directionality.of(context) == TextDirection.rtl,
            ),
          ),
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  _StarPainter({
    required this.fill,
    required this.ink,
    required this.outline,
    required this.preview,
    required this.rtl,
  });

  final double fill;
  final Color ink;
  final Color outline;
  final bool preview;
  final bool rtl;

  Path _star(Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 + size.height * 0.04;
    final r = size.width * 0.47;
    final r2 = r * 0.45;
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5;
      final rr = i.isEven ? r : r2;
      final p = Offset(cx + rr * math.cos(a), cy + rr * math.sin(a));
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final star = _star(size);
    if (fill > 0) {
      final w = size.width * fill;
      canvas
        ..save()
        ..clipRect(
          rtl
              ? Rect.fromLTWH(size.width - w, 0, w, size.height)
              : Rect.fromLTWH(0, 0, w, size.height),
        )
        ..drawPath(
          star,
          Paint()..color = preview ? ink.withValues(alpha: ink.a * 0.55) : ink,
        )
        ..restore();
    }
    canvas.drawPath(
      star,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round
        ..color = fill >= 1 && !preview ? ink : outline,
    );
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.fill != fill ||
      old.ink != ink ||
      old.outline != outline ||
      old.preview != preview ||
      old.rtl != rtl;
}

/// The two values of a [PolariscopeRangeSlider].
typedef PolariscopeRangeValues = RawRangeValues;

/// A slider with two handles, to choose a range.
///
/// {@category Inputs}
class PolariscopeRangeSlider extends StatefulWidget {
  /// A slider from [min] to [max], with [values].
  const PolariscopeRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.minGap = 0,
    this.onChangeStart,
    this.onChangeEnd,
    this.startLabel,
    this.endLabel,
    this.semanticFormatterCallback,
    this.style,
  });

  /// The range.
  final PolariscopeRangeValues values;

  /// Called with the new range while it changes; null disables it.
  final ValueChanged<PolariscopeRangeValues>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// The number of steps; when null, any value can be chosen.
  final int? divisions;

  /// The least distance between the two values.
  final double minGap;

  /// Called with the range when the user starts to change it.
  final ValueChanged<PolariscopeRangeValues>? onChangeStart;

  /// Called with the range when the user is done.
  final ValueChanged<PolariscopeRangeValues>? onChangeEnd;

  /// The name of the lower handle for a screen reader.
  final String? startLabel;

  /// The name of the upper handle for a screen reader.
  final String? endLabel;

  /// Writes a value for a screen reader.
  final String Function(double value)? semanticFormatterCallback;

  /// Its style, over [PolariscopeThemeData.rangeSliderStyle].
  ///
  /// Uses `backgroundColor`, and [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `backgroundColor` is the colour of the handles and of the track between
  /// them.
  final PolariscopeStyle? style;

  @override
  State<PolariscopeRangeSlider> createState() => _RangeSliderState();
}

class _RangeSliderState extends State<PolariscopeRangeSlider>
    with KeyStates<PolariscopeRangeSlider> {
  static const _h = 32.0;

  // The pin a finger is down on, from the pointer itself: the pins lie over
  // the track and take the touch, and a drag only claims it past the touch
  // slop, so the press shows on the down rather than when the pin moves.
  int? _touched;

  void _down(PointerDownEvent e, double width) {
    final span = widget.max - widget.min;
    final usable = width - _h;
    if (span <= 0 || !usable.isFinite || usable <= 0) return;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    double centre(double v) {
      final f = ((v - widget.min) / span).clamp(0.0, 1.0);
      return _h / 2 + usable * (rtl ? 1 - f : f);
    }

    final x = e.localPosition.dx;
    final a = (x - centre(widget.values.start)).abs();
    final b = (x - centre(widget.values.end)).abs();
    setState(() => _touched = b < a ? 1 : 0);
  }

  void _up(PointerEvent _) {
    if (_touched != null) setState(() => _touched = null);
  }

  @override
  Widget build(BuildContext context) => dressed(context, [
    widget.style,
    PolariscopeTheme.of(context).rangeSliderStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final c = PolariscopeTheme.of(context).colors;
    final enabled = widget.onChanged != null;
    return LayoutBuilder(
      builder: (context, box) {
        // RawRangeSlider's own length when its width is unbounded.
        final w = box.maxWidth.isFinite ? box.maxWidth : 144.0;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        final span = widget.max - widget.min;
        // The pins' centres: the track runs between them at the ends, the
        // plastic half a pin past it each way.
        Offset pin(double v) {
          final f = span <= 0 ? 0.0 : ((v - widget.min) / span).clamp(0.0, 1.0);
          return Offset(_h / 2 + (w - _h) * (rtl ? 1 - f : f), _h / 2);
        }

        final a = pin(widget.values.start);
        final b = pin(widget.values.end);
        final focus = focusedKey;
        final pressed = enabled ? _touched ?? pressedKey : null;
        final at = pressed ?? focus;
        // The plastic holds the whole slider, its pins too: a press or a
        // drag on a pin loads the plastic under it, and the load follows
        // the pointer.
        return Listener(
          onPointerDown: enabled ? (e) => _down(e, w) : null,
          onPointerUp: _up,
          onPointerCancel: _up,
          child: Moulding(
            kind: PolariscopeRangeSlider,
            mould: Mould(
              ground: enabled ? groundOf(context) : c.annealed,
              radius: _h / 2,
              annealed: !enabled,
              slot: _slot(w),
            ),
            pressed: pressed != null,
            focused: focus != null,
            focusBox: at == null
                ? null
                : Rect.fromCircle(center: at == 0 ? a : b, radius: _h / 2),
            enabled: enabled,
            core: 11,
            child: _slider(c, enabled),
          ),
        );
      },
    );
  }

  static Rect _slot(double w) =>
      Rect.fromLTRB(12, _h / 2 - 2, w - 12, _h / 2 + 2);

  Widget _slider(PolariscopeColors c, bool enabled) {
    return RawRangeSlider(
      values: widget.values,
      onChanged: widget.onChanged,
      min: widget.min,
      max: widget.max,
      divisions: widget.divisions,
      minGap: widget.minGap,
      onChangeStart: widget.onChangeStart,
      onChangeEnd: widget.onChangeEnd,
      startLabel: widget.startLabel,
      endLabel: widget.endLabel,
      semanticFormatterCallback: widget.semanticFormatterCallback,
      thumbSize: const Size(_h, _h),
      thumbBuilder: (context, index, states) {
        reportKey(index, states);
        return const SizedBox.square(dimension: _h);
      },
      trackBuilder: (context, track) => LayoutBuilder(
        builder: (context, box) {
          // The track's box runs between the pins' centres at the ends;
          // the print reaches half a pin past it each way.
          final inner = box.maxWidth;
          final w = inner + _h;
          final rtl = Directionality.of(context) == TextDirection.rtl;
          double x(double f) => _h / 2 + inner * (rtl ? 1 - f : f);
          final off = !track.enabled;
          return SizedBox(
            width: inner,
            height: _h,
            child: OverflowBox(
              minWidth: w,
              maxWidth: w,
              child: CustomPaint(
                size: Size(w, _h),
                painter: _RangePainter(
                  slot: _slot(w),
                  a: Offset(x(track.start), _h / 2),
                  b: Offset(x(track.end), _h / 2),
                  fill: off ? c.annealedInk : c.key,
                  groove: off
                      ? c.annealed
                      : c.isLight
                      ? c.inkSoft.withValues(alpha: 0.7)
                      : c.rule,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RangePainter extends CustomPainter {
  _RangePainter({
    required this.slot,
    required this.a,
    required this.b,
    required this.fill,
    required this.groove,
  });

  final Rect slot;
  final Offset a;
  final Offset b;
  final Color fill;
  final Color groove;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Radius.circular(slot.height / 2);
    final lo = math.min(a.dx, b.dx);
    final hi = math.max(a.dx, b.dx);
    canvas
      ..drawRRect(RRect.fromRectAndRadius(slot, r), Paint()..color = groove)
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(lo, slot.top + 0.5, hi, slot.bottom - 0.5),
          r,
        ),
        Paint()..color = fill,
      )
      ..drawCircle(a, 10, Paint()..color = fill)
      ..drawCircle(b, 10, Paint()..color = fill);
  }

  @override
  bool shouldRepaint(_RangePainter old) =>
      old.slot != slot ||
      old.a != a ||
      old.b != b ||
      old.fill != fill ||
      old.groove != groove;
}
