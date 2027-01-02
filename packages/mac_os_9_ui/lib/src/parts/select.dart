import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'arrow_button.dart';
import 'avatar.dart';
import 'blink.dart';
import 'button.dart';
import 'common.dart';
import 'field.dart';
import 'held_mouse.dart';
import 'menu_surface.dart';
import 'window_scope.dart';

/// An option of a [MacOs9Select].
///
/// {@category Forms}
@immutable
class MacOs9SelectItem<T> {
  /// An option with [value] and [label].
  const MacOs9SelectItem({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
  });

  /// The value.
  final T value;

  /// The text.
  final String label;

  /// A picture before the text, 16 pixels large; null for none.
  final Widget? icon;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A pop-up button: it shows one of several options and opens a menu of them,
/// with the current one over the button. Typed letters choose too.
///
/// It is as wide as its widest option, or fills the width it is given. For a
/// field to type in, use a [MacOs9Combobox].
///
/// ```dart
/// MacOs9Select<String>(
///   labelText: 'Sort by:',
///   items: const [
///     MacOs9SelectItem(value: 'name', label: 'Name'),
///     MacOs9SelectItem(value: 'date', label: 'Date Modified'),
///   ],
///   value: order,
///   onChanged: (value) => setState(() => order = value),
/// )
/// ```
///
/// {@category Forms}
class MacOs9Select<T extends Object> extends StatelessWidget {
  /// A pop-up button with [items] and [value] chosen.
  const MacOs9Select({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.labelWidth,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
    this.menuStyle,
  });

  /// The options, in order.
  final List<MacOs9SelectItem<T>> items;

  /// The chosen value.
  final T? value;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label.
  final String? labelText;

  /// The width of the label before it, as in [MacOs9Field.labelWidth]; null puts
  /// it above.
  final int? labelWidth;

  /// A note under it that helps.
  final String? helperText;

