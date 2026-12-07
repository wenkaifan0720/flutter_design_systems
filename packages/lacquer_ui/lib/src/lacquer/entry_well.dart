// The well a Lacquer text entry stands in, without its label: the text
// field's, and the search, password, add-on, combobox and tag fields'.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:flutter/foundation.dart';

import 'editing.dart';
import 'corners.dart';
import 'fonts.dart';
import 'text_field.dart';
import 'text_field_frame.dart';
import 'plate.dart';
import 'theme.dart';
import 'spring_value.dart';

/// The editable text of an entry, with its hint, named to a screen reader
/// by [semanticLabel].
class LacquerEntryText extends StatelessWidget {
  /// The text [controller] holds, in [style].
  const LacquerEntryText({
    super.key,
    required this.controller,
    required this.focusNode,
    TextStyle? style,
    @Deprecated('Use style. This was deprecated in lacquer_ui 4.1.0.')
    TextStyle? words,
    this.minHeight = 0,
    this.hintText,
    this.hint,
    this.semanticLabel,
    this.expanded,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.maxLines = 1,
    this.minLines,
    this.textAlign = TextAlign.start,
  }) : assert(style != null || words != null, 'style is required'),
       style = (style ?? words) as TextStyle;

  /// The text.
  final TextEditingController controller;

  /// The entry's focus.
  final FocusNode focusNode;

  /// How the text prints.
  final TextStyle style;

  /// How the words print.
  @Deprecated('Use style. This was deprecated in lacquer_ui 4.1.0.')
  TextStyle get words => style;

  /// The least height of the text's box.
  final double minHeight;

  /// Text shown while it is empty.
  final String? hintText;

  /// Shown while it is empty, any widget, in place of [hintText].
  final Widget? hint;

  /// Its name to a screen reader.
  final String? semanticLabel;

  /// Whether a list it opens shows; null when it opens none.
  final bool? expanded;

  /// Whether it takes input.
  final bool enabled;

  /// Whether its text can be read and copied but not changed.
  final bool readOnly;

  /// Whether its text is hidden.
  final bool obscureText;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  /// The keyboard it asks for.
  final TextInputType? keyboardType;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// How the keyboard capitalises.
  final TextCapitalization textCapitalization;

  /// What autofill may put in it.
  final Iterable<String>? autofillHints;

  /// What its input passes through.
  final List<TextInputFormatter>? inputFormatters;

  /// Called as its text changes.
  final ValueChanged<String>? onChanged;

  /// Called on the keyboard's action key.
  final ValueChanged<String>? onSubmitted;

  /// Called when editing ends.
  final VoidCallback? onEditingComplete;

  /// Its most lines; null grows without end.
  final int? maxLines;

  /// Its fewest lines.
  final int? minLines;

  /// How its text aligns.
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final c = LacquerTheme.of(context).colors;
    final oneLine = maxLines == 1;
    final frame = LacquerTextFieldFrame.of(context, focusNode);
    return RawTextField(
      controller: controller,
      focusNode: focusNode,
      // What Material's field laid under the look's words, the words winning.
      style: _materialBody.merge(style),
      textAlign: textAlign,
      cursorColor: c.metal,
      cursorWidth: 1.5,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      autofillHints: autofillHints,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      onEditingComplete: onEditingComplete,
      enabled: enabled,
      readOnly: readOnly,
      autofocus: autofocus,
      maxLines: maxLines,
      minLines: minLines,
      keyboardAppearance: c.brightness,
      contextMenuBuilder: LacquerTextContextMenu.editable,
      selectionControls: LacquerTextSelectionControls.of(defaultTargetPlatform),
      magnifierConfiguration: LacquerTextMagnifier.configuration,
      builder: (context, field) {
        final Widget editable = RawTextEntryBox(
          minHeight: minHeight,
          controller: controller,
          maxLines: maxLines,
          hint: hint == null && hintText == null
              ? null
              : lacquerText(
                  hint ?? Text(hintText!),
                  maxLines: oneLine ? 1 : maxLines,
                  overflow: maxLines == null ? null : TextOverflow.ellipsis,
                  textAlign: textAlign,
                  style: style.copyWith(
                    color: enabled ? c.textMuted : c.textDisabled,
                  ),
                ),
          child: field.editableText,
        );
        final named = Semantics(
          label: semanticLabel,
          hint: hintText ?? lacquerTextOf(hint),
          expanded: expanded,
          child: editable,
        );
        // A field round this entry (a text field's label, well and help) is
        // drawn here, so all of it is the text field's.
        return frame?.call(named) ?? named;
      },
    );
  }
}

/// The sunk well of an entry, round its text and its [leading] and
/// [trailing] parts: it lights under a hover and lays the brass band of
/// focus while [focusNode] has it.
class LacquerEntryWell extends StatefulWidget {
  /// A well for the text [controller] holds.
  const LacquerEntryWell({
    super.key,
    required this.controller,
    required this.focusNode,
    this.style,
    this.themeStyle,
    this.error = false,
    this.hintText,
    this.hint,
    this.semanticLabel,
    this.expanded,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.maxLines = 1,
    this.minLines,
    this.leading,
    this.trailing,
    this.textAlign = TextAlign.start,
  });

  /// The text.
  final TextEditingController controller;

  /// The entry's focus.
  final FocusNode focusNode;

  /// Overrides, over [themeStyle]: `fill` the well, `side` its border, its `shape`
  /// (as given), else `borderRadius`, else `corners` its outline, `minimumSize`
  /// its least height, `foreground` the text entered and `textStyle` over
  /// their typeface.
  ///
  /// Also `padding` the space inside it; `iconSize` its glyphs; and `fixedSize`
  /// or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
  final LacquerStyle? style;

