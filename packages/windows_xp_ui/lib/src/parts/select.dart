import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'access_text.dart';
import 'common.dart';
import 'field.dart';
import 'list_surface.dart';
import 'select_face.dart';
import 'unroll.dart';

/// An option of a [WinXpSelect].
///
/// {@category Forms}
@immutable
class WinXpSelectItem<T> {
  /// An option with [value] and [label].
  const WinXpSelectItem({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
  });

  /// The value.
  final T value;

  /// The text.
  final String label;

  /// A picture before the text, 16 pixels wide and high. With a finger there is
  /// room for 28.
  final Widget? icon;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A field to choose one of several options in a list that opens below it. Typed
/// letters choose too. For a field to type in, use a [WinXpCombobox].
///
/// ```dart
/// WinXpSelect<String>(
///   labelText: 'Look in:',
///   items: const [
///     WinXpSelectItem(value: 'desktop', label: 'Desktop'),
///     WinXpSelectItem(value: 'documents', label: 'My documents'),
///   ],
///   value: folder,
///   onChanged: (value) => setState(() => folder = value),
/// )
/// ```
///
/// {@category Forms}
class WinXpSelect<T extends Object> extends StatelessWidget {
  /// A select with [items] and [value] chosen.
  const WinXpSelect({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
    this.listStyle,
  });

  /// The options, in order.
  final List<WinXpSelectItem<T>> items;

  /// The chosen value.
  final T? value;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label above it. The letter after an `&` is its access key, as in a
  /// [WinXpAccessText].
  final String? labelText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [WinXpThemeData.selectStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `minimumSize`,
  /// `textStyle` and `mouseCursor`.
  final WinXpStyle? style;

  /// The style of its list, over [WinXpThemeData.listStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `overlayColor` and
  /// `textStyle`.
  final WinXpStyle? listStyle;

  WinXpSelectItem<T>? _item(T option) {
    for (final item in items) {
      if (item.value == option) return item;
    }
    return null;
  }

  String _label(T option) => _item(option)?.label ?? '$option';

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final layers = [style, theme.selectStyle];
    return WinXpField(
      labelText: labelText,
      enabled: onChanged != null,
      focusNode: focusNode,
      child: RawSelect<T>(
        options: [for (final item in items) item.value],
        value: value,
        onChanged: onChanged,
        focusNode: focusNode,
        semanticLabel: semanticLabel ?? WinXpAccessWords.plain(labelText),
        displayStringForOption: _label,
        isOptionEnabled: (option) => _item(option)?.enabled ?? true,
        pointerOpenPlace: RawSelectOpenPlace.chosen,
        presentation: RawSelectPopover<T>(
          motion: winXpMotionOf(context),
          closeMotion: RawMotion.none,
          placement: const RawPopoverPlacement(gap: 0, margin: 0),
          surfaceBuilder: (context, info, menu) => WinXpUnroll(
            animation: info.animation,
            from: () => winXpEdgeAt(info.side),
            child: WinXpListSurface(
              style: listStyle,
              child: menu.buildList(context),
            ),
          ),
        ),
        fieldBuilder: (context, field) => _HeldMouse(
          isOpen: field.isOpen,
          toggle: onChanged == null ? null : field.toggle,
          builder: (context, toggle) => RawTapTargetPadding(
            child: RawButton(
              focusNode: field.focusNode,
              statesController: statesController,
              onPressed: toggle,
              focusOnClick: true,
              expanded: field.isOpen,
              semanticLabel: labelText == null ? semanticLabel : null,
              semanticValue: field.label,
              mouseCursor: winXpCursor(layers),
              builder: (context, states, _) {
                final chosen = value;
                return WinXpSelectFace(
                  label: field.label,
                  icon: chosen is T ? _item(chosen)?.icon : null,
                  isOpen: field.isOpen,
                  states: states,
                  layers: layers,
                );
              },
            ),
          ),
        ),
        optionBuilder: (context, option, states) => MetaData(
          metaData: _Option(
            states.contains(WidgetState.disabled)
                ? null
                : () => onChanged?.call(option),
          ),
          child: WinXpListRow(
            label: _label(option),
            icon: _item(option)?.icon,
            states: states,
            style: listStyle,
          ),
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

// An option of an open list, for a mouse that is let go over it.
class _Option {
  const _Option(this.choose);

  final VoidCallback? choose;
}

// Opens the list as the mouse is pressed. Held, the mouse can go on to an option
// and chooses it when it is let go. A finger opens the list with a tap.
class _HeldMouse extends StatefulWidget {
  const _HeldMouse({
    required this.isOpen,
    required this.toggle,
    required this.builder,
  });

  final bool isOpen;
  final VoidCallback? toggle;
  final Widget Function(BuildContext context, VoidCallback? toggle) builder;

  @override
  State<_HeldMouse> createState() => _HeldMouseState();
}

class _HeldMouseState extends State<_HeldMouse> {
  bool _held = false;

  void _down(PointerDownEvent event) {
    if (event.kind != PointerDeviceKind.mouse ||
        event.buttons != kPrimaryButton ||
        widget.toggle == null) {
      return;
    }
    _held = true;
    widget.toggle!();
  }

  void _up(PointerUpEvent event) {
    if (!_held) return;
    // After the press itself has heard that it is over.
    scheduleMicrotask(() => _held = false);
    if (!widget.isOpen) return;
    final under = HitTestResult();
    WidgetsBinding.instance.hitTestInView(under, event.position, event.viewId);
    for (final entry in under.path) {
      if (entry.target case RenderMetaData(metaData: final _Option option)) {
        option.choose?.call();
        if (option.choose != null) widget.toggle?.call();
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _down,
    onPointerUp: _up,
    onPointerCancel: (_) => _held = false,
    child: widget.builder(
      context,
      widget.toggle == null
          ? null
          : () {
              if (!_held) widget.toggle?.call();
            },
    ),
  );
}
