import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'disclosure.dart';

/// A list of [Win95Disclosure]s under one another that know of each other:
/// with [multiple] false, one that opens closes the one before.
///
/// ```dart
/// Win95Accordion<String>(
///   initiallyExpanded: const {'due'},
///   children: const [
///     Win95Disclosure(
///       value: 'due',
///       label: Text('When is it due?'),
///       child: Text('On Friday, at the end of the day.'),
///     ),
///   ],
/// )
/// ```
///
/// {@category Lists}
class Win95Accordion<T> extends StatelessWidget {
  /// Creates a list of sections that open.
  const Win95Accordion({
    super.key,
    required this.children,
    this.multiple = true,
    this.collapsible = true,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.style,
  });

  /// The sections, most often [Win95Disclosure]s with a
  /// [Win95Disclosure.value] each.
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

  /// How it differs from the theme's [Win95ThemeData.accordionStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final look = Win95StyleOf([style, theme.accordionStyle], const {});
    final touched = Win95Theme.isTouched(context);
    return RawAccordion<T>(
      multiple: multiple,
      collapsible: collapsible,
      expanded: expanded,
      initiallyExpanded: initiallyExpanded,
      onExpansionChanged: onExpansionChanged,
      child: Win95Paint(
        painter: (canvas) =>
            win95ListFrame(canvas, c, ground: look.backgroundColor ?? c.field),
        child: Padding(
          padding: EdgeInsets.all(Win95Grid.of(context).size(2)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, child) in children.indexed) ...[
                if (i > 0)
                  Win95Paint(
                    minSize: (0, 1),
                    painter: (canvas) =>
                        canvas.rect(0, 0, canvas.width, 1, c.divider),
                  ),
                win95Padding(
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
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
