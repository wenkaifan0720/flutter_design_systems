/// Cyberdeck's action controls beyond plain buttons: [CyberdeckButtonGroup],
/// [CyberdeckToggleGroup], [CyberdeckSplitButton], [CyberdeckLink], and
/// [CyberdeckKbd].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart';
import 'label.dart';
import 'theme.dart';

/// A horizontal or wrapping toolbar of related Cyberdeck actions, framed on
/// a quiet cut bar when [framed]. Reads [CyberdeckThemeData.buttonGroupStyle]
/// and [CyberdeckThemeData.cardStyle].
///
/// It is one Tab stop: Tab enters on the control last used, else the first,
/// and the next Tab leaves. Left and Right move between the controls, round
/// the ends, mirrored right to left; Home and End go to the first and the
/// last; controls that are off are passed over. A screen reader hears one
/// toolbar named by [semanticLabel]. An icon button's `isSelected` makes a
/// toggle (bold, italic).
///
/// ```dart
/// CyberdeckButtonGroup(children: [CyberdeckButton(onPressed: () {}, child: const Text('Copy'))])
/// ```
class CyberdeckButtonGroup extends StatelessWidget {
  /// A toolbar holding [children].
  const CyberdeckButtonGroup({
    super.key,
    required this.children,
    this.spacing = CyberdeckSpacing.small,
    this.framed = false,
    this.semanticLabel,
    this.style,
  });

  /// What a screen reader calls the toolbar.
  final String? semanticLabel;

  /// The action controls in the group.
  final List<Widget> children;

  /// Horizontal and vertical gap between controls.
  final double spacing;

  /// Whether to wrap the strip in a flat cut tray.
  final bool framed;

  /// Overrides for the optional tray, over
  /// [CyberdeckThemeData.buttonGroupStyle] and [CyberdeckThemeData.cardStyle].
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize` and `fixedSize`.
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

/// A multi- or single-select group of flat cut toggle buttons on ui_core's
/// [RawSegmentedButton]. Chosen options are marked as
/// [CyberdeckThemeData.selection] says (inverted into the fill text colour by
/// default); keyboard focus draws corner pips on the active option. Reads
/// [CyberdeckThemeData.toggleGroupStyle] and
/// [CyberdeckThemeData.segmentedButtonStyle].
///
/// ```dart
/// CyberdeckToggleGroup<String>(options: const ['Bold', 'Italic'], selected: const {'Bold'}, onSelectionChanged: (_) {})
/// ```
class CyberdeckToggleGroup<T> extends StatelessWidget {
  /// A toggle group over [options].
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

  /// The toggleable values, in display order.
  final List<T> options;

  /// The currently selected values.
  final Set<T> selected;

  /// Called with the updated selection; null disables the group.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Each option's words, for a screen reader and, without [itemBuilder], on
  /// the option; defaults to `value.toString()`.
  final String Function(T value)? labelOf;

  /// Builds an option's content in its states; a [Text] of [labelOf]'s words
  /// when null. A [Text] is set in the label's capitals.
  final Widget Function(BuildContext context, T value, Set<WidgetState> states)?
  itemBuilder;

  /// An option's leading icon, any widget, sized and coloured by the option's
  /// `IconTheme`; null for none.
  final Widget? Function(T value)? iconOf;

  /// Whether multiple options may be selected at once.
  final bool multiSelectionEnabled;

  /// Whether all options may be deselected.
  final bool emptySelectionAllowed;

  /// Semantic group name for screen readers.
  final String? semanticLabel;

  /// Overrides, over [CyberdeckThemeData.segmentedButtonStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows`,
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

/// A split action button built on ui_core's [RawSplitButton]: a primary
/// chamfered action paired with an adjacent menu trigger opening secondary
/// actions in a cut menu panel. Reads [CyberdeckThemeData.splitButtonStyle],
/// [CyberdeckThemeData.primaryButtonStyle] and [CyberdeckThemeData.menuStyle].
///
/// ```dart
/// CyberdeckSplitButton(label: const Text('Deploy'), onPressed: () {}, actions: [RawSplitAction(label: 'Deploy to staging', onPressed: () {})])
/// ```
class CyberdeckSplitButton extends StatelessWidget {
  /// A split button with primary [label]/[onPressed] and dropdown [actions].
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

