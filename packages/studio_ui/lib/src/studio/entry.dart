/// Studio's other entries, all glass windows in the metal like
/// [StudioTextField]: [StudioSearchField], [StudioPasswordField],
/// [StudioInputGroup] (a window with engraved add-ons), [StudioCodeField] (a
/// one-time code in small readout windows), [StudioStepper] (a count in a
/// readout between two keys), [StudioFormField] (any control with its label,
/// help and error), [StudioCombobox] and [StudioTagInput].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'editing.dart';
import 'component_themes.dart';
import 'lettering.dart';
import 'button.dart';
import 'feedback.dart' show StudioSpinner;
import 'parts/control_light.dart';
import 'parts/field_frame.dart';
import 'parts/stepper_glyph.dart';
import 'select.dart';
import 'surface.dart';
import 'text_field.dart';
import 'theme.dart';
import 'words.dart';
import 'glyphs.dart';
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
                fontFamilyFallback: theme.typeface.fallback.isEmpty
                    ? null
                    : theme.typeface.fallback,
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

/// A search field: a glass window with a lens at its start and, once it
/// has text, a key at its end that clears them. Submitting gives up the
/// keyboard, as a search does.
///
/// Reads [style] as [StudioTextField] does, then
/// [StudioComponentThemes.textField].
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

  /// The text; yours to dispose.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// What it says while empty; when null, the localized
  /// [RawWidgetsLocalizations.searchFieldLabel] ("Search").
  final String? hintText;

  /// The hint as a widget, in [hintText]'s place (the widget wins).
  final Widget? hint;

  /// Called as the text changes (cleared included).
  final ValueChanged<String>? onChanged;

  /// Called when the text is submitted.
  final ValueChanged<String>? onSubmitted;

  /// Whether it takes text.
  final bool enabled;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// What a screen reader calls it; its [hintText] when null.
  final String? semanticLabel;

  /// The clear key's name; when null, the localized
  /// [RawWidgetsLocalizations.clearButtonTooltip] ("Clear").
  final String? clearLabel;

  /// Its style, over [StudioComponentThemes.textField].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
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
    return StudioTextField(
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
    );
  }
}

/// A password field: its text hidden as dots, with a key at its end that
/// shows them while it is pressed in, and hides them again when the field
/// loses the keyboard.
///
/// Built on ui_core's RawPasswordReveal; reads [style] as
/// [StudioTextField] does.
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

  /// The text; yours to dispose.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// A note under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// The label as a widget, in [labelText]'s place (the widget wins): a [Text] is printed as the label is, any other
  /// widget as given.
  final Widget? label;

  /// The note under it as a widget, in [helperText]'s place (the widget wins).
  final Widget? helper;

  /// What is wrong as a widget, in [errorText]'s place (the widget wins); it marks the field invalid.
  final Widget? error;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the text is submitted.
  final ValueChanged<String>? onSubmitted;

  /// Whether it takes text.
  final bool enabled;

  /// What autofill may put in it.
  final Iterable<String>? autofillHints;

  /// The reveal key's name while the text is hidden; when null, the
  /// localized [RawWidgetsLocalizations.showPasswordLabel] ("Show password").
  final String? showLabel;

  /// The reveal key's name while they show; when null, the localized
  /// [RawWidgetsLocalizations.hidePasswordLabel] ("Hide password").
  final String? hideLabel;

  /// Its style, over [StudioComponentThemes.textField].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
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

/// A field with add-ons in one window: [leading] and [trailing] stand as
/// engraved plates at its ends (a scheme, a unit), parted from the text by
/// a groove; the window's edge and edge light while the text has the
/// keyboard.
///
/// Built on ui_core's RawInputGroup; reads [style]'s `fill` and `edge`,
/// then [StudioComponentThemes.textField].
///
/// ```dart
/// StudioInputGroup(labelText: 'Feed address', leading: const Text('https://'), hintText: 'roomtone.example/feed', onChanged: (v) => feed = v)
/// ```
class StudioInputGroup extends StatefulWidget {
  /// A field with add-ons.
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

  /// The text; yours to dispose.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The add-on before the text.
  final Widget? leading;

  /// The add-on after the text.
  final Widget? trailing;

  /// The label above it.
  final String? labelText;

  /// What it says while empty.
  final String? hintText;

