import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field_rows.dart';
import 'text_field.dart';

/// The surface of a menu, a popover or the list of a select.
///
/// It covers the page behind it and appears with [animation], from the top down
/// with [buildDown].
///
/// {@category Parts}
class HologramPanel extends StatelessWidget {
  /// A surface with [child].
  const HologramPanel({
    super.key,
    required this.child,
    this.animation,
    this.buildDown = false,
    this.radius,
    this.style,
  });

  /// The content.
  final Widget child;

  /// How much of it has appeared, 0 to 1; null shows all of it.
  final Animation<double>? animation;

  /// Whether it appears from the top down instead of from the bottom up.
  final bool buildDown;

  /// The corner radius; null uses that of the style, or 2 less than
  /// [HologramThemeData.panelRadius].
  final double? radius;

  /// Its style, over [HologramThemeData.menuStyle].
  ///
  /// Uses `sideColor` for the surface and its border, and `borderRadius`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final look = RawStyleOf([style, theme.menuStyle], const {});
    // Anchored to its control, so it does not lean with the pointer (a
    // dialog, free in the room, does).
    return HologramSurface(
      kind: HologramSurfaceKind.float,
      color: look.sideColor,
      effects: look.effects,
      radius:
          radius ?? hologramRadiusOf(look, math.max(0, theme.panelRadius - 2)),
      build: animation,
      buildDown: buildDown,
      child: child,
    );
  }
}

/// A row of a menu or a list, with a tick when it is chosen.
///
/// {@category Parts}
class HologramMenuRow extends StatelessWidget {
  /// A row with a [label] in these [states].
  const HologramMenuRow({
    super.key,
    required this.label,
    this.states = const {},
    this.chosen = false,
    this.leading,
    this.trailing,
    this.isDestructiveAction = false,
    this.style,
  });

  /// The text.
  final Widget label;

  /// Its states; it lights up when it is hovered or focused.
  final Set<WidgetState> states;

  /// Whether it is the chosen value.
  final bool chosen;

  /// An icon before the text.
  final Widget? leading;

  /// What is after the text, such as a shortcut.
  final Widget? trailing;

  /// Whether the action destroys something. The row has the danger colour then.
  final bool isDestructiveAction;

