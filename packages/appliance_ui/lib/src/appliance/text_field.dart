/// Appliance's text entry: [ApplianceTextField], a sunken well with the
/// caret in signal orange; its [ApplianceFieldLabel] above and its
/// [ApplianceFieldMessage] (help, or an error beside a red fault lamp)
/// below, which every field of Appliance's shares.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/control_light.dart';
import 'material.dart';
import 'theme.dart';
import 'shared/field_frame.dart';
import 'shared/slot.dart';
import 'shared/message_reveal.dart';
import 'shared/field_text.dart';
import 'text_selection.dart';

/// The text over a field: printed on the panel, 14 px medium, 8 px above
/// the well.
///
/// ```dart
/// const ApplianceFieldLabel(Text('Display name'))
/// ```
class ApplianceFieldLabel extends StatelessWidget {
  /// A label reading [text].
  const ApplianceFieldLabel(
    this.text, {
    super.key,
    this.enabled = true,
    this.style,
  });

  /// The text: a [Text] in the label's print, or any widget as given.
  final Widget text;

  /// Whether the field is live; a disabled field's label greys.
  final bool enabled;

  /// Its style, over [ApplianceThemeData.fieldLabelStyle]: `foreground`,
  /// `textStyle` and `padding` (8 under it unless given).
  ///
  /// Reads only `foreground`, `padding` and `textStyle`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final look = RawStyleOf(
      [style, theme.fieldLabelStyle],
      {if (!enabled) WidgetState.disabled},
    );
    return Padding(
      padding:
          look.padding(Directionality.of(context)) ??
          const EdgeInsets.only(bottom: ApplianceSpacing.small),
      child: applianceSlot(
        text,
        look
            .text(
              theme.textTheme.secondary.copyWith(fontWeight: FontWeight.w500),
            )
            .copyWith(
              color: enabled
                  ? look.foregroundColor ?? theme.colors.text
                  : theme.colors.textDisabled,
            ),
        (words, style) => Text(words, style: style),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('text', text))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

/// A field's help, or its error beside a red fault lamp, under its control:
/// a [RawInputDecorator]'s [RawInputDecoratorDetails.helper] and
/// [RawInputDecoratorDetails.error], which a screen reader hears on the
/// control's own node (the error announced as it appears). An empty error
/// marks the well alone.
///
/// ```dart
/// RawInputDecorator(helperText: 'We ring before we come', builder: (context, parts) => Column(children: [parts.control, ApplianceFieldMessage(parts)]), child: const ApplianceTextField())
/// ```
class ApplianceFieldMessage extends StatelessWidget {
  /// The help or the error of [parts].
  const ApplianceFieldMessage(
    this.parts, {
    super.key,
    this.style,
    this.helper,
    this.error,
  });

  /// The field's parts, from its [RawInputDecorator].
  final RawInputDecoratorDetails parts;

  /// Its style: `textStyle` and the help's `foreground` (an error keeps
  /// its danger red).
  ///
  /// `minimumSize`, `maximumSize` and `fixedSize` don't apply: the line takes
  /// the field's width and its text's height.
  ///
  /// Reads only `foreground`, `padding` and `textStyle`.
  final ApplianceStyle? style;

  /// The help drawn in place of [parts]' (a field's `helper`): a [Text] in
  /// the help's print, any other widget as given.
  final Widget? helper;

  /// The error drawn in place of [parts]' (a field's `error`), beside the
  /// fault lamp.
  final Widget? error;

  // The line grows open and fades in (and out) as the field's words come
  // and go, so the fields under it move with it and never jump.
  @override
  Widget build(BuildContext context) =>
      ApplianceMessageReveal(id: parts.errorText, child: _line(context));

  Widget _line(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final look = RawStyleOf([this.style], const {});
    final base = look.text(theme.textTheme.secondary);
    final style = look.foregroundColor == null
        ? base
        : base.copyWith(color: look.foregroundColor);
    final error = applianceFieldText(this.error, parts.error);
    if (parts.errorText != null) {
      if ((parts.errorText!.isEmpty && this.error == null) || error == null) {
        return const SizedBox.shrink();
      }
      final lineHeight = (style.fontSize ?? 14) * (style.height ?? 1);
      return Padding(
        padding:
            look.padding(Directionality.of(context)) ??
            const EdgeInsets.only(top: ApplianceSpacing.small),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: lineHeight,
              child: Center(
                child: ApplianceLamp(lit: true, color: theme.colors.danger),
              ),
            ),
            const SizedBox(width: ApplianceSpacing.small),
            Expanded(
              child: DefaultTextStyle(
                style: base.copyWith(color: theme.colors.danger),
                child: error,
              ),
            ),
          ],
        ),
      );
    }
    final helper = applianceFieldText(this.helper, parts.helper);
    if (helper != null) {
      return Padding(
        padding:
            look.padding(Directionality.of(context)) ??
            const EdgeInsets.only(top: ApplianceSpacing.small),
        child: DefaultTextStyle(style: style, child: helper),
      );
    }
    return const SizedBox.shrink();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('helperText', parts.helperText, defaultValue: null))
      ..add(StringProperty('errorText', parts.errorText, defaultValue: null));
  }
}

