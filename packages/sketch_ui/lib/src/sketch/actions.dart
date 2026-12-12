/// Sketch's other actions: keys drawn side by side in one box (a button
/// group), the split key, the link and a key's cap.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'icons.dart';
import 'parts/words.dart';
import 'parts/hand_clip.dart';
import 'parts/menu.dart';
import 'parts/styled.dart';
import 'pencil.dart';
import 'theme.dart';

/// One key of a [SketchButtonGroup].
///
/// {@category Forms}
@immutable
class SketchButtonGroupItem {
  /// A key reading [label] that does [onPressed]; null turns it off.
  const SketchButtonGroupItem({
    required this.label,
    required this.onPressed,
    this.icon,
  });

  /// Its text; with [SketchButtonGroup.iconsOnly], its name to a screen
  /// reader.
  final String label;

  /// What a press does; null turns it off.
  final VoidCallback? onPressed;

  /// A glyph before its text.
  final Widget? icon;
}

/// Keys drawn side by side in one pencil box, a straight rule between each:
/// a toolbar. Each key shades under a pointer and scribbles its zigzag
/// under its text after a key on its own. Keys too wide for the row scroll
/// along it.
///
/// ```dart
/// SketchButtonGroup(items: [SketchButtonGroupItem(label: 'Copy', onPressed: copy), SketchButtonGroupItem(label: 'Share', onPressed: share)])
/// ```
///
/// {@category Forms}
class SketchButtonGroup extends StatelessWidget {
  /// A box of [items].
  const SketchButtonGroup({
    super.key,
    required this.items,
    this.iconsOnly = false,
    this.style,
  });

  /// The keys, in order.
  final List<SketchButtonGroupItem> items;

  /// Whether the keys show their glyphs alone (each item needs an icon).
  final bool iconsOnly;

