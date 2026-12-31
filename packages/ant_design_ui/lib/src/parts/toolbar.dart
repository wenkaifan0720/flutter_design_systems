import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A group of buttons for one thing, such as the text of a document.
///
/// The Tab key reaches the group once, and the arrow keys move inside it. From
/// a search field or a slider in it, Tab goes on to the next control.
///
/// Without space for all buttons it scrolls; with an [overflowBuilder] the last
/// ones go into a menu that you build.
///
/// ```dart
/// AntToolbar(
///   semanticLabel: 'Format',
///   children: [
///     AntButton.icon(
///       type: AntButtonType.text,
///       icon: const AntIcon(AntIcons.editOutlined),
///       semanticLabel: 'Edit',
///       onPressed: edit,
///     ),
///     const AntToolbarDivider(),
///     AntButton.icon(
///       type: AntButtonType.text,
///       icon: const AntIcon(AntIcons.deleteOutlined),
///       semanticLabel: 'Delete',
///       onPressed: delete,
///     ),
///   ],
/// )
/// ```
///
/// {@category Actions}
class AntToolbar extends StatelessWidget {
  /// A toolbar with [children].
  const AntToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.overflowBuilder,
    this.framed = true,
    this.style,
  });

  /// The buttons and other controls, in order.
  final List<Widget> children;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether the buttons are in a row or in a column.
  final Axis direction;

  /// Builds the menu for the buttons without space, given their indexes in
  /// [children].
  final RawToolbarOverflowBuilder? overflowBuilder;

  /// Whether it has a background and a border.
  final bool framed;

  /// Its style, over [AntThemeData.toolbarStyle], for one that is [framed].
  ///
  /// Uses only `backgroundColor`, `sideColor`, `side`, `borderRadius`,
  /// `shadows` and `padding`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).toolbarStyle,
    ], const {});
    final overflow = overflowBuilder;
    final Widget line = overflow == null
        ? ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false),
            child: SingleChildScrollView(
              scrollDirection: direction,
              child: Flex(
                direction: direction,
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: children,
              ),
            ),
          )
        : RawToolbarOverflow(
            direction: direction,
            spacing: 4,
            overflowBuilder: overflow,
            isSeparator: (index) => children[index] is AntToolbarDivider,
            children: children,
          );
    return RawToolbar(
      orientation: direction,
      semanticLabel: semanticLabel,
      child: framed
          ? part.surface(
              AntFace(
                fill: part.colors.elevated,
                line: antEdge(part),
                radius: part.corners.lg,
                shadows: AntElevation.floating.shadows(
                  isDark: part.colors.isDark,
                ),
              ),
              child: Padding(
                padding: part.padding(const EdgeInsets.all(4)),
                child: line,
              ),
            )
          : line,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(EnumProperty<Axis>('direction', direction))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// A line between two groups of buttons in an [AntToolbar].
///
/// {@category Actions}
class AntToolbarDivider extends StatelessWidget {
  /// A line for a toolbar in [direction].
  const AntToolbarDivider({super.key, this.direction = Axis.horizontal});

  /// The direction of the toolbar, not that of the line.
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final along = direction == Axis.horizontal;
    return Padding(
      padding: along
          ? const EdgeInsets.symmetric(horizontal: 4)
          : const EdgeInsets.symmetric(vertical: 4),
      child: SizedBox(
        width: along ? 1 : 16,
        height: along ? 16 : 1,
        child: ColoredBox(color: AntTheme.of(context).colors.split),
      ),
    );
  }
}
