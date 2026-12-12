/// The box Carbon's fields draw, shared by every part that takes words or
/// shows a choice in a field: a select, a combobox, a date, a number.
library;

import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../layer.dart';
import '../theme.dart';
import 'styled.dart';
import 'words.dart';
import 'field_text.dart';
import '../text_selection.dart';

/// Carbon's field box (`.cds--text-input`, `.cds--select-input`): the
/// layer's `field` with a 1 px `border-strong` along its foot, `field-hover`
/// under a pointer. Focus draws Carbon's 2 px `focus` border round it,
/// whatever moved the focus (Carbon shows it on a field the caret enters);
/// a wrong value draws it in `support-error`. Read-only, it is clear with a
/// `border-subtle` foot.
class CarbonFieldBox extends StatelessWidget {
  /// A field's plane under [child].
  const CarbonFieldBox({
    super.key,
    required this.child,
    this.enabled = true,
    this.focused = false,
    this.focusShown = false,
    this.hovered = false,
    this.isError = false,
    this.readOnly = false,
    this.minHeight,
    this.corners,
    this.padding = const EdgeInsetsDirectional.symmetric(horizontal: 16),
    this.style,
  });

  /// What stands inside.
  final Widget child;

  /// Whether it takes input.
  final bool enabled;

  /// Whether it holds the focus: the rule in the accent, 2 px.
  final bool focused;

  /// Whether the focus came from a key: the same rule (a field shows where
  /// the text goes whatever moved the focus).
  final bool focusShown;

  /// Whether a pointer rests on it: a light overlay.
  final bool hovered;

  /// Whether its value is wrong: Carbon's 2 px `support-error` border.
  final bool isError;

  /// Whether it shows a value it does not take: clear, a `border-subtle`
  /// foot.
  final bool readOnly;

  /// Its least height; the theme's field height when null.
  final double? minHeight;

  /// An app's corners for it, over its own.
  final RawCorners? corners;

  /// The space inside it; [RawStyle.padding] wins over it.
  final EdgeInsetsGeometry padding;

