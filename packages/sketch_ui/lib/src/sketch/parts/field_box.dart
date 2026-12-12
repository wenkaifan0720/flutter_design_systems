/// The box Sketch's fields draw, shared by every part that takes text or
/// shows a choice in a field: a select, a combobox, a date, a number.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../editing.dart';
import '../pencil.dart';
import '../theme.dart';
import 'styled.dart';
import 'words.dart';

/// A field's box: paper pressed in, a pencil line round it; the line in the
/// accent with focus, twice after a key ([focusShown]); in the danger colour,
/// twice, when wrong, its second pass in the accent while it has the focus.
/// Pressed (its style's states hold [WidgetState.pressed]), the pencil's
/// wash lies over it and its line is pressed harder.
class SketchFieldBox extends StatelessWidget {
  /// A box round [child].
  const SketchFieldBox({
    super.key,
    required this.child,
    this.enabled = true,
    this.focused = false,
    this.focusShown = false,
    this.hovered = false,
    this.isError = false,
    this.minHeight,
    this.seed,
    this.corners,
    this.padding = const EdgeInsetsDirectional.symmetric(horizontal: 14),
    this.style,
  });

  /// What stands inside.
  final Widget child;

  /// Whether it takes input.
  final bool enabled;

  /// Whether it holds the focus: the line in the accent.
  final bool focused;

  /// Whether the focus came from a key: the line drawn twice.
  final bool focusShown;

  /// Whether a pointer rests on it: a light overlay.
  final bool hovered;

  /// Whether its value is wrong: the line in the danger colour, twice.
  final bool isError;

  /// Its least height; the theme's field height when null.
  final double? minHeight;

  /// The seed its line is drawn from.
  final int? seed;

  /// An app's corners for it, over its own.
  final RawCorners? corners;

  /// The space inside its line; [RawStyle.padding] wins over it.
  final EdgeInsetsGeometry padding;

