import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/moulding.dart';
import '../material/relief.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart';
import '../material/merge.dart';

/// A row (or a column) of keys on a plate: a text editor's formatting, a
/// canvas's tools. Arrows move between the keys; Tab leaves the toolbar.
/// With [overflowBuilder], keys that do not fit fold into what it builds.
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
  /// A toolbar of [children].
  const PolariscopeToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.overflowBuilder,
    this.framed = true,
    this.merge,
  });

  /// The keys, with [PolariscopeToolbarDivider]s between groups.
  final List<Widget> children;

  /// What a screen reader calls the toolbar.
  final String? semanticLabel;

  /// A row or a column.
  final Axis direction;

  /// Builds the key the keys that do not fit fold into; with none, the
  /// toolbar scrolls.
  final RawToolbarOverflowBuilder? overflowBuilder;

  /// Whether the keys stand on a plate, or straight on the page.
  final bool framed;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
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
                children: children,
              ),
            ),
          )
        : RawToolbarOverflow(
            direction: direction,
            spacing: 4,
            overflowBuilder: overflow,
            isSeparator: (i) => children[i] is PolariscopeToolbarDivider,
            children: children,
          );
    return RawToolbar(
      orientation: direction,
      semanticLabel: semanticLabel,
      child: framed
          ? Moulding(
              kind: PolariscopeToolbar,
              merge: merge,
              mould: Mould(
                ground: theme.colors.plate,
                radius: theme.shapes.control + 4,
                plate: true,
              ),
              child: Padding(padding: const EdgeInsets.all(4), child: line),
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

/// A line between groups of a [PolariscopeToolbar]'s keys.
///
/// {@category Actions}
class PolariscopeToolbarDivider extends StatelessWidget {
  /// A line across a toolbar running in [direction].
  const PolariscopeToolbarDivider({
    super.key,
    this.direction = Axis.horizontal,
  });

  /// The toolbar's direction: a line down a row, across a column.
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

/// A page's main action, floating over it: a thick printed disc (with
/// [label], a capsule) whose press shows more fringes than a key's.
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
  /// A floating key showing [icon].
  const PolariscopeFloatingActionButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.semanticLabel,
    this.label,
    this.focusNode,
    this.autofocus = false,
    this.merge,
  }) : assert(semanticLabel != null || label != null);

  /// Its icon.
  final Widget icon;

  /// What it does; null disables it.
  final VoidCallback? onPressed;

  /// What a screen reader says; [label]'s words when null.
  final String? semanticLabel;

  /// Words beside the icon: an extended key.
  final Widget? label;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it first shows.
  final bool autofocus;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    focusNode: focusNode,
    autofocus: autofocus,
    semanticLabel: semanticLabel,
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
            merge: merge,
            mould: Mould(
              ground: off ? c.annealed : c.raised,
              radius: 30,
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
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('semanticLabel', semanticLabel));
  }
}
