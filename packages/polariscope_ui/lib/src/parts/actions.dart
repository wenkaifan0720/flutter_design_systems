import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../material/moulding.dart';
import '../material/relief.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'common.dart';

/// A row or a column of buttons for one thing, such as the text of a document.
///
/// The Tab key reaches it once, and the arrow keys move inside it. From a
/// search field or a slider in it, Tab goes on to the next control.
///
/// ```dart
/// PolariscopeToolbar(
///   semanticLabel: 'Formatting',
///   children: [
///     PolariscopeIconButton(
///       flat: true,
///       icon: const PolariscopeIcon(PolariscopeIcons.edit),
///       semanticLabel: 'Edit',
///       onPressed: () {},
///     ),
///     const PolariscopeToolbarDivider(),
///     PolariscopeIconButton(
///       flat: true,
///       icon: const PolariscopeIcon(PolariscopeIcons.trash),
///       semanticLabel: 'Delete',
///       onPressed: () {},
///     ),
///   ],
/// )
/// ```
///
/// {@category Actions}
class PolariscopeToolbar extends StatelessWidget {
  /// A toolbar with [children].
  const PolariscopeToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.overflowBuilder,
    this.framed = true,
    this.style,
  });

  /// The buttons and other controls, in order, with a
  /// [PolariscopeToolbarDivider] between groups.
  final List<Widget> children;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether it is a row or a column.
  final Axis direction;

  /// Builds the menu for the buttons without space, given their indexes in
  /// [children]; null lets the toolbar scroll.
  final RawToolbarOverflowBuilder? overflowBuilder;

  /// Whether it has a background.
  final bool framed;

  /// Its style, over [PolariscopeThemeData.toolbarStyle].
  ///
  /// Uses `backgroundColor`, `borderRadius`, `sideColor` and `padding`, and
  /// [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).toolbarStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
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
                children: AppContent.all(children),
              ),
            ),
          )
        : RawToolbarOverflow(
            direction: direction,
            spacing: 4,
            overflowBuilder: overflow,
            isSeparator: (i) => children[i] is PolariscopeToolbarDivider,
            children: AppContent.all(children),
          );
    return RawToolbar(
      orientation: direction,
      semanticLabel: semanticLabel,
      child: framed
          ? Moulding(
              kind: PolariscopeToolbar,
              mould: Mould(
                ground: theme.colors.plate,
                radius: theme.shapes.control + math.min(4, cornerOf(theme, 4)),
                plate: true,
              ),
              child: Padding(
                padding:
                    RawStyleOf([
                      style,
                      theme.toolbarStyle,
                    ], const {}).padding(Directionality.of(context)) ??
                    const EdgeInsets.all(4),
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
      ..add(EnumProperty('direction', direction))
      ..add(FlagProperty('framed', value: framed, ifFalse: 'unframed'));
  }
}

/// A line between the groups of a [PolariscopeToolbar].
///
/// {@category Actions}
class PolariscopeToolbarDivider extends StatelessWidget {
  /// A line in a toolbar that runs in [direction].
  const PolariscopeToolbarDivider({
    super.key,
    this.direction = Axis.horizontal,
  });

  /// The toolbar's direction.
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final rule = PolariscopeTheme.of(context).colors.rule;
    final across = direction == Axis.horizontal;
    return Padding(
      padding: across
          ? const EdgeInsets.symmetric(horizontal: 4)
          : const EdgeInsets.symmetric(vertical: 4),
      child: SizedBox(
        width: across ? 1 : 24,
        height: across ? 24 : 1,
        child: ColoredBox(color: rule),
      ),
    );
  }
}

/// A round floating button for a screen's main action, or a wider one with a
/// [label].
///
/// ```dart
/// PolariscopeFloatingActionButton(
///   icon: const PolariscopeIcon(PolariscopeIcons.plus),
///   semanticLabel: 'New task',
///   onPressed: () {},
/// )
/// ```
///
/// {@category Actions}
class PolariscopeFloatingActionButton extends StatelessWidget {
  /// A floating button with [icon].
  const PolariscopeFloatingActionButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.semanticLabel,
    this.label,
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : assert(semanticLabel != null || label != null);

  /// The icon.
  final Widget icon;

  /// What it does; null disables it.
  final VoidCallback? onPressed;

  /// The name for a screen reader; null uses the text of [label].
  final String? semanticLabel;

  /// A label beside the icon, which makes the button wide.
  final Widget? label;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [PolariscopeThemeData.fabStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle` and `mouseCursor`,
  /// and [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).fabStyle],
    _build,
    ground: DressedGround.face,
  );

  Widget _build(BuildContext context) => RawToasterKeepClear(
    child: RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      mouseCursor: cursorOf([style, PolariscopeTheme.of(context).fabStyle]),
      builder: (context, states, _) {
        final theme = PolariscopeTheme.of(context);
        final c = theme.colors;
        final off = disabledIn(states);
        final words = label;
        final ink = off ? c.annealedInk : c.onKey;
        Widget face = IconTheme.merge(
          data: IconThemeData(color: ink, size: 24, applyTextScaling: false),
          child: words == null
              ? Center(child: icon)
              : Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(18, 0, 22, 0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      icon,
                      const Gap(10),
                      relieved(
                        words,
                        theme.textTheme.label.copyWith(color: ink),
                        maxLines: 1,
                      ),
                    ],
                  ),
                ),
        );
        if (!off) face = Relief(ground: c.key, printed: true, child: face);
        return ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 60, minHeight: 60),
          child: SizedBox(
            width: words == null ? 60 : null,
            height: 60,
            child: Moulding(
              kind: PolariscopeFloatingActionButton,
              mould: Mould(
                ground: off ? c.annealed : c.raised,
                radius: roundEnd(theme, 30),
                thickness: 1.35,
                annealed: off,
                print: off ? null : MouldPrint(color: c.key),
              ),
              pressed: pressedIn(states),
              focused: focusedIn(states),
              enabled: !off,
              child: face,
            ),
          ),
        );
      },
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('semanticLabel', semanticLabel));
  }
}
