/// What the fields for a phone number and for an amount share. Not exported.
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../layer.dart';
import '../text_field.dart' show CarbonField;
import '../theme.dart';
import 'field_box.dart';
import 'styled.dart';

/// A text field with a country or a currency inside its box, before the text or after it.
class CarbonValueField extends StatefulWidget {
  /// A field for the text of [controller].
  const CarbonValueField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.readOnly,
    required this.keyboardType,
    required this.inputFormatters,
    this.autofillHints,
    this.textInputAction,
    this.autofocus = false,
    this.textDirection,
    this.labelText,
    this.semanticLabel,
    this.hintText,
    this.helperText,
    this.warningText,
    this.errorText,
    this.required = false,
    this.style,
    required this.sideBuilder,
    this.sideFirst = true,
    required this.hasButton,
  });

  /// The text.
  final TextEditingController controller;

  /// The focus node of the text.
  final FocusNode focusNode;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// The keyboard to show.
  final TextInputType keyboardType;

  /// What writes the text while it is typed.
  final List<TextInputFormatter> inputFormatters;

  /// What the system can fill in.
  final Iterable<String>? autofillHints;

  /// The action of the keyboard's enter key.
  final TextInputAction? textInputAction;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The direction of everything in the box; the app's when null.
  final TextDirection? textDirection;

  /// The label above it.
  final String? labelText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// What may be wrong, in place of [helperText].
  final String? warningText;

  /// What is wrong.
  final String? errorText;

  /// Whether the label has an asterisk.
  final bool required;

  /// Its style, over the theme's.
  final CarbonStyle? style;

  /// Builds the country or the currency. It is given the width of the box, for the list that hangs from it.
  final Widget Function(BuildContext context, double Function() boxWidth)
  sideBuilder;

  /// Whether the country or the currency is before the text.
  final bool sideFirst;

  /// Whether it is a button, with a line beside it.
  final bool hasButton;

  @override
  State<CarbonValueField> createState() => _CarbonValueFieldState();
}

class _CarbonValueFieldState extends State<CarbonValueField> {
  final GlobalKey _box = GlobalKey();

  double _boxWidth() =>
      (_box.currentContext?.findRenderObject() as RenderBox?)?.size.width ?? 0;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final enabled = widget.enabled;
    final layers = [widget.style, theme.textFieldStyle];
    final rest = RawStyleOf(layers, {if (!enabled) WidgetState.disabled});
    final warning = widget.warningText;
    final shown = warning ?? widget.helperText;
    final height = carbonGrownHeight(
      context,
      rest.minimumSize?.height ?? theme.fieldHeight,
    );
    final line = Padding(
      padding: const EdgeInsets.symmetric(vertical: CarbonSpacing.spacing04),
      child: ColoredBox(
        color: c.borderSubtleAt(CarbonLayer.levelOf(context) + 1),
        child: const SizedBox(width: 1),
      ),
    );
    // In the field's own context, which knows whether it has an error.
    final box = Builder(
      builder: (context) {
        final wrong =
            enabled &&
            (widget.errorText != null || RawInputDecorator.isErrorOf(context));
        final sign = wrong
            ? CarbonIcon(
                CarbonIcons.warningFilled,
                size: 16,
                color: c.supportError,
              )
            : warning != null
            ? CarbonIcon(
                CarbonIcons.warningAltFilled,
                size: 16,
                color: c.supportWarning,
              )
            : null;
        final side = widget.sideBuilder(context, _boxWidth);
        final hasLine = widget.hasButton;
        return CarbonOwnFocus(
          child: CarbonFocusShown(
            node: widget.focusNode,
            builder: (context, focused, shown) => RawInputGroup(
              focusNode: widget.focusNode,
              enabled: enabled,
              isError: wrong,
              builder: (context, states, text) => CarbonFieldBox(
                key: _box,
                style: RawStyleOf(layers, states),
                enabled: enabled,
                focused: focused,
                focusShown: shown,
                hovered: states.contains(WidgetState.hovered),
                isError: wrong,
                readOnly: widget.readOnly,
                minHeight: height,
                padding: EdgeInsets.zero,
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.sideFirst) ...[side, if (hasLine) line],
                      Expanded(
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(
                            start: !widget.sideFirst || hasLine
                                ? CarbonSpacing.spacing05
                                : CarbonSpacing.spacing03,
                            end: widget.sideFirst || hasLine
                                ? CarbonSpacing.spacing05
                                : CarbonSpacing.spacing03,
                          ),
                          child: Center(child: text),
                        ),
                      ),
                      if (sign != null)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            end: CarbonSpacing.spacing05,
                          ),
                          child: Center(child: sign),
                        ),
                      if (!widget.sideFirst) ...[if (hasLine) line, side],
                    ],
                  ),
                ),
              ),
              child: Semantics(
                label: widget.labelText ?? widget.semanticLabel,
                child: CarbonEditable(
                  controller: widget.controller,
                  focusNode: widget.focusNode,
                  hintText: widget.hintText,
                  enabled: enabled,
                  readOnly: widget.readOnly,
                  isError: wrong,
                  autofocus: widget.autofocus,
                  keyboardType: widget.keyboardType,
                  textInputAction: widget.textInputAction,
                  inputFormatters: widget.inputFormatters,
                  autofillHints: widget.autofillHints,
                  textStyle: rest.textStyle,
                  color: rest.foregroundColor,
                ),
              ),
            ),
          ),
        );
      },
    );
    return CarbonField(
      labelText: widget.labelText,
      helperText: shown,
      // Carbon's warning is in the colour of the text, not of the help.
      helper: warning == null
          ? null
          : Text(warning, style: TextStyle(color: c.textPrimary)),
      errorText: widget.errorText,
      required: widget.required,
      enabled: enabled,
      focusNode: widget.focusNode,
      child: switch (widget.textDirection) {
        null => box,
        final direction => Directionality(textDirection: direction, child: box),
      },
    );
  }
}

