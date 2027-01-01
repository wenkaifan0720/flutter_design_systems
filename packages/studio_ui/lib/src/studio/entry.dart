/// More text fields and inputs: for search, passwords, codes and tags, with add-ons, with suggestions, and
/// [StudioFormField], which gives a label to any control.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'editing.dart';
import 'component_themes.dart';
import 'lettering.dart';
import 'button.dart';
import 'parts/control_light.dart';
import 'parts/error_under.dart';
import 'parts/field_frame.dart';
import 'parts/in_field.dart';
import 'parts/searching.dart';
import 'parts/stepper_glyph.dart';
import 'select.dart';
import 'surface.dart';
import 'text_field.dart';
import 'theme.dart';
import 'words.dart';
import 'glyphs.dart';
import 'parts/field_rows.dart';
import 'pointer_light.dart';

// A window's face for [states]: the glass, glowing from inside its recess
// while focused, red with an error, dimmed when off.
StudioDecoration _window(StudioThemeData theme, Set<WidgetState> states) {
  final c = theme.colors;
  final error = states.contains(WidgetState.error);
  final focused = states.contains(WidgetState.focused);
  final disabled = states.contains(WidgetState.disabled);
  return c.displayDecoration.copyWith(
    radius: theme.radiusKey,
    recessGlow: c.danger.withValues(alpha: error ? 0.85 : 0),
    focus: focused ? c.focusRing : c.focusRing.withValues(alpha: 0),
    fill: disabled ? Color.lerp(c.display, c.panelLow, 0.4) : null,
  );
}

// A bare entry on a window's glass: no window of its own.
class _Entry extends StatelessWidget {
  const _Entry({
    required this.controller,
    required this.focusNode,
    this.hint,
    this.enabled = true,
    this.semanticLabel,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.keyboardType,
    this.inputFormatters,
    this.textStyle,
    this.minHeight,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final Widget? hint;
  final bool enabled;
  final String? semanticLabel;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onEditingComplete;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextStyle? textStyle;
  // Its least height: the control's, when null.
  final double? minHeight;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final words = theme.textTheme.body
        .copyWith(color: enabled ? c.onDisplay : c.onDisplayMuted)
        .merge(textStyle);
    return Semantics(
      label: semanticLabel,
      child: RawTextEntryBox(
        minHeight:
            minHeight ??
            RawControlBox.grownHeight(
              context,
              theme.controlHeight,
              theme.textTheme.body,
            ),
        controller: controller,
        hint: hint == null
            ? null
            : StudioSlotText(
                hint!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: words.copyWith(color: c.onDisplayMuted),
              ),
        child: RawTextField(
          controller: controller,
          focusNode: focusNode,
          // What Material's field laid under the look's words, the words winning.
          style: _materialBody
              .copyWith(
                fontFamily: theme.typeface.fontFamily,
                fontFamilyFallback: rawWithKeySigns(
                  theme.typeface.fallback.isEmpty
                      ? null
                      : theme.typeface.fallback,
                ),
              )
              .merge(words),
          cursorColor: c.indicator,
          cursorWidth: 2,
          enabled: enabled,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          keyboardAppearance: c.brightness,
          contextMenuBuilder: StudioTextContextMenu.editable,
          selectionControls: StudioTextSelectionControls.of(
            defaultTargetPlatform,
          ),
          magnifierConfiguration: StudioTextMagnifier.configuration,
        ),
      ),
    );
  }
}

// A small capless key inside a window (clear, reveal): a target at the tap
// floor round a 28 face whose recess shows under a press.
class _WindowKey extends StatelessWidget {
  const _WindowKey({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.style,
  });

  final RawGlyph icon;
  final String label;
  final VoidCallback? onPressed;
  // The field's style: its `iconSize` is the glyph's, its `tapTargetSize` raises the key's reach.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      builder: (context, states, _) => RawTapTargetPadding(
        minSize: studioMinTapTargetSize(
          context,
          RawStyleOf([style, theme.components.textField], states).tapTargetSize,
        ),
        child: SizedBox.square(
          dimension: 28,
          child: AnimatedStudioSurface(
            decoration: c.recessDecoration.copyWith(
              radius: StudioTheme.of(context).radiusSmall,
              presence: states.contains(WidgetState.pressed) ? 1 : 0,
              focus: studioEdgeLight(c, states),
            ),
            child: StudioGlyph(
              icon,
              size:
                  RawStyleOf([
                    style,
                    theme.components.textField,
                  ], states).iconSize ??
                  StudioIconSizes.medium,
              color: states.contains(WidgetState.disabled)
                  ? c.disabled
                  : c.onDisplayMuted,
            ),
          ),
        ),
      ),
    );
  }
}

