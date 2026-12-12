/// A strip of commands that takes one tab stop.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../helpers/controls.dart';
import '../helpers/styled.dart';
import '../theme.dart';

/// The commands that act on one thing (an editor's formatting, a selection's
/// actions) in one strip, as Radix's Toolbar drawn the shadcn/ui way: a
/// quiet card on a hairline (`shapes.small`), the controls 4 px apart inside
/// 2 px of room, the way [MinimalMenuBar] draws its strip. Put
/// [MinimalButton]s, [MinimalIconButton]s, toggles, a
/// [MinimalSegmentedButton] or a vertical [MinimalDivider] in it.
///
/// The strip is one tab stop: Tab lands on the control used last (the first
/// at first), and the next Tab leaves. Left and Right ([direction]'s arrows,
/// mirrored right to left) move between the controls and wrap, Home and End
/// go to the ends, turned-off controls are passed over and a text field
/// keeps its own arrows. Each control draws its own focus ring. A screen
/// reader hears a group named [semanticLabel] round the controls' own nodes.
/// The behaviour is ui_core's ([RawToolbar]).
///
/// ```dart
/// MinimalToolbar(semanticLabel: 'Text formatting', children: [MinimalIconButton(icon: MinimalGlyph(RawGlyph.check), semanticLabel: 'Bold', onPressed: bold)])
/// ```
class MinimalToolbar extends StatelessWidget {
  /// A toolbar of [children].
  const MinimalToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.overflowBuilder,
  });

  /// The controls, in order.
  final List<Widget> children;

  /// What a screen reader calls the strip ("Text formatting").
  final String? semanticLabel;

  /// Along (the default) or down.
  final Axis direction;

  /// Builds a "More" control for the commands that do not fit (a
  /// [MinimalMenu] under a [MinimalIconButton], say), given the indexes of
  /// the hidden [children]; null: the strip never folds.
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