  /// The theme's style under [style]; null: the text field's.
  final LacquerStyle? themeStyle;

  /// Whether what it holds is wrong: the seal stands at its end.
  final bool error;

  /// Text shown while it is empty.
  final String? hintText;

  /// Shown while it is empty, any widget, in place of [hintText].
  final Widget? hint;

  /// Its name to a screen reader.
  final String? semanticLabel;

  /// Whether a list it opens shows; null when it opens none.
  final bool? expanded;

  /// Whether it takes input.
  final bool enabled;

  /// Whether its text can be read and copied but not changed.
  final bool readOnly;

  /// Whether its text is hidden.
  final bool obscureText;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  /// The keyboard it asks for.
  final TextInputType? keyboardType;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// How the keyboard capitalises.
  final TextCapitalization textCapitalization;

  /// What autofill may put in it.
  final Iterable<String>? autofillHints;

  /// What its input passes through.
  final List<TextInputFormatter>? inputFormatters;

  /// Called as its text changes.
  final ValueChanged<String>? onChanged;

  /// Called on the keyboard's action key.
  final ValueChanged<String>? onSubmitted;

  /// Called when editing ends.
  final VoidCallback? onEditingComplete;

  /// Its most lines; null grows without end.
  final int? maxLines;

  /// Its fewest lines.
  final int? minLines;

  /// A glyph at its start.
  final Widget? leading;

  /// A glyph or a button at its end.
  final Widget? trailing;

  /// How its text aligns.
  final TextAlign textAlign;

  @override
  State<LacquerEntryWell> createState() => _LacquerEntryWellState();
}

class _LacquerEntryWellState extends State<LacquerEntryWell> {
  bool _hover = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_changed);
  }

  @override
  void didUpdateWidget(LacquerEntryWell old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      old.focusNode.removeListener(_changed);
      widget.focusNode.addListener(_changed);
    }
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    widget.focusNode.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final enabled = widget.enabled;
    final focused = widget.focusNode.hasFocus;
    final states = <WidgetState>{
      if (!enabled) WidgetState.disabled,
      if (focused) WidgetState.focused,
      if (widget.error) WidgetState.error,
    };
    final layered = RawStyleOf([
      widget.style,
      widget.themeStyle ?? theme.textFieldStyle,
    ], states);
    final words = theme.textTheme.body
        .merge(layered.textStyle)
        .copyWith(
          color: layered.foregroundColor ?? (enabled ? c.text : c.textDisabled),
        );
    final oneLine = widget.maxLines == 1;
    // The well's height: 48, or the style's size.
    final height = lacquerConstraints(layered, minHeight: 48).minHeight;
    final named = LacquerEntryText(
      controller: widget.controller,
      focusNode: widget.focusNode,
      style: words,
      minHeight: height,
      hintText: widget.hintText,
      hint: widget.hint,
      semanticLabel: widget.semanticLabel,
      expanded: widget.expanded,
      enabled: enabled,
      readOnly: widget.readOnly,
      obscureText: widget.obscureText,
      autofocus: widget.autofocus,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      autofillHints: widget.autofillHints,
      inputFormatters: widget.inputFormatters,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      textAlign: widget.textAlign,
    );
    final pad = 14 + theme.density.paddingDelta / 2;
    // The well is drawn in the entry's text field (its builder), round what a
    // field round it draws: a tap or a long press anywhere in it reaches the
    // text field, as on Flutter's text field's decoration.
    final outer = LacquerTextFieldFrame.of(context, widget.focusNode);
    Widget frame(Widget named) {
      final Widget well = MouseRegion(
        cursor: enabled ? SystemMouseCursors.text : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: LacquerSpringValue(
          value: focused && enabled ? 1 : 0,
          spring: LacquerMotion.of(context).focusSpring,
          spatial: false,
          builder: (context, focus, _) => LacquerSpringValue(
            value: _hover && enabled && !focused ? 1 : 0,
            spring: LacquerMotion.of(context).hoverSpring,
            spatial: false,
            builder: (context, hover, _) => lacquerTarget(
              layered,
              lacquerSized(
                layered,
                LacquerWell(
                  focus: focus,
                  hover: hover,
                  error: widget.error,
                  enabled: enabled,
                  fill: layered.backgroundColor,
                  corners: layered.corners,
                  shape: layered.shape,
                  borderRadius: layered.borderRadius,
                  side: lacquerStateSide(layered, theme),
                  minHeight: height,
                  child: Row(
                    crossAxisAlignment: oneLine
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.start,
                    children: [
                      if (widget.leading != null)
                        Padding(
                          padding: EdgeInsetsDirectional.only(
                            start: pad,
                            top: oneLine ? 0 : pad,
                          ),
                          child: IconTheme.merge(
                            data: IconThemeData(
                              size: layered.iconSize ?? 18,
                              color: enabled ? c.textMuted : c.textDisabled,
                            ),
                            child: widget.leading!,
                          ),
                        ),
                      Expanded(
                        child: Padding(
                          padding:
                              layered.padding(Directionality.of(context)) ??
                              EdgeInsets.symmetric(horizontal: pad),
                          child: oneLine
                              ? RawCapCenter(
                                  capHeightFactor: lacquerCapHeightFactor,
                                  child: named,
                                )
                              : named,
                        ),
                      ),
                      if (widget.trailing != null)
                        Padding(
                          padding: EdgeInsetsDirectional.only(end: pad - 4),
                          child: IconTheme.merge(
                            data: IconThemeData(
                              size: layered.iconSize ?? 18,
                              color: c.textMuted,
                            ),
                            child: widget.trailing!,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      return outer?.call(well) ?? well;
    }

    return LacquerTextFieldFrame(
      focusNode: widget.focusNode,
      frame: frame,
      child: named,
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
