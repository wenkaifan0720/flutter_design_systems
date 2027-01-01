/// Claymorphism's text area, its search, password, code, number and tag fields, input group, combobox and form fields.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'in_field.dart';
import 'shared/glyph_slot.dart';
import 'shared/pointed_well.dart';
import 'shared/corners.dart';
import 'shared/entry_parts.dart';
import 'shared/menu.dart';
import 'shared/words_fit.dart';
import 'surface.dart';
import 'text_field.dart';
import 'theme.dart';
import 'shared/own_size_field.dart';
import 'shared/searching.dart';
import 'shared/slot.dart';

String _words(Object option) => option.toString();

/// The style of a small button at the end of a field.
const ClayStyle _wellKey = ClayStyle(
  minimumSize: WidgetStatePropertyAll(Size(40, 40)),
  iconSize: WidgetStatePropertyAll(18),
);

/// Creates a controller and a focus node where none are given.
mixin _OwnsEntry<W extends StatefulWidget> on State<W> {
  TextEditingController? get givenController;
  FocusNode? get givenFocusNode;

  TextEditingController? _ownController;
  FocusNode? _ownFocus;

  TextEditingController get controller =>
      givenController ?? (_ownController ??= TextEditingController());
  FocusNode get focusNode => givenFocusNode ?? (_ownFocus ??= FocusNode());

  @override
  void dispose() {
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }
}

/// The [field] with its label above it and its help or error text under it.
Widget _labelled({
  required String? label,
  required bool enabled,
  required Widget field,
  String? helper,
  String? error,
  Widget? labelWidget,
  Widget? helperWidget,
  Widget? errorWidget,
  FocusNode? focusNode,
}) => ClayFieldDecorator(
  labelText: label,
  label: labelWidget,
  helperText: helper,
  helper: helperWidget,
  errorText: error,
  error: errorWidget,
  enabled: enabled,
  focusNode: focusNode,
  child: field,
);

/// A text field for several lines, such as a note. It grows with the text, from [minLines] to [maxLines].
///
/// ```dart
/// ClayTextArea(labelText: 'Note', hintText: 'What helps you keep it')
/// ```
class ClayTextArea extends StatelessWidget {
  /// A field for several lines.
  const ClayTextArea({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.label,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.onChanged,
    this.enabled = true,
    this.readOnly = false,
    this.minLines = 3,
    this.maxLines,
    this.maxLength,
    this.suggestion,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can only be read and copied.
  final bool readOnly;

  /// The number of lines while it is empty.
  final int minLines;

  /// The largest number of lines; a longer text scrolls. Null sets no limit.
  final int? maxLines;

  /// The largest number of characters, with a counter below the field; null sets no limit.
  final int? maxLength;

  /// The whole text that the user is probably typing, or null. See [ClayTextField.suggestion].
  final String? suggestion;

  /// The style; it overrides [ClayThemeData.textFieldStyle].
  ///
  /// Doesn't use `foregroundColor`. Also uses `sideColor` and `tapTargetSize`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) => ClayTextField(
    controller: controller,
    focusNode: focusNode,
    labelText: labelText,
    label: label,
    hintText: hintText,
    hint: hint,
    helperText: helperText,
    helper: helper,
    errorText: errorText,
    error: error,
    onChanged: onChanged,
    enabled: enabled,
    readOnly: readOnly,
    minLines: minLines,
    maxLines: maxLines == null ? null : math.max(maxLines!, minLines),
    maxLength: maxLength,
    suggestion: suggestion,
    keyboardType: TextInputType.multiline,
    textInputAction: TextInputAction.newline,
    textCapitalization: TextCapitalization.sentences,
    style: style,
  );
}

/// A search field, with a button to clear the text.
///
/// ```dart
/// ClaySearchField(hintText: 'Search habits', onChanged: (query) {})
/// ```
class ClaySearchField extends StatefulWidget {
  /// A search field.
  const ClaySearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText,
    this.hint,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Shown while it is empty; null says "Search" in the user's language.
  final String? hintText;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// Called as the text changes, also when it is cleared.
  final ValueChanged<String>? onChanged;

  /// Called when the text is submitted.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader; null uses [hintText].
  final String? semanticLabel;

  /// The style; it overrides [ClayThemeData.searchFieldStyle].
  ///
  /// Doesn't use `foregroundColor`. Also uses `sideColor`.
  final ClayStyle? style;

