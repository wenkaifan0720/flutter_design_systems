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
    this.errorText,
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

  /// What is wrong, under the well.
  final String? errorText;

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
    final error = errorText;
    final layers = [style, theme.selectStyle];
    final menuLayers = [menuStyle, theme.menuStyle];
    final window = PixelStyleOf(menuLayers, const {});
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
        surfaceBuilder: (context, info, menu) => PixelPaint(
          painter: (canvas) => canvas.window(
            colors: c,
            effects: theme.effects,
            ramp: window.ramp(c.surface),
            edge: window.sideColor,
            corner: PixelCorners.medium,
          ),
          child: Padding(
            padding: EdgeInsets.only(
              bottom: grid.art(theme.effects.light ? 2 : 0),
            ),
            child: AnimatedBuilder(
              animation: info.animation,
              builder: (context, child) => PixelReveal(
                fraction: const PixelSteps(3)
                    .transform(info.animation.value.clamp(0.0, 1.0)),
                child: child,
              ),
              child: menu.buildList(
                context,
                padding: EdgeInsets.symmetric(vertical: grid.art(3)),
              ),
            ),
          ),
        ),
      ),
      fieldBuilder: (context, field) => RawButton(
        focusNode: field.focusNode,
        statesController: statesController,
        onPressed: onChanged == null ? null : field.toggle,
        expanded: field.isOpen,
        semanticLabel: labelText,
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
      optionBuilder: (context, option, states) {
        final lit =
            states.contains(WidgetState.focused) ||
            states.contains(WidgetState.hovered);
        final disabled = states.contains(WidgetState.disabled);
        final chosen = option == value;
        final row = PixelStyleOf(menuLayers, states);
        final litFace =
            row.overlayColor?.resolve(states) ??
            Color.lerp(c.surface.face, c.surface.light, 0.5)!;
        return PixelPaint(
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
            child: Row(
              children: [
                Expanded(
                  child: pixelLabel(
                    Text(_label(option)),
                    style: theme.textTheme.label,
                    color: disabled ? c.textFaint : row.words(c.text),
                  ),
                ),
                if (chosen) PixelIcon(PixelIcons.check, color: c.linkText),
              ],
            ),
          ),
        );
      },
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (labelText case final label?) ...[
          ExcludeSemantics(
            child: pixelLabel(
              Text(label),
              style: theme.textTheme.caption,
              color: c.textMuted,
            ),
          ),
          const PixelGapY(2),
        ],
        select,
        if (error != null) ...[
          const PixelGapY(2),
          Row(
            children: [
              PixelIcon(PixelIcons.error, color: c.danger.face),
              const PixelGapX(2),
              Expanded(
                child: pixelLabel(
                  Text(error),
                  style: theme.textTheme.caption,
                  color: c.dangerText,
                  maxLines: null,
                ),
              ),
            ],
          ),
        ],
      ],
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
