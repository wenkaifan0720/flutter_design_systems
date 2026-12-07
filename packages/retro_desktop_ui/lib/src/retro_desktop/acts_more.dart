// More actions: a button group, a toggle group and a split button. The toggle group and the split button stand
// on ui_core's behaviour (keys, focus, semantics, the menu); this file only paints them.
import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'controls.dart' show RetroDesktopTriangleMark;
import 'parts/face.dart';
import 'parts/common.dart';
import 'parts/presence.dart';

import 'parts/layout.dart' show RetroDesktopReach;
import 'press.dart';
import 'shapes.dart';
import 'theme.dart';
import 'parts/caps.dart';
import 'tokens.dart';
import 'parts/glyph.dart';
import 'parts/words.dart';
import 'parts/face_bounds.dart';

/// The style a joined strip was given: its frame's, and its segments' sizes, padding, text and glyphs.
class _StripStyle extends InheritedWidget {
  const _StripStyle({required this.style, required super.child});

  final RetroDesktopStyle? style;

  static RetroDesktopStyle? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_StripStyle>()?.style;

  @override
  bool updateShouldNotify(_StripStyle old) => old.style != style;
}

/// A joined strip's frame height: a button's (beside one, the same top and bottom), or its style's sizes.
double _stripFaceHeight(BuildContext context) => retroDesktopStyleBox(
  [_StripStyle.of(context), RetroDesktopTheme.of(context).buttonTheme],
  const {},
  Size(0, retroDesktopButtonSurfaceHeight(context)),
).height;

/// How far a joined strip's frame stands in from its segments' reach, above
/// and below: the strip shows its frame's height, while each segment keeps a
/// finger's reach.
double _stripInset(BuildContext context) => math.max(
  0,
  (RetroDesktopReach.least(context) - _stripFaceHeight(context)) / 2,
);

// The painted face sits inside the segment's pointer target.
Widget _cell(BuildContext context, Widget shown) => Padding(
  padding: EdgeInsets.symmetric(vertical: _stripInset(context)),
  child: RetroDesktopFaceBounds(
    child: Padding(
      padding: EdgeInsets.symmetric(
        vertical: retroDesktopEdgeWidth(RetroDesktopTheme.of(context)),
      ),
      child: shown,
    ),
  ),
);

/// A segment's reach: the look's minimum, raised by a style's tap target size, never lowered.
Size _segmentReach(double least, Size? target) => Size(
  math.max(least, target?.width ?? 0),
  math.max(least, target?.height ?? 0),
);