  /// Overrides, over [SketchThemeData.buttonGroupStyle] (then
  /// [SketchThemeData.buttonStyle]): the box's paper ([RawStyle.backgroundColor]), its
  /// line and the rules between the keys ([RawStyle.side], else
  /// [RawStyle.sideColor]), its outline ([RawStyle.shape], [RawStyle.borderRadius]
  /// or [RawStyle.corners]) and [RawStyle.shadows]; each key, for its state:
  /// its overlay ([RawStyle.overlayColor]), its text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]) and glyph ([RawStyle.iconColor],
  /// [RawStyle.iconSize]), its space ([RawStyle.padding]), its size
  /// ([RawStyle.minimumSize], [RawStyle.maximumSize], [RawStyle.fixedSize]),
  /// its target ([RawStyle.tapTargetSize]) and its pointer
  /// ([RawStyle.mouseCursor]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows` and `tapTargetSize`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.buttonGroupStyle, theme.buttonStyle];
    final layered = RawStyleOf(layers, const {});
    final height = sketchGrownHeight(context, theme.controlHeight);
    final box = Size(160, height);
    final ink = sketchDecoration(
      theme,
      layered,
      SketchDecoration(
        fill: c.surface,
        edge: c.pencil,
        stroke: theme.stroke,
        radii: theme.radiiFor(const RawCorners.all(RawCorner.small), box),
      ),
      corners: const RawCorners.all(RawCorner.small),
      size: box,
    );
    final side = layered.side;
    final rule = side?.style == BorderStyle.none
        ? const Color(0x00000000)
        : side?.color ?? layered.sideColor ?? c.pencil;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: SketchFrame(
        seed: sketchSeed(items.map((i) => i.label).join()),
        decoration: ink,
        child: Padding(
          padding: EdgeInsets.all(ink.stroke / 2 + 1),
          child: SketchHandClip(
            seed: sketchSeed(items.map((i) => i.label).join()) ^ 0x636c,
            radii: ink.radii,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: IntrinsicHeight(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, item) in items.indexed) ...[
                      if (i > 0)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: SketchRule(
                            color: rule,
                            width: 1,
                            side: AxisDirection.left,
                            seed: i,
                            child: const SizedBox(width: 1),
                          ),
                        ),
                      _GroupKey(
                        item: item,
                        iconOnly: iconsOnly && item.icon != null,
                        height: height,
                        layers: layers,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(FlagProperty('iconsOnly', value: iconsOnly, ifTrue: 'icons only'));
  }
}

class _GroupKey extends StatelessWidget {
  const _GroupKey({
    required this.item,
    required this.iconOnly,
    required this.height,
    required this.layers,
  });

  final SketchButtonGroupItem item;
  final bool iconOnly;
  final double height;
  final List<RawStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: item.onPressed,
      semanticLabel: iconOnly ? item.label : null,
      excludeSemantics: iconOnly,
      mouseCursor: sketchCursor(layers),
      builder: (context, states, _) {
        final layered = RawStyleOf(layers, states);
        final off = states.contains(WidgetState.disabled);
        final ink = layered.foregroundColor ?? (off ? c.disabledText : c.text);
        final glyph = off ? ink : layered.iconColor ?? ink;
        final wash =
            layered.overlayColor?.resolve(states) ??
            (off
                ? null
                : states.contains(WidgetState.pressed)
                ? c.pressOverlay
                : states.contains(WidgetState.hovered)
                ? c.hoverOverlay
                : null);
        final key = ConstrainedBox(
          constraints: sketchConstraints(
            layered,
            minHeight: height - 4,
            minWidth: iconOnly ? 40 : 56,
          ),
          child: ColoredBox(
            color: wash ?? const Color(0x00000000),
            child: Padding(
              padding: sketchPadding(
                layered,
                context,
                EdgeInsets.symmetric(
                  horizontal: iconOnly
                      ? 8
                      : 16 + theme.density.paddingDelta / 2,
                ),
              ),
              child: Center(
                widthFactor: 1,
                child: SketchScribble(
                  shown: states.contains(WidgetState.focused),
                  seed: sketchSeed('group${item.label}'),
                  gap: 0.5,
                  band: 3,
                  child: iconOnly
                      ? sketchIconAt(
                          item.icon!,
                          size: layered.iconSize ?? 20,
                          color: glyph,
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (item.icon != null) ...[
                              sketchIconAt(
                                item.icon!,
                                size: layered.iconSize ?? 18,
                                color: glyph,
                              ),
                              const SizedBox(width: SketchSpacing.small),
                            ],
                            RawCapCenter(
                              capHeightFactor:
                                  theme.textTheme.handCapHeightFactor,
                              child: Text(
                                item.label,
                                maxLines: 1,
                                style: theme.textTheme.label
                                    .copyWith(color: ink)
                                    .merge(layered.textStyle),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        );
        return layered.tapTargetSize == null
            ? RawTapTargetPadding(child: key)
            : sketchTarget(layered, key);
      },
    );
  }
}

/// One action in a [SketchSplitButton]'s menu.
///
/// {@category Forms}
typedef SketchSplitAction = RawSplitAction;

/// A key with its menu beside it, in one pencil box: the main action, a
/// rule, then a narrow part with a chevron that opens the other actions on
/// a sheet of paper. Each part shades and shows its focus on its own.
/// [SketchSplitButton.primary] is the screen's main action, filled with the
/// colour and drawn twice.
///
/// ```dart
/// SketchSplitButton(label: const Text('Save'), onPressed: save, actions: [SketchSplitAction(label: 'Save a copy', onPressed: saveCopy)])
/// ```
///
/// {@category Forms}
class SketchSplitButton extends StatelessWidget {
  /// A split key drawn on the paper.
  const SketchSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.semanticLabel,
    this.style,
    this.menuStyle,
  }) : _primary = false;

  /// The screen's main action, filled with the colour.
  const SketchSplitButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.semanticLabel,
    this.style,
    this.menuStyle,
  }) : _primary = true;

  final bool _primary;

  /// The main action's text, in the hand on one line (a [Text] takes the
  /// label style).
  final Widget label;

  /// The main action's name to a screen reader; null: [label]'s text.
  final String? semanticLabel;

  /// The main action; null turns the main part off (the menu stays).
  final VoidCallback? onPressed;

  /// The menu's actions.
  final List<SketchSplitAction> actions;

  /// The menu part's name to a screen reader.
  final String? menuLabel;

  /// Overrides, over [SketchThemeData.splitButtonStyle] (then the theme's
  /// style for its kind, [SketchThemeData.buttonStyle] or
  /// [SketchThemeData.primaryButtonStyle]): the box's paper
  /// ([RawStyle.backgroundColor]), its line and the rule between its parts
  /// ([RawStyle.side], else [RawStyle.sideColor]), its outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners]) and [RawStyle.shadows];
  /// each part, for its state (selected while its menu is open): its overlay
  /// ([RawStyle.overlayColor]), its text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]) and the chevron ([RawStyle.iconColor],
  /// [RawStyle.iconSize]), the main part's space ([RawStyle.padding]), each
  /// part's size ([RawStyle.minimumSize], [RawStyle.maximumSize],
  /// [RawStyle.fixedSize]) and target ([RawStyle.tapTargetSize]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `shadows` and
  /// `tapTargetSize`.
  final SketchStyle? style;

  /// Overrides for the menu it opens, over [SketchThemeData.menuStyle], as
  /// [SketchMenu.style] reads them.
  final SketchStyle? menuStyle;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final themed = _primary ? theme.primaryButtonStyle : theme.buttonStyle;
    final layers = [style, theme.splitButtonStyle, themed];
    final layered = RawStyleOf(layers, const {});
    final menu = [menuStyle, theme.menuStyle];
    final panel = RawStyleOf(menu, const {});
    final height = sketchGrownHeight(context, theme.controlHeight);
    final box = Size(140, height);
    final words = layered.foregroundColor ?? (_primary ? c.onAccent : c.text);
    final ink = sketchDecoration(
      theme,
      layered,
      SketchDecoration(
        fill: _primary ? c.accent : c.surface,
        edge: _primary ? c.accent : c.pencil,
        stroke: theme.stroke,
        emphasis: _primary ? 1 : 0,
        radii: theme.radiiFor(const RawCorners.all(RawCorner.small), box),
      ),
      corners: const RawCorners.all(RawCorner.small),
      size: box,
    );
    final pen = layered.side;
    final rule = pen?.style == BorderStyle.none
        ? const Color(0x00000000)
        : pen?.color ?? layered.sideColor ?? (_primary ? c.onAccent : c.pencil);
    final said = sketchStringOf(label);
    return SketchFrame(
      seed: sketchSeed('split$said'),
      decoration: ink,
      child: RawSplitButton(
        label: semanticLabel ?? said ?? '',
        onPressed: onPressed,
        actions: actions,
        menuLabel: menuLabel,
        minimumSize: Size(40, height),
        layoutBuilder: (context, main, toggle) => IntrinsicHeight(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(child: main),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: SketchRule(
                  color: rule,
                  side: AxisDirection.left,
                  seed: 0x7370,
                  child: const SizedBox(width: 1.2),
                ),
              ),
              toggle,
            ],
          ),
        ),
        buttonBuilder: (context, details) {
          final RawSplitButtonDetails(:part, :states, isOpen: open) = details;
          final main = part == RawSplitPart.main;
          final given = {...states, if (!main && open) WidgetState.selected};
          final layered = RawStyleOf(layers, given);
          final off = states.contains(WidgetState.disabled);
          final ink = off
              ? (_primary ? c.onAccent : c.disabledText)
              : layered.foregroundColor ?? words;
          final wash =
              layered.overlayColor?.resolve(given) ??
              (off
                  ? null
                  : states.contains(WidgetState.pressed) || (!main && open)
                  ? (_primary
                        ? c.onAccent.withValues(alpha: 0.18)
                        : c.pressOverlay)
                  : states.contains(WidgetState.hovered)
                  ? (_primary
                        ? c.onAccent.withValues(alpha: 0.1)
                        : c.hoverOverlay)
                  : null);
          final room = EdgeInsets.symmetric(horizontal: main ? 18 : 8);
          final face = ConstrainedBox(
            constraints: sketchConstraints(
              layered,
              minHeight: height,
              minWidth: 40,
            ),
            child: ColoredBox(
              color: wash ?? const Color(0x00000000),
              child: Padding(
                padding: main ? sketchPadding(layered, context, room) : room,
                child: Center(
                  widthFactor: 1,
                  child: SketchScribble(
                    shown: states.contains(WidgetState.focused),
                    seed: sketchSeed('split$said$main'),
                    color: _primary ? c.onAccent : null,
                    gap: 0.5,
                    band: 3,
                    child: main
                        ? RawCapCenter(
                            capHeightFactor:
                                theme.textTheme.handCapHeightFactor,
                            child: sketchSlotText(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.label
                                  .copyWith(color: ink)
                                  .merge(layered.textStyle),
                            ),
                          )
                        : AnimatedRotation(
                            turns: open ? 0.5 : 0,
                            duration: const Duration(milliseconds: 180),
                            child: sketchGlyph(
                              context,
                              RawGlyph.dropdown,
                              size: layered.iconSize ?? 18,
                              color: off ? ink : layered.iconColor ?? ink,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          );
          return layered.tapTargetSize == null
              ? RawTapTargetPadding(child: face)
              : sketchTarget(layered, face);
        },
        itemBuilder: (context, action, states) => SketchMenuRow(
          styles: menu,
          label: action.label,
          enabled: !states.contains(WidgetState.disabled),
          highlighted:
              states.contains(WidgetState.focused) ||
              states.contains(WidgetState.hovered),
        ),
        surfaceBuilder: (context, info, items) => SketchPanelReveal(
          animation: info.animation,
          child: ConstrainedBox(
            constraints: sketchConstraints(
              panel,
              minWidth: sketchMenuMinWidth,
              maxWidth: sketchMenuMaxWidth,
            ),
            child: IntrinsicWidth(
              child: SketchPanel(
                style: panel,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: items,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', sketchStringOf(label)))
      ..add(FlagProperty('primary', value: _primary, ifTrue: 'primary'))
      ..add(IntProperty('actions', actions.length));
  }
}

/// A link: text in the accent with a pencil line under them, for a way
/// somewhere else in running text or under a form. A pointer shades them;
/// after a key the zigzag runs under them in place of the line.
///
/// ```dart
/// SketchLink(const Text('Forgot your password?'), onPressed: recover)
/// ```
///
/// {@category Forms}
class SketchLink extends StatelessWidget {
  /// A link reading [label] that does [onPressed]; null turns it off.
  const SketchLink(
    this.label, {
    super.key,
    required this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The text (a [Text] takes the body hand in the link's colour).
  final Widget label;

  /// What a press does; null turns it off.
  final VoidCallback? onPressed;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Overrides, over [SketchThemeData.linkStyle] (then
  /// [SketchThemeData.textButtonStyle]), for its state: its text
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]), the pencil line under
  /// them ([RawStyle.side], else [RawStyle.sideColor]; the text colour of its
  /// own), its overlay ([RawStyle.overlayColor]), its space ([RawStyle.padding]),
  /// its target ([RawStyle.tapTargetSize]) and its pointer
  /// ([RawStyle.mouseCursor]). `fill`, `shape`, `borderRadius`,
  /// `corners` and `shadows` don't apply: a link is text in running text.
  ///
  /// Reads only `foreground`, `edge`, `overlay`, `side`, `padding`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `mouseCursor` and
  /// `tapTargetSize`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.linkStyle, theme.textButtonStyle];
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      role: RawButtonRole.link,
      mouseCursor: sketchCursor(layers),
      builder: (context, states, _) {
        final layered = RawStyleOf(layers, states);
        final off = states.contains(WidgetState.disabled);
        final focused = states.contains(WidgetState.focused);
        final ink =
            layered.foregroundColor ?? (off ? c.disabledText : c.accent);
        final pen = layered.side;
        final wash =
            layered.overlayColor?.resolve(states) ??
            (off
                ? null
                : states.contains(WidgetState.pressed)
                ? c.pressOverlay
                : states.contains(WidgetState.hovered)
                ? c.hoverOverlay
                : null);
        final face = ColoredBox(
          color: wash ?? const Color(0x00000000),
          child: Padding(
            padding: sketchPadding(
              layered,
              context,
              const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
            ),
            child: SketchScribble(
              shown: focused,
              seed: sketchSeed('link${sketchStringOf(label)}'),
              // Underlined by hand: one pencil stroke under the words.
              child: CustomPaint(
                foregroundPainter: off || focused
                    ? null
                    : _UnderlinePainter(
                        color: pen?.style == BorderStyle.none
                            ? const Color(0x00000000)
                            : pen?.color ?? layered.sideColor ?? ink,
                        width: pen?.width ?? 1.2,
                        seed: sketchSeed('link${sketchStringOf(label)}'),
                        roughness: theme.effects.line,
                      ),
                child: sketchSlotText(
                  label,
                  style: theme.textTheme.body
                      .copyWith(color: ink)
                      .merge(layered.textStyle),
                ),
              ),
            ),
          ),
        );
        return layered.tapTargetSize == null
            ? RawTapTargetPadding(child: face)
            : sketchTarget(layered, face);
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', sketchStringOf(label)))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      );
  }
}

// A link's underline: one stroke a little under the words' baseline,
// running a hair past each end.
class _UnderlinePainter extends CustomPainter {
  const _UnderlinePainter({
    required this.color,
    required this.seed,
    required this.roughness,
    this.width = 1.2,
  });

  final Color color;
  final int seed;
  final double roughness;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height - math.max(2.0, size.height * 0.14);
    final p = Path();
    SketchPencil.stroke(
      p,
      SketchRandom(seed ^ 0x756c),
      Offset(0.5, y),
      Offset(size.width - 0.5, y + 0.4 * roughness),
      1.2 * roughness,
      1.2 * roughness,
    );
    canvas.drawPath(
      p,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_UnderlinePainter old) =>
      old.color != color ||
      old.seed != seed ||
      old.roughness != roughness ||
      old.width != width;
}

/// A key's cap that names a key on the keyboard (⌘, K, Esc), as a shortcut
/// is written beside a menu row or in help: a small pencil box, its figure
/// in print, a heavier line along its foot.
///
/// ```dart
/// const Row(children: [SketchKbd(Text('⌘')), SizedBox(width: 4), SketchKbd(Text('K'))])
/// ```
///
/// {@category Forms}
class SketchKbd extends StatelessWidget {
  /// A cap reading [label].
  const SketchKbd(this.label, {super.key, this.semanticLabel, this.style});

  /// What is printed on the cap (a [Text] takes the small reading hand
  /// with tabular figures).
  final Widget label;

  /// What a screen reader says for it; null, [label].
  final String? semanticLabel;

  /// Overrides, over [SketchThemeData.kbdStyle]: the cap's paper
  /// ([RawStyle.backgroundColor]), its line and the heavier one along its foot
  /// ([RawStyle.side], else [RawStyle.sideColor]), its outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners]), [RawStyle.shadows], its
  /// space ([RawStyle.padding]), its size (26 square at least of its own)
  /// and its figure ([RawStyle.foregroundColor], [RawStyle.textStyle]).
  /// `overlay` doesn't apply: a cap only names a key.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `shadows`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = sketchStringOf(label);
    final layered = RawStyleOf([style, theme.kbdStyle], const {});
    final side = layered.side;
    return Semantics(
      label: semanticLabel ?? words,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: sketchConstraints(layered, minWidth: 26, minHeight: 26),
        child: SketchRule(
          color: side?.style == BorderStyle.none
              ? const Color(0x00000000)
              : side?.color ?? layered.sideColor ?? c.pencil,
          width: 2.2,
          seed: sketchSeed('kbd$words'),
          child: SketchFrame(
            seed: sketchSeed('cap$words'),
            decoration: sketchDecoration(
              theme,
              layered,
              SketchDecoration(
                fill: c.surface,
                edge: c.pencil,
                stroke: 1.2,
                wobbleScale: 0.6,
                radii: theme.radiiFor(
                  const RawCorners.all(RawCorner.extraSmall),
                  const Size.square(26),
                ),
              ),
              corners: const RawCorners.all(RawCorner.extraSmall),
              size: const Size.square(26),
            ),
            child: Padding(
              padding: sketchPadding(
                layered,
                context,
                const EdgeInsets.fromLTRB(7, 3, 7, 5),
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: sketchSlotText(
                  label,
                  style: theme.textTheme.bodySmall
                      .copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      )
                      .merge(layered.textStyle)
                      .copyWith(color: layered.foregroundColor ?? c.text),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('label', sketchStringOf(label)));
  }
}
