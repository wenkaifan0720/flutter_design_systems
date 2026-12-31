import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawBoard,
        RawBoardColumn,
        RawBoardColumnDetails,
        RawBoardItemDetails,
        RawBoardMove,
        RawHaptics,
        RawMotion,
        RawWidgetsLocalizations;

import 'draggable.dart' show CarriedOff;
import 'float.dart' show GlassContextMenu, MenuToldOutside;
import 'glass.dart';
import 'ground.dart';
import 'menu_item.dart';
import 'over_all.dart' show goesOver;
import 'ring.dart';
import 'sizes.dart';
import 'tones.dart';
import 'squircle.dart';

// Reminders shown as columns, off Apple's own pictures of it on an iPhone, an iPad and a Mac (doc/provenance.md): how wide a column is, how far
// apart two are and two cards, how round a card is, its room, and the heading's size.
typedef _Sizes = ({
  double wide,
  double apart,
  double round,
  EdgeInsets room,
  double line,
  double heading,
  double under,
});
const _Sizes _phone = (
      wide: 307,
      apart: 17,
      round: 12,
      room: EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      line: 20,
      heading: 20,
      under: 8,
    ),
    _pad = (
      wide: 225,
      apart: 20,
      round: 12,
      room: EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      line: 20,
      heading: 20,
      under: 8,
    ),
    _mac = (
      wide: 200,
      apart: 16,
      round: 8,
      room: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      line: 16,
      heading: 17,
      under: 10,
    );
const double _between = 8;

// A card on a white page or a black one, and on a grey one, where it is a list's. The one that is lifted is as opaque. A Mac's: [macCard].
const _card = Tones(
      Color(0xFFF2F2F7),
      Color(0xFF1C1C1E),
      Color(0xFFEBEBF0),
      Color(0xFF2C2C2E),
    ),
    _cardOnGrey = Tones(
      Color(0xFFFFFFFF),
      Color(0xFF1C1C1E),
      Color(0xFFFFFFFF),
      Color(0xFF2C2C2E),
    );

/// Columns of cards that move within a column and to another one, as Reminders shows a list as columns: what is to do, under way and done.
///
/// ```dart
/// GlassBoard<Task>(
///   columns: [
///     for (final stage in stages) RawBoardColumn(id: stage, label: stage.name, items: tasks[stage]!),
///   ],
///   labelOf: (task) => task.title,
///   itemBuilder: (context, task) => Text(task.title),
///   onMove: (move) => setState(() {
///     tasks[move.from.column]!.removeAt(move.from.index);
///     tasks[move.to.column]!.insert(move.to.index, move.item);
///   }),
/// )
/// ```
///
/// A card is flat: grey, or white on a page that is grey itself ([GlassHost.pageColor]). A column has no ground of its own, only a bold heading,
/// with a [RawBoardColumn.trailing] such as a button at its end; none of it is glass. On a phone a column takes most of the width, the next
/// one peeks in, and the board comes to rest at a column; on an iPad and with a Mac's sizes ([GlassSizes]) columns of one width stand side
/// by side and scroll sideways where they don't all fit.
///
/// A mouse drags a card at once, a finger after a short rest. The card comes off the page a little larger with a shadow under it, the others
/// make room, and near an edge the column or the board moves on. With the keyboard the arrows go from card to card; Space picks one up, the
/// arrows move it, Space puts it down and Escape puts it back. A screen reader hears each step and has an action for each column.
///
/// With [menuOf] a held card opens a menu first, as in a list ([GlassContextMenu]): as the finger goes on, the menu closes and the card goes
/// along. A right click opens it as well, and so do Shift+F10 and the menu key; a screen reader has an action for each of its rows.
///
/// The app holds the lists: [onMove] says what a person did, and a move the app doesn't make goes back. It needs a height, as in an
/// [Expanded]: a column scrolls by itself, and only the cards near the view are built.
class GlassBoard<T extends Object> extends StatelessWidget {
  /// A board of [columns].
  const GlassBoard({
    super.key,
    required this.columns,
    required this.labelOf,
    required this.itemBuilder,
    this.onMove,
    this.canMove,
    this.keyOf,
    this.onActivate,
    this.menuOf,
    this.columnWidth,
    this.padding = EdgeInsets.zero,
    this.controller,
    this.semanticLabel,
    this.brightness,
  }) : assert(columnWidth == null || columnWidth > 0);

