/// Appliance's other fields, all wells in the panel like
/// [ApplianceTextField]: [ApplianceSearchField] (a lens and a clear key),
/// [AppliancePasswordField] (a key that shows the text), [ApplianceInputGroup]
/// (a well with its units moulded at its ends), [ApplianceOtpField] (a code in
/// display-window cells) and [ApplianceField] (any control with its label,
/// help and error).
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
import 'shared/slot.dart';
import 'shared/window.dart';
import 'text_field.dart';
import 'theme.dart';
import 'shared/field_text.dart';
import 'text_selection.dart';

/// A small key standing inside a well's end: a search's clear key, a
/// password's eye. Its target reaches the base round it.
class _WellKey extends StatelessWidget {
  const _WellKey({
    this.style,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.latched = false,
  });

  // The field's style: its `tapTargetSize` raises the key's target.
  final ApplianceStyle? style;
  final Widget icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final bool latched;

  @override
  Widget build(BuildContext context) {
    final c = ApplianceTheme.of(context).colors;
    return RawButton(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      // A latched key (the eye, revealing) is a button that is selected.
      semanticSelected: latched ? true : null,
      builder: (context, states, _) {
        final down = latched || states.contains(WidgetState.pressed);
        final disabled = states.contains(WidgetState.disabled);
        final face =
            (down
                    ? ApplianceSurfaceDecoration.keyDown(
                        c,
                        radius: ApplianceTheme.of(context).radiusSmallKey,
                      )
                    : ApplianceSurfaceDecoration.key(
                        c,
                        radius: ApplianceTheme.of(context).radiusSmallKey,
                      ))
                .copyWith(
                  lift: disabled ? 0.3 : null,
                  foreground: disabled ? c.textDisabled : c.textMuted,
                  focus: states.contains(WidgetState.focused)
                      ? c.focus
                      : c.focus.withValues(alpha: 0),
                );
        return applianceTapTarget(
          context,
          RawStyleOf([
            style,
            ApplianceTheme.of(context).textFieldStyle,
          ], states),
          child: SizedBox.square(
            dimension: 28,
            child: AnimatedApplianceSurface(
              decoration: face,
              child: Center(
                child: IconTheme.merge(
                  data: IconThemeData(size: 16, color: face.foreground),
                  child: icon,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A search field: a well with a lens at its start and, once something is
/// typed, a small clear key at its end. The keyboard's action key reads
/// "Search".
///
/// [onSubmitted] runs the search (the keyboard's key, Enter); [onChanged]
/// as the text changes, for a search as you type.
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

  /// The text's controller; one you give is yours to dispose.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// What the well says while it is empty.
  final String? hintText;

  /// The field's name for a screen reader; null reads the reader's word
  /// ("Search").
  final String? semanticLabel;

  /// The clear key's name for a screen reader; null reads the reader's word
  /// ("Clear").
  final String? clearLabel;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Runs the search.
  final ValueChanged<String>? onSubmitted;

  /// Whether the field takes words.
  final bool enabled;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The well's style, over [ApplianceThemeData.textFieldStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth`, `shadows` and `tapTargetSize`.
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
  Widget build(BuildContext context) => ApplianceTextField(
    controller: _controller,
    focusNode: _focus,
    hintText: widget.hintText,
    semanticLabel:
        widget.semanticLabel ??
        RawWidgetsLocalizations.of(context).searchFieldLabel,
    leading: ApplianceTheme.of(context).glyphs.build(context, RawGlyph.search),
    trailing: _controller.text.isEmpty || !widget.enabled
        ? null
        : _WellKey(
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
  );
}

/// A password field: the text hidden, and a small key at the well's end
/// that shows them while it is latched down (and hides them again).
///
/// [hideOnBlur] hides them again when the field loses the focus.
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

  /// The text's controller; one you give is yours to dispose.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The text over the well, which a screen reader names the field by;
  /// null says [ApplianceLocalizations.passwordLabel] ("Password").
  final String? labelText;

  /// Help under the well.
  final String? helperText;

  /// What is wrong, under the well.
  final String? errorText;

  /// The label as a widget, drawn over [labelText]: a [Text] keeps the
  /// label's lettering, any other widget is drawn as given. A [Text]'s words
  /// name the field when [labelText] is null.
  final Widget? label;

  /// The help as a widget, drawn over [helperText]: a [Text] in the help's
  /// print, any other widget as given.
  final Widget? helper;

  /// The error as a widget, drawn over [errorText] beside the fault lamp;
  /// given, the field is in error. A screen reader hears [errorText], else a
  /// [Text]'s words.
  final Widget? error;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard's action key submits the text.
  final ValueChanged<String>? onSubmitted;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// What the platform's password manager may fill in.
  final Iterable<String> autofillHints;

  /// Whether the text hide again when the field loses the focus.
  final bool hideOnBlur;

  /// Whether the field takes words.
  final bool enabled;

  /// The well's style, over [ApplianceThemeData.textFieldStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth`, `shadows` and `tapTargetSize`.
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
      trailing: _WellKey(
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

/// A text field with a prefix or a suffix, such as a currency or a unit.
///
/// A well with what the text is counted in moulded at its ends: a
/// currency before them, a unit after ("£" … ".00", … "kg"). The add-ons are
/// the panel's plastic, standing flush at a parting line inside the well;
/// the whole window backlit while the text has the focus.
///
/// ```dart
/// ApplianceInputGroup(labelText: 'Weight', suffix: 'kg', keyboardType: TextInputType.number)
/// ```
class ApplianceInputGroup extends StatefulWidget {
  /// A well with [prefix] and [suffix].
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

  /// The text's controller; one you give is yours to dispose.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The text over the well.
  final String? labelText;

  /// What the well says while it is empty.
  final String? hintText;

  /// Help under the well.
  final String? helperText;

  /// What is wrong, under the well.
  final String? errorText;

  /// The label as a widget, drawn over [labelText]: a [Text] keeps the
  /// label's lettering, any other widget is drawn as given. A [Text]'s words
  /// name the field when [labelText] is null.
  final Widget? label;

  /// The hint as a widget, drawn over [hintText] while the field is empty: a
  /// [Text] in the hint's print, any other widget as given.
  final Widget? hint;

  /// The help as a widget, drawn over [helperText]: a [Text] in the help's
  /// print, any other widget as given.
  final Widget? helper;

  /// The error as a widget, drawn over [errorText] beside the fault lamp;
  /// given, the field is in error. A screen reader hears [errorText], else a
  /// [Text]'s words.
  final Widget? error;

  /// The field's name for a screen reader, when [labelText] is not shown.
  final String? semanticLabel;

  /// What stands before the text ("£", "https://").
  final String? prefix;

  /// What stands after them ("kg", ".00").
  final String? suffix;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard's action key submits the text.
  final ValueChanged<String>? onSubmitted;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// Formatters run on every change.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether the field takes words.
  final bool enabled;

  /// The well's style, over [ApplianceThemeData.textFieldStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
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

/// A one-time code field.
///
/// A code typed into a display window: each character in a cell of smoked
/// glass, lit in the display's figure; the cell the next character goes in
/// shows a highlighted bar. Six cells stand in two threes.
///
/// [onCompleted] runs when every cell is full. The whole is one text field to
/// a screen reader, and takes a pasted code.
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

  /// How many characters.
  final int length;

  /// The code's controller; one you give is yours to dispose.
  final RawOtpController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Called as the code changes.
  final ValueChanged<String>? onChanged;

  /// Called with the code once every cell is full.
  final ValueChanged<String>? onCompleted;

  /// The field's name for a screen reader; null reads the reader's words
  /// ("One-time code").
  final String? semanticLabel;

  /// Whether the code is wrong: the cells' borders turn red.
  final bool isError;

  /// Whether the field takes a code.
  final bool enabled;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Whether the characters are hidden.
  final bool obscureText;

  /// The cells' style, over [ApplianceThemeData.displayStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `depth`
  /// and `shadows`.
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

/// Any control with its label over it and its help or error under it, as
/// [ApplianceTextField] stands: a switch, a select, a row of radios, a
/// slider. A single control's node takes the label as its name and the
/// error and help as its hint; a group of controls (a row or column of
/// them, a selector, a stepper, chips, a time picker's figures and keys)
/// keeps each control's own node and tap, and the label names the group
/// ([mergeSemantics]). A select or a date picker whose `semanticLabel` is
/// the label's words is heard saying them once.
///
/// ```dart
/// ApplianceField(labelText: 'Delivery day', helperText: 'We deliver Monday to Saturday.', child: ApplianceSwitch(value: true, onChanged: (on) {}))
/// ```
class ApplianceField extends StatelessWidget {
  /// [child] with its label, help and error.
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

  /// What the control is.
  final String? labelText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it beside a red lamp.
  final String? errorText;

  /// The label as a widget, drawn over [labelText]: a [Text] keeps the
  /// label's lettering, any other widget is drawn as given. A [Text]'s words
  /// name the field when [labelText] is null.
  final Widget? label;

  /// The help as a widget, drawn over [helperText]: a [Text] in the help's
  /// print, any other widget as given.
  final Widget? helper;

  /// The error as a widget, drawn over [errorText] beside the fault lamp;
  /// given, the field is in error. A screen reader hears [errorText], else a
  /// [Text]'s words.
  final Widget? error;

  /// Whether an answer is required: said to a screen reader, and marked.
  final bool required;

  /// Whether the control takes input: its label greys when not.
  final bool enabled;

  /// The control's focus node, so a tap on the label focuses it.
  final FocusNode? focusNode;

  /// Whether the control is one node that takes the label as its name
  /// (true) or a group the label names (false). Left null, ui_core's
  /// RawInputDecorator reads what the child brings to the semantics tree: one
  /// control is one node; several (a stepper's keys, a segmented choice,
  /// radios, chips) keep each its own node and tap, the label naming them;
  /// and a group that already names itself is not named again.
  final bool? mergeSemantics;

  /// The label's and the message's style: `foreground`, `textStyle`, and
  /// the label's `padding` (over [ApplianceThemeData.fieldLabelStyle]).
  ///
  /// `minimumSize`, `maximumSize` and `fixedSize` don't apply: a field takes
  /// the size of the control it frames.
  ///
  /// Reads only `foreground`, `padding` and `textStyle`.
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