/// The frame joined segments share: one raised surface, a rule between them,
/// a button's height; the segments' reach runs past it above and below.
Widget _joined(BuildContext context, List<Widget> segments) {
  final t = RetroDesktopTheme.of(context);
  final c = t.colors;
  final inset = _stripInset(context);
  final rim = retroDesktopEdgeWidth(t);
  // The frame's outline, for the segments at its ends: a held one's well meets
  // it there concentric (Platinum's rounded frame; Chisel's is square).
  // The strip's style draws the frame (its fill, edge, side, shape, depth and shadows), over the button theme's.
  final style = _StripStyle.of(context);
  final frame = t.shapes.styled(
    RetroDesktopStyle.first<OutlinedBorder>(
      [style, t.buttonTheme],
      (s) => s.shape,
      const {},
    ),
    t.shapes.button,
    radius: RetroDesktopStyle.first(
      [style, t.buttonTheme],
      (s) => s.borderRadius,
      const {},
    ),
    corners: RetroDesktopStyle.first(
      [style, t.buttonTheme],
      (s) => s.corners,
      const {},
    ),
    textDirection: Directionality.of(context),
  );
  // The rules between segments are drawn as the frame's line: an app's side
  // (its colour and width) or edge, else the look's outline.
  final side = RetroDesktopStyle.first<BorderSide>(
    [style, t.buttonTheme],
    (s) => s.side,
    const {},
  );
  final drawnSide = side != null && side.style != BorderStyle.none
      ? side
      : null;
  final rule = drawnSide != null && drawnSide.width > 0
      ? drawnSide.width
      : (t.strokes.regular == 0 ? 1.0 : t.strokes.regular);
  final ruleInk =
      drawnSide?.color ??
      RetroDesktopStyle.first<Color>(
        [style, t.buttonTheme],
        (s) => s.sideColor,
        const {},
      ) ??
      c.outline;
  final rtl = Directionality.of(context) == TextDirection.rtl;
  Widget placed(int i) {
    final first = i == 0, last = i == segments.length - 1;
    final left = rtl ? last : first, right = rtl ? first : last;
    if (t.chisel || frame is! RoundedRectangleBorder || !(left || right)) {
      return segments[i];
    }
    final r = frame.borderRadius.resolve(TextDirection.ltr);
    return _JoinedEnd(
      outline: RoundedRectangleBorder(
        side: BorderSide(width: t.strokes.regular),
        borderRadius: BorderRadius.only(
          topLeft: left ? r.topLeft : Radius.zero,
          bottomLeft: left ? r.bottomLeft : Radius.zero,
          topRight: right ? r.topRight : Radius.zero,
          bottomRight: right ? r.bottomRight : Radius.zero,
        ),
      ),
      left: left,
      right: right,
      child: segments[i],
    );
  }

  // In a column too narrow for it, the strip shrinks whole: its segments stay
  // joined, on one line.
  return FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Stack(
      children: [
        Positioned.fill(
          top: inset,
          bottom: inset,
          child: retroDesktopSurface(
            states: const {},
            scale: RetroDesktopSurfaceScale.button,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [c.platinumLight, c.platinum],
            ),
            // The button theme's paint only: a segment, not the frame, is
            // placed, pressed and reached.
            component: RetroDesktopStyle(
              backgroundColor: t.buttonTheme.backgroundColor,
              sideColor: t.buttonTheme.sideColor,
              overlayColor: t.buttonTheme.overlayColor,
              side: t.buttonTheme.side,
              shape: t.buttonTheme.shape,
              borderRadius: t.buttonTheme.borderRadius,
              corners: t.buttonTheme.corners,
              depth: t.buttonTheme.depth,
              shadows: t.buttonTheme.shadows,
              motion: t.buttonTheme.motion,
              backgroundBuilder: t.buttonTheme.backgroundBuilder,
              textStyle: WidgetStatePropertyAll(t.textTheme.chrome),
            ),
            // The frame's own paint: a style's sizes and padding are its segments'.
            style: style == null
                ? null
                : RetroDesktopStyle(
                    backgroundColor: style.backgroundColor,
                    sideColor: style.sideColor,
                    overlayColor: style.overlayColor,
                    side: style.side,
                    shape: style.shape,
                    borderRadius: style.borderRadius,
                    corners: style.corners,
                    depth: style.depth,
                    shadows: style.shadows,
                    motion: style.motion,
                    backgroundBuilder: style.backgroundBuilder,
                  ),
            padding: EdgeInsets.zero,
            child: const SizedBox.expand(),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: rim),
          child: IntrinsicHeight(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < segments.length; i++) ...[
                  if (i > 0)
                    // Outline to outline, as a held segment's well runs: stopped at the bevel, it left a notch of the
                    // frame's light above the rule beside a held one.
                    Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: inset + (t.chisel ? rim : t.strokes.regular),
                      ),
                      child: SizedBox(
                        width: rule,
                        child: ColoredBox(color: ruleInk),
                      ),
                    ),
                  placed(i),
                ],
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// One segment's text and glyph on its background: held or chosen, the appearance's
/// press (Platinum's darker grey, Chisel's sunken surface).
Widget _segment(
  BuildContext context,
  Set<WidgetState> states, {
  Widget? label,
  Widget? icon,
  bool chosen = false,
  Widget? trailing,
}) {
  final t = RetroDesktopTheme.of(context);
  final c = t.colors;
  final style = _StripStyle.of(context);
  // A segment is a button of the strip: the strip's style, then the button theme.
  final layers = [style, t.buttonTheme];
  T? slot<T>(WidgetStateProperty<T?>? Function(RetroDesktopStyle) get) =>
      RetroDesktopStyle.first(layers, get, states);
  final disabled = states.contains(WidgetState.disabled);
  final ink =
      slot((s) => s.foregroundColor) ?? (disabled ? c.textTertiary : c.text);
  // The segment fills its cell inside the frame (the frame's height less the
  // rim), so a held or chosen ground covers the whole cell between the rules.
  // Across, a reach at least, or a style's sizes.
  final across = retroDesktopStyleSizes(
    layers,
    states,
    least: Size(RetroDesktopReach.least(context), 0),
  );
  final held = chosen || states.contains(WidgetState.pressed);
  // Each segment is a button of the strip: a style's words stand at its
  // alignment with its foreground builder round them, and its cursor stands
  // over the press's own.
  final alignment = style?.alignment ?? t.buttonTheme.alignment;
  final foreground =
      style?.foregroundBuilder ?? t.buttonTheme.foregroundBuilder;
  final cursor = slot((s) => s.mouseCursor);
  Widget words = Row(
    mainAxisSize: MainAxisSize.min,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      if (icon != null)
        retroDesktopGlyph(
          icon,
          size: slot((s) => s.iconSize) ?? 16,
          color: slot((s) => s.iconColor) ?? ink,
        ),
      if (icon != null && label != null)
        const SizedBox(width: RetroDesktopSpacing.s6),
      if (label != null)
        Flexible(
          child: RetroDesktopCaps(
            RetroDesktopSlotText(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.textTheme.chrome
                  .merge(slot((s) => s.textStyle))
                  .copyWith(color: ink),
            ),
          ),
        ),
      ?trailing,
    ],
  );
  if (alignment != null) {
    words = Align(
      alignment: alignment,
      widthFactor: 1,
      heightFactor: 1,
      child: words,
    );
  }
  if (foreground != null) words = foreground(context, states, words);
  final shown = ConstrainedBox(
    constraints: BoxConstraints(
      minHeight: _stripFaceHeight(context) - 2 * retroDesktopEdgeWidth(t),
      minWidth: across.minWidth,
      maxWidth: across.maxWidth,
    ),
    child: Padding(
      padding:
          slot((s) => s.padding) ??
          const EdgeInsets.symmetric(
            horizontal: RetroDesktopSpacing.s10,
            vertical: RetroDesktopSpacing.s4,
          ),
      child: words,
    ),
  );
  // Read where the segment stands once it is placed in its strip: at an end,
  // its well runs over the frame's bevel to the outline on that side too, and
  // takes the frame's corner less the outline (concentric, as a cell of a
  // segmented button), not a square corner inside a rounded one.
  return Builder(
    builder: (context) {
      final end = context.dependOnInheritedWidgetOfExactType<_JoinedEnd>();
      final bleed = t.strokes.hairline;
      RetroDesktopHighlightClaim.maybeOf(context)?.claim(context, states);
      final shape = end == null
          ? retroDesktopItemShape(t)
          : RetroDesktopShapes.inset(end.outline, retroDesktopEdgeWidth(t));
      final drawn = RetroDesktopHighlight(
        shape: shape,
        focused: states.contains(WidgetState.focused),
        inside: true,
        child: retroDesktopHeldWell(
          t,
          held: held,
          // Over the frame's bevel, to its outline.
          bleed: bleed,
          outline: end?.outline,
          reach: EdgeInsets.fromLTRB(
            end?.left ?? false ? bleed : 0,
            bleed,
            end?.right ?? false ? bleed : 0,
            bleed,
          ),
          child: shown,
        ),
      );
      return cursor == null ? drawn : MouseRegion(cursor: cursor, child: drawn);
    },
  );
}

