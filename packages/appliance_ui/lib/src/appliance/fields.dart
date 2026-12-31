/// Text fields for special content: [ApplianceSearchField],
/// [AppliancePasswordField], [ApplianceInputGroup] and [ApplianceOtpField]; and
/// [ApplianceField], which gives any control a label, a help text and an error
/// text.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'dates.dart' show ApplianceDatePicker;
import 'localizations.dart';
import 'material.dart';
import 'select.dart' show ApplianceSelect;
import 'shared/corners.dart';
import 'shared/field_frame.dart';
import 'shared/field_key.dart';
import 'shared/slot.dart';
import 'shared/window.dart';
import 'text_field.dart';
import 'theme.dart';
import 'shared/field_text.dart';
import 'text_selection.dart';

/// A search field, with an icon and a button to clear it. Use [onSubmitted] to
/// search on Enter, or [onChanged] to search while the user types.
///
/// ```dart
/// ApplianceSearchField(hintText: 'Search the shop', onSubmitted: (words) {})
/// ```
class ApplianceSearchField extends StatefulWidget {
  /// A search field.
  const ApplianceSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText,
    this.semanticLabel,
    this.clearLabel,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
    this.style,
  });

  /// The controller for the text; null creates one. You dispose the one you
  /// give.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Shown while it is empty.
  final String? hintText;

  /// The name for a screen reader; null says "Search" in the user's language.
  final String? semanticLabel;

  /// The name of the button that clears it, for a screen reader; null says
  /// "Clear" in the user's language.
  final String? clearLabel;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter or the search key.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [ApplianceThemeData.textFieldStyle].
  ///
  /// Also uses `iconSize` and `tapTargetSize`.
  final ApplianceStyle? style;

  @override
  State<ApplianceSearchField> createState() => _ApplianceSearchFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _ApplianceSearchFieldState extends State<ApplianceSearchField> {
  TextEditingController? _own;
  FocusNode? _ownFocus;

  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'ApplianceSearchField'));

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(ApplianceSearchField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _own)?.removeListener(_changed);
      _controller.addListener(_changed);
    }
  }

  void _changed() => setState(() {});

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
    _focus.requestFocus();
  }

  @override
  void dispose() {
    _controller.removeListener(_changed);
    _own?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawEscapeClears(
    child: ApplianceTextField(
      controller: _controller,
      focusNode: _focus,
      hintText: widget.hintText,
      semanticLabel:
          widget.semanticLabel ??
          RawWidgetsLocalizations.of(context).searchFieldLabel,
      leading: ApplianceTheme.of(context).glyphs
          .build(context, RawGlyph.search),
      trailing: _controller.text.isEmpty || !widget.enabled
          ? null
          : ApplianceFieldKey(
              style: widget.style,
              icon: ApplianceTheme.of(context).glyphs
                  .build(context, RawGlyph.clear),
              semanticLabel:
                  widget.clearLabel ??
                  RawWidgetsLocalizations.of(context).clearButtonTooltip,
              onPressed: _clear,
            ),
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      textInputAction: TextInputAction.search,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      style: widget.style,
    ),
  );
}

/// A password field, with a button that shows the text and hides it again.
///
/// ```dart
/// AppliancePasswordField(labelText: 'Password', onChanged: (words) {})
/// ```
class AppliancePasswordField extends StatelessWidget {
  /// A password field.
  const AppliancePasswordField({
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
    this.textInputAction,
    this.autofillHints = const [AutofillHints.password],
    this.hideOnBlur = false,
    this.enabled = true,
    this.style,
  });