/// A text field: a sunken well in the panel, the text printed in it, the
/// caret in signal orange. Focused, the well keeps its own fill and an
/// orange bezel lights round it; with an [errorText], its border and the message
/// under it turn red.
///
/// It is a bare `TextField` (no decoration) in the look's own box, one line
/// centred by its capitals, so it stands level with a key or a select
/// beside it at every density and on every platform.
///
/// A tap anywhere in the well focuses the text. [enabled] false greys it
/// and takes it out of the focus order.
///
/// Reads [style]'s `fill`, `foreground`, `edge`, `minimumSize` (the well's
/// height) and `textStyle` in its states, then
/// [ApplianceThemeData.textFieldStyle]'s.
///
/// ```dart
/// ApplianceTextField(labelText: 'Postcode', hintText: 'e.g. EH3 9DR', controller: postcode)
/// ```
class ApplianceTextField extends StatefulWidget {
  /// A text field.
  const ApplianceTextField({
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
    this.leading,
    this.trailing,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.autofillHints,
    this.inputFormatters,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.style,
  });

  /// The text's controller; without one the field keeps its own. One you
  /// give is yours to dispose.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The text over the well.
  final String? labelText;

  /// What the well says while it is empty: a format, never the label.
  final String? hintText;

  /// Help under the well.
  final String? helperText;

  /// What is wrong, under the well beside a red lamp.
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

  /// A glyph at the well's start (a search's lens).
  final Widget? leading;

  /// What stands at the well's end (a unit, a clear key).
  final Widget? trailing;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard's action key submits the text.
  final ValueChanged<String>? onSubmitted;

  /// Called when editing completes.
  final VoidCallback? onEditingComplete;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// Whether the keyboard starts words or sentences in capitals.
  final TextCapitalization textCapitalization;

  /// Whether the text is hidden (a password).
  final bool obscureText;

  /// What the platform may fill in.
  final Iterable<String>? autofillHints;

  /// Formatters run on every change.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether the field takes words.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The most lines; 1 centres one line in the well.
  final int? maxLines;

  /// The fewest lines the well shows.
  final int? minLines;

  /// The well's style, over [ApplianceThemeData.textFieldStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final ApplianceStyle? style;

  @override
  State<ApplianceTextField> createState() => _ApplianceTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('obscureText', value: obscureText, ifTrue: 'obscured'))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1));
  }
}

