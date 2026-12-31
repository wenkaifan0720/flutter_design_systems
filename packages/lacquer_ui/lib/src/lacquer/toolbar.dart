/// A row of controls that belong together.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// A row of controls that belong together, such as those that format a text.
///
/// For the keyboard it is one stop: the arrow keys move between the controls.
/// From a search field or a slider in it, Tab goes on to the next control.
///
/// ```dart
/// LacquerToolbar(semanticLabel: 'Formatting', children: [LacquerIconButton(icon: const Icon(LucideIcons.bold), semanticLabel: 'Bold', selected: bold, onPressed: toggleBold)])
/// ```
class LacquerToolbar extends StatelessWidget {
  /// A toolbar with [children].
  const LacquerToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.overflowBuilder,
  });

  /// The buttons.
  final List<Widget> children;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether they are side by side or below each other.
  final Axis direction;

  /// Builds the button for the controls that don't fit, given their indexes in
  /// [children]; when null, the row scrolls.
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
                  spacing: LacquerSpacing.small,
                  children: children,
                ),
              ),
            )
          : RawToolbarOverflow(
              direction: direction,
              spacing: LacquerSpacing.small,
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