  /// The controller for the text; null creates one. You dispose the one you
  /// give.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The label above it; null uses [ApplianceLocalizations.passwordLabel],
  /// "Password", when there is no [label].
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText]; with one the field has an error. A
  /// screen reader still reads [errorText].
  final Widget? error;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter.
  final ValueChanged<String>? onSubmitted;

  /// What the Enter key of the keyboard does.
  final TextInputAction? textInputAction;

  /// What the password manager can fill in.
  final Iterable<String> autofillHints;

  /// Whether the text is hidden again when the field loses the focus.
  final bool hideOnBlur;

  /// Whether it can be used.
  final bool enabled;

  /// Its style, over [ApplianceThemeData.textFieldStyle].
  ///
  /// Also uses `iconSize` and `tapTargetSize`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) => RawPasswordReveal(
    focusNode: focusNode,
    hideOnBlur: hideOnBlur,
    builder: (context, password) => ApplianceTextField(
      controller: controller,
      focusNode: focusNode,
      labelText:
          labelText ??
          (label == null
              ? ApplianceLocalizations.of(context).passwordLabel
              : null),
      label: label,
      helperText: helperText,
      helper: helper,
      errorText: errorText,
      error: error,
      obscureText: password.obscured,
      autofillHints: autofillHints,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: textInputAction,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      enabled: enabled,
      style: style,
      trailing: ApplianceFieldKey(
        style: style,
        icon: ApplianceTheme.of(context).glyphs.build(
          context,
          password.obscured ? RawGlyph.reveal : RawGlyph.conceal,
        ),
        semanticLabel: password.toggleLabel,
        latched: !password.obscured,
        onPressed: enabled ? password.toggle : null,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

/// A text field with a text before or after what the user types, as a currency
/// or a unit.
///
/// ```dart
/// ApplianceInputGroup(labelText: 'Weight', suffix: 'kg', keyboardType: TextInputType.number)
/// ```
class ApplianceInputGroup extends StatefulWidget {
  /// A field with [prefix] and [suffix].
  const ApplianceInputGroup({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.semanticLabel,
    this.prefix,
    this.suffix,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.inputFormatters,
    this.enabled = true,
    this.style,
  });

  /// The controller for the text; null creates one. You dispose the one you
  /// give.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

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

  /// A widget in place of [errorText]; with one the field has an error. A
  /// screen reader still reads [errorText].
  final Widget? error;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// The text before what the user types, as "£" or "https://".
  final String? prefix;

  /// The text after what the user types, as "kg".
  final String? suffix;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter.
  final ValueChanged<String>? onSubmitted;

  /// The kind of keyboard.
  final TextInputType? keyboardType;

  /// Formatters for the text, as in [TextField].
  final List<TextInputFormatter>? inputFormatters;

  /// Whether it can be used.
  final bool enabled;

  /// Its style, over [ApplianceThemeData.textFieldStyle].
  final ApplianceStyle? style;

  @override
  State<ApplianceInputGroup> createState() => _ApplianceInputGroupState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('prefix', prefix, defaultValue: null))
      ..add(StringProperty('suffix', suffix, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _ApplianceInputGroupState extends State<ApplianceInputGroup> {
  TextEditingController? _own;
  FocusNode? _ownFocus;

  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'ApplianceInputGroup'));

  @override
  void dispose() {
    _own?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final error = (widget.errorText != null || widget.error != null);
    // The style at rest for what the well holds: its height, the room round
    // the words and their style.
    final look = RawStyleOf(
      [widget.style, theme.textFieldStyle],
      {if (!widget.enabled) WidgetState.disabled},
    );
    final height = applianceGrownHeight(context, theme.controlHeight);
    Widget addOn(String words, {required bool start}) {
      final side = BorderSide(color: c.seamShade, width: 1);
      return DecoratedBox(
        decoration: BoxDecoration(
          color: c.surface,
          border: BorderDirectional(
            end: start ? side : BorderSide.none,
            start: start ? BorderSide.none : side,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ApplianceSpacing.medium,
          ),
          child: Center(
            widthFactor: 1,
            child: RawCapCenter(
              capHeightFactor: theme.capHeightFactor,
              // The entry's node says the words, after its name.
              child: ExcludeSemantics(
                child: Text(
                  words,
                  style: theme.textTheme.body.copyWith(
                    color: widget.enabled ? c.textMuted : c.textDisabled,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return applianceFieldFrame(
      labelText: widget.labelText,
      semanticLabel: widget.semanticLabel,
      helperText: widget.helperText,
      errorText: widget.errorText,
      label: widget.label,
      helper: widget.helper,
      error: widget.error,
      enabled: widget.enabled,
      control: RawInputGroup(
        focusNode: _focus,
        enabled: widget.enabled,
        isError: error,
        builder: (context, states, child) {
          final layered = RawStyleOf([
            widget.style,
            theme.textFieldStyle,
          ], states);
          final face = layered.on(
            ApplianceSurfaceDecoration.well(
              c,
              radius: theme.radiusWell,
            ).copyWith(
              lift: widget.enabled ? -1 : -0.5,
              focus: states.contains(WidgetState.focused)
                  ? c.focus
                  : c.focus.withValues(alpha: 0),
            ),
            colors: c,
          );
          // What the well holds stays inside the corners it is drawn
          // with, an app's own included.
          final direction = Directionality.of(context);
          final drawn = face.resolveCorners(theme, direction).borderRadius;
          return AnimatedApplianceSurface(
            decoration: face,
            child: ClipRRect(
              borderRadius: face.radius,
              clipper: drawn == null
                  ? null
                  : ApplianceCornerClipper(drawn, direction),
              child: child,
            ),
          );
        },
        child: SizedBox(
          height: look.sizeOf(Size(0, height)).height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.prefix != null) addOn(widget.prefix!, start: true),
              Expanded(
                child: Padding(
                  padding:
                      look.padding(Directionality.of(context)) ??
                      const EdgeInsets.symmetric(
                        horizontal: ApplianceSpacing.medium,
                      ),
                  child: RawCapCenter(
                    capHeightFactor: theme.capHeightFactor,
                    child: Semantics(
                      container: true,
                      // The name, then the add-ons' words: merged into a
                      // field's node, add-ons of their own would come first.
                      label: [
                        ?(widget.semanticLabel ??
                            widget.labelText ??
                            applianceTextOf(widget.label)),
                        ?widget.prefix,
                        ?widget.suffix,
                      ].join('\n'),
                      child: RawTextEntryBox(
                        minHeight: height,
                        controller: _controller,
                        maxLines: 1,
                        hint: applianceHint(
                          widget.hint,
                          widget.hintText,
                          theme.textTheme.body.copyWith(color: c.textMuted),
                        ),
                        child: RawTextField(
                          controller: _controller,
                          focusNode: _focus,
                          style: applianceFieldBaseStyle(theme).merge(
                            look.text(
                              theme.textTheme.body.copyWith(
                                color: widget.enabled ? c.text : c.textDisabled,
                              ),
                            ),
                          ),
                          cursorColor: c.signal,
                          cursorWidth: 2,
                          keyboardType: widget.keyboardType,
                          inputFormatters: widget.inputFormatters,
                          onChanged: widget.onChanged,
                          onSubmitted: widget.onSubmitted,
                          enabled: widget.enabled,
                          selectionColor: c.signal.withValues(alpha: 0.3),
                          keyboardAppearance: c.brightness,
                          contextMenuBuilder:
                              ApplianceTextSelectionMenu.editable,
                          selectionControls:
                              ApplianceTextSelectionControls.forPlatform(
                                defaultTargetPlatform,
                              ),
                          magnifierConfiguration:
                              ApplianceTextMagnifier.configuration,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (widget.suffix != null) addOn(widget.suffix!, start: false),
            ],
          ),
        ),
      ),
    );
  }
}

/// A field for a code sent to the user, with a display for each character. A
/// code can be pasted. A screen reader reads it as one text field.
///
/// ```dart
/// ApplianceOtpField(onCompleted: (code) {})
/// ```
class ApplianceOtpField extends StatelessWidget {
  /// A field for a code of [length] characters.
  const ApplianceOtpField({
    super.key,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onCompleted,
    this.semanticLabel,
    this.isError = false,
    this.enabled = true,
    this.autofocus = false,
    this.obscureText = false,
    this.style,
  });

  /// The number of characters.
  final int length;

  /// The controller for the code; null creates one. You dispose the one you
  /// give.
  final RawOtpController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Called as the code changes.
  final ValueChanged<String>? onChanged;

  /// Called with the code when all characters are there.
  final ValueChanged<String>? onCompleted;

  /// The name for a screen reader; null says "One-time code" in the user's
  /// language.
  final String? semanticLabel;

  /// Whether the code is wrong; the border is then red.
  final bool isError;

  /// Whether it can be used.
  final bool enabled;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Whether the characters are hidden.
  final bool obscureText;

  /// The style of each character, over [ApplianceThemeData.displayStyle].
  ///
  /// Doesn't use `padding`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final cell = theme.controlHeight;
    return RawOtpField(
      length: length,
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onCompleted: onCompleted,
      semanticLabel: semanticLabel,
      isError: isError,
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
                    ? ApplianceSpacing.large
                    : ApplianceSpacing.small,
              ),
            slot,
          ],
        ],
      ),
      slotBuilder: (context, slot) {
        final states = <WidgetState>{
          if (!slot.enabled) WidgetState.disabled,
          if (slot.focused && slot.active) WidgetState.focused,
          if (slot.isError) WidgetState.error,
        };
        final layered = RawStyleOf([style, theme.displayStyle], states);
        final face = layered.on(
          applianceWindowDecoration(
            theme,
            ApplianceSurfaceDecoration.well(
              c,
              radius: theme.radiusSmallKey,
              fill: c.display,
            ).copyWith(
              lift: slot.enabled ? -1 : -0.5,
              foreground: slot.enabled ? c.onDisplay : c.textDisabled,
              focus: slot.focused && slot.active
                  ? c.focus
                  : c.focus.withValues(alpha: 0),
            ),
          ),
          colors: theme.colors,
        );
        // A style's sizes hold each cell.
        final box = layered.sizeOf(Size(cell * 0.75, cell));
        return SizedBox(
          width: box.width,
          height: box.height,
          child: applianceWindowFigures(
            theme,
            AnimatedApplianceSurface(
              decoration: face,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    slot.obscured && slot.filled ? '•' : slot.character,
                    style: layered.text(
                      theme.textTheme.figure.copyWith(color: face.foreground),
                    ),
                  ),
                  if (slot.focused && slot.active && !slot.filled)
                    Positioned(
                      bottom: ApplianceSpacing.small,
                      child: Container(
                        width: cell * 0.36,
                        height: 2,
                        color: c.signal,
                      ),
                    ),
                ],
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
      ..add(IntProperty('length', length))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'error'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

/// A label, a help text and an error text for any control that has none of its
/// own, as an [ApplianceSwitch] or an [ApplianceSlider].
///
/// For a screen reader the label is the name of a single control. When [child]
/// has several, as radio buttons, each keeps its name and the label is that of
/// the group.
///
/// ```dart
/// ApplianceField(labelText: 'Delivery day', helperText: 'We deliver Monday to Saturday.', child: ApplianceSwitch(value: true, onChanged: (on) {}))
/// ```
class ApplianceField extends StatelessWidget {
  /// [child] with a label, a help text and an error text.
  const ApplianceField({
    super.key,
    required this.child,
    this.labelText,
    this.helperText,
    this.errorText,
    this.label,
    this.helper,
    this.error,
    this.required = false,
    this.enabled = true,
    this.focusNode,
    this.mergeSemantics,
    this.style,
  });

  /// The control.
  final Widget child;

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

  /// A widget in place of [errorText]; with one the field has an error. A
  /// screen reader still reads [errorText].
  final Widget? error;

  /// Whether an answer is needed: the label has a mark, and a screen reader
  /// says it.
  final bool required;

  /// Whether the control can be used; the label is fainter when not.
  final bool enabled;

  /// The focus node of the control, so that a press on the label gives it the
  /// focus.
  final FocusNode? focusNode;

  /// Whether a screen reader reads the control and its label as one (true), or
  /// the label as the name of a group (false). Null decides by [child]: one
  /// control or several.
  final bool? mergeSemantics;

  /// The style of the label, the help text and the error text, over
  /// [ApplianceThemeData.fieldLabelStyle].
  ///
  /// Uses only `foregroundColor`, `padding` and `textStyle`.
  final ApplianceStyle? style;

  // The name a select or a date picker gives its own node, seen through the
  // wrappers a form puts round a control.
  static String? _ownName(Widget w) => switch (w) {
    ApplianceSelect(:final semanticLabel) ||
    ApplianceDatePicker(:final semanticLabel) => semanticLabel,
    Align(:final child?) ||
    Padding(:final child?) ||
    SizedBox(:final child?) ||
    ConstrainedBox(:final child?) => _ownName(child),
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    // A control whose button already says the label's words: the field draws
    // the label but does not say it, so it is read once, not "Format, Format".
    final own = _ownName(child)?.trim().toLowerCase();
    final heard =
        own != null && own.isNotEmpty && own == labelText?.trim().toLowerCase();
    return applianceFieldFrame(
      labelText: labelText,
      labelSaid: heard,
      helperText: helperText,
      errorText: errorText,
      label: label,
      helper: helper,
      error: error,
      required: required,
      enabled: enabled,
      focusNode: focusNode,
      mergeSemantics: mergeSemantics,
      control: child,
      style: style,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'));
  }
}
