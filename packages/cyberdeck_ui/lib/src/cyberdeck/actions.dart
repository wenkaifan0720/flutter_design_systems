/// More buttons: [CyberdeckButtonGroup], [CyberdeckToggleGroup],
/// [CyberdeckSplitButton], [CyberdeckLink] and [CyberdeckKbd].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart';
import 'label.dart';
import 'theme.dart';

/// Buttons that belong together, in one row that wraps.
///
/// With a keyboard, Tab enters the group once and the arrow keys move in it.
/// From a search field or a slider in it, Tab goes on to the next control. An
/// icon button with `isSelected` can be on or off.
///
/// ```dart
/// CyberdeckButtonGroup(children: [CyberdeckButton(onPressed: () {}, child: const Text('Copy'))])
/// ```
class CyberdeckButtonGroup extends StatelessWidget {
  /// A group of [children].
  const CyberdeckButtonGroup({
    super.key,
    required this.children,
    this.spacing = CyberdeckSpacing.small,
    this.framed = false,
    this.semanticLabel,
    this.style,
  });

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The buttons.
  final List<Widget> children;

  /// The space between them, also between two rows.
  final double spacing;

  /// Whether there is a panel around them.
  final bool framed;

  /// The style of the panel, over [CyberdeckThemeData.buttonGroupStyle] and
  /// [CyberdeckThemeData.cardStyle]. Doesn't use `foregroundColor` and
  /// `textStyle`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final row = RawToolbar(
      semanticLabel: semanticLabel,
      child: Wrap(
        spacing: spacing,
        runSpacing: spacing,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: children,
      ),
    );
    if (!framed) return row;
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([
      style,
      theme.buttonGroupStyle,
      theme.cardStyle,
    ], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    return cyberdeckSized(
      layered,
      DecoratedBox(
        decoration: ShapeDecoration(
          color: layered.backgroundColor ?? c.surface,
          shape: cyberdeckEdged(
            border,
            layered.side,
            color: layered.sideColor ?? c.rule,
            width: theme.stroke,
          ),
        ),
        child: Padding(
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.all(CyberdeckSpacing.small),
          child: row,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(FlagProperty('framed', value: framed, ifTrue: 'framed'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// Options that can each be on or off, beside each other. How a chosen one
/// looks is in [CyberdeckThemeData.selection].
///
/// ```dart
/// CyberdeckToggleGroup<String>(options: const ['Bold', 'Italic'], selected: const {'Bold'}, onSelectionChanged: (_) {})
/// ```
class CyberdeckToggleGroup<T> extends StatelessWidget {
  /// A group of [options].
  const CyberdeckToggleGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelectionChanged,
    this.labelOf,
    this.itemBuilder,
    this.iconOf,
    this.multiSelectionEnabled = true,
    this.emptySelectionAllowed = true,
    this.semanticLabel,
    this.style,
  });

  /// The options in their order.
  final List<T> options;

  /// The options that are on.
  final Set<T> selected;

  /// Called with the options that are on; null disables all of them.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// The label of an option; null takes `value.toString()`.
  final String Function(T value)? labelOf;

  /// Builds what an option shows; null shows the [labelOf] text. A [Text] is
  /// written in capitals.
  final Widget Function(BuildContext context, T value, Set<WidgetState> states)?
  itemBuilder;

  /// The icon before the label of an option; null for none.
  final Widget? Function(T value)? iconOf;

  /// Whether several can be on at once.
  final bool multiSelectionEnabled;

  /// Whether all can be off.
  final bool emptySelectionAllowed;

  /// Semantic group name for screen readers.
  final String? semanticLabel;

  /// Its style, over [CyberdeckThemeData.segmentedButtonStyle]. Also uses
  /// `iconColor`, `overlayColor`, `iconSize`, `depth`, `shadows`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    return RawSegmentedButton<T>(
      options: options,
      selected: selected,
      onSelectionChanged: onSelectionChanged,
      multiSelectionEnabled: multiSelectionEnabled,
      emptySelectionAllowed: emptySelectionAllowed,
      labelOf: (v) => labelOf?.call(v) ?? '$v',
      semanticLabel: semanticLabel,
      layoutBuilder: (context, items) => Wrap(
        spacing: CyberdeckSpacing.small,
        runSpacing: CyberdeckSpacing.small,
        children: items,
      ),
      itemBuilder: (context, value, states) {
        final selected = states.contains(WidgetState.selected);
        final mark = cyberdeckMarkOf(theme, selected);
        final on = selected && mark == null;
        final surface = cyberdeckMarkedFill(theme, mark != null, c.surface);
        final off = states.contains(WidgetState.disabled);
        final pressed = states.contains(WidgetState.pressed);
        final hovered = states.contains(WidgetState.hovered);
        final focused = states.contains(WidgetState.focused);
        final layered = RawStyleOf([
          style,
          theme.toggleGroupStyle,
          theme.segmentedButtonStyle,
        ], states);
        final (:border, :defaultCut) = cyberdeckCut(
          theme,
          RawCorner.small,
          corners: layered.corners,
          shape: layered.shape,
          borderRadius: layered.borderRadius,
        );
        final fill = off
            ? c.disabled
            : on
            ? (pressed ? cyberdeckMix(c.fill, c.background, 0.14) : c.fill)
            : pressed
            ? Color.alphaBlend(c.text.withValues(alpha: 0.16), surface)
            : hovered
            ? Color.alphaBlend(c.text.withValues(alpha: 0.08), surface)
            : surface;
        final ink = off
            ? c.textFaint
            : on
            ? c.onFill
            : c.text;
        final edge = off
            ? c.rule
            : on
            ? c.fillEdge
            : c.edge;
        final icon = iconOf?.call(value);
        final words =
            itemBuilder?.call(context, value, states) ??
            Text(labelOf?.call(value) ?? '$value');
        final dir = Directionality.of(context);
        return RawTapTargetPadding(
          child: CyberdeckPips(
            shown: focused,
            color: c.focus,
            border: border,
            spec: CyberdeckPipSpec.cut(defaultCut),
            child: CyberdeckSurface(
              style: layered,
              fill:
                  layered.backgroundColor ??
                  cyberdeckStateFill(
                    layered,
                    states,
                    rest: on ? c.fill : surface,
                    stated: fill,
                  ),
              edge: cyberdeckStateEdge(layered, edge),
              width: layered.side?.width ?? theme.stroke * (on ? 1.5 : 1),
              foreground: layered.foregroundColor ?? ink,
              border: border,
              builder: (context, fg) => CustomPaint(
                foregroundPainter: mark,
                child: cyberdeckSized(
                  layered,
                  RawControlBox(
                    minHeight: cyberdeckGrownHeight(
                      context,
                      layered.minimumSize?.height ?? theme.controlHeight,
                    ),
                    child: Padding(
                      padding:
                          layered.padding(dir) ??
                          const EdgeInsets.symmetric(
                            horizontal: CyberdeckSpacing.medium,
                          ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (icon != null) ...[
                            IconTheme.merge(
                              data: IconThemeData(
                                size: layered.iconSize ?? 16,
                                color: layered.iconColor ?? fg,
                              ),
                              child: icon,
                            ),
                            const SizedBox(width: CyberdeckSpacing.tight),
                          ],
                          RawCapCenter(
                            capHeightFactor: theme.textTheme.typeface.capHeight,
                            child: cyberdeckText(
                              context,
                              words,
                              caps: true,
                              inherit: false,
                              style: cyberdeckTextOf(
                                cyberdeckLabelStyle(
                                  context,
                                  theme.textTheme.label.copyWith(color: fg),
                                ),
                                layered.textStyle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('options', options.length))
      ..add(IntProperty('selected', selected.length))
      ..add(
        FlagProperty(
          'multiSelectionEnabled',
          value: multiSelectionEnabled,
          ifFalse: 'singleSelection',
        ),
      );
  }
}

/// A button with an arrow beside it that opens a menu with more actions.
///
/// ```dart
/// CyberdeckSplitButton(label: const Text('Deploy'), onPressed: () {}, actions: [RawSplitAction(label: 'Deploy to staging', onPressed: () {})])
/// ```
class CyberdeckSplitButton extends StatelessWidget {
  /// A button called [label], with [actions] in its menu.
  const CyberdeckSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.semanticLabel,
    this.controller,
    this.style,
  });

  /// The label. A [Text] is written in capitals.
  final Widget label;

  /// The name for a screen reader; null reads the [label].
  final String? semanticLabel;

  /// Called when the label is pressed; null disables that side.
  final VoidCallback? onPressed;

  /// The actions in the menu.
  final List<RawSplitAction> actions;

  /// The name of the arrow for a screen reader.
  final String? menuLabel;

  /// Opens and closes the menu from outside.
  final MenuController? controller;

  /// Its style, over [CyberdeckThemeData.splitButtonStyle] and
  /// [CyberdeckThemeData.primaryButtonStyle]. The menu takes
  /// [CyberdeckThemeData.menuStyle]. Also uses `overlayColor`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final menu = RawStyleOf([theme.menuStyle], const {});
    return RawSplitButton(
      motion: RawMotion.none,
      mouseCursor: cyberdeckCursor([
        style,
        theme.splitButtonStyle,
        theme.primaryButtonStyle,
      ]),
      label: semanticLabel ?? cyberdeckSemanticLabelOf(label) ?? '',
      onPressed: onPressed,
      actions: actions,
      menuLabel: menuLabel,
      controller: controller,
      layoutBuilder: (context, main, toggle) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          main,
          const SizedBox(width: CyberdeckSpacing.tight),
          toggle,
        ],
      ),
      buttonBuilder: (context, details) {
        final RawSplitButtonDetails(:part, :states, isOpen: open) = details;
        final off = states.contains(WidgetState.disabled);
        final pressed = states.contains(WidgetState.pressed);
        final hovered = states.contains(WidgetState.hovered);
        final focused = states.contains(WidgetState.focused);
        final layered = RawStyleOf([
          style,
          theme.splitButtonStyle,
          theme.primaryButtonStyle,
        ], states);
        final (:border, :defaultCut) = cyberdeckCut(
          theme,
          RawCorner.medium,
          corners: layered.corners,
          shape: layered.shape,
          borderRadius: layered.borderRadius,
        );
        final isMain = part == RawSplitPart.main;
        final fill = off
            ? c.disabled
            : isMain
            ? (pressed
                  ? cyberdeckMix(c.fill, c.background, 0.14)
                  : hovered
                  ? cyberdeckOver(c.fill, c.text, 0.08)
                  : c.fill)
            : (open || pressed
                  ? c.fill
                  : hovered
                  ? c.text.withValues(alpha: 0.12)
                  : c.surface);
        final ink = off
            ? c.textFaint
            : (isMain || open || pressed)
            ? c.onFill
            : c.text;
        // The menu half under the pointer takes the line's ink, as a field's:
        // seen in dark mode too.
        final edge = off
            ? c.rule
            : (isMain || open || pressed)
            ? c.fillEdge
            : hovered
            ? c.line
            : c.edge;
        return RawTapTargetPadding(
          child: CyberdeckPips(
            shown: focused,
            color: c.focus,
            border: border,
            spec: CyberdeckPipSpec.cut(defaultCut),
            child: CyberdeckSurface(
              style: layered,
              fill:
                  layered.backgroundColor ??
                  cyberdeckStateFill(
                    layered,
                    states,
                    rest: isMain ? c.fill : c.surface,
                    stated: fill,
                  ),
              edge: cyberdeckStateEdge(layered, edge),
              width: layered.side?.width ?? theme.stroke * 1.5,
              foreground: layered.foregroundColor ?? ink,
              border: border,
              builder: (context, fg) => cyberdeckSized(
                layered,
                RawControlBox(
                  minHeight: cyberdeckGrownHeight(
                    context,
                    layered.minimumSize?.height ?? theme.controlHeight,
                  ),
                  child: Padding(
                    padding:
                        (isMain ? layered.padding(dir) : null) ??
                        EdgeInsets.symmetric(
                          horizontal: isMain
                              ? CyberdeckSpacing.regular
                              : CyberdeckSpacing.small,
                        ),
                    child: isMain
                        ? RawCapCenter(
                            capHeightFactor: theme.textTheme.typeface.capHeight,
                            child: cyberdeckText(
                              context,
                              label,
                              caps: true,
                              inherit: false,
                              style: cyberdeckTextOf(
                                cyberdeckLabelStyle(
                                  context,
                                  theme.textTheme.label.copyWith(color: fg),
                                ),
                                layered.textStyle,
                              ),
                            ),
                          )
                        : cyberdeckGlyph(
                            context,
                            open ? RawGlyph.collapse : RawGlyph.dropdown,
                            size: layered.iconSize ?? 18,
                            color: fg,
                          ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      surfaceBuilder: (context, info, items) {
        final border = cyberdeckBorder(
          theme,
          RawCorner.medium,
          corners: menu.corners,
          shape: menu.shape,
          borderRadius: menu.borderRadius,
        );
        // 180 to 320 wide by default; a menu style's minimum width widens
        // both.
        final least = menu.minimumSize?.width ?? 180;
        return ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: least,
            maxWidth: info.maxSize.width.clamp(least, least + 140),
            maxHeight: info.maxSize.height,
          ),
          child: cyberdeckRowsPanel(
            context,
            color: menu.backgroundColor ?? c.raised,
            shape: cyberdeckEdged(
              border,
              menu.side,
              color: menu.sideColor ?? c.fillEdge,
              width: theme.stroke * 1.5,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                vertical: CyberdeckSpacing.tight,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: items,
              ),
            ),
          ),
        );
      },
      itemBuilder: (context, action, states) {
        final off = states.contains(WidgetState.disabled);
        final active =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused) ||
            states.contains(WidgetState.pressed);
        final fill = active && !off ? c.fill : c.raised;
        final ink = off
            ? c.textFaint
            : active
            ? c.onFill
            : c.text;
        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: ColoredBox(
            color: fill,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CyberdeckSpacing.regular,
                vertical: CyberdeckSpacing.small,
              ),
              child: Row(
                children: [
                  if (cyberdeckIconColumn(action.leading, [
                        for (final other in actions) other.leading,
                      ])
                      case final icon?) ...[
                    IconTheme.merge(
                      data: IconThemeData(size: 16, color: ink),
                      child: icon,
                    ),
                    const SizedBox(width: CyberdeckSpacing.small),
                  ],
                  Expanded(
                    child: cyberdeckEntryLabel(
                      action.label,
                      action.labelWidget,
                      style: theme.textTheme.body.copyWith(color: ink),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(IntProperty('actions', actions.length));
  }
}

/// An underlined link, in a text or alone.
///
/// ```dart
/// CyberdeckLink(label: const Text('Documentation'), onPressed: () {})
/// ```
class CyberdeckLink extends StatelessWidget {
  /// A link called [label].
  const CyberdeckLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// The label. A [Text] is underlined, in the style of body text.
  final Widget label;

  /// The name for a screen reader; null reads the [label].
  final String? semanticLabel;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// The icon after the label.
  final Widget? icon;

  /// Its style, over [CyberdeckThemeData.linkStyle] and
  /// [CyberdeckThemeData.textButtonStyle]. Doesn't use `sideColor`. Also uses
  /// `iconColor`, `overlayColor`, `iconSize` and `mouseCursor`.
  final CyberdeckStyle? style;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    // Set in a paragraph (a WidgetSpan), it is a run of its words: the paragraph scales it with the reader's text size,
    // and it stands no taller than the line, where a target of its own would open a gap.
    final inLine =
        context.findAncestorRenderObjectOfType<RenderParagraph>() != null;
    final link = cyberdeckSized(
      RawStyleOf([style, theme.linkStyle, theme.textButtonStyle], const {}),
      RawButton(
        mouseCursor: cyberdeckCursor([
          style,
          theme.linkStyle,
          theme.textButtonStyle,
        ]),
        onPressed: onPressed,
        focusNode: focusNode,
        autofocus: autofocus,
        role: RawButtonRole.link,
        semanticLabel: semanticLabel ?? cyberdeckSemanticLabelOf(label),
        builder: (context, states, _) {
          final off = states.contains(WidgetState.disabled);
          final pressed = states.contains(WidgetState.pressed);
          final hovered = states.contains(WidgetState.hovered);
          final focused = states.contains(WidgetState.focused);
          final layered = RawStyleOf([
            style,
            theme.linkStyle,
            theme.textButtonStyle,
          ], states);
          final border = cyberdeckBorder(
            theme,
            RawCorner.extraSmall,
            corners: layered.corners,
            shape: layered.shape,
            borderRadius: layered.borderRadius,
          );
          final ink = off
              ? c.textFaint
              : pressed
              ? c.onFill
              : (layered.foregroundColor ?? c.lineText);
          final fill = pressed
              ? c.fill
              : hovered
              ? c.text.withValues(alpha: 0.08)
              : c.background.withValues(alpha: 0);
          final words = CyberdeckPips(
            shown: focused,
            color: c.focus,
            border: border,
            spec: const CyberdeckPipSpec.cut(4),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color:
                    layered.backgroundColor ??
                    cyberdeckStateFill(
                      layered,
                      states,
                      rest: c.background.withValues(alpha: 0),
                      stated: fill,
                    ),
                shape: cyberdeckAppBorder(border, layered, theme.stroke),
              ),
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    (inLine
                        ? EdgeInsets.zero
                        : const EdgeInsets.symmetric(
                            horizontal: CyberdeckSpacing.tight,
                            vertical: CyberdeckSpacing.tight,
                          )),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: cyberdeckText(
                        context,
                        label,
                        style: cyberdeckTextOf(
                          theme.textTheme.body.copyWith(
                            color: ink,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                            decorationColor: ink,
                          ),
                          layered.textStyle,
                        ),
                      ),
                    ),
                    if (icon case final glyph?) ...[
                      const SizedBox(width: CyberdeckSpacing.tight),
                      IconTheme.merge(
                        data: IconThemeData(
                          size: layered.iconSize ?? 15,
                          color: layered.iconColor ?? ink,
                        ),
                        child: glyph,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
          return inLine ? words : RawTapTargetPadding(child: words);
        },
      ),
    );
    return inLine ? MediaQuery.withNoTextScaling(child: link) : link;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Widget>('label', label));
  }
}

/// Keys of a keyboard, for showing a shortcut.
///
/// ```dart
/// const CyberdeckKbd(keys: ['Ctrl', 'K'])
/// ```
class CyberdeckKbd extends StatelessWidget {
  /// The keys [keys] beside each other.
  const CyberdeckKbd({super.key, required this.keys, this.style});

  /// The names of the keys, such as `['Ctrl', 'K']`.
  final List<String> keys;

  /// Its style, over [CyberdeckThemeData.kbdStyle] and
  /// [CyberdeckThemeData.tagStyle]. Doesn't use `minimumSize`, `maximumSize`
  /// and `fixedSize`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([
      style,
      theme.kbdStyle,
      theme.tagStyle,
    ], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.extraSmall,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    return Semantics(
      label: keys.join(' + '),
      child: ExcludeSemantics(
        child: Wrap(
          spacing: CyberdeckSpacing.tight,
          runSpacing: CyberdeckSpacing.tight,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final key in keys)
              DecoratedBox(
                decoration: ShapeDecoration(
                  color: layered.backgroundColor ?? c.well,
                  shape: cyberdeckEdged(
                    border,
                    layered.side,
                    color: layered.sideColor ?? c.edge,
                    width: theme.stroke,
                  ),
                ),
                child: Padding(
                  padding:
                      layered.padding(Directionality.of(context)) ??
                      const EdgeInsets.symmetric(
                        horizontal: CyberdeckSpacing.small,
                        vertical: CyberdeckSpacing.tight,
                      ),
                  child: Text(
                    theme.textTheme.lettering.capitals
                        ? key.toUpperCase()
                        : key,
                    style: cyberdeckTextOf(
                      theme.textTheme.mono.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: layered.foregroundColor ?? c.text,
                      ),
                      layered.textStyle,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<String>('keys', keys));
  }
}
