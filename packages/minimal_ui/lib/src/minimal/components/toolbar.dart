/// A row of buttons that is one Tab stop.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../helpers/controls.dart';
import '../helpers/styled.dart';
import '../theme.dart';

/// A row of buttons that work on the same thing, such as the format of a text.
/// Between two groups put a [MinimalDivider.vertical].
///
/// It is one Tab stop; the arrow keys move between the buttons. From a search
/// field or a slider in it, Tab goes on to the next control.
///
/// ```dart
/// MinimalToolbar(semanticLabel: 'Text formatting', children: [MinimalIconButton(const MinimalGlyph(RawGlyph.check), semanticLabel: 'Bold', onPressed: bold)])
/// ```
class MinimalToolbar extends StatelessWidget {
  /// A toolbar with [children].
  const MinimalToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.overflowBuilder,
  });

  /// The buttons.
  final List<Widget> children;

  /// The name for a screen reader, such as "Text formatting".
  final String? semanticLabel;

  /// Whether the buttons stand beside or below each other.
  final Axis direction;

  /// Builds a button for those that don't fit, such as one with a menu, from
  /// their indexes in [children]. When null, the toolbar scrolls.
  final RawToolbarOverflowBuilder? overflowBuilder;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final overflow = overflowBuilder;
    return RawToolbar(
      orientation: direction,
      semanticLabel: semanticLabel,
      child: Container(
        padding: const EdgeInsets.all(MinimalControlMetrics.segmentInset),
        decoration: minimalFrame(
          minimalCornersOutline(t, null, RawCorner.small),
          fill: t.card,
          side: BorderSide(color: t.border, width: t.borderWidth),
        ),
        child: overflow == null
            // Past the room it has (large text on a phone) the strip
            // scrolls along rather than run off it, as the menu bar does.
            ? ClipRect(
                clipper: const MinimalFocusRingClipper(),
                // No scrollbar over the controls, as over a strip of tabs.
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context)
                      .copyWith(scrollbars: false),
                  child: SingleChildScrollView(
                    scrollDirection: direction,
                    clipBehavior: Clip.none,
                    child: Flex(
                      direction: direction,
                      mainAxisSize: MainAxisSize.min,
                      spacing: MinimalSpacing.s4,
                      children: children,
                    ),
                  ),
                ),
              )
            : RawToolbarOverflow(
                direction: direction,
                spacing: MinimalSpacing.s4,
                overflowBuilder: overflow,
                children: children,
              ),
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
