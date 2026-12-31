import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'menu.dart';

/// A group of buttons for one thing, such as the text of a document.
///
/// The Tab key reaches the group once, and the arrow keys move inside it. From
/// a search field or a slider in it, Tab goes on to the next control.
///
/// Without space for all buttons it scrolls; with an [overflowBuilder] the last
/// ones go into a menu that you build, such as a [SpectrumMenu].
///
/// ```dart
/// SpectrumToolbar(
///   semanticLabel: 'Format',
///   children: [
///     SpectrumActionButton.icon(
///       icon: const SpectrumIcon(SpectrumIcons.edit),
///       semanticLabel: 'Edit',
///       onPressed: edit,
///     ),
///     const SpectrumToolbarDivider(),
///     SpectrumActionButton.icon(
///       icon: const SpectrumIcon(SpectrumIcons.delete),
///       semanticLabel: 'Delete',
///       onPressed: delete,
///     ),
///   ],
/// )
/// ```
///
/// {@category Actions}
class SpectrumToolbar extends StatelessWidget {
  /// A toolbar with [children].
  const SpectrumToolbar({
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

  /// Its style, over [SpectrumThemeData.toolbarStyle], for one that is
  /// [framed].
  ///
  /// Uses only `backgroundColor`, `sideColor`, `side`, `borderRadius`,
  /// `shadows` and `padding`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, [
      style,
      SpectrumTheme.of(context).toolbarStyle,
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
            isSeparator: (index) => children[index] is SpectrumToolbarDivider,
            children: children,
          );
    return RawToolbar(
      orientation: direction,
      semanticLabel: semanticLabel,
      child: framed
          ? part.surface(
              SpectrumFace(
                fill: part.colors.layer2,
                line: part.colors.isDark ? part.colors.gray[200] : null,
                lineOutside: true,
                radius: part.corners.card,
                elevation: SpectrumElevation.emphasized,
              ),
              child: Padding(
                padding: part.padding(const EdgeInsets.all(8)),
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
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// A line between two groups of buttons in a [SpectrumToolbar].
///
/// {@category Actions}
class SpectrumToolbarDivider extends StatelessWidget {
  /// A line for a toolbar in [direction].
  const SpectrumToolbarDivider({super.key, this.direction = Axis.horizontal});

  /// The direction of the toolbar, not that of the line.
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final along = direction == Axis.horizontal;
    return Padding(
      padding: along
          ? const EdgeInsets.symmetric(horizontal: 5)
          : const EdgeInsets.symmetric(vertical: 5),
      child: SizedBox(
        width: along ? 1 : 22,
        height: along ? 22 : 1,
        child: ColoredBox(color: SpectrumTheme.of(context).colors.gray[200]),
      ),
    );
  }
}