/// The sign of a currency in a field, or a country that can't be changed.
class CarbonFieldSign extends StatelessWidget {
  /// Shows [text]; a screen reader says [semanticLabel].
  const CarbonFieldSign(
    this.text, {
    super.key,
    required this.semanticLabel,
    required this.enabled,
    required this.isFirst,
  });

  /// What is shown.
  final String text;

  /// What a screen reader says.
  final String semanticLabel;

  /// Whether the field can be used.
  final bool enabled;

  /// Whether it is before the text.
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: isFirst ? CarbonSpacing.spacing05 : 0,
        end: isFirst ? 0 : CarbonSpacing.spacing05,
      ),
      child: Center(
        child: Semantics(
          container: true,
          label: semanticLabel,
          excludeSemantics: true,
          child: RawCapCenter(
            capHeightFactor: theme.textTheme.textCapHeightFactor,
            child: Text(
              text,
              maxLines: 1,
              style: theme.textTheme.bodyCompact01.copyWith(
                color: enabled
                    ? theme.colors.textSecondary
                    : theme.colors.textDisabled,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A button in a field that opens a list: the country of a phone number, or the currency of an amount.
class CarbonFieldOpener extends StatelessWidget {
  /// A button with [text].
  const CarbonFieldOpener(
    this.text, {
    super.key,
    required this.semanticLabel,
    required this.isOpen,
    required this.onPressed,
  });

  /// What is shown, before an arrow.
  final String text;

  /// What a screen reader says.
  final String semanticLabel;

  /// Whether the list is open.
  final bool isOpen;

  /// Opens or closes the list; null disables the button.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      expanded: isOpen,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      mouseCursor: carbonCursor([theme.textFieldStyle]),
      builder: (context, states, _) => CarbonFocusBorder(
        shown: isOpen || states.contains(WidgetState.focused),
        child: Container(
          padding: const EdgeInsetsDirectional.only(
            start: CarbonSpacing.spacing05,
            end: CarbonSpacing.spacing04,
          ),
          color:
              states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.pressed)
              ? c.fieldHoverAt(CarbonLayer.levelOf(context))
              : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: CarbonSpacing.spacing03,
            children: [
              RawCapCenter(
                capHeightFactor: theme.textTheme.textCapHeightFactor,
                child: Text(
                  text,
                  maxLines: 1,
                  style: theme.textTheme.bodyCompact01.copyWith(
                    color: onPressed == null ? c.textDisabled : c.textPrimary,
                  ),
                ),
              ),
              carbonListArrow(
                context,
                open: isOpen,
                child: carbonGlyph(
                  context,
                  RawGlyph.dropdown,
                  size: 16,
                  color: onPressed == null ? c.iconDisabled : c.iconPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