  @override
  State<ClaySearchField> createState() => _ClaySearchFieldState();
}

class _ClaySearchFieldState extends State<ClaySearchField>
    with _OwnsEntry<ClaySearchField> {
  @override
  TextEditingController? get givenController => widget.controller;
  @override
  FocusNode? get givenFocusNode => widget.focusNode;

  void _clear() {
    controller.clear();
    widget.onChanged?.call('');
    focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final hintText = widget.hintText ?? words.searchFieldLabel;
    return RawEscapeClears(
      child: ClayOnFocus(
        focusNode: focusNode,
        builder: (context, focused) {
          final states = {
            if (!widget.enabled) WidgetState.disabled,
            if (focused) WidgetState.focused,
            // In a field in error.
            if (RawInputDecorator.isErrorOf(context)) WidgetState.error,
          };
          final layered = RawStyleOf([
            widget.style,
            theme.searchFieldStyle,
          ], states);
          return ClayEntryWell(
            focusNode: focusNode,
            enabled: widget.enabled,
            style: layered,
            decoration: clayStyledDecoration(
              clayEntryDecoration(
                theme,
                states,
                fill: layered.backgroundColor,
                edge: layered.sideColor,
                radius: clayGrownHeight(context, theme.controlHeight) / 2,
              ),
              theme,
              layered,
              RawCorner.full,
            ),
            leading: clayGlyph(context, RawGlyph.search),
            trailing: ListenableBuilder(
              listenable: controller,
              builder: (context, _) =>
                  controller.text.isEmpty || !widget.enabled
                  ? const SizedBox(width: ClaySpacing.small)
                  : ClayIconButton.plain(
                      onPressed: _clear,
                      tooltip: words.clearButtonTooltip,
                      style: _wellKey,
                      icon: clayGlyph(context, RawGlyph.clear),
                    ),
            ),
            child: ClayEntryText(
              controller: controller,
              focusNode: focusNode,
              hintText: hintText,
              hint: widget.hint,
              enabled: widget.enabled,
              autofocus: widget.autofocus,
              textInputAction: TextInputAction.search,
              semanticLabel: widget.semanticLabel ?? hintText,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              textStyle: layered.textStyle,
            ),
          );
        },
      ),
    );
  }
}

/// A password field, with a button that shows and hides the text.
///
/// ```dart
/// ClayPasswordField(labelText: 'Password', onChanged: (value) {})
/// ```
class ClayPasswordField extends StatefulWidget {
  /// A password field.
  const ClayPasswordField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.label,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofillHints = const [AutofillHints.password],
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the text is submitted.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// What the platform can fill in: a password by default. For a new password, use [AutofillHints.newPassword].
  final Iterable<String> autofillHints;

  /// The style; it overrides [ClayThemeData.textFieldStyle].
  ///
  /// Doesn't use `foregroundColor`. Also uses `sideColor`.
  final ClayStyle? style;

