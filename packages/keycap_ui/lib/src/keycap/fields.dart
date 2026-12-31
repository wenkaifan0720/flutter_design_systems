/// Keycap's search field, password field, input group, field for a one-time
/// code and stepper, and the label and the texts round a control.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'editing.dart';
import 'cap.dart';
import 'parts/backlight.dart';
import 'dates.dart' show KeycapDatePicker;
import 'parts/small_key.dart';
import 'select.dart' show KeycapSelect;
import 'text_field.dart';
import 'theme.dart';

// The ui_core types these parts' APIs take, through the look's barrel.
export 'package:ui_core/ui_core.dart' show RawPasswordController;
export 'package:ui_core/ui_core.dart' show RawOtpController;

/// A search field, with a button to clear the text.
///
/// ```dart
/// KeycapSearchField(hintText: 'Search notes', onChanged: search)
/// ```
class KeycapSearchField extends StatefulWidget {
  /// A search field.
  const KeycapSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText,
    this.hint,
    this.semanticLabel,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.enabled = true,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Shown while it is empty.
  final String? hintText;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// The name for a screen reader; null says "Search" in the user's language.
  final String? semanticLabel;

  /// Called as the text changes, also when it is cleared.
  final ValueChanged<String>? onChanged;

  /// Called when the text is submitted.
  final ValueChanged<String>? onSubmitted;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether it can be used.
  final bool enabled;

  /// The style; it overrides [KeycapThemeData.textFieldStyle]. Uses only
  /// `backgroundColor`, `foregroundColor`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle` and `iconSize`.
  final KeycapStyle? style;

  @override
  State<KeycapSearchField> createState() => _KeycapSearchFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _KeycapSearchFieldState extends State<KeycapSearchField> {
  TextEditingController? _own;

  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(KeycapSearchField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _own)?.removeListener(_changed);
      _controller.addListener(_changed);
    }
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _controller.removeListener(_changed);
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final empty = _controller.text.isEmpty;
    // A node of its own round the field and its clear key, so the entry
    // keeps its node as the key comes and goes. Not a text field itself:
    // the entry inside is the one, and on the web a second text node with
    // no enabled state is a disabled input over the field.
    return Semantics(
      container: true,
      child: RawEscapeClears(
        child: KeycapTextField(
          controller: _controller,
          focusNode: widget.focusNode,
          hintText: widget.hintText,
          hint: widget.hint,
          semanticLabel: widget.semanticLabel ?? words.searchFieldLabel,
          leading: keycapGlyph(context, RawGlyph.search),
          trailing: empty || !widget.enabled
              ? null
              : KeycapSmallKey(
                  icon: keycapGlyph(context, RawGlyph.clear),
                  semanticLabel: words.clearButtonTooltip,
                  onPressed: () {
                    _controller.clear();
                    widget.onChanged?.call('');
                  },
                ),
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          textInputAction: TextInputAction.search,
          autofocus: widget.autofocus,
          enabled: widget.enabled,
          style: widget.style,
        ),
      ),
    );
  }
}

