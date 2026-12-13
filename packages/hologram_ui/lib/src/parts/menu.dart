import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'text_field.dart';

/// A raised panel of light: a menu's, a popover's, a select's list. It
/// blanks the page behind it, builds from its emitter line by [animation]
/// (down from the top when [buildDown], under its anchor), and floats a few
/// pixels with the pointer.
///
/// {@category Parts}
class HologramPanel extends StatelessWidget {
  /// A panel of [child].
  const HologramPanel({
    super.key,
    required this.child,
    this.animation,
    this.buildDown = false,
    this.radius,
    this.style,
  });

  /// What it holds.
  final Widget child;

  /// How far it has built, 0 to 1; whole when null.
  final Animation<double>? animation;

  /// Whether it builds down from its top line.
  final bool buildDown;

  /// Its corner radius (the theme's panel radius when null).
  final double? radius;

  /// Its style: `sideColor`, `borderRadius`.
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
      radius: radius ?? hologramRadiusOf(look, theme.panelRadius - 2),
      build: animation,
      buildDown: buildDown,
      child: child,
    );
  }
}

/// A row of a menu or a select's list: light on hover and on the keyboard's
/// highlight, a check for the chosen one.
///
/// {@category Parts}
class HologramMenuRow extends StatelessWidget {
  /// A row of [label] in [states].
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

  /// The words.
  final Widget label;

  /// Its states: hovered or focused is the highlight.
  final Set<WidgetState> states;

  /// Whether it is the chosen value.
  final bool chosen;

  /// A glyph before the words.
  final Widget? leading;

  /// A shortcut or a chevron after them.
  final Widget? trailing;

  /// Whether the action destroys something.
  final bool isDestructiveAction;

  /// Its style over the theme's menu style.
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: HologramSurface(
        kind: HologramSurfaceKind.quiet,
        states: lit,
        color: isDestructiveAction ? c.danger : look.sideColor,
        radius: 8,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(10, 8, 10, 8),
            child: Row(
              children: [
                if (leading case final glyph?) ...[
                  IconTheme.merge(
                    data: IconThemeData(
                      color: disabled ? c.inkFaint : c.inkMuted,
                      size: 18,
                    ),
                    child: glyph,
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
                    data: IconThemeData(color: c.light, size: 18),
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

/// A menu of actions under an anchor: [builder] builds the anchor (a button
/// that calls `anchor.toggle`), the menu builds down from a line under it.
/// Arrow keys move through the rows; Escape closes it.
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
  /// A menu of [entries] under [builder]'s anchor.
  const HologramMenu({
    super.key,
    required this.entries,
    required this.builder,
    this.semanticLabel,
    this.style,
  });

  /// The rows; `RawMenuEntry.divider()` for a rule.
  final List<RawMenuEntry> entries;

  /// Builds the anchor.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// What a screen reader calls the menu.
  final String? semanticLabel;

  /// The menu's style over the theme's.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final lead = entries.any((e) => e.leading != null);
    return RawPopover(
      motion: theme.motion.materialize,
      arrowKeyNavigation: true,
      semanticLabel: semanticLabel,
      placement: const RawPopoverPlacement(
        gap: 6,
        matchAnchorWidth: false,
        maxWidth: 300,
      ),
      anchorBuilder: builder,
      overlayBuilder: (context, info) => HologramPanel(
        animation: info.animation,
        buildDown: info.side == RawPopoverSide.below,
        style: style,
        child: _MenuColumn(
          maxHeight: info.maxSize.height,
          items: [
            for (final entry in entries)
              if (entry.divider)
                const _Rule()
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
                    leading:
                        entry.leading ??
                        (lead ? const SizedBox(width: 18) : null),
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

class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
    child: SizedBox(
      height: 1,
      child: ColoredBox(color: HologramTheme.of(context).colors.rule),
    ),
  );
}

class _MenuColumn extends StatelessWidget {
  const _MenuColumn({required this.maxHeight, required this.items});

  final double maxHeight;
  final List<Widget> items;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      minWidth: 168,
      maxWidth: 300,
      maxHeight: maxHeight,
    ),
    child: IntrinsicWidth(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: items,
        ),
      ),
    ),
  );
}

/// One option of a [HologramSelect].
///
/// {@category Parts}
@immutable
class HologramSelectItem<T> {
  /// An option of [value], shown as [label].
  const HologramSelectItem({
    required this.value,
    required this.label,
    this.enabled = true,
  });

  /// The value it chooses.
  final T value;

  /// Its words.
  final String label;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A select: a control showing the chosen option, whose list builds down
/// from a line under it. Type-ahead, arrows and Escape work as ui_core's
/// `RawSelect` keeps them.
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
  /// A select of [items], [value] chosen.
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

  /// The chosen value.
  final T? value;

  /// Called with the value chosen; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label over it.
  final String? labelText;

  /// Words shown while nothing is chosen.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// The error under it.
  final String? errorText;

  /// Whether a value is required.
  final bool required;

  /// The focus node.
  final FocusNode? focusNode;

  /// The control's style over the theme's.
  final RawStyle? style;

  /// The list's style over the theme's.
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
          child: menu.buildList(
            context,
            padding: const EdgeInsets.symmetric(vertical: 6),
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
            radius: hologramRadiusOf(look, theme.controlRadius),
            child: RawControlBox(
              minHeight: look.minimumSize?.height ?? theme.controlHeight,
              child: Padding(
                padding:
                    look.padding(Directionality.of(context)) ??
                    const EdgeInsetsDirectional.fromSTEB(14, 0, 10, 0),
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
                        size: 18,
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
