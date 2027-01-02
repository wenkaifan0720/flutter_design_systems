import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'held_mouse.dart';
import 'list_surface.dart';
import 'scroll_behavior.dart';
import 'select.dart';
import 'unroll.dart';

/// A button that opens a list of [items] below it: all of a [Win95Select], or what
/// stands inside another field, such as the currency beside an amount.
class Win95DropDown<T extends Object> extends StatelessWidget {
  /// The list of [items], with the button that [faceBuilder] draws.
  const Win95DropDown({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.isNamedOutside = false,
    this.isWide = true,
    this.focusNode,
    this.statesController,
    this.mouseCursor,
    this.listStyle,
    required this.faceBuilder,
  });

  /// The options, in order.
  final List<Win95SelectItem<T>> items;

  /// The chosen value.
  final T? value;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether a label round it says [semanticLabel] already.
  final bool isNamedOutside;

  /// Whether the list is as wide as the button, and not as its longest row.
  final bool isWide;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// The mouse cursor over the button.
  final MouseCursor? mouseCursor;

  /// The style of the list.
  final Win95Style? listStyle;

  /// Draws the button, with the chosen item.
  final Widget Function(
    BuildContext context,
    Set<WidgetState> states,
    Win95SelectItem<T>? chosen, {
    required bool isOpen,
  })
  faceBuilder;

  Win95SelectItem<T>? _item(T? option) {
    for (final item in items) {
      if (item.value == option) return item;
    }
    return null;
  }

  String _label(T option) => _item(option)?.label ?? '$option';

  // As wide as the longest row, with room for a scroll bar.
  double _widthOf(BuildContext context) {
    final theme = Win95Theme.of(context);
    final words = Win95StyleOf([
      listStyle,
      theme.listStyle,
    ], const {}).text(theme.textTheme.body);
    final longest = [
      for (final item in items) win95WidthOf(context, item.label, words),
    ].fold(40, math.max);
    return Win95Grid.of(context)
            .size(longest + (Win95Theme.isTouched(context) ? 28 : 10)) +
        win95ScrollBarRoom(context);
  }

  @override
  Widget build(BuildContext context) {
    // Chooses in the open list, for a mouse that is let go on a row.
    ValueChanged<T>? choose;
    return RawSelect<T>(
      options: [for (final item in items) item.value],
      value: value,
      onChanged: onChanged,
      focusNode: focusNode,
      semanticLabel: semanticLabel,
      displayStringForOption: _label,
      isOptionEnabled: (option) => _item(option)?.enabled ?? true,
      pointerOpenPlace: RawSelectOpenPlace.chosen,
      presentation: RawSelectPopover<T>(
        motion: win95MotionOf(context),
        closeMotion: RawMotion.none,
        placement: RawPopoverPlacement(
          gap: 0,
          margin: 0,
          matchAnchorWidth: isWide,
          maxWidth: double.infinity,
        ),
        surfaceBuilder: (context, info, menu) {
          choose = menu.choose;
          final list = Win95ListSurface(
            style: listStyle,
            child: menu.buildList(context),
          );
          return Win95Unroll(
            animation: info.animation,
            from: () => win95EdgeAt(info.side),
            child: isWide
                ? list
                : SizedBox(
                    width: math.min(_widthOf(context), info.maxSize.width),
                    child: list,
                  ),
          );
        },
      ),
      fieldBuilder: (context, field) => Win95HeldMouse(
        isOpen: field.isOpen,
        isList: true,
        toggle: onChanged == null ? null : ([_]) => field.toggle?.call(),
        builder: (context, toggle) => RawTapTargetPadding(
          child: RawButton(
            focusNode: field.focusNode,
            statesController: statesController,
            onPressed: toggle,
            focusOnClick: true,
            expanded: field.isOpen,
            semanticLabel: isNamedOutside ? null : semanticLabel,
            semanticValue: field.label,
            excludeSemantics: !isWide,
            mouseCursor: mouseCursor,
            builder: (context, states, _) => faceBuilder(
              context,
              states,
              _item(value),
              isOpen: field.isOpen,
            ),
          ),
        ),
      ),
      optionBuilder: (context, option, states) => MetaData(
        metaData: Win95HeldRow(
          states.contains(WidgetState.disabled)
              ? null
              : () => choose?.call(option),
        ),
        child: Win95ListRow(
          label: _label(option),
          icon: _item(option)?.icon,
          states: states,
          style: listStyle,
          dotted: !Win95Theme.isTouched(context),
        ),
      ),
    );
  }
}
