/// The box of a field for a range, which opens what it is chosen in.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../components/form_field.dart';
import '../components/pressable.dart';
import '../glyphs.dart';
import '../theme.dart';
import 'controls.dart';
import 'field.dart';
import 'styled.dart';
import 'tap_band.dart';

/// A box with a range in words that opens a calendar or columns.
class MinimalRangeBox extends StatelessWidget {
  /// A box that shows [text].
  const MinimalRangeBox({
    super.key,
    required this.icon,
    required this.text,
    this.note,
    required this.isUnset,
    required this.semanticLabel,
    required this.isOpen,
    required this.isWrong,
    required this.styles,
    this.focusNode,
    required this.onPressed,
  });

  /// The icon at its start.
  final IconData icon;

  /// The range, or what stands there while there is none.
  final String text;

  /// What is said beside the range while there is room, such as its length.
  final String? note;

  /// Whether there is no range yet.
  final bool isUnset;

  /// The name for a screen reader, with the range.
  final String semanticLabel;

  /// Whether what it opens is open.
  final bool isOpen;

  /// Whether the range is wrong.
  final bool isWrong;

  /// Its styles; the first that sets a property counts.
  final List<MinimalStyle?> styles;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Opens it; null disables it.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final enabled = onPressed != null;
    final so = RawStyleOf(
      styles,
      minimalStates(enabled: enabled, focused: isOpen, error: isWrong),
    );
    final shape = so.outlineOr(t, RawCorner.small, t.shapes.small);
    // The times and dates are figures, in mono; the prompt is words, in every
    // field's placeholder face.
    final style = so.text(
      isUnset ? t.body : t.monoValue,
      so.foregroundColor ?? (isUnset ? t.mutedForeground : t.foreground),
    );
    Widget words = Text(
      text,
      style: style,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    if (note case final note?) {
      // One line high: where both have no room, the note goes to a second line,
      // which isn't seen.
      words = ClipRect(
        child: SizedBox(
          height:
              MediaQuery.textScalerOf(context).scale(style.fontSize!) *
              (style.height ?? 1.5),
          child: OverflowBox(
            alignment: AlignmentDirectional.topStart,
            maxHeight: double.infinity,
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: MinimalSpacing.s12,
              runSpacing: MinimalSpacing.s8,
              children: [
                words,
                Text(note, style: t.caption.c(t.mutedForeground), maxLines: 1),
              ],
            ),
          ),
        ),
      );
    }
    return RawOpener(
      isOpen: isOpen,
      child: MinimalPressable(
        focusNode: focusNode,
        onPressed: onPressed,
        enabled: enabled,
        shape: shape,
        style: so.press,
        invalid: isWrong,
        semanticLabel: semanticLabel,
        child: Container(
          // As tall as every field, grown with its words.
          height: so
              .boxSize(
                Size(
                  0,
                  minimalGrownHeight(
                    context,
                    t.density.height(MinimalChromeMetrics.control),
                  ),
                ),
              )
              .height,
          padding:
              so.paddingIn(context) ??
              const EdgeInsets.symmetric(horizontal: MinimalFieldMetrics.inset),
          decoration: minimalFrame(
            shape,
            fill: so.backgroundColor ?? (enabled ? t.card : t.sunken),
            // In error the border keeps the destructive colour, open or not,
            // as a text field's does while it is focused.
            side: so.borderSide(
              isWrong
                  ? t.destructive
                  : isOpen
                  ? t.ring
                  : t.border,
              t.borderWidth,
            ),
            shadows: so.lift(t, null),
          ),
          child: Row(
            children: [
              MinimalIcon(
                icon,
                size: so.iconSize ?? MinimalIconSize.i16,
                color: so.iconColor ?? t.textTertiary,
              ),
              const SizedBox.square(dimension: MinimalSpacing.s8),
              Expanded(child: ExcludeSemantics(child: words)),
              MinimalGlyph(
                RawGlyph.dropdown,
                size: so.iconSize ?? MinimalIconSize.i16,
                color: so.iconColor ?? t.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// [box] with its label above it and its error text below it.
Widget minimalLabelledBox(
  BuildContext context, {
  required String? labelText,
  required String? errorText,
  required bool enabled,
  required Widget box,
}) {
  final t = context.minimalTheme;
  final field = Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (labelText != null) ...[
        ExcludeSemantics(
          child: Text(labelText, style: t.caption.medium.c(t.foreground)),
        ),
        const SizedBox.square(dimension: MinimalChromeMetrics.iconGap),
      ],
      // At a finger the field stands in a band as tall as the floor.
      MinimalTapBand(child: box),
    ],
  );
  if (errorText == null) return field;
  // The message under the field, as a form field prints it.
  return MinimalFormField(errorText: errorText, enabled: enabled, child: field);
}