  /// The columns, from the start of the line.
  final List<RawBoardColumn<T>> columns;

  /// A card's name, for a screen reader.
  final String Function(T item) labelOf;

  /// What lies on a card; the board draws the card.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Called with the move a person made; null: the cards stay where they are.
  final ValueChanged<RawBoardMove<T>>? onMove;

  /// Whether a card may go to a place; null: anywhere.
  final bool Function(RawBoardMove<T> move)? canMove;

  /// A card's key, unique on the board; null: the card itself. What is in a card keeps its state by it.
  final Object Function(T item)? keyOf;

  /// Called when a card is tapped, or Enter pressed on it; null: a tap does nothing.
  final ValueChanged<T>? onActivate;

  /// The rows of a card's menu; null, or a list with none: a held card is picked up at once.
  final List<GlassMenuItem> Function(T item)? menuOf;

  /// How wide a column is where they don't all fit; null: 307 on a phone, 225 on an iPad and 200 with a Mac's sizes.
  final double? columnWidth;

  /// The room round the columns, which scrolls with them.
  final EdgeInsets padding;

  /// Scrolls the board sideways.
  final ScrollController? controller;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>('columns', [for (final c in columns) c.label]),
      )
      ..add(ObjectFlagProperty.has('onMove', onMove))
      ..add(ObjectFlagProperty.has('menuOf', menuOf))
      ..add(DoubleProperty('columnWidth', columnWidth, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(EnumProperty('brightness', brightness, defaultValue: null));
  }

  @override
  Widget build(BuildContext context) {
    final desk = GlassSizes.isDesktopOf(context),
        size = desk
            ? _mac
            : MediaQuery.sizeOf(context).shortestSide < 600
            ? _phone
            : _pad;
    return TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) {
        final ink = pageInk(context).at(dark, strong),
            card =
                macCard(context, dark) ??
                (onGreyPage(context) ? _cardOnGrey : _card).at(dark, strong),
            words = TextStyle(
              fontSize: Sizes.of(context).body,
              height: size.line / Sizes.of(context).body,
              fontWeight: FontWeight.w400,
              color: ink,
              decoration: TextDecoration.none,
            );
        final board = DefaultTextStyle.merge(
          style: words,
          // A card's ring lies round it, so the columns are that much wider than their cards, and the board than its box.
          child: _Wider(
            by: Ring.wide,
            child: RawBoard<T>(
              columns: columns,
              labelOf: labelOf,
              onMove: onMove,
              canMove: canMove,
              keyOf: keyOf,
              onActivate: onActivate,
              touchDrags: menuOf == null,
              // Over the menu that closes under it.
              useRootOverlay: menuOf != null && goesOver(context),
              actionsOf: menuOf == null
                  ? null
                  : (item) => _actions(context, menuOf!(item)),
              columnWidth: (columnWidth ?? size.wide) + 2 * Ring.wide,
              columnSpacing: size.apart - 2 * Ring.wide,
              itemSpacing: _between,
              padding: padding,
              // Room for a card's ring, and for the shadow of the last one.
              itemsPadding: const EdgeInsets.fromLTRB(
                Ring.wide,
                Ring.wide,
                Ring.wide,
                12,
              ),
              controller: controller,
              semanticLabel: semanticLabel,
              motion: const RawMotion.spring(dampingRatio: 1, stiffness: 322),
              columnBuilder: (context, column, cards) =>
                  _column(column, cards, size, ink),
              itemBuilder: (context, item, details) => _held(
                context,
                item,
                details,
                size,
                _Card(
                  details: details,
                  size: size,
                  color: card,
                  dark: dark,
                  child: itemBuilder(context, item),
                ),
              ),
              slotBuilder: (context) => DecoratedBox(
                decoration: ShapeDecoration(
                  color: card.withValues(alpha: .45 * card.a),
                  shape: GlassRoundedSuperellipseBorder(
                    borderRadius: BorderRadius.circular(size.round),
                  ),
                ),
              ),
            ),
          ),
        );
        return menuOf == null ? board : MenuToldOutside(child: board);
      },
    );
  }

  // A card with what a hold on it does. The copy that follows the pointer has none.
  Widget _held(
    BuildContext context,
    T item,
    RawBoardItemDetails details,
    _Sizes size,
    Widget card,
  ) {
    final pickUp = details.pickUp;
    if (menuOf == null || (pickUp == null && details.isDragged)) return card;
    final items = menuOf!(item);
    if (!items.any((e) => e.label != null)) {
      return GestureDetector(
        excludeFromSemantics: true,
        onLongPress: pickUp == null
            ? null
            : () {
                RawHaptics.of(context).longPress?.call();
                pickUp();
              },
        child: card,
      );
    }
    return GlassContextMenu(
      items: items,
      previewShape: RoundedSuperellipseBorder(
        borderRadius: BorderRadius.circular(size.round),
      ),
      brightness: brightness,
      semanticLabel: labelOf(item),
      child: pickUp == null ? card : CarriedOff(onStart: pickUp, child: card),
    );
  }

  // The menu's rows for a screen reader, those of a submenu after its name.
  static Map<CustomSemanticsAction, VoidCallback> _actions(
    BuildContext context,
    List<GlassMenuItem> items, [
    String before = '',
  ]) => {
    for (final GlassMenuItem(:label, :onPressed, items: more) in items)
      if (label != null) ...{
        if (onPressed != null)
          CustomSemanticsAction(label: '$before$label'): onPressed,
        if (more != null)
          ..._actions(
            context,
            more,
            '$before$label${RawWidgetsLocalizations.of(context).listSeparator}',
          ),
      },
  };

  Widget _column(
    RawBoardColumnDetails<T> details,
    Widget cards,
    _Sizes size,
    Color ink,
  ) {
    final column = details.column;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: Ring.wide,
            end: Ring.wide,
            bottom: size.under - Ring.wide,
          ),
          child: Row(
            spacing: 8,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: DefaultTextStyle.merge(
                    style: TextStyle(
                      fontSize: size.heading,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                    child: column.labelWidget ?? Text(column.label),
                  ),
                ),
              ),
              ?column.trailing,
            ],
          ),
        ),
        Expanded(child: cards),
      ],
    );
  }
}