  /// The part's style, resolved for this box's state: its paper, line,
  /// outline, shadows, overlay ([RawStyle.overlayColor]), space, size and the layers
  /// under and over it.
  final RawStyleOf? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = style ?? const RawStyleOf([], {});
    final states = <WidgetState>{
      ...layered.states,
      if (!enabled) WidgetState.disabled,
      if (focused) WidgetState.focused,
      if (hovered) WidgetState.hovered,
      if (isError) WidgetState.error,
    };
    final height = minHeight ?? sketchGrownHeight(context, theme.fieldHeight);
    // Held (a field that opens a choice, as a button is): the pencil's wash
    // and the line pressed harder, as soon as the finger is down.
    final pressed = enabled && states.contains(WidgetState.pressed);
    return ConstrainedBox(
      constraints: sketchConstraints(layered, minHeight: height),
      child: sketchLayers(
        layered,
        states,
        SketchFrame(
          seed: seed,
          spring: sketchSpring(layered),
          decoration: sketchDecoration(
            theme,
            layered,
            SketchDecoration(
              fill: enabled ? c.sunk : c.disabledFill,
              edge: !enabled
                  ? c.disabledLine
                  : isError
                  ? c.danger
                  : focused
                  ? c.accent
                  : c.pencil,
              stroke: pressed ? theme.stroke * 1.6 : theme.stroke,
              emphasis: enabled && (isError || focusShown) ? 1 : 0,
              // In error with the focus, the second pass is the accent's: a
              // second pencil over the danger line, so both show.
              emphasisColor: enabled && isError && (focused || focusShown)
                  ? c.accent
                  : null,
              overlay:
                  layered.overlayColor?.resolve(states) ??
                  (pressed
                      ? c.pressOverlay
                      : enabled && hovered && !focused
                      ? c.hoverOverlay
                      : null),
              radii: theme.radiiFor(
                const RawCorners.all(RawCorner.small),
                Size(64, height),
                override: corners,
              ),
            ),
            corners: corners ?? const RawCorners.all(RawCorner.small),
            size: Size(64, height),
          ),
          child: Padding(
            padding: sketchPadding(layered, context, padding),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// A field that opens a choice when pressed (a select, a date): its text
/// or a lighter [hint], a glyph at its end, in a [SketchFieldBox]. A
/// screen reader hears a button named [semanticLabel] with [text] as its
/// value ([spoken] when given).
class SketchPickerBox extends StatelessWidget {
  /// A pressable field.
  const SketchPickerBox({
    super.key,
    required this.onPressed,
    required this.icon,
    this.text,
    this.spoken,
    this.hint,
    this.hintWidget,
    this.isError = false,
    this.open = false,
    this.semanticLabel,
    this.focusNode,
    this.seed,
    this.corners,
    this.styles = const [],
  });

  /// What a press does; null turns it off.
  final VoidCallback? onPressed;

  /// The glyph at its end.
  final Widget icon;

  /// What it shows; null shows [hint].
  final String? text;

  /// What a screen reader hears for [text].
  final String? spoken;

  /// Text shown while it holds nothing.
  final String? hint;

  /// Shown while it holds nothing, in place of [hint].
  final Widget? hintWidget;

  /// Whether its value is wrong.
  final bool isError;

  /// Whether its choice is open: the line in the accent.
  final bool open;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Its focus node.
  final FocusNode? focusNode;

  /// The seed its line is drawn from.
  final int? seed;

  /// An app's corners for it.
  final RawCorners? corners;

  /// The part's style layers, first over last: the box's paper, line,
  /// outline, shadows, overlay, space and size, the text
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]), the glyph at its end
  /// ([RawStyle.iconColor], [RawStyle.iconSize]), its cursor and its
  /// target ([RawStyle.tapTargetSize], which raises the minimum touch target only).
  final List<RawStyle?> styles;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    // Its own error, or the field's round it.
    final isError = this.isError || RawInputDecorator.isErrorOf(context);
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      isError: isError,
      semanticLabel: semanticLabel,
      semanticValue: spoken ?? text ?? hint ?? sketchStringOf(hintWidget),
      excludeSemantics: true,
      expanded: open,
      mouseCursor: sketchCursor(styles),
      builder: (context, states, _) {
        final enabled = !states.contains(WidgetState.disabled);
        final focused = states.contains(WidgetState.focused);
        final layered = RawStyleOf(styles, {
          ...states,
          if (open) WidgetState.selected,
          if (isError) WidgetState.error,
        });
        final given = layered.tapTargetSize;
        final words = theme.textTheme.body.merge(layered.textStyle);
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
          child: SketchFieldBox(
            style: layered,
            enabled: enabled,
            focused: focused || open,
            focusShown: focused,
            hovered: states.contains(WidgetState.hovered),
            isError: isError,
            seed:
                seed ??
                sketchSeed(semanticLabel ?? hint ?? sketchStringOf(hintWidget)),
            corners: corners,
            padding: EdgeInsetsDirectional.fromSTEB(
              14,
              theme.metrics.labelInset,
              10,
              theme.metrics.labelInset,
            ),
            child: Row(
              children: [
                Expanded(
                  child: RawCapCenter(
                    capHeightFactor: theme.textTheme.textCapHeightFactor,
                    child: text == null && hintWidget != null
                        ? sketchSlotText(
                            hintWidget!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: words.copyWith(color: c.disabledText),
                          )
                        : Text(
                            text ?? hint ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: words.copyWith(
                              color: !enabled || text == null
                                  ? c.disabledText
                                  : layered.foregroundColor ?? c.text,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: SketchSpacing.small),
                IconTheme.merge(
                  data: IconThemeData(
                    size: layered.iconSize ?? 20,
                    color:
                        layered.iconColor ??
                        (enabled ? c.textMuted : c.disabledText),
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

/// Words typed on Sketch's paper, with no box of their own: what a part
/// that draws its own box (a combobox, a number, tags) puts inside it.
class SketchEditable extends StatelessWidget {
  /// An editable line.
  const SketchEditable({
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

  /// Text shown while it is empty.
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

  /// The text colour while it takes input; the colour when null.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = theme.textTheme.body
        .merge(textStyle)
        .copyWith(color: enabled ? color ?? c.text : c.disabledText);
    return RawTextEntryBox(
      minHeight: minHeight,
      controller: controller,
      hint: hint != null
          ? sketchSlotText(
              hint!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: textAlign,
              style: words.copyWith(color: c.disabledText),
            )
          : hintText == null
          ? null
          : Text(
              hintText!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: textAlign,
              style: words.copyWith(color: c.disabledText),
            ),
      child: RawTextField(
        controller: controller,
        focusNode: focusNode,
        // What Material's field laid under Sketch's words, the words
        // winning.
        style: _materialBody.merge(words),
        textAlign: textAlign,
        cursorColor: c.accent,
        cursorWidth: 2,
        keyboardAppearance: c.brightness,
        contextMenuBuilder: SketchTextContextMenu.editable,
        selectionControls: SketchTextSelectionControls.of(
          defaultTargetPlatform,
        ),
        magnifierConfiguration: SketchTextMagnifier.configuration,
        enabled: enabled,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        onEditingComplete: onEditingComplete,
        onSubmitted: onSubmitted,
        onChanged: onChanged,
        obscureText: obscureText,
        autofocus: autofocus,
        textInputAction: textInputAction,
      ),
    );
  }
}

/// A control that shows its focus itself, its box drawn twice after a key
/// (a text field, a select, a date): the [SketchField] round it draws no
/// zigzag under its label for it, as it draws one for any other control
/// whose focus came from a key.
class SketchOwnFocus extends StatelessWidget {
  /// Marks [child].
  const SketchOwnFocus({super.key, required this.child});

  /// The control.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Tracks whether [node]'s focus came from a key, for a part that draws
/// its own box round an editable line.
class SketchFocusShown extends StatefulWidget {
  /// Watches [node].
  const SketchFocusShown({
    super.key,
    required this.node,
    required this.builder,
  });

  /// The node watched.
  final FocusNode node;

  /// Builds with whether the node has focus and whether a key brought it.
  final Widget Function(BuildContext context, bool focused, bool shown) builder;

  @override
  State<SketchFocusShown> createState() => _SketchFocusShownState();
}

class _SketchFocusShownState extends State<SketchFocusShown> {
  bool _shown = false;
  // Made with the watcher, not at the node's first focus: it hears which
  // input came last from then on, the key that brings the focus too.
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
  void didUpdateWidget(SketchFocusShown old) {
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
