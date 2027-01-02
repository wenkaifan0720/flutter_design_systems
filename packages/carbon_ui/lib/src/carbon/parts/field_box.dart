/// The box that Carbon's fields share: a select, a combobox, a date, a number.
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

/// The box of a field, with its border, focus and error.
class CarbonFieldBox extends StatelessWidget {
  /// A box around [child].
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

  /// What is inside.
  final Widget child;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it has the focus.
  final bool focused;

  /// Whether the keyboard moved the focus here. The box looks the same either
  /// way.
  final bool focusShown;

  /// Whether the mouse is over it.
  final bool hovered;

  /// Whether its value is wrong.
  final bool isError;

  /// Whether its value can't be changed.
  final bool readOnly;

  /// Its lowest height; null uses the theme's field height.
  final double? minHeight;

  /// Its corners, in place of the theme's.
  final RawCorners? corners;

  /// The space inside; the style's `padding` replaces it.
  final EdgeInsetsGeometry padding;

  /// Its style, already resolved for its state.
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

/// [child] with a border for the focus, or for an error.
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

/// The background and border of a field in [states], with [style] over them.
/// The border for the focus and errors is from [carbonFieldFocus].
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

/// The arrow of something that opens a list; it points up while [open].
Widget carbonListArrow(
  BuildContext context, {
  required bool open,
  required Widget child,
}) => AnimatedRotation(
  turns: open ? 0.5 : 0,
  duration: rawReduceMotionOf(context)
      ? Duration.zero
      : const Duration(milliseconds: 110),
  child: child,
);

/// A field that opens something when pressed, such as a select or a date field.
/// It shows [text], or [hint] when there is none.
class CarbonPickerBox extends StatelessWidget {
  /// A field with an [icon] at its end.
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
    this.lines = 1,
    this.semanticLabel,
    this.focusNode,
    this.corners,
    this.styles = const [],
  });

  /// Whether [hint] has the colour of a value instead of a placeholder's.
  final bool hintIsLabel;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// The icon at its end.
  final Widget icon;

  /// What it shows; null shows [hint].
  final String? text;

  /// What a screen reader reads in place of [text].
  final String? spoken;

  /// The most lines [text] can take.
  final int lines;

  /// Shown while it is empty.
  final String? hint;

  /// Shown while it is empty, in place of [hint].
  final Widget? hintWidget;

  /// Whether its value is wrong.
  final bool isError;

  /// Whether what it opens is open.
  final bool open;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its corners, in place of the theme's.
  final RawCorners? corners;

  /// Its styles, the first over the last.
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
            // Open, too: Carbon's field keeps the focus while its list has the
            // keys.
            focused: focused || held || open,
            focusShown: focused || held || open,
            hovered: states.contains(WidgetState.hovered),
            isError: wrong,
            corners: corners,
            // Carbon's select: 16 at the start, the chevron 16 from the end.
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: CarbonSpacing.spacing05,
              // Several lines keep clear of its edges.
              vertical: text == null || lines == 1
                  ? 0
                  : MediaQuery.textScalerOf(context)
                        .scale(CarbonSpacing.spacing02),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: RawCapCenter(
                      capHeightFactor: theme.textTheme.textCapHeightFactor,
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
                              maxLines: text == null ? 1 : lines,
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

/// A line of text to type in, without a box, for fields that have their own.
class CarbonEditable extends StatelessWidget {
  /// A line of text to type in.
  const CarbonEditable({
    super.key,
    required this.controller,
    required this.focusNode,
    this.hintText,
    this.hint,
    this.enabled = true,
    this.readOnly = false,
    this.isError = false,
    this.keyboardType,
    this.inputFormatters,
    this.autofillHints,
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

  /// The text controller.
  final TextEditingController controller;

  /// The focus node.
  final FocusNode focusNode;

  /// Shown while it is empty.
  final String? hintText;

  /// Shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether the text is wrong, for a screen reader.
  final bool isError;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// What the system can fill in.
  final Iterable<String>? autofillHints;

  /// How the text is aligned.
  final TextAlign textAlign;

  /// Called when typing is finished, before [onSubmitted].
  final VoidCallback? onEditingComplete;

  /// Called when the keyboard's action button is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Called with the new text.
  final ValueChanged<String>? onChanged;

  /// Whether the text is hidden, as a password is.
  final bool obscureText;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The keyboard's action button.
  final TextInputAction? textInputAction;

  /// Its lowest height.
  final double minHeight;

  /// A style over the text's own.
  final TextStyle? textStyle;

  /// The colour of the text while [enabled]; null uses the theme's text colour.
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
    final entry = RawTextEntryBox(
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
        readOnly: readOnly,
        isError: isError,
        mouseCursor: enabled ? null : SystemMouseCursors.forbidden,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        autofillHints: autofillHints,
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
    return RawCapCenter(
      capHeightFactor: theme.textTheme.textCapHeightFactor,
      child: entry,
    );
  }
}

/// Marks a control that shows its focus itself, inside a [CarbonField].
class CarbonOwnFocus extends StatelessWidget {
  /// Marks [child].
  const CarbonOwnFocus({super.key, required this.child});

  /// The control.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Tells whether [node] has the focus, and whether the keyboard moved it there.
class CarbonFocusShown extends StatefulWidget {
  /// Watches [node].
  const CarbonFocusShown({
    super.key,
    required this.node,
    required this.builder,
  });

  /// The focus node.
  final FocusNode node;

  /// Builds it from whether [node] has the focus, and whether the keyboard
  /// moved it there.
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