// Lays [child] out wider than the room there is, [by] on each side.
class _Wider extends StatelessWidget {
  const _Wider({required this.by, required this.child});

  final double by;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => OverflowBox(
      minWidth: box.maxWidth + 2 * by,
      maxWidth: box.maxWidth + 2 * by,
      child: child,
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card({
    required this.details,
    required this.size,
    required this.color,
    required this.dark,
    required this.child,
  });

  final RawBoardItemDetails details;
  final _Sizes size;
  final Color color;
  final double dark;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final shape = GlassRoundedSuperellipseBorder(
      borderRadius: BorderRadius.circular(size.round),
    );
    return AnimatedBuilder(
      animation: details.lift,
      builder: (context, child) {
        final lift = details.lift.value.clamp(0.0, 1.0);
        return Transform.scale(
          scale: 1 + .03 * lift,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: color,
              shape: shape,
              shadows: lift == 0
                  ? null
                  : [
                      BoxShadow(
                        color: Color.fromRGBO(
                          0,
                          0,
                          0,
                          (.18 + .3 * dark) * lift,
                        ),
                        blurRadius: 24 * lift,
                        offset: Offset(0, 8 * lift),
                      ),
                    ],
            ),
            child: child,
          ),
        );
      },
      child: Ring(
        shown: details.states.contains(WidgetState.focused),
        shape: GlassShape.rounded(size.round),
        child: Padding(
          padding: size.room,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: child,
          ),
        ),
      ),
    );
  }
}
