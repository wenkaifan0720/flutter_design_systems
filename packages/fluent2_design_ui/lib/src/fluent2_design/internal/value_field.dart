/// What the fields for a phone number and for an amount share. Not exported.
library;

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../components/field/field.dart';
import '../components/input/field_core.dart';
import '../components/pressable/pressable.dart';
import '../icons.dart';
import '../styled.dart';
import '../parts/cap_label.dart';
import '../parts/windows.dart';
import '../theme.dart';
import 'control_message.dart';

/// A text field with a country or a currency inside its border, before the text or after it, and with an error text of
/// its own.
class Fluent2ValueField extends StatelessWidget {
  /// A field for the text of [controller].
  const Fluent2ValueField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.readOnly,
    required this.invalid,
    required this.message,
    required this.notice,
    required this.semanticLabel,
    required this.hintText,
    required this.autofocus,
    required this.keyboardType,
    required this.textInputAction,
    required this.inputFormatters,
    required this.appearance,
    required this.size,
    required this.style,
    this.autofillHints,
    this.textDirection,
    this.before,
    this.after,
    this.isButton = true,
  });

  /// The text.
  final TextEditingController controller;

  /// The focus node of the text.
  final FocusNode focusNode;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether the border is red, also without a [message].
  final bool invalid;

  /// What is wrong, under the field. A form field round it shows it there, unless it has a message of its own.
  final String? message;

  /// A word of advice under the field while there is no [message].
  final String? notice;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Shown while it is empty.
  final String? hintText;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The keyboard to show.
  final TextInputType keyboardType;

  /// The action of the keyboard's enter key.
  final TextInputAction? textInputAction;

  /// What writes the text while it is typed.
  final List<TextInputFormatter> inputFormatters;

  /// What the system can fill in.
  final Iterable<String>? autofillHints;

  /// The direction of everything inside the border; the app's when null.
  final TextDirection? textDirection;

  /// How its box is drawn.
  final Fluent2InputAppearance appearance;

  /// The size.
  final Fluent2InputSize size;

  /// The style, over the theme's.
  final Fluent2Style? style;

  /// The country or the currency, before the text.
  final Widget? before;

  /// The currency after the text.
  final Widget? after;

  /// Whether [before] or [after] is a [Fluent2FieldOpener] and not a [Fluent2FieldSign].
  final bool isButton;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final isWrong =
        invalid ||
        message != null ||
        (Fluent2FieldScope.maybeOf(context)?.invalid ?? false);
    final m = Fluent2FieldMetrics.of(size, t, appearance);
    final look = Fluent2StyleOf([style, t.textFieldTheme], const {});
    final text = Fluent2FieldMetrics.typeOf(t, size).merge(look.textStyle);
    final off = c.neutralForegroundDisabled;
    final inset = isButton ? Fluent2FieldOpener.insetOf(m) : 0.0;
    Widget box = ListenableBuilder(
      listenable: focusNode,
      builder: (context, editor) => Fluent2FieldFrame(
        appearance: appearance,
        style: style,
        focused: focusNode.hasFocus,
        enabled: enabled,
        invalid: isWrong,
        editable: true,
        minHeight: m.height,
        padding: EdgeInsetsDirectional.only(
          start: m.combined - (before == null ? 0 : inset),
          end: m.combined - (after == null ? 0 : inset),
        ),
        child: Row(
          spacing: m.gap + math.max(m.inner, t.spacing.xxs),
          children: [
            if (before case final before?)
              fluent2InField(context, before, m.height),
            Expanded(child: editor!),
            if (after case final after?)
              fluent2InField(context, after, m.height),
          ],
        ),
      ),
      child: Semantics(
        label: semanticLabel,
        child: Fluent2FieldEditor(
          controller: controller,
          focusNode: focusNode,
          enabled: enabled,
          readOnly: readOnly,
          autofocus: autofocus,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          autofillHints: readOnly ? null : autofillHints,
          style: text.c(enabled ? c.neutralForeground1 : off),
          hint: hintText,
          hintStyle: text.c(
            enabled ? fluent2PlaceholderColor(t, appearance) : off,
          ),
          isError: isWrong,
        ),
      ),
    );
    if (textDirection case final textDirection?) {
      box = Directionality(textDirection: textDirection, child: box);
    }
    final shown = message ?? notice;
    final isError = message != null;
    if (Fluent2ControlHears.isRound(context)) {
      return Fluent2ControlSays(
        message: shown == null ? null : (text: shown, isError: isError),
        child: box,
      );
    }
    // It is there without a message too, so that the editor keeps its state when
    // one comes.
    return Fluent2FormField(
      validationMessage: shown,
      validationState: shown == null
          ? null
          : isError
          ? Fluent2ValidationState.error
          : Fluent2ValidationState.warning,
      size: size,
      child: box,
    );
  }
}