/// Where a segment of a joined strip meets the frame's rounded ends: the
/// frame's [outline] on its corners there, square elsewhere, and which sides
/// (in painting order, left to right) are the strip's ends.
class _JoinedEnd extends InheritedWidget {
  const _JoinedEnd({
    required this.outline,
    required this.left,
    required this.right,
    required super.child,
  });
  final OutlinedBorder outline;
  final bool left, right;
  @override
  bool updateShouldNotify(_JoinedEnd old) =>
      old.outline != outline || old.left != left || old.right != right;
}

/// One action of a [RetroDesktopButtonGroup]: text, a glyph, or both.
@immutable
class RetroDesktopButtonGroupItem {
  /// Creates a [RetroDesktopButtonGroupItem].
  const RetroDesktopButtonGroupItem({
    this.label,
    this.icon,
    this.onPressed,
    this.tooltip,
  }) : assert(label != null || icon != null);

  /// The text on the segment.
  final String? label;

  /// The glyph on the segment.
  final Widget? icon;

  /// Called when the segment is pressed; null makes it unavailable.
  final VoidCallback? onPressed;

  /// The accessible name of a glyph-only segment.
  final String? tooltip;
}

/// Actions joined edge to edge in one frame, as the period's toolbars joined back and forward, or bold, italic and
/// underline. Each segment presses on its own; none stays chosen (that is a [RetroDesktopToggleGroup]).
///
/// ```dart
/// RetroDesktopButtonGroup(items: [RetroDesktopButtonGroupItem(icon: Icon(RetroDesktopGlyphs.chevronLeft), tooltip: 'Back', onPressed: () {}), RetroDesktopButtonGroupItem(icon: Icon(RetroDesktopGlyphs.chevronRight), tooltip: 'Forward', onPressed: () {})])
/// ```
class RetroDesktopButtonGroup extends StatelessWidget {
  /// Creates a [RetroDesktopButtonGroup].
  const RetroDesktopButtonGroup({
    super.key,
    this.style,
    required this.items,
    this.semanticLabel,
  });

