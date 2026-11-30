/// Cyberdeck's action controls beyond plain buttons: [CyberdeckButtonGroup],
/// [CyberdeckToggleGroup], [CyberdeckSplitButton], [CyberdeckLink], and
/// [CyberdeckKbd].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'cut.dart';
import 'label.dart';
import 'theme.dart';

/// A horizontal or wrapping toolbar of related Cyberdeck actions framed on a
/// quiet cut bar. Reads [CyberdeckThemeData.cardStyle].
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
    this.style,
  });

  /// The action controls in the group.
  final List<Widget> children;

  /// Horizontal and vertical gap between controls.
  final double spacing;

  /// Whether to wrap the strip in a flat cut tray.
  final bool framed;

  /// Overrides for the optional tray, over [CyberdeckThemeData.cardStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final row = Wrap(
      spacing: spacing,
      runSpacing: spacing,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );
    if (!framed) return row;
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.cardStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: layered.fill ?? c.surface,
        shape: border.copyWith(
          side: BorderSide(color: layered.edge ?? c.rule, width: theme.stroke),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(CyberdeckSpacing.small),
        child: row,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(FlagProperty('framed', value: framed, ifTrue: 'framed'));
  }
}

/// A multi- or single-select group of flat cut toggle buttons on ui_core's
/// [RawSegmentedButton]. Chosen options invert into the fill ink; keyboard
/// focus draws corner pips on the active option. Reads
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

  /// Text label for each option; defaults to `value.toString()`.
  final String Function(T value)? labelOf;

  /// An option's leading icon, any widget, sized and inked by the option's
  /// `IconTheme`; null for none.
  final Widget? Function(T value)? iconOf;

  /// Whether multiple options may be selected at once.
  final bool multiSelectionEnabled;

  /// Whether all options may be deselected.
  final bool emptySelectionAllowed;

  /// Semantic group name for screen readers.
  final String? semanticLabel;

  /// Overrides, over [CyberdeckThemeData.segmentedButtonStyle].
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
        final on = states.contains(WidgetState.selected);
        final off = states.contains(WidgetState.disabled);
        final pressed = states.contains(WidgetState.pressed);
        final hovered = states.contains(WidgetState.hovered);
        final focused = states.contains(WidgetState.focused);
        final layered = RawStyleOf([style, theme.segmentedButtonStyle], states);
        final (:border, :defaultCut) = cyberdeckCut(
          theme,
          RawCorner.small,
          corners: layered.corners,
          shape: layered.shape,
        );
        final fill = off
            ? c.disabled
            : on
            ? (pressed ? cyberdeckMix(c.fill, c.ground, 0.14) : c.fill)
            : pressed
            ? Color.alphaBlend(c.ink.withValues(alpha: 0.16), c.surface)
            : hovered
            ? Color.alphaBlend(c.ink.withValues(alpha: 0.08), c.surface)
            : c.surface;
        final ink = off
            ? c.inkFaint
            : on
            ? c.onFill
            : c.ink;
        final edge = off
            ? c.rule
            : on
            ? c.fillEdge
            : c.edge;
        final icon = iconOf?.call(value);
        final text = labelOf?.call(value) ?? '$value';
        return RawTapTargetPadding(
          child: CyberdeckPips(
            shown: focused,
            color: c.focus,
            border: border,
            spec: CyberdeckPipSpec.cut(defaultCut),
            child: CyberdeckFace(
              fill: layered.fill ?? fill,
              edge: layered.edge ?? edge,
              width: theme.stroke * (on ? 1.5 : 1),
              foreground: layered.foreground ?? ink,
              border: border,
              builder: (context, fg) => RawControlBox(
                minHeight: theme.controlHeight,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: CyberdeckSpacing.medium,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        IconTheme.merge(
                          data: IconThemeData(size: 16, color: fg),
                          child: icon,
                        ),
                        const SizedBox(width: CyberdeckSpacing.tight),
                      ],
                      RawCapCenter(
                        capHeightFactor: theme.capHeightFactor,
                        child: DefaultTextStyle(
                          style: cyberdeckLabelStyle(
                            context,
                            theme.textTheme.label.copyWith(color: fg),
                          ),
                          child: cyberdeckCaps(context, Text(text)),
                        ),
                      ),
                    ],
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
/// actions in a cut menu panel. Reads [CyberdeckThemeData.primaryButtonStyle]
/// and [CyberdeckThemeData.menuStyle].
///
/// ```dart
/// CyberdeckSplitButton(label: 'Deploy', onPressed: () {}, actions: [RawSplitAction(label: 'Deploy to staging', onPressed: () {})])
/// ```
class CyberdeckSplitButton extends StatelessWidget {
  /// A split button with primary [label]/[onPressed] and dropdown [actions].
  const CyberdeckSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.controller,
    this.style,
  });

  /// Primary action label.
  final String label;

  /// Called when the primary half is pressed; null disables it.
  final VoidCallback? onPressed;

  /// Secondary menu actions opened by the chevron half.
  final List<RawSplitAction> actions;

  /// Semantic label for the menu button.
  final String? menuLabel;

  /// Optional controller for opening/closing the menu programmatically.
  final MenuController? controller;

  /// Overrides, over [CyberdeckThemeData.primaryButtonStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    return RawSplitButton(
      label: label,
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
        final layered = RawStyleOf([style, theme.primaryButtonStyle], states);
        final (:border, :defaultCut) = cyberdeckCut(
          theme,
          RawCorner.medium,
          corners: layered.corners,
          shape: layered.shape,
        );
        final isMain = part == RawSplitPart.main;
        final fill = off
            ? c.disabled
            : isMain
            ? (pressed
                  ? cyberdeckMix(c.fill, c.ground, 0.14)
                  : hovered
                  ? cyberdeckOver(c.fill, c.ink, 0.08)
                  : c.fill)
            : (open || pressed
                  ? c.fill
                  : hovered
                  ? c.ink.withValues(alpha: 0.12)
                  : c.surface);
        final ink = off
            ? c.inkFaint
            : (isMain || open || pressed)
            ? c.onFill
            : c.ink;
        final edge = off
            ? c.rule
            : (isMain || open || pressed)
            ? c.fillEdge
            : c.edge;
        return RawTapTargetPadding(
          child: CyberdeckPips(
            shown: focused,
            color: c.focus,
            border: border,
            spec: CyberdeckPipSpec.cut(defaultCut),
            child: CyberdeckFace(
              fill: layered.fill ?? fill,
              edge: layered.edge ?? edge,
              width: theme.stroke * 1.5,
              foreground: layered.foreground ?? ink,
              border: border,
              builder: (context, fg) => RawControlBox(
                minHeight: theme.controlHeight,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMain
                        ? CyberdeckSpacing.regular
                        : CyberdeckSpacing.small,
                  ),
                  child: isMain
                      ? RawCapCenter(
                          capHeightFactor: theme.capHeightFactor,
                          child: DefaultTextStyle(
                            style: cyberdeckLabelStyle(
                              context,
                              theme.textTheme.label.copyWith(color: fg),
                            ),
                            child: cyberdeckCaps(context, Text(label)),
                          ),
                        )
                      : Icon(
                          open
                              ? LucideIcons.chevronUp
                              : LucideIcons.chevronDown,
                          size: 18,
                          color: fg,
                        ),
                ),
              ),
            ),
          ),
        );
      },
      surfaceBuilder: (context, info, items) {
        final border = cyberdeckBorder(theme, RawCorner.medium);
        return ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: 180,
            maxWidth: info.maxSize.width.clamp(180, 320),
            maxHeight: info.maxSize.height,
          ),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: c.raised,
              shape: border.copyWith(
                side: BorderSide(color: c.fillEdge, width: theme.stroke * 1.5),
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
            ? c.inkFaint
            : active
            ? c.onFill
            : c.ink;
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
                child: Text(
                  action.label,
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
      ..add(StringProperty('label', label))
      ..add(IntProperty('actions', actions.length));
  }
}

