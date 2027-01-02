import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A label with a small box before it, which shows and hides what is below, such
/// as the options of a dialog that only a few people need.
///
/// ```dart
/// Win95Disclosure(
///   label: const Text('More options'),
///   child: const MoreOptions(),
/// )
/// ```
///
/// {@category Windows}
class Win95Disclosure extends StatelessWidget {
  /// A label that shows and hides [child].
  const Win95Disclosure({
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

  /// What stands for it in a [Win95Accordion].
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
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final words = theme.textTheme.body;
    final times = win95TimesOf(context, words);
    final line = win95LineOf(context, words);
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
            builder: (context, states, _) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Win95Paint(
                  painter: (canvas) => win95PlusBox(
                    canvas,
                    c,
                    at: (0, (canvas.height - 9 * times) ~/ 2),
                    isOpen: details.isExpanded,
                    times: times,
                  ),
                  child: SizedBox(
                    width: grid.size(9 * times),
                    height: grid.size(line + 2),
                  ),
                ),
                SizedBox(width: grid.size(4 * times)),
                Flexible(
                  child: Win95Paint(
                    foregroundPainter: (canvas) {
                      if (states.contains(WidgetState.focused)) {
                        canvas.dots(0, 0, canvas.width, canvas.height, c.text);
                      }
                    },
                    child: win95Padding(
                      context,
                      win95Label(
                        context,
                        label,
                        style: words,
                        color: states.contains(WidgetState.disabled)
                            ? c.disabledText
                            : c.text,
                      ),
                      start: 2,
                      top: 1,
                      end: 2,
                      bottom: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bodyBuilder: (context, _) => win95Padding(
        context,
        child,
        start: 15 * times,
        top: Win95Theme.isTouched(context) ? 2 : 6,
        bottom: Win95Theme.isTouched(context) ? 8 : 0,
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
        ifTrue: 'open',
        ifFalse: 'closed',
      ),
    );
  }
}
