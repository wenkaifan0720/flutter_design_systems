import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A small button for a choice or a filter.
///
/// With [onSelected] it is on or off, with [onPressed] it does something, and
/// with [onDeleted] it has a delete button.
///
/// ```dart
/// WeChip(
///   label: const Text('Billable'),
///   selected: billable,
///   onSelected: (on) => setState(() => billable = on),
/// )
/// ```
///
/// {@category Inputs}
class WeChip extends StatelessWidget {
  /// A chip with [label].
  const WeChip({
    super.key,
    required this.label,
    this.count,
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

  /// A number after the label, such as how many results a filter has.
  final String? count;

  /// Whether it is selected.
  final bool selected;

  /// Called with the new value when pressed. Without it and [onPressed], the
  /// chip only shows something.
  final ValueChanged<bool>? onSelected;

  /// Called when pressed, for a chip that isn't on or off.
  final VoidCallback? onPressed;

  /// Called when its delete button is pressed; null shows no button.
  final VoidCallback? onDeleted;

  /// The name of the delete button for a screen reader; "Delete" and the label
  /// in the app's language when null.
  final String? deleteLabel;

  /// An icon before the label; null for none.
  final Widget? icon;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [WeThemeData.chipStyle].
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    if (onDeleted == null) return _chip(context, null);
    return IntrinsicWidth(
      child: RawListRow(
        control: _cross(context),
        builder: (context, room) =>
            _chip(context, SizedBox(width: 28, height: 0, child: room)),
      ),
    );
  }

  List<WeStyle?> _layers(BuildContext context) => [
    style,
    WeTheme.of(context).chipStyle,
  ];

  Widget _chip(BuildContext context, Widget? room) {
    final change = onSelected;
    final press =
        onPressed ?? (change == null ? null : () => change(!selected));
    if (press == null && enabled) {
      return MergeSemantics(
        child: _face(context, {if (selected) WidgetState.selected}, room),
      );
    }
    return RawButton(
      onPressed: enabled ? press : null,
      selected: selected,
      semanticSelected: change == null ? null : selected,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: WePart.cursor(_layers(context), enabled: enabled),
      builder: (context, states, _) =>
          WePressable(child: _face(context, states, room)),
    );
  }

  Widget _face(BuildContext context, Set<WidgetState> states, Widget? room) {
    final part = WePart(context, _layers(context), states);
    final c = part.colors;
    final ink = part.ink(c.ink);
    final least = part.look.minimumSize;
    final glyph = icon;
    return part.surface(
      WeFace(
        fill: selected ? c.inkOff : c.fill,
        veil: part.veil,
        radius: part.corners.small,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: least?.width ?? 0,
          minHeight: least?.height ?? part.smallHeight,
        ),
        child: Padding(
          padding: part.padding(
            EdgeInsetsDirectional.fromSTEB(
              12,
              part.smallRoom,
              room == null ? 12 : 2,
              part.smallRoom,
            ),
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: weWords(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (glyph != null) ...[glyph, const SizedBox(width: 4)],
                  Flexible(child: label),
                  if (count case final number?) ...[
                    const SizedBox(width: 4),
                    Text(number, style: TextStyle(color: part.ink(c.inkMuted))),
                  ],
                  ?room,
                ],
              ),
              style: part.text(
                part.type.smallLabel.copyWith(
                  fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                ),
                ink,
              ),
              icon: part.iconInk(ink),
              iconSize: part.look.iconSize ?? 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _cross(BuildContext context) {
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
        final part = WePart(context, [
          for (final layer in _layers(context)) weItemStyle(layer),
        ], states);
        return WePressable(
          minSize: Size.square(
            RawTapTargets.of(context).inputOn() == RawInput.touch ? 44 : 24,
          ),
          child: part.surface(
            WeFace(veil: part.veil, radius: part.corners.tag),
            child: SizedBox.square(
              dimension: 24,
              child: Center(
                child: WeIcon(
                  WeIcons.close,
                  size: 14,
                  color: part.iconInk(part.colors.inkMuted),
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
