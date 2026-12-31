import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'ground.dart';

/// A group of buttons for one thing, such as the text of a document.
///
/// The Tab key reaches the group once, and the arrow keys move inside it. From
/// a search field or a slider in it, Tab goes on to the next control.
///
/// Without space for all buttons it scrolls; with an [overflowBuilder] the last
/// ones go into a menu that you build, such as a [WeMenu].
///
/// ```dart
/// WeToolbar(
///   semanticLabel: 'Format',
///   children: [
///     WeIconButton(
///       icon: const WeIcon(WeIcons.pencil),
///       semanticLabel: 'Edit',
///       onPressed: edit,
///     ),
///     const WeToolbarDivider(),
///     WeIconButton(
///       icon: const WeIcon(WeIcons.delete),
///       semanticLabel: 'Delete',
///       onPressed: delete,
///     ),
///   ],
/// )
/// ```
///
/// {@category Actions}
class WeToolbar extends StatelessWidget {
  /// A toolbar with [children].
  const WeToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.overflowBuilder,
    this.framed = false,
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

  /// Whether it has a background.
  final bool framed;

  /// Its style, over [WeThemeData.toolbarStyle], for one that is [framed].
  ///
  /// Uses only `backgroundColor`, the border, `borderRadius`, `shadows` and
  /// `padding`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, [
      style,
      WeTheme.of(context).toolbarStyle,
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
            isSeparator: (index) => children[index] is WeToolbarDivider,
            children: children,
          );
    return RawToolbar(
      orientation: direction,
      semanticLabel: semanticLabel,
      child: framed
          ? part.surface(
              WeFace(
                fill: WeGround.isCard(context)
                    ? part.colors.fill
                    : part.colors.card,
                radius: part.corners.control,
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
      ..add(
        EnumProperty<Axis>(
          'direction',
          direction,
          defaultValue: Axis.horizontal,
        ),
      )
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// A line between two groups of buttons in a [WeToolbar].
///
/// {@category Actions}
class WeToolbarDivider extends StatelessWidget {
  /// A line for a toolbar in [direction].
  const WeToolbarDivider({super.key, this.direction = Axis.horizontal});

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
        width: along ? weLine : 24,
        height: along ? 24 : weLine,
        child: ColoredBox(color: WeTheme.of(context).colors.line),
      ),
    );
  }
}
