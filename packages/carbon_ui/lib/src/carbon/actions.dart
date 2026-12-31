/// A button group, a button with a menu, a link, a key of the keyboard and a
/// toolbar.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'icons.dart';
import 'parts/field_box.dart';
import 'parts/words.dart';
import 'parts/hand_clip.dart';
import 'parts/menu.dart';
import 'parts/styled.dart';
import 'layer.dart';
import 'theme.dart';

/// A button of a [CarbonButtonGroup].
///
/// {@category Forms}
@immutable
class CarbonButtonGroupItem {
  /// A button labelled [label].
  const CarbonButtonGroupItem({
    required this.label,
    required this.onPressed,
    this.icon,
  });

  /// Its label. Where only the icon shows, it is the name for a screen reader.
  final String label;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// An icon before the label.
  final Widget? icon;
}

/// Buttons joined in one frame, for actions of the same kind. When they don't
/// fit the width, they scroll sideways.
///
/// ```dart
/// CarbonButtonGroup(items: [CarbonButtonGroupItem(label: 'Copy', onPressed: copy), CarbonButtonGroupItem(label: 'Share', onPressed: share)])
/// ```
///
/// {@category Forms}
class CarbonButtonGroup extends StatelessWidget {
  /// A group of [items].
  const CarbonButtonGroup({
    super.key,
    required this.items,
    this.iconsOnly = false,
    this.style,
  });

  /// The buttons.
  final List<CarbonButtonGroupItem> items;

  /// Whether buttons with an icon show only the icon.
  final bool iconsOnly;

  /// Its style, over [CarbonThemeData.buttonGroupStyle] and
  /// [CarbonThemeData.buttonStyle].
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`.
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

/// An action in the menu of a [CarbonSplitButton].
///
/// {@category Forms}
typedef CarbonSplitAction = RawSplitAction;

/// A button with a menu of similar actions beside it, such as "Save" with "Save
/// a copy" in the menu; Carbon's combo button.
///
/// It is a secondary button; for the main action on a screen use
/// [CarbonSplitButton.primary].
///
/// ```dart
/// CarbonSplitButton(label: const Text('Save'), onPressed: save, actions: [CarbonSplitAction(label: 'Save a copy', onPressed: saveCopy)])
/// ```
///
/// {@category Forms}
class CarbonSplitButton extends StatelessWidget {
  /// A secondary button with [actions] in its menu.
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

  /// A primary button with [actions] in its menu, for the main action on a
  /// screen.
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

  /// The label of the button, usually a [Text].
  final Widget label;

  /// The button's name for a screen reader; null uses the text of [label].
  final String? semanticLabel;

  /// Called when the button is pressed; null disables it, but not the menu.
  final VoidCallback? onPressed;

  /// The actions in the menu.
  final List<CarbonSplitAction> actions;

  /// The name of the menu's button for a screen reader; null uses a standard
  /// one.
  final String? menuLabel;

  /// Its style, over [CarbonThemeData.splitButtonStyle] and the theme's style
  /// for its kind, [CarbonThemeData.buttonStyle] or
  /// [CarbonThemeData.primaryButtonStyle]. The menu's button is
  /// [WidgetState.selected] while the menu is open; it doesn't use `padding`.
  ///
  /// Also uses `tapTargetSize`.
  final CarbonStyle? style;

  /// The menu's style, over [CarbonThemeData.menuStyle], as [CarbonMenu.style].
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
        final plane = carbonStyledDecoration(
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
        );
        final face = CarbonFrame(
          decoration: plane,
          child: ConstrainedBox(
            constraints: carbonConstraints(
              layered,
              minHeight: height,
              minWidth: least,
              maxWidth: main ? carbonRem(context, 239) : double.infinity,
            ),
            child: CarbonFocusBorder(
              shown: states.contains(WidgetState.focused),
              filled: true,
              decoration: plane,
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
                        child: carbonListArrow(
                          context,
                          open: open,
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
        focused: states.contains(WidgetState.focused),
        highlighted:
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed),
      ),
      surfaceBuilder: (context, info, items) => CarbonPanelReveal(
        animation: info.animation,
        child: ConstrainedBox(
          constraints: carbonConstraints(
            panel,
            minWidth: carbonMenuMinWidth,
            maxWidth: carbonRem(context, carbonMenuMaxWidth),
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

/// A link: text that opens something else, in a paragraph or under a form.
///
/// ```dart
/// CarbonLink(const Text('Forgot your password?'), onPressed: recover)
/// ```
///
/// {@category Forms}
class CarbonLink extends StatelessWidget {
  /// A link with the text [label].
  const CarbonLink(
    this.label, {
    super.key,
    required this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The text of the link, usually a [Text].
  final Widget label;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [CarbonThemeData.linkStyle]. `side` and `sideColor` are
  /// the line under the text, which shows while the link is hovered or pressed.
  ///
  /// Uses only `foregroundColor`, `sideColor`, `side`, `padding`, `textStyle`,
  /// `mouseCursor` and `tapTargetSize`.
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

/// A key of the keyboard, such as `K` or `Esc`, to show a shortcut.
///
/// ```dart
/// const Row(children: [CarbonKbd(Text('⌘')), SizedBox(width: 4), CarbonKbd(Text('K'))])
/// ```
///
/// {@category Forms}
class CarbonKbd extends StatelessWidget {
  /// The key [label].
  const CarbonKbd(this.label, {super.key, this.semanticLabel, this.style});

  /// The key, usually a [Text].
  final Widget label;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// Its style, over [CarbonThemeData.kbdStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize` and `overlayColor`.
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

/// A bar of icon buttons and buttons that work on the same thing, such as a
/// table.
///
/// It is one Tab stop; the arrow keys move between the buttons. From a search
/// field or a slider in it, Tab goes on to the next control. When the buttons
/// don't fit, it scrolls; with an [Expanded] or a [Spacer] among [children] it
/// keeps to its width.
///
/// ```dart
/// CarbonToolbar(semanticLabel: 'Table actions', children: [CarbonIconButton(icon: const CarbonIcon(CarbonIcons.download), semanticLabel: 'Download', onPressed: download)])
/// ```
///
/// {@category Forms}
class CarbonToolbar extends StatelessWidget {
  /// A toolbar with [children].
  const CarbonToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.style,
  });

  /// The buttons.
  final List<Widget> children;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether the buttons stand beside or below each other.
  final Axis direction;

  /// Its style. The theme has none for it.
  ///
  /// Uses only `backgroundColor` and `padding`.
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