/// An inline action link in Cyberdeck's high-contrast [CyberdeckColors.lineInk]
/// with a crisp 1 px underline and keyboard-only corner focus pips. Reads
/// [CyberdeckThemeData.textButtonStyle].
///
/// ```dart
/// CyberdeckLink(label: 'Documentation', onPressed: () {})
/// ```
class CyberdeckLink extends StatelessWidget {
  /// A link reading [label].
  const CyberdeckLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// Visible link text.
  final String label;

  /// Called when activated; null disables the link.
  final VoidCallback? onPressed;

  /// A trailing icon, any widget, sized and inked as the link's words.
  final Widget? icon;

  /// Overrides, over [CyberdeckThemeData.textButtonStyle].
  final CyberdeckStyle? style;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when mounted.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      link: true,
      button: false,
      semanticLabel: label,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final pressed = states.contains(WidgetState.pressed);
        final hovered = states.contains(WidgetState.hovered);
        final focused = states.contains(WidgetState.focused);
        final layered = RawStyleOf([style, theme.textButtonStyle], states);
        final border = cyberdeckBorder(theme, RawCorner.extraSmall);
        final ink = off
            ? c.inkFaint
            : pressed
            ? c.onFill
            : (layered.foreground ?? c.lineInk);
        final fill = pressed
            ? c.fill
            : hovered
            ? c.ink.withValues(alpha: 0.08)
            : c.ground.withValues(alpha: 0);
        return RawTapTargetPadding(
          child: CyberdeckPips(
            shown: focused,
            color: c.focus,
            border: border,
            spec: const CyberdeckPipSpec.cut(4),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: layered.fill ?? fill,
                shape: border,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: CyberdeckSpacing.tight,
                  vertical: CyberdeckSpacing.tight,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.body.copyWith(
                        color: ink,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                        decorationColor: ink,
                      ),
                    ),
                    if (icon case final glyph?) ...[
                      const SizedBox(width: CyberdeckSpacing.tight),
                      IconTheme.merge(
                        data: IconThemeData(size: 15, color: ink),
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
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('label', label));
  }
}

/// A compact 45° cut keyboard shortcut keycap in Share Tech Mono. Reads
/// [CyberdeckThemeData.tagStyle].
///
/// ```dart
/// const CyberdeckKbd(keys: ['Ctrl', 'K'])
/// ```
class CyberdeckKbd extends StatelessWidget {
  /// One or more key legends displayed in sequence.
  const CyberdeckKbd({super.key, required this.keys, this.style});

  /// Key legends (e.g. `['Ctrl', 'K']`).
  final List<String> keys;

  /// Overrides, over [CyberdeckThemeData.tagStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tagStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.extraSmall,
      corners: layered.corners,
      shape: layered.shape,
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
                  color: layered.fill ?? c.well,
                  shape: border.copyWith(
                    side: BorderSide(
                      color: layered.edge ?? c.edge,
                      width: theme.stroke,
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: CyberdeckSpacing.small,
                    vertical: CyberdeckSpacing.tight,
                  ),
                  child: Text(
                    key.toUpperCase(),
                    style: theme.textTheme.mono.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: layered.foreground ?? c.ink,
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
