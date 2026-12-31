import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'app_bar.dart' show OneFloatingPiece;
import 'button.dart' show OneButton, OneFootScope;
import 'common.dart';
import 'screen.dart' show OneScreen;

/// A row of buttons and other tools. With a keyboard, the arrow keys move
/// between them, and Tab leaves the row. From a search field or a slider in it,
/// Tab goes on to the next control. If the tools don't fit, it scrolls. With an
/// [overflowBuilder] the last ones go into a menu.
///
/// With [isFloating] it is above the bottom of a page, as in [OneScreen.foot],
/// and a [OneButton] on it is only its label.
///
/// ```dart
/// OneToolbar(
///   semanticLabel: 'Format',
///   children: [
///     OneIconButton.plain(
///       icon: const OneIcon(OneIcons.edit),
///       semanticLabel: 'Edit',
///       onPressed: edit,
///     ),
///     const OneToolbarDivider(),
///     OneIconButton.plain(
///       icon: const OneIcon(OneIcons.trash),
///       semanticLabel: 'Delete',
///       onPressed: delete,
///     ),
///   ],
/// )
/// ```
///
/// {@category Actions}
class OneToolbar extends StatelessWidget {
  /// A toolbar with [children].
  const OneToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.overflowBuilder,
    this.framed = true,
    this.isFloating = false,
    this.style,
  });

  /// The tools.
  final List<Widget> children;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether it is horizontal or vertical.
  final Axis direction;

  /// Builds the menu for the tools that don't fit, from their numbers in
  /// [children].
  final RawToolbarOverflowBuilder? overflowBuilder;

  /// Whether it has a background.
  final bool framed;

  /// Whether it is above the page, as the navigation bar of a phone is, and not
  /// on it.
  final bool isFloating;

  /// Its style, over [OneThemeData.toolbarStyle]: the background, the corners
  /// and the space inside.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, [
      style,
      OneTheme.of(context).toolbarStyle,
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
                spacing: isFloating ? 0 : 2,
                children: children,
              ),
            ),
          )
        : RawToolbarOverflow(
            direction: direction,
            spacing: 2,
            overflowBuilder: overflow,
            isSeparator: (index) => children[index] is OneToolbarDivider,
            children: children,
          );
    return RawToolbar(
      orientation: direction,
      semanticLabel: semanticLabel,
      child: OneTight(
        child: isFloating
            ? OneFloatingPiece(
                part: part,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: part.height(52)),
                  child: Padding(
                    padding: part.padding(EdgeInsets.zero),
                    // Its words stop growing where two of them still stand side
                    // by side on a phone, as the names in a bar of places do.
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.3,
                      child: OneFootScope(floats: true, child: line),
                    ),
                  ),
                ),
              )
            : framed
            ? part.surface(
                OneFace(
                  fill: part.ground.isPage
                      ? part.colors.card
                      : part.ground.fillColor(part.colors),
                  radius: 100,
                ),
                child: Padding(
                  padding: part.padding(const EdgeInsets.all(4)),
                  child: line,
                ),
              )
            : line,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(FlagProperty('isFloating', value: isFloating, ifTrue: 'floating'))
      ..add(
        EnumProperty<Axis>(
          'direction',
          direction,
          defaultValue: Axis.horizontal,
        ),
      )
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// A line between two groups of a [OneToolbar].
///
/// {@category Actions}
class OneToolbarDivider extends StatelessWidget {
  /// A line in a toolbar with this [direction].
  const OneToolbarDivider({super.key, this.direction = Axis.horizontal});

  /// The direction of the toolbar.
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final along = direction == Axis.horizontal;
    if (OneFootScope.maybeOf(context)?.floats ?? false) {
      return const Center(widthFactor: 1, heightFactor: 1, child: OneSplit());
    }
    return Padding(
      padding: along
          ? const EdgeInsets.symmetric(horizontal: 5)
          : const EdgeInsets.symmetric(vertical: 5),
      child: SizedBox(
        width: along ? 1 : 22,
        height: along ? 22 : 1,
        child: ColoredBox(color: OneTheme.of(context).colors.rule),
      ),
    );
  }
}