  /// Its style, over [HologramThemeData.menuStyle].
  ///
  /// Uses `sideColor` for the surface, `foregroundColor` and `textStyle`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.menuStyle], states);
    final disabled = states.contains(WidgetState.disabled);
    final ink = disabled
        ? c.inkFaint
        : isDestructiveAction
        ? c.danger
        : (look.foregroundColor ?? c.ink);
    // The keyboard's highlight is the row's light, as a hover's is.
    final lit = {
      ...states,
      if (states.contains(WidgetState.focused)) WidgetState.hovered,
    }..remove(WidgetState.focused);
    final light = isDestructiveAction ? c.danger : look.sideColor;
    final radius = hologramCorner(theme, 8);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: HologramSurface(
        kind: HologramSurfaceKind.quiet,
        states: lit,
        color: light,
        effects: look.effects,
        light: hologramSetIn(
          theme,
          HologramSurfaceKind.quiet,
          lit,
          color: light,
          effects: look.effects,
          radius: radius,
        ),
        radius: radius,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: theme.density.height(40)),
          child: Padding(
            padding: theme.density.padding(
              EdgeInsets.symmetric(
                horizontal: HologramFieldRows.insetOf(
                  context,
                  menu: 10,
                  field: 8,
                ),
                vertical: 8,
              ),
            ),
            child: Row(
              children: [
                if (leading case final glyph?) ...[
                  // The glyph's room is kept whatever it holds: an empty
                  // one lines a row up with its neighbours' glyphs. What is
                  // wider, such as a person's picture, keeps its shape.
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: hologramGlyphSize(context, 18),
                    ),
                    child: IconTheme.merge(
                      data: IconThemeData(
                        color: disabled ? c.inkFaint : c.inkMuted,
                        size: hologramGlyphSize(context, 18),
                      ),
                      child: glyph,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: DefaultTextStyle(
                    style: theme.textTheme.body
                        .copyWith(color: ink)
                        .merge(look.textStyle),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    child: label,
                  ),
                ),
                if (chosen) ...[
                  const SizedBox(width: 10),
                  IconTheme.merge(
                    data: IconThemeData(
                      // Held, the row is as dark as the light: the check is
                      // in its words' ink.
                      color: states.contains(WidgetState.pressed)
                          ? ink
                          : c.light,
                      size: 18,
                    ),
                    child: HologramTheme.glyph(context, RawGlyph.check),
                  ),
                ] else if (trailing case final tail?) ...[
                  const SizedBox(width: 16),
                  DefaultTextStyle(
                    style: theme.textTheme.caption.copyWith(color: c.inkMuted),
                    child: tail,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A menu below a button.
///
/// [builder] makes the button, which calls `anchor.toggle`. The arrow keys move
/// through the rows, and Escape closes the menu.
///
/// ```dart
/// HologramMenu(
///   entries: [RawMenuEntry(label: 'Rename', onPressed: rename), RawMenuEntry(label: 'Delete', isDestructiveAction: true, onPressed: delete)],
///   builder: (context, anchor) => HologramIconButton(icon: const Icon(LucideIcons.ellipsis), semanticLabel: 'More', onPressed: anchor.toggle),
/// )
/// ```
///
/// {@category Parts}
class HologramMenu extends StatelessWidget {
  /// A menu with [entries], opened by the button that [builder] makes.
  const HologramMenu({
    super.key,
    required this.entries,
    required this.builder,
    this.semanticLabel,
    this.align = RawPopoverAlign.start,
    this.style,
  });

  /// The rows; `RawMenuEntry.divider()` is a line between them.
  final List<RawMenuEntry> entries;

  /// Makes the button that opens the menu.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether the menu starts at the start of the button, is centred, or ends at
  /// its end.
  final RawPopoverAlign align;

  /// The style of the menu and its rows, over [HologramThemeData.menuStyle].
  ///
  /// Uses `sideColor` for the surfaces, `borderRadius`, `foregroundColor` and
  /// `textStyle`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final lead = entries.any((e) => e.leading != null);
    return RawPopover(
      motion: theme.motion.materialize,
      arrowKeyNavigation: true,
      semanticLabel: semanticLabel,
      placement: RawPopoverPlacement(
        align: align,
        gap: 6,
        matchAnchorWidth: false,
        maxWidth: 300,
      ),
      anchorBuilder: builder,
      overlayBuilder: (context, info) => HologramPanel(
        animation: info.animation,
        buildDown: info.side == RawPopoverSide.below,
        style: style,
        child: MenuColumn(
          maxHeight: info.maxSize.height,
          items: [
            for (final entry in entries)
              if (entry.divider)
                const MenuRule()
              else
                RawButton(
                  onPressed: switch (entry.onPressed) {
                    final run? => () {
                      info.closeFor(RawOpenChangeReason.itemPress);
                      run();
                    },
                    null => null,
                  },
                  checked: entry.checked,
                  semanticLabel: entry.label,
                  excludeSemantics: true,
                  builder: (context, states, _) => HologramMenuRow(
                    label: entry.labelWidget ?? Text(entry.label),
                    states: states,
                    chosen: entry.checked ?? false,
                    leading: entry.leading ?? (lead ? const SizedBox() : null),
                    trailing: entry.shortcut == null
                        ? null
                        : Text(entry.shortcut!),
                    isDestructiveAction: entry.isDestructiveAction,
                    style: style,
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
    properties.add(IntProperty('entries', entries.length));
  }
}

/// An option of a [HologramSelect].
///
/// {@category Parts}
@immutable
class HologramSelectItem<T> {
  /// An option for [value], with a [label].
  const HologramSelectItem({
    required this.value,
    required this.label,
    this.enabled = true,
  });

  /// The value to choose.
  final T value;

  /// The text.
  final String label;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A field that opens a list to choose one option.
///
/// The arrow keys move through the list, typing finds an option, and Escape
/// closes the list.
///
/// ```dart
/// HologramSelect<String>(
///   labelText: 'Project',
///   items: const [HologramSelectItem(value: 'studio', label: 'Studio'), HologramSelectItem(value: 'web', label: 'Website')],
///   value: project,
///   onChanged: (v) => setState(() => project = v),
/// )
/// ```
///
/// {@category Parts}
class HologramSelect<T extends Object> extends StatelessWidget {
  /// A field for [items], with [value] chosen.
  const HologramSelect({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.focusNode,
    this.style,
    this.menuStyle,
  });

  /// The options.
  final List<HologramSelectItem<T>> items;

  /// The chosen value; null for none.
  final T? value;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label above it.
  final String? labelText;

  /// Shown while nothing is chosen.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The style of the field, over [HologramThemeData.selectStyle].
  ///
  /// Uses `sideColor` for the surface and its border, `padding`, `minimumSize`,
  /// `borderRadius` and `mouseCursor`.
  final RawStyle? style;

  /// The style of the list, as [HologramMenu.style].
  final RawStyle? menuStyle;

  String _label(T option) {
    for (final item in items) {
      if (item.value == option) return item.label;
    }
    return '$option';
  }

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final error =
        errorText ?? (RawInputDecorator.isErrorOf(context) ? '' : null);
    final layers = [style, theme.selectStyle];
    final select = RawSelect<T>(
      options: [for (final item in items) item.value],
      value: value,
      onChanged: onChanged,
      // The arrow keys go on from the value, as in a combobox's list.
      pointerOpenPlace: RawSelectOpenPlace.chosenNotHighlighted,
      focusNode: focusNode,
      semanticLabel: labelText,
      displayStringForOption: _label,
      isOptionEnabled: (option) =>
          items.firstWhere((i) => i.value == option).enabled,
      presentation: RawSelectPopover<T>(
        motion: theme.motion.materialize,
        placement: const RawPopoverPlacement(gap: 6),
        surfaceBuilder: (context, info, menu) => HologramPanel(
          animation: info.animation,
          buildDown: info.side == RawPopoverSide.below,
          style: menuStyle,
          child: HologramFieldRows(
            child: menu.buildList(
              context,
              padding: const EdgeInsets.symmetric(vertical: 6),
            ),
          ),
        ),
      ),
      fieldBuilder: (context, field) => RawButton(
        focusNode: field.focusNode,
        onPressed: onChanged == null ? null : field.toggle,
        expanded: field.isOpen,
        semanticValue: field.label,
        isError: error != null,
        mouseCursor: hologramCursor(layers),
        builder: (context, states, _) {
          final disabled = states.contains(WidgetState.disabled);
          final shown = field.label;
          final look = RawStyleOf(layers, states);
          return HologramSurface(
            kind: HologramSurfaceKind.control,
            states: {...states, if (field.isOpen) WidgetState.hovered},
            color: look.sideColor,
            effects: look.effects,
            radius: hologramRadiusOf(look, theme.controlRadius),
            child: RawControlBox(
              minHeight: hologramFieldHeight(context, look),
              child: Padding(
                padding:
                    look.padding(Directionality.of(context)) ??
                    theme.density.padding(
                      const EdgeInsetsDirectional.fromSTEB(
                        14,
                        0,
                        10,
                        0,
                      ).resolve(Directionality.of(context)),
                    ),
                child: Row(
                  children: [
                    Expanded(
                      child: DefaultTextStyle(
                        style: theme.textTheme.body.copyWith(
                          color: disabled
                              ? c.inkFaint
                              : (shown == null ? c.inkFaint : c.ink),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        child: RawCapCenter(
                          child: Text(shown ?? hintText ?? ''),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconTheme.merge(
                      data: IconThemeData(
                        color: error != null
                            ? c.danger
                            : (disabled ? c.inkFaint : c.inkMuted),
                        size: hologramGlyphSize(context, 18),
                      ),
                      child: AnimatedRotation(
                        turns: field.isOpen ? 0.5 : 0,
                        duration: RawMotion.durationOf(
                          theme.motion.state,
                          mode: RawMotionScope.of(context),
                        ),
                        child: HologramTheme.glyph(context, RawGlyph.dropdown),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      optionBuilder: (context, option, states) => HologramMenuRow(
        label: Text(_label(option)),
        states: states,
        chosen: option == value,
        style: menuStyle,
      ),
    );
    return HologramField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: onChanged != null,
      focusNode: focusNode,
      child: select,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T?>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null));
  }
}
