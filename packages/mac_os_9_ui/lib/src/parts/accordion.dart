import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'disclosure.dart';
import 'list.dart';

/// A list of [MacOs9Disclosure]s under one another that know of each other:
/// with [multiple] false, one that opens closes the one before.
///
/// ```dart
/// MacOs9Accordion<String>(
///   initiallyExpanded: const {'due'},
///   children: const [
///     MacOs9Disclosure(
///       value: 'due',
///       label: Text('When is it due?'),
///       child: Text('On Friday, at the end of the day.'),
///     ),
///   ],
/// )
/// ```
///
/// {@category Lists}
class MacOs9Accordion<T> extends StatelessWidget {
  /// Creates a list of sections that open.
  const MacOs9Accordion({
    super.key,
    required this.children,
    this.multiple = true,
    this.collapsible = true,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.style,
  });

  /// The sections, most often [MacOs9Disclosure]s with a
  /// [MacOs9Disclosure.value] each.
  final List<Widget> children;

  /// Whether several can be open.
  final bool multiple;

  /// Whether the last open one can be closed.
  final bool collapsible;

  /// The values of the open ones, for an app that keeps them itself.
  final Set<T>? expanded;

  /// The values of those that are open at first.
  final Set<T> initiallyExpanded;

  /// Called with the values of the open ones when they change.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// How it differs from the theme's [MacOs9ThemeData.accordionStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final look = MacOs9StyleOf([style, theme.accordionStyle], const {});
    final touched = MacOs9Theme.isTouched(context);
    return RawAccordion<T>(
      multiple: multiple,
      collapsible: collapsible,
      expanded: expanded,
      initiallyExpanded: initiallyExpanded,
      onExpansionChanged: onExpansionChanged,
      child: MacOs9Paint(
        painter: (canvas) =>
            macOs9ListFrame(canvas, c, ground: look.backgroundColor ?? c.list),
        child: Padding(
          padding: EdgeInsets.all(MacOs9Grid.of(context).size(2)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, child) in children.indexed) ...[
                if (i > 0)
                  MacOs9Paint(
                    minSize: (0, 1),
                    painter: (canvas) =>
                        canvas.rect(0, 0, canvas.width, 1, c.shades[11]),
                  ),
                macOs9Padding(
                  context,
                  child,
                  start: 8,
                  top: touched ? 2 : 5,
                  end: 8,
                  bottom: touched ? 2 : 5,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('multiple', value: multiple, ifFalse: 'one at a time'))
      ..add(
        FlagProperty(
          'collapsible',
          value: collapsible,
          ifFalse: 'one stays open',
        ),
      )
      ..add(IterableProperty<T>('expanded', expanded, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
