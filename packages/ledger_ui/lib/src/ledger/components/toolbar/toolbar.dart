/// A row of controls that belong together.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';

/// A row of controls that belong together, such as those that format a text.
///
/// For the keyboard it is one stop: the arrow keys move between the controls.
/// From a search field or a slider in it, Tab goes on to the next control.
///
/// ```dart
/// LedgerToolbar(semanticLabel: 'Formatting', children: [LedgerIconButton(Icon(LucideIcons.bold), semanticLabel: 'Bold', selected: bold, onPressed: toggleBold)])
/// ```
class LedgerToolbar extends StatelessWidget {
  /// A row of [children].
  const LedgerToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.overflowBuilder,
  });

  /// The controls, such as [LedgerIconButton]s.
  final List<Widget> children;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether they are side by side or below each other.
  final Axis direction;

  /// Builds a button for the controls that don't fit, by their indexes in
  /// [children]; null makes the row scroll.
  final RawToolbarOverflowBuilder? overflowBuilder;

  @override
  Widget build(BuildContext context) {
    final overflow = overflowBuilder;
    return RawToolbar(
      orientation: direction,
      semanticLabel: semanticLabel,
      child: overflow == null
          // No scrollbar over the controls, as over a strip of tabs.
          ? ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(scrollbars: false),
              child: SingleChildScrollView(
                scrollDirection: direction,
                child: Flex(
                  direction: direction,
                  mainAxisSize: MainAxisSize.min,
                  spacing: LedgerSpacing.s4,
                  children: children,
                ),
              ),
            )
          : RawToolbarOverflow(
              direction: direction,
              spacing: LedgerSpacing.s4,
              overflowBuilder: overflow,
              children: children,
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<Axis>(
          'direction',
          direction,
          defaultValue: Axis.horizontal,
        ),
      )
      ..add(
        ObjectFlagProperty<RawToolbarOverflowBuilder>.has(
          'overflowBuilder',
          overflowBuilder,
        ),
      );
  }
}
