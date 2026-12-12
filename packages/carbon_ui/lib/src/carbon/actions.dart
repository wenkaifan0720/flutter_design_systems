/// Carbon's other actions: keys drawn side by side in one box (a button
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
import 'layer.dart';
import 'theme.dart';

/// One key of a [CarbonButtonGroup].
///
/// {@category Forms}
@immutable
class CarbonButtonGroupItem {
  /// A key reading [label] that does [onPressed]; null turns it off.
  const CarbonButtonGroupItem({
    required this.label,
    required this.onPressed,
    this.icon,
  });

  /// Its text; with [CarbonButtonGroup.iconsOnly], its name to a screen
  /// reader.
  final String label;

  /// What a press does; null turns it off.
  final VoidCallback? onPressed;

  /// A glyph before its text.
  final Widget? icon;
}

/// Keys side by side on one tonal plane: a toolbar. Each key tints under
/// a pointer and shows the focus rule under its text after a key on its
/// own. Keys too wide for the row scroll along it.
///
/// ```dart
/// CarbonButtonGroup(items: [CarbonButtonGroupItem(label: 'Copy', onPressed: copy), CarbonButtonGroupItem(label: 'Share', onPressed: share)])
/// ```
///
/// {@category Forms}
class CarbonButtonGroup extends StatelessWidget {
  /// A box of [items].
  const CarbonButtonGroup({
    super.key,
    required this.items,
    this.iconsOnly = false,
    this.style,
  });

  /// The keys, in order.
  final List<CarbonButtonGroupItem> items;

  /// Whether the keys show their glyphs alone (each item needs an icon).
  final bool iconsOnly;

