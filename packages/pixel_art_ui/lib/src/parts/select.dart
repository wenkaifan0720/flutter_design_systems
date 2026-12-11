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
        mouseCursor: WidgetStateMouseCursor.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? SystemMouseCursors.basic
              : SystemMouseCursors.click,
        ),
        builder: (context, states, _) {
          final disabled = states.contains(WidgetState.disabled);
          final shown = field.label;
          return PixelFocusMark(
            shown: states.contains(WidgetState.focused),
            child: PixelPaint(
              minSize: (24, 20),
              painter: (canvas) => canvas.well(
                colors: c,
                effects: theme.effects,
                hovered: states.contains(WidgetState.hovered) || field.isOpen,
                disabled: disabled,
                error: error != null,
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  5 * u,
                  3 * u,
                  4 * u,
                  3 * u,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: pixelLabel(
                        Text(shown ?? hintText ?? ''),
                        style: theme.textTheme.body,
                        color: disabled
                            ? c.textFaint
                            : (shown == null ? c.textMuted : c.text),
                      ),
                    ),
                    const PixelGapX(2),
                    PixelIcon(
                      field.isOpen ? PixelIcons.collapse : PixelIcons.expand,
                      color: error != null
                          ? c.danger.face
                          : (disabled ? c.textFaint : c.textMuted),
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
        return PixelPaint(
          minSize: (0, 16),
          painter: (canvas) {
            if (!lit || disabled) return;
            canvas
              ..rect(
                2,
                0,
                canvas.width - 4,
                canvas.height,
                Color.lerp(c.surface.face, c.surface.light, 0.5)!,
              )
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
                    color: disabled ? c.textFaint : c.text,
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
