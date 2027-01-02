/// A text field joined to the button for a country or a currency. Not exported.
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'compact.dart';
import 'field.dart';
import 'input.dart';

/// Builds the button that is joined to an [AntJoinedEntry], in its look.
typedef AntJoinedButtonBuilder = Widget Function(
  BuildContext context,
  AntLayers layers,
  AntSize size,
  AntFieldVariant variant,
);

/// A text field with its label and texts, and a button joined to it.
class AntJoinedEntry extends StatelessWidget {
  /// A field for the text of [controller].
  const AntJoinedEntry({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.readOnly,
    required this.keyboardType,
    required this.inputFormatters,
    this.autofillHints,
    this.textInputAction,
    this.textDirection,
    this.labelText,
    this.semanticLabel,
    this.hintText,
    this.helperText,
    this.warningText,
    this.errorText,
    this.required = false,
    this.size,
    this.variant,
    this.style,
    this.buttonBuilder,
    this.buttonFirst = true,
    this.sign,
  });

  /// The text.
  final TextEditingController controller;

  /// The focus of the text.
  final FocusNode focusNode;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can only be read and copied.
  final bool readOnly;

  /// The type of the on-screen keyboard.
  final TextInputType keyboardType;

  /// Change or limit the text while it is typed.
  final List<TextInputFormatter> inputFormatters;

  /// What the device can fill in.
  final Iterable<String>? autofillHints;

  /// What the button for done on an on-screen keyboard says.
  final TextInputAction? textInputAction;

  /// The direction of the field, where it isn't that of the language.
  final TextDirection? textDirection;

  /// The label.
  final String? labelText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// What may be wrong, shown instead of [helperText].
  final String? warningText;

  /// The error text under it.
  final String? errorText;

  /// Whether the label has a mark.
  final bool required;

  /// The size; when null, that of its form.
  final AntSize? size;

  /// How it looks; when null, as in its form.
  final AntFieldVariant? variant;

  /// Its style, over [AntThemeData.inputStyle].
  final AntStyle? style;

  /// Builds the button; null for none.
  final AntJoinedButtonBuilder? buttonBuilder;

  /// Whether the button or the [sign] is before the text, not after it.
  final bool buttonFirst;

  /// What is beside the text inside its box.
  final Widget? sign;

  @override
  Widget build(BuildContext context) {
    final size = AntFormScope.sizeOf(context, this.size);
    final variant = AntFormScope.variantOf(context, this.variant);
    final layers = antFieldLayers(
      style,
      AntTheme.of(context).inputStyle,
      variant,
    );
    final part = AntPart(context, layers, {
      if (!enabled) WidgetState.disabled,
    }, size: size);
    final text = antEntryStyle(part);
    final entry = RawTextField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      readOnly: readOnly,
      hintText: hintText,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      autofillHints: autofillHints,
      textInputAction: textInputAction,
      style: text,
      cursorColor: part.isMobile ? part.colors.primary.base : text.color!,
      cursorWidth: part.isMobile ? 2 : 1,
      builder: (context, details) => AntEntryBox(
        details: details,
        layers: layers,
        size: size,
        variant: variant,
        hintText: hintText,
        prefix: buttonFirst ? sign : null,
        suffix: buttonFirst ? null : sign,
      ),
    );
    final build = buttonBuilder;
    final Widget control;
    if (build == null) {
      control = entry;
    } else {
      final button = Builder(
        builder: (context) => build(context, layers, size, variant),
      );
      final rest = Expanded(child: entry);
      final both = [if (buttonFirst) button, rest, if (!buttonFirst) button];
      control = part.isMobile
          ? Row(spacing: 8, children: both)
          : antJoined(both);
    }
    final direction = textDirection;
    return antField(
      size: size,
      labelText: labelText ?? semanticLabel,
      showsLabel: labelText != null,
      helperText: warningText ?? helperText,
      isWarning: warningText != null,
      errorText: errorText,
      required: required,
      enabled: enabled,
      focusNode: focusNode,
      child: direction == null
          ? control
          : Directionality(textDirection: direction, child: control),
    );
  }
}