  /// The segments in reading order.
  final List<RetroDesktopButtonGroupItem> items;

  /// The group's accessible name.
  final String? semanticLabel;

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => _StripStyle(
    style: style,
    child: Builder(builder: _bare),
  );

  Widget _bare(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    return Semantics(
      container: true,
      label: semanticLabel,
      explicitChildNodes: true,
      child: _joined(context, [
        for (final item in items)
          RetroDesktopPressable(
            label: item.label ?? item.tooltip,
            onPressed: item.onPressed,
            ringInside: true,
            focusShape: retroDesktopItemShape(t),
            tapTargetSize: style?.tapTargetSize ?? t.buttonTheme.tapTargetSize,
            builder: (context, states) => _cell(
              context,
              _segment(
                context,
                states,
                label: switch (item.label) {
                  final v? => Text(v),
                  _ => null,
                },
                icon: item.icon,
              ),
            ),
          ),
      ]),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(IterableProperty<RetroDesktopButtonGroupItem>('items', items))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// Toggles joined in one frame: each chosen one stays held in, as a toolbar's bold or a view switch did. One or many
/// ([multiple]); the arrow keys move along it. ui_core's toggle group carries the keys, focus and semantics.
///
/// ```dart
/// RetroDesktopToggleGroup<String>(values: const ['b', 'i', 'u'], selected: const {'b'}, labelOf: (v) => v.toUpperCase(), multiple: true, onChanged: (_) {})
/// ```
class RetroDesktopToggleGroup<T> extends StatelessWidget {
  /// Creates a [RetroDesktopToggleGroup].
  const RetroDesktopToggleGroup({
    super.key,
    this.style,
    required this.values,
    required this.selected,
    required this.onChanged,
    required this.labelOf,
    this.labelBuilder,
    this.iconOf,
    this.showLabels = true,
    this.multiple = false,
    this.allowEmpty = false,
    this.isEnabled,
    this.semanticLabel,
  });

  /// The values in reading order.
  final List<T> values;

  /// The values held in.
  final Set<T> selected;

  /// Reports the new set; null disables the group.
  final ValueChanged<Set<T>>? onChanged;

  /// Each value's text (its accessible name when [showLabels] is false).
  final String Function(T value) labelOf;

  /// An item's label as a widget, drawn in its segment in [labelOf]'s place (a [Text] in the segment's capitals);
  /// [labelOf] stays what a screen reader reads.
  final Widget Function(BuildContext context, T value, Set<WidgetState> states)?
  labelBuilder;

  /// Each value's glyph, if any.
  final Widget? Function(T value)? iconOf;

  /// Whether the text stands on the segments; false shows glyphs alone.
  final bool showLabels;

  /// Whether more than one can be held in at once.
  final bool multiple;

  /// Whether none may be held in.
  final bool allowEmpty;

  /// Whether a value can be toggled; null enables every one.
  final bool Function(T value)? isEnabled;

  /// The group's accessible name.
  final String? semanticLabel;

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => _StripStyle(
    style: style,
    child: Builder(builder: _bare),
  );

  Widget _bare(BuildContext context) {
    final least = RetroDesktopReach.least(context);
    return RawSegmentedButton<T>(
      options: values,
      selected: selected,
      onSelectionChanged: onChanged,
      multiSelectionEnabled: multiple,
      emptySelectionAllowed: allowEmpty,
      isEnabled: isEnabled,
      labelOf: labelOf,
      semanticLabel: semanticLabel,
      minimumSize: _segmentReach(
        least,
        style?.tapTargetSize ??
            RetroDesktopTheme.of(context).buttonTheme.tapTargetSize,
      ),
      layoutBuilder: (context, items) => _joined(context, items),
      itemBuilder: (context, value, states) {
        final face = _segment(
          context,
          states,
          label: showLabels
              ? labelBuilder?.call(context, value, states) ??
                    Text(labelOf(value))
              : null,
          icon: iconOf?.call(value),
          chosen: states.contains(WidgetState.selected),
        );
        return _cell(
          context,
          Opacity(
            opacity: states.contains(WidgetState.disabled) ? .5 : 1,
            child: face,
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(IterableProperty<T>('selected', selected))
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<String Function(T value)>.has('labelOf', labelOf),
      )
      ..add(ObjectFlagProperty<Widget? Function(T value)>.has('iconOf', iconOf))
      ..add(
        FlagProperty(
          'showLabels',
          value: showLabels,
          ifFalse: 'showLabels: false',
        ),
      )
      ..add(FlagProperty('multiple', value: multiple, ifTrue: 'multiple'))
      ..add(FlagProperty('allowEmpty', value: allowEmpty, ifTrue: 'allowEmpty'))
      ..add(
        ObjectFlagProperty<bool Function(T value)>.has('isEnabled', isEnabled),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// A button with its own menu: the main action on its surface, the others behind the arrow beside it. ui_core's split
/// button carries the menu, its keys and focus.
///
/// ```dart
/// RetroDesktopSplitButton(label: Text('Save'), onPressed: () {}, actions: [RawSplitAction(label: 'Save as…', onPressed: () {})])
/// ```
class RetroDesktopSplitButton extends StatelessWidget {
  /// Creates a [RetroDesktopSplitButton].
  const RetroDesktopSplitButton({
    super.key,
    this.style,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.icon,
    this.menuLabel,
  });

  /// The main action's text.
  final Widget label;

  /// The main action; null disables the button.
  final VoidCallback? onPressed;

  /// The other actions, in the menu's order.
  final List<RawSplitAction> actions;

  /// The main action's glyph.
  final Widget? icon;

  /// The arrow's accessible name.
  final String? menuLabel;

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => _StripStyle(
    style: style,
    child: Builder(builder: _bare),
  );

  Widget _bare(BuildContext context) {
    final least = RetroDesktopReach.least(context);
    return RawSplitButton(
      label: (retroDesktopPlainText(label) ?? ''),
      onPressed: onPressed,
      // A disabled button is disabled whole: its arrow doesn't open either.
      actions: onPressed == null ? const [] : actions,
      menuLabel:
          menuLabel ?? RawWidgetsLocalizations.of(context).splitButtonMenuLabel,
      // The look's own highlight (see RetroDesktopMenuBar): only a moving pointer takes the keys.
      highlightFollowsPointer: false,
      minimumSize: _segmentReach(
        least,
        style?.tapTargetSize ??
            RetroDesktopTheme.of(context).buttonTheme.tapTargetSize,
      ),
      layoutBuilder: (context, main, toggle) =>
          _joined(context, [main, toggle]),
      buttonBuilder: (context, details) {
        final RawSplitButtonDetails(part: part, states: states, isOpen: open) =
            details;
        final face = part == RawSplitPart.main
            ? _segment(
                context,
                states,
                label: switch (retroDesktopPlainText(label)) {
                  final v? => Text(v),
                  _ => null,
                },
                icon: icon,
              )
            : _segment(
                context,
                {...states, if (open) WidgetState.pressed},
                trailing: const RetroDesktopTriangleMark(
                  AxisDirection.down,
                  size: 8,
                ),
              );
        return _cell(
          context,
          Opacity(
            opacity: states.contains(WidgetState.disabled) ? .5 : 1,
            child: face,
          ),
        );
      },
      // One row lit from rim to rim, the keyboard's or the pointer's, whichever moved last; the pointer takes the
      // keys' place as it moves (see RetroDesktopMenuBar).
      itemBuilder: (context, action, states) => RetroDesktopPointerFocus(
        enabled: action.onPressed != null,
        child: retroDesktopHighlightRow(
          context,
          highlighted: retroDesktopMenuRowHighlighted(
            states,
            enabled: action.onPressed != null,
          ),
          enabled: action.onPressed != null,
          shape: const RoundedRectangleBorder(),
          padding: const EdgeInsets.symmetric(
            horizontal: RetroDesktopSpacing.s16,
            vertical: RetroDesktopSpacing.s10,
          ),
          child: RetroDesktopCaps(Text(action.label)),
        ),
      ),
      surfaceBuilder: (context, info, items) =>
          _menuPanel(context, info, items),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(StringProperty('label', retroDesktopPlainText(label)))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(IterableProperty<RawSplitAction>('actions', actions))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(StringProperty('menuLabel', menuLabel, defaultValue: null));
  }
}

/// A menu's panel under its anchor, there at once as it opens and gone at once
/// as it closes (the motion's raise and leave, zero by default).
Widget _menuPanel(
  BuildContext context,
  RawPopoverInfo info,
  List<Widget> items,
) => RetroDesktopPresence(
  animation: info.animation,
  child: ConstrainedBox(
    constraints: BoxConstraints(
      minWidth: 160,
      maxWidth: info.maxSize.width,
      maxHeight: info.maxSize.height,
    ),
    child: retroDesktopPanel(
      context,
      padding: const EdgeInsets.symmetric(vertical: RetroDesktopSpacing.s4),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: items,
        ),
      ),
    ),
  ),
);