/// A search field, with a button to clear the text.
///
/// ```dart
/// StudioSearchField(hintText: 'Search episodes', onChanged: (q) => setState(() => query = q))
/// ```
class StudioSearchField extends StatefulWidget {
  /// A search field.
  const StudioSearchField({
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
    this.clearLabel,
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

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The name for a screen reader; null uses [hintText].
  final String? semanticLabel;

  /// The name of the button to clear, for a screen reader; null says "Clear" in the user's language.
  final String? clearLabel;

  /// Its style, over [StudioComponentThemes.textField].
  ///
  /// Doesn't use `alignment`, `mouseCursor`, `backgroundBuilder` and `foregroundBuilder`. Also uses `tapTargetSize`.
  final StudioStyle? style;

  @override
  State<StudioSearchField> createState() => _StudioSearchFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('hint', hintText))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _StudioSearchFieldState extends State<StudioSearchField> {
  TextEditingController? _own;

  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(StudioSearchField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _own)?.removeListener(_changed);
      if (widget.controller != null) {
        _own?.dispose();
        _own = null;
      }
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
    final hint = widget.hintText ?? words.searchFieldLabel;
    return RawEscapeClears(
      child: StudioTextField(
        controller: _controller,
        focusNode: widget.focusNode,
        hintText: hint,
        hint: widget.hint,
        semanticLabel:
            widget.semanticLabel ?? studioPlainText(widget.hint) ?? hint,
        enabled: widget.enabled,
        autofocus: widget.autofocus,
        textInputAction: TextInputAction.search,
        textCapitalization: TextCapitalization.none,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        style: widget.style,
        prefixIcon: const StudioGlyph(RawGlyph.search),
        suffix: _controller.text.isEmpty
            ? null
            : _WindowKey(
                icon: RawGlyph.clear,
                style: widget.style,
                label: widget.clearLabel ?? words.clearButtonTooltip,
                onPressed: widget.enabled
                    ? () {
                        _controller.clear();
                        widget.onChanged?.call('');
                      }
                    : null,
              ),
      ),
    );
  }
}

/// A password field, with a button that shows the text. It hides the text again when the field loses the focus.
///
/// ```dart
/// StudioPasswordField(labelText: 'Password', onChanged: (v) => password = v)
/// ```
class StudioPasswordField extends StatelessWidget {
  /// A password field.
  const StudioPasswordField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.helperText,
    this.errorText,
    this.label,
    this.helper,
    this.error,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofillHints = const [AutofillHints.password],
    this.showLabel,
    this.hideLabel,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the text is submitted.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// What autofill can put in.
  final Iterable<String>? autofillHints;

  /// The name of the button while the text is hidden, for a screen reader; null says "Show password" in the user's
  /// language.
  final String? showLabel;

  /// The name of the button while the text shows, for a screen reader; null says "Hide password" in the user's
  /// language.
  final String? hideLabel;