  /// What is wrong, in place of [helperText].
  final String? errorText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [MacOs9ThemeData.selectStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `minimumSize`,
  /// `textStyle` and `mouseCursor`.
  final MacOs9Style? style;

  /// The style of its menu, over [MacOs9ThemeData.menuStyle].
  final MacOs9Style? menuStyle;

  @override
  Widget build(BuildContext context) => MacOs9Field(
    labelText: labelText,
    labelWidth: labelWidth,
    helperText: helperText,
    errorText: errorText,
    enabled: onChanged != null,
    focusNode: focusNode,
    child: MacOs9PopUpButton<T>(
      items: items,
      value: value,
      onChanged: onChanged,
      semanticLabel: semanticLabel ?? labelText,
      isNamed: labelText != null,
      focusNode: focusNode,
      statesController: statesController,
      style: style,
      menuStyle: menuStyle,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T?>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

/// A pop-up button without a label: the inside of a [MacOs9Select], and the
/// currency of a [MacOs9MoneyField].
class MacOs9PopUpButton<T extends Object> extends StatelessWidget {
  /// A pop-up button for [items].
  const MacOs9PopUpButton({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.isNamed = false,
    this.signOf,
    this.focusNode,
    this.statesController,
    this.style,
    this.menuStyle,
  });

  /// As [MacOs9Select.items].
  final List<MacOs9SelectItem<T>> items;

  /// As [MacOs9Select.value].
  final T? value;

  /// As [MacOs9Select.onChanged].
  final ValueChanged<T>? onChanged;

  /// The name of the menu for a screen reader, and of the button unless it
  /// [isNamed].
  final String? semanticLabel;

  /// Whether a field round it says its name.
  final bool isNamed;

  /// What stands on the button for a value, such as € for the euro; null for its
  /// label in the menu.
  final String Function(T value)? signOf;

  /// As [MacOs9Select.focusNode].
  final FocusNode? focusNode;

  /// As [MacOs9Select.statesController].
  final WidgetStatesController? statesController;

  /// As [MacOs9Select.style].
  final MacOs9Style? style;

  /// As [MacOs9Select.menuStyle].
  final MacOs9Style? menuStyle;

  int _indexOf(T? option) => items.indexWhere((item) => item.value == option);

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final grid = MacOs9Grid.of(context);
    final layers = [style, theme.selectStyle];
    final words = MacOs9StyleOf(layers, const {}).text(theme.textTheme.body);
    // Chooses in the open menu, for a mouse that is let go on a row.
    ValueChanged<T>? choose;
    final onIt = signOf;
    final shown = onIt == null
        ? items
        : [
            for (final item in items)
              MacOs9SelectItem(value: item.value, label: onIt(item.value)),
          ];
    return MacOs9Blinking(
      builder: (context, blink) => RawSelect<T>(
        options: [for (final item in items) item.value],
        value: value,
        onChanged: onChanged == null
            ? null
            : (option) => blink.choose(
                context,
                '${_indexOf(option)}',
                () => onChanged!(option),
              ),
        focusNode: focusNode,
        semanticLabel: semanticLabel,
        displayStringForOption: (option) => items[_indexOf(option)].label,
        isOptionEnabled: (option) => items[_indexOf(option)].enabled,
        pointerOpenPlace: RawSelectOpenPlace.chosen,
        mouseCursor: SystemMouseCursors.basic,
        presentation: RawSelectPopover<T>(
          consumeOutsideTaps: true,
          motion: RawMotion.none,
          closeMotion: MacOs9Blinking.closeMotionOf(context),
          placement: const RawPopoverPlacement(
            gap: 0,
            margin: 0,
            matchAnchorWidth: false,
            maxWidth: double.infinity,
          ),
          positionDelegate: (place) => _over(context, place),
          surfaceBuilder: (context, info, menu) {
            choose = menu.choose;
            return MacOs9BlinkingSurface(
              blink: blink,
              animation: info.animation,
              child: MacOs9MenuSurface(
                maxSize: info.maxSize,
                // Up to the arrows, which its shadow touches.
                minWidth:
                    grid.round(info.anchorRect.width) -
                    macOs9ArrowsWidth(context, words) +
                    2,
                style: menuStyle,
                rows: [menu.buildList(context)],
              ),
            );
          },
        ),
        fieldBuilder: (context, field) => MacOs9HeldMouse(
          isOpen: field.isOpen,
          toggle: onChanged == null ? null : field.toggle,
          builder: (context, toggle) => RawTapTargetPadding(
            child: RawButton(
              focusNode: field.focusNode,
              statesController: statesController,
              onPressed: toggle,
              expanded: field.isOpen,
              semanticLabel: isNamed ? null : semanticLabel,
              semanticValue: field.label,
              // A sign isn't read where its name is.
              excludeSemantics: onIt != null,
              mouseCursor: macOs9Cursor(layers),
              builder: (context, states, _) => MacOs9PopUpFace(
                items: shown,
                chosen: shown.where((item) => item.value == value).firstOrNull,
                isOpen: field.isOpen,
                states: states,
                layers: layers,
              ),
            ),
          ),
        ),
        optionBuilder: (context, option, states) {
          final index = _indexOf(option), item = items[index];
          return MetaData(
            metaData: MacOs9HeldRow(
              item.enabled ? () => choose?.call(option) : null,
            ),
            child: ListenableBuilder(
              listenable: blink,
              builder: (context, _) => MacOs9MenuRow(
                label: item.label,
                icon: item.icon,
                isChecked: option == value,
                isLit: blink.shows('$index'),
                // The tick alone says which one is the current.
                states: states.difference(const {WidgetState.selected}),
                style: menuStyle,
              ),
            ),
          );
        },
      ),
    );
  }

  // The place of the menu: the row of the current option over the button.
  Offset _over(BuildContext context, RawPopoverPositionContext place) {
    final grid = MacOs9Grid.of(context);
    final chosen = math.max(0, _indexOf(value));
    final before = items
        .take(chosen)
        .fold(0, (height, item) => height + _heightOf(context, item));
    final button = place.anchorRect, size = place.surfaceSize;
    final height = grid.round(button.height);
    final row = _heightOf(context, items[chosen]);
    final top = (height - row - 2) ~/ 2 - 1 - before;
    final bounds = place.bounds;
    return Offset(
      place.textDirection == TextDirection.rtl
          ? button.right - size.width
          : button.left,
      math.max(
        bounds.top,
        math.min(button.top + top * grid.unit, bounds.bottom - size.height),
      ),
    );
  }

  int _heightOf(BuildContext context, MacOs9SelectItem<T> item) =>
      MacOs9MenuRow.heightOf(context, hasIcon: item.icon != null, menuStyle);
}

/// How a pop-up button looks.
class MacOs9PopUpFace extends StatelessWidget {
  /// The button with the label of [chosen], and room for those of all [items].
  const MacOs9PopUpFace({
    super.key,
    required this.items,
    required this.chosen,
    required this.isOpen,
    required this.states,
    required this.layers,
  });

  /// What can stand on it.
  final List<MacOs9SelectItem<Object>> items;

  /// What stands on it.
  final MacOs9SelectItem<Object>? chosen;

  /// Whether its menu is open.
  final bool isOpen;

  /// The states of the button.
  final Set<WidgetState> states;

  /// Its styles.
  final List<MacOs9Style?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final states = macOs9Shown(context, this.states);
    final look = MacOs9StyleOf(layers, states);
    final disabled = states.contains(WidgetState.disabled);
    final touched = MacOs9Theme.isTouched(context);
    final words = look.text(theme.textTheme.body);
    final times = macOs9TimesOf(context, words);
    final line = macOs9LineOf(context, words);
    final (above, below) = macOs9RoomAbout(context, line, 2, 2);
    final arrows = macOs9ArrowsWidth(context, words);
    final start = touched ? 12 : 6;
    final icon = chosen?.icon;
    int sizeOf(Widget? icon) => macOs9IconSizeOf(context, icon, times);
    int before(Widget? icon) => icon == null ? 0 : sizeOf(icon) + 5 * times;
    final wide = items.fold(
      0,
      (width, item) => math.max(
        width,
        before(item.icon) + macOs9WidthOf(context, item.label, words),
      ),
    );
    return MacOs9Paint(
      minSize:
          look.pixelMinimumSize(grid) ??
          (start + wide + 9 + arrows, above + line + below),
      painter: (canvas) {
        if (states.contains(WidgetState.focused) && !isOpen) {
          macOs9RoundFocus(canvas, 0, 0, canvas.width, canvas.height, c);
        }
        macOs9PopUpFace(
          canvas,
          theme,
          arrows: arrows,
          isOpen: isOpen,
          disabled: disabled,
          color: look.backgroundColor,
          times: times,
          touched: touched,
        );
      },
      child: Stack(
        children: [
          macOs9Padding(
            context,
            macOs9Label(
              Text(chosen?.label ?? ''),
              style: words,
              color: disabled ? c.disabledText : look.foregroundColor ?? c.text,
            ),
            start: start + before(icon),
            top: above,
            end: arrows + 2,
            bottom: below,
          ),
          if (icon != null)
            PositionedDirectional(
              // A larger picture is nearer to the edge.
              start: grid.size(start - (sizeOf(icon) - 16 * times) ~/ 2),
              top: grid.size((above + line + below - sizeOf(icon)) ~/ 2),
              width: grid.size(sizeOf(icon)),
              height: grid.size(sizeOf(icon)),
              child: ExcludeSemantics(
                child: sizeOf(icon) == 16 * times
                    ? macOs9Icon(context, icon, times: times)
                    : icon,
              ),
            ),
        ],
      ),
    );
  }
}
