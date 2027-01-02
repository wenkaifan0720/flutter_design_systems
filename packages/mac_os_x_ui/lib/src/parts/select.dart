import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../paint/gels.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'blink.dart';
import 'common.dart';
import 'field.dart';
import 'held_mouse.dart';
import 'menu_surface.dart';

/// An option of a [MacOsXSelect].
///
/// {@category Forms}
@immutable
class MacOsXSelectItem<T> {
  /// An option with [value] and [label].
  const MacOsXSelectItem({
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
/// It is as wide as its widest option, or fills the width it is given.
///
/// ```dart
/// MacOsXSelect<String>(
///   labelText: 'Sort by:',
///   items: const [
///     MacOsXSelectItem(value: 'name', label: 'Name'),
///     MacOsXSelectItem(value: 'date', label: 'Date Modified'),
///   ],
///   value: order,
///   onChanged: (value) => setState(() => order = value),
/// )
/// ```
///
/// {@category Forms}
class MacOsXSelect<T extends Object> extends StatelessWidget {
  /// A pop-up button with [items] and [value] chosen.
  const MacOsXSelect({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.labelWidth,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
    this.menuStyle,
  });

  /// The options, in order.
  final List<MacOsXSelectItem<T>> items;

  /// The chosen value.
  final T? value;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label.
  final String? labelText;

  /// The width of the label before it, as in [MacOsXField.labelWidth]; null puts
  /// it above.
  final double? labelWidth;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [MacOsXThemeData.selectStyle].
  ///
  /// Uses only `foregroundColor`, `minimumSize`, `textStyle` and
  /// `mouseCursor`.
  final MacOsXStyle? style;

  /// The style of its menu, over [MacOsXThemeData.menuStyle].
  final MacOsXStyle? menuStyle;

  int _indexOf(T? option) => items.indexWhere((item) => item.value == option);

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final layers = [style, theme.selectStyle];
    final words = theme.textTheme.body.merge(
      RawStyleOf(layers, const {}).textStyle,
    );
    final scale = macOsXScaleOf(context, words);
    // Chooses in the open menu, for a mouse that is let go on a row.
    ValueChanged<T>? choose;
    return MacOsXField(
      labelText: labelText,
      labelWidth: labelWidth,
      enabled: onChanged != null,
      focusNode: focusNode,
      child: MacOsXBlinking(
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
          semanticLabel: semanticLabel ?? labelText,
          displayStringForOption: (option) => items[_indexOf(option)].label,
          isOptionEnabled: (option) => items[_indexOf(option)].enabled,
          pointerOpenPlace: RawSelectOpenPlace.chosen,
          mouseCursor: SystemMouseCursors.basic,
          presentation: RawSelectPopover<T>(
            motion: RawMotion.none,
            closeMotion: MacOsXBlinking.closeMotionOf(context),
            placement: const RawPopoverPlacement(
              gap: 0,
              margin: 0,
              matchAnchorWidth: false,
              maxWidth: double.infinity,
            ),
            positionDelegate: (place) => _over(context, place, scale),
            surfaceBuilder: (context, info, menu) {
              choose = menu.choose;
              return MacOsXBlinkingSurface(
                blink: blink,
                animation: info.animation,
                child: MacOsXMenuSurface(
                  maxSize: info.maxSize,
                  // Almost up to the end of the button.
                  minWidth:
                      info.anchorRect.width -
                      16 * scale +
                      MacOsXMenuRow.startOf(context, menuStyle),
                  style: menuStyle,
                  child: menu.buildList(context),
                ),
              );
            },
          ),
          fieldBuilder: (context, field) => MacOsXHeldMouse(
            isOpen: field.isOpen,
            toggle: onChanged == null ? null : field.toggle,
            builder: (context, toggle) => RawTapTargetPadding(
              child: RawButton(
                focusNode: field.focusNode,
                statesController: statesController,
                onPressed: toggle,
                expanded: field.isOpen,
                semanticLabel: labelText == null ? semanticLabel : null,
                semanticValue: field.label,
                mouseCursor: macOsXCursor(layers),
                builder: (context, states, _) {
                  final chosen = items.elementAtOrNull(_indexOf(value));
                  return MacOsXPopUpFace(
                    label: chosen?.label,
                    icon: chosen?.icon,
                    widest: items,
                    isOpen: field.isOpen,
                    states: states,
                    layers: layers,
                  );
                },
              ),
            ),
          ),
          optionBuilder: (context, option, states) {
            final index = _indexOf(option), item = items[index];
            return MetaData(
              metaData: MacOsXHeldRow(
                item.enabled ? () => choose?.call(option) : null,
              ),
              child: ListenableBuilder(
                listenable: blink,
                builder: (context, _) => MacOsXMenuRow(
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
      ),
    );
  }

  // The place of the menu: the current row over the button, its words over those
  // of the button.
  Offset _over(
    BuildContext context,
    RawPopoverPositionContext place,
    double scale,
  ) {
    final button = place.anchorRect, size = place.surfaceSize;
    final row = MacOsXMenuRow.heightOf(context, menuStyle);
    final before = math.max(0, _indexOf(value)) * row + MacOsXMenuSurface.edge;
    final out = MacOsXMenuRow.startOf(context, menuStyle) - 8 * scale;
    final bounds = place.bounds;
    return Offset(
      place.textDirection == TextDirection.rtl
          ? button.right + out - size.width
          : button.left - out,
      math.max(
        bounds.top,
        math.min(
          (button.center.dy + 1 - row / 2 - before).roundToDouble(),
          bounds.bottom - size.height,
        ),
      ),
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

/// How a button looks that shows one of several values and opens all of them.
class MacOsXPopUpFace extends StatelessWidget {
  /// A button that shows [label].
  const MacOsXPopUpFace({
    super.key,
    required this.label,
    this.icon,
    this.widest = const [],
    required this.isOpen,
    required this.states,
    required this.layers,
  });

  /// The value; null for none.
  final String? label;

  /// The picture before it.
  final Widget? icon;

  /// The values it has room for.
  final List<MacOsXSelectItem<Object>> widest;

  /// Whether what it opens is open.
  final bool isOpen;

  /// The states it shows.
  final Set<WidgetState> states;

  /// Its styles.
  final List<MacOsXStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf(layers, states);
    final disabled = states.contains(WidgetState.disabled);
    final words = theme.textTheme.body.merge(look.textStyle);
    final scale = macOsXScaleOf(context, words);
    final line = macOsXLineOf(context, words);
    final touched = MacOsXTheme.isTouched(context);
    final height = (touched ? 24 : 21) * scale;
    final end = (22 * scale).roundToDouble();
    final icon = this.icon;
    double before(Widget? icon) => icon == null ? 0 : line + 6;
    final wide = widest.fold(
      label == null ? 0.0 : macOsXWidthOf(context, label!, words),
      (width, item) => math.max(
        width,
        before(item.icon) + macOsXWidthOf(context, item.label, words),
      ),
    );
    final ink = macOsXInk(look.foregroundColor ?? c.text, disabled: disabled);
    return MacOsXPaint(
      minSize: look.minimumSize ?? Size(wide + 16 * scale + end, height),
      painter: (canvas) {
        final MacOsXCanvas(size: Size(:width, :height)) = canvas;
        final opacity = disabled ? .5 : 1.0;
        final x = width - end;
        canvas
          ..gel(
            0,
            0,
            width,
            height,
            MacOsXGelLook(
              MacOsXGels.popup,
              opacity: opacity,
              scale: scale,
              to: x,
            ),
          )
          ..gel(
            0,
            0,
            width,
            height,
            MacOsXGelLook(
              isOpen ? MacOsXGels.popupEndPressed : MacOsXGels.popupEnd,
              opacity: opacity,
              scale: scale,
              from: x,
            ),
          )
          ..rect(
            x,
            scale,
            1,
            height - 2 * scale,
            canvas
                .lit(const Color(0xFF005096))
                .withValues(alpha: .27 * opacity),
          );
        final middle = x + 9.5 * scale, center = height / 2;
        final high = 4.9 * scale;
        final mark = c.text.withValues(alpha: c.text.a * opacity);
        canvas
          ..fill(
            macOsXTriangle(
              middle,
              center - 1.4 * scale - high,
              5 * scale,
              high,
            ),
            mark,
          )
          ..fill(
            macOsXTriangle(
              middle,
              center + .6 * scale + high,
              5 * scale,
              -high,
            ),
            mark,
          );
        if (states.contains(WidgetState.focused) && !isOpen) {
          canvas.ring(
            0,
            0,
            width,
            height,
            MacOsXRing(c.focus, radius: 5 * scale, scale: scale),
          );
        }
      },
      child: Padding(
        // The words stand a little above the middle.
        padding: EdgeInsetsDirectional.only(
          start: 8 * scale,
          end: end + 4,
          bottom: scale,
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              if (icon != null)
                ExcludeSemantics(
                  child: SizedBox.square(
                    dimension: line,
                    child: FittedBox(child: icon),
                  ),
                ),
              Flexible(
                child: macOsXLabel(Text(label ?? ''), style: words, color: ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
