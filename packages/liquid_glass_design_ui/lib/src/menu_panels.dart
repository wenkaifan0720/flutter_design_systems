import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPopoverTapRegion;

import 'change.dart' show GlassPanel;
import 'check_mark.dart';
import 'float.dart' show MenuChevron, MenuLine, menuRed;
import 'glass.dart';
import 'menu.dart' show MenuCheck, MenuWords;
import 'menu_item.dart';
import 'rows.dart';
import 'submenu.dart';
import 'tone.dart' show ColourOnGlass, GlassTextTone, glassTextStyle;
import 'tones.dart';
import 'unfold.dart' show UnfoldSide;

/// The colour of a menu's words: black and white.
const menuInk = Tones(
  Color(0xFF000000),
  Color(0xFFFFFFFF),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
);

/// Whether the screen is a tablet's, whose menus have measures of their own and submenus at their side.
bool wideMenus(BuildContext context) =>
    MediaQuery.sizeOf(context).shortestSide >= 600;

/// Accessibility text: a menu's rows then show their words alone, wrapping, with no icon, and an iPad's is 343 points wide (Passwords' and
/// Files' More menus 224 wide up to xxxLarge, 343 from accessibility 1 on).
bool largeWords(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(17) / 17 > 1.5;

/// How wide a menu of [items] is on a wider screen: more with a chevron in it, and more at accessibility text.
double menuWidthOn(BuildContext context, List<GlassMenuItem> items) =>
    largeWords(context)
    ? 343
    : items.any((item) => item.items != null)
    ? 236
    : 224;

/// What the glass of a touch menu holds: its rows, and the submenus that are open, each out of a row of the one before. There is one at a time
/// over a phone's menu, and any number side by side on a wider screen.
///
/// [GlassMenu] and [GlassContextMenu] show their rows with it; the menu's own are the first [panel], those of its submenu the second. Needs a
/// [RowsScope] above the rows.
mixin MenuPanels<T extends StatefulWidget> on State<T> {
  /// Light or dark; the platform's when null.
  Brightness? get brightness;

  /// Whether the menu shows, and isn't on its way out.
  bool get showing;

  /// Closes the menu and does what a row is for.
  void choose(VoidCallback act);

  /// What the submenus lie on, as large as the screen.
  RenderObject? get subGround;

  /// Called as a submenu comes.
  void subComes() {}

  /// Which way the menu opened, where its rows go by that; null where the first is always at the top.
  UnfoldSide? get order => null;

  /// The place of the menu that stays where it is as it draws back a little from its submenu.
  Alignment get held;

  /// The row of the menu that is checked first.
  final chosenRow = GlobalKey();

  final _panels = [GlobalKey(debugLabel: 'menu: rows')];
  final _subRows = <GlassMenuItem, GlobalKey>{};

  /// The submenus' focus, one for each that has been open at a time.
  final subKeys = <FocusNode>[];

  /// The submenus that are open.
  List<OpenSub> subs = const [];

  /// The last submenu at each place, which stays on its way back.
  final subAt = <OpenSub>[];

  @override
  void dispose() {
    for (final keys in subKeys) {
      keys.dispose();
    }
    super.dispose();
  }

  /// Shows the rows of a row in the panel [depth]: over a phone's menu, beside the panel on a wider screen. The keyboard goes with them.
  void openSub(GlassMenuItem item, int depth) {
    final ground = subGround,
        key = _subRows[item],
        row = key?.currentContext?.findRenderObject(),
        panel = _panels[depth].currentContext?.findRenderObject(),
        focus = FocusManager.instance.primaryFocus;
    if (ground is! RenderBox || row is! RenderBox || panel is! RenderBox) {
      return;
    }
    Rect at(RenderBox box) =>
        box.localToGlobal(Offset.zero, ancestor: ground) & box.size;
    if (subKeys.length == depth) {
      _panels.add(GlobalKey(debugLabel: 'menu: rows of a submenu'));
      subKeys.add(FocusNode(debugLabel: 'submenu', skipTraversal: true));
    }
    final sub = OpenSub(
      item,
      panel: at(panel),
      row: at(row),
      asker:
          focus?.context?.findAncestorWidgetOfExactType<GlassRow>()?.key == key
          ? focus
          : null,
    );
    setState(() {
      subs = [...subs.take(depth), sub];
      subAt.length > depth ? subAt[depth] = sub : subAt.add(sub);
    });
    subComes();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !subs.contains(sub)) return;
      final keys = subKeys[depth],
          first = sub.asker == null
              ? null
              : keys.traversalDescendants.firstOrNull;
      (first ?? keys).requestFocus();
    });
  }

  /// Puts away the submenus from this one on.
  void shutSubs([int from = 0]) {
    if (from >= subs.length) return;
    final asker = subs[from].asker;
    setState(() => subs = subs.sublist(0, from));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && showing) asker?.requestFocus();
    });
  }

  Widget _row(
    BuildContext context,
    GlassMenuItem item, {
    required bool chosen,
    required bool wide,
    required double box,
    required bool checks,
    required double dark,
    required double strong,
    required int depth,
    bool heading = false,
  }) {
    final more = item.items != null, does = item.onSelected;
    final act = heading
        ? shutSubs
        : more
        ? () => openSub(item, depth)
        : does == null
        ? null
        : () => choose(does);
    final color = item.destructive
            ? menuRed.at(dark, strong)
            : menuInk.at(dark, strong),
        ink = act == null ? color.withValues(alpha: color.a * .3) : color;
    // A row that destroys something has its icon and label in red, their shade following the glass.
    Widget inked(Widget Function(Color ink) build) => item.destructive
        ? ColourOnGlass(
            colour: menuRed,
            opacity: act == null ? .3 : 1,
            builder: build,
          )
        : build(ink);
    // On iPhone a menu with rows that are on or off sets every row's words 33.3 points in, the check 12.3 in and 10.3 across, as measured.
    final mark = checks && !wide,
        k = MediaQuery.textScalerOf(context).scale(17) / 17,
        large = wide && largeWords(context);
    final content = ConstrainedBox(
      // A touch menu's rows grow with the words, about twice their line: 42, 50.3, 56.7, 67.3, 80, 96.7 and 126 points at iOS's large,
      // xxLarge, xxxLarge and accessibility 1, 2, 3 and 5 text.
      constraints: BoxConstraints(
        minHeight:
            (wide ? 38 : 1.6 + 40.4 * k) +
            (item.subtitle == null ? 0 : (wide ? 16 : 18) * k),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: mark ? 12.3 + 21 * k : 14,
          end: more ? 0 : 14,
        ),
        child: Row(
          spacing: wide ? 12 : 14,
          children: [
            // A wider menu with rows that are on or off keeps a column at their start for the check.
            if (checks && wide)
              SizedBox.square(
                dimension: box,
                child: item.checked == true
                    ? CustomPaint(
                        painter: CheckMarkPainter(
                          ink,
                          MediaQuery.textScalerOf(context)
                              .scale(wide ? 15 : 17),
                        ),
                      )
                    : null,
              ),
            // At accessibility sizes a menu shows its words alone.
            if (item.icon case final icon? when !largeWords(context))
              inked(
                (ink) => IconTheme.merge(
                  data: IconThemeData(
                    size: wide ? 20 : 22,
                    color: ink,
                    applyTextScaling: true,
                  ),
                  child: SizedBox.square(
                    dimension: box,
                    child: Center(child: icon),
                  ),
                ),
              ),
            Expanded(
              child: Padding(
                // At accessibility sizes an iPad's rows keep about 10 points above and below their words for each 15 of the words' size (rows 61,
                // 72, 86.5, 127.5 and 174 at accessibility 1, 2, 3 and 5).
                padding: EdgeInsets.symmetric(vertical: large ? 10 * k : 6),
                child: MenuWords(
                  label: item.label!,
                  subtitle: item.subtitle,
                  size: wide ? 15 : 17,
                  weight: heading ? FontWeight.w600 : null,
                  inked: inked,
                  grey: glassTextStyle(
                    GlassTextTone.secondary,
                    dark,
                    strong,
                    opacity: act == null ? .3 : 1,
                  ),
                ),
              ),
            ),
            if (more)
              SizedBox(
                width: 40,
                child: Center(
                  child: MenuChevron(
                    way: heading ? AxisDirection.down : AxisDirection.right,
                    color: ink,
                    height: 10 * k,
                    weight: 1.7,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    final words = MenuCheck(
      checked: item.checked,
      marks: mark,
      ink: ink,
      child: content,
    );
    final row = GlassRow(
      key: chosen
          ? chosenRow
          : more && !heading
          ? _subRows.putIfAbsent(item, GlobalKey.new)
          : null,
      onTap: act,
      // On a wider screen the row whose submenu is open stays marked.
      child: more && wide
          ? _Opened(
              open: subs.elementAtOrNull(depth)?.item == item,
              ink: menuInk.at(dark, strong),
              child: words,
            )
          : words,
    );
    if (!more || !wide) return row;
    return CallbackShortcuts(
      bindings: {
        SingleActivator(
          Directionality.of(context) == TextDirection.ltr
              ? LogicalKeyboardKey.arrowRight
              : LogicalKeyboardKey.arrowLeft,
        ): act!,
      },
      child: row,
    );
  }

  /// The rows of the menu or of a submenu. While a submenu of theirs is open a tap on them puts it away.
  Widget panel(int depth, Widget rows) {
    final under = subs.length > depth;
    return GestureDetector(
      key: _panels[depth],
      excludeFromSemantics: true,
      onTap: under ? () => shutSubs(depth) : null,
      child: AbsorbPointer(
        absorbing: under,
        child: ExcludeFocus(excluding: under, child: rows),
      ),
    );
  }

  /// The rows [items], with the measures of a [wide] screen or a phone: of the menu, or [depth] submenus on. A [heading] over them goes back.
  Widget rows(
    BuildContext context,
    List<GlassMenuItem> items,
    bool wide,
    double dark,
    double strong, {
    GlassMenuItem? heading,
    int depth = 0,
  }) {
    final ink = menuInk.at(dark, strong),
        line = wide ? MenuLine.wide(ink: ink) : MenuLine(ink: ink),
        first = items.indexWhere((item) => item.checked == true),
        checks = items.any((item) => item.checked != null);
    Widget row(GlassMenuItem item, {bool chosen = false}) => _row(
      context,
      item,
      chosen: chosen,
      wide: wide,
      box: MediaQuery.textScalerOf(context).scale(wide ? 22 : 24),
      checks: checks,
      dark: dark,
      strong: strong,
      depth: depth,
      heading: item == heading,
    );
    return GlassRows(
      child: _MenuColumn(
        side: order,
        head: heading == null ? 0 : 2,
        children: [
          if (heading != null) ...[row(heading), line],
          for (final (i, item) in items.indexed)
            item.label == null
                ? line
                : row(
                    item,
                    chosen: depth == 0 && heading == null && i == first,
                  ),
        ],
      ),
    );
  }

  /// The submenus beside the menu, on a wider screen.
  List<Widget> subsBeside(double dark, double strong) => [
    for (var i = 0; i < subKeys.length; i++)
      Submenu.beside(
        item: subs.elementAtOrNull(i)?.item,
        builder: (context, item) => _sideMenu(context, i, item, dark, strong),
      ),
  ];

  // On a wider screen, a row's own rows on glass of their own beside the panel it is in, the first level with it, as an iPad's.
  Widget _sideMenu(
    BuildContext context,
    int depth,
    GlassMenuItem item,
    double dark,
    double strong,
  ) {
    final ltr = Directionality.of(context) == TextDirection.ltr;
    void shut() => shutSubs(depth);
    final place = _Beside(
      subAt[depth],
      width: menuWidthOn(context, item.items!),
      back: depth == 0 ? subBack : 1,
      held: depth == 0 ? held : Alignment.center,
      ltr: ltr,
      safe: MediaQuery.paddingOf(context),
    );
    return LayoutBuilder(
      builder: (context, box) => SubmenuGrowth(
        from: place.from(box.biggest),
        full: subBack,
        child: CustomSingleChildLayout(
          delegate: place,
          // Of the menu, so that a tap on it isn't one beside it.
          child: RawPopoverTapRegion(
            child: GlassPanel(
              thin: .75,
              child: Glass(
                shape: const GlassShape.rounded(28),
                brightness: brightness,
                child: RowsScope(
                  opened: context
                      .dependOnInheritedWidgetOfExactType<RowsScope>()!
                      .opened,
                  label: item.label,
                  child: CallbackShortcuts(
                    bindings: {
                      const SingleActivator(LogicalKeyboardKey.escape): shut,
                      SingleActivator(
                        ltr
                            ? LogicalKeyboardKey.arrowLeft
                            : LogicalKeyboardKey.arrowRight,
                      ): shut,
                    },
                    child: Focus(
                      focusNode: subKeys[depth],
                      includeSemantics: false,
                      child: panel(
                        depth + 1,
                        SingleChildScrollView(
                          primary: false,
                          padding: const EdgeInsets.all(_sidePad),
                          child: rows(
                            context,
                            item.items!,
                            true,
                            dark,
                            strong,
                            depth: depth + 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Marks a row as a finger on it does, for as long as its submenu is [open].
class _Opened extends StatelessWidget {
  const _Opened({required this.open, required this.ink, required this.child});

  final bool open;
  final Color ink;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: open ? 1 : 0),
    duration: const Duration(milliseconds: 150),
    builder: (context, share, child) => DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: rowMark(ink, share),
      ),
      child: child,
    ),
    child: child,
  );
}

/// An open submenu: the row it came out of, where on the screen that and the rows round it were, and the row's focus where a key opened it.
class OpenSub {
  /// The submenu of [item].
  const OpenSub(
    this.item, {
    required this.panel,
    required this.row,
    this.asker,
  });

  /// The row it came out of.
  final GlassMenuItem item;

  /// The rows that one is among, and it.
  final Rect panel, row;

  /// The row's focus, where a key opened it.
  final FocusNode? asker;
}

/// How large a menu on a wider screen is while a submenu of it is open, and the submenu itself.
const subBack = .99;

// How far a submenu lies over the edge of what it came out of, and the room round its rows.
const _sideOver = 10.0, _sidePad = 8.0;

// A submenu's glass beside the panel its row is in: after it, or before it where there is no room, and moved to where all of it shows.
class _Beside extends SingleChildLayoutDelegate {
  const _Beside(
    this.sub, {
    required this.width,
    required this.back,
    required this.held,
    required this.ltr,
    required this.safe,
  });

  final OpenSub sub;

  // The panel draws back to [back] of its size, towards [held].
  final double width, back;
  final Alignment held;
  final bool ltr;
  final EdgeInsets safe;

  static const _room = 8.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints box) => BoxConstraints(
    minWidth: width,
    maxWidth: width,
    maxHeight: math.max(0, box.maxHeight - safe.vertical - 2 * _room),
  );

  double _left(Size size) {
    final panel = sub.panel,
        less = panel.width * (1 - back) / 2,
        before = panel.left + less * (1 + held.x) + _sideOver - width,
        after = panel.right - less * (1 - held.x) - _sideOver;
    final least = safe.left + _room,
        most = size.width - safe.right - _room - width;
    final left = ltr
        ? (after <= most || before < least ? after : before)
        : (before >= least || after > most ? before : after);
    return left.clamp(least, math.max(least, most));
  }

  // The middle of the row it came out of.
  double get _level {
    final still = held.withinRect(sub.panel).dy;
    return still + (sub.row.center.dy - still) * back;
  }

  /// Where it grows out of the panel, on an overlay of [size].
  Offset from(Size size) {
    final left = _left(size), after = left + width / 2 > sub.panel.center.dx;
    return Offset(after ? left : left + width, _level);
  }

  @override
  Offset getPositionForChild(Size size, Size child) {
    // Out of a menu that opened upwards it ends where that does at the latest.
    final top = safe.top + _room,
        foot = held.y > 0
            ? sub.panel.bottom
            : size.height - safe.bottom - _room;
    return Offset(
      _left(size),
      (_level - sub.row.height / 2 - _sidePad).clamp(
        top,
        math.max(top, foot - child.height),
      ),
    );
  }

  @override
  bool shouldRelayout(_Beside old) =>
      sub != old.sub ||
      width != old.width ||
      back != old.back ||
      held != old.held ||
      ltr != old.ltr ||
      safe != old.safe;
}

// A menu's rows, the first at the top, or on glass that lies above its button the first at the foot. The [head], a submenu's heading and the
// line under it, stays at the top.
class _MenuColumn extends Column {
  const _MenuColumn({
    required this.side,
    required this.head,
    required super.children,
  }) : super(
         mainAxisSize: MainAxisSize.min,
         crossAxisAlignment: CrossAxisAlignment.stretch,
       );

  final UnfoldSide? side;
  final int head;

  @override
  RenderFlex createRenderObject(BuildContext context) =>
      _RenderMenuColumn(side, head);

  @override
  void updateRenderObject(BuildContext context, RenderFlex renderObject) {
    super.updateRenderObject(context, renderObject);
    (renderObject as _RenderMenuColumn).keep(side, head);
  }
}

class _RenderMenuColumn extends RenderFlex {
  _RenderMenuColumn(this._side, this._head)
    : super(
        direction: Axis.vertical,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
      );

  UnfoldSide? _side;
  int _head;

  void keep(UnfoldSide? side, int head) {
    if (side == _side && head == _head) return;
    if (attached) _side?.unheard(_turned);
    _side = side;
    _head = head;
    if (attached) side?.hear(_turned);
    markNeedsLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _side?.hear(_turned);
  }

  @override
  void detach() {
    _side?.unheard(_turned);
    super.detach();
  }

  // Each row and its height, as laid out.
  List<(FlexParentData, double)> _rows = const [];

  @override
  void performLayout() {
    super.performLayout();
    _rows = [
      for (final row in getChildrenAsList())
        (row.parentData! as FlexParentData, row.size.height),
    ];
    if (_side?.above ?? false) _place();
  }

  // Which way the glass opens is known only after its rows are laid out. Turned over they are as high, so they only change places.
  void _turned() {
    if (!hasSize) return;
    _place();
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  void _place() {
    final rest = _rows.sublist(math.min(_head, _rows.length));
    var y = 0.0;
    for (final (at, high) in [
      ..._rows.take(_head),
      ...(_side!.above ? rest.reversed : rest),
    ]) {
      at.offset = Offset(at.offset.dx, y);
      y += high;
    }
  }
}
