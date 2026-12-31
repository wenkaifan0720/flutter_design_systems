import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';

/// A small choice or filter that can be on or off. With [onPressed] it is a
/// button, and with [onDeleted] it can be removed.
///
/// ```dart
/// HyperChip(
///   label: const Text('Billable'),
///   selected: billable,
///   onSelected: (on) => setState(() => billable = on),
/// )
/// ```
///
/// {@category Inputs}
class HyperChip extends StatelessWidget {
  /// A chip that says [label].
  const HyperChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onSelected,
    this.onPressed,
    this.onDeleted,
    this.deleteLabel,
    this.icon,
    this.enabled = true,
    this.focusNode,
    this.statesController,
    this.style,
  }) : assert(
         onSelected == null || onPressed == null,
         'a press chooses the chip or acts, not both',
       );

  /// The label.
  final Widget label;

  /// Whether it is on.
  final bool selected;

  /// Called with the new value. Without it and [onPressed] the chip is only a
  /// label.
  final ValueChanged<bool>? onSelected;

  /// Called when pressed, for a chip that is a button.
  final VoidCallback? onPressed;

  /// Called by its remove button; null shows none.
  final VoidCallback? onDeleted;

  /// The name of the remove button for a screen reader; null is "Delete" in the
  /// app's language with the label.
  final String? deleteLabel;

  /// The icon before the label.
  final Widget? icon;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its style, over [HyperThemeData.chipStyle]: the background, the outline,
  /// the text, the icon, the corners, the space inside, the smallest size and
  /// the mouse cursor.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) => onDeleted == null
      ? _chip(context, null)
      : IntrinsicWidth(
          child: RawListRow(
            control: _remove(context),
            builder: (context, room) =>
                _chip(context, SizedBox(width: 28, height: 0, child: room)),
          ),
        );

  Widget _chip(BuildContext context, Widget? room) {
    final theme = HyperTheme.of(context);
    final layers = [style, theme.chipStyle];
    final change = onSelected;
    final press =
        onPressed ?? (change == null ? null : () => change(!selected));
    return RawButton(
      onPressed: enabled ? press : null,
      selected: selected,
      semanticSelected: change == null ? null : selected,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: HyperPart.cursor(layers, enabled: enabled && press != null),
      builder: (context, given, _) {
        // A chip that only says something is not off.
        final states = {
          for (final state in given)
            if (state != WidgetState.disabled || !enabled) state,
          if (!enabled) WidgetState.disabled,
        };
        final part = HyperPart(context, layers, states);
        final c = part.colors;
        final ink = _ink(part);
        final least = part.look.minimumSize;
        final glyph = icon;
        return HyperPressable(
          child: part.surface(
            selected
                ? hyperAccentFace(part, radius: 100)
                : HyperFace(
                    fill: switch (part.ground) {
                      HyperGroundKind.page => c.isScene ? c.fill : c.card,
                      HyperGroundKind.card => c.buttonOnCard,
                      HyperGroundKind.sheet => c.fillOnSheet,
                      HyperGroundKind.glass => c.veil,
                    },
                    radius: 100,
                  ),
            wash: selected ? const Color(0xFF000000) : null,
            foreground: ink,
            builder: (context, ink) => ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: least?.width ?? 0,
                minHeight: least?.height ?? part.height(40),
              ),
              child: Padding(
                padding: part.padding(
                  EdgeInsetsDirectional.fromSTEB(
                    14,
                    5,
                    room == null ? 14 : 6,
                    5,
                  ),
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: HyperWords(
                    fades: false,
                    // Only the chosen one is firm.
                    style: part
                        .text(
                          selected
                              ? theme.textTheme.control
                              : theme.textTheme.secondary.copyWith(
                                  fontSize: theme.textTheme.control.fontSize,
                                  height: theme.textTheme.control.height,
                                ),
                          ink,
                        )
                        .copyWith(color: ink),
                    iconSize: part.look.iconSize ?? 20,
                    child: glyph == null && room == null
                        ? label
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (glyph != null) ...[
                                glyph,
                                const SizedBox(width: 6),
                              ],
                              Flexible(child: label),
                              ?room,
                            ],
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

  // The label's colour.
  Color _ink(HyperPart part) => !selected
      ? part.ink(part.colors.inkMuted)
      : part.isDisabled
      ? part.onAccent.withValues(alpha: part.colors.isDark ? 0.35 : 0.85)
      : part.look.foregroundColor ?? part.onAccent;

  Widget _remove(BuildContext context) {
    final words = switch (label) {
      Text(:final data?) => data,
      Text(:final textSpan?) => textSpan.toPlainText(),
      _ => null,
    };
    final delete = RawWidgetsLocalizations.of(context).deleteButtonTooltip;
    return RawButton(
      onPressed: enabled ? onDeleted : null,
      semanticLabel: deleteLabel ?? [delete, ?words].join(' '),
      builder: (context, states, _) {
        final part = HyperPart(context, [
          for (final layer in [style, HyperTheme.of(context).chipStyle])
            hyperItemStyle(layer),
        ], states);
        return HyperPressable(
          // As high as the chip, up to its end.
          minSize: Size.square(
            RawTapTargets.of(context).inputOn() == RawInput.touch ? 40 : 24,
          ),
          child: part.surface(
            const HyperFace(fill: Color(0x00000000), radius: 100),
            wash: selected ? const Color(0xFF000000) : null,
            child: SizedBox.square(
              dimension: 24,
              child: Center(
                child: HyperIcon(
                  HyperIcons.close,
                  size: 16,
                  applyTextScaling: false,
                  color: selected
                      ? part.look.iconColor ?? _ink(part)
                      : part.iconInk(part.colors.inkMuted),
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
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has('onSelected', onSelected),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(ObjectFlagProperty<VoidCallback>.has('onDeleted', onDeleted))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
