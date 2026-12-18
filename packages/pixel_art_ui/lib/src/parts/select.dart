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
import 'focus.dart';

/// One choice of a [PixelSelect]: its [value] and the [label] shown for it.
///
/// {@category Forms}
@immutable
class PixelSelectItem<T> {
  /// A choice of [value] reading [label].
  const PixelSelectItem({
    required this.value,
    required this.label,
    this.enabled = true,
  });

  /// The value chosen.
  final T value;

  /// Its words.
  final String label;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A select: a well that reads the choice, with a down arrow, opening a
/// window of rows under it in three steps. The highlighted row is lit
/// between two cursor bars; the chosen one carries a check. Arrows move,
/// letters jump, Enter chooses, Escape closes.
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
  /// A select of [items] showing [value].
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

  /// The choices.
  final List<PixelSelectItem<T>> items;

  /// The chosen value.
  final T? value;

  /// Called with the choice; null turns it off.
  final ValueChanged<T>? onChanged;

  /// The words over the well.
  final String? labelText;

  /// The words in the well when nothing is chosen.
  final String? hintText;

  /// Help under the well.
  final String? helperText;

  /// What is wrong, under the well.
  final String? errorText;

  /// Whether a choice is required: a star after the label, and said.
  final bool required;

  /// Its focus node.
  final FocusNode? focusNode;

  /// The field's states, to read them or hold one on.
  final WidgetStatesController? statesController;

  /// Overrides, over [PixelThemeData.selectStyle], for the field in each
  /// state: the well (`backgroundColor`), the words and arrow
  /// (`foregroundColor`, `iconColor`, `textStyle`), the room inside
  /// (`padding`, 5, 3, 4, 3 art pixels of its own), the least size
  /// (`minimumSize`) and the cursor (`mouseCursor`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `iconColor`,
  /// `padding`, `minimumSize`, `textStyle` and `mouseCursor`.
  final PixelStyle? style;

  /// Overrides, over [PixelThemeData.menuStyle], for the menu's window
  /// (`backgroundColor`, or a whole `PixelStyleSlots.ramp`; `sideColor`
  /// its frame) and each row in its states (`foregroundColor` the words,
  /// `overlayColor` the lit row's face).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `sideColor`,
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
      focusNode: focusNode,
      semanticLabel: labelText,
      displayStringForOption: _label,
      isOptionEnabled: (option) =>
          items.firstWhere((i) => i.value == option).enabled,
      presentation: RawSelectPopover<T>(
        motion: theme.motion.travel(3),
        placement: RawPopoverPlacement(gap: grid.art(1)),
        surfaceBuilder: (context, info, menu) => PixelMenuWindow(
          animation: info.animation,
          style: menuStyle,
          child: menu.buildList(
            context,
            padding: EdgeInsets.symmetric(vertical: grid.art(3)),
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
              pixelInsetsFor(Directionality.of(context), 5, 3, 4, 3);
          return PixelFocusMark(
            shown: states.contains(WidgetState.focused),
            child: PixelPaint(
              minSize: look.artMinimumSize(grid) ?? (24, 20),
              painter: (canvas) => canvas.well(
                colors: c,
                effects: theme.effects,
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

/// A menu's window: the surface, framed, its light from the top, unrolling
/// in three steps with [animation] (at once without one). The select's and
/// the combobox's, and a menu of an app's own.
///
/// {@category Overlays}
class PixelMenuWindow extends StatelessWidget {
  /// A window round [child].
  const PixelMenuWindow({
    super.key,
    required this.child,
    this.animation,
    this.style,
  });

  /// The rows.
  final Widget child;

  /// The menu's travel, 0 to 1; null, open.
  final Animation<double>? animation;

  /// Overrides, over [PixelThemeData.menuStyle]: the window
  /// (`backgroundColor`, or a whole `PixelStyleSlots.ramp`) and its frame
  /// (`sideColor`).
  ///
  /// Reads only `backgroundColor`, `sideColor` and `slots`.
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
        effects: theme.effects,
        ramp: look.ramp(c.surface),
        edge: look.sideColor,
        corner: PixelCorners.medium,
        // The light only over the menu's top: across its rows it would read
        // as a highlighted row.
        lightDepth: 12,
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: grid.art(theme.effects.light ? 2 : 0)),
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

/// A menu's row in [states]: lit between two cursor bars when highlighted
/// (focused or hovered), faint when off, a check at its end when [chosen].
///
/// {@category Overlays}
class PixelMenuRow extends StatelessWidget {
  /// A row reading [label].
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

  /// Its words: usually a [Text].
  final Widget label;

  /// The states it is drawn in.
  final Set<WidgetState> states;

  /// Whether it is the chosen one.
  final bool chosen;

  /// A glyph at its start.
  final Widget? leading;

  /// What stands at its end: a shortcut, a submenu's arrow.
  final Widget? trailing;

  /// Whether it destroys something: its words take the danger colour.
  final bool isDestructiveAction;

  /// The most lines its label takes, cut short past them; null, as many as
  /// it needs (an action sheet's commands wrap rather than lose words).
  final int? maxLines;

  /// Overrides, over [PixelThemeData.menuStyle], for the row in its states:
  /// the words (`foregroundColor`) and the lit row's face (`overlayColor`).
  ///
  /// Reads only `foregroundColor` and `overlayColor`.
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
        minSize: (0, 16),
        painter: (canvas) {
          if (!lit || disabled) return;
          canvas
            ..rect(2, 0, canvas.width - 4, canvas.height, litFace)
            ..rect(2, 0, 1, canvas.height, c.focus)
            ..rect(canvas.width - 3, 0, 1, canvas.height, c.focus);
        },
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(6 * u, 2 * u, 5 * u, 2 * u),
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
