/// Studio's text entry: [StudioTextField], a recessed glass window set into
/// the metal, with its label printed above it ([StudioFieldLabel]) and its
/// help or error under it ([StudioFieldMessage]).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';
import 'package:flutter/widgets.dart';

import 'editing.dart';
import 'lettering.dart';
import 'parts/field_frame.dart';
import 'surface.dart';
import 'theme.dart';
import 'parts/message_reveal.dart';

/// A field's label, printed on the metal above it: sentence case, in the
/// legend's colour.
///
/// ```dart
/// const StudioFieldLabel(Text('Episode title'))
/// ```
class StudioFieldLabel extends StatelessWidget {
  /// The label [text].
  const StudioFieldLabel(this.text, {super.key, this.enabled = true});

  /// The text: a [Text] or any widget.
  final Widget text;

  /// Whether the field it names is on; off, its print dims.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: StudioSpacing.small),
      child: StudioSlotText(
        text,
        style: theme.textTheme.label.copyWith(
          fontSize: 14,
          height: 20 / 14,
          color: enabled ? theme.colors.legend : theme.colors.disabled,
        ),
      ),
    );
  }
}

/// What a field says under it: its [helper], or its [error] beside a lit
/// danger lamp. Nothing when it has neither.
///
/// ```dart
/// const StudioFieldMessage(error: Text('Give the episode a title.'))
/// ```
class StudioFieldMessage extends StatelessWidget {
  /// The message under a field.
  const StudioFieldMessage({super.key, this.helper, this.error});

  /// A note on what to enter: a [Text] or any widget.
  final Widget? helper;

  /// What is wrong; it takes the helper's place. An empty [Text] lights the lamp alone.
  final Widget? error;

  // The line grows open and fades in (and out) as the field's words come
  // and go, so the fields under it move with it and never jump.
  @override
  Widget build(BuildContext context) => StudioMessageReveal(
    id: error == null ? null : (studioPlainText(error) ?? error),
    child: _line(context),
  );

  Widget _line(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final words = error ?? helper;
    if (words == null) return const SizedBox.shrink();
    final style = theme.textTheme.caption.copyWith(
      color: error != null ? c.dangerLegend : c.legendMuted,
    );
    return Padding(
      padding: const EdgeInsets.only(top: StudioSpacing.small),
      child: Semantics(
        container: error != null,
        liveRegion: error != null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (error != null) ...[
              Padding(
                // The lamp on the first line's capitals.
                padding: EdgeInsets.only(
                  top: (style.fontSize! * style.height! - 6) / 2,
                ),
                child: StudioLamp(on: true, color: c.danger, size: 6),
              ),
              const SizedBox(width: StudioSpacing.small),
            ],
            Expanded(child: StudioSlotText(words, style: style)),
          ],
        ),
      ),
    );
  }
}

/// A text field: a recessed window of glass in the metal, its text on the
/// glass. Focused, the window's edge lights and the caret glows; with an
/// [errorText], the edge lights red and the error stands under it beside a lamp.
///
/// It takes Flutter's `TextField` parameters: [controller] (yours to dispose; it
/// makes and disposes its own when none is given), [onChanged],
/// [onSubmitted], [obscureText], [keyboardType]. [labelText] stands above it,
/// [hintText] in it while it is empty (a format, never the label), [helperText] or
/// [errorText] under it. [enabled] false dims it.
///
/// Reads [style]'s `fill`, `foreground`, `edge` (the lit edge), `minimumSize`
/// and `textStyle`, then [StudioComponentThemes.textField].
///
/// ```dart
/// StudioTextField(labelText: 'Episode title', hintText: 'Season 2, episode 4', onChanged: (v) => title = v)
/// ```
class StudioTextField extends StatefulWidget {
  /// A field.
  const StudioTextField({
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
    this.prefixIcon,
    this.suffix,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.sentences,
    this.inputFormatters,
    this.autofillHints,
    this.maxLines = 1,
    this.minLines,
    this.semanticLabel,
    this.style,
  });

  /// The text; yours to dispose.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// What shows in it while it is empty: a format or an example.
  final String? hintText;

  /// A note under it.
  final String? helperText;

  /// What is wrong, under it in place of the helper.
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

  /// A glyph at its start (a search field's lens).
  final Widget? prefixIcon;

  /// Something at its end: a unit, a key that clears it.
  final Widget? suffix;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the text is submitted.
  final ValueChanged<String>? onSubmitted;

  /// Called when editing completes.
  final VoidCallback? onEditingComplete;

  /// Whether it takes text.
  final bool enabled;

  /// Whether its text can be read and selected but not changed.
  final bool readOnly;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Whether its text is hidden (a password).
  final bool obscureText;

  /// The keyboard it asks for.
  final TextInputType? keyboardType;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// How the keyboard capitalises.
  final TextCapitalization textCapitalization;

  /// What it lets through.
  final List<TextInputFormatter>? inputFormatters;

  /// What autofill may put in it.
  final Iterable<String>? autofillHints;

  /// Its most lines; null grows with its text.
  final int? maxLines;

  /// Its fewest lines.
  final int? minLines;

  /// What a screen reader calls it, when not its [labelText].
  final String? semanticLabel;

  /// Its style, over [StudioComponentThemes.textField].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final StudioStyle? style;

  @override
  State<StudioTextField> createState() => _StudioTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', labelText, defaultValue: null))
      ..add(StringProperty('hint', hintText, defaultValue: null))
      ..add(StringProperty('error', errorText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1));
  }
}

