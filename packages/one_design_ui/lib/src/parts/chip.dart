import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A small choice or filter that can be on or off. With [onPressed] it is a
/// button, and with [onDeleted] it can be removed.
///
/// ```dart
/// OneChip(
///   label: const Text('Billable'),
///   selected: billable,
///   onSelected: (on) => setState(() => billable = on),
/// )
/// ```
///
/// {@category Inputs}
class OneChip extends StatelessWidget {
  /// A chip that says [label].
  const OneChip({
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

  /// What is before the label: an icon, or a round picture 20 wide.
  final Widget? icon;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its style, over [OneThemeData.chipStyle]: the background, the outline, the text, the icon, the corners, the space
  /// inside, the smallest size and the mouse cursor.
  final OneStyle? style;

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
    final theme = OneTheme.of(context);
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
      mouseCursor: OnePart.cursor(layers, enabled: enabled && press != null),
      builder: (context, given, _) {
        // A chip that only says something is not off.
        final states = {
          for (final state in given)
            if (state != WidgetState.disabled || !enabled) state,
          if (!enabled) WidgetState.disabled,
        };
        final part = OnePart(context, layers, states);
        final c = part.colors;
        // On a card it is grey, on a page as white as a card.
        final off = part.ground == OneGroundKind.card
            ? part.ground.fillColor(c)
            : part.ground.cardColor(c);
        final on = Color.lerp(
          c.card,
          part.accent,
          part.isStrong ? 0.18 : (c.isDark ? 0.36 : 0.384),
        )!;
        final ink = _ink(part);
        final least = part.look.minimumSize;
        final glyph = icon;
        final fill = selected ? on : off;
        return OnePressable(
          // Several stand close together: each is as large as it is drawn.
          minSize: Size.zero,
          child: part.surface(
            OneFace(
              fill: part.isDisabled ? part.faded(fill) : fill,
              radius: 100,
              edge: selected ? Color.lerp(on, part.accent, 0.22) : null,
              edgeWidth: selected ? 0.7 : 0,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: least?.width ?? 0,
                minHeight: least?.height ?? part.height(36),
              ),
              child: Padding(
                padding: part.padding(
                  EdgeInsetsDirectional.fromSTEB(
                    glyph == null ? 13 : 12.5,
                    5,
                    room != null ? 4 : (glyph == null ? 13 : 16),
                    5,
                  ),
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: OneWords(
                    style: part
                        .text(oneWeight(theme.textTheme.control, 600), ink)
                        .copyWith(color: ink),
                    iconSize: part.look.iconSize ?? 20,
                    child: glyph == null && room == null
                        ? label
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (glyph != null) ...[
                                glyph,
                                const SizedBox(width: 7),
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
  Color _ink(OnePart part) => part.ink(
    !selected
        ? part.colors.ink
        : part.colors.isDark
        ? part.accentInk
        : Color.lerp(part.accentInk, const Color(0xFF000000), 0.2)!,
  );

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
        final part = OnePart(context, [
          for (final layer in [style, OneTheme.of(context).chipStyle])
            oneItemStyle(layer),
        ], states);
        return OnePressable(
          // As high as the chip, up to its end.
          minSize: Size.square(
            RawTapTargets.of(context).inputOn() == RawInput.touch ? 36 : 24,
          ),
          child: part.surface(
            const OneFace(fill: Color(0x00000000), radius: 100),
            child: SizedBox.square(
              dimension: 24,
              child: Center(
                child: OneIcon(
                  OneIcons.close,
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}
