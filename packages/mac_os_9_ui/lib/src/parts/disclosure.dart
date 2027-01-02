import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'triangle.dart';
import 'window_scope.dart';

/// A label with a triangle before it, which shows and hides what is below, such as
/// the options of a dialog that only a few people need.
///
/// ```dart
/// MacOs9Disclosure(
///   label: const Text('More Options'),
///   child: const MoreOptions(),
/// )
/// ```
///
/// {@category Windows}
class MacOs9Disclosure extends StatelessWidget {
  /// A label that shows and hides [child].
  const MacOs9Disclosure({
    super.key,
    required this.label,
    this.value,
    this.isExpanded,
    this.initiallyExpanded = false,
    this.onChanged,
    required this.child,
  });

  /// The label, usually a [Text].
  final Widget label;

  /// What stands for it in a [MacOs9Accordion].
  final Object? value;

  /// Whether [child] shows; null lets it keep that itself, from
  /// [initiallyExpanded] on.
  final bool? isExpanded;

  /// Whether [child] shows at first, when [isExpanded] is null.
  final bool initiallyExpanded;

  /// Called when the user shows or hides [child].
  final ValueChanged<bool>? onChanged;

  /// What it shows and hides.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final words = theme.textTheme.body;
    final times = macOs9TimesOf(context, words);
    final line = macOs9LineOf(context, words);
    return RawDisclosure(
      value: value,
      expanded: isExpanded,
      initiallyExpanded: initiallyExpanded,
      onExpansionChanged: onChanged,
      motion: RawMotion.none,
      headerBuilder: (context, details) => Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: RawTapTargetPadding(
          alignment: AlignmentDirectional.centerStart,
          child: RawButton(
            onPressed: details.toggle,
            mouseCursor: SystemMouseCursors.basic,
            builder: (context, own, _) {
              final states = macOs9Shown(context, own);
              final disabled = states.contains(WidgetState.disabled);
              final pressed = states.contains(WidgetState.pressed);
              final open = details.isExpanded;
              return MacOs9Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MacOs9Paint(
                    painter: (canvas) {
                      if (states.contains(WidgetState.focused)) {
                        macOs9FocusLines(
                          canvas,
                          0,
                          1,
                          canvas.width,
                          canvas.height - 2,
                          c.focus,
                        );
                      }
                      final sign = open
                          ? macOs9OpenTriangle
                          : macOs9ClosedTriangle;
                      canvas.picture(
                        sign,
                        open ? 1 * times : 3 * times,
                        (canvas.height - sign.height * times) ~/ 2,
                        c,
                        times: times,
                        color: disabled
                            ? c.shades[8]
                            : pressed
                            ? c.accent.deep
                            : null,
                      );
                    },
                    child: SizedBox(
                      width: grid.size(13 * times),
                      height: grid.size(line),
                    ),
                  ),
                  SizedBox(width: grid.size(5 * times)),
                  Flexible(
                    child: macOs9Label(
                      label,
                      style: words,
                      color: disabled ? c.disabledText : c.text,
                      maxLines: null,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
      bodyBuilder: (context, _) => macOs9Padding(
        context,
        child,
        start: 18 * times,
        top: 6,
        bottom: MacOs9Theme.isTouched(context) ? 8 : 0,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty(
        'isExpanded',
        value: isExpanded,
        ifTrue: 'expanded',
        ifFalse: 'collapsed',
      ),
    );
  }
}
