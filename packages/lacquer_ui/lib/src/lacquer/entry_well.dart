// The well a Lacquer text entry stands in, without its label: the text
// field's, and the search, password, add-on, combobox and tag fields'.
import 'dart:math' as math;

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

/// The text input of Art Deco's fields.
class LacquerEntryText extends StatelessWidget {
  /// An input with [controller] and [focusNode].
  const LacquerEntryText({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.style,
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
    this.suggestion,
    this.textAlign = TextAlign.start,
  });

  /// The text.
  final TextEditingController controller;

  /// The focus node.
  final FocusNode focusNode;

  /// The text style.
  final TextStyle style;

  /// The least height of the input.
  final double minHeight;

  /// Shown while it is empty.
  final String? hintText;

  /// A widget to show while it is empty, in place of [hintText].
  final Widget? hint;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether its list of options is open; null for a field without one.
  final bool? expanded;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether the text is hidden, as for a password.
  final bool obscureText;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The on-screen keyboard to show.
  final TextInputType? keyboardType;

  /// The button for done on an on-screen keyboard.
  final TextInputAction? textInputAction;

  /// Which letters the on-screen keyboard makes capitals.
  final TextCapitalization textCapitalization;

  /// What autofill can put in.
  final Iterable<String>? autofillHints;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter, or the button for done
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Called when the user presses Enter, or the button for done on an on-screen
  /// keyboard. The field then keeps the focus.
  final VoidCallback? onEditingComplete;

  /// The most lines before it scrolls; null has no limit.
  final int? maxLines;

  /// The least number of lines it is high.
  final int? minLines;

  /// How the text could go on: the whole text, with what is typed at its
  /// beginning. Null shows nothing.
  final String? suggestion;

