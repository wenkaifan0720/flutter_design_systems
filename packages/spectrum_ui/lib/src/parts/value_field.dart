/// A text field with a country or a currency in it. Not exported.
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/scale.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'text_field.dart';

/// A text field with a country or the sign of a currency at one side, which may be a button.
class SpectrumValueField extends StatelessWidget {
  /// The field around [controller]'s text.
  const SpectrumValueField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.readOnly,
    required this.keyboardType,
    required this.inputFormatters,
    this.autofillHints,
    required this.textInputAction,
    required this.autofocus,
    this.textDirection,
    required this.labelText,
    required this.semanticLabel,
    required this.hintText,
    required this.helperText,
    this.noticeText,
    required this.errorText,
    required this.required,
    required this.size,
    required this.style,
    required this.side,
    this.sideFirst = true,
  });

  /// The text.
  final TextEditingController controller;

  /// The focus of the text.
  final FocusNode focusNode;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can only be selected.
  final bool readOnly;

  /// The keyboard.
  final TextInputType keyboardType;

  /// What writes the text as the language does.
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
  final String? noticeText;

  /// What is wrong.
  final String? errorText;

  /// Whether the label has an asterisk.
  final bool required;

  /// The size; the form's when null.
  final SpectrumSize? size;

  /// Its style, over the theme's.
  final SpectrumStyle? style;

  /// The country or the currency: a [SpectrumFieldSign] or a
  /// [SpectrumFieldOpener], maybe in its popover.
  final Widget Function(BuildContext context, SpectrumSize size) side;

  /// Whether [side] is before the text.
  final bool sideFirst;

  @override
  Widget build(BuildContext context) {
    final own = SpectrumFormScope.sizeOf(context, size);
    final layers = [style, SpectrumTheme.of(context).textFieldStyle];
    final steady = SpectrumPart(context, layers, {
      if (!enabled) WidgetState.disabled,
    }, size: own);
    final words = steady.text(steady.words, steady.ink(steady.inkOwn));
    final field = RawTextField(
      controller: controller,
      focusNode: focusNode,
      hintText: hintText,
      enabled: enabled,
      readOnly: readOnly,
      autofocus: autofocus,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      inputFormatters: inputFormatters,
      autofillHints: autofillHints,
      style: words,
      cursorColor: steady.ink(steady.colors.body),
      cursorWidth: 1,
      builder: (context, details) {
        final part = SpectrumPart(context, layers, details.states, size: own);
        final beside = side(context, own);
        return SpectrumFieldBox(
          layers: layers,
          states: details.states,
          size: own,
          // A list hangs from the edge of the field: its button reaches there.
          padding: EdgeInsetsDirectional.only(
            start: sideFirst ? -2 : part.edge,
            end: sideFirst ? part.edge : -2,
          ),
          leading: sideFirst ? beside : null,
          trailing: sideFirst ? null : beside,
          child: spectrumEntry(
            details,
            part,
            words,
            hintText: hintText,
            oneLine: true,
          ),
        );
      },
    );
    return spectrumField(
      size: own,
      labelText: labelText ?? semanticLabel,
      showsLabel: labelText != null,
      helperText: noticeText ?? helperText,
      isNotice: noticeText != null,
      errorText: errorText,
      required: required,
      enabled: enabled,
      focusNode: focusNode,
      child: switch (textDirection) {
        null => field,
        final direction => Directionality(
          textDirection: direction,
          child: field,
        ),
      },
    );
  }
}

/// The sign of a currency in a field, or a country that can't be changed.
class SpectrumFieldSign extends StatelessWidget {
  /// Shows [text]; a screen reader says [semanticLabel].
  const SpectrumFieldSign(
    this.text, {
    super.key,
    required this.semanticLabel,
    required this.size,
    required this.enabled,
    this.isFirst = true,
  });

  /// What is shown.
  final String text;

  /// What a screen reader says.
  final String semanticLabel;

  /// The field's size.
  final SpectrumSize size;

  /// Whether the field can be used.
  final bool enabled;

  /// Whether it is before the text.
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, const [], const {}, size: size);
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: isFirst ? part.edge + 2 : part.gap,
        end: isFirst ? part.gap : part.edge + 2,
      ),
      child: Semantics(
        container: true,
        label: semanticLabel,
        excludeSemantics: true,
        child: RawCapCenter(
          child: Text(
            text,
            maxLines: 1,
            style: part.words.copyWith(
              color: enabled ? part.colors.detail : part.colors.disabled,
            ),
          ),
        ),
      ),
    );
  }
}

/// A button in a field that opens a list: the country of a phone number, or the currency of an amount.
class SpectrumFieldOpener extends StatelessWidget {
  /// A button with [text].
  const SpectrumFieldOpener(
    this.text, {
    super.key,
    required this.semanticLabel,
    required this.size,
    required this.isOpen,
    required this.onPressed,
    this.isFirst = true,
  });

  /// What is shown, before an arrow.
  final String text;

  /// What a screen reader says.
  final String semanticLabel;

  /// The field's size.
  final SpectrumSize size;

  /// Whether the list is open.
  final bool isOpen;

  /// Opens or closes the list; null disables the button.
  final VoidCallback? onPressed;

  /// Whether it is before the text.
  final bool isFirst;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    expanded: isOpen,
    semanticLabel: semanticLabel,
    excludeSemantics: true,
    mouseCursor: SystemMouseCursors.basic,
    builder: (context, states, _) {
      final part = SpectrumPart(context, const [], {
        // The list shows that it was pressed.
        ...states.difference({if (isOpen) WidgetState.pressed}),
        if (isOpen) WidgetState.hovered,
      }, size: size);
      final c = part.colors, ink = part.inkOwn;
      // Inside the field's edge, its text where the field's own begins.
      const inset = 4.0;
      final edge = part.edge + 2 - inset;
      final height = part.heightOf(context);
      return Padding(
        padding: EdgeInsetsDirectional.only(
          start: isFirst ? inset : part.gap,
          end: isFirst ? part.gap : inset,
        ),
        child: SizedBox(
          height: height,
          child: Center(
            widthFactor: 1,
            child: part.surface(
              SpectrumFace(
                fill: part.isDisabled ? c.disabledFill : part.step(c.gray, 100),
                radius: SpectrumCorners.at(part.corners.box, size),
              ),
              child: SizedBox(
                height: height - inset * 2,
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: edge,
                    end: part.gap,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: part.gap,
                    children: [
                      RawCapCenter(
                        child: Text(
                          text,
                          maxLines: 1,
                          style: part.words.copyWith(color: ink),
                        ),
                      ),
                      IconTheme.merge(
                        data: IconThemeData(color: ink),
                        child: SpectrumOpenMark(size: size),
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
  );
}
