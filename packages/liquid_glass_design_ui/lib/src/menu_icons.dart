import 'dart:math' as math;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';

import 'float.dart' show menuRed;
import 'menu.dart' show MenuPlaces;
import 'menu_item.dart';
import 'menu_panels.dart' show largeWords;
import 'row_picture.dart';
import 'rows.dart';
import 'tone.dart' show ColourOnGlass, Toned;

/// Gives what a menu's row shows its ink: the menu's own [ink], or red where it destroys something, whose shade follows the glass; fainter
/// while the row is [off].
Widget Function(Widget Function(Color ink) build) menuInked({
  required Color ink,
  required bool destructive,
  required bool off,
}) =>
    (build) => destructive
    ? ColourOnGlass(colour: menuRed, opacity: off ? .3 : 1, builder: build)
    : build(off ? ink.withValues(alpha: ink.a * .3) : ink);

// Measured on Apple's: the places from the ground's top on, at the usual size of text.
enum _Side {
  phone(
    apart: 4,
    icon: 22,
    words: 12,
    line: 16,
    over: 2,
    room: 32.06,
    tall: (57, 76.5),
    low: (31.7, 49.6),
  ),
  tablet(
    apart: 6,
    icon: 20,
    words: 11,
    line: 13,
    over: 1.2,
    room: 29.4,
    tall: (52, 70),
    low: (35.5, 48.7),
  );

  const _Side({
    required this.apart,
    required this.icon,
    required this.words,
    required this.line,
    required this.over,
    required this.room,
    required this._tall,
    required this._low,
  });

  // Between two of them; the icon's size; the label's size and line; over the icon and the icon's room.
  final double apart, icon, words, line, over, room;

  // How high one is with its label and without, and how much more at twice the size of text.
  final (double, double) _tall, _low;

  double high(double scale, {required bool labels}) {
    final (at, more) = labels ? _tall : _low;
    return at + more * (scale - 1);
  }
}

/// The [items] of a touch menu side by side, by their icons: a few with their labels under them, four without. Lies in a [GlassRows], whose
/// mark goes over them as over rows.
class MenuIcons extends StatelessWidget {
  /// Creates it.
  const MenuIcons({
    super.key,
    required this.items,
    this.wide = false,
    required this.ink,
    required this.onTap,
  });

  /// What they do.
  final List<GlassMenuItem> items;

  /// Whether the menu is an iPad's.
  final bool wide;

  /// The menu's ink.
  final Color ink;

  /// What a tap on one does; null: nothing.
  final VoidCallback? Function(GlassMenuItem item) onTap;

