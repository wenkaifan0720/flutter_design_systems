import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'access_text.dart';
import 'common.dart';
import 'field.dart';
import 'held_mouse.dart';
import 'list_surface.dart';
import 'select_face.dart';
import 'unroll.dart';

/// An option of a [Win95Select].
///
/// {@category Forms}
@immutable
class Win95SelectItem<T> {
  /// An option with [value] and [label].
  const Win95SelectItem({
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
/// letters choose too. For a field to type in, use a [Win95Combobox].
///
/// ```dart
/// Win95Select<String>(
///   labelText: 'Look in:',
///   items: const [
///     Win95SelectItem(value: 'desktop', label: 'Desktop'),
///     Win95SelectItem(value: 'documents', label: 'My documents'),
///   ],
///   value: folder,
///   onChanged: (value) => setState(() => folder = value),
/// )
/// ```
///
/// {@category Forms}
class Win95Select<T extends Object> extends StatelessWidget {
  /// A select with [items] and [value] chosen.
  const Win95Select({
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
  final List<Win95SelectItem<T>> items;

  /// The chosen value.
  final T? value;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label above it. The letter after an `&` is its access key, as in a
  /// [Win95AccessText].
  final String? labelText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [Win95ThemeData.selectStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `minimumSize`,
  /// `textStyle` and `mouseCursor`.
  final Win95Style? style;

  /// The style of its list, over [Win95ThemeData.listStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `overlayColor` and
  /// `textStyle`.
  final Win95Style? listStyle;

  Win95SelectItem<T>? _item(T option) {
    for (final item in items) {
      if (item.value == option) return item;
    }
    return null;
  }

  String _label(T option) => _item(option)?.label ?? '$option';

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final layers = [style, theme.selectStyle];
    // Chooses in the open list, for a mouse that is let go on a row.
    ValueChanged<T>? choose;
    return Win95Field(
      labelText: labelText,
      enabled: onChanged != null,
      focusNode: focusNode,
      child: RawSelect<T>(
        options: [for (final item in items) item.value],
        value: value,
        onChanged: onChanged,
        focusNode: focusNode,
        semanticLabel: semanticLabel ?? Win95AccessWords.plain(labelText),
        displayStringForOption: _label,
        isOptionEnabled: (option) => _item(option)?.enabled ?? true,
        pointerOpenPlace: RawSelectOpenPlace.chosen,
        presentation: RawSelectPopover<T>(
          motion: win95MotionOf(context),
          closeMotion: RawMotion.none,
          placement: const RawPopoverPlacement(gap: 0, margin: 0),
          surfaceBuilder: (context, info, menu) {
            choose = menu.choose;
            return Win95Unroll(
              animation: info.animation,
              from: () => win95EdgeAt(info.side),
              child: Win95ListSurface(
                style: listStyle,
                child: menu.buildList(context),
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
              semanticLabel: labelText == null ? semanticLabel : null,
              semanticValue: field.label,
              mouseCursor: win95Cursor(layers),
              builder: (context, states, _) {
                final chosen = value;
                return Win95SelectFace(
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