  /// The part's style, resolved for this box's state: its plane, rule
  /// ([RawStyle.side]), outline, shadows, overlay ([RawStyle.overlayColor]), space,
  /// size and the layers under and over it.
  final RawStyleOf? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final layered = style ?? const RawStyleOf([], {});
    final states = <WidgetState>{
      ...layered.states,
      if (!enabled) WidgetState.disabled,
      if (focused) WidgetState.focused,
      if (hovered) WidgetState.hovered,
      if (isError) WidgetState.error,
    };
    final height = minHeight ?? carbonGrownHeight(context, theme.fieldHeight);
    return ConstrainedBox(
      constraints: carbonConstraints(layered, minHeight: height),
      child: carbonLayers(
        layered,
        states,
        carbonFieldFocus(
          context,
          states,
          CarbonFrame(
            spring: carbonSpring(layered),
            decoration: carbonFieldDecoration(
              context,
              layered,
              states,
              height: height,
              corners: corners,
              readOnly: readOnly,
            ),
            child: Padding(
              padding: carbonPadding(layered, context, padding),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Carbon's focus round a field: the 2 px `focus` border while it holds
/// the focus, the 2 px `support-error` one while its value is wrong.
Widget carbonFieldFocus(
  BuildContext context,
  Set<WidgetState> states,
  Widget child,
) {
  final c = CarbonTheme.of(context).colors;
  final enabled = !states.contains(WidgetState.disabled);
  final focused = enabled && states.contains(WidgetState.focused);
  final wrong = enabled && states.contains(WidgetState.error);
  return CarbonFocusBorder(
    shown: focused || wrong,
    color: focused ? c.focus : c.supportError,
    child: child,
  );
}

/// A field's text colour for [states] (disabled, hovered): the `field` of the layer
/// at [context] (`field-hover` under a pointer), a 1 px `border-strong`
/// along its foot; clear with a `border-subtle` foot when [readOnly];
/// through [style]'s overrides. Its focus and error borders are
/// [carbonFieldFocus]'s.
CarbonDecoration carbonFieldDecoration(
  BuildContext context,
  RawStyleOf style,
  Set<WidgetState> states, {
  required double height,
  RawCorners? corners,
  bool readOnly = false,
}) {
  final theme = CarbonTheme.of(context);
  final c = theme.colors;
  // The layer the field stands on (0: the background).
  final level = CarbonLayer.levelOf(context);
  final enabled = !states.contains(WidgetState.disabled);
  final hovered = states.contains(WidgetState.hovered);
  // Carbon's invalid field: a 2 px `support-error` outline inside the box
  // (`.cds--text-input--invalid`, `focus-outline('invalid')`).
  final wrong = enabled && states.contains(WidgetState.error);
  final rule = CarbonLine(
    side: CarbonSide.bottom,
    color: readOnly ? c.borderSubtleAt(level + 1) : c.borderStrongAt(level + 1),
  );
  return carbonStyledDecoration(
    theme,
    style,
    CarbonDecoration(
      fill: readOnly
          ? null
          : enabled && hovered
          ? c.fieldHoverAt(level)
          : c.fieldAt(level),
      edge: wrong ? c.supportError : null,
      stroke: wrong ? 2 : 1,
      rules: [rule],
      overlayColor: style.overlayColor?.resolve(states),
      radii: theme.radiiFor(
        const RawCorners.all(RawCorner.small),
        Size(64, height),
        override: corners,
      ),
    ),
    corners: corners ?? const RawCorners.all(RawCorner.small),
    size: Size(64, height),
  );
}

/// A field that opens a choice when pressed (a select, a date): its text
/// or a lighter [hint], a glyph at its end, in a [CarbonFieldBox]. A
/// screen reader hears a button named [semanticLabel] with [text] as its
/// value ([spoken] when given).
class CarbonPickerBox extends StatelessWidget {
  /// A pressable field.
  const CarbonPickerBox({
    super.key,
    required this.onPressed,
    required this.icon,
    this.text,
    this.spoken,
    this.hint,
    this.hintWidget,
    this.isError = false,
    this.open = false,
    this.hintIsLabel = false,
    this.semanticLabel,
    this.focusNode,
    this.corners,
    this.styles = const [],
  });

  /// Whether [hint] reads as the field's words (`text-primary`), as
  /// Carbon's dropdown shows its `label`, rather than a placeholder.
  final bool hintIsLabel;

  /// What a press does; null turns it off.
  final VoidCallback? onPressed;

  /// The glyph at its end.
  final Widget icon;

  /// What it shows; null shows [hint].
  final String? text;

  /// What a screen reader hears for [text].
  final String? spoken;

  /// Words shown while it holds nothing.
  final String? hint;

  /// Shown while it holds nothing, in place of [hint].
  final Widget? hintWidget;

  /// Whether its value is wrong.
  final bool isError;

  /// Whether its choice is open: the line in the text colour.
  final bool open;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Its focus node.
  final FocusNode? focusNode;

  /// An app's corners for it.
  final RawCorners? corners;

  /// The part's style layers, first over last: the plane's fill, rule,
  /// outline, shadows, overlay, space and size, the text
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]), the glyph at its end
  /// ([RawStyle.iconColor], [RawStyle.iconSize]), its cursor and its
  /// target ([RawStyle.tapTargetSize], which raises the minimum touch target only).
  final List<RawStyle?> styles;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      semanticLabel: semanticLabel,
      semanticValue: spoken ?? text ?? hint ?? carbonTextOf(hintWidget),
      excludeSemantics: true,
      expanded: open,
      mouseCursor: carbonCursor(styles),
      builder: (context, states, _) {
        final enabled = !states.contains(WidgetState.disabled);
        final focused = states.contains(WidgetState.focused);
        final held =
            enabled &&
            states.contains(
              WidgetState.pressed,
            ); // Off, it shows no error (Carbon's).
        final wrong = isError && enabled;
        final layered = RawStyleOf(styles, {
          ...states,
          if (open) WidgetState.selected,
          if (wrong) WidgetState.error,
        });
        final given = layered.tapTargetSize;
        final words = theme.textTheme.bodyCompact01.merge(layered.textStyle);
        return RawTapTargetPadding(
          minSize: given == null
              ? null
              : Size(
                  math.max(
                    given.width,
                    RawTapTargets.of(context).sizeOn().width,
                  ),
                  math.max(
                    given.height,
                    RawTapTargets.of(context).sizeOn().height,
                  ),
                ),
          child: CarbonFieldBox(
            style: layered,
            enabled: enabled,
            // Held, the focus outline: Carbon's field draws it `:active`
            // (`.cds--text-input:active`), and a finger draws no hover.
            focused: focused || held,
            focusShown: focused || held,
            hovered: states.contains(WidgetState.hovered),
            isError: wrong,
            corners: corners,
            // Carbon's select: 16 at the start, the chevron 16 from the end.
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: CarbonSpacing.spacing05,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: text == null && hintWidget != null
                        ? carbonText(
                            hintWidget!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: words.copyWith(
                              color: !enabled
                                  ? c.textDisabled
                                  : hintIsLabel
                                  ? c.textPrimary
                                  : c.textPlaceholder,
                            ),
                          )
                        : Text(
                            text ?? hint ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: words.copyWith(
                              color: !enabled
                                  ? c.textDisabled
                                  : text == null && !hintIsLabel
                                  ? c.textPlaceholder
                                  : layered.foregroundColor ?? c.textPrimary,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: CarbonSpacing.spacing03),
                if (wrong) ...[
                  CarbonIcon(
                    CarbonIcons.warningFilled,
                    size: 16,
                    color: c.supportError,
                  ),
                  const SizedBox(width: CarbonSpacing.spacing03),
                ],
                IconTheme.merge(
                  data: IconThemeData(
                    size: layered.iconSize ?? 16,
                    color:
                        layered.iconColor ??
                        (enabled ? c.iconPrimary : c.iconDisabled),
                  ),
                  child: icon,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Words typed on Carbon's plane, with no plane of their own: what a part
/// that draws its own (a combobox, a number, tags) puts inside it.
class CarbonEditable extends StatelessWidget {
  /// An editable line.
  const CarbonEditable({
    super.key,
    required this.controller,
    required this.focusNode,
    this.hintText,
    this.hint,
    this.enabled = true,
    this.keyboardType,
    this.inputFormatters,
    this.textAlign = TextAlign.start,
    this.onEditingComplete,
    this.onSubmitted,
    this.onChanged,
    this.obscureText = false,
    this.autofocus = false,
    this.textInputAction,
    this.minHeight = 24,
    this.textStyle,
    this.color,
  });

  /// The text.
  final TextEditingController controller;

  /// Its focus node.
  final FocusNode focusNode;

  /// Words shown while it is empty.
  final String? hintText;

  /// Shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// Whether it takes input.
  final bool enabled;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// Rules for what may be entered.
  final List<TextInputFormatter>? inputFormatters;

  /// How the text aligns.
  final TextAlign textAlign;

  /// Called when the reader finishes.
  final VoidCallback? onEditingComplete;

  /// Called when the reader submits.
  final ValueChanged<String>? onSubmitted;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Whether the text is hidden.
  final bool obscureText;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// Its least height.
  final double minHeight;

  /// A style merged over the body hand the text takes.
  final TextStyle? textStyle;

  /// The text colour while it takes input; the text colour when null.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final words = theme.textTheme.bodyCompact01
        .merge(textStyle)
        .copyWith(color: enabled ? color ?? c.textPrimary : c.textDisabled);
    final placeholder = words.copyWith(
      color: enabled ? c.textPlaceholder : c.textDisabled,
    );
    return RawTextEntryBox(
      minHeight: minHeight,
      controller: controller,
      hint: hint != null
          ? carbonText(
              hint!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: textAlign,
              style: placeholder,
            )
          : hintText == null
          ? null
          : Text(
              hintText!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: textAlign,
              style: placeholder,
            ),
      child: RawTextField(
        controller: controller,
        focusNode: focusNode,
        style: carbonFieldBaseStyle(theme).merge(words),
        textAlign: textAlign,
        cursorColor: c.textPrimary,
        cursorWidth: 1,
        enabled: enabled,
        mouseCursor: enabled ? null : SystemMouseCursors.forbidden,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        onEditingComplete: onEditingComplete,
        onSubmitted: onSubmitted,
        onChanged: onChanged,
        obscureText: obscureText,
        autofocus: autofocus,
        textInputAction: textInputAction,
        selectionColor: c.interactive.withValues(alpha: 0.26),
        keyboardAppearance: c.brightness,
        contextMenuBuilder: CarbonTextSelectionMenu.editable,
        selectionControls: CarbonTextSelectionControls.forPlatform(
          defaultTargetPlatform,
        ),
        magnifierConfiguration: CarbonTextMagnifier.configuration,
      ),
    );
  }
}

/// A control that shows its focus itself (a text field, a select, a date):
/// marks it inside a [CarbonField].
class CarbonOwnFocus extends StatelessWidget {
  /// Marks [child].
  const CarbonOwnFocus({super.key, required this.child});

  /// The control.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Tracks whether [node]'s focus came from a key, for a part that draws
/// its own box round an editable line.
class CarbonFocusShown extends StatefulWidget {
  /// Watches [node].
  const CarbonFocusShown({
    super.key,
    required this.node,
    required this.builder,
  });

  /// The node watched.
  final FocusNode node;

  /// Builds with whether the node has focus and whether a key brought it.
  final Widget Function(BuildContext context, bool focused, bool shown) builder;

  @override
  State<CarbonFocusShown> createState() => _CarbonFocusShownState();
}

class _CarbonFocusShownState extends State<CarbonFocusShown> {
  bool _shown = false;
  // Made with the part, not at its first focus: it hears which input came
  // last from then on, the key that brings the focus too.
  late final RawFocusShown _watch;

  @override
  void initState() {
    super.initState();
    _watch = RawFocusShown((shown) {
      if (mounted && shown != _shown) setState(() => _shown = shown);
    });
    widget.node.addListener(_changed);
  }

  @override
  void didUpdateWidget(CarbonFocusShown old) {
    super.didUpdateWidget(old);
    if (old.node != widget.node) {
      old.node.removeListener(_changed);
      widget.node.addListener(_changed);
    }
  }

  void _changed() {
    _watch.onFocusChange(widget.node.hasFocus);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.node.removeListener(_changed);
    _watch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, widget.node.hasFocus, _shown);
}
