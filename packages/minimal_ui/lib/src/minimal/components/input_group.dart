/// A field and its add-ons as one control, a password field with its
/// show/hide toggle, and a one-time code in boxes, painted on ui_core's
/// input group, password reveal and code field.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/field.dart';
import '../helpers/give_way_row.dart';
import '../helpers/kit_paint.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../helpers/text_entry.dart';
import '../localizations.dart';
import '../shapes.dart';
import '../theme.dart';
import '../helpers/message_reveal.dart';
import 'button.dart';
import 'icon_button.dart';
import 'input.dart';
import 'pressable.dart';

/// A field with add-ons inside one box: a fixed text before or after the
/// value (`https://`, `.com`, `kg`), a glyph, a button. The box is a
/// [MinimalTextField]'s, and so are its states: its rule turns to the focus
/// accent, 1.5 px in from the outline, while anything in it has focus, and
/// the danger rule at rest when [errorText] says. A text add-on stands on the
/// quiet fill behind a hairline, as one part of the box. A tap on the box
/// or a plain add-on puts the caret in the field.
///
/// The behaviour is ui_core's ([RawInputGroup]); Minimal paints it.
/// [style] dresses the box over `components.textField`, as a text field's
/// `style` does.
///
/// ```dart
/// MinimalInputGroup(labelText: 'Website', prefixText: 'https://', suffixText: '.com', controller: site)
/// ```
class MinimalInputGroup extends StatefulWidget {
  /// A group around one field.
  const MinimalInputGroup({
    super.key,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.controller,
    this.focusNode,
    this.prefixText,
    this.suffixText,
    this.leading,
    this.trailing,
    this.mono = false,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.style,
    this.autofocus = false,
  });

  /// The field's name, over the box.
  final String? labelText;

  /// What the empty field shows.
  final String? hintText;

  /// A quiet line under the box; the [errorText] replaces it.
  final String? helperText;

  /// The message under the box; also turns its rule to the destructive colour.
  final String? errorText;

  /// The field's text.
  final TextEditingController? controller;

  /// The field's focus.
  final FocusNode? focusNode;

  /// A fixed text at the box's start, before the value.
  final String? prefixText;

  /// A fixed text at the box's end, after the value.
  final String? suffixText;

  /// A widget at the start, after [prefixText]: a 16 px glyph.
  final Widget? leading;

  /// A widget at the end, before [suffixText]: a small ghost button.
  final Widget? trailing;

  /// Set the value in Geist Mono with tabular figures.
  final bool mono;

  /// Whether it takes input.
  final bool enabled;

  /// The keyboard the platform shows.
  final TextInputType? keyboardType;

  /// {@macro minimal.textInputAction}
  final TextInputAction? textInputAction;

  /// What the field lets through as it is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called with the text as it changes.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard's action submits the text.
  final ValueChanged<String>? onSubmitted;