class _StudioTextFieldState extends State<StudioTextField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_changed);
  }

  @override
  void didUpdateWidget(StudioTextField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)?.removeListener(_changed);
      if (widget.focusNode != null) {
        _ownFocus?.dispose();
        _ownFocus = null;
      }
      _focus.addListener(_changed);
    }
    if (old.controller != widget.controller && widget.controller != null) {
      _ownController?.dispose();
      _ownController = null;
    }
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_changed);
    _ownFocus?.dispose();
    _ownController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final focused = _focus.hasFocus;
    // Its own error, or the field's round it (a form field's): the glass
    // shows it either way.
    final wrong =
        widget.errorText != null ||
        widget.error != null ||
        RawInputDecorator.isErrorOf(context);
    final states = <WidgetState>{
      if (!widget.enabled) WidgetState.disabled,
      if (focused) WidgetState.focused,
      if (wrong) WidgetState.error,
    };
    final layered = RawStyleOf([
      widget.style,
      theme.components.textField,
    ], states);
    final words = layered
        .text(theme.textTheme.body)
        .copyWith(
          color:
              layered.foregroundColor ??
              // Disabled, the words are in the disabled ink, as its label.
              (widget.enabled ? c.onDisplay : c.disabled),
        );
    final oneLine = widget.maxLines == 1;
    final rim = wrong
        ? c.danger
        : focused
        ? c.indicator.withValues(alpha: 0.9)
        : c.indicator.withValues(alpha: 0);
    final face = layered.on(
      c.displayDecoration.copyWith(
        radius: theme.radiusKey,
        edge: rim,
        // In error the rim is the danger light; the keyboard's lies inside it.
        focus: wrong && focused
            ? c.focusRing
            : c.focusRing.withValues(alpha: 0),
        foreground: words.color,
        // A disabled window is unlit glass, near the metal's tone.
        fill: widget.enabled ? null : Color.lerp(c.display, c.panelLow, 0.6),
        fillLow: widget.enabled
            ? null
            : Color.lerp(c.displayLow, c.panelLow, 0.6),
      ),
    );
    return RawTextField(
      controller: _controller,
      focusNode: _focus,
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
      keyboardAppearance: c.brightness,
      contextMenuBuilder: StudioTextContextMenu.editable,
      selectionControls: StudioTextSelectionControls.of(defaultTargetPlatform),
      magnifierConfiguration: StudioTextMagnifier.configuration,
      builder: (context, field) {
        final Widget entryBox = RawTextEntryBox(
          minHeight: layered.heightOf(theme.controlHeight),
          controller: _controller,
          maxLines: widget.maxLines,
          hint: switch (studioTextOr(widget.hint, widget.hintText)) {
            final hint? => StudioSlotText(
              hint,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: words.copyWith(
                color: widget.enabled ? c.onDisplayMuted : c.disabled,
              ),
            ),
            _ => null,
          },
          child: field.editableText,
        );
        // A field with words of its own is framed: the frame reads them on the
        // entry's node (a key at its end, a password's reveal, keeps a node of
        // its own in it). A bare window (a combobox's, a palette's search) is a
        // node of its own.
        final error = widget.errorText;
        final framed =
            widget.labelText != null ||
            widget.label != null ||
            widget.helperText != null ||
            widget.helper != null ||
            widget.error != null ||
            (error != null && error.isNotEmpty);
        final entry = Semantics(
          container: !framed,
          child: Semantics(
            label:
                widget.semanticLabel ??
                widget.labelText ??
                studioPlainText(widget.label),
            hint: widget.hintText ?? studioPlainText(widget.hint),
            child: entryBox,
          ),
        );
        // A style's sizes hold the window.
        final box = ConstrainedBox(
          constraints: layered.box(Size.zero),
          child: MouseRegion(
            cursor: widget.enabled
                ? SystemMouseCursors.text
                : SystemMouseCursors.basic,
            child: Stack(
              children: [
                Positioned.fill(
                  child: AnimatedStudioSurface(
                    decoration: face,
                    motion: StudioTheme.of(context).motion.lamp,
                    child: const SizedBox.expand(),
                  ),
                ),
                IconTheme.merge(
                  data: IconThemeData(
                    color: c.onDisplayMuted,
                    size: layered.iconSize ?? 20,
                  ),
                  child: Row(
                    crossAxisAlignment: oneLine
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.start,
                    children: [
                      if (widget.prefixIcon != null)
                        Padding(
                          padding: EdgeInsetsDirectional.only(
                            start: StudioSpacing.medium,
                            top: oneLine ? 0 : StudioSpacing.medium,
                          ),
                          child: widget.prefixIcon,
                        ),
                      Expanded(
                        child: Padding(
                          padding:
                              layered.padding(Directionality.of(context)) ??
                              const EdgeInsets.symmetric(
                                horizontal: StudioSpacing.medium + 2,
                              ),
                          child: oneLine
                              ? RawCapCenter(
                                  capHeightFactor: theme.capHeightFactor,
                                  child: entry,
                                )
                              : entry,
                        ),
                      ),
                      if (widget.suffix != null)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            end: StudioSpacing.medium,
                          ),
                          child: DefaultTextStyle(
                            style: theme.textTheme.secondary,
                            child: widget.suffix!,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
        if (framed) {
          return StudioFieldFrame(
            labelText: widget.labelText,
            helperText: widget.helperText,
            errorText: error,
            label: widget.label,
            helper: widget.helper,
            error: widget.error,
            enabled: widget.enabled,
            focusNode: _focus,
            child: box,
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            box,
            StudioFieldMessage(error: studioTextOr(widget.error, error)),
          ],
        );
      },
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
