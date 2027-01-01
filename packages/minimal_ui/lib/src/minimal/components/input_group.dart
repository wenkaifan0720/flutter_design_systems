/// A field with a fixed text or a button in it, a password field and a field
/// for a one-time code.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/cap_label.dart';
import '../helpers/field.dart';
import '../helpers/field_group.dart';
import '../helpers/kit_paint.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../localizations.dart';
import '../theme.dart';
import 'button.dart';
import 'icon_button.dart';
import 'input.dart';
import 'pressable.dart';

/// A text field with something fixed before or after the text, such as
/// `https://`, a unit or a button.
///
/// ```dart
/// MinimalInputGroup(labelText: 'Website', prefixText: 'https://', suffixText: '.com', controller: site)
/// ```
class MinimalInputGroup extends StatefulWidget {
  /// A field with [labelText] above it.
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

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it; the border turns red.
  final String? errorText;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Fixed text before the field's text.
  final String? prefixText;

  /// Fixed text after the field's text.
  final String? suffixText;

  /// Something before the text and after [prefixText], such as an icon.
  final Widget? leading;

  /// Something after the text and before [suffixText], such as a small button.
  final Widget? trailing;

  /// Whether the text is in Geist Mono, for a number, an id or a time.
  final bool mono;

  /// Whether it can be used.
  final bool enabled;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// {@macro minimal.textInputAction}
  final TextInputAction? textInputAction;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard's action button is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Its style, over [MinimalComponentThemes.textField].
  ///
  /// Uses only `backgroundColor`, `sideColor`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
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
  Widget build(BuildContext context) => MinimalFieldGroup(
    labelText: widget.labelText,
    helperText: widget.helperText,
    errorText: widget.errorText,
    hintText: widget.hintText,
    controller: controller,
    focusNode: focusNode,
    prefix: switch (widget.prefixText) {
      final text? => MinimalFieldWords(text),
      null => null,
    },
    suffix: switch (widget.suffixText) {
      final text? => MinimalFieldWords(text),
      null => null,
    },
    leading: widget.leading,
    trailing: widget.trailing,
    mono: widget.mono,
    enabled: widget.enabled,
    keyboardType: widget.keyboardType,
    textInputAction: widget.textInputAction,
    inputFormatters: widget.inputFormatters,
    onChanged: widget.onChanged,
    onSubmitted: widget.onSubmitted,
    style: widget.style,
    autofocus: widget.autofocus,
  );
}

/// A password field with a button that shows the password. The keyboard never
/// learns it.
///
/// ```dart
/// MinimalPasswordField(labelText: 'Password', controller: password, onSubmitted: (_) => signIn())
/// ```
class MinimalPasswordField extends StatefulWidget {
  /// A password field with [labelText] above it.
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

  /// The label above it.
  final String? labelText;

  /// Custom label content. A screen reader reads [labelText], or else the text
  /// in it.
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// Custom hint content. A screen reader reads [hintText], or else the text in
  /// it.
  final Widget? hint;

  /// The help text under it, such as the rules for a new password.
  final String? helperText;

  /// Custom helper content. A screen reader reads [helperText], or else the
  /// text in it.
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// Custom error content; the border turns red. A screen reader reads
  /// [errorText], or else the text in it.
  final Widget? error;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether the password is hidden again when the field loses the focus.
  final bool hideOnBlur;

  /// Whether it is for a new password: the platform then offers a strong one
  /// and not the saved one.
  final bool newPassword;

  /// {@macro minimal.textInputAction}
  final TextInputAction? textInputAction;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard's action button is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Its style, over [MinimalComponentThemes.textField].
  ///
  /// Doesn't use `foregroundColor`, `overlayColor` and `tapTargetSize`.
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
        label: widget.label,
        hintText: widget.hintText,
        hint: widget.hint,
        helperText: widget.helperText,
        helper: widget.helper,
        errorText: widget.errorText,
        error: widget.error,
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

/// A field for a one-time code or a PIN, with a box for each character. Pasting
/// and autofill from a text message work too.
///
/// ```dart
/// MinimalInputOtp(length: 6, labelText: 'Code from your email', onCompleted: verify)
/// ```
class MinimalInputOtp extends StatelessWidget {
  /// A field for [length] characters.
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

  /// How many characters the code has.
  final int length;

  /// How many boxes are joined; when null, two groups for a [length] of 6 or 8
  /// and one group otherwise.
  final int? groupSize;

  /// The label above it, also the name for a screen reader.
  final String? labelText;

  /// The error text under it; the borders turn red.
  final String? errorText;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Called as the code changes.
  final ValueChanged<String>? onChanged;

  /// Called with the code when it is complete.
  final ValueChanged<String>? onCompleted;

  /// Called with the code when the keyboard's action button is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Your own rules for what can be typed, such as capitals only. They run
  /// before the field's own.
  final List<TextInputFormatter> inputFormatters;

  /// What autofill can offer.
  final Iterable<String> autofillHints;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether the characters are hidden, as for a PIN.
  final bool obscureText;

  /// The keyboard to show; it also decides which characters can be typed.
  final TextInputType keyboardType;

  /// Its style, over [MinimalComponentThemes.textField]. `fixedSize` is the
  /// size of one box.
  ///
  /// Uses only `backgroundColor`, `sideColor`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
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
      // A field's least width of 0, a style that names its height alone,
      // says nothing of a box.
      final least = so.minimumSize;
      final face = so.boxSize(
        Size(
          least == null || least.width == 0 ? box.width : least.width,
          least?.height ?? box.height,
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
    return minimalFramedField(
      context,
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

/// The menu with Paste for the code field.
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