  /// The box's style, over `components.textField`.
  /// It reads `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final MinimalStyle? style;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  @override
  State<MinimalInputGroup> createState() => _MinimalInputGroupState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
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
      ..add(StringProperty('prefixText', prefixText, defaultValue: null))
      ..add(StringProperty('suffixText', suffixText, defaultValue: null))
      ..add(FlagProperty('mono', value: mono, ifTrue: 'mono'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

class _MinimalInputGroupState extends State<MinimalInputGroup>
    with MinimalFieldOwner<MinimalInputGroup> {
  @override
  TextEditingController? get externalController => widget.controller;

  @override
  FocusNode? get externalFocusNode => widget.focusNode;

  @override
  void didUpdateWidget(MinimalInputGroup old) {
    super.didUpdateWidget(old);
    syncField(oldController: old.controller, oldFocusNode: old.focusNode);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final label = widget.labelText;
    final error = widget.errorText;
    final valueStyle = widget.mono ? t.monoValue : t.body;
    final ink = widget.enabled ? t.foreground : t.mutedForeground;
    // The group's resting style: its words' `textStyle` and the room
    // (`padding`) its line keeps from the rim.
    final rest = RawStyleOf([widget.style, t.components.textField], const {});
    final room = rest.paddingIn(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final startRoom = room == null
        ? MinimalFieldMetrics.inset
        : (rtl ? room.right : room.left);
    final endRoom = room == null
        ? MinimalFieldMetrics.inset
        : (rtl ? room.left : room.right);

    Widget field = MinimalBareTextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: widget.autofocus,
      enabled: widget.enabled,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      inputFormatters: widget.inputFormatters,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      style: rest.text(valueStyle, ink),
      hint: widget.hintText,
      hintStyle: rest.text(valueStyle, t.mutedForeground),
    );
    // The line by its capitals: caret, hint and taps move with it.
    field = minimalCapLabel(field);

    Widget addOn(String text, {required bool start}) {
      final side = minimalLineSide(t.border, t.hairline);
      return Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(
          horizontal: MinimalFieldMetrics.inset,
        ),
        // The muted words behind a hairline say it is fixed; no grey well.
        decoration: BoxDecoration(
          border: BorderDirectional(
            end: start ? side : BorderSide.none,
            start: start ? BorderSide.none : side,
          ),
        ),
        // On the typed text's capitals, as the field beside it is.
        child: minimalCapLabel(
          Text(
            text,
            style: rest.text(valueStyle, t.mutedForeground),
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
    }

    final prefix = widget.prefixText;
    final suffix = widget.suffixText;
    final lead = widget.leading;
    final end = widget.trailing;
    // The field takes the room its add-ons leave; in a narrow column (or
    // at large text) the add-ons' words give way before the field drops
    // under a touch target's width, so the group never overflows.
    final cells = <Widget>[];
    final fixed = <int>{};
    void hold(Widget cell) {
      fixed.add(cells.length);
      cells.add(cell);
    }

    if (prefix != null) {
      // Heard after the field's name, as the words it is read with.
      cells.add(addOn(prefix, start: true));
    }
    hold(SizedBox.square(dimension: startRoom));
    if (lead != null) {
      hold(Center(child: lead));
      hold(const SizedBox.square(dimension: MinimalSpacing.s8));
    }
    final grow = cells.length;
    cells.add(Center(child: MinimalFieldTarget(child: field)));
    if (end != null) {
      hold(const SizedBox.square(dimension: MinimalSpacing.s4));
      hold(Center(child: end));
      hold(const SizedBox.square(dimension: MinimalSpacing.s2));
    } else {
      hold(SizedBox.square(dimension: endRoom));
    }
    if (suffix != null) {
      cells.add(addOn(suffix, start: false));
    }
    final row = IntrinsicHeight(
      child: MinimalGiveWayRow(
        stretch: true,
        fixed: fixed,
        grow: grow,
        growMin: minimalTapTargetHeight(context),
        children: cells,
      ),
    );

    final group = RawInputGroup(
      focusNode: focusNode,
      enabled: widget.enabled,
      isError: error != null || MinimalFieldErrorScope.of(context),
      child: row,
      builder: (context, states, child) {
        final so = RawStyleOf([widget.style, t.components.textField], states);
        final shape = so.outline(t, RawCorner.small);
        final within = states.contains(WidgetState.focused);
        return Container(
          // A style's `fixedSize` and `maximumSize` hold the group as
          // `minimumSize` grows it.
          constraints: so.boxConstraints(
            BoxConstraints(
              minHeight:
                  so.minimumSize?.height ??
                  minimalGrownHeight(
                    context,
                    t.density.height(MinimalChromeMetrics.control),
                  ),
            ),
          ),
          decoration: minimalFrame(
            shape,
            fill: so.backgroundColor ?? (states.off ? t.sunken : t.card),
            side: so.borderSide(
              states.wrong
                  ? t.destructive
                  : within
                  ? t.ring
                  : t.border,
              t.borderWidth,
            ),
          ),
          foregroundDecoration: minimalFocusEdge(
            t,
            shown: within,
            invalid: states.wrong,
            shape: shape,
          ),
          child: minimalClip(
            // Right inside the side the frame draws (a style's own width).
            MinimalShapes.inset(
              shape,
              so.borderSide(t.border, t.borderWidth).width,
            ),
            child: Padding(
              padding:
                  EdgeInsets.all(so.borderSide(t.border, t.borderWidth).width) +
                  EdgeInsets.only(
                    top: room?.top ?? 0,
                    bottom: room?.bottom ?? 0,
                  ),
              child: child,
            ),
          ),
        );
      },
    );

    return _framed(
      t,
      label: label,
      helper: widget.helperText,
      error: error,
      enabled: widget.enabled,
      focusNode: focusNode,
      // At a finger the group stands in a band as tall as the floor, its
      // add-ons a finger wide.
      child: minimalTapStrip(context, group),
    );
  }
}

/// A field's label over it and its message under it, as a
/// [MinimalTextField] sets them; dimmed whole when disabled. ui_core's
/// decorator names the control by the label and gives it the error and the
/// help as its hint; Minimal draws the text.
Widget _framed(
  MinimalThemeData t, {
  required String? label,
  required String? helper,
  required String? error,
  required bool enabled,
  required Widget child,
  FocusNode? focusNode,
  bool invalid = false,
}) {
  final column = RawInputDecorator(
    labelText: label,
    helperText: helper,
    errorText: error,
    isError: invalid,
    enabled: enabled,
    focusNode: focusNode,
    child: child,
    builder: (context, parts) {
      final name = parts.label;
      final message = parts.error ?? parts.helper;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (name != null) ...[
            DefaultTextStyle.merge(
              style: t.caption.medium.c(t.foreground),
              child: name,
            ),
            const SizedBox.square(dimension: MinimalChromeMetrics.iconGap),
          ],
          parts.control,
          // The line grows open and fades in (and out), never jumps.
          MinimalMessageReveal(
            id: parts.errorText,
            child: !(message != null)
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(
                      top: MinimalChromeMetrics.iconGap,
                    ),
                    child: DefaultTextStyle.merge(
                      style: t.caption.c(
                        parts.errorText != null
                            ? t.destructiveText
                            : t.mutedForeground,
                      ),
                      child: message,
                    ),
                  ),
          ),
        ],
      );
    },
  );
  return enabled ? column : Opacity(opacity: t.disabledOpacity, child: column);
}

/// A password field: a [MinimalTextField] that hides what is typed, and at
/// its end an eye that shows it (and hides it again), announced as Show
/// password or Hide password. The field keeps its focus and caret as it
/// flips; the keyboard never learns a shown password. With [hideOnBlur] a
/// shown password hides again when focus leaves the field.
///
/// The behaviour is ui_core's ([RawPasswordReveal]); Minimal paints it.
/// [style] dresses the box over `components.textField`.
///
/// ```dart
/// MinimalPasswordField(labelText: 'Password', controller: password, onSubmitted: (_) => signIn())
/// ```
class MinimalPasswordField extends StatefulWidget {
  /// A password field.
  const MinimalPasswordField({
    super.key,
    this.labelText,
    this.label,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.controller,
    this.focusNode,
    this.enabled = true,
    this.autofocus = false,
    this.hideOnBlur = false,
    this.newPassword = false,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.style,
  });

  /// The field's name, over the box.
  final String? labelText;

  /// The label as a widget, in [labelText]'s place (as
  /// [MinimalTextField.label]).
  final Widget? label;

  /// What the empty field shows.
  final String? hintText;

  /// The hint as a widget, in [hintText]'s place (as
  /// [MinimalTextField.hint]).
  final Widget? hint;

  /// A quiet line under the box (the rules a new password keeps); the
  /// [errorText] replaces it.
  final String? helperText;

  /// The help as a widget, in [helperText]'s place (as
  /// [MinimalTextField.helper]).
  final Widget? helper;

  /// The message under the box.
  final String? errorText;

  /// The error as a widget, in [errorText]'s place (as
  /// [MinimalTextField.error]).
  final Widget? error;

  /// The password.
  final TextEditingController? controller;

  /// The field's focus.
  final FocusNode? focusNode;

  /// Whether it takes input.
  final bool enabled;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// Whether a shown password hides when focus leaves the field.
  final bool hideOnBlur;

  /// A password being made (sign-up, a change): the platform offers a strong
  /// one rather than the saved one.
  final bool newPassword;

  /// {@macro minimal.textInputAction}
  final TextInputAction? textInputAction;

  /// Called with the text as it changes.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard's action submits it.
  final ValueChanged<String>? onSubmitted;

  /// The box's style, over `components.textField`.
  /// It reads `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize`, `depth` and `shadows`.
  final MinimalStyle? style;

  @override
  State<MinimalPasswordField> createState() => _MinimalPasswordFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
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
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(FlagProperty('hideOnBlur', value: hideOnBlur, ifTrue: 'hideOnBlur'))
      ..add(
        FlagProperty('newPassword', value: newPassword, ifTrue: 'newPassword'),
      )
      ..add(
        EnumProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

class _MinimalPasswordFieldState extends State<MinimalPasswordField> {
  FocusNode? _owned;

  FocusNode get _focus => widget.focusNode ?? (_owned ??= FocusNode());

  @override
  void dispose() {
    _owned?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = MinimalLocalizations.of(context);
    return RawPasswordReveal(
      focusNode: _focus,
      hideOnBlur: widget.hideOnBlur,
      showLabel: words.showPassword,
      hideLabel: words.hidePassword,
      builder: (context, password) => MinimalTextField(
        labelText: widget.labelText,
        hintText: widget.hintText,
        helperText: widget.helperText,
        errorText: widget.errorText,
        controller: widget.controller,
        focusNode: _focus,
        enabled: widget.enabled,
        autofocus: widget.autofocus,
        obscureText: password.obscured,
        enableSuggestions: false,
        autocorrect: false,
        keyboardType: TextInputType.visiblePassword,
        textInputAction: widget.textInputAction,
        autofillHints: [
          widget.newPassword
              ? AutofillHints.newPassword
              : AutofillHints.password,
        ],
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        style: widget.style,
        trailing: MinimalIconButton(
          MinimalGlyph(password.obscured ? RawGlyph.reveal : RawGlyph.conceal),
          semanticLabel: password.toggleLabel,
          size: MinimalButtonSize.small,
          onPressed: widget.enabled ? password.toggle : null,
        ),
      ),
    );
  }
}

/// A one-time code (a sign-in code, a PIN) as a row of boxes over one
/// input: paste, the platform's SMS autofill and Backspace work as in any
/// field. The boxes join edge to edge in groups of [groupSize] (three and
/// three for six), a short dash between groups: a group is one outline,
/// its boxes split by single hairlines. A box prints its figure in Geist Mono; the box the next
/// figure goes in wears the focus colour, with a caret while it is empty.
/// [errorText] turns every border to the destructive colour and prints its message under
/// the boxes. A long press or a secondary click offers Paste, in Minimal's
/// menu, while the clipboard holds text.
///
/// The behaviour is ui_core's ([RawOtpField]); Minimal paints it. The
/// boxes read `components.textField` (fill, edge or side, shape).
///
/// ```dart
/// MinimalInputOtp(length: 6, labelText: 'Code from your email', onCompleted: verify)
/// ```
class MinimalInputOtp extends StatelessWidget {
  /// A code of [length] boxes.
  const MinimalInputOtp({
    super.key,
    this.length = 6,
    this.groupSize,
    this.labelText,
    this.errorText,
    this.focusNode,
    this.onChanged,
    this.onCompleted,
    this.onSubmitted,
    this.inputFormatters = const [],
    this.autofillHints = const [AutofillHints.oneTimeCode],
    this.enabled = true,
    this.autofocus = false,
    this.obscureText = false,
    this.keyboardType = TextInputType.number,
    this.style,
  }) : assert(length > 0, 'a code has at least one box'),
       assert(
         groupSize == null || groupSize > 0,
         'a group joins at least one box',
       );

  /// How many boxes.
  final int length;

  /// How many boxes a group joins; null: halves for an even [length] of 6 or
  /// 8, one group otherwise.
  final int? groupSize;

  /// The code's name, over the boxes; also what a screen reader calls it.
  final String? labelText;

  /// The message under the boxes; also turns their borders to the destructive colour.
  final String? errorText;

  /// The input's focus.
  final FocusNode? focusNode;

  /// Called with the code as it changes.
  final ValueChanged<String>? onChanged;

  /// Called once each time the code becomes whole.
  final ValueChanged<String>? onCompleted;

  /// Called with the code when the keyboard's action key is pressed.
  final ValueChanged<String>? onSubmitted;

  /// The caller's formatters (upper-casing letters, say), run before the
  /// code's own filter and length, which have the last word.
  final List<TextInputFormatter> inputFormatters;

  /// What autofill may offer; a one-time code by default.
  final Iterable<String> autofillHints;

  /// Whether it takes input.
  final bool enabled;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// Whether the figures are hidden (a PIN).
  final bool obscureText;

  /// The keyboard the platform shows.
  final TextInputType keyboardType;

  /// The boxes' style, over `components.textField`.
  /// It reads `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  /// `padding` doesn't apply: each box centres its figure, and `fixedSize`
  /// sizes the box.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final words = MinimalLocalizations.of(context);
    final group =
        groupSize ?? (length == 6 || length == 8 ? length ~/ 2 : length);
    const box = Size(36, 40);
    // Each group is one frame in the field's state; a box draws only the
    // hairline it shares with the box before it (one line, never two), and
    // the box the next figure goes in rings itself over the frame.
    // Its own message, or a form field's round it.
    final wrong = errorText != null || MinimalFieldErrorScope.of(context);
    final frame = RawStyleOf([
      style,
      t.components.textField,
    ], minimalStates(enabled: enabled, error: wrong));
    final whole = frame.outline(t, RawCorner.small);
    final held = frame.heldCorners(t, RawCorner.small);
    final edge = frame.borderSide(
      wrong ? t.destructive : t.border,
      t.borderWidth,
    );

    Widget slot(RawOtpSlot s) {
      final so = RawStyleOf(
        [style, t.components.textField],
        minimalStates(
          enabled: s.enabled,
          focused: s.active && s.focused,
          error: s.isError,
        ),
      );
      final at = s.index % group;
      final count = s.index ~/ group == (length - 1) ~/ group
          ? length - (length - 1) ~/ group * group
          : group;
      final cell = held == null
          ? minimalCell(whole, index: at, count: count)
          : minimalHeldCell(t, held, index: at, count: count);
      final active = s.active && s.focused;
      // A box 36 × 40, or as a style's `minimumSize`, `fixedSize` and
      // `maximumSize` hold it.
      final face = so.boxSize(
        Size(
          so.minimumSize?.width ?? box.width,
          so.minimumSize?.height ?? box.height,
        ),
      );
      return Container(
        width: face.width,
        height: face.height,
        alignment: Alignment.center,
        decoration: at == 0
            ? null
            : BoxDecoration(border: BorderDirectional(start: edge)),
        // In error the box the next figure goes in keeps the destructive
        // colour, as a text field's focus does.
        foregroundDecoration: active
            ? minimalFrame(
                cell,
                side: so.borderSide(
                  s.isError ? t.destructive : t.ring,
                  MinimalFieldMetrics.focusEdge,
                ),
              )
            : null,
        // A figure by its capitals, on the cell's middle (a bullet, which has
        // none, by its line).
        child: s.filled
            ? s.obscured
                  ? Text(
                      '•',
                      style: so.text(
                        t.monoValue.copyWith(fontSize: 16),
                        t.foreground,
                      ),
                    )
                  : minimalCapLabel(
                      Text(
                        s.character,
                        style: so.text(
                          t.monoValue.copyWith(fontSize: 16),
                          t.foreground,
                        ),
                      ),
                    )
            : active
            ? Container(
                width: MinimalFieldMetrics.cursor,
                height: 16,
                color: t.primary,
              )
            : null,
      );
    }

    final field = RawOtpField(
      length: length,
      focusNode: focusNode,
      onChanged: onChanged,
      onCompleted: onCompleted,
      onSubmitted: onSubmitted,
      inputFormatters: inputFormatters,
      autofillHints: autofillHints,
      enabled: enabled,
      autofocus: autofocus,
      isError: wrong,
      obscureText: obscureText,
      keyboardType: keyboardType,
      semanticLabel: labelText ?? words.oneTimeCode,
      contextMenuBuilder: (context, anchors, items) =>
          _CodeMenu(anchors: anchors, items: items),
      slotBuilder: (context, s) => slot(s),
      layoutBuilder: (context, slots) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var g = 0; g < slots.length; g += group) ...[
            if (g > 0)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: MinimalSpacing.s8,
                ),
                child: Container(width: 8, height: 1.5, color: t.textTertiary),
              ),
            // A DecoratedBox, not a Container: the boxes lie on the frame's
            // rim, so a ringed box covers it rather than sitting inside it.
            DecoratedBox(
              decoration: minimalFrame(
                whole,
                fill: frame.backgroundColor ?? (enabled ? t.card : t.sunken),
                side: edge,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: slots.sublist(g, math.min(g + group, slots.length)),
              ),
            ),
          ],
        ],
      ),
    );
    return _framed(
      t,
      label: labelText,
      helper: null,
      error: errorText,
      enabled: enabled,
      focusNode: focusNode,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: MinimalTapBand(child: field),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('length', length, defaultValue: 6))
      ..add(IntProperty('groupSize', groupSize, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onCompleted',
          onCompleted,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
        ),
      )
      ..add(IterableProperty<String>('autofillHints', autofillHints))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        FlagProperty('obscureText', value: obscureText, ifTrue: 'obscureText'),
      )
      ..add(
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
          defaultValue: TextInputType.number,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// The code field's menu at the press: Minimal's card of 32 px items, kept
/// on screen. Paste is the one item ui_core offers; its word is the
/// framework's, in the app's language.
class _CodeMenu extends StatelessWidget {
  const _CodeMenu({required this.anchors, required this.items});

  final TextSelectionToolbarAnchors anchors;
  final List<ContextMenuButtonItem> items;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final paste = RawWidgetsLocalizations.of(context).pasteButtonLabel;
    final margin =
        MediaQuery.paddingOf(context) + const EdgeInsets.all(MinimalSpacing.s8);
    return Padding(
      padding: margin,
      child: CustomSingleChildLayout(
        delegate: DesktopTextSelectionToolbarLayoutDelegate(
          anchor: anchors.primaryAnchor - Offset(margin.left, margin.top),
        ),
        child: MinimalKitPanel(
          padding: const EdgeInsets.all(MinimalSpacing.s4),
          width: 160,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final item in items)
                MinimalPressable(
                  onPressed: item.onPressed,
                  shape: minimalKitRowShape(t),
                  child: MinimalKitRow(
                    states: const {},
                    label: Text(item.label ?? paste),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