  /// Primary action label: a [Text] is set in the label's capitals; any
  /// other widget is laid out as given.
  final Widget label;

  /// What a screen reader says for the primary half: [label]'s words when
  /// null.
  final String? semanticLabel;

  /// Called when the primary half is pressed; null disables it.
  final VoidCallback? onPressed;

  /// Secondary menu actions opened by the chevron half.
  final List<RawSplitAction> actions;

  /// Semantic label for the menu button.
  final String? menuLabel;

  /// Optional controller for opening/closing the menu programmatically.
  final MenuController? controller;

  /// Overrides for both halves, over [CyberdeckThemeData.splitButtonStyle]
  /// and [CyberdeckThemeData.primaryButtonStyle]. The menu panel reads
  /// [CyberdeckThemeData.menuStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`, `depth`, `shadows`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final menu = RawStyleOf([theme.menuStyle], const {});
    return RawSplitButton(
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
        // seen at night too.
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
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: menu.backgroundColor ?? c.raised,
              shape: cyberdeckEdged(
                border,
                menu.side,
                color: menu.sideColor ?? c.fillEdge,
                width: theme.stroke * 1.5,
              ),
            ),
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: border, textDirection: dir),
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
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: cyberdeckEntryLabel(
                  action.label,
                  action.labelWidget,
                  style: theme.textTheme.body.copyWith(color: ink),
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
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(IntProperty('actions', actions.length));
  }
}

/// An inline action link in Cyberdeck's high-contrast [CyberdeckColors.lineText]
/// with a crisp 1 px underline and keyboard-only corner focus pips. Reads
/// [CyberdeckThemeData.linkStyle] and [CyberdeckThemeData.textButtonStyle].
///
/// ```dart
/// CyberdeckLink(label: const Text('Documentation'), onPressed: () {})
/// ```
class CyberdeckLink extends StatelessWidget {
  /// A link reading [label].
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

  /// Visible link words: a [Text] is set in the body style, underlined; any
  /// other widget is laid out as given.
  final Widget label;

  /// What a screen reader says: [label]'s words when null.
  final String? semanticLabel;

  /// Called when activated; null disables the link.
  final VoidCallback? onPressed;

  /// A trailing icon, any widget, sized and coloured as the link's words.
  final Widget? icon;

  /// Overrides, over [CyberdeckThemeData.linkStyle] and
  /// [CyberdeckThemeData.textButtonStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize` and `mouseCursor`.
  final CyberdeckStyle? style;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when mounted.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    return cyberdeckSized(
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
          return RawTapTargetPadding(
            child: CyberdeckPips(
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
                      const EdgeInsets.symmetric(
                        horizontal: CyberdeckSpacing.tight,
                        vertical: CyberdeckSpacing.tight,
                      ),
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
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Widget>('label', label));
  }
}

/// A compact 45° cut keyboard shortcut keycap in Share Tech Mono. Reads
/// [CyberdeckThemeData.kbdStyle] and [CyberdeckThemeData.tagStyle].
///
/// ```dart
/// const CyberdeckKbd(keys: ['Ctrl', 'K'])
/// ```
class CyberdeckKbd extends StatelessWidget {
  /// One or more key legends displayed in sequence.
  const CyberdeckKbd({super.key, required this.keys, this.style});

  /// Key legends (e.g. `['Ctrl', 'K']`).
  final List<String> keys;

  /// Overrides, over [CyberdeckThemeData.kbdStyle] and
  /// [CyberdeckThemeData.tagStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding` and `textStyle`.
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