  /// A note under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// The label as a widget, in [labelText]'s place (the widget wins): a [Text] is printed as the label is, any other
  /// widget as given.
  final Widget? label;

  /// The hint as a widget, in [hintText]'s place (the widget wins).
  final Widget? hint;

  /// The note under it as a widget, in [helperText]'s place (the widget wins).
  final Widget? helper;

  /// What is wrong as a widget, in [errorText]'s place (the widget wins); it marks the field invalid.
  final Widget? error;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the text is submitted.
  final ValueChanged<String>? onSubmitted;

  /// The keyboard it asks for.
  final TextInputType? keyboardType;

  /// What it lets through.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether it takes text.
  final bool enabled;

  /// Its style, over [StudioComponentThemes.textField].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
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

  Widget _plate(BuildContext context, Widget child) {
    final theme = StudioTheme.of(context);
    final layered = RawStyleOf([
      widget.style,
      theme.components.textField,
    ], const {});
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: StudioSpacing.medium),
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
          child: Center(widthFactor: 1, child: child),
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
                  ExcludeSemantics(child: _plate(context, widget.leading!)),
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
                  ExcludeSemantics(child: _plate(context, widget.trailing!)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A one-time code: one small readout window per figure, the figures lit
/// in the indicator; the window the next figure goes in has its edge lit.
/// Paste fills them all; Backspace walks back.
///
/// Built on ui_core's RawOtpField (one input under the windows, so a
/// screen reader and autofill meet one field).
///
/// ```dart
/// StudioCodeField(length: 6, semanticLabel: 'Sign-in code', onCompleted: verify)
/// ```
class StudioCodeField extends StatelessWidget {
  /// A code of [length] figures.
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
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// How many figures.
  final int length;

  /// The code; yours to dispose.
  final RawOtpController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Called as the code changes.
  final ValueChanged<String>? onChanged;

  /// Called once every window holds a figure.
  final ValueChanged<String>? onCompleted;

  /// The label above it.
  final String? labelText;

  /// What a screen reader calls it; [labelText] when null.
  final String? semanticLabel;

  /// What is wrong, under it.
  final String? errorText;

  /// The label as a widget, in [labelText]'s place (the widget wins): a [Text] is printed as the label is, any other
  /// widget as given.
  final Widget? label;

  /// What is wrong as a widget, in [errorText]'s place (the widget wins); it marks the field invalid.
  final Widget? error;

  /// Whether it takes figures.
  final bool enabled;

  /// Whether its figures are hidden.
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

/// A count you step: its figures in a readout window between a key that
/// takes one away and a key that adds one, the keys as tall as the window
/// (the control's height, or taller as the figures grow). The arrow keys
/// step it while it has the keyboard; a screen reader reads and steps it as
/// a value. A key at a bound goes dark.
///
/// A null [onChanged] disables it.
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
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// The count.
  final int value;

  /// Called with the next count; null disables it.
  final ValueChanged<int>? onChanged;

  /// The least count.
  final int min;

  /// The most count.
  final int max;

  /// How much a key steps.
  final int step;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// How the count reads (`'$value min'`); the figure in the reader's
  /// digits when null.
  final String Function(int value)? format;

  /// The take-away key's name; when null, the localized
  /// [StudioLocalizations.stepperDecreaseLabel] ("Fewer").
  final String? decreaseLabel;

  /// The add key's name; when null, the localized
  /// [StudioLocalizations.stepperIncreaseLabel] ("More").
  final String? increaseLabel;

  /// What is wrong, under the stepper beside a lit lamp, as under a text
  /// field; the readout's rim lights in the danger colour and the count is
  /// heard as invalid. Empty marks it invalid with the lamp alone.
  final String? errorText;

  /// What is wrong as a widget, in [errorText]'s place (the widget wins); it
  /// marks the stepper invalid.
  final Widget? error;

  @override
  Widget build(BuildContext context) {
    final stepper = studioPartStyled(
      context,
      style: style,
      component: StudioTheme.of(context).components.stepper,
      child: _build(context),
    );
    if (errorText == null && error == null) return stepper;
    return StudioFieldFrame(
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
    return Semantics(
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
                          StudioLocalizations.of(context).stepperDecreaseLabel,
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
                          child: Text(text(value), maxLines: 1, style: figure),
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
                          StudioLocalizations.of(context).stepperIncreaseLabel,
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

/// Any control with its label above it, its help under it and its error
/// beside a lit lamp in the help's place, read to a screen reader as one
/// field (its name, its hint, its validity). A group of controls (a row or
/// column of them, a segmented choice, a stepper, chips) keeps each
/// control's own node and tap, and the label names the group
/// ([mergeSemantics]).
///
/// Built on ui_core's RawInputDecorator; a [StudioTextField] carries its own label
/// and needs none.
///
/// ```dart
/// StudioFormField(labelText: 'Publish at', helperText: "Your listeners' time", child: StudioTimePicker(value: time, semanticLabel: 'Publish at', onChanged: setTime))
/// ```
class StudioFormField extends StatelessWidget {
  /// [child] as a field.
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
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// The control.
  final Widget child;

  /// Its label.
  final String? labelText;

  /// A note under it.
  final String? helperText;

  /// What is wrong, in the help's place.
  final String? errorText;

  /// The label as a widget, in [labelText]'s place (the widget wins): a [Text] is printed as the label is, any other
  /// widget as given.
  final Widget? label;

  /// The note under it as a widget, in [helperText]'s place (the widget wins).
  final Widget? helper;

  /// What is wrong as a widget, in [errorText]'s place (the widget wins); it marks the field invalid.
  final Widget? error;

  /// Whether it must be filled in (a screen reader says so).
  final bool isRequired;

  /// Whether the control is on.
  final bool enabled;

  /// Whether the control is one node that takes the label as its name
  /// (true) or a group the label names (false). Left null, ui_core's
  /// RawInputDecorator reads what the child brings to the semantics tree: one
  /// control is one node; several (a stepper's keys, a segmented choice,
  /// radios, chips) keep each its own node and tap, the label naming them;
  /// and a group that already names itself is not named again.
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
                      child: wrong,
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

Widget _nothing(BuildContext context, String words) {
  final theme = StudioTheme.of(context);
  return SizedBox(
    height: RawControlBox.grownHeight(
      context,
      theme.controlHeight,
      theme.textTheme.body,
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.only(
        start:
            StudioSpacing.medium +
            StudioSpacing.hair -
            StudioMetrics.recessInset,
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          words,
          style: theme.textTheme.body.copyWith(
            color: theme.colors.onDisplayMuted,
          ),
        ),
      ),
    ),
  );
}

// A combobox's or tag input's list hangs flush from its field; it stands
// clear of it by a select's gap, on whichever side it opens, so its rim
// doesn't run against the field's.
Widget _suggestions(BuildContext context, Widget list) => Padding(
  padding: const EdgeInsets.symmetric(vertical: StudioSpacing.tight),
  child: StudioListBezel(child: list),
);

// A combobox's open list, which knows whether a key or the pointer has moved
// since it opened. A list the keys open (a letter typed, an arrow) has moved
// from the start.
class _OpenedList extends StatefulWidget {
  const _OpenedList({required this.child});

  final Widget child;

  // Whether the list round [context] has moved since it opened; true
  // outside one.
  static bool movedOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Moved>()?.moved ?? true;

  @override
  State<_OpenedList> createState() => _OpenedListState();
}

class _OpenedListState extends State<_OpenedList> {
  bool _moved = HardwareKeyboard.instance.logicalKeysPressed.isNotEmpty;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_key);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_key);
    super.dispose();
  }

  bool _key(KeyEvent event) {
    _move();
    return false;
  }

  void _move() {
    if (!_moved && mounted) setState(() => _moved = true);
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    // Not a finger's hover: the web sends one as a finger lifts, and no
    // exit follows it.
    onHover: (e) {
      if (e.kind != PointerDeviceKind.touch) _move();
    },
    child: _Moved(moved: _moved, child: widget.child),
  );
}

class _Moved extends InheritedWidget {
  const _Moved({required this.moved, required super.child});

  final bool moved;

  @override
  bool updateShouldNotify(_Moved old) => old.moved != moved;
}

// A search on its way: a small ring of lamps and its word, where the
// options will stand.
Widget _searching(BuildContext context) {
  final theme = StudioTheme.of(context);
  return SizedBox(
    height: RawControlBox.grownHeight(
      context,
      theme.controlHeight,
      theme.textTheme.body,
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.only(
        start:
            StudioSpacing.medium +
            StudioSpacing.hair -
            StudioMetrics.recessInset,
      ),
      child: Row(
        children: [
          const ExcludeSemantics(child: StudioSpinner(size: 16)),
          const SizedBox(width: StudioSpacing.small),
          Flexible(
            child: Text(
              RawWidgetsLocalizations.of(context).loadingLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.body.copyWith(
                color: theme.colors.onDisplayMuted,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

// A search that failed: what happened, and Try again as an option row, lit
// while the keys are on it (the keyboard stays in the field).
Widget _failed(BuildContext context, RawSearchError error) {
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _nothing(context, words.searchFailedMessage),
      Semantics(
        button: true,
        label: words.retryButtonLabel,
        onTap: error.retry,
        excludeSemantics: true,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: error.retry,
            child: StudioMenuRow(
              label: Text(words.retryButtonLabel),
              highlighted: error.focused,
            ),
          ),
        ),
      ),
    ],
  );
}

/// A field that suggests: type, and the options whose text matches open in
/// a glass list under it; the arrows walk them, Enter takes the highlighted one and
/// the field keeps the keyboard. With [requireSelection] only an option may
/// stand in it. Given [search] in place of [options], it asks for the options
/// as the typing rests ([debounceDuration]): while it looks the list says so,
/// and when the search fails the list says that and offers Try again.
///
/// Built on ui_core's RawCombobox. Enter is taken in the entry's
/// editing-complete (never its submit), so on the web the keyboard keeps
/// typing after it.
///
/// ```dart
/// StudioCombobox<String>(labelText: 'Show', options: shows, labelOf: (s) => s, value: show, onSelected: (s) => setState(() => show = s))
/// ```
class StudioCombobox<T extends Object> extends StatelessWidget {
  /// A combobox over [options].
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

  /// What may be chosen, when there is no [search].
  final Iterable<T> options;

  /// Finds the options for the text typed, in place of filtering [options]
  /// (a lookup on a server).
  final RawOptionSearch<T>? search;

  /// How long the typing rests before [search] runs; null runs it at once.
  final Duration? debounceDuration;

  /// Each option's text.
  final String Function(T option) labelOf;

  /// An option's text in the list, in place of [labelOf]'s (which stays its name for typing and a screen reader): a
  /// [Text] in the row's lettering, or any widget.
  final Widget Function(BuildContext context, T option)? optionBuilder;

  /// The option chosen.
  final T? value;

  /// Called with the option taken.
  final ValueChanged<T>? onSelected;

  /// The label above it.
  final String? labelText;

  /// What it says while empty.
  final String? hintText;

  /// A note under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// The label as a widget, in [labelText]'s place (the widget wins): a [Text] is printed as the label is, any other
  /// widget as given.
  final Widget? label;

  /// The hint as a widget, in [hintText]'s place (the widget wins).
  final Widget? hint;

  /// The note under it as a widget, in [helperText]'s place (the widget wins).
  final Widget? helper;

  /// What is wrong as a widget, in [errorText]'s place (the widget wins); it marks the field invalid.
  final Widget? error;

  /// What the list says when nothing matches; when null, the localized
  /// [StudioLocalizations.comboboxEmptyLabel] ("Nothing matches").
  final String? emptyText;

  /// Whether only an option may stand in it.
  final bool requireSelection;

  /// Whether it takes text.
  final bool enabled;

  /// Whether `option` may be taken.
  final bool Function(T option)? isOptionEnabled;

  /// The window's style, over [StudioComponentThemes.textField].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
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
        loadingBuilder: _searching,
        errorBuilder: _failed,
        displayStringForOption: labelOf,
        value: value,
        onSelected: onSelected,
        requireSelection: requireSelection,
        isOptionEnabled: isOptionEnabled,
        // One lit slot: the pointer's row is the keys' row.
        highlightFollowsPointer: true,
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
                    color: enabled ? c.onDisplayMuted : c.disabled,
                  ),
                ),
              ),
            ),
          ),
        ),
        optionBuilder: (context, option, states) => StudioMenuRow(
          label: optionBuilder?.call(context, option) ?? Text(labelOf(option)),
          states: states,
          // Opened on its value by a pointer, the list marks the value as
          // chosen only (its lamp, heavier words), as a select's list does,
          // until a key or the pointer moves: lit, it would read as the
          // keys parked on it.
          highlighted:
              states.contains(WidgetState.selected) &&
                  !_OpenedList.movedOf(context)
              ? false
              : null,
          showLamp: true,
        ),
        surfaceBuilder: (context, list) =>
            _OpenedList(child: _suggestions(context, list)),
        emptyBuilder: (context) => _nothing(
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

/// Values as small engraved plates in one glass window, with an entry after
/// them that suggests from [options] (and, given [onCreate], makes a new
/// value of its text on Enter or a comma). Each plate's cross removes it;
/// Backspace in the empty entry takes the last. Enter keeps the keyboard in
/// the entry for the next. Given [search] in place of [options], it asks for
/// suggestions as the typing rests ([debounceDuration]), the list saying
/// while it looks and offering Try again when the search fails.
///
/// Built on ui_core's RawTagInput; Enter is taken in the entry's
/// editing-complete (never its submit), so on the web typing carries on.
///
/// ```dart
/// StudioTagInput<String>(labelText: 'Topics', values: topics, options: allTopics, labelOf: (t) => t, onChanged: (next) => setState(() => topics = next))
/// ```
class StudioTagInput<T extends Object> extends StatefulWidget {
  /// Tags over [values].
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

  /// Called with the next values.
  final ValueChanged<List<T>> onChanged;

  /// What may be suggested, when there is no [search].
  final Iterable<T> options;

  /// Finds suggestions for the text typed, in place of filtering
  /// [options] (a lookup on a server).
  final RawOptionSearch<T>? search;

  /// How long the typing rests before [search] runs; null runs it at once.
  final Duration? debounceDuration;

  /// Each value's text.
  final String Function(T value) labelOf;

  /// An option's text in the list, in place of [labelOf]'s (which stays its name for typing and a screen reader): a
  /// [Text] in the row's lettering, or any widget.
  final Widget Function(BuildContext context, T option)? optionBuilder;

  /// Makes a value of typed text; null takes only [options].
  final T? Function(String words)? onCreate;

  /// The label above it.
  final String? labelText;

  /// What it says while it holds nothing.
  final String? hintText;

  /// A note under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// The label as a widget, in [labelText]'s place (the widget wins): a [Text] is printed as the label is, any other
  /// widget as given.
  final Widget? label;

  /// The hint as a widget, in [hintText]'s place (the widget wins).
  final Widget? hint;

  /// The note under it as a widget, in [helperText]'s place (the widget wins).
  final Widget? helper;

  /// What is wrong as a widget, in [errorText]'s place (the widget wins); it marks the field invalid.
  final Widget? error;

  /// The most values it takes.
  final int? maxTags;

  /// Whether it takes input.
  final bool enabled;

  /// Whether `option` may be taken.
  final bool Function(T option)? isOptionEnabled;

  /// A plate's cross's name, before the plate's text ("Remove
  /// Interviews"); when null, the localized
  /// [RawWidgetsLocalizations.tagInputDeleteLabel] ("Remove").
  final String? removeLabel;

  /// The window's style, over [StudioComponentThemes.textField].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `mouseCursor`, `depth`, `shadows`,
  /// `motion`, `backgroundBuilder` and `foregroundBuilder`.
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
        loadingBuilder: _searching,
        errorBuilder: _failed,
        displayStringForOption: widget.labelOf,
        onCreate: widget.onCreate,
        maxTags: widget.maxTags,
        isOptionEnabled: widget.isOptionEnabled,
        highlightFollowsPointer: true,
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
                      const EdgeInsets.all(StudioMetrics.recessInset),
                  child: RawChipGroup(
                    spacing: StudioSpacing.tight,
                    runSpacing: StudioSpacing.tight,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ...tags,
                      ConstrainedBox(
                        constraints: const BoxConstraints(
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
          padding: const EdgeInsets.symmetric(
            horizontal: StudioSpacing.small - StudioSpacing.hair,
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
  static const double _face = 32;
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
    // A finger's plate is a key as tall as the window's line, its target
    // over the floor; a pointer's is the small engraved plate.
    final reach = floor.height >= _face
        ? math.max(floor.height, theme.controlHeight)
        : _face;
    final faceHeight = math.max(
      reach,
      MediaQuery.textScalerOf(context).scale(style.fontSize!) *
              (style.height ?? 1.2) +
          2 * StudioSpacing.tight,
    );
    return SizedBox(
      height: faceHeight,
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