  @override
  State<ClayPasswordField> createState() => _ClayPasswordFieldState();
}

class _ClayPasswordFieldState extends State<ClayPasswordField>
    with _OwnsEntry<ClayPasswordField> {
  @override
  TextEditingController? get givenController => widget.controller;
  @override
  FocusNode? get givenFocusNode => widget.focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    return _labelled(
      label: widget.labelText,
      labelWidget: widget.label,
      enabled: widget.enabled,
      helper: widget.helperText,
      helperWidget: widget.helper,
      error: widget.errorText,
      errorWidget: widget.error,
      field: RawPasswordReveal(
        focusNode: focusNode,
        builder: (context, password) => ClayOnFocus(
          focusNode: focusNode,
          builder: (context, focused) {
            final states = {
              if (!widget.enabled) WidgetState.disabled,
              if (focused) WidgetState.focused,
              if (widget.errorText != null ||
                  widget.error != null ||
                  RawInputDecorator.isErrorOf(context))
                WidgetState.error,
            };
            final layered = RawStyleOf([
              widget.style,
              theme.textFieldStyle,
            ], states);
            return ClayEntryWell(
              focusNode: focusNode,
              enabled: widget.enabled,
              style: layered,
              decoration: clayStyledDecoration(
                clayEntryDecoration(
                  theme,
                  states,
                  fill: layered.backgroundColor,
                  edge: layered.sideColor,
                ),
                theme,
                layered,
                RawCorner.medium,
              ),
              trailing: ClayIconButton.plain(
                onPressed: widget.enabled ? password.toggle : null,
                tooltip: password.toggleLabel,
                isSelected: !password.obscured,
                style: _wellKey,
                icon: clayGlyph(
                  context,
                  password.obscured ? RawGlyph.reveal : RawGlyph.conceal,
                ),
              ),
              child: ClayEntryText(
                controller: controller,
                focusNode: focusNode,
                hintText: widget.hintText,
                hint: widget.hint,
                obscureText: password.obscured,
                enabled: widget.enabled,
                autofillHints: widget.autofillHints,
                keyboardType: TextInputType.visiblePassword,
                semanticLabel: widget.labelText ?? clayTextOf(widget.label),
                // The reveal key stands beside it: the input is the field's
                // node, which the decorator names.
                mergeSemantics: false,
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
                textStyle: layered.textStyle,
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A text field with something before or after it, such as "https://", a unit or a button.
///
/// ```dart
/// ClayInputGroup(labelText: 'Goal', suffixText: 'glasses', keyboardType: TextInputType.number)
/// ```
class ClayInputGroup extends StatefulWidget {
  /// A text field.
  const ClayInputGroup({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.label,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.prefixText,
    this.suffixText,
    this.leading,
    this.trailing,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// A text before the field, such as "https://".
  final String? prefixText;

  /// A text after the field, such as "ml".
  final String? suffixText;

  /// A widget inside the field at its start, usually an icon.
  final Widget? leading;

  /// A widget inside the field at its end, such as a small button.
  final Widget? trailing;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// What can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the text is submitted.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// The style; it overrides [ClayThemeData.inputGroupStyle].
  ///
  /// Doesn't use `foregroundColor`. Also uses `sideColor`.
  final ClayStyle? style;

  @override
  State<ClayInputGroup> createState() => _ClayInputGroupState();
}

class _ClayInputGroupState extends State<ClayInputGroup>
    with _OwnsEntry<ClayInputGroup> {
  @override
  TextEditingController? get givenController => widget.controller;
  @override
  FocusNode? get givenFocusNode => widget.focusNode;

  // The add-ons' words, as they print.
  TextStyle _addOnStyle(ClayThemeData theme) => theme.textTheme.body.copyWith(
    color: widget.enabled
        ? theme.colors.textSecondary
        : theme.colors.textDisabled,
  );

  // The add-ons keep their words whole: they take their own width and the
  // entry keeps at least a third of the well; where large text leaves them
  // too little, their words print smaller to fit, never cut.
  TextScaler _addOnScaler(
    BuildContext context,
    ClayThemeData theme,
    double width,
  ) {
    final style = _addOnStyle(theme);
    final texts = [?widget.prefixText, ?widget.suffixText];
    var words = 0.0;
    for (final text in texts) {
      words += clayWidestWord(context, [text], style, whole: true);
    }
    return clayScalerToFit(
      MediaQuery.textScalerOf(context),
      fontSize: style.fontSize ?? 16,
      widest: words,
      maxWidth: width * 2 / 3 - texts.length * (2 * ClaySpacing.medium + 2),
    );
  }

  Widget _addOn(
    ClayThemeData theme,
    String words, {
    required bool start,
    required double maxWidth,
    required TextScaler scaler,
  }) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!start) const ClayWellSeam(),
          Flexible(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ClaySpacing.medium,
              ),
              child: RawCapCenter(
                capHeightFactor: ClayTheme.of(context).capHeightFactor,
                // The entry's node says the words, after its name.
                child: ExcludeSemantics(
                  child: Text(
                    words,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    textScaler: scaler,
                    style: _addOnStyle(theme),
                  ),
                ),
              ),
            ),
          ),
          if (start) const ClayWellSeam(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    // The padding round the entry, its words' style and the leading icon's
    // size.
    final frame = RawStyleOf([widget.style, theme.inputGroupStyle], const {});
    return _labelled(
      label: widget.labelText,
      labelWidget: widget.label,
      enabled: widget.enabled,
      helper: widget.helperText,
      helperWidget: widget.helper,
      error: widget.errorText,
      errorWidget: widget.error,
      field: RawInputGroup(
        focusNode: focusNode,
        enabled: widget.enabled,
        isError:
            (widget.errorText != null ||
            widget.error != null ||
            RawInputDecorator.isErrorOf(context)),
        builder: (context, states, child) {
          final layered = RawStyleOf([
            widget.style,
            theme.inputGroupStyle,
          ], states);
          return ConstrainedBox(
            constraints: layered.boxOf(
              BoxConstraints.tightFor(
                height: clayGrownHeight(context, theme.controlHeight),
              ),
            ),
            child: ClayPointedWell(
              enabled: !states.contains(WidgetState.disabled),
              decoration: clayStyledDecoration(
                clayEntryDecoration(
                  theme,
                  states,
                  fill: layered.backgroundColor,
                  edge: layered.sideColor,
                  radius: clayCornerRadius(theme, layered, RawCorner.medium),
                ),
                theme,
                layered,
                RawCorner.medium,
              ),
              child: child,
            ),
          );
        },
        child: LayoutBuilder(
          builder: (context, box) {
            final scaler = _addOnScaler(context, theme, box.maxWidth);
            Widget beside(Widget child) => ClayInField(
              most: clayGrownHeight(context, theme.controlHeight) - 8,
              child: child,
            );
            return Row(
              children: [
                if (widget.prefixText != null)
                  _addOn(
                    theme,
                    widget.prefixText!,
                    start: true,
                    maxWidth: box.maxWidth * 2 / 3,
                    scaler: scaler,
                  ),
                if (widget.leading != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: ClaySpacing.regular,
                    ),
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: frame.iconSize ?? 20,
                        color: widget.enabled
                            ? theme.colors.textSecondary
                            : theme.colors.textDisabled,
                      ),
                      child: beside(widget.leading!),
                    ),
                  ),
                Expanded(
                  child: Padding(
                    padding:
                        frame.padding(Directionality.of(context)) ??
                        EdgeInsetsDirectional.only(
                          start:
                              widget.prefixText != null ||
                                  widget.leading != null
                              ? ClaySpacing.medium
                              : ClaySpacing.regular,
                          end:
                              widget.suffixText != null ||
                                  widget.trailing != null
                              ? ClaySpacing.medium
                              : ClaySpacing.regular,
                        ),
                    child: ClayEntryText(
                      controller: controller,
                      focusNode: focusNode,
                      hintText: widget.hintText,
                      hint: widget.hint,
                      enabled: widget.enabled,
                      keyboardType: widget.keyboardType,
                      inputFormatters: widget.inputFormatters,
                      // The name, then the add-ons' words: merged into a
                      // field's node, add-ons of their own would come first.
                      semanticLabel: [
                        ?(widget.labelText ?? clayTextOf(widget.label)),
                        ?widget.prefixText,
                        ?widget.suffixText,
                      ].join('\n'),
                      onChanged: widget.onChanged,
                      onSubmitted: widget.onSubmitted,
                      textStyle: frame.textStyle,
                    ),
                  ),
                ),
                if (widget.trailing != null)
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      end: clayHasFace(widget.trailing)
                          ? ClayInField.endOf(
                              clayGrownHeight(context, theme.controlHeight),
                              theme.controlHeight - 4,
                              target: widget.trailing is ClayIconButton
                                  ? RawTapTargets.of(context).sizeOn().width
                                  : 0,
                            )
                          : ClaySpacing.tight,
                    ),
                    child: beside(widget.trailing!),
                  ),
                if (widget.suffixText != null)
                  _addOn(
                    theme,
                    widget.suffixText!,
                    start: false,
                    maxWidth: box.maxWidth * 2 / 3,
                    scaler: scaler,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A field for a one-time code, with a box for each character. The code can be typed or pasted.
///
/// ```dart
/// ClayOtpField(length: 6, onCompleted: (code) {})
/// ```
class ClayOtpField extends StatelessWidget {
  /// A field for a code of [length] characters.
  const ClayOtpField({
    super.key,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onCompleted,
    this.enabled = true,
    this.isError = false,
    this.obscureText = false,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
  });

  /// The number of characters.
  final int length;

  /// The controller of the code; null creates one.
  final RawOtpController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Called when the code changes.
  final ValueChanged<String>? onChanged;

  /// Called with the complete code.
  final ValueChanged<String>? onCompleted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the code is wrong; the boxes are then red.
  final bool isError;

  /// Whether the characters are hidden.
  final bool obscureText;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader; null says "One-time code" in the user's language.
  final String? semanticLabel;

  /// The style; it overrides [ClayThemeData.otpFieldStyle]. It is for each box.
  ///
  /// Doesn't use `foregroundColor`, `padding` and `iconSize`. Also uses `sideColor`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    // The cups start under the label, as every field's words do.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      // The boxes are one field: they answer a pointer together.
      child: ClayPointer(
        builder: (context, pointed) => RawOtpField(
          length: length,
          controller: controller,
          focusNode: focusNode,
          onChanged: onChanged,
          onCompleted: onCompleted,
          enabled: enabled,
          isError: isError,
          obscureText: obscureText,
          autofocus: autofocus,
          textDirection: TextDirection.ltr,
          semanticLabel:
              semanticLabel ??
              RawWidgetsLocalizations.of(context).oneTimeCodeLabel,
          layoutBuilder: (context, slots) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, slot) in slots.indexed) ...[
                if (i > 0)
                  SizedBox(
                    width: length == 6 && i == 3
                        ? ClaySpacing.large
                        : ClaySpacing.small,
                  ),
                slot,
              ],
            ],
          ),
          slotBuilder: (context, slot) {
            final states = {
              if (!slot.enabled) WidgetState.disabled,
              if (slot.focused && slot.active) WidgetState.focused,
              if (slot.isError) WidgetState.error,
            };
            final layered = RawStyleOf([style, theme.otpFieldStyle], states);
            final cell = layered.sizeOf(Size(44, theme.controlHeight + 8));
            return SizedBox(
              width: cell.width,
              height: cell.height,
              child: AnimatedClaySurface(
                decoration: _pointedIf(
                  pointed && slot.enabled,
                  c,
                  clayStyledDecoration(
                    clayEntryDecoration(
                      theme,
                      states,
                      fill: layered.backgroundColor,
                      edge: layered.sideColor,
                      radius: clayCornerRadius(
                        theme,
                        layered,
                        RawCorner.medium,
                        own: theme.shapeScheme.corners.medium - 2,
                      ),
                    ),
                    theme,
                    layered,
                    RawCorner.medium,
                    own: theme.shapeScheme.corners.medium - 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    slot.obscured && slot.character.isNotEmpty
                        ? '•'
                        : slot.character,
                    style: theme.textTheme.title
                        .copyWith(
                          color: slot.enabled ? c.text : c.textDisabled,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        )
                        .merge(layered.textStyle),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('length', length))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'error'));
  }
}

/// A field for a number, with a button on each side that lowers and raises it. The up and down arrow keys change it
/// too. It stays between [min] and [max].
///
/// ```dart
/// ClayNumberField(value: 8, min: 1, max: 20, onChanged: (value) {}, semanticLabel: 'Glasses a day')
/// ```
class ClayNumberField extends StatelessWidget {
  /// A number field with [value].
  const ClayNumberField({
    super.key,
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.step = 1,
    this.fractionDigits = 0,
    this.width = 96,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.errorText,
    this.style,
  });

  /// The number; null if it is empty.
  final double? value;

  /// Called with the new number, or with null when it is cleared; null disables the field.
  final ValueChanged<double?>? onChanged;

  /// The smallest number; null sets no limit.
  final double? min;

  /// The largest number; null sets no limit.
  final double? max;

  /// How much a button or an arrow key changes it.
  final double step;

  /// The number of decimals.
  final int fractionDigits;

  /// The width of the field between the two buttons. It is wider if the number needs it.
  final double width;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The error text under it. An empty text shows only the red field, for an error text of your own elsewhere. In a
  /// [ClayFormField], set the error there.
  final String? errorText;

  /// The style; it overrides [ClayThemeData.numberFieldStyle]. `backgroundColor` is for the field, and
  /// `foregroundColor` for the icons of the buttons.
  ///
  /// Also uses `sideColor`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) => clayOwnSizeField(
    errorText: errorText,
    enabled: onChanged != null,
    child: Builder(builder: _field),
  );

  Widget _field(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    final side = theme.controlHeight;
    return RawNumberField(
      value: value,
      onChanged: onChanged,
      min: min,
      max: max,
      step: step,
      fractionDigits: fractionDigits,
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      fieldBuilder: (context, field) {
        final layered = RawStyleOf([
          style,
          theme.numberFieldStyle,
        ], field.states);
        final box = layered.sizeOf(Size(width, clayGrownHeight(context, side)));
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: ClaySpacing.small),
          child: MouseRegion(
            cursor: enabled
                ? SystemMouseCursors.text
                : SystemMouseCursors.basic,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: enabled ? field.focusNode.requestFocus : null,
              // Wider where the number needs it.
              child: IntrinsicWidth(
                child: Container(
                  constraints: BoxConstraints(minWidth: box.width),
                  height: box.height,
                  child: ClayPointedWell(
                    enabled: enabled,
                    decoration: clayStyledDecoration(
                      clayEntryDecoration(
                        theme,
                        field.states,
                        fill: layered.backgroundColor,
                        edge: layered.sideColor,
                        radius: clayCornerRadius(
                          theme,
                          layered,
                          RawCorner.medium,
                        ),
                      ),
                      theme,
                      layered,
                      RawCorner.medium,
                    ),
                    child: Padding(
                      padding:
                          layered.padding(Directionality.of(context)) ??
                          const EdgeInsets.symmetric(
                            horizontal: ClaySpacing.small,
                          ),
                      // The input joins the field's node, which takes its value from
                      // it: the number is heard once, with its name and its steps.
                      child: ClayEntryText(
                        controller: field.controller,
                        focusNode: field.focusNode,
                        enabled: enabled,
                        keyboardType: field.keyboardType,
                        inputFormatters: field.inputFormatters,
                        onEditingComplete: field.onEditingComplete,
                        textAlign: TextAlign.center,
                        minHeight: box.height,
                        textStyle: const TextStyle(
                          fontFeatures: [FontFeature.tabularFigures()],
                        ).merge(layered.textStyle),
                        mergeSemantics: false,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      buttonBuilder: (context, button) {
        final layered = RawStyleOf([
          style,
          theme.numberFieldStyle,
        ], button.states);
        final off = button.states.contains(WidgetState.disabled);
        final pressed = button.states.contains(WidgetState.pressed);
        final hovered = button.states.contains(WidgetState.hovered);
        final ball = side - 8;
        final round = clayRoundEnd(theme, ball / 2);
        return SizedBox.square(
          dimension: side,
          child: Center(
            child: SizedBox.square(
              dimension: ball,
              child: AnimatedClaySurface(
                decoration: off
                    ? ClaySurfaceDecoration.flat(c, radius: round)
                    : ClaySurfaceDecoration.raised(c, radius: round).copyWith(
                        press: pressed ? 1 : 0,
                        lift: hovered && !pressed ? 1 : 0,
                      ),
                child: ClayPressDepth(
                  pressed: pressed,
                  builder: (depth) => Transform.translate(
                    offset: Offset(0, depth),
                    child: clayGlyph(
                      context,
                      button.isIncrement ? RawGlyph.add : RawGlyph.remove,
                      size: layered.iconSize ?? 20,
                      color: off
                          ? c.textDisabled
                          : (layered.foregroundColor ?? c.text),
                    ),
                  ),
                ),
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
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: null));
  }
}

/// The panel with the options of a field, as wide as the field.
Widget _optionPanel(BuildContext context, Widget list) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: ClaySpacing.small),
    child: clayGrownList(
      RawCombobox.animationOf(context),
      RawCombobox.sideOf(context) ?? RawPopoverSide.below,
      ClaySurface(
        decoration: clayMenuDecoration(ClayTheme.of(context)),
        child: Padding(
          padding: const EdgeInsets.all(clayMenuInset),
          child: list,
        ),
      ),
    ),
  );
}

// As the list of a ClaySelect.
RawMotion _listMotion(BuildContext context) {
  final spring = ClayTheme.of(context).motion.panelSpring;
  return RawMotion.spring(
    dampingRatio: spring.dampingRatio,
    stiffness: spring.stiffness,
  );
}

Widget _nothing(BuildContext context) {
  final theme = ClayTheme.of(context);
  return Padding(
    padding: const EdgeInsets.all(ClaySpacing.medium),
    child: Text(
      RawWidgetsLocalizations.of(context).noResultsLabel,
      style: theme.textTheme.secondary,
    ),
  );
}

/// A text field that suggests options as the user types. The arrow keys move through the list and Enter chooses one.
/// With [requireSelection] it can hold no other text.
///
/// ```dart
/// ClayCombobox<String>(labelText: 'Category', options: const ['Health', 'Mind', 'Home'], onSelected: (category) {})
/// ```
class ClayCombobox<T extends Object> extends StatelessWidget {
  /// A combobox over [options].
  const ClayCombobox({
    super.key,
    this.options = const [],
    this.search,
    this.value,
    this.onSelected,
    this.displayStringForOption,
    this.isOptionEnabled,
    this.requireSelection = false,
    this.debounceDuration,
    this.controller,
    this.focusNode,
    this.labelText,
    this.label,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.enabled = true,
    this.semanticLabel,
    this.style,
  });

  /// The options, of which those that match the text show.
  final Iterable<T> options;

  /// Finds the options for what is typed, in place of [options], such as on a server. The list says while it is
  /// loading, and offers to try again when it fails.
  final RawOptionSearch<T>? search;

  /// The chosen option.
  final T? value;

  /// Called with the option the user chose.
  final ValueChanged<T>? onSelected;

  /// The text of an option; null uses its `toString`.
  final String Function(T option)? displayStringForOption;

  /// Whether an option can be chosen; null allows all.
  final bool Function(T option)? isOptionEnabled;

  /// Whether it can only hold an option, and not other text.
  final bool requireSelection;

  /// How long to wait after typing before [search] is called; null doesn't wait.
  final Duration? debounceDuration;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Whether it can be used.
  final bool enabled;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// The style; it overrides [ClayThemeData.comboboxStyle].
  ///
  /// Doesn't use `foregroundColor`. Also uses `sideColor`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final words = displayStringForOption ?? _words;
    return _labelled(
      label: labelText,
      labelWidget: label,
      enabled: enabled,
      helper: helperText,
      helperWidget: helper,
      error: errorText,
      errorWidget: error,
      field: RawCombobox<T>(
        options: options,
        search: search,
        value: value,
        onSelected: onSelected,
        displayStringForOption: words,
        isOptionEnabled: isOptionEnabled,
        requireSelection: requireSelection,
        controller: controller,
        focusNode: focusNode,
        // One row is lit, the pointer's or the keys', and the keys go on from
        // it; a list a press opened marks its chosen option alone, as a
        // select's does.
        highlightFollowsPointer: true,
        focusedByKeysOnly: true,
        semanticLabel: semanticLabel ?? labelText ?? clayTextOf(label),
        fieldBuilder: (context, field) => ClayOnFocus(
          focusNode: field.focusNode,
          builder: (context, focused) {
            final states = {
              if (!enabled) WidgetState.disabled,
              if (focused) WidgetState.focused,
              if (errorText != null ||
                  error != null ||
                  RawInputDecorator.isErrorOf(context))
                WidgetState.error,
            };
            final layered = RawStyleOf([style, theme.comboboxStyle], states);
            return ClayEntryWell(
              focusNode: field.focusNode,
              enabled: enabled,
              style: layered,
              decoration: clayStyledDecoration(
                clayEntryDecoration(
                  theme,
                  states,
                  fill: layered.backgroundColor,
                  edge: layered.sideColor,
                ),
                theme,
                layered,
                RawCorner.medium,
              ),
              // The chevron turns as the list opens, as the select's does.
              // Its middle is the middle of the field's round end, where a
              // date field's calendar stands.
              trailing: Padding(
                padding: EdgeInsetsDirectional.only(
                  // The well already sets its trailing part `tight` in.
                  end: math.max(
                    0,
                    clayGrownHeight(context, theme.controlHeight) / 2 -
                        10 -
                        ClaySpacing.tight,
                  ),
                ),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: field.isOpen ? 1 : 0),
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  builder: (context, t, _) => SizedBox.square(
                    dimension: 20,
                    child: CustomPaint(
                      painter: ClayChevronPainter(
                        enabled ? c.textSecondary : c.textDisabled,
                        t,
                      ),
                    ),
                  ),
                ),
              ),
              // Enter takes the lit option and keeps the focus here. The
              // input says whether its list is open.
              child: Semantics(
                expanded: field.isOpen,
                child: ClayEntryText(
                  controller: field.controller,
                  focusNode: field.focusNode,
                  hintText: hintText,
                  hint: hint,
                  enabled: enabled,
                  semanticLabel:
                      semanticLabel ?? labelText ?? clayTextOf(label),
                  onEditingComplete: field.submit,
                  textStyle: layered.textStyle,
                ),
              ),
            );
          },
        ),
        optionBuilder: (context, option, states) => ClayMenuRow(
          label: Text(words(option)),
          states: states,
          chosen: states.contains(WidgetState.selected),
          height: clayGrownHeight(context, theme.controlHeight),
        ),
        motion: _listMotion(context),
        closeMotion: clayListCloses(context),
        surfaceBuilder: _optionPanel,
        emptyBuilder: _nothing,
        debounceDuration: debounceDuration,
        loadingBuilder: claySearching,
        errorBuilder: claySearchFailed,
      ),
    );
  }
}

/// The room for a tag and for the line of text, tall enough for a finger.
double _tagSlot(BuildContext context) =>
    clayGrownHeight(context, RawTapTargets.of(context).touch.height);

/// A tag's height: a control's less the gap around it.
double _tagHeight(BuildContext context, ClayThemeData theme) =>
    clayGrownHeight(context, theme.controlHeight) - 14;

/// The space between a tag and the edge of the field.
double _tagInset(BuildContext context, ClayThemeData theme) =>
    (math.max(
          clayGrownHeight(context, theme.controlHeight),
          _tagSlot(context),
        ) -
        _tagHeight(context, theme)) /
    2;

/// A field for several values, each a tag with a button to remove it. It suggests [options] as the user types. With
/// [onCreate], Enter or a comma makes a new value from the text. Backspace in the empty field goes to the last tag, and
/// once more removes it.
///
/// ```dart
/// ClayTagInput<String>(labelText: 'Tags', values: const ['Morning'], onChanged: (values) {}, onCreate: (text) => text)
/// ```
class ClayTagInput<T extends Object> extends StatelessWidget {
  /// A field with [values].
  const ClayTagInput({
    super.key,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.search,
    this.onCreate,
    this.displayStringForOption,
    this.isOptionEnabled,
    this.maxTags,
    this.debounceDuration,
    this.controller,
    this.focusNode,
    this.labelText,
    this.label,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.enabled = true,
    this.semanticLabel,
    this.style,
  });

  /// The values, in order.
  final List<T> values;

  /// Called with the new values.
  final ValueChanged<List<T>> onChanged;

  /// The options to suggest.
  final Iterable<T> options;

  /// Finds the options for the text, in place of a filter over [options].
  final RawOptionSearch<T>? search;

  /// Makes a new value from the text; null allows only [options].
  final T? Function(String text)? onCreate;

  /// The text of a value; null uses its `toString`.
  final String Function(T value)? displayStringForOption;

  /// Whether an option can be chosen; null allows all.
  final bool Function(T option)? isOptionEnabled;

  /// How many values it can hold; null sets no limit.
  final int? maxTags;

  /// How long the user must stop typing before [search] runs; null runs it at once.
  final Duration? debounceDuration;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Whether it can be used.
  final bool enabled;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// The style; it overrides [ClayThemeData.tagInputStyle]. It is for the field.
  ///
  /// Doesn't use `foregroundColor` and `iconSize`. Also uses `sideColor`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final words = displayStringForOption ?? _words;
    // The tags' and the typing line's words in the style's text style.
    final type = RawStyleOf([style, theme.tagInputStyle], const {}).textStyle;
    final input = RawTagInput<T>(
      values: values,
      onChanged: enabled ? onChanged : (_) {},
      options: options,
      search: search,
      onCreate: onCreate,
      displayStringForOption: words,
      isOptionEnabled: isOptionEnabled,
      maxTags: maxTags,
      controller: controller,
      focusNode: focusNode,
      // As the combobox: one row is lit, the pointer's or the keys'.
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      semanticLabel: semanticLabel ?? labelText ?? clayTextOf(label),
      // The typing line: its whole slot takes a tap, and alone in the well
      // its words stand where every field's do. Beside tags it is a short
      // line after the last, so the tags and the line share a row.
      fieldBuilder: (context, field) => ConstrainedBox(
        constraints: values.isEmpty
            ? const BoxConstraints(minWidth: 96)
            : const BoxConstraints(minWidth: 96, maxWidth: 168),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: enabled ? field.focusNode.requestFocus : null,
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: values.isEmpty
                  ? ClaySpacing.regular - _tagInset(context, theme)
                  : ClaySpacing.small,
            ),
            child: SizedBox(
              height: _tagSlot(context),
              // Enter makes a tag and keeps the focus for the next one.
              // The input says whether its list is open. Its node is the one
              // ui_core gives the field's label, help and error, beside the
              // tags' own: it merges into that one rather than its own.
              child: Semantics(
                expanded: field.isOpen,
                child: ClayEntryText(
                  controller: field.controller,
                  focusNode: field.focusNode,
                  hintText: values.isEmpty ? hintText : null,
                  hint: values.isEmpty ? hint : null,
                  enabled: enabled,
                  semanticLabel: semanticLabel,
                  mergeSemantics: false,
                  minHeight: _tagSlot(context),
                  onEditingComplete: field.submit,
                  textStyle: type,
                ),
              ),
            ),
          ),
        ),
      ),
      optionBuilder: (context, option, states) => ClayMenuRow(
        label: Text(words(option)),
        states: states,
        height: clayGrownHeight(context, theme.controlHeight),
      ),
      tagBuilder: (context, value, tag) => _Tag(
        label: words(value),
        tag: tag,
        enabled: enabled,
        textStyle: type,
      ),
      motion: _listMotion(context),
      closeMotion: clayListCloses(context),
      surfaceBuilder: _optionPanel,
      debounceDuration: debounceDuration,
      loadingBuilder: claySearching,
      errorBuilder: claySearchFailed,
      layoutBuilder: (context, tags, field) => _TagWell(
        enabled: enabled,
        error:
            (errorText != null ||
            error != null ||
            RawInputDecorator.isErrorOf(context)),
        style: style,
        tags: tags,
        field: field,
      ),
    );
    return _labelled(
      label: labelText,
      labelWidget: label,
      enabled: enabled,
      helper: helperText,
      helperWidget: helper,
      error: errorText,
      errorWidget: error,
      field: DefaultTextStyle.merge(
        style: TextStyle(color: c.text),
        child: input,
      ),
    );
  }
}

class _TagWell extends StatefulWidget {
  const _TagWell({
    required this.enabled,
    required this.error,
    required this.style,
    required this.tags,
    required this.field,
  });

  final bool enabled;
  final bool error;
  final ClayStyle? style;
  final List<Widget> tags;
  final Widget field;

  @override
  State<_TagWell> createState() => _TagWellState();
}

class _TagWellState extends State<_TagWell> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final states = {
      if (!widget.enabled) WidgetState.disabled,
      if (_focused) WidgetState.focused,
      if (widget.error) WidgetState.error,
    };
    final layered = RawStyleOf([widget.style, theme.tagInputStyle], states);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: MouseRegion(
        cursor: widget.enabled
            ? SystemMouseCursors.text
            : SystemMouseCursors.basic,
        child: ConstrainedBox(
          constraints: layered.boxOf(
            BoxConstraints(
              minHeight: clayGrownHeight(context, theme.controlHeight),
            ),
          ),
          child: ClayPointedWell(
            enabled: widget.enabled,
            decoration: clayStyledDecoration(
              clayEntryDecoration(
                theme,
                states,
                fill: layered.backgroundColor,
                edge: layered.sideColor,
              ),
              theme,
              layered,
              RawCorner.medium,
            ),
            // Each tag and the line stand in a slot a finger's height; the
            // well round them is a control's height for one row.
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  EdgeInsets.symmetric(
                    horizontal: _tagInset(context, theme),
                    vertical: math.max(
                      0,
                      (clayGrownHeight(context, theme.controlHeight) -
                              _tagSlot(context)) /
                          2,
                    ),
                  ),
              child: RawChipGroup(
                spacing: ClaySpacing.tight,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [...widget.tags, widget.field],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A tag with a button that removes it.
class _Tag extends StatelessWidget {
  const _Tag({
    required this.label,
    required this.tag,
    required this.enabled,
    this.textStyle,
  });

  // The tag input's text style.
  final TextStyle? textStyle;

  final String label;
  final RawTagDetails tag;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final style = theme.textTheme.secondary
        .merge(textStyle)
        .copyWith(color: enabled ? c.text : c.textDisabled);
    // The pill is a control's height less the room round it, and taller
    // with a large text size, as Material's input chips grow: its words keep
    // 4 clear above and below, never cut.
    final line = TextPainter(
      text: TextSpan(
        text: label,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final height = math.max(
      _tagHeight(context, theme),
      line.height + 2 * ClaySpacing.tight,
    );
    line.dispose();
    final round = clayRoundEnd(theme, height / 2);
    // The pill stands in a slot a finger's height (or the pill's and the
    // room round it); the key that removes it is a finger's square at the
    // pill's end.
    return SizedBox(
      height: math.max(
        _tagSlot(context),
        height + math.min(12, _tagSlot(context) - _tagHeight(context, theme)),
      ),
      child: Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [
          SizedBox(
            height: height,
            child: AnimatedClaySurface(
              decoration: enabled
                  ? ClaySurfaceDecoration.raised(
                      c,
                      color: c.risen,
                      radius: round,
                    ).copyWith(
                      elevation: 0.6,
                      focus: tag.focused ? 1 : 0,
                      focusColor: c.focus,
                    )
                  : ClaySurfaceDecoration.flat(c, radius: round),
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: ClaySpacing.medium,
                  end: _tagSlot(context) - ClaySpacing.small,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: 1,
                  child: RawCapCenter(
                    capHeightFactor: ClayTheme.of(context).capHeightFactor,
                    child: Text(label, maxLines: 1, style: style),
                  ),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            end: 0,
            top: 0,
            bottom: 0,
            width: _tagSlot(context),
            child: RawButton(
              onPressed: enabled ? tag.onDeleted : null,
              semanticLabel: '${words.tagInputDeleteLabel} $label',
              builder: (context, states, _) {
                final lit =
                    states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.focused) ||
                    states.contains(WidgetState.pressed);
                return Center(
                  child: SizedBox.square(
                    dimension: 24,
                    child: AnimatedClaySurface(
                      decoration:
                          ClaySurfaceDecoration.well(
                            c,
                            radius: clayRoundEnd(theme, 12),
                          ).copyWith(
                            color: lit ? null : c.well.withValues(alpha: 0),
                            shadeOpacity: lit ? null : 0,
                            lightOpacity: lit ? null : 0,
                            focus: states.contains(WidgetState.focused) ? 1 : 0,
                            focusColor: c.focus,
                          ),
                      child: Center(
                        child: clayGlyph(
                          context,
                          RawGlyph.clear,
                          size: 14,
                          color: enabled ? c.textSecondary : c.textDisabled,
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
    );
  }
}

/// A form, as Flutter's `Form`. When it is submitted with errors, it shows them all and gives the focus to the first
/// field with one.
typedef ClayForm = RawForm;

/// A label, a help text and an error text for a control that has none of its own, such as a slider or a group of
/// checkboxes. A screen reader reads the label as the name of the control. In a `RawForm`, put it in a `RawFormField`
/// to check the value.
///
/// ```dart
/// ClayFormField(labelText: 'Reminders', helperText: 'A nudge at its time', child: ClaySwitch(value: true, onChanged: (_) {}))
/// ```
class ClayFormField extends StatelessWidget {
  /// A label for [child].
  const ClayFormField({
    super.key,
    required this.child,
    this.labelText,
    this.label,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.isRequired = false,
    this.enabled = true,
    this.focusNode,
    this.mergeSemantics,
    this.inset = true,
    this.style,
  });

  /// The control, such as a select or a group of checkboxes.
  final Widget child;

  /// Whether the label, the help text and the error text begin where the text of a field does. Set it to false on a
  /// page without text fields, so that they begin at the edge of the control.
  final bool inset;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Whether it must be filled in, which the label shows.
  final bool isRequired;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node of [child]; a press on the label then moves the focus there.
  final FocusNode? focusNode;

  /// Whether a screen reader reads [child] and its texts as one; null decides it by itself. One field is read together
  /// with its label, and several, such as checkboxes, are a group with that name.
  final bool? mergeSemantics;

  /// The style; it overrides [ClayThemeData.formFieldStyle]. Uses only `foregroundColor`, `padding` and `textStyle`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf(
      [style, theme.formFieldStyle],
      {if (!enabled) WidgetState.disabled},
    );
    final labelStyle = theme.textTheme.label
        .copyWith(fontSize: 14, height: 20 / 14)
        .merge(layered.textStyle)
        .copyWith(
          color: enabled ? layered.foregroundColor ?? c.text : c.textDisabled,
        );
    final side = inset ? ClayMetrics.fieldInset : 0.0;
    // The label's and the message's padding.
    final pad = layered.padding(Directionality.of(context));
    return RawInputDecorator(
      labelText: labelText ?? clayTextOf(label),
      helperText: helperText ?? clayTextOf(helper),
      errorText: errorText ?? clayTextOf(error),
      isError: error != null,
      required: isRequired,
      enabled: enabled,
      focusNode: focusNode,
      mergeSemantics: mergeSemantics,
      builder: (context, parts) {
        final labelShown = clayFieldText(label, parts.label);
        final errorShown = clayFieldText(error, parts.error);
        final helperShown = errorShown == null
            ? clayFieldText(helper, parts.helper)
            : null;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (labelShown != null)
              Padding(
                padding:
                    pad ??
                    EdgeInsetsDirectional.only(
                      start: side,
                      end: side,
                      bottom: ClaySpacing.small,
                    ),
                child: DefaultTextStyle.merge(
                  style: labelStyle,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: labelShown),
                      if (isRequired)
                        Text(
                          ' *',
                          style: labelStyle.copyWith(color: c.accentText),
                        ),
                    ],
                  ),
                ),
              ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: parts.control,
            ),
            if (errorShown != null)
              Padding(
                padding:
                    pad ??
                    EdgeInsetsDirectional.only(
                      top: ClaySpacing.small,
                      start: side,
                      end: side,
                    ),
                child: DefaultTextStyle.merge(
                  style: theme.textTheme.secondary.copyWith(
                    color: c.dangerText,
                  ),
                  child: errorShown,
                ),
              )
            else if (helperShown != null)
              Padding(
                padding:
                    pad ??
                    EdgeInsetsDirectional.only(
                      top: ClaySpacing.small,
                      start: side,
                      end: side,
                    ),
                child: DefaultTextStyle.merge(
                  style: theme.textTheme.secondary,
                  child: helperShown,
                ),
              ),
          ],
        );
      },
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(FlagProperty('isRequired', value: isRequired, ifTrue: 'required'))
      ..add(FlagProperty('inset', value: inset, ifFalse: 'at the edge'));
  }
}

ClaySurfaceDecoration _pointedIf(
  bool pointed,
  ClayColors c,
  ClaySurfaceDecoration well,
) => pointed ? clayPointedWell(c, well) : well;