/// The sign of a currency in a field, or a country that can't be changed.
class Fluent2FieldSign extends StatelessWidget {
  /// Shows [text]; a screen reader says [semanticsLabel].
  const Fluent2FieldSign(
    this.text, {
    super.key,
    required this.semanticsLabel,
    required this.size,
    required this.enabled,
    this.style,
  });

  /// What is shown.
  final String text;

  /// What a screen reader says.
  final String semanticsLabel;

  /// The size of the field.
  final Fluent2InputSize size;

  /// Whether the field can be used.
  final bool enabled;

  /// The style of the field.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    return fluent2CapCentred(
      Text(
        text,
        semanticsLabel: semanticsLabel,
        maxLines: 1,
        style: _textOf(t, size, style).c(
          enabled
              ? t.colors.neutralForeground3
              : t.colors.neutralForegroundDisabled,
        ),
      ),
    );
  }
}

/// A button in a field that opens a list: the country of a phone number, or the currency of an amount.
class Fluent2FieldOpener extends StatelessWidget {
  /// A button with [text].
  const Fluent2FieldOpener(
    this.text, {
    super.key,
    required this.semanticLabel,
    required this.isOpen,
    required this.onPressed,
    required this.size,
    required this.appearance,
    this.style,
  });

  /// What is shown, before an arrow.
  final String text;

  /// What a screen reader says.
  final String semanticLabel;

  /// Whether the list is open.
  final bool isOpen;

  /// Opens the list; null disables the button.
  final VoidCallback? onPressed;

  /// The size of the field.
  final Fluent2InputSize size;

  /// How the field's box is drawn.
  final Fluent2InputAppearance appearance;

  /// The style of the field.
  final Fluent2Style? style;

  /// The room round the text in the button, which lies in the field's own at its side.
  static double insetOf(Fluent2FieldMetrics m) =>
      math.min(Fluent2Spacing.xs, m.combined);

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final windows = fluent2OnWindows(t);
    final inset = insetOf(Fluent2FieldMetrics.of(size, t, appearance));
    final text = _textOf(t, size, style);
    return Fluent2Pressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      expanded: isOpen,
      radius: t.radiusSmall,
      childAlignment: AlignmentDirectional.centerStart,
      builder: (context, states) {
        final press = states.press;
        final Color ink, fill;
        if (windows) {
          // `TextControlButtonForeground*` and the subtle fill, as on the
          // buttons at the end of a text box.
          final win = Fluent2WinColors.of(t);
          ink = press.pick(
            win.textFillColorSecondary,
            win.textFillColorSecondary,
            win.textFillColorTertiary,
            win.textFillColorDisabled,
          );
          fill = press.pick(
            c.subtleBackground,
            c.subtleBackgroundHover,
            c.subtleBackgroundPressed,
            c.subtleBackground,
          );
        } else {
          ink = press.pick(
            c.neutralForeground2,
            c.neutralForeground2BrandHover,
            c.neutralForeground2BrandPressed,
            c.neutralForegroundDisabled,
          );
          fill = c.transparentBackground;
        }
        return Container(
          constraints: BoxConstraints(
            minHeight: switch (size) {
              Fluent2InputSize.small => 20,
              Fluent2InputSize.medium => 24,
              Fluent2InputSize.large => 32,
            },
          ),
          padding: EdgeInsets.symmetric(horizontal: inset),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(t.radiusSmall),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: t.spacing.xs,
            children: [
              fluent2CapCentred(
                Text(this.text, maxLines: 1, style: text.c(ink)),
              ),
              Icon(
                size == Fluent2InputSize.small
                    ? Fluent2Icons.chevronDown12
                    : Fluent2Icons.chevronDown16,
                size: size == Fluent2InputSize.small ? 12 : 16,
                color: ink,
              ),
            ],
          ),
        );
      },
    );
  }
}

TextStyle _textOf(
  Fluent2ThemeData t,
  Fluent2InputSize size,
  Fluent2Style? style,
) => Fluent2FieldMetrics.typeOf(
  t,
  size,
).merge(Fluent2StyleOf([style, t.textFieldTheme], const {}).textStyle);