  /// Its style, over [StudioComponentThemes.textField].
  ///
  /// Doesn't use `alignment`, `mouseCursor`, `backgroundBuilder` and `foregroundBuilder`. Also uses `tapTargetSize`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) => RawPasswordReveal(
    focusNode: focusNode,
    hideOnBlur: true,
    showLabel:
        showLabel ?? RawWidgetsLocalizations.of(context).showPasswordLabel,
    hideLabel:
        hideLabel ?? RawWidgetsLocalizations.of(context).hidePasswordLabel,
    builder: (context, password) => StudioTextField(
      controller: controller,
      focusNode: focusNode,
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      label: label,
      helper: helper,
      error: error,
      enabled: enabled,
      obscureText: password.obscured,
      autofillHints: autofillHints,
      keyboardType: TextInputType.visiblePassword,
      textCapitalization: TextCapitalization.none,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      style: style,
      suffix: _WindowKey(
        icon: password.obscured ? RawGlyph.reveal : RawGlyph.conceal,
        style: style,
        label: password.toggleLabel,
        onPressed: enabled ? password.toggle : null,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('label', labelText, defaultValue: null));
  }
}

/// A text field with [leading] and [trailing] in it, as `https://` before an address or a unit after a number.
///
/// ```dart
/// StudioInputGroup(labelText: 'Feed address', leading: const Text('https://'), hintText: 'roomtone.example/feed', onChanged: (v) => feed = v)
/// ```
class StudioInputGroup extends StatefulWidget {
  /// A text field with add-ons.
  const StudioInputGroup({
    super.key,
    this.controller,
    this.focusNode,
    this.leading,
    this.trailing,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.inputFormatters,
    this.enabled = true,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// A widget before the text.
  final Widget? leading;

  /// A widget after the text.
  final Widget? trailing;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the text is submitted.
  final ValueChanged<String>? onSubmitted;

  /// The keyboard it opens on a phone.
  final TextInputType? keyboardType;

  /// What can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether it can be used.
  final bool enabled;

  /// Its style, over [StudioComponentThemes.textField].
  ///
  /// Also uses `motion`.
  final StudioStyle? style;

  @override
  State<StudioInputGroup> createState() => _StudioInputGroupState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', labelText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _StudioInputGroupState extends State<StudioInputGroup> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void dispose() {
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  Widget _plate(BuildContext context, Widget child, {required bool start}) {
    final theme = StudioTheme.of(context);
    final layered = RawStyleOf([
      widget.style,
      theme.components.textField,
    ], const {});
    final height = layered.grownHeightOf(context, theme.controlHeight);
    final faced = studioHasFace(child);
    // The same space beside a button with a surface as above it, however large
    // the area is that can be pressed.
    final outer = faced
        ? StudioInField.endOf(height, theme.controlHeight)
        : StudioSpacing.medium;
    final inner = child is StudioIconButton && faced
        ? math.max(
            0.0,
            outer -
                math.max(
                  0,
                  RawTapTargets.of(context).sizeOn().width -
                      (height - 2 * outer),
                ),
          )
        : outer;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: start ? outer : inner,
        end: start ? inner : outer,
      ),
      child: DefaultTextStyle(
        style: theme.textTheme.secondary.copyWith(
          color: widget.enabled
              ? theme.colors.onDisplayMuted
              : theme.colors.disabled,
        ),
        child: IconTheme.merge(
          data: IconThemeData(
            size: layered.iconSize ?? StudioIconSizes.medium,
            color: theme.colors.onDisplayMuted,
          ),
          child: StudioInField(
            most: height - 8,
            place: !faced
                ? AlignmentDirectional.center
                : start
                ? AlignmentDirectional.centerStart
                : AlignmentDirectional.centerEnd,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: faced ? height : double.infinity,
              ),
              child: Center(widthFactor: 1, child: child),
            ),
          ),
        ),
      ),
    );
  }

  Widget _groove(StudioColors c) => Container(
    width: 1,
    margin: const EdgeInsets.symmetric(vertical: StudioSpacing.small),
    color: c.displayLine,
  );

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final frame = RawStyleOf([
      widget.style,
      theme.components.textField,
    ], const {});
    return StudioFieldFrame(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      label: widget.label,
      helper: widget.helper,
      error: widget.error,
      enabled: widget.enabled,
      focusNode: _focus,
      // A style's sizes hold the window.
      child: ConstrainedBox(
        constraints: frame.box(Size.zero),
        child: RawInputGroup(
          focusNode: _focus,
          enabled: widget.enabled,
          isError: widget.errorText != null || widget.error != null,
          builder: (context, states, child) {
            final layered = RawStyleOf([
              widget.style,
              theme.components.textField,
            ], states);
            return AnimatedStudioSurface(
              style: layered,
              states: states,
              decoration: layered.on(_window(theme, states)),
              motion: StudioTheme.of(context).motion.lamp,
              child: child,
            );
          },
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.leading != null) ...[
                  ExcludeSemantics(
                    child: _plate(context, widget.leading!, start: true),
                  ),
                  _groove(c),
                ],
                Expanded(
                  child: Padding(
                    padding:
                        frame.padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(
                          horizontal: StudioSpacing.medium + StudioSpacing.hair,
                        ),
                    child: _Entry(
                      controller: _controller,
                      focusNode: _focus,
                      hint: studioTextOr(widget.hint, widget.hintText),
                      enabled: widget.enabled,
                      textStyle: frame.textStyle,
                      minHeight: frame.grownHeightOf(
                        context,
                        theme.controlHeight,
                      ),
                      // The name, then the add-ons' words, which the plates
                      // beside the entry do not say.
                      semanticLabel: [
                        ?(widget.labelText ?? studioPlainText(widget.label)),
                        ?studioPlainText(widget.leading),
                        ?studioPlainText(widget.trailing),
                      ].join('\n'),
                      onChanged: widget.onChanged,
                      onSubmitted: widget.onSubmitted,
                      keyboardType: widget.keyboardType,
                      inputFormatters: widget.inputFormatters,
                    ),
                  ),
                ),
                if (widget.trailing != null) ...[
                  _groove(c),
                  ExcludeSemantics(
                    child: _plate(context, widget.trailing!, start: false),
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

/// A field for a one-time code, with a box for each digit. Pasting fills them all. A screen reader and autofill see one
/// field.
///
/// ```dart
/// StudioCodeField(length: 6, semanticLabel: 'Sign-in code', onCompleted: verify)
/// ```
class StudioCodeField extends StatelessWidget {
  /// A field for a code of [length] digits.
  const StudioCodeField({
    super.key,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onCompleted,
    this.labelText,
    this.semanticLabel,
    this.errorText,
    this.label,
    this.error,
    this.enabled = true,
    this.obscureText = false,
    this.autofocus = false,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.codeField].
  ///
  /// Also uses `motion`.
  final StudioStyle? style;

  /// How many digits the code has.
  final int length;

  /// The code. You create it and dispose it.
  final RawOtpController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Called as the code changes.
  final ValueChanged<String>? onChanged;

  /// Called when all digits are filled in.
  final ValueChanged<String>? onCompleted;

  /// The label above it.
  final String? labelText;

  /// The name for a screen reader; null uses [labelText].
  final String? semanticLabel;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the digits are hidden.
  final bool obscureText;

  /// {@macro design.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.codeField,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    return StudioFieldFrame(
      labelText: labelText,
      errorText: errorText,
      label: label,
      error: error,
      enabled: enabled,
      focusNode: focusNode,
      crossAxisAlignment: CrossAxisAlignment.start,
      child: RawOtpField(
        length: length,
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        onCompleted: onCompleted,
        enabled: enabled,
        isError: errorText != null || error != null,
        obscureText: obscureText,
        autofocus: autofocus,
        semanticLabel: semanticLabel ?? labelText ?? studioPlainText(label),
        layoutBuilder: (context, slots) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, slot) in slots.indexed) ...[
              if (i > 0)
                SizedBox(
                  width: length == 6 && i == 3
                      ? StudioSpacing.large
                      : StudioSpacing.small,
                ),
              slot,
            ],
          ],
        ),
        slotBuilder: (context, slot) {
          final figure = slot.character;
          return SizedBox(
            width: 40,
            height: 52,
            child: AnimatedStudioSurface(
              motion: StudioTheme.of(context).motion.lamp,
              decoration:
                  RawStyleOf([
                    style,
                    StudioTheme.of(context).components.codeField,
                  ], const {}).reliefOn(
                    c.readoutDecoration.copyWith(
                      radius: StudioTheme.of(context).radiusSmall,
                      recessGlow: c.danger.withValues(
                        alpha: slot.isError ? 0.85 : 0,
                      ),
                      focus: slot.active && slot.focused
                          ? c.focusRing
                          : c.focusRing.withValues(alpha: 0),
                    ),
                  ),
              child: Center(
                child: Text(
                  figure.isEmpty
                      ? ''
                      : slot.obscured
                      ? '•'
                      : figure,
                  style: theme.textTheme.readout.copyWith(
                    fontSize: 24,
                    color: slot.enabled ? c.readoutLit : c.disabled,
                    shadows: slot.enabled
                        ? theme.readoutGlow(c.readoutLit, alpha: 0.5)
                        : null,
                  ),
                ),
              ),
            ),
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
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

/// A number with buttons to make it smaller and larger. The arrow keys change it too. A screen reader reads it as one
/// value.
///
/// ```dart
/// StudioStepper(value: copies, min: 1, max: 9, semanticLabel: 'Copies', onChanged: (v) => setState(() => copies = v))
/// ```
class StudioStepper extends StatelessWidget {
  /// A stepper at [value].
  const StudioStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 99,
    this.step = 1,
    this.semanticLabel,
    this.format,
    this.decreaseLabel,
    this.increaseLabel,
    this.errorText,
    this.error,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.stepper].
  ///
  /// Also uses `motion`.
  final StudioStyle? style;

  /// The number.
  final int value;

  /// Called with the new number; null disables it.
  final ValueChanged<int>? onChanged;

  /// The least number.
  final int min;

  /// The largest number.
  final int max;

  /// How much a button changes it.
  final int step;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Writes the number; null writes it in the user's language.
  final String Function(int value)? format;

  /// The name of the button for less, for a screen reader; null uses [StudioLocalizations.stepperDecreaseLabel],
  /// "Fewer".
  final String? decreaseLabel;

  /// The name of the button for more, for a screen reader; null uses [StudioLocalizations.stepperIncreaseLabel],
  /// "More".
  final String? increaseLabel;

  /// The error text under it. An empty one shows the error without a text.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  @override
  Widget build(BuildContext context) {
    final stepper = studioPartStyled(
      context,
      style: style,
      component: StudioTheme.of(context).components.stepper,
      child: _build(context),
    );
    return studioErrorUnder(
      errorText: errorText,
      error: error,
      enabled: onChanged != null,
      crossAxisAlignment: CrossAxisAlignment.start,
      child: stepper,
    );
  }

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    String text(int v) => format?.call(v) ?? words.formatDecimal(v);
    final c = theme.colors;
    final change = onChanged;
    final canDown = change != null && value - step >= min;
    final canUp = change != null && value + step <= max;
    void down() => change?.call((value - step).clamp(min, max));
    void up() => change?.call((value + step).clamp(min, max));
    final figure = theme.textTheme.readout.copyWith(
      color: change == null ? c.disabled : c.readoutLit,
    );
    // The keys and the readout are one height: the control's, or taller as
    // the figures grow.
    final line = TextPainter(
      text: TextSpan(text: text(value), style: figure),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final height = math.max(
      RawControlBox.grownHeight(
        context,
        theme.controlHeight,
        theme.textTheme.body,
      ),
      line.height,
    );
    line.dispose();
    final keyStyle = StudioStyle(
      minimumSize: WidgetStatePropertyAll(Size.square(height)),
    );
    // Its own error, or a field's round it.
    final wrong =
        errorText != null ||
        error != null ||
        RawInputDecorator.isErrorOf(context);
    return RawValueSemantics(
      container: true,
      label: semanticLabel,
      value: text(value),
      validationResult: wrong
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      increasedValue: canUp ? text(value + step) : null,
      decreasedValue: canDown ? text(value - step) : null,
      onIncrease: canUp ? up : null,
      onDecrease: canDown ? down : null,
      child: RawArrowKeyControl(
        child: Focus(
          canRequestFocus: change != null,
          onKeyEvent: (node, event) {
            if (event is KeyUpEvent) return KeyEventResult.ignored;
            final key = event.logicalKey;
            if (key == LogicalKeyboardKey.arrowUp ||
                key == LogicalKeyboardKey.arrowRight) {
              if (canUp) up();
              return KeyEventResult.handled;
            }
            if (key == LogicalKeyboardKey.arrowDown ||
                key == LogicalKeyboardKey.arrowLeft) {
              if (canDown) down();
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: Builder(
            builder: (context) {
              final focused = Focus.of(context).hasFocus;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: ExcludeFocus(
                      child: StudioIconButton(
                        icon: const StudioGlyph(RawGlyph.remove),
                        tooltip:
                            decreaseLabel ??
                            StudioLocalizations.of(context)
                                .stepperDecreaseLabel,
                        style: keyStyle,
                        onPressed: canDown ? down : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: StudioSpacing.small),
                  ExcludeSemantics(
                    child: AnimatedStudioSurface(
                      motion: StudioTheme.of(context).motion.lamp,
                      decoration:
                          RawStyleOf([
                            style,
                            StudioTheme.of(context).components.stepper,
                          ], const {}).reliefOn(
                            c.readoutDecoration.copyWith(
                              radius: StudioTheme.of(context).radiusSmall,
                              recessGlow: c.danger.withValues(
                                alpha: wrong ? 0.85 : 0,
                              ),
                              focus: focused
                                  ? c.focusRing
                                  : c.focusRing.withValues(alpha: 0),
                            ),
                          ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: 64,
                          minHeight: height,
                          maxHeight: height,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: StudioSpacing.medium,
                          ),
                          child: Center(
                            widthFactor: 1,
                            child: Text(
                              text(value),
                              maxLines: 1,
                              style: figure,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: StudioSpacing.small),
                  ExcludeSemantics(
                    child: ExcludeFocus(
                      child: StudioIconButton(
                        icon: const StudioGlyph(RawGlyph.add),
                        tooltip:
                            increaseLabel ??
                            StudioLocalizations.of(context)
                                .stepperIncreaseLabel,
                        style: keyStyle,
                        onPressed: canUp ? up : null,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('value', value))
      ..add(IntProperty('min', min))
      ..add(IntProperty('max', max))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

/// A label, a help text and an error text for any control. A screen reader reads them with it, and for several controls
/// the label names the group. A [StudioTextField] has these itself.
///
/// ```dart
/// StudioFormField(labelText: 'Publish at', helperText: "Your listeners' time", child: StudioTimePicker(value: time, semanticLabel: 'Publish at', onChanged: setTime))
/// ```
class StudioFormField extends StatelessWidget {
  /// A field with [child].
  const StudioFormField({
    super.key,
    required this.child,
    this.labelText,
    this.helperText,
    this.errorText,
    this.label,
    this.helper,
    this.error,
    this.isRequired = false,
    this.enabled = true,
    this.mergeSemantics,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.formField].
  ///
  /// Doesn't use `depth`.
  final StudioStyle? style;

  /// The control.
  final Widget child;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Whether it has to be filled in, which a screen reader says.
  final bool isRequired;

  /// Whether it can be used.
  final bool enabled;

  /// Whether [child] is one control named by the label (true), or a group of controls that keep their own names
  /// (false). Null finds this out by itself.
  final bool? mergeSemantics;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.formField,
    child: _build(context),
  );

  Widget _build(BuildContext context) => RawInputDecorator(
    labelText: labelText ?? studioPlainText(label),
    helperText: helperText ?? studioPlainText(helper),
    errorText: errorText ?? studioPlainText(error),
    isError: error != null,
    required: isRequired,
    enabled: enabled,
    mergeSemantics: mergeSemantics,
    builder: (context, parts) {
      final theme = StudioTheme.of(context);
      final c = theme.colors;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (studioTextOr(label, parts.labelText) case final shown?)
            ExcludeSemantics(child: StudioFieldLabel(shown, enabled: enabled)),
          parts.control,
          if ((error ?? parts.error) case final wrong?)
            Padding(
              padding: const EdgeInsets.only(top: StudioSpacing.small),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  StudioLamp(on: true, color: c.danger, size: 6),
                  const SizedBox(width: StudioSpacing.small),
                  Expanded(
                    child: DefaultTextStyle(
                      style: theme.textTheme.caption.copyWith(
                        color: c.dangerLegend,
                      ),
                      // The field says its words; an error without any is read itself.
                      child: ExcludeSemantics(
                        excluding: parts.errorText != null,
                        child: wrong,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else if ((helper ?? parts.helper) case final note?)
            Padding(
              padding: const EdgeInsets.only(top: StudioSpacing.small),
              child: DefaultTextStyle(
                style: theme.textTheme.caption.copyWith(color: c.legendMuted),
                child: note,
              ),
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
      ..add(StringProperty('label', labelText, defaultValue: null))
      ..add(StringProperty('helper', helperText, defaultValue: null))
      ..add(StringProperty('error', errorText, defaultValue: null))
      ..add(FlagProperty('isRequired', value: isRequired, ifTrue: 'required'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        FlagProperty('mergeSemantics', value: mergeSemantics, ifFalse: 'group'),
      );
  }
}

// A combobox's or tag input's list hangs flush from its field; it stands
// clear of it by a select's gap, on whichever side it opens, so its rim
// doesn't run against the field's.
Widget _suggestions(BuildContext context, Widget list) => Padding(
  padding: const EdgeInsets.symmetric(vertical: StudioSpacing.tight),
  child: FadeTransition(
    opacity: RawCombobox.animationOf(context),
    child: StudioListBezel(child: StudioFieldRows(child: list)),
  ),
);

// As the list of a StudioSelect.
RawMotion _listMotion(BuildContext context) {
  final spring = StudioTheme.of(context).motion.overlay;
  return RawMotion.spring(
    dampingRatio: spring.dampingRatio,
    stiffness: spring.stiffness,
  );
}

/// A text field that suggests options as the user types. The arrow keys move through the list and Enter takes the
/// highlighted one. With [requireSelection] it can only hold an option.
///
/// Give [search] in place of [options] to find them elsewhere, as on a server. The list then shows that it is
/// searching, and a button to try again when it failed.
///
/// ```dart
/// StudioCombobox<String>(labelText: 'Show', options: shows, labelOf: (s) => s, value: show, onSelected: (s) => setState(() => show = s))
/// ```
class StudioCombobox<T extends Object> extends StatelessWidget {
  /// A combobox with [options].
  const StudioCombobox({
    super.key,
    this.options = const [],
    this.search,
    this.debounceDuration,
    required this.labelOf,
    this.optionBuilder,
    this.value,
    this.onSelected,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.emptyText,
    this.requireSelection = true,
    this.enabled = true,
    this.isOptionEnabled,
    this.style,
  });

  /// The options, when there is no [search].
  final Iterable<T> options;

  /// Finds the options for the typed text, in place of [options].
  final RawOptionSearch<T>? search;

  /// How long the typing has to stop before [search] runs; null runs it at once.
  final Duration? debounceDuration;

  /// The text of an option.
  final String Function(T option) labelOf;

  /// Builds an option in the list in place of the text of [labelOf], which stays its name. A [Text] in it gets the
  /// row's text style.
  final Widget Function(BuildContext context, T option)? optionBuilder;

  /// The chosen option.
  final T? value;

  /// Called with the option the user chose.
  final ValueChanged<T>? onSelected;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText].
  final Widget? error;

  /// The text of the list when nothing matches; null says "Nothing matches" in the user's language.
  final String? emptyText;

  /// Whether it can only hold an option, and not other text.
  final bool requireSelection;

  /// Whether it can be used.
  final bool enabled;

  /// Whether an option can be chosen; null allows all.
  final bool Function(T option)? isOptionEnabled;

  /// The style of the field, over [StudioComponentThemes.textField].
  ///
  /// Doesn't use `alignment`, `mouseCursor`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final c = StudioTheme.of(context).colors;
    return StudioFieldFrame(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      label: label,
      helper: helper,
      error: error,
      enabled: enabled,
      child: RawCombobox<T>(
        options: options,
        search: search,
        debounceDuration: debounceDuration,
        loadingBuilder: studioSearching,
        errorBuilder: studioSearchFailed,
        displayStringForOption: labelOf,
        value: value,
        onSelected: onSelected,
        requireSelection: requireSelection,
        isOptionEnabled: isOptionEnabled,
        // One lit slot: the pointer's row is the keys' row.
        highlightFollowsPointer: true,
        focusedByKeysOnly: true,
        semanticLabel: labelText ?? studioPlainText(label),
        // The entry says whether its list is expanded, as a select's
        // window does.
        fieldBuilder: (context, field) => Semantics(
          expanded: field.isOpen,
          child: StudioTextField(
            controller: field.controller,
            focusNode: field.focusNode,
            hintText: hintText,
            hint: hint,
            // The entry reads the field's error round it: its rim lights, and
            // the one message and lamp are the field's.
            semanticLabel: labelText ?? studioPlainText(label),
            enabled: enabled,
            style: style,
            textCapitalization: TextCapitalization.none,
            // Enter takes the lit option and the field keeps the keyboard.
            onEditingComplete: field.submit,
            suffix: ExcludeSemantics(
              child: SizedBox.square(
                dimension: StudioIconSizes.medium,
                child: Center(
                  child: StudioStepperGlyph(
                    color: !enabled
                        ? c.disabled
                        : field.isOpen
                        ? c.litLegend
                        : c.onDisplayMuted,
                  ),
                ),
              ),
            ),
          ),
        ),
        optionBuilder: (context, option, states) => StudioMenuRow(
          label: optionBuilder?.call(context, option) ?? Text(labelOf(option)),
          states: states,
          showLamp: true,
        ),
        motion: _listMotion(context),
        surfaceBuilder: _suggestions,
        emptyBuilder: (context) => studioNothing(
          context,
          emptyText ?? StudioLocalizations.of(context).comboboxEmptyLabel,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(StringProperty('label', labelText, defaultValue: null));
  }
}

/// A field for several values, each a tag with a button to remove it. It suggests [options] as the user types. With
/// [onCreate], Enter or a comma makes a new value from the text. Backspace in the empty field removes the last one.
///
/// Give [search] in place of [options] to find them elsewhere, as on a server.
///
/// ```dart
/// StudioTagInput<String>(labelText: 'Topics', values: topics, options: allTopics, labelOf: (t) => t, onChanged: (next) => setState(() => topics = next))
/// ```
class StudioTagInput<T extends Object> extends StatefulWidget {
  /// A field with [values].
  const StudioTagInput({
    super.key,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.search,
    this.debounceDuration,
    required this.labelOf,
    this.optionBuilder,
    this.onCreate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.maxTags,
    this.enabled = true,
    this.isOptionEnabled,
    this.removeLabel,
    this.style,
  });

  /// The values, in order.
  final List<T> values;

  /// Called with the new values.
  final ValueChanged<List<T>> onChanged;

  /// The options to suggest, when there is no [search].
  final Iterable<T> options;

  /// Finds the options for the typed text, in place of [options].
  final RawOptionSearch<T>? search;

  /// How long the typing has to stop before [search] runs; null runs it at once.
  final Duration? debounceDuration;

  /// The text of a value.
  final String Function(T value) labelOf;

  /// Builds an option in the list in place of the text of [labelOf], which stays its name. A [Text] in it gets the
  /// row's text style.
  final Widget Function(BuildContext context, T option)? optionBuilder;

  /// Makes a value from the typed text; null only takes [options].
  final T? Function(String words)? onCreate;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText].
  final Widget? error;

  /// How many values it can hold; null sets no limit.
  final int? maxTags;

  /// Whether it can be used.
  final bool enabled;

  /// Whether an option can be chosen; null allows all.
  final bool Function(T option)? isOptionEnabled;

  /// The name of the button to remove a value, for a screen reader, which reads the value after it; null says "Remove"
  /// in the user's language.
  final String? removeLabel;

  /// The style of the field, over [StudioComponentThemes.textField].
  ///
  /// Doesn't use `iconSize`. Also uses `motion`.
  final StudioStyle? style;

  @override
  State<StudioTagInput<T>> createState() => _StudioTagInputState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(StringProperty('label', labelText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _StudioTagInputState<T extends Object> extends State<StudioTagInput<T>> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _focus
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final states = <WidgetState>{
      if (!widget.enabled) WidgetState.disabled,
      if (widget.errorText != null || widget.error != null) WidgetState.error,
      if (_focus.hasFocus) WidgetState.focused,
    };
    final layered = RawStyleOf([
      widget.style,
      theme.components.textField,
    ], states);
    return StudioFieldFrame(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      label: widget.label,
      helper: widget.helper,
      error: widget.error,
      enabled: widget.enabled,
      child: RawTagInput<T>(
        values: widget.values,
        onChanged: widget.onChanged,
        options: widget.options,
        search: widget.search,
        debounceDuration: widget.debounceDuration,
        loadingBuilder: studioSearching,
        errorBuilder: studioSearchFailed,
        displayStringForOption: widget.labelOf,
        onCreate: widget.onCreate,
        maxTags: widget.maxTags,
        isOptionEnabled: widget.isOptionEnabled,
        highlightFollowsPointer: true,
        focusedByKeysOnly: true,
        focusNode: _focus,
        semanticLabel: widget.labelText ?? studioPlainText(widget.label),
        deleteLabel:
            widget.removeLabel ??
            RawWidgetsLocalizations.of(context).tagInputDeleteLabel,
        layoutBuilder: (context, tags, field) => MouseRegion(
          cursor: widget.enabled
              ? SystemMouseCursors.text
              : SystemMouseCursors.basic,
          // A press anywhere in the window gives the entry the keyboard:
          // the pointer's convenience; a screen reader focuses the entry.
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: widget.enabled ? _focus.requestFocus : null,
            child: AnimatedStudioSurface(
              style: layered,
              states: states,
              motion: StudioTheme.of(context).motion.lamp,
              decoration: layered.on(
                _window(theme, states).copyWith(
                  radius: theme.radiusSmall + StudioMetrics.recessInset,
                ),
              ),
              child: ConstrainedBox(
                constraints: layered.within(
                  BoxConstraints(
                    minHeight: RawControlBox.grownHeight(
                      context,
                      theme.controlHeight,
                      theme.textTheme.body,
                    ),
                  ),
                ),
                child: Padding(
                  padding:
                      layered.padding(Directionality.of(context)) ??
                      const EdgeInsets.symmetric(
                        horizontal: StudioMetrics.recessInset,
                      ),
                  // A run is as high as the window, its plates set in from the
                  // window's edge, so their crosses' targets reach that far.
                  child: RawChipGroup(
                    spacing: StudioSpacing.tight,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ...tags,
                      ConstrainedBox(
                        // The hint of an empty field has the whole line.
                        constraints: tags.isEmpty
                            ? const BoxConstraints(minWidth: double.infinity)
                            : const BoxConstraints(
                                minWidth: 120,
                                maxWidth: 240,
                              ),
                        child: IntrinsicWidth(child: field),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        fieldBuilder: (context, field) => Padding(
          // Without tags the text starts where a text field's does.
          padding: EdgeInsets.symmetric(
            horizontal: widget.values.isEmpty
                ? StudioSpacing.small + StudioSpacing.hair
                : StudioSpacing.small - StudioSpacing.hair,
          ),
          // The entry says whether its list is expanded, as a select's
          // window does.
          child: Semantics(
            expanded: field.isOpen,
            child: _Entry(
              controller: field.controller,
              focusNode: field.focusNode,
              enabled: widget.enabled,
              hint: widget.values.isEmpty
                  ? studioTextOr(widget.hint, widget.hintText)
                  : null,
              semanticLabel: widget.labelText ?? studioPlainText(widget.label),
              textStyle: layered.textStyle,
              // Enter takes a tag and leaves the keyboard here for the next.
              onEditingComplete: field.submit,
            ),
          ),
        ),
        tagBuilder: (context, value, tag) => _Plate(
          label: widget.labelOf(value),
          focused: tag.focused,
          enabled: widget.enabled,
          removeLabel:
              '${widget.removeLabel ?? RawWidgetsLocalizations.of(context).tagInputDeleteLabel} '
              '${widget.labelOf(value)}',
          onDeleted: tag.onDeleted,
        ),
        optionBuilder: (context, option, states) => StudioMenuRow(
          label:
              widget.optionBuilder?.call(context, option) ??
              Text(widget.labelOf(option)),
          states: states,
        ),
        motion: _listMotion(context),
        surfaceBuilder: _suggestions,
      ),
    );
  }
}

// The tag face fills its touch target and grows with its label. The remove
// key uses the trailing end of the plate, including the space around the cross.
class _Plate extends StatelessWidget {
  const _Plate({
    required this.label,
    required this.focused,
    required this.enabled,
    required this.removeLabel,
    required this.onDeleted,
  });

  final String label;
  final bool focused;
  final bool enabled;
  final String removeLabel;
  final VoidCallback onDeleted;

  // A pointer's plate: small, engraved.
  static const double _cross = 28;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final ink = enabled ? c.onKey : c.disabled;
    final floor = RawTapTargets.of(context).sizeOn();
    final style = theme.textTheme.secondary.copyWith(
      color: ink,
      fontWeight: FontWeight.w500,
    );
    // The plate is as tall as the window's line inside the window's recess; its
    // cross's target is as tall as the window.
    final reach = [
      floor.height,
      RawControlBox.grownHeight(
        context,
        theme.controlHeight,
        theme.textTheme.body,
      ),
      MediaQuery.textScalerOf(context).scale(style.fontSize!) *
              (style.height ?? 1.2) +
          2 * (StudioSpacing.tight + StudioMetrics.recessInset),
    ].reduce(math.max);
    final faceHeight = reach - 2 * StudioMetrics.recessInset;
    return SizedBox(
      height: reach,
      child: Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [
          AnimatedStudioSurface(
            motion: StudioTheme.of(context).motion.lamp,
            decoration: c.keyDecoration.copyWith(
              radius: StudioTheme.of(context).radiusSmall,
              focus: focused ? c.focusRing : c.focusRing.withValues(alpha: 0),
              fill: enabled ? null : Color.lerp(c.key, c.panelLow, 0.5),
              presence: enabled ? 1 : studioUnpowered,
            ),
            child: SizedBox(
              height: faceHeight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: StudioSpacing.small + StudioSpacing.hair,
                      ),
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: style,
                      ),
                    ),
                  ),
                  const SizedBox(width: _cross),
                ],
              ),
            ),
          ),
          PositionedDirectional(
            top: 0,
            bottom: 0,
            end: 0,
            width: math.max(_cross, floor.width),
            child: RawButton(
              onPressed: enabled ? onDeleted : null,
              semanticLabel: removeLabel,
              builder: (context, states, _) => Align(
                alignment: AlignmentDirectional.centerEnd,
                child: SizedBox(
                  width: _cross,
                  height: faceHeight,
                  child: StudioGlyph(
                    RawGlyph.close,
                    size: StudioIconSizes.small,
                    // The cross warms toward its danger light under a pointer; a press lights it.
                    color: states.contains(WidgetState.pressed)
                        ? c.dangerLegend
                        : states.contains(WidgetState.hovered)
                        ? Color.lerp(ink, c.dangerLegend, 0.5)
                        : ink,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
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
