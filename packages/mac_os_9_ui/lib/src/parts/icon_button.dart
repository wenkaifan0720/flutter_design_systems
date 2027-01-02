import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/align.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'bevel_button.dart';
import 'common.dart';
import 'joint.dart';

/// A small button with an icon and no text.
///
/// Give it a [semanticLabel], and a [MacOs9Tooltip] where a mouse is used.
///
/// ```dart
/// MacOs9IconButton(
///   icon: const MacOs9Icon(MacOs9Icons.add),
///   semanticLabel: 'New task',
///   onPressed: add,
/// )
/// ```
///
/// {@category Buttons}
class MacOs9IconButton extends StatelessWidget {
  /// A button with [icon].
  const MacOs9IconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.semanticLabel,
    this.isSelected,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  });

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// The icon, 16 pixels wide and high. It grows with the text.
  final Widget icon;

  /// The name for a screen reader.
  final String semanticLabel;

  /// As [MacOs9BevelButton.isSelected].
  final bool? isSelected;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [MacOs9ThemeData.bevelButtonStyle], as for a
  /// [MacOs9BevelButton].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final times = macOs9TimesOf(context, theme.textTheme.body);
    final (beside, above) = MacOs9Theme.isTouched(context) ? (18, 14) : (7, 4);
    final pixel = theme.pixelSize;
    // Joined ones are as large as a finger needs.
    final least =
        MacOs9Theme.isTouched(context) &&
            MacOs9Joint.of(context) != MacOs9Joint.none
        ? macOs9TouchHeight
        : 0;
    final size = Size(
      math.max(least, beside + 16 * times) * pixel,
      math.max(least, above + 16 * times) * pixel,
    );
    return MacOs9BevelButton(
      onPressed: onPressed,
      isSelected: isSelected,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      statesController: statesController,
      style: (style ?? const MacOs9Style()).merge(
        MacOs9Style(
          padding: const WidgetStatePropertyAll(EdgeInsets.zero),
          minimumSize: WidgetStatePropertyAll(size),
        ),
      ),
      child: MacOs9Align(
        child: macOs9Icon(
          context,
          icon,
          times: times,
          disabled: onPressed == null,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