  @override
  Widget build(BuildContext context) {
    final side = wide ? _Side.tablet : _Side.phone,
        labels = items.length < 4,
        scale = MediaQuery.textScalerOf(context).scale(17) / 17,
        high = side.high(scale, labels: labels),
            // At accessibility sizes they grow less than the words.
            size =
            side.icon * (largeWords(context) ? .8 : 1),
        ltr = Directionality.of(context) == TextDirection.ltr;
    Widget one(int i, GlassMenuItem item) {
      final tap = onTap(item);
      final inked = menuInked(
        ink: ink,
        destructive: item.isDestructiveAction,
        off: tap == null,
      );
      final icon = inked(
        (ink) => IconTheme.merge(
          data: IconThemeData(size: size, color: ink, applyTextScaling: true),
          child: Center(child: RowPicture(child: item.icon!)),
        ),
      );
      final row = GlassRow.internal(
        onTap: tap,
        checked: item.on,
        child: Semantics(
          checked: item.on,
          mixed: item.mixed ? true : null,
          label: labels ? null : item.label,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: (item.checked ?? false) ? rowMark(ink) : null,
              borderRadius: BorderRadius.circular(math.min(22, high / 2)),
            ),
            child: !labels
                ? SizedBox(height: high, child: icon)
                : ConstrainedBox(
                    constraints: BoxConstraints(minHeight: high),
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: side.over * scale,
                        bottom:
                            (side.high(1, labels: true) -
                                side.over -
                                side.room -
                                side.line) *
                            scale,
                      ),
                      child: Column(
                        children: [
                          SizedBox(height: side.room * scale, child: icon),
                          inked(
                            (ink) => Text(
                              item.label!,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: side.words,
                                height: side.line / side.words,
                                leadingDistribution:
                                    TextLeadingDistribution.even,
                                fontWeight: FontWeight.w500,
                                color: ink,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      );
      if (i == 0) return row;
      // In a submenu beside its menu this arrow goes back to the menu, but first to the icon before.
      return CallbackShortcuts(
        bindings: {
          SingleActivator(
            ltr ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight,
          ): () => FocusManager.instance.primaryFocus?.focusInDirection(
            ltr ? TraversalDirection.left : TraversalDirection.right,
          ),
        },
        child: row,
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: side.apart,
        children: [
          for (final (i, item) in items.indexed) Expanded(child: one(i, item)),
        ],
      ),
    );
  }
}

/// Where there are [icons] side by side among the rows of [child], lets the arrows up and down go by what one sees: from any icon to the row
/// next to them, and from that row back to the icon one came from. At the ends they go round, as in every menu.
class MenuArrows extends StatefulWidget {
  /// Creates it.
  const MenuArrows({super.key, required this.icons, required this.child});

  /// Whether there are any. Without them a menu's own arrows, from row to row, do.
  final bool icons;

  /// The rows.
  final Widget child;

  @override
  State<MenuArrows> createState() => _MenuArrowsState();
}

class _MenuArrowsState extends State<MenuArrows> {
  final _rows = FocusNode(
    debugLabel: 'MenuArrows',
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  void dispose() {
    _rows.dispose();
    super.dispose();
  }

  void _go(TraversalDirection way) {
    if (FocusManager.instance.primaryFocus?.focusInDirection(way) ?? false) {
      return;
    }
    FocusNode? end;
    for (final row in _rows.traversalDescendants) {
      if (end == null ||
          (way == TraversalDirection.up
              ? row.rect.top > end.rect.top
              : row.rect.top < end.rect.top)) {
        end = row;
      }
    }
    end?.requestFocus();
  }

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      if (widget.icons) ...{
        const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
            _go(TraversalDirection.down),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
            _go(TraversalDirection.up),
      },
    },
    child: Focus(
      focusNode: _rows,
      includeSemantics: false,
      child: widget.child,
    ),
  );
}

/// The room under the icons in a touch menu, where the rest of them follow as rows.
double menuIconsApart({required bool wide}) => wide ? 8 : 10;

// Measured on Apple's.
/// A group's heading in a touch menu, over its rows, in the [grey] of the secondary tone: 13 points on a phone, 12 on an iPad.
class MenuHeading extends StatelessWidget {
  /// Creates it.
  const MenuHeading(
    this.label, {
    super.key,
    this.wide = false,
    required this.checks,
    required this.grey,
  });

  /// What it says.
  final String label;

  /// Whether the menu is an iPad's.
  final bool wide;

  /// Whether the rows leave room for a check.
  final bool checks;

  /// The secondary tone on the menu's glass.
  final TextStyle? grey;

  @override
  Widget build(BuildContext context) {
    final places = wide ? MenuPlaces.tablet : MenuPlaces.phone,
        scale = MediaQuery.textScalerOf(context).scale(17) / 17,
            // With larger text the room round it grows as well.
            more =
            11.5 * (scale - 1);
    return Semantics(
      header: true,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: places.start(scale, checks: checks),
          end: places.words,
          top: math.max(0, (wide ? 5.16 : .75) + more),
          bottom: math.max(0, (wide ? 5.34 : 9.55) + more),
        ),
        child: Toned(
          on: true,
          child: Text(
            label,
            style: TextStyle(
              fontSize: wide ? 12 : 13,
              height: wide ? 16 / 12 : 18 / 13,
              leadingDistribution: TextLeadingDistribution.even,
              fontWeight: FontWeight.w500,
              decoration: TextDecoration.none,
            ).merge(grey),
          ),
        ),
      ),
    );
  }
}