class _ApplianceTextFieldState extends State<ApplianceTextField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;
  bool _hovered = false;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'ApplianceTextField'));

  @override
  void initState() {
    super.initState();
    _focus.addListener(_changed);
  }

  @override
  void didUpdateWidget(ApplianceTextField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)?.removeListener(_changed);
      _focus.addListener(_changed);
    }
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_changed);
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final focused = _focus.hasFocus;
    final states = <WidgetState>{
      if (!widget.enabled) WidgetState.disabled,
      if (focused) WidgetState.focused,
      if (_hovered) WidgetState.hovered,
      if ((widget.errorText != null || widget.error != null)) WidgetState.error,
    };
    final layered = RawStyleOf([widget.style, theme.textFieldStyle], states);
    final words = layered
        .text(theme.textTheme.body)
        .copyWith(
          color:
              layered.foregroundColor ??
              (widget.enabled ? c.text : c.textDisabled),
        );
    final oneLine = widget.maxLines == 1;
    final face = layered.on(
      ApplianceSurfaceDecoration.well(c, radius: theme.radiusWell).copyWith(
        lift: widget.enabled ? -1 : -0.5,
        foreground: words.color,
        edge: (widget.errorText != null || widget.error != null)
            ? c.danger
            : null,
        focus:
            ((widget.errorText != null || widget.error != null)
                    ? c.danger
                    : c.signal)
                .withValues(alpha: applianceControlLight(states)),
      ),
      colors: theme.colors,
    );
    final height = layered.minimumSize?.height ?? theme.controlHeight;
    final Widget editable = RawTextEntryBox(
      minHeight: height,
      controller: _controller,
      maxLines: widget.maxLines,
      hint: applianceHint(
        widget.hint,
        widget.hintText,
        words.copyWith(color: c.textMuted),
      ),
      child: RawTextField(
        controller: _controller,
        focusNode: _focus,
        style: applianceFieldBaseStyle(theme).merge(words),
        cursorColor: c.signal,
        cursorWidth: 2,
        obscureText: widget.obscureText,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        textCapitalization: widget.textCapitalization,
        autofillHints: widget.autofillHints,
        inputFormatters: widget.inputFormatters,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        onEditingComplete: widget.onEditingComplete,
        enabled: widget.enabled,
        readOnly: widget.readOnly,
        autofocus: widget.autofocus,
        maxLines: widget.maxLines,
        minLines: widget.minLines,
        selectionColor: c.signal.withValues(alpha: 0.3),
        keyboardAppearance: c.brightness,
        contextMenuBuilder: ApplianceTextSelectionMenu.editable,
        selectionControls: ApplianceTextSelectionControls.forPlatform(
          defaultTargetPlatform,
        ),
        magnifierConfiguration: ApplianceTextMagnifier.configuration,
      ),
    );
    // The field's node is the entry's (its decorator's, beside a key in
    // the well): no node of its own between them.
    final named = Semantics(
      label:
          widget.semanticLabel ??
          widget.labelText ??
          applianceTextOf(widget.label),
      hint: widget.hintText ?? applianceTextOf(widget.hint),
      child: editable,
    );
    // A style's sizes hold the well, as a button's hold its face.
    final Widget well = layered.constrain(
      MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        cursor: widget.enabled
            ? SystemMouseCursors.text
            : SystemMouseCursors.basic,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: widget.enabled ? _focus.requestFocus : null,
          child: AnimatedApplianceSurface(
            decoration: face,
            child: Row(
              crossAxisAlignment: oneLine
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              children: [
                if (widget.leading != null)
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: ApplianceSpacing.medium,
                      top: oneLine ? 0 : ApplianceSpacing.medium,
                    ),
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: layered.iconSize ?? 20,
                        color: widget.enabled ? c.textMuted : c.textDisabled,
                      ),
                      child: widget.leading!,
                    ),
                  ),
                Expanded(
                  child: Padding(
                    // A style's padding is the room round the entry's words.
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(
                          horizontal: ApplianceSpacing.medium,
                        ),
                    child: oneLine
                        ? RawCapCenter(
                            capHeightFactor: theme.capHeightFactor,
                            child: named,
                          )
                        : named,
                  ),
                ),
                if (widget.trailing != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: ApplianceSpacing.medium,
                    ),
                    child: DefaultTextStyle(
                      style: theme.textTheme.secondary,
                      child: IconTheme.merge(
                        data: IconThemeData(
                          size: layered.iconSize ?? 20,
                          color: c.textMuted,
                        ),
                        child: widget.trailing!,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    return applianceFieldFrame(
      labelText: widget.labelText,
      semanticLabel: widget.semanticLabel,
      helperText: widget.helperText,
      errorText: widget.errorText,
      label: widget.label,
      helper: widget.helper,
      error: widget.error,
      enabled: widget.enabled,
      control: well,
    );
  }
}