  /// Overrides, over [CarbonThemeData.buttonGroupStyle] (then
  /// [CarbonThemeData.buttonStyle]): the plane's fill ([RawStyle.backgroundColor]), its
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
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.buttonGroupStyle, theme.buttonStyle];
    final layered = RawStyleOf(layers, const {});
    final height = carbonGrownHeight(context, theme.controlHeight);
    final box = Size(160, height);
    final ink = carbonStyledDecoration(
      theme,
      layered,
      CarbonDecoration(
        radii: theme.radiiFor(const RawCorners.all(RawCorner.small), box),
      ),
      corners: const RawCorners.all(RawCorner.small),
      size: box,
    );
    final side = layered.side;
    final rule = side?.style == BorderStyle.none
        ? const Color(0x00000000)
        : side?.color ?? layered.sideColor ?? c.borderStrong01;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: CarbonFrame(
        decoration: ink,
        child: Padding(
          padding: EdgeInsets.all(ink.stroke / 2 + 1),
          child: CarbonClip(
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
                          child: CarbonRule(
                            color: rule,
                            width: 1,
                            side: CarbonSide.start,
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

  final CarbonButtonGroupItem item;
  final bool iconOnly;
  final double height;
  final List<RawStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: item.onPressed,
      semanticLabel: iconOnly ? item.label : null,
      excludeSemantics: iconOnly,
      mouseCursor: carbonCursor(layers),
      builder: (context, states, _) {
        final layered = RawStyleOf(layers, states);
        final off = states.contains(WidgetState.disabled);
        final ink =
            layered.foregroundColor ?? (off ? c.textDisabled : c.textPrimary);
        final glyph = off ? ink : layered.iconColor ?? ink;
        final wash =
            layered.overlayColor?.resolve(states) ??
            (off
                ? null
                : states.contains(WidgetState.pressed)
                ? c.backgroundActive
                : states.contains(WidgetState.hovered)
                ? c.backgroundHover
                : null);
        final key = ConstrainedBox(
          constraints: carbonConstraints(
            layered,
            minHeight: height - 4,
            minWidth: iconOnly ? 40 : 56,
          ),
          child: ColoredBox(
            color: wash ?? const Color(0x00000000),
            child: Padding(
              padding: carbonPadding(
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
                child: CarbonFocusBorder(
                  shown: states.contains(WidgetState.focused),
                  child: iconOnly
                      ? carbonIconAt(
                          item.icon!,
                          size: layered.iconSize ?? 20,
                          color: glyph,
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (item.icon != null) ...[
                              carbonIconAt(
                                item.icon!,
                                size: layered.iconSize ?? 18,
                                color: glyph,
                              ),
                              const SizedBox(width: CarbonSpacing.spacing03),
                            ],
                            RawCapCenter(
                              capHeightFactor:
                                  theme.textTheme.textCapHeightFactor,
                              child: Text(
                                item.label,
                                maxLines: 1,
                                style: theme.textTheme.bodyCompact01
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
            : carbonTarget(layered, key);
      },
    );
  }
}

/// One action in a [CarbonSplitButton]'s menu.
///
/// {@category Forms}
typedef CarbonSplitAction = RawSplitAction;

/// Carbon's combo button: the main action and, a pixel apart, a square
/// key with a chevron that opens the other actions in a menu. Each part
/// takes Carbon's button tokens for its state and shows its focus on its
/// own. The default wears the secondary button's colours, as
/// [CarbonButton]; [CarbonSplitButton.primary], Carbon's own, the primary's.
///
/// ```dart
/// CarbonSplitButton(label: const Text('Save'), onPressed: save, actions: [CarbonSplitAction(label: 'Save a copy', onPressed: saveCopy)])
/// ```
///
/// {@category Forms}
class CarbonSplitButton extends StatelessWidget {
  /// A split key in the secondary button's colours.
  const CarbonSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.semanticLabel,
    this.style,
    this.menuStyle,
  }) : _primary = false;

  /// The screen's main action, filled with the text colour.
  const CarbonSplitButton.primary({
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

  /// The main action's words, on one line (a [Text] takes the label
  /// style).
  final Widget label;

  /// The main action's name to a screen reader; null: [label]'s words.
  final String? semanticLabel;

  /// The main action; null turns the main part off (the menu stays).
  final VoidCallback? onPressed;

  /// The menu's actions.
  final List<CarbonSplitAction> actions;

  /// The menu part's name to a screen reader.
  final String? menuLabel;

  /// Overrides, over [CarbonThemeData.splitButtonStyle] (then the theme's
  /// style for its kind, [CarbonThemeData.buttonStyle] or
  /// [CarbonThemeData.primaryButtonStyle]): each part's fill
  /// ([RawStyle.backgroundColor]), its line ([RawStyle.side], else [RawStyle.sideColor]),
  /// its outline ([RawStyle.shape],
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
  final CarbonStyle? style;

  /// Overrides for the menu it opens, over [CarbonThemeData.menuStyle], as
  /// [CarbonMenu.style] reads them.
  final CarbonStyle? menuStyle;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final themed = _primary ? theme.primaryButtonStyle : theme.buttonStyle;
    final layers = [style, theme.splitButtonStyle, themed];
    final menu = [menuStyle, theme.menuStyle];
    final panel = RawStyleOf(menu, const {});
    final height = carbonGrownHeight(context, theme.controlHeight);
    final said = carbonTextOf(label);
    return RawSplitButton(
      label: semanticLabel ?? said ?? '',
      onPressed: onPressed,
      actions: actions,
      menuLabel: menuLabel,
      minimumSize: Size(height, height),
      // Carbon's combo button: two keys a pixel apart (`column-gap: 1px`).
      layoutBuilder: (context, main, toggle) => IntrinsicHeight(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [main, const SizedBox(width: 1), toggle],
        ),
      ),
      buttonBuilder: (context, details) {
        final RawSplitButtonDetails(:part, :states, isOpen: open) = details;
        final main = part == RawSplitPart.main;
        final given = {...states, if (!main && open) WidgetState.selected};
        final layered = RawStyleOf(layers, given);
        final off = states.contains(WidgetState.disabled);
        final pressed = states.contains(WidgetState.pressed) || (!main && open);
        final hovered = states.contains(WidgetState.hovered);
        // The kind's button tokens: secondary, as [CarbonButton]; primary,
        // as Carbon's combo button.
        final fill = off
            ? c.buttonDisabled
            : _primary
            ? (pressed
                  ? c.buttonPrimaryActive
                  : hovered
                  ? c.buttonPrimaryHover
                  : c.buttonPrimary)
            : (pressed
                  ? c.buttonSecondaryActive
                  : hovered
                  ? c.buttonSecondaryHover
                  : c.buttonSecondary);
        final ink = off
            ? c.textOnColorDisabled
            : layered.foregroundColor ?? c.textOnColor;
        // The action at least 10rem less the gap and the toggle, at most
        // 239 (`.cds--combo-button__primary-action`); the toggle square.
        final least = main ? 160 - 1 - height : height;
        final size = Size(least, height);
        final face = CarbonFrame(
          decoration: carbonStyledDecoration(
            theme,
            layered,
            CarbonDecoration(
              fill: fill,
              edge: fill,
              stroke: theme.stroke,
              radii: theme.radiiFor(const RawCorners.all(RawCorner.none), size),
            ),
            corners: const RawCorners.all(RawCorner.none),
            size: size,
          ),
          child: ConstrainedBox(
            constraints: carbonConstraints(
              layered,
              minHeight: height,
              minWidth: least,
              maxWidth: main ? 239 : double.infinity,
            ),
            child: CarbonFocusBorder(
              shown: states.contains(WidgetState.focused),
              filled: true,
              child: ColoredBox(
                color:
                    layered.overlayColor?.resolve(given) ??
                    const Color(0x00000000),
                child: main
                    ? Padding(
                        // Carbon's button room, 15 before the words and 63
                        // after, and its 1 px border.
                        padding: carbonPadding(
                          layered,
                          context,
                          const EdgeInsetsDirectional.only(start: 16, end: 64),
                        ),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          widthFactor: 1,
                          child: RawCapCenter(
                            capHeightFactor:
                                theme.textTheme.textCapHeightFactor,
                            child: carbonText(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyCompact01
                                  .copyWith(color: ink)
                                  .merge(layered.textStyle),
                            ),
                          ),
                        ),
                      )
                    : Center(
                        child: AnimatedRotation(
                          turns: open ? 0.5 : 0,
                          duration: rawReduceMotionOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 110),
                          child: carbonGlyph(
                            context,
                            RawGlyph.dropdown,
                            size: layered.iconSize ?? 16,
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
            : carbonTarget(layered, face);
      },
      itemBuilder: (context, action, states) => CarbonMenuRow(
        styles: menu,
        label: action.label,
        enabled: !states.contains(WidgetState.disabled),
        highlighted:
            states.contains(WidgetState.focused) ||
            states.contains(WidgetState.hovered),
      ),
      surfaceBuilder: (context, info, items) => CarbonPanelReveal(
        animation: info.animation,
        child: ConstrainedBox(
          constraints: carbonConstraints(
            panel,
            minWidth: carbonMenuMinWidth,
            maxWidth: carbonMenuMaxWidth,
          ),
          child: IntrinsicWidth(
            child: CarbonPanel(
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
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', carbonTextOf(label)))
      ..add(FlagProperty('primary', value: _primary, ifTrue: 'primary'))
      ..add(IntProperty('actions', actions.length));
  }
}

/// A link: words in the accent with a line under them, for a way somewhere
/// else in running words or under a form. A pointer tints them; after a
/// key the focus rule runs under them in place of the line.
///
/// ```dart
/// CarbonLink(const Text('Forgot your password?'), onPressed: recover)
/// ```
///
/// {@category Forms}
class CarbonLink extends StatelessWidget {
  /// A link reading [label] that does [onPressed]; null turns it off.
  const CarbonLink(
    this.label, {
    super.key,
    required this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The text (a [Text] takes the body hand in the link's text colour).
  final Widget label;

  /// What a press does; null turns it off.
  final VoidCallback? onPressed;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Overrides, over [CarbonThemeData.linkStyle], for its state: its text
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]), the line under
  /// them ([RawStyle.side], else [RawStyle.sideColor]; a text colour of its
  /// own), its overlay ([RawStyle.overlayColor]), its space ([RawStyle.padding]),
  /// its target ([RawStyle.tapTargetSize]) and its pointer
  /// ([RawStyle.mouseCursor]). `fill`, `shape`, `borderRadius`,
  /// `corners` and `shadows` don't apply: a link is words in running text.
  ///
  /// Reads only `foreground`, `edge`, `overlay`, `side`, `padding`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `mouseCursor` and
  /// `tapTargetSize`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.linkStyle];
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      role: RawButtonRole.link,
      mouseCursor: carbonCursor(layers),
      builder: (context, states, _) {
        final layered = RawStyleOf(layers, states);
        final off = states.contains(WidgetState.disabled);
        final focused = states.contains(WidgetState.focused);
        final pressed = states.contains(WidgetState.pressed);
        final hovered = states.contains(WidgetState.hovered);
        // Carbon's standalone link: `link-primary`, `link-primary-hover`
        // and underlined under a pointer, `text-primary` and underlined
        // while pressed; a 1 px `focus` outline on the keyboard.
        final ink =
            layered.foregroundColor ??
            (off
                ? c.textDisabled
                : pressed
                ? c.textPrimary
                : hovered
                ? c.linkPrimaryHover
                : c.linkPrimary);
        final pen = layered.side;
        final underlined = !off && (hovered || pressed);
        final face = CarbonFocusBorder(
          shown: focused,
          width: 1,
          child: Padding(
            padding: carbonPadding(layered, context, EdgeInsets.zero),
            child: CustomPaint(
              foregroundPainter: underlined
                  ? _UnderlinePainter(
                      color: pen?.style == BorderStyle.none
                          ? const Color(0x00000000)
                          : pen?.color ?? layered.sideColor ?? ink,
                      width: pen?.width ?? 1,
                    )
                  : null,
              child: carbonText(
                label,
                style: theme.textTheme.bodyCompact01
                    .copyWith(color: ink)
                    .merge(layered.textStyle),
              ),
            ),
          ),
        );
        return layered.tapTargetSize == null
            ? RawTapTargetPadding(child: face)
            : carbonTarget(layered, face);
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', carbonTextOf(label)))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      );
  }
}

// A link's underline: a rule a little under the words' baseline.
class _UnderlinePainter extends CustomPainter {
  const _UnderlinePainter({required this.color, this.width = 1});

  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height - math.max(2.0, size.height * 0.14);
    canvas.drawRect(
      Rect.fromLTWH(0, y - width / 2, size.width, width),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_UnderlinePainter old) =>
      old.color != color || old.width != width;
}

/// A key's cap that names a key on the keyboard (⌘, K, Esc), as a shortcut
/// is written beside a menu row or in help: a small square on the next
/// plane up, a hairline round it, its figure in the label type.
///
/// ```dart
/// const Row(children: [CarbonKbd(Text('⌘')), SizedBox(width: 4), CarbonKbd(Text('K'))])
/// ```
///
/// {@category Forms}
class CarbonKbd extends StatelessWidget {
  /// A cap reading [label].
  const CarbonKbd(this.label, {super.key, this.semanticLabel, this.style});

  /// What is printed on the cap (a [Text] takes the small reading hand
  /// with tabular figures).
  final Widget label;

  /// What a screen reader says for it; null, [label].
  final String? semanticLabel;

  /// Overrides, over [CarbonThemeData.kbdStyle]: the cap's fill
  /// ([RawStyle.backgroundColor]), its line
  /// ([RawStyle.side], else [RawStyle.sideColor]), its outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners]), [RawStyle.shadows], its
  /// space ([RawStyle.padding]), its size (26 square at least of its own)
  /// and its figure ([RawStyle.foregroundColor], [RawStyle.textStyle]).
  /// `overlay` doesn't apply: a cap only names a key.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `shadows`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final words = carbonTextOf(label);
    final layered = RawStyleOf([style, theme.kbdStyle], const {});
    final side = layered.side;
    return Semantics(
      label: semanticLabel ?? words,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: carbonConstraints(layered, minWidth: 26, minHeight: 26),
        child: CarbonRule(
          color: side?.style == BorderStyle.none
              ? const Color(0x00000000)
              : side?.color ?? layered.sideColor ?? c.borderStrong01,
          width: 2.2,
          child: CarbonFrame(
            decoration: carbonStyledDecoration(
              theme,
              layered,
              CarbonDecoration(
                fill: CarbonLayer.nextOf(context),
                edge: c.borderSubtle01,
                radii: theme.radiiFor(
                  const RawCorners.all(RawCorner.extraSmall),
                  const Size.square(26),
                ),
              ),
              corners: const RawCorners.all(RawCorner.extraSmall),
              size: const Size.square(26),
            ),
            child: Padding(
              padding: carbonPadding(
                layered,
                context,
                const EdgeInsets.fromLTRB(7, 3, 7, 5),
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: carbonText(
                  label,
                  style: theme.textTheme.helperText01
                      .copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      )
                      .merge(layered.textStyle)
                      .copyWith(
                        color: layered.foregroundColor ?? c.textPrimary,
                      ),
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
    properties.add(StringProperty('label', carbonTextOf(label)));
  }
}

/// Carbon's toolbar (the `.cds--table-toolbar` strip): its [children],
/// usually ghost [CarbonIconButton]s and a button or two, side by side on
/// the next layer up (`layer-01` on the background), with no gaps between
/// them; along a column with [direction] [Axis.vertical]. Where they don't
/// fit, the strip scrolls; one with an [Expanded] or a [Spacer] keeps to its
/// room.
///
/// The strip is one Tab stop: Tab enters on the control last used, else the
/// first, and the next Tab leaves. Left and Right (Up and Down down a
/// column) move between the controls, round the ends, mirrored right to
/// left; Home and End go to the first and the last. Controls that are off
/// are passed over. A screen reader hears a group named [semanticLabel].
///
/// ```dart
/// CarbonToolbar(semanticLabel: 'Table actions', children: [CarbonIconButton(icon: const CarbonIcon(CarbonIcons.download), semanticLabel: 'Download', onPressed: download)])
/// ```
///
/// {@category Forms}
class CarbonToolbar extends StatelessWidget {
  /// A toolbar of [children].
  const CarbonToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.style,
  });

  /// Its controls, in order.
  final List<Widget> children;

  /// What a screen reader calls the toolbar.
  final String? semanticLabel;

  /// Along a row (the default) or down a column.
  final Axis direction;

  /// The strip's fill ([RawStyle.backgroundColor]) and its space
  /// ([RawStyle.padding]).
  ///
  /// Reads only `fill` and `padding`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final layered = RawStyleOf([style], const {});
    final room = layered.padding(Directionality.of(context));
    Widget strip = Flex(
      direction: direction,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: children,
    );
    if (room != null) strip = Padding(padding: room, child: strip);
    // A control that takes the room left over keeps them all in view.
    if (!children.any((child) => child is Flexible || child is Spacer)) {
      // No scrollbar over the controls, as over a strip of tabs.
      strip = ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: SingleChildScrollView(scrollDirection: direction, child: strip),
      );
    }
    return RawToolbar(
      orientation: direction,
      semanticLabel: semanticLabel,
      child: ColoredBox(
        color: layered.backgroundColor ?? CarbonLayer.nextOf(context),
        child: CarbonLayer.above(context, child: strip),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<Axis>(
          'direction',
          direction,
          defaultValue: Axis.horizontal,
        ),
      );
  }
}
