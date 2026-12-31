import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/motion.dart';
import '../grid/shape.dart';
import '../icons/icons.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'field_rows.dart';
import 'focus.dart';

/// An option of a [PixelSelect].
///
/// {@category Forms}
@immutable
class PixelSelectItem<T> {
  /// The option [value], labelled [label].
  const PixelSelectItem({
    required this.value,
    required this.label,
    this.enabled = true,
  });

  /// The value.
  final T value;

  /// The label.
  final String label;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A field that opens a list of options, for about 5 to 15 of them.
///
/// ```dart
/// PixelSelect<String>(
///   labelText: 'Shelf',
///   items: const [PixelSelectItem(value: 'read', label: 'Read'), PixelSelectItem(value: 'next', label: 'Up next')],
///   value: shelf,
///   onChanged: (v) => setState(() => shelf = v),
/// )
/// ```
///
/// {@category Forms}
class PixelSelect<T extends Object> extends StatelessWidget {
  /// A select with [items] and [value] chosen.
  const PixelSelect({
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
    this.statesController,
    this.style,
    this.menuStyle,
  });

  /// The options, in order.
  final List<PixelSelectItem<T>> items;

  /// The chosen value.
  final T? value;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label above it.
  final String? labelText;

  /// Shown while nothing is selected.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [PixelThemeData.selectStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `iconColor`, `padding`,
  /// `minimumSize`, `textStyle`, `mouseCursor` and `slots`.
  final PixelStyle? style;

  /// The style of its menu, over [PixelThemeData.menuStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`,
  /// `overlayColor` and `slots`.
  final PixelStyle? menuStyle;