  /// How the text is aligned.
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final c = LacquerTheme.of(context).colors;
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
      suggestion: suggestion,
      suggestionStyle: TextStyle(color: c.textMuted),
      suggestionButtonBuilder: (context, take) => _TakeKey(take: take),
      keyboardAppearance: c.brightness,
      contextMenuBuilder: LacquerTextContextMenu.editable,
      selectionControls: LacquerTextSelectionControls.of(defaultTargetPlatform),
      magnifierConfiguration: LacquerTextMagnifier.configuration,
      builder: (context, field) {
        final Widget editable = RawTextEntryBox(
          minHeight: minHeight,
          controller: controller,
          maxLines: maxLines,
          // Suggested words stand where the hint would.
          hint: field.suggested != null || hint == null && hintText == null
              ? null
              : lacquerText(
                  hint ?? Text(hintText!),
                  // The lines an empty field shows: more would run out of its box.
                  maxLines: minLines ?? maxLines ?? 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: textAlign,
                  style: style.copyWith(
                    color: enabled ? c.textMuted : c.textDisabled,
                  ),
                ),
          child: field.editableText,
        );
        final said = hintText ?? lacquerTextOf(hint);
        final named = Semantics(
          label: semanticLabel,
          // A search field is named by its hint, which is read once.
          hint: said == semanticLabel ? null : said,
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

/// A field with [leading], the text and [trailing].
class LacquerEntryWell extends StatefulWidget {
  /// A field for the text of [controller].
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
    this.suggestion,
    this.leading,
    this.trailing,
    this.textAlign = TextAlign.start,
  });

  /// The text.
  final TextEditingController controller;

  /// The focus node.
  final FocusNode focusNode;

  /// Its style, over [themeStyle].
  final LacquerStyle? style;

  /// The style from the theme; that of text fields when null.
  final LacquerStyle? themeStyle;

  /// Whether its value is wrong; it then has a red mark at its end.
  final bool error;

  /// Shown while it is empty.
  final String? hintText;

  /// A widget to show while it is empty, in place of [hintText].
  final Widget? hint;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether its list of options is open; null for a field without one.
  final bool? expanded;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether the text is hidden, as for a password.
  final bool obscureText;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The on-screen keyboard to show.
  final TextInputType? keyboardType;

  /// The button for done on an on-screen keyboard.
  final TextInputAction? textInputAction;

  /// Which letters the on-screen keyboard makes capitals.
  final TextCapitalization textCapitalization;

  /// What autofill can put in.
  final Iterable<String>? autofillHints;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter, or the button for done
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Called when the user presses Enter, or the button for done on an on-screen
  /// keyboard. The field then keeps the focus.
  final VoidCallback? onEditingComplete;

  /// The most lines before it scrolls; null has no limit.
  final int? maxLines;

  /// The least number of lines it is high.
  final int? minLines;

  /// How the text could go on: the whole text, with what is typed at its
  /// beginning. Null shows nothing.
  final String? suggestion;

  /// Something at the start, such as an icon.
  final Widget? leading;

  /// Something at the end, such as an icon or a button.
  final Widget? trailing;

  /// How the text is aligned.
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
    // The well's height: a control's, taller as its words grow, or the style's
    // size.
    final height = lacquerConstraints(
      layered,
      minHeight: lacquerGrownHeight(context, theme.metrics.controlHeight),
    ).minHeight;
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
      suggestion: widget.suggestion,
      textAlign: widget.textAlign,
    );
    final pad = 14 + theme.density.paddingDelta / 2;
    // The well is drawn in the entry's text field (its builder), round what a
    // field round it draws: a tap or a long press anywhere in it reaches the
    // text field, as on Flutter's text field's decoration.
    final outer = LacquerTextFieldFrame.of(context, widget.focusNode);
    // Over several lines what stands at the start is on the first line and what
    // stands at the end on the last: each has the middle of a field of one line.
    Widget beside(Widget child) => oneLine
        ? child
        : ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Center(widthFactor: 1, heightFactor: 1, child: child),
          );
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
                        : CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Row(
                          crossAxisAlignment: oneLine
                              ? CrossAxisAlignment.center
                              : CrossAxisAlignment.start,
                          children: [
                            if (widget.leading != null)
                              Padding(
                                padding: EdgeInsetsDirectional.only(start: pad),
                                child: IconTheme.merge(
                                  data: IconThemeData(
                                    size: layered.iconSize ?? 18,
                                    color: enabled
                                        ? c.textMuted
                                        : c.textDisabled,
                                  ),
                                  child: beside(widget.leading!),
                                ),
                              ),
                            Expanded(
                              child: Padding(
                                padding:
                                    layered.padding(
                                      Directionality.of(context),
                                    ) ??
                                    EdgeInsets.symmetric(horizontal: pad),
                                child: RawCapCenter(
                                  capHeightFactor: lacquerCapHeightFactor,
                                  child: named,
                                ),
                              ),
                            ),
                          ],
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
                            child: beside(widget.trailing!),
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

// What takes the suggested words, behind them: the Tab key's cap, or on a phone a
// small brass key with an arrow.
class _TakeKey extends StatelessWidget {
  const _TakeKey({required this.take});

  final VoidCallback take;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final touch = switch (RawPlatformScope.of(context)) {
      TargetPlatform.iOS || TargetPlatform.android => true,
      _ => false,
    };
    // No taller than a line of the text.
    final height = math.min(
      21.0,
      MediaQuery.textScalerOf(context).scale(15) * 1.3,
    );
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: take,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: LacquerSpacing.small,
          ),
          child: SizedBox(
            height: height,
            width: touch ? 36 : null,
            child: CustomPaint(
              painter: LacquerPlatePainter(
                LacquerPlate(
                  shape: lacquerShape(theme, RawCorner.extraSmall),
                  colors: c,
                  fill: touch ? null : c.raised,
                  brass: touch ? 1 : 0,
                  edge: touch ? c.metalDark : c.lineStrong,
                  stroke: theme.stroke,
                ),
                Directionality.of(context),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: touch ? 0 : 7),
                child: Center(
                  widthFactor: touch ? null : 1,
                  child: touch
                      ? lacquerGlyph(
                          context,
                          RawGlyph.forward,
                          size: 15,
                          color: c.onMetal,
                        )
                      : Text(
                          'Tab',
                          textScaler: TextScaler.noScaling,
                          style: theme.textTheme.secondary.copyWith(
                            fontSize: 11.5,
                            height: 1,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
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
