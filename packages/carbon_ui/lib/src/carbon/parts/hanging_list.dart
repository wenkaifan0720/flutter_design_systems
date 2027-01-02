/// The list that hangs from a field or from a button in it. Not exported.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../entry.dart' show CarbonSelectItem;
import '../theme.dart';
import 'menu.dart';
import 'styled.dart';

/// A button in a field with a list that hangs from the whole field.
class CarbonHangingList extends StatelessWidget {
  /// A list below the field that [buttonBuilder]'s button is in.
  const CarbonHangingList({
    super.key,
    required this.semanticLabel,
    required this.boxWidth,
    required this.isFirst,
    required this.textDirection,
    this.arrowKeyNavigation = false,
    required this.buttonBuilder,
    required this.listBuilder,
  });

  /// The name of the list for a screen reader.
  final String semanticLabel;

  /// The width of the field's box.
  final double Function() boxWidth;

  /// Whether the button is at the start of the box, not at its end.
  final bool isFirst;

  /// The direction of the list, which the box may not have.
  final TextDirection textDirection;

  /// Whether the arrow keys move between the rows.
  final bool arrowKeyNavigation;

  /// Builds the button.
  final RawOverlayAnchorBuilder buttonBuilder;

  /// Builds what the list shows, on a panel.
  final RawPopoverOverlayBuilder listBuilder;

  @override
  Widget build(BuildContext context) {
    final spring = CarbonMotion.of(context).panelSpring;
    return RawPopover(
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      arrowKeyNavigation: arrowKeyNavigation,
      semanticLabel: semanticLabel,
      placement: RawPopoverPlacement(
        gap: 0,
        margin: CarbonSpacing.spacing03,
        align: isFirst ? RawPopoverAlign.start : RawPopoverAlign.end,
        matchAnchorWidth: false,
      ),
      anchorBuilder: buttonBuilder,
      overlayBuilder: (context, info) => Directionality(
        textDirection: textDirection,
        child: SizedBox(
          // As wide as the field, and wide enough for a name in a narrow one.
          width: math.min(
            boxWidth().clamp(carbonMenuMaxWidth, 480),
            info.maxSize.width,
          ),
          child: Builder(builder: (context) => listBuilder(context, info)),
        ),
      ),
    );
  }
}

/// The options of a select, on their panel.
class CarbonSelectList<T> extends StatelessWidget {
  /// The list of [items], with [value] chosen.
  const CarbonSelectList({
    super.key,
    required this.info,
    required this.items,
    required this.value,
    required this.onChanged,
    required this.styles,
  });

  /// The popover it is in.
  final RawPopoverInfo info;

  /// The options.
  final List<CarbonSelectItem<T>> items;

  /// The chosen one.
  final T? value;

  /// Called with another one, once the list has closed.
  final ValueChanged<T>? onChanged;

  /// Its styles, the first over the last.
  final List<RawStyle?> styles;

  @override
  Widget build(BuildContext context) {
    final panel = RawStyleOf(styles, const {});
    final hasChosen = items.any((item) => item.value == value);
    return CarbonPanelReveal(
      animation: info.animation,
      below: info.side != RawPopoverSide.above,
      child: CarbonPanel(
        style: panel,
        maxHeight: carbonMenuHeight(panel, info.maxSize.height),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final item in items)
              RawButton(
                onPressed: !item.enabled
                    ? null
                    : () {
                        info.close();
                        onChanged?.call(item.value);
                      },
                autofocus: item.value == value,
                selected: item.value == value,
                semanticSelected: item.value == value,
                semanticLabel: item.label,
                excludeSemantics: true,
                mouseCursor: carbonCursor(styles),
                builder: (_, states, _) => Builder(
                  builder: (context) => CarbonMenuRow(
                    styles: styles,
                    label: item.label,
                    enabled: item.enabled,
                    content: item.child,
                    selected: item.value == value,
                    // Carbon's outline stands on the value as the list
                    // opens, with a press too, and goes with the keys;
                    // the pointer's row fills by itself.
                    focused: hasChosen
                        ? Focus.of(context).hasPrimaryFocus
                        : states.contains(WidgetState.focused),
                    isOption: true,
                    highlighted:
                        states.contains(WidgetState.hovered) ||
                        states.contains(WidgetState.pressed),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