  String _label(T option) {
    for (final item in items) {
      if (item.value == option) return item.label;
    }
    return '$option';
  }

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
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
        motion: theme.motion.travel(3),
        // Two art pixels off the well, clear of its focus brackets.
        placement: RawPopoverPlacement(gap: grid.art(2)),
        surfaceBuilder: (context, info, menu) => PixelMenuWindow(
          animation: info.animation,
          style: menuStyle,
          child: PixelFieldRows(
            child: menu.buildList(
              context,
              padding: EdgeInsets.symmetric(vertical: grid.art(3)),
            ),
          ),
        ),
      ),
      fieldBuilder: (context, field) => RawButton(
        focusNode: field.focusNode,
        statesController: statesController,
        onPressed: onChanged == null ? null : field.toggle,
        expanded: field.isOpen,
        // The frame's label names the field.
        semanticValue: field.label,
        isError: error != null,
        mouseCursor: pixelPressCursor(layers),
        builder: (context, states, _) {
          final disabled = states.contains(WidgetState.disabled);
          final shown = field.label;
          final look = PixelStyleOf(layers, states);
          final room =
              look.artPadding(grid, Directionality.of(context)) ??
              pixelRoom(
                theme,
                pixelInsetsFor(Directionality.of(context), 5, 3, 4, 3),
              );
          return PixelFocusMark(
            shown: states.contains(WidgetState.focused),
            child: PixelPaint(
              minSize: look.artMinimumSize(grid) ?? (24, pixelLeast(theme, 20)),
              painter: (canvas) => canvas.well(
                colors: c,
                effects: look.relief(theme.relief),
                hovered: states.contains(WidgetState.hovered) || field.isOpen,
                disabled: disabled,
                error: error != null,
                fill: disabled ? null : look.backgroundColor,
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  room.left * u,
                  room.top * u,
                  room.right * u,
                  room.bottom * u,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: pixelLabel(
                        Text(shown ?? hintText ?? ''),
                        style: look.text(theme.textTheme.body),
                        color: disabled
                            ? c.textFaint
                            : (shown == null
                                  ? c.textMuted
                                  : look.words(c.text)),
                      ),
                    ),
                    const PixelGapX(2),
                    PixelIcon(
                      field.isOpen ? PixelIcons.collapse : PixelIcons.expand,
                      color: error != null
                          ? c.danger.face
                          : (disabled ? c.textFaint : look.glyph(c.textMuted)),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      optionBuilder: (context, option, states) => PixelMenuRow(
        label: Text(_label(option)),
        states: states,
        chosen: option == value,
        style: menuStyle,
      ),
    );
    return PixelField(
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

/// The box of a menu, such as that of a select, for menus of your own.
///
/// {@category Overlays}
class PixelMenuWindow extends StatelessWidget {
  /// A box for [child].
  const PixelMenuWindow({
    super.key,
    required this.child,
    this.animation,
    this.style,
  });

  /// The rows.
  final Widget child;

  /// The animation that opens it, from 0 to 1; null when it is always open.
  final Animation<double>? animation;

  /// Its style, over [PixelThemeData.menuStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final look = PixelStyleOf([style, theme.menuStyle], const {});
    final travel = animation;
    return PixelPaint(
      painter: (canvas) => canvas.window(
        colors: c,
        effects: look.relief(theme.relief),
        ramp: look.ramp(c.surface),
        edge: look.sideColor,
        corner: PixelCorners.medium,
        // The light only over the menu's top: across its rows it would read
        // as a highlighted row.
        lightDepth: 12,
      ),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: grid.art(look.relief(theme.relief).drop),
        ),
        child: travel == null
            ? child
            : AnimatedBuilder(
                animation: travel,
                builder: (context, child) => PixelReveal(
                  fraction: const PixelSteps(3)
                      .transform(travel.value.clamp(0.0, 1.0)),
                  child: child,
                ),
                child: child,
              ),
      ),
    );
  }
}

/// A row of a menu, for menus of your own.
///
/// {@category Overlays}
class PixelMenuRow extends StatelessWidget {
  /// A row with [label].
  const PixelMenuRow({
    super.key,
    required this.label,
    this.states = const {},
    this.chosen = false,
    this.leading,
    this.trailing,
    this.isDestructiveAction = false,
    this.maxLines = 1,
    this.style,
  });

  /// The label.
  final Widget label;

  /// The states it shows.
  final Set<WidgetState> states;

  /// Whether it has a check mark.
  final bool chosen;

  /// An icon before the label.
  final Widget? leading;

  /// Something at the end, such as a shortcut.
  final Widget? trailing;

  /// Whether the action is destructive, such as deleting. It is then red.
  final bool isDestructiveAction;

  /// The most lines of the label; null for no limit.
  final int? maxLines;

  /// Its style, over [PixelThemeData.menuStyle].
  ///
  /// Uses only `foregroundColor` and `overlayColor`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final u = PixelGrid.of(context).unit;
    final lit =
        states.contains(WidgetState.focused) ||
        states.contains(WidgetState.hovered);
    final disabled = states.contains(WidgetState.disabled);
    final look = PixelStyleOf([style, theme.menuStyle], states);
    final up = pixelRoom(theme, (left: 6, top: 2, right: 5, bottom: 2)).top;
    final litFace =
        look.overlayColor?.resolve(states) ??
        Color.lerp(c.surface.face, c.surface.light, 0.5)!;
    final ink = disabled
        ? c.textFaint
        : isDestructiveAction
        ? c.danger.face
        : look.words(c.text);
    return RawTapTargetPadding(
      minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
      child: PixelPaint(
        minSize: (0, pixelLeast(theme, 16)),
        painter: (canvas) {
          if (!lit || disabled) return;
          canvas
            ..rect(2, 0, canvas.width - 4, canvas.height, litFace)
            ..rect(2, 0, 1, canvas.height, c.focus)
            ..rect(canvas.width - 3, 0, 1, canvas.height, c.focus);
        },
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            PixelFieldRows.insetOf(context, menu: 6, field: 5) * u,
            up * u,
            5 * u,
            up * u,
          ),
          // Glyphs stand on the label's first line when it wraps.
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (leading case final glyph?) ...[
                pixelFirstLine(
                  context,
                  theme.textTheme.label,
                  IconTheme.merge(
                    data: IconThemeData(color: ink),
                    child: glyph,
                  ),
                ),
                const PixelGapX(3),
              ],
              Expanded(
                child: pixelLabel(
                  label,
                  style: theme.textTheme.label,
                  color: ink,
                  maxLines: maxLines,
                ),
              ),
              if (trailing case final end?) ...[
                const PixelGapX(4),
                pixelFirstLine(
                  context,
                  theme.textTheme.label,
                  IconTheme.merge(
                    data: IconThemeData(color: ink),
                    child: end,
                  ),
                ),
              ],
              if (chosen)
                pixelFirstLine(
                  context,
                  theme.textTheme.label,
                  PixelIcon(PixelIcons.check, color: c.linkText),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