/// A password field, with a button that shows and hides the text.
///
/// ```dart
/// KeycapPasswordField(labelText: 'Password', onChanged: setPassword)
/// ```
class KeycapPasswordField extends StatelessWidget {
  /// A password field.
  const KeycapPasswordField({
    super.key,
    this.controller,
    this.focusNode,
    this.passwordController,
    this.labelText,
    this.label,
    this.helper,
    this.error,
    this.hintText,
    this.hint,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.autofillHints = const [AutofillHints.password],
    this.enabled = true,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Shows and hides the text from your code; null creates one.
  final RawPasswordController? passwordController;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Shown while it is empty.
  final String? hintText;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the text is submitted.
  final ValueChanged<String>? onSubmitted;

  /// What the platform can fill in: a password by default. For a new password,
  /// use [AutofillHints.newPassword].
  final Iterable<String> autofillHints;

  /// Whether it can be used.
  final bool enabled;

  /// The style; it overrides [KeycapThemeData.textFieldStyle]. Uses only
  /// `backgroundColor`, `foregroundColor`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle` and `iconSize`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) => RawPasswordReveal(
    controller: passwordController,
    focusNode: focusNode,
    builder: (context, password) => KeycapTextField(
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
      obscureText: password.obscured,
      autofillHints: autofillHints,
      keyboardType: TextInputType.visiblePassword,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      enabled: enabled,
      style: style,
      trailing: KeycapSmallKey(
        icon: keycapGlyph(
          context,
          password.obscured ? RawGlyph.reveal : RawGlyph.conceal,
        ),
        semanticLabel: password.toggleLabel,
        toggled: !password.obscured,
        onPressed: enabled ? password.toggle : null,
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

/// A text field with a fixed text before or after it, such as "https://" or
/// "kg".
///
/// ```dart
/// KeycapInputGroup(labelText: 'Goal', suffixText: 'words a day', keyboardType: TextInputType.number)
/// ```
class KeycapInputGroup extends StatefulWidget {
  /// A text field with a [prefixText], a [suffixText] or both.
  const KeycapInputGroup({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.label,
    this.helper,
    this.error,
    this.hintText,
    this.hint,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.prefixText,
    this.suffixText,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.inputFormatters,
    this.enabled = true,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Shown while it is empty.
  final String? hintText;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The name for a screen reader, if there is no [labelText].
  final String? semanticLabel;

  /// A text before the field, such as "https://".
  final String? prefixText;

  /// A text after the field, such as "ml".
  final String? suffixText;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the text is submitted.
  final ValueChanged<String>? onSubmitted;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether it can be used.
  final bool enabled;

  /// The style; it overrides [KeycapThemeData.textFieldStyle]. Uses only
  /// `backgroundColor`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`
  /// and `textStyle`.
  final KeycapStyle? style;

  @override
  State<KeycapInputGroup> createState() => _KeycapInputGroupState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('prefixText', prefixText, defaultValue: null))
      ..add(StringProperty('suffixText', suffixText, defaultValue: null));
  }
}

class _KeycapInputGroupState extends State<KeycapInputGroup> {
  TextEditingController? _own;
  FocusNode? _ownFocus;

  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'KeycapInputGroup'));

  @override
  void dispose() {
    _own?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    // Its own error, or the error of a field round it.
    final wrong =
        widget.errorText != null || RawInputDecorator.isErrorOf(context);
    final sized = RawStyleOf([widget.style, theme.textFieldStyle], const {});
    final pad = KeycapSpacing.medium + theme.density.paddingDelta / 2;
    final entryPad =
        sized.padding(Directionality.of(context)) ??
        EdgeInsets.symmetric(horizontal: pad);
    final ink = widget.enabled ? c.text : c.textDisabled;
    final words = theme.textTheme.body.merge(sized.textStyle);
    final printed = words.copyWith(
      color: widget.enabled ? c.textMuted : c.textDisabled,
    );
    // The add-ons keep their words whole: they take their own width and
    // the entry keeps at least a third of the well; where large text leaves
    // them too little, their words print smaller to fit, never cut.
    TextScaler addOnScaler(double width) {
      final scaler = MediaQuery.textScalerOf(context);
      final painter = TextPainter(
        textDirection: Directionality.of(context),
        textScaler: scaler,
        locale: Localizations.maybeLocaleOf(context),
        maxLines: 1,
      );
      final drawn = DefaultTextStyle.of(context).style.merge(printed);
      var words = 0.0;
      for (final text in [?widget.prefixText, ?widget.suffixText]) {
        painter
          ..text = TextSpan(text: text, style: drawn)
          ..layout();
        words += painter.width;
      }
      painter.dispose();
      final ends =
          (widget.prefixText == null ? 0 : 2 * pad + 1) +
          (widget.suffixText == null ? 0 : 2 * pad + 1);
      final room = width * 2 / 3 - ends;
      if (words <= room || words <= 0 || room <= 1) return scaler;
      final size = drawn.fontSize ?? 14;
      // A pixel spare: text widths round, and a word a hair too wide cuts.
      return TextScaler.linear(scaler.scale(size) / size * (room - 1) / words);
    }

    Widget addOn(
      String words, {
      required bool start,
      required double most,
      required TextScaler scaler,
    }) => ConstrainedBox(
      constraints: BoxConstraints(maxWidth: most),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!start) _Hairline(color: c.hairline),
          Flexible(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: pad),
              child: RawCapCenter(
                // The entry's node says the words, after its name.
                child: ExcludeSemantics(
                  child: Text(
                    words,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textScaler: scaler,
                    style: printed,
                  ),
                ),
              ),
            ),
          ),
          if (start) _Hairline(color: c.hairline),
        ],
      ),
    );
    return KeycapField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      label: widget.label,
      helper: widget.helper,
      error: widget.error,
      enabled: widget.enabled,
      focusNode: _focus,
      child: RawInputGroup(
        focusNode: _focus,
        enabled: widget.enabled,
        isError: wrong,
        builder: (context, states, child) {
          final layered = RawStyleOf([
            widget.style,
            theme.textFieldStyle,
          ], states);
          final focused = states.contains(WidgetState.focused);
          return KeycapWell(
            outlineStyle: widget.error == null
                ? layered
                : layered.at({...states, WidgetState.error}),
            radius: BorderRadius.circular(theme.radius(RawCorner.small)),
            backgroundColor:
                layered.backgroundColor ??
                (widget.enabled ? null : Color.lerp(c.well, c.background, 0.6)),
            borderColor: focused ? keycapFocusLight(c) : null,
            child: child,
          );
        },
        child: keycapSized(
          sized,
          SizedBox(
            height: keycapControlSize(
              sized,
              Size(
                0,
                KeycapMetrics.grown(
                  context,
                  sized.minimumSize?.height ?? theme.controlHeight,
                  theme.textTheme.body,
                ),
              ),
            ).height,
            child: LayoutBuilder(
              builder: (context, box) {
                final scaler = addOnScaler(box.maxWidth);
                final most = box.maxWidth * 2 / 3;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.prefixText != null)
                      addOn(
                        widget.prefixText!,
                        start: true,
                        most: most,
                        scaler: scaler,
                      ),
                    Expanded(
                      child: Padding(
                        padding: entryPad,
                        child: RawCapCenter(
                          child: Semantics(
                            container: true,
                            // The name, then the add-ons' words: merged into
                            // a field's node, add-ons of their own would come
                            // first.
                            label: [
                              ?(widget.semanticLabel ??
                                  widget.labelText ??
                                  keycapTextOf(widget.label)),
                              ?widget.prefixText,
                              ?widget.suffixText,
                            ].join('\n'),
                            child: RawTextEntryBox(
                              minHeight: KeycapMetrics.grown(
                                context,
                                theme.controlHeight,
                                theme.textTheme.body,
                              ),
                              controller: _controller,
                              hint:
                                  widget.hint == null && widget.hintText == null
                                  ? null
                                  : keycapText(
                                      widget.hint ?? Text(widget.hintText!),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: words.copyWith(color: c.textMuted),
                                    ),
                              child: RawTextField(
                                controller: _controller,
                                focusNode: _focus,
                                // What Material's field laid under the look's words, the words winning.
                                style: _materialBody.merge(
                                  words.copyWith(color: ink),
                                ),
                                cursorColor: c.accent.top,
                                cursorWidth: 2,
                                keyboardType: widget.keyboardType,
                                inputFormatters: widget.inputFormatters,
                                onChanged: widget.onChanged,
                                onSubmitted: widget.onSubmitted,
                                enabled: widget.enabled,
                                keyboardAppearance: c.brightness,
                                contextMenuBuilder:
                                    KeycapTextContextMenu.editable,
                                selectionControls:
                                    KeycapTextSelectionControls.of(
                                      defaultTargetPlatform,
                                    ),
                                magnifierConfiguration:
                                    KeycapTextMagnifier.configuration,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (widget.suffixText != null)
                      addOn(
                        widget.suffixText!,
                        start: false,
                        most: most,
                        scaler: scaler,
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Hairline extends StatelessWidget {
  const _Hairline({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: KeycapSpacing.small),
    child: SizedBox(width: 1, child: ColoredBox(color: color)),
  );
}

/// A field for a one-time code, with a box for each character. The code can be
/// typed or pasted.
///
/// ```dart
/// KeycapOtpField(onCompleted: verify)
/// ```
class KeycapOtpField extends StatelessWidget {
  /// A field for a code of [length] characters.
  const KeycapOtpField({
    super.key,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onCompleted,
    this.semanticLabel,
    this.invalid = false,
    this.enabled = true,
    this.autofocus = false,
    this.obscureText = false,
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

  /// Called with the complete code.
  final ValueChanged<String>? onCompleted;

  /// The name for a screen reader; null says "One-time code" in the user's
  /// language.
  final String? semanticLabel;

  /// Whether the code is wrong. The boxes then show an error.
  final bool invalid;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether the characters are hidden.
  final bool obscureText;

  /// The style; it overrides [KeycapThemeData.textFieldStyle]. It is for each
  /// box. Uses only `backgroundColor`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final h = KeycapMetrics.grown(
      context,
      theme.controlHeight,
      theme.textTheme.figure.copyWith(fontSize: 20),
    );
    // A slot widens by what one figure gains as text grows, not with its
    // height: six still sit in a phone's row at 200%.
    final grows = MediaQuery.textScalerOf(context).scale(20) - 20;
    final w = (theme.controlHeight * 0.8 + grows * 0.6).ceilToDouble();
    return RawOtpField(
      length: length,
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onCompleted: onCompleted,
      semanticLabel: semanticLabel,
      isError: invalid || RawInputDecorator.isErrorOf(context),
      enabled: enabled,
      autofocus: autofocus,
      obscureText: obscureText,
      layoutBuilder: (context, slots) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, slot) in slots.indexed) ...[
            if (i > 0)
              SizedBox(
                width: length == 6 && i == 3
                    ? KeycapSpacing.medium
                    : KeycapMetrics.keyGap,
              ),
            slot,
          ],
        ],
      ),
      slotBuilder: (context, slot) {
        final here = slot.focused && slot.active;
        final states = <WidgetState>{
          if (!slot.enabled) WidgetState.disabled,
          if (here) WidgetState.focused,
          if (slot.isError) WidgetState.error,
        };
        final layered = RawStyleOf([style, theme.textFieldStyle], states);
        return SizedBox.fromSize(
          size: keycapControlSize(layered, Size(w, h)),
          child: KeycapWell(
            outlineStyle: layered,
            radius: BorderRadius.circular(theme.radius(RawCorner.small)),
            backgroundColor:
                layered.backgroundColor ??
                (slot.enabled ? null : Color.lerp(c.well, c.background, 0.6)),
            borderColor: here ? keycapFocusLight(c) : null,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  slot.obscured && slot.filled ? '•' : slot.character,
                  style: theme.textTheme.figure
                      .copyWith(fontSize: 20)
                      .merge(layered.textStyle)
                      .copyWith(color: slot.enabled ? c.text : c.textDisabled),
                ),
                if (here && !slot.filled)
                  Positioned(
                    bottom: KeycapSpacing.small + 2,
                    child: SizedBox(
                      width: w * 0.4,
                      height: 2,
                      child: ColoredBox(color: c.accent.top),
                    ),
                  ),
              ],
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
      ..add(IntProperty('length', length))
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

/// A number with a button on each side to make it smaller and larger.
///
/// ```dart
/// KeycapStepper(value: copies, min: 1, max: 20, onChanged: (v) => setState(() => copies = v), semanticLabel: 'Copies')
/// ```
class KeycapStepper extends StatelessWidget {
  /// A stepper from [min] to [max], at [value].
  const KeycapStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.step = 1,
    this.fractionDigits,
    this.semanticLabel,
    this.unit,
    this.focusNode,
    this.style,
    this.errorText,
  });

  /// The number; null if it is empty.
  final double? value;

  /// Called with the new number; null disables it.
  final ValueChanged<double?>? onChanged;

  /// The smallest number; null sets no limit.
  final double? min;

  /// The largest number; null sets no limit.
  final double? max;

  /// How much a button changes it. It stops at [min] and [max].
  final double step;

  /// The number of decimals; null shows none if [step] is a whole number.
  final int? fractionDigits;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// A unit after the number, such as "min".
  final String? unit;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The style; it overrides [KeycapThemeData.textFieldStyle]. It is for the
  /// field between the buttons.
  final KeycapStyle? style;

  /// The error text under it. In a [KeycapField], set the error there.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final errorText = this.errorText;
    if (errorText == null) return _stepper(context);
    // The field writes the message; the number inside it takes the error.
    return KeycapField(
      errorText: errorText,
      enabled: onChanged != null,
      mergeSemantics: false,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Builder(builder: _stepper),
      ),
    );
  }

  Widget _stepper(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final sized = RawStyleOf([style, theme.textFieldStyle], const {});
    final box = keycapControlSize(
      sized,
      Size(
        unit == null ? 72 : 104,
        KeycapMetrics.grown(context, theme.controlHeight, theme.textTheme.body),
      ),
    );
    final h = box.height;
    return RawNumberField(
      value: value,
      onChanged: onChanged,
      min: min,
      max: max,
      step: step,
      fractionDigits: fractionDigits,
      focusNode: focusNode,
      semanticLabel: semanticLabel,
      layoutBuilder: (context, field, decrement, increment) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          decrement,
          const SizedBox(width: KeycapMetrics.keyGap),
          field,
          const SizedBox(width: KeycapMetrics.keyGap),
          increment,
        ],
      ),
      fieldBuilder: (context, d) {
        final layered = RawStyleOf([style, theme.textFieldStyle], d.states);
        final enabled = !d.states.contains(WidgetState.disabled);
        final focused = d.states.contains(WidgetState.focused);
        // The whole well takes a tap into the number, as a text field's
        // does: the words alone are a sliver of a finger's reach.
        final well = SizedBox(
          height: h,
          child: MouseRegion(
            cursor: enabled ? SystemMouseCursors.text : MouseCursor.defer,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: enabled ? d.focusNode.requestFocus : null,
              child: KeycapWell(
                outlineStyle: layered,
                radius: BorderRadius.circular(theme.radius(RawCorner.small)),
                style: keycapWellStyle(layered),
                backgroundColor:
                    layered.backgroundColor ??
                    (enabled ? null : Color.lerp(c.well, c.background, 0.6)),
                borderColor: focused ? keycapFocusLight(c) : null,
                padding:
                    layered.padding(Directionality.of(context)) ??
                    const EdgeInsets.symmetric(horizontal: KeycapSpacing.small),
                child: Row(
                  children: [
                    Expanded(
                      child: RawCapCenter(
                        // The input joins the field's node, which takes its
                        // value from it: the number is heard once.
                        child: RawTextField(
                          controller: d.controller,
                          focusNode: d.focusNode,
                          keyboardType: d.keyboardType,
                          inputFormatters: d.inputFormatters,
                          onEditingComplete: d.onEditingComplete,
                          enabled: enabled,
                          textAlign: TextAlign.center,
                          cursorColor: c.accent.top,
                          cursorWidth: 2,
                          // What Material's field laid under the look's words, the words winning.
                          style: _materialBody.merge(
                            theme.textTheme.figure
                                .copyWith(fontSize: 16)
                                .merge(layered.textStyle)
                                .copyWith(
                                  color: enabled ? c.text : c.textDisabled,
                                ),
                          ),
                          keyboardAppearance: c.brightness,
                          contextMenuBuilder: KeycapTextContextMenu.editable,
                          selectionControls: KeycapTextSelectionControls.of(
                            defaultTargetPlatform,
                          ),
                          magnifierConfiguration:
                              KeycapTextMagnifier.configuration,
                        ),
                      ),
                    ),
                    if (unit != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          end: KeycapSpacing.tight,
                        ),
                        child: Text(
                          unit!,
                          style: theme.textTheme.secondary.copyWith(
                            color: enabled ? c.textMuted : c.textDisabled,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
        // Wider where the number needs it.
        return IntrinsicWidth(
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: box.width),
            child: well,
          ),
        );
      },
      buttonBuilder: (context, d) {
        // The keys take the style's outline, edge, depth and shadows (its
        // fill and words are the field's).
        final keys = RawStyleOf([style, theme.textFieldStyle], d.states);
        final outline = keycapWellStyle(keys);
        var face = keycapKeyDecoration(theme, KeycapKind.alpha, d.states);
        if (outline != null) {
          face = RawStyleOf([
            outline,
          ], d.states).on(face, theme.shapeScheme.corners);
        }
        if (keys.depth case final depth?) face = face.copyWith(depth: depth);
        if (keys.shadows case final cast?) {
          face = face.copyWith(shadows: cast);
        }
        return RawTapTargetPadding(
          child: SizedBox.square(
            dimension: h,
            child: AnimatedKeycapCap(
              decoration: face,
              walls: keycapWalls(theme, h),
              child: Center(
                child: keycapGlyph(
                  context,
                  d.isIncrement ? RawGlyph.add : RawGlyph.remove,
                  size: 20,
                  color: face.legend,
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
      ..add(DoubleProperty('max', max, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

/// Puts a label above any control, and a help or an error text below it, as a
/// [KeycapTextField] has them. A screen reader reads them together with the
/// control.
///
/// ```dart
/// KeycapField(labelText: 'Copies', helperText: 'Up to 20.', child: KeycapStepper(value: 1, onChanged: setCopies))
/// ```
class KeycapField extends StatelessWidget {
  /// [child] with a label and a help or error text.
  const KeycapField({
    super.key,
    required this.child,
    this.labelText,
    this.helperText,
    this.errorText,
    this.label,
    this.helper,
    this.error,
    this.invalid = false,
    this.required = false,
    this.enabled = true,
    this.focusNode,
    this.mergeSemantics,
  });

  /// The control, such as a select or a group of checkboxes.
  final Widget child;

  /// The label above it, which is also the name for a screen reader.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText]. An empty string marks
  /// an error without a text.
  final String? errorText;

  /// A widget in place of [labelText]. A screen reader reads [labelText], or
  /// the text of this if it is null.
  final Widget? label;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Whether the control shows an error without a text.
  final bool invalid;

  /// Whether an answer is required: the label gets a star, and a screen reader
  /// says so.
  final bool required;

  /// Whether the control can be used. When false, the label is lighter.
  final bool enabled;

  /// The focus node of the control, so that a tap on the label focuses it.
  final FocusNode? focusNode;

  /// Whether a screen reader reads the label and the control as one. Null
  /// decides it by the number of controls in [child].
  final bool? mergeSemantics;

  // The name a select or a date picker gives its own node, seen through the
  // wrappers a form puts round a control.
  static String? _ownName(Widget w) => switch (w) {
    KeycapSelect(:final semanticLabel) ||
    KeycapDatePicker(:final semanticLabel) => semanticLabel,
    Align(:final child?) ||
    Padding(:final child?) ||
    SizedBox(:final child?) ||
    ConstrainedBox(:final child?) => _ownName(child),
    _ => null,
  };

  // A control whose button already says the label's words: the field draws
  // the label but does not say it, so it is read once, not "Format, Format".
  bool get _labelSaid {
    final own = _ownName(child)?.trim().toLowerCase();
    return own != null &&
        own.isNotEmpty &&
        own == _labelWords?.trim().toLowerCase();
  }

  String? get _labelWords => labelText ?? keycapTextOf(label);

  String? get _errorWords => errorText ?? keycapTextOf(error);

  // A label of the field's own words, with the mark of a required answer.
  static Widget _marked(Widget label) => switch (label) {
    Text(:final data?) => Text(
      '$data *',
      style: label.style,
      maxLines: label.maxLines,
      overflow: label.overflow,
    ),
    _ => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: label),
        const Text(' *'),
      ],
    ),
  };

  @override
  Widget build(BuildContext context) => RawInputDecorator(
    labelText: _labelSaid ? null : _labelWords,
    helperText: helperText ?? keycapTextOf(helper),
    errorText: _errorWords == '' ? null : _errorWords,
    isError:
        invalid || _errorWords == '' || (error != null && _errorWords == null),
    required: required,
    enabled: enabled,
    focusNode: focusNode,
    mergeSemantics: mergeSemantics,
    builder: (context, parts) {
      final theme = KeycapTheme.of(context);
      final c = theme.colors;
      final secondary = theme.textTheme.secondary;
      final line = (secondary.fontSize ?? 14) * (secondary.height ?? 1);
      final label = this.label ?? (labelText == null ? null : Text(labelText!));
      final shownError = error ?? parts.error;
      final shownHelper = helper ?? parts.helper;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null)
            ExcludeSemantics(
              child: KeycapFieldLabel(
                parts.required ? _marked(label) : label,
                enabled: parts.enabled,
              ),
            ),
          parts.control,
          if (shownError != null)
            Padding(
              padding: const EdgeInsets.only(top: KeycapSpacing.small),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: line,
                    child: Center(
                      child: keycapGlyph(
                        context,
                        RawGlyph.error,
                        size: 16,
                        color: c.dangerText,
                      ),
                    ),
                  ),
                  const SizedBox(width: KeycapSpacing.small),
                  Expanded(
                    child: DefaultTextStyle(
                      style: secondary.copyWith(color: c.dangerText),
                      child: shownError,
                    ),
                  ),
                ],
              ),
            )
          else if (shownHelper != null && !parts.isError)
            Padding(
              padding: const EdgeInsets.only(top: KeycapSpacing.small),
              child: DefaultTextStyle(style: secondary, child: shownHelper),
            ),
        ],
      );
    },
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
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
