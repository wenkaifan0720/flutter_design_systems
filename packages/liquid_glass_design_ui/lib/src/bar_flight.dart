import 'dart:math' as math;
import 'dart:ui' as ui show Image, ImageFilter, PictureRecorder;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'change.dart' show GlassLook;
import 'glass.dart';
import 'group.dart';
import 'in_sight.dart';
import 'lists.dart' show GlassBadge;
import 'motion.dart';
import 'run.dart';
import 'source.dart' show GlassSourceBox, loneGlassIn;
import 'unfold.dart' show GlassUnfold;
import 'warm_up.dart';
import 'soft.dart';

// The buttons of the bars over a push and back, as Apple's (iOS 27.2): the titles go with their pages, the glass of the buttons stays where it
// is, over both, and becomes the next page's.
//
// Nothing here is exported. A page tells its [BarPage] which groups of buttons its bars have; as another page comes in or the page goes,
// the navigator's [BarFlight] hides both pages' groups and draws them itself, over the pages, until they rest where the next page has them.
// So it does with the groups of one page that changes them itself, as Select becomes Done: the bars say before they are built again, and
// draw them ([BarOwnFlight]).

/// Where in a page's bars a group of buttons stands.
enum BarEnd {
  /// The start of the bar at the top.
  leading,

  /// Its end.
  trailing,

  /// The bar at the foot.
  foot,
}

/// A bar that tells its page its title.
mixin NamedBar<T extends StatefulWidget> on State<T> {
  BarPage? _onPage;

  /// The words of its title; null when it has none.
  String? get titleWords;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final page = _PageScope.of(context);
    if (page == _onPage) return;
    _onPage?._named.remove(this);
    _onPage = page?.._named.add(this);
  }

  // What the page has let go of can't be asked any more. Where it comes back, on another page too, its dependencies change.
  @override
  void deactivate() {
    _onPage?._named.remove(this);
    _onPage = null;
    super.deactivate();
  }
}

/// Tells the groups of buttons in [child] where they stand.
class BarSlot extends InheritedWidget {
  /// Hands [end] to the groups in [child].
  const BarSlot({
    super.key,
    required this.end,
    this.shown = true,
    required super.child,
  });

  /// Where they stand.
  final BarEnd end;

  /// Whether the bar is there.
  final bool shown;

  /// The nearest around [context].
  static BarSlot? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BarSlot>();

  @override
  bool updateShouldNotify(BarSlot old) => old.end != end || old.shown != shown;
}

// Knows whether it is on the page still: what the page has let go of in this frame is mounted until its end, and can't be asked any more.
mixin _InTree<T extends StatefulWidget> on State<T> {
  bool _inTree = true;

  @override
  void activate() {
    super.activate();
    _inTree = true;
  }

  @override
  void deactivate() {
    _inTree = false;
    super.deactivate();
  }
}

/// The groups of buttons in the bars of one page.
class BarPage {
  /// Of the page that [shown] says is on a [navigator], over [before], which [comeBack] goes back to.
  BarPage(this.navigator, {this.before, this.comeBack});

  /// The navigator the page is on; null when it isn't on one any more.
  final NavigatorState? Function() navigator;

  /// The page that Back goes to; null where that is none of glass's.
  final BarPage? Function()? before;

  /// Goes back to this page from whatever lies over it.
  final VoidCallback? comeBack;

  final _named = <NamedBar<StatefulWidget>>{};
  String? _name;

  // What its bar says, where one shows a title: of the tabs of a page the one in sight. A page that is let go while another lies over it
  // keeps the name it had.
  String? get _title {
    final page = _root.currentContext as Element?;
    if (page == null) return _name;
    for (final bar in _named) {
      if (!inSight(bar.context, page: page)) continue;
      final words = bar.titleWords;
      if (words != null && words.isNotEmpty) return _name = words;
    }
    return _name;
  }

  /// The title of the page that Back goes to from the one around [context]; null where there is none.
  static String? titleBefore(BuildContext context) =>
      _PageScope.of(context)?.before?.call()?._title;

  /// The pages one can go back to from the one around [context], the nearest first: what each is called, where it has a title, and how one
  /// goes there.
  static List<({String? title, VoidCallback comeBack})> allBefore(
    BuildContext context,
  ) {
    final pages = <({String? title, VoidCallback comeBack})>[];
    for (
      var page = _PageScope.of(context)?.before?.call();
      page != null;
      page = page.before?.call()
    ) {
      if (page.comeBack case final comeBack?) {
        pages.add((title: page._title, comeBack: comeBack));
      }
    }
    return pages;
  }

  final _pieces = <_BarPieceState>{};
  final _titles = <_BarTitleState>{};
  final _tabs = <_BarTabsState>{};
  final _root = GlobalKey();

  /// [child], the page, whose bars' groups come here.
  Widget wrap(Widget child) => _PageScope(
    page: this,
    child: KeyedSubtree(key: _root, child: child),
  );

  RenderObject? get _box => _root.currentContext?.findRenderObject();

  // The tab bar at its foot, if it shows one.
  _BarTabsState? get _foot =>
      _tabs.where((tabs) => tabs._place != null).firstOrNull;

  Rect? _at(_InTree piece) {
    final page = _box,
        box = piece.mounted && piece._inTree
            ? piece.context.findRenderObject()
            : null;
    if (page is! RenderBox ||
        !page.attached ||
        !page.hasSize ||
        box is! RenderBox ||
        !box.attached ||
        !box.hasSize ||
        box.size.isEmpty ||
        !(box.parent?.paintsChild(box) ?? true)) {
      return null;
    }
    return MatrixUtils.transformRect(
      box.getTransformTo(page),
      Offset.zero & box.size,
    );
  }

  _Before? _before;

  // A bar is about to be built again, with other buttons or the same. Where they stand now, and where on them what they show, is known only
  // until then.
  void _stands() {
    if (_before != null || _pieces.isEmpty && _titles.isEmpty) return;
    _before = _Before(this);
    SchedulerBinding.instance.addPostFrameCallback((_) {
      final before = _before!, nav = navigator();
      _before = null;
      if (nav == null || !nav.mounted || before.ends.isEmpty) return;
      BarFlight.of(nav)._set(this, before);
    });
  }

  // In this frame there is something else at [end] of the bars: from here on the flight draws what was there, first of all as it was.
  void _changes(BarEnd? end) {
    final before = _before, nav = navigator();
    if (end == null || nav == null || !nav.mounted) return;
    if (before == null ||
        before.ends.contains(end) ||
        before.menus.contains(end)) {
      return;
    }
    if (BarFlight.of(nav)._rest(this, before, end)) before.ends.add(end);
  }

  // Where each group stands on the page: at the top counted from its end of the bar, at the foot in reading order within its half. A search
  // field between other groups takes the room they leave, and stands for itself (all of it as on Apple's). [words] on glass that are no
  // button stand for themselves too; they go with their page.
  Map<_Place, (_BarPieceState, Rect)> _placed({bool words = false}) {
    final rows = <BarEnd, List<(_BarPieceState, Rect)>>{};
    final places = <_Place, (_BarPieceState, Rect)>{};
    for (final piece in _pieces) {
      final slot = piece._slot, at = _at(piece);
      if (slot == null || !slot.shown || at == null) continue;
      if (piece.widget.words) {
        if (words) places[(slot.end, false, -1)] = (piece, at);
        continue;
      }
      (rows[slot.end] ??= []).add((piece, at));
    }
    for (final MapEntry(key: end, value: row) in rows.entries) {
      final rtl = Directionality.of(row.first.$1.context) == TextDirection.rtl;
      row.sort(
        (a, b) => a.$2.center.dx.compareTo(b.$2.center.dx) * (rtl ? -1 : 1),
      );
      if (end != BarEnd.foot) {
        for (final (i, piece) in row.indexed) {
          final start = end == BarEnd.leading;
          places[(end, start, start ? i : row.length - 1 - i)] = piece;
        }
        continue;
      }
      final middle =
              (_root.currentContext!.findRenderObject()! as RenderBox)
                  .size
                  .width /
              2,
          field = row.indexWhere((p) => p.$1._isField(p.$2)),
          last = row.length - 1;
      var starts = 0, ends = 0;
      for (final (i, piece) in row.indexed) {
        if (i == field && i > 0 && i < last) {
          places[(end, true, -1)] = piece;
        } else if (field < 0
            ? (piece.$2.center.dx < middle) != rtl
            : i < field || i == 0 && last > 0) {
          places[(end, true, starts++)] = piece;
        } else {
          places[(end, false, ends++)] = piece;
        }
      }
    }
    return places;
  }
}

// The groups of a page as they stood before a frame that builds its bars again.
class _Before {
  _Before(BarPage page)
    : all = {...page._pieces},
      placed = {
        for (final MapEntry(key: place, value: (piece, at))
            in page._placed(words: true).entries)
          place: (piece, at, piece.widget, piece._marks(piece.widget)),
      },
      titles = {
        for (final title in page._titles)
          if (title.widget.shown)
            if (page._at(title) case final at?)
              title: at.shift(Offset(title._off.value, 0)),
      },
      menus = {
        for (final piece in page._pieces)
          if (piece._slot case final slot? when slot.shown && piece._inTree)
            if (GlassUnfold.anyOpenIn(piece.context)) slot.end,
      };

  final Set<_BarPieceState> all;
  final Map<_Place, (_BarPieceState, Rect, BarPiece, List<_Mark>)> placed;
  final Map<_BarTitleState, Rect> titles;

  // Where a menu is out of a group, or folds back into it: its glass goes on into what stands there now.
  final Set<BarEnd> menus;

  // Where something is changing.
  final ends = <BarEnd>{};

  // Whether [now] there are other buttons at [end] of the bars of [page]. A search under way sees to itself, and so does a bar that comes
  // or goes.
  bool others(
    BarPage page,
    BarEnd end,
    Map<_Place, (_BarPieceState, Rect)> now,
  ) {
    if (menus.contains(end)) return false;
    final stood = {
          for (final MapEntry(key: place, value: (piece, _, was, _))
              in placed.entries)
            if (place.$1 == end) place: (piece, was),
        },
        next = {
          for (final MapEntry(key: place, value: (piece, _)) in now.entries)
            if (place.$1 == end) place: piece,
        };
    bool stands(_BarPieceState piece) =>
        stood.values.any((it) => it.$1 == piece);
    if (stood.values.any((it) => it.$2.open) ||
        next.values.any(
          (piece) => piece.widget.open || all.contains(piece) && !stands(piece),
        ) ||
        page._pieces.any(
          (piece) =>
              piece._slot?.end == end &&
              stands(piece) &&
              !next.containsValue(piece),
        )) {
      return false;
    }
    return stood.length != next.length ||
        stood.entries.any((entry) {
          final (piece, was) = entry.value;
          final to = next[entry.key];
          return to == null || !to._shows(was, same: to == piece);
        });
  }
}

/// [child], a bar of a page, or a part of it that is built after the bar's groups: it draws the groups at [ends] of the bars where the page
/// changes them itself, over [child], from the first frame of that on.
class BarOwnFlight extends StatefulWidget {
  /// Creates it.
  const BarOwnFlight({
    super.key,
    required this.bar,
    required this.ends,
    this.child,
  });

  /// The bar as it is now: this is built again whenever that is.
  final Widget bar;

  /// Which it draws.
  final Set<BarEnd> ends;

  /// What it is as large as; as large as may be when null.
  final Widget? child;

  /// The bar around [context] is about to be built again, with other groups or the same.
  static void before(BuildContext context) => _PageScope.of(context)?._stands();

  @override
  State<BarOwnFlight> createState() => _BarOwnFlightState();
}

class _BarOwnFlightState extends State<BarOwnFlight> {
  @override
  void didUpdateWidget(BarOwnFlight old) {
    super.didUpdateWidget(old);
    if (widget.child != null) BarOwnFlight.before(context);
  }

  @override
  Widget build(BuildContext context) => _OverBar(
    children: [
      widget.child ?? const SizedBox.expand(),
      _OwnFlight(page: _PageScope.of(context), ends: widget.ends),
    ],
  );
}

// The groups that [page] changes itself, on their way at [ends] of its bars.
class _OwnFlight extends StatefulWidget {
  const _OwnFlight({required this.page, required this.ends});

  final BarPage? page;
  final Set<BarEnd> ends;

  @override
  State<_OwnFlight> createState() => _OwnFlightState();
}

class _OwnFlightState extends State<_OwnFlight> {
  BarFlight? _flight;

  @override
  void dispose() {
    _flight
      ?..removeListener(_flies)
      .._gone(widget.page!);
    super.dispose();
  }

  bool _flying = false;
  bool get _own => _flight?._owns(widget.page) ?? false;

  void _flies() {
    if (_own || _flying) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final nav = widget.page?.navigator(),
        flight = nav == null ? null : BarFlight.of(nav);
    if (flight != _flight) {
      _flight?.removeListener(_flies);
      _flight = flight?..addListener(_flies);
    }
    _flying = _own;
    final box = widget.page?._box;
    return !_flying || box is! RenderBox || !box.hasSize
        ? const SizedBox.shrink()
        : _OnPage(
            page: widget.page!,
            child: SizedBox.fromSize(
              size: box.size,
              child: ExcludeSemantics(
                child: _Groups(flight: flight!, ends: widget.ends),
              ),
            ),
          );
  }
}

// The second child over the first, which alone has a size.
class _OverBar extends MultiChildRenderObjectWidget {
  const _OverBar({required super.children});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderOverBar();
}

class _OverBarData extends ContainerBoxParentData<RenderBox> {}

class _RenderOverBar extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _OverBarData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _OverBarData> {
  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _OverBarData) child.parentData = _OverBarData();
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      firstChild!.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      firstChild!.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      firstChild!.getMinIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      firstChild!.getMaxIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      firstChild!.getDryLayout(constraints);

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => firstChild!.getDryBaseline(constraints, baseline);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      firstChild!.getDistanceToActualBaseline(baseline);

  @override
  void performLayout() {
    size = (firstChild!..layout(constraints, parentUsesSize: true)).size;
    lastChild!.layout(BoxConstraints.tight(size));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

// [child] in the places of the [page] that it lies on, wherever on it this is.
class _OnPage extends SingleChildRenderObjectWidget {
  const _OnPage({required this.page, super.child});

  final BarPage page;

  @override
  _RenderOnPage createRenderObject(BuildContext context) => _RenderOnPage(page);

  @override
  void updateRenderObject(BuildContext context, _RenderOnPage renderObject) =>
      renderObject.page = page;
}

class _RenderOnPage extends RenderProxyBox {
  _RenderOnPage(this.page);

  BarPage page;

  @override
  void performLayout() {
    child!.layout(const BoxConstraints());
    size = constraints.biggest;
  }

  Offset get _corner {
    final box = page._box;
    return box is RenderBox && box.attached && box.hasSize
        ? -MatrixUtils.transformPoint(getTransformTo(box), Offset.zero)
        : Offset.zero;
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) {
    final corner = _corner;
    transform.translateByDouble(corner.dx, corner.dy, 0, 1);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintOffset(
        offset: _corner,
        position: position,
        hitTest: (result, at) => child!.hitTest(result, position: at),
      );

  @override
  void paint(PaintingContext context, Offset offset) =>
      context.paintChild(child!, offset + _corner);
}

/// [child], a tab bar at the foot of a page, as its page tells it to the flight: it stays in its place over both pages as another one comes
/// over its own or goes.
class BarTabs extends StatefulWidget {
  /// Creates it.
  const BarTabs({super.key, required this.child});

  /// The tab bar.
  final Widget child;

  @override
  State<BarTabs> createState() => _BarTabsState();
}

class _BarTabsState extends State<BarTabs> with _InTree {
  final _hidden = ValueNotifier(false);
  BarPage? _page;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final page = _PageScope.of(context);
    if (page == _page) return;
    _page?._tabs.remove(this);
    _page = page?.._tabs.add(this);
  }

  @override
  void dispose() {
    _page?._tabs.remove(this);
    _hidden.dispose();
    super.dispose();
  }

  _RenderLent? get _box =>
      mounted && _inTree ? context.findRenderObject() as _RenderLent? : null;

  // Where it is on its page; null where it doesn't show there.
  Offset? get _place {
    final page = _page, box = _box;
    final at = page?._at(this);
    return at == null || _shownOf(box!, page!._box!) == 0 ? null : at.topLeft;
  }

  @override
  Widget build(BuildContext context) => _Lent(
    hidden: _hidden,
    child: RepaintBoundary(child: widget.child),
  );
}

/// [child], the title of a bar, as its page tells it to the flight: where a page grows out of something, the titles stay in the bar as its
/// buttons do.
class BarTitle extends StatefulWidget {
  /// Creates it.
  const BarTitle({super.key, required this.shown, required this.child});

  /// Whether the bar is there.
  final bool shown;

  /// The title.
  final Widget child;

  @override
  State<BarTitle> createState() => _BarTitleState();
}

class _BarTitleState extends State<BarTitle> with _InTree {
  final _layer = GlobalKey();
  final _hidden = ValueNotifier(false);
  final _off = _Off();

  double _far() {
    final from = _off.from, to = from == null ? null : _page?._at(this);
    return to == null ? _off.value : _between(from!, to);
  }

  // Measured on Apple's: other words start where the old ones did, and go from there.
  double _between(Rect from, Rect to) =>
      Directionality.of(context) == TextDirection.rtl
      ? from.right - to.right
      : from.left - to.left;

  BarPage? _page;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final page = _PageScope.of(context);
    if (page == _page) return;
    _page?._titles.remove(this);
    _page = page?.._titles.add(this);
  }

  @override
  void dispose() {
    _page?._titles.remove(this);
    _hidden.dispose();
    _off.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Veil(
    hidden: _hidden,
    child: _Glide(
      off: _off,
      far: _far,
      child: _OwnLayer(key: _layer, child: widget.child),
    ),
  );
}

// How much of [part] shows in [box]: a button that has gone into the group's menu is there, but isn't painted, and one on glass that opens or
// closes is on its way, or not in [box] at all while that glass flies over the page.
double _shownOf(RenderObject part, RenderObject box) {
  var shown = 1.0;
  for (var it = part; it != box;) {
    final parent = it.parent;
    if (parent == null || !parent.paintsChild(it)) return 0;
    if (parent is RenderOpacity) shown *= parent.opacity;
    it = parent;
  }
  return shown;
}

// At which end of a page's bars a group stands, whether on the side the words start from, and which one it is there.
typedef _Place = (BarEnd, bool, int);

class _PageScope extends InheritedWidget {
  const _PageScope({required this.page, required super.child});

  final BarPage page;

  // The page around [context]. On a page that a navigator within that page shows, and that isn't glass's, a bar goes with its page.
  static BarPage? of(BuildContext context) {
    final page = context.dependOnInheritedWidgetOfExactType<_PageScope>()?.page;
    return page?.navigator() == Navigator.maybeOf(context) ? page : null;
  }

  @override
  bool updateShouldNotify(_PageScope old) => old.page != page;
}

// How far something still is from its place; or where on its page it stood, for the one frame that finds that out.
class _Off extends ValueNotifier<double> {
  _Off() : super(0);

  Rect? from;

  void stay(Rect at) {
    from = at;
    notifyListeners();
  }
}

// Draws [child] as [far] to the side as it is then, and again as [off] changes.
class _Glide extends SingleChildRenderObjectWidget {
  const _Glide({required this.off, required this.far, super.child});

  final ValueNotifier<double> off;
  final double Function() far;

  @override
  _RenderGlide createRenderObject(BuildContext context) =>
      _RenderGlide(off, far);

  @override
  void updateRenderObject(BuildContext context, _RenderGlide renderObject) =>
      renderObject.off = off;
}

class _RenderGlide extends RenderProxyBox {
  _RenderGlide(this._off, this.far);

  final double Function() far;

  ValueNotifier<double> _off;
  set off(ValueNotifier<double> value) {
    if (value == _off) return;
    if (attached) {
      _off.removeListener(markNeedsPaint);
      value.addListener(markNeedsPaint);
    }
    _off = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _off.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _off.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) =>
      transform.translateByDouble(far(), 0, 0, 1);

  @override
  void paint(PaintingContext context, Offset offset) =>
      super.paint(context, offset + Offset(far(), 0));
}

/// What makes a button of one page the same button on the next.
@immutable
class BarSignId {
  /// By the app's [tag], or else by what it shows and what it is called.
  const BarSignId({this.tag, this.icon, this.label, this.name});

  /// The app's own word for it.
  final Object? tag;

  /// What it shows.
  final Widget? icon, label;

  /// What a screen reader calls it.
  final Object? name;

  @override
  String toString() => '${tag ?? label ?? icon ?? name}';

  static bool _alike(Widget? a, Widget? b) => switch ((a, b)) {
    _ when identical(a, b) => true,
    (final Icon a, final Icon b) =>
      a.icon == b.icon && a.semanticLabel == b.semanticLabel,
    (final Text a, final Text b) => a.data != null && a.data == b.data,
    _ => false,
  };

  // What stands in the middle of [sign], under what only gives it room or a badge.
  static Widget? _core(Widget? sign) => switch (sign) {
    SingleChildRenderObjectWidget(:final child?) => _core(child),
    GlassBadge(:final child) => _core(child),
    _ => sign,
  };

  static final _count = RegExp(r'\p{Nd}+', unicode: true);

  static bool _reads(Object? a, Object? b) => a is String && b is String
      ? a.replaceAll(_count, '0') == b.replaceAll(_count, '0')
      : a == b;

  bool _seems(Widget? a, Widget? b, BarSignId other) =>
      switch ((_core(a), _core(b))) {
        (null, null) => true,
        (final Icon a, final Icon b) => a.icon == b.icon,
        (Text(data: final a?), Text(data: final b?)) => _reads(a, b),
        (final a?, final b?) =>
          identical(a, b) ||
              a.runtimeType == b.runtimeType &&
                  a.key == b.key &&
                  _reads(name, other.name),
        _ => false,
      };

  /// Whether there is the same on it as on [other], which a page has in its place now. A widget of an app's own isn't known from another of
  /// its kind but by what it is called, and what counts on shows another figure at once.
  bool seems(BarSignId other) =>
      tag != null && tag == other.tag ||
      _seems(icon, other.icon, other) && _seems(label, other.label, other);

  /// Whether its icon is that of [other].
  bool seemsIcon(BarSignId other) => _seems(icon, other.icon, other);

  /// Whether both have an icon alone: on one button the one turns into the other by itself.
  bool turnsInto(BarSignId other) =>
      icon != null &&
      other.icon != null &&
      label == null &&
      other.label == null;

  @override
  bool operator ==(Object other) =>
      other is BarSignId &&
      (tag != null || other.tag != null
          ? tag == other.tag
          : _alike(icon, other.icon) &&
                _alike(label, other.label) &&
                name == other.name);

  @override
  int get hashCode => 0;
}

/// A bar's group of buttons, [child], as its page tells it to the flight.
class BarPiece extends StatefulWidget {
  /// Creates it.
  const BarPiece({
    super.key,
    required this.look,
    required this.signs,
    required this.press,
    this.search = false,
    this.button = false,
    this.open = false,
    this.words = false,
    required this.child,
  });

  /// What its glass is made of.
  final GlassLook look;

  /// Whether it is the page's search, or part of one.
  final bool search;

  /// Whether that is a button now, by itself or with others on its glass.
  final bool button;

  /// Whether that is under way.
  final bool open;

  /// Whether it is words on glass, and no button.
  final bool words;

  /// Its buttons, each by the [BarSign.index] of what lies on it.
  final Map<int, BarSignId> signs;

  /// Presses one of them.
  final ValueSetter<int> press;

  /// The group.
  final Widget child;

  @override
  State<BarPiece> createState() => _BarPieceState();
}

class _BarPieceState extends State<BarPiece> with _InTree {
  BarPage? _page;
  BarSlot? _slot;
  final _signs = <int, _BarSignState>{};
  final _hidden = ValueNotifier(false);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _slot = BarSlot.of(context);
    final page = _PageScope.of(context);
    if (page == _page) return;
    _page?._pieces.remove(this);
    _page = page?.._pieces.add(this);
    page?._changes(_slot?.end);
    // A new one on a bar that is there: the flight brings it.
    if (page?._before?.ends.contains(_slot?.end) ?? false) _veil();
  }

  // The flight draws it from now on.
  void _veil() {
    final nav = _page?.navigator();
    if (nav != null) BarFlight.of(nav)._hidden[this] = _hidden..value = true;
  }

  // What is on it is still as it was, to be drawn once more: its page hears of a change before that is built.
  @override
  void didUpdateWidget(BarPiece old) {
    super.didUpdateWidget(old);
    if (!_shows(old, same: true)) _page?._changes(_slot?.end);
  }

  @override
  void deactivate() {
    _page?._changes(_slot?.end);
    super.deactivate();
  }

  // The signs on it that there is something of, where they stand on it.
  List<_Mark> _marks(BarPiece as) {
    final box = context.findRenderObject()! as RenderBox, all = <_Mark>[];
    final keys = _signs.keys.toList()..sort();
    for (final i in keys) {
      final sign = _signs[i]!,
          id = as.signs[i],
          part = sign.context.findRenderObject();
      if (id == null || part is! RenderBox || !part.hasSize) continue;
      // What is hardly there is left where it is.
      final there = _shownOf(part, box);
      if (there < .02) continue;
      final filled = sign._filled;
      if (filled == null) continue;
      all.add((
        of: sign,
        id: id,
        corner: MatrixUtils.transformPoint(
          part.getTransformTo(box),
          Offset.zero,
        ),
        size: part.size,
        filled: filled.$1,
        blend: filled.$2,
        there: there,
      ));
    }
    return all;
  }

  // Whether its buttons are those of [as], on the [same] group or on another one.
  bool _shows(BarPiece as, {required bool same}) {
    final was = as.signs, now = widget.signs;
    return identical(was, now) ||
        widget.search && as.search ||
        was.length == now.length &&
            now.entries.every((entry) {
              final sign = was[entry.key];
              return sign != null &&
                  (sign.seems(entry.value) ||
                      same && sign.turnsInto(entry.value));
            });
  }

  @override
  void dispose() {
    _page?._pieces.remove(this);
    _hidden.dispose();
    super.dispose();
  }

  // Whether it is a search as wide as its room, and not one that is a button.
  bool _isField(Rect at) =>
      widget.search && !widget.button && at.width > 2 * at.height;

  // The light and the press that the last finger has left on its glass.
  GlassMotion? get _motion {
    for (final sign in _signs.values) {
      if (sign.mounted) {
        return sign.context
            .getInheritedWidgetOfExactType<GlassMotionScope>()
            ?.motion;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => _PieceScope(
    piece: this,
    child: _Veil(hidden: _hidden, child: widget.child),
  );
}

// A sign on a group: where its box is there, how large that is and what there is something on of it, and how much of it there is.
typedef _Mark = ({
  _BarSignState of,
  BarSignId id,
  Offset corner,
  Size size,
  Rect filled,
  BlendMode blend,
  double there,
});

class _PieceScope extends InheritedWidget {
  const _PieceScope({required this.piece, required super.child});

  final _BarPieceState piece;

  @override
  bool updateShouldNotify(_PieceScope old) => old.piece != piece;
}

/// What lies on one button of a group, the [index]th: on a layer of its own, so that the flight can carry a picture of it.
class BarSign extends StatefulWidget {
  /// Creates it.
  const BarSign({
    super.key,
    required this.index,
    this.shown = kAlwaysCompleteAnimation,
    this.wide = false,
    this.end = false,
    required this.child,
  });

  /// Which button of the group.
  final int index;

  /// How much of it the finger leaves.
  final Animation<double> shown;

  /// Whether it has more room than it needs: words that start at one end of it.
  final bool wide;

  /// Whether it stands at the end of a field, apart from its words.
  final bool end;

  /// The icon or the words.
  final Widget child;

  @override
  State<BarSign> createState() => _BarSignState();
}

(ui.Image, Offset)? _picture(
  GlobalKey key,
  double ratio,
  Offset place,
  Rect part,
) {
  final layer = switch (key.currentContext?.findRenderObject()) {
    final _RenderOwnLayer box when !part.isEmpty => box.painted,
    _ => null,
  };
  if (layer == null) return null;
  // Some are drawn a little over their box.
  final from = part.topLeft - const Offset(4, 4),
      at = (place + from) * ratio,
      corner =
          from - Offset(at.dx - at.dx.floor(), at.dy - at.dy.floor()) / ratio;
  return (
    layer.toImageSync(
      Rect.fromPoints(corner, part.bottomRight + const Offset(4, 4)),
      pixelRatio: ratio,
    ),
    -corner,
  );
}

class _BarSignState extends State<BarSign> {
  final _layer = GlobalKey();
  _BarPieceState? _piece;

  void _tell(int index) {
    if (_piece?._signs[index] == this) _piece!._signs.remove(index);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final piece = context
        .dependOnInheritedWidgetOfExactType<_PieceScope>()
        ?.piece;
    if (piece != _piece) _tell(widget.index);
    _piece = piece;
    piece?._signs[widget.index] = this;
  }

  @override
  void didUpdateWidget(BarSign old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index) return;
    _tell(old.index);
    _piece?._signs[widget.index] = this;
  }

  @override
  void dispose() {
    _tell(widget.index);
    super.dispose();
  }

  // A picture of [part] of it as it was painted last, and how far from the picture's corner its own lies: the same share of a pixel as at its
  // [place] on the page, so that nothing changes as the page draws it again. Null where it hasn't been painted.
  (ui.Image, Offset)? picture(double ratio, Offset place, Rect part) =>
      _picture(_layer, ratio, place, part);

  /// How often it has been painted: more often than for its picture if it has changed since, as an icon does that had still to load.
  int get paintings => switch (_layer.currentContext?.findRenderObject()) {
    final _RenderOwnLayer box => box.paintings,
    _ => 0,
  };

  // The part of its box that there is anything on, and how that lies on the glass: words in a paler tone take a step from its shade. Null
  // where there is nothing.
  (Rect, BlendMode)? get _filled {
    final box = context.findRenderObject()! as RenderBox,
        all = Offset.zero & box.size;
    if (!widget.wide) return (all, BlendMode.srcOver);
    Rect? words;
    var blend = BlendMode.srcOver;
    void look(RenderObject part) {
      if (part is RenderOpacity && part.opacity == 0 ||
          part is RenderAnimatedOpacity && part.opacity.value == 0) {
        return;
      }
      final (text, lines) = switch (part) {
        RenderParagraph(hasSize: true) => (
          part.text,
          part.getBoxesForSelection,
        ),
        RenderEditable(hasSize: true) => (part.text, part.getBoxesForSelection),
        _ => (null, null),
      };
      final length = text?.toPlainText().length ?? 0;
      if (length > 0) {
        blend = text?.style?.foreground?.blendMode ?? BlendMode.srcOver;
        for (final line in lines!(
          TextSelection(baseOffset: 0, extentOffset: length),
        )) {
          final at = MatrixUtils.transformRect(
            part.getTransformTo(box),
            line.toRect(),
          ).intersect(all);
          if (!at.isEmpty) words = words?.expandToInclude(at) ?? at;
        }
      }
      part.visitChildren(look);
    }

    look(box);
    return words == null
        ? null
        : (Rect.fromLTRB(words!.left, 0, words!.right, all.bottom), blend);
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: widget.shown,
    child: _piece == null
        ? widget.child
        : _OwnLayer(key: _layer, child: widget.child),
  );
}

// Keeps [child] on a layer of its own, to take a picture of a part of it.
class _OwnLayer extends SingleChildRenderObjectWidget {
  const _OwnLayer({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderOwnLayer();
}

class _RenderOwnLayer extends RenderRepaintBoundary {
  // Whether what is on it has changed since it was painted last.
  var _stale = true;
  var _paintings = 0;

  /// How often it has been painted. Where its page has it hidden, nothing else does that, so what has changed on it is painted now, or for
  /// the first time. Only after a frame.
  int get paintings {
    if (_stale && !_kept && attached && hasSize) {
      PaintingContext.repaintCompositedChild(
        this,
        // Its layer belongs to no screen then, which is as good as that.
        debugAlsoPaintedParent: true,
      );
    }
    return _paintings;
  }

  @override
  void markNeedsPaint() {
    _stale = true;
    super.markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    _stale = false;
    _paintings++;
    super.paint(context, offset);
  }

  // Null before it has been painted.
  OffsetLayer? get painted =>
      hasSize && (_kept || attached && !debugNeedsPaintNow)
      ? layer as OffsetLayer?
      : null;

  // Whether what it was painted with last will do: as its bar is built again it may be gone from it already, or about to be painted anew.
  static var _kept = false;
}

extension on RenderObject {
  bool get debugNeedsPaintNow {
    var needs = false;
    assert(() {
      needs = debugNeedsPaint;
      return true;
    }());
    return needs;
  }
}

// Paints nothing and takes no finger while the flight draws what is in it.
class _Veil extends SingleChildRenderObjectWidget {
  const _Veil({required this.hidden, super.child});

  final ValueNotifier<bool> hidden;

  @override
  _RenderVeil createRenderObject(BuildContext context) => _RenderVeil(hidden);

  @override
  void updateRenderObject(BuildContext context, _RenderVeil renderObject) =>
      renderObject.hidden = hidden;
}

class _RenderVeil extends RenderProxyBox {
  _RenderVeil(this._hidden);

  ValueNotifier<bool> _hidden;
  set hidden(ValueNotifier<bool> value) {
    if (value == _hidden) return;
    if (attached) {
      _hidden.removeListener(markNeedsPaint);
      value.addListener(markNeedsPaint);
    }
    _hidden = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _hidden.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _hidden.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      !_hidden.value && super.hitTest(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_hidden.value) super.paint(context, offset);
  }
}

// A veil over a part that the flight draws as it is, and not a picture of it: what is in it hears a finger and knows where it is meanwhile, as if
// its page stood still.
class _Lent extends _Veil {
  const _Lent({required super.hidden, super.child});

  @override
  _RenderLent createRenderObject(BuildContext context) => _RenderLent(hidden);
}

class _RenderLent extends _RenderVeil {
  _RenderLent(super._hidden);

  // What draws it meanwhile.
  _RenderLentOver? _over;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _hidden.addListener(markNeedsSemanticsUpdate);
  }

  @override
  void detach() {
    _hidden.removeListener(markNeedsSemanticsUpdate);
    _over?.markNeedsPaint();
    super.detach();
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) {
    final over = _over, place = over?._tabs._place;
    if (place == null || !_hidden.value) {
      return super.applyPaintTransform(child, transform);
    }
    final back = Matrix4.tryInvert(getTransformTo(over));
    if (back == null) return super.applyPaintTransform(child, transform);
    transform
      ..multiply(back)
      ..translateByDouble(place.dx, place.dy, 0, 1);
  }
}

// Draws a tab bar over the pages, where its page has it.
class _LentOver extends LeafRenderObjectWidget {
  const _LentOver({
    super.key,
    required this.tabs,
    required this.there,
    required this.takes,
  });

  final _BarTabsState tabs;
  // How much of it there is.
  final double there;
  // Whether it takes a finger.
  final bool takes;

  @override
  _RenderLentOver createRenderObject(BuildContext context) =>
      _RenderLentOver(tabs, there, takes);

  @override
  void updateRenderObject(BuildContext context, _RenderLentOver renderObject) =>
      renderObject
        ..there = there
        ..takes = takes;
}

class _RenderLentOver extends RenderBox {
  _RenderLentOver(this._tabs, this._there, this.takes);

  final _BarTabsState _tabs;
  _RenderLent? _lent;
  bool takes;
  double _there;
  set there(double value) {
    if (value == _there) return;
    _there = value;
    markNeedsPaint();
  }

  final _faint = LayerHandle<OpacityLayer>();

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  bool get isRepaintBoundary => true;

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _lent = _tabs._box?.._over = this;
  }

  @override
  void detach() {
    if (_lent?._over == this) _lent!._over = null;
    _lent = null;
    super.detach();
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final place = takes ? _tabs._place : null;
    return place != null &&
        result.addWithPaintOffset(
          offset: place,
          position: position,
          hitTest: (result, at) =>
              _lent?.child?.hitTest(result, position: at) ?? false,
        );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final bar = _lent?.child,
        place = _there > 0 && (bar?.attached ?? false) ? _tabs._place : null;
    if (place == null || bar == null) {
      _faint.layer = null;
    } else if (_there == 1) {
      _faint.layer = null;
      context.paintChild(bar, offset + place);
    } else {
      _faint.layer = context.pushOpacity(
        offset,
        (_there * 255).round(),
        (context, offset) => context.paintChild(bar, offset + place),
        oldLayer: _faint.layer,
      );
    }
  }

  @override
  void dispose() {
    _faint.layer = null;
    super.dispose();
  }
}

/// The groups of buttons of a navigator's bars, on their way from one page's places to the next one's.
class BarFlight extends ChangeNotifier {
  BarFlight._(this._nav);

  static final _all = Expando<BarFlight>('bar flights');

  /// The one of [navigator].
  static BarFlight of(NavigatorState navigator) =>
      _all[navigator] ??= BarFlight._(navigator);

  final NavigatorState _nav;
  OverlayEntry? _entry;
  final _flown = <_Piece>[];
  final _titles = <_Title>[];
  final _hidden = <State, ValueNotifier<bool>>{};

  // When it was last drawn.
  Duration _at = Duration.zero;
  int _fingers = 0;
  BarPage? _now, _was;
  bool _due = false, _back = false;
  // Whether the page grows out of something on the one before it, or goes back into that.
  bool Function() _zooms = _never;
  // Whether the pages are still on their way.
  bool Function() _slides = _never;
  static bool _never() => false;
  ({BarPage under, double Function() out, bool zooms})? _hold;
  // Whether what is over the pages is there for that alone.
  bool _leans = false;
  // Whether what flies is a page's own change alone, which its bars draw; the titles that are on their way then, and what moves it all.
  bool _own = false;
  final _glides = <_BarTitleState, Run>{};
  Ticker? _ticker;
  // The tab bar over the pages: that of the page that comes, or else of the one that goes. One of a page under a finger takes no finger itself.
  ({_BarTabsState of, Fade there, bool takes})? _tabs;
  // Whether the glass at the top and at the foot flows together where it comes close.
  final _joined = {false: false, true: false};

  /// [page] is there no more, without a way out; [under] was beneath it.
  void left(BarPage page, BarPage? under) {
    if (_now == page) _now = under;
  }

  /// A finger takes the page that shows back, to uncover [under]: the buttons stay in their places, and give a little by how far the page is
  /// [out] of the way, 0 to 1. One that [zooms] back gets smaller by that much instead: nothing gives, and the titles change over.
  void hold(BarPage under, double Function() out, {bool zooms = false}) {
    _hold = (under: under, out: out, zooms: zooms);
    if (_entry == null || _own) return _lean();
    // What is under way comes to its end first; a tab bar is there for the finger at once.
    if (!zooms && _now != null) _keepTabs(_now!, under);
  }

  /// The finger has let go of the page, and it is back.
  void free() {
    if (_hold == null) return;
    _hold = null;
    if (_tabs case final tabs? when tabs.of._page != _now) {
      // The page that is back has no tab bar in the place of that one.
      _leans = false;
      _slides = _never;
      return _fadeTabs();
    }
    if (_leans) _land();
  }

  // Measured on Apple's: the tab bar of a page that another one comes over stays where it is and fades, its icons all but at once. That of a
  // page that comes back is there whole from the first picture on, also for a finger, and over both pages the next page's own if it has one.
  void _keepTabs(BarPage from, BarPage to, {bool takes = false}) {
    final was = from._foot, next = to._foot;
    for (final tabs in [?was, ?next]) {
      _hidden[tabs] = tabs._hidden..value = true;
    }
    if (next != null) {
      _tabs = (of: next, there: Fade(shown: true), takes: takes);
      return;
    }
    if (was != null) {
      _tabs ??= (of: was, there: Fade(shown: true), takes: false);
    }
    if (_tabs != null) _fadeTabs();
  }

  void _fadeTabs() {
    final (:of, :there, takes: _) = _tabs!;
    _tabs = (of: of, there: there, takes: false);
    there.go(shown: false, time: .1, curve: Curves.easeOutCubic);
  }

  // The page beneath has been laid out once there is something of it to see.
  void _lean() => SchedulerBinding.instance.addPostFrameCallback((_) {
    final hold = _hold, page = _now;
    if (hold == null || page == null || _leans || !_nav.mounted) return;
    // Something else has come over the pages since.
    if (_flown.isNotEmpty || _titles.isNotEmpty) return;
    final next = hold.under._placed();
    _take(page);
    if (hold.zooms) {
      _retitle(page, hold.under);
    } else {
      _keepTabs(page, hold.under);
    }
    if (_nothing && next.isEmpty) return;
    _leans = true;
    if (hold.zooms) return _cover([page, hold.under]);
    final search =
        _flown.any((p) => p.search) ||
        next.values.any((p) => p.$1.widget.search);
    for (final (piece, place) in _pairs(next)) {
      // Apple's: at the foot they give no way with a search among them.
      if (search && place.$1 == BarEnd.foot) continue;
      piece._next = next[place]!.$2;
    }
    _cover([page, hold.under]);
  });

  /// [page] is the one that shows, without a way to it.
  void stand(BarPage? page) {
    _now = page;
    _hold = null;
    if (_entry != null || _own) _land();
  }

  bool get _nothing => _flown.isEmpty && _titles.isEmpty && _tabs == null;

  /// [page] comes in over the one that shows, or is uncovered as that one goes [back], on their way while the pages [slides]. Its groups have
  /// their places only once it is laid out, and by then the page knows whether it [zooms].
  void turn(
    BarPage page, {
    bool back = false,
    bool Function() zooms = _never,
    required bool Function() slides,
  }) {
    _hold = null;
    _back = back;
    _zooms = zooms;
    _slides = slides;
    _leans = false;
    _was ??= _now;
    _now = page;
    if (_due) return;
    _due = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _due = false;
      final from = _was, to = _now;
      _was = null;
      if (!_nav.mounted || from == null || to == null || from == to) return;
      _start(from, to);
    });
  }

  // Takes over the groups of [page].
  void _take(BarPage page) {
    for (final MapEntry(:key, value: (piece, at)) in page._placed().entries) {
      if (_has(piece)) continue;
      _flown.add(
        _Piece(
          piece,
          piece.widget,
          piece._marks(piece.widget),
          at,
          key,
          vsync: _nav,
        )..menu = GlassUnfold.foldingIn(piece.context),
      );
    }
  }

  bool _has(_BarPieceState piece) => _flown.any((p) => p._group == piece);

  // Which group becomes which: a search the other page's search, and the others what stands in their place there.
  // On one page, at the [ends] that change: what keeps a button, before all.
  List<(_Piece, _Place)> _pairs(
    Map<_Place, (_BarPieceState, Rect)> next, {
    Set<BarEnd>? ends,
  }) {
    final all = <(_Piece, _Place)>[],
        left = {...next},
        was = [
          for (final piece in _flown)
            if (!piece.rides && (ends?.contains(piece.slot.$1) ?? true)) piece,
        ];
    void pair(_Piece piece, _Place place) {
      all.add((piece, place));
      was.remove(piece);
      left.remove(place);
    }

    for (final MapEntry(key: place, value: (to, _)) in next.entries) {
      if (!to.widget.search) continue;
      final from = was.where((p) => p.search).firstOrNull;
      if (from != null) pair(from, place);
    }
    if (ends != null) {
      for (final MapEntry(key: place, value: (to, _)) in next.entries) {
        if (!left.containsKey(place)) continue;
        bool keeps(_Piece piece) =>
            piece.slot.$1 == place.$1 &&
            piece.words == to.widget.words &&
            piece.signs.any(
              (sign) =>
                  !sign.leaves && to.widget.signs.values.any(sign.id.seems),
            );
        final from =
            was.where((p) => p.slot == place && keeps(p)).firstOrNull ??
            was.where(keeps).firstOrNull;
        if (from != null) pair(from, place);
      }
    }
    // What is on its way already before what is on its way out.
    for (final gone in [false, true]) {
      for (final piece in [...was]) {
        if (piece.gone == gone && left.containsKey(piece.slot)) {
          pair(piece, piece.slot);
        }
      }
    }
    return all;
  }

  // Draws them over the pages from here on, instead of those of [pages].
  void _cover(List<BarPage> pages) {
    for (final page in pages) {
      for (final piece in page._pieces) {
        if ((piece._slot?.shown ?? false) && !piece.widget.words) {
          _hidden[piece] = piece._hidden..value = true;
        }
      }
    }
    for (final title in _titles) {
      _hidden[title.of] = title.of._hidden..value = true;
    }
    if (_entry != null) return;
    if (_own) {
      // From the bars of the one page to over both, without a stop.
      _own = false;
      _ticker?.dispose();
      _ticker = null;
      notifyListeners();
    } else {
      _at = SchedulerBinding.instance.currentFrameTimeStamp;
    }
    _nav.overlay!.insert(
      _entry = OverlayEntry(builder: (context) => _Flying(flight: this)),
    );
  }

  bool _owns(BarPage? page) => _own && page != null && page == _now;

  // [page] is about to show something else at [end] of its bars, in this frame: what stood there [before] is drawn as it was, instead of
  // what comes. Whether it is to be on its way then.
  bool _rest(BarPage page, _Before before, BarEnd end) {
    final there = [
      for (final MapEntry(key: place, :value) in before.placed.entries)
        if (place.$1 == end) (place, value),
    ];
    // Under a finger that takes the page back it changes at once, as with no animations; a search under way sees to itself.
    if (_hold != null ||
        _due ||
        _now != page ||
        Moves.of(_nav.context) == Moves.none ||
        there.any((it) => it.$2.$3.open) ||
        _flown.any((p) => p.rides && p.slot.$1 == end)) {
      return false;
    }
    if (_entry == null) _own = true;
    _RenderOwnLayer._kept = true;
    for (final (place, (piece, at, was, marks)) in there) {
      if (_has(piece)) continue;
      _flown.add(_Piece(piece, was, marks, at, place, vsync: _nav));
      piece._veil();
    }
    _RenderOwnLayer._kept = false;
    for (final MapEntry(key: title, value: at) in before.titles.entries) {
      title._off.stay(at);
    }
    return true;
  }

  // The bars of [page] have been laid out with what they show now: off it goes, from what was there [before].
  void _set(BarPage page, _Before before) {
    final now = page._placed(words: true),
        ends = {
          for (final end in before.ends)
            if (before.others(page, end, now)) end,
        };
    for (final MapEntry(key: title, value: from) in before.titles.entries) {
      if (title._off.from == null) continue;
      final to = title.mounted ? page._at(title) : null, run = _glides[title];
      title._off.from = null;
      if (to == null || !title.widget.shown || _now != page) {
        _glides.remove(title);
        if (title.mounted) title._off.value = 0;
        continue;
      }
      final off = title._between(from, to);
      title._off.value = off;
      if (run == null && off.abs() < .5) continue;
      (_glides[title] ??= Run(points: true))
        ..x = off
        ..go(0, _Piece._here, null);
    }
    if (_now != page || ends.isEmpty && _glides.isEmpty) {
      if (_own) _land();
      return;
    }
    // Where there is nothing else after all, the bar shows it itself.
    final same = before.ends.difference(ends);
    if (same.isNotEmpty && _own) {
      _flown.removeWhere((piece) {
        final goes = same.contains(piece.slot.$1);
        if (goes) piece.dispose();
        return goes;
      });
      _unveil(same);
    }
    _flow({
      for (final MapEntry(key: place, :value) in now.entries)
        if (ends.contains(place.$1)) place: value,
    }, ends: ends);
    if (_own && _ticker == null) {
      _at = SchedulerBinding.instance.currentFrameTimeStamp;
      _ticker = _nav.createTicker((_) => _tick())..start();
    }
    notifyListeners();
  }

  // The bars of [page] are no longer there to draw what is on its way.
  void _gone(BarPage page) {
    if (!_owns(page)) return;
    _drop();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (_flown.isEmpty && _entry == null) _unveil();
    });
  }

  // The titles of both pages, where they are to change over in their places.
  void _retitle(BarPage from, BarPage to) {
    for (final page in [from, to]) {
      for (final title in page._titles) {
        final at = page._at(title);
        if (!title.widget.shown ||
            at == null ||
            _titles.any((t) => t.of == title)) {
          continue;
        }
        final dpr = MediaQuery.devicePixelRatioOf(title.context);
        if (_picture(title._layer, dpr, at.topLeft, Offset.zero & at.size)
            case (final image, final corner)?) {
          _titles.add(
            _Title(title, image, at.topLeft - corner, dpr)
              ..there.put(page == from ? 1 : 0),
          );
        }
      }
    }
  }

  void _start(BarPage from, BarPage to) {
    if (_entry == null || _own) _take(from);
    final next = to._placed(), zooms = _zooms();
    if (zooms) {
      _retitle(from, to);
      if (_tabs != null) _fadeTabs();
    } else {
      _keepTabs(from, to, takes: true);
    }
    for (final title in _titles) {
      title.go(shown: title.of._page == to);
    }
    if (_nothing && next.isEmpty) return;
    _change(next);
    _flow(next, early: zooms);
    _cover([from, to]);
  }

  // The groups over the pages set off to where [next] has them: all, or on one page those at the [ends] that it changes.
  void _flow(
    Map<_Place, (_BarPieceState, Rect)> next, {
    Set<BarEnd>? ends,
    bool early = false,
  }) {
    final here = ends != null, calm = Moves.of(_nav.context) == Moves.calm;
    final pairs = _pairs(next, ends: ends),
        stay = [
          for (final (piece, place) in pairs)
            (
              foot: place.$1 == BarEnd.foot,
              from: piece.still,
              to: next[place]!.$2,
              look: piece._look,
              next: next[place]!.$1.widget.look,
              slides:
                  place.$1 != BarEnd.foot &&
                  piece._isField &&
                  !next[place]!.$1._isField(next[place]!.$2),
            ),
        ];
    for (final foot in calm ? const <bool>[] : _joined.keys) {
      final row = [...stay.where((s) => s.foot == foot)];
      for (final (i, a) in row.indexed) {
        for (final b in row.skip(i + 1)) {
          if (_apart(a.from, b.from) < _near || _apart(a.to, b.to) < _near) {
            _joined[foot] = true;
          }
        }
      }
    }
    // Where a group without another half goes into the glass beside it, or comes out of it: as near to its own middle as that has room.
    ({double x, bool late, GlassLook look})? beside(
      Rect at,
      bool foot,
      GlassLook look, {
      required bool from,
    }) {
      // With Reduce Motion no glass flows into other glass. On one page it slides over to it.
      if (calm && !here) return null;
      ({double x, bool late, GlassLook look})? into;
      var near = _near;
      for (final s in stay) {
        final there = from ? s.from : s.to,
            // Beside it on either page.
            far = math.min(
              _apart(at, s.from),
              _apart(at, s.to),
            );
        if (s.foot != foot || !_alike(s.look, look) || far >= near) continue;
        near = far;
        final end = there.height / 2;
        into = (
          x: at.center.dx.clamp(
            there.left + end,
            math.max(there.left + end, there.right - end),
          ),
          late: s.slides,
          look: from ? s.look : s.next,
        );
      }
      if (into != null && !calm) _joined[foot] = true;
      return into;
    }

    // Beside one that goes into other glass, or comes out of it, the next one does so too.
    void along(bool foot, Rect from, Rect to, GlassLook look, GlassLook next) =>
        stay.add((
          foot: foot,
          from: from,
          to: to,
          look: look,
          next: next,
          slides: false,
        ));

    final went = {
          for (final piece in _flown)
            if (ends?.contains(piece.slot.$1) ?? true) piece,
        },
        left = {...next};
    for (final (piece, place) in pairs) {
      went.remove(piece);
      final (to, at) = left.remove(place)!;
      piece.become(to, at, place, here: here);
    }
    went.removeWhere((piece) => piece.gone || piece.rides);
    left.removeWhere((_, value) => _has(value.$1));
    for (var more = true; more;) {
      more = false;
      for (final piece in [...went]) {
        final at = piece.still, foot = piece.slot.$1 == BarEnd.foot;
        if (piece.words) continue;
        if (beside(at, foot, piece._look, from: false)
            case (:final x, :final late, look: final next)?) {
          final was = piece._look;
          piece.merge(x, next, late: late, here: here);
          went.remove(piece);
          if (here) {
            along(foot, at, piece._to, was, next);
            more = true;
          }
        }
      }
    }
    for (final piece in went) {
      piece.leave(early: early, here: here);
    }
    for (var more = true; more;) {
      more = false;
      for (final MapEntry(key: place, value: (piece, at))
          in left.entries.toList()) {
        final foot = place.$1 == BarEnd.foot, look = piece.widget.look;
        if (piece.widget.words) continue;
        if (beside(at, foot, look, from: true)
            case (:final x, late: _, look: final was)?) {
          final comes = _Piece.coming(
            piece,
            at,
            place,
            out: x,
            was: was,
            here: here,
          );
          // Under the glass that it comes out of.
          here ? _flown.insert(0, comes) : _flown.add(comes);
          left.remove(place);
          if (here) {
            along(foot, comes._from, at, was, look);
            more = true;
          }
        }
      }
    }
    for (final MapEntry(key: place, value: (piece, at)) in left.entries) {
      _flown.add(_Piece.coming(piece, at, place, here: here));
    }
  }

  // Apple's: a search under way isn't taken to pieces. What is at its end of the bars changes for the next page's at once.
  void _change(Map<_Place, (_BarPieceState, Rect)> next) {
    final ends = {
      for (final piece in _flown)
        if (piece.open) piece.slot.$1,
      for (final MapEntry(key: place, value: (piece, _)) in next.entries)
        // One that comes back where nothing was is there at once too.
        if (piece.widget.open ||
            piece.widget.search &&
                _back &&
                !_flown.any((p) => p.slot.$1 == place.$1))
          place.$1,
    };
    for (final piece in _flown) {
      piece.rides = false;
    }
    if (ends.isEmpty) return;
    _flown.removeWhere((piece) {
      final goes = ends.contains(piece.slot.$1);
      if (goes) piece.dispose();
      return goes;
    });
    next.removeWhere((place, value) {
      if (!ends.contains(place.$1)) return false;
      final (piece, at) = value;
      _flown.add(
        _Piece(piece, piece.widget, piece._marks(piece.widget), at, place)
          ..ride(),
      );
      return true;
    });
  }

  // Glass nearer to other glass than this reaches for it, as in a bar with a search.
  static const _near = 12.5;

  static double _apart(Rect a, Rect b) =>
      math.max(b.left - a.right, a.left - b.right);

  // Whether they can lie in one group.
  static bool _alike(GlassLook a, GlassLook b) =>
      a.kind == b.kind && a.dark == b.dark;

  // Goes on to this frame, by the frames' own clock, as the pages do: they set off in the same one. Whether anything has changed.
  bool _go() {
    final now = SchedulerBinding.instance.currentFrameTimeStamp,
        dt = (now - _at).inMicroseconds / 1e6,
        out = _leans ? _hold?.out() : null;
    _at = now;
    var busy = false;
    for (final piece in _flown) {
      busy = piece.step(dt) || busy;
      if (out != null) busy = piece.lean(out) || busy;
    }
    for (final MapEntry(key: title, value: run) in _glides.entries) {
      busy = run.step(dt) || busy;
      if (title.mounted) title._off.value = run.x;
    }
    for (final title in _titles) {
      busy =
          (out == null
              ? title.there.step(dt)
              : title.lean(out, comes: title.of._page == _hold!.under)) ||
          busy;
    }
    if (_tabs case (of: _, :final there, takes: _)?) {
      // The page that goes lies over the place of the bar until it is gone.
      busy = there.step(dt) || !_leans && _slides() || busy;
    }
    return busy;
  }

  void _tick() {
    // Under a finger it stays: what the finger came down on takes it up again.
    if (_go() || _fingers > 0) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        final turns = _now?._before?.ends;
        for (final piece in _flown) {
          // The page has just changed them once more.
          if (turns?.contains(piece.slot.$1) ?? false) continue;
          for (final sign in piece.signs) {
            // On one page the same place shows what comes instead already.
            if (piece._onPage && sign.leaves) continue;
            sign.look(piece._dpr);
          }
        }
      });
      notifyListeners();
    } else if (!_leans && !_due) {
      _land();
    }
  }

  void _drop() {
    _fingers = 0;
    _leans = _own = false;
    _ticker?.dispose();
    _ticker = null;
    for (final title in _glides.keys) {
      if (title.mounted) title._off.value = 0;
    }
    _glides.clear();
    _joined.updateAll((_, _) => false);
    for (final piece in _flown) {
      piece.dispose();
    }
    _flown.clear();
    for (final title in _titles) {
      title.image.dispose();
    }
    _titles.clear();
    _tabs = null;
  }

  /// How much of a tab bar there is over the pages now; null where there is none.
  @visibleForTesting
  double? get tabs => _tabs?.there.x;

  /// The titles over the pages now, each with how much of it is there.
  @visibleForTesting
  List<({Offset at, double there})> get titles => [
    for (final title in _titles) (at: title.at, there: title.there.x),
  ];

  /// The groups over the pages now, each with how much of it is there and with its buttons.
  @visibleForTesting
  List<({Rect rect, double there, List<BarSignId> signs})> get flown => [
    for (final piece in _flown)
      (
        rect: piece.rect,
        there: piece.there,
        signs: [for (final sign in piece.signs) sign.id],
      ),
  ];

  /// The buttons' signs over the pages now: where there is anything of each, and how much.
  @visibleForTesting
  List<({BarSignId id, Rect at, double there})> get signs => [
    for (final piece in _flown)
      for (final sign in piece.signs)
        (
          id: sign.id,
          at: Rect.fromCenter(
            center: Offset(
              piece.rect.left + piece.place(sign) * piece.sideways,
              piece.rect.center.dy,
            ),
            width: sign.filled.width * piece.scale(sign) * piece.sideways,
            height: sign.filled.height * piece.scale(sign) * piece.sideways,
          ),
          there: sign.fade.x * sign.there * piece.there,
        ),
  ];

  // Every group is where its page has it: the page draws them again. A tab bar that a finger has uncovered stays over the pages.
  void _land() {
    final kept = _hold == null ? null : _tabs, own = _own;
    _drop();
    _tabs = kept;
    _unveil();
    if (own) notifyListeners();
    if (kept == null) {
      _entry?.remove();
      _entry?.dispose();
      _entry = null;
    }
    if (_hold != null) _lean();
  }

  void _unveil([Set<BarEnd>? ends]) => _hidden.removeWhere((of, hidden) {
    if (_tabs != null && of is _BarTabsState ||
        ends != null &&
            !(of is _BarPieceState && ends.contains(of._slot?.end))) {
      return false;
    }
    if (of.mounted) hidden.value = false;
    return true;
  });
}

// Measured on Apple's.
// How much larger the glass is than at rest: pushed by how fast it goes on its way, it is a fifth higher a tenth of a second on, and swings
// back a little under its size.
class _Swell {
  double x = 0, _v = 0;

  static const _push = .0275;

  bool get still => x == 0 && _v == 0;

  void step(double dt, double speed) {
    const h = 1 / 1000;
    for (var t = dt; t > 0; t -= h) {
      final d = math.min(t, h);
      _v += (1200 * (_push * speed - x) - 46 * _v) * d;
      x += _v * d;
    }
    if (speed == 0 && x.abs() < 2e-3 && _v.abs() < .05) x = _v = 0;
  }
}

// One button's sign on its way: a picture of it, and where it stands in a group of its own width.
class _Sign {
  _Sign(
    this.of,
    this._paintings,
    this.place,
    this.image,
    this.corner,
    this.box,
    this.filled,
    this.blend,
    this.id,
    this.at,
    this.wide, {
    required this.end,
    required this.fade,
    required this.press,
    required this.there,
  });

  // What it is a picture of, and where that is in the window.
  final _BarSignState of;
  final Offset place;
  // How often that had been painted for it.
  int _paintings;
  ui.Image? image;
  Offset corner;
  // Its box, what there is something on in it, and how that lies on the glass.
  final Size box;
  final Rect filled;
  final BlendMode blend;
  Offset get pivot => filled.center;
  final BarSignId id;
  // Its middle and the width of its group; how much of what that gains it goes along with, 0 at the left end to 1 at the right.
  final double at, wide;
  double keeps = 0;
  final bool end;
  final Fade fade;
  // How much of it the finger leaves.
  final Run press;
  // How much of it there was as it was taken over, which is all that is seen of it.
  final double there;
  // How far it still is from there, and how large it was drawn, at the start of this way.
  double off = 0, was = 1;
  // Where a field turns into buttons, or they into it: how far the middle of all signs of the one is from the glass's at the start and at the
  // end, how far this one is from it, and whether it is the field's own.
  ({double from, double to, double far, bool own})? field;
  // In a bar at the top the buttons that a field turns into are at once as far from the start of the glass as they will be, and what was on the
  // field slides away from there: how far it was.
  double? start;
  // Whether it is on its way out.
  bool leaves = false;

  // Our own: a blur takes several passes, for every frame and once more for every picture that glass takes of it. So there are steps of it,
  // finer where it is nearly sharp, too close to be told apart on the way, each a picture that is made once.
  static const _steps = 14, _finer = 1.8;
  final _blurred = <int, (ui.Image, int)>{};

  /// A picture of it blurred by [soft] of its own points of [dpr] pixels, or by the step nearest to that, and how many pixels further that
  /// reaches than its own.
  (ui.Image, int)? blurred(double soft, double dpr) {
    final sharp = image;
    if (sharp == null) return null;
    double at(int step) => _Signs._blur * math.pow(step / _steps, _finer);
    var step = (_steps * math.pow(math.max(soft, 0) / _Signs._blur, 1 / _finer))
        .floor();
    if (at(step + 1) - soft < soft - at(step)) step++;
    if (step == 0) return (sharp, 0);
    return _blurred[step] ??= () {
      final own = at(step) * dpr,
          sigma = Soft.few ? math.max(1.02, Soft.pixels(own)) : own,
          room = (3 * sigma).ceil();
      final rec = ui.PictureRecorder(), canvas = Canvas(rec);
      final place = Offset(room.toDouble(), room.toDouble());
      final blur = Paint()
        ..imageFilter = ui.ImageFilter.blur(
          sigmaX: sigma,
          sigmaY: sigma,
          tileMode: TileMode.decal,
        );
      // Straight from the picture takes fewer passes. A browser has programs of its own for that, which it would compile as the first page
      // comes. Those for a layer have been drawn ahead.
      if (WarmUp.web) {
        canvas
          ..saveLayer(null, blur)
          ..drawImage(sharp, place, Paint())
          ..restore();
      } else {
        canvas.drawImage(sharp, place, blur);
      }
      final picture = rec.endRecording(),
          made = picture.toImageSync(
            sharp.width + 2 * room,
            sharp.height + 2 * room,
          );
      picture.dispose();
      return (made, room);
    }();
  }

  /// Takes along what has changed on it.
  void look(double dpr) {
    if (!of.mounted || of.paintings == _paintings) return;
    _paintings = of.paintings;
    final anew = of.picture(dpr, place, filled);
    if (anew == null) return;
    dispose();
    image = anew.$1;
    corner = anew.$2;
  }

  void dispose() {
    image?.dispose();
    for (final (made, _) in _blurred.values) {
      made.dispose();
    }
    _blurred.clear();
  }
}

// A title that stays in the bar as its page comes or goes: a picture of it, and where that lies.
class _Title {
  _Title(this.of, this.image, this.at, this.dpr);

  final _BarTitleState of;
  final ui.Image image;
  final Offset at;
  final double dpr;
  final there = Run();

  // Measured on Apple's.
  static final _comes = SpringDescription.withDampingRatio(
        mass: 1,
        stiffness: 18.5 * 18.5,
      ),
      _goes = SpringDescription.withDampingRatio(mass: 1, stiffness: 22 * 22);

  void go({required bool shown}) =>
      there.go(shown ? 1 : 0, shown ? _comes : _goes, 0);

  // Under a finger the one that goes is gone once the page is a quarter smaller, and the next one starts to show when two thirds of it are.
  bool lean(double smaller, {required bool comes}) {
    final gone = 4.1 * smaller,
        x = (comes ? gone - 2 / 3 : 1 - gone).clamp(0.0, 1.0);
    if (x == there.x) return false;
    there.put(x);
    return true;
  }
}

class _Piece {
  /// [piece] as it stands at [at] on its page, with what was on it [as] it was built last.
  _Piece(
    _BarPieceState piece,
    BarPiece as,
    List<_Mark> marks,
    Rect at,
    _Place place, {
    TickerProvider? vsync,
  }) : this._(piece, as, marks, at, place, switch (piece._motion) {
         final motion? when vsync != null => GlassMotion.after(motion, vsync),
         _ => null,
       }, Fade(shown: true));

  /// [piece] on its way to [at], where nothing stood: there bit by bit, or [out] of the glass beside it, which looks as that [was].
  factory _Piece.coming(
    _BarPieceState piece,
    Rect at,
    _Place place, {
    double? out,
    GlassLook? was,
    bool here = false,
  }) {
    final it = _Piece._(
      piece,
      piece.widget,
      piece._marks(piece.widget),
      at,
      place,
      null,
      Fade(shown: out != null),
    ).._onPage = here;
    if (out == null) {
      it
        ..alone = true
        .._waits = here ? 0 : it._wait
        .._show(true);
      return it;
    }
    if (it._calm) {
      // It slides over from the other glass, as large as ever.
      it._there.put(shown: false);
      it._show(true);
    }
    final from = it._calm ? _over(out, at) : _speck(out, at);
    it
      .._whole = it._calm ? null : at.height
      .._from = from
      .._left.put(from.left)
      .._right.put(from.right)
      .._q.put(0)
      .._look = was ?? it._look
      .._go(piece, at, piece.widget.look);
    for (final sign in it.signs) {
      it._come(sign.fade..put(shown: false), true);
    }
    return it;
  }

  _Piece._(
    _BarPieceState piece,
    BarPiece as,
    List<_Mark> marks,
    Rect at,
    this.slot,
    this._motion,
    this._there,
  ) : _wait = slot.$1 == BarEnd.foot ? .056 : .092,
      _look = as.look,
      _calm = Moves.of(piece.context) == Moves.calm,
      _dpr = MediaQuery.devicePixelRatioOf(piece.context),
      _rtl = Directionality.of(piece.context) == TextDirection.rtl,
      _group = piece,
      open = as.open,
      search = as.search,
      words = as.words,
      _isField = piece._isField(at),
      _from = at,
      _to = at {
    _left.put(at.left);
    _right.put(at.right);
    _q.put(1);
    signs.addAll(_signsOf(piece, marks, at, shown: true));
  }

  // Measured on Apple's.
  // The way of both ends of the glass, .37 s with a small swing, and how long one sign takes to become another.
  static final _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 289,
    ratio: .7,
  );
  static const _time = .24;

  // Measured on Apple's (iOS 27.2, 60 pictures a second): on a page that changes its own bar the glass and the title set off at once, a
  // little slower: a tenth of the way 33 ms on, .52 after 100 and 1.03 after 300.
  static final _here = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 226,
    ratio: .75,
  );
  // Whether it is on its way on one page.
  bool _onPage = false;

  // Measured on Apple's: with Reduce Motion the glass goes the same way with less of a swing; the signs change in the same time, sharp and as
  // large as ever, and a group that only one of the pages has fades as they do.
  static final _calmSpring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 289,
    ratio: .77,
  );
  final bool _calm;

  // Measured on Apple's: how far what is on a field at the top slides by the time its glass has become the next page's buttons, 79 points at
  // .34 of that way and 115 at .52.
  static const _slides = 225.0;
  // It is as good as gone before the buttons come. By eye: .25 of it is left 90 ms on, with .1 of them, and half of them is there at 140.
  static const _slidesOut = .155, _slidesIn = (wait: .08, time: .2);

  // The page is on its way first, by so many seconds: here over the bar at the top, or at the foot.
  final double _wait;
  double _waits = 0;

  // Under a finger that takes the page back: how much of the way to the next page's width a group's ends go by the time the page is out. Its
  // signs go half as far.
  static const _give = .48, _signsGive = .5;
  Rect? _next;

  /// Where it stands, on the page that has it or had it last.
  _Place slot;

  /// The menu that folds back into it, if one does: it is told of the glass, and draws it meanwhile.
  ValueSetter<GlassSourceBox>? menu;
  final bool _rtl;
  final double _dpr;
  GlassLook _look;
  // What it looked like before, while it turns into [_look], and how much of that it is.
  GlassLook? _was;
  final _tone = Run();
  _BarPieceState? _group;
  // The light and the press that the last finger has left on it.
  final GlassMotion? _motion;
  Rect _from, _to;

  /// Whether it is a search, and one that is under way.
  bool search, open;

  /// Whether it is words on glass, and no button: it doesn't swell.
  final bool words;
  bool _isField;

  // How high it is where it stands on its page, if it goes into other glass or comes out of it: what is on it shrinks and grows with it then.
  double? _whole;

  /// Whether it is where its page has it at any time, and doesn't change.
  bool rides = false;
  final _left = Run(points: true), _right = Run(points: true), _q = Run();
  final _swell = _Swell();
  final Fade _there;
  final signs = <_Sign>[];
  // Whether it has nothing to come from or go to: it is a fifth larger while it isn't there.
  bool alone = false;

  /// Whether the next page hasn't got it.
  bool get gone => _group == null;

  // Measured on Apple's: the glass of a group without another half ends, or starts, a little over a fifth as high, inside that beside it.
  static Rect _speck(double x, Rect at) => Rect.fromCenter(
    center: Offset(x, at.center.dy),
    width: .22 * at.height,
    height: .22 * at.height,
  );

  // With Reduce Motion it is as large as at rest inside that beside it.
  static Rect _over(double x, Rect at) => Rect.fromCenter(
    center: Offset(x, at.center.dy),
    width: at.height,
    height: at.height,
  );

  double get there => _there.x;

  /// Where it is before it swells.
  Rect get still => Rect.fromLTRB(
    _left.x,
    _from.top + (_to.top - _from.top) * _q.x,
    _left.x + _wide,
    _from.bottom + (_to.bottom - _from.bottom) * _q.x,
  );

  // Its size before it swells.
  double get _wide => math.max(_right.x - _left.x, 1);
  double get _high => _from.height + (_to.height - _from.height) * _q.x;

  // How much larger it is, up and down; to the sides no more than twice as many points as up and down.
  double get _grown => _calm
      ? 0
      : alone
      ? .2 * (1 - there)
      : _swell.x;
  double get sideways => 1 + _grown * math.min(1, 2 * _high / _wide);

  Rect get rect => Rect.fromCenter(
    center: Offset(
      (_left.x + _right.x) / 2,
      _from.center.dy + (_to.center.dy - _from.center.dy) * _q.x,
    ),
    width: _wide * sideways,
    height: _high * (1 + _grown),
  );

  List<_Sign> _signsOf(
    _BarPieceState piece,
    List<_Mark> marks,
    Rect at, {
    required bool shown,
  }) {
    final all = <_Sign>[];
    for (final (:of, :id, :corner, :size, :filled, :blend, :there) in marks) {
      final paintings = of.paintings,
          picture = of.picture(_dpr, at.topLeft + corner, filled);
      if (picture == null && of.widget.end) continue;
      all.add(
        _Sign(
          of,
          paintings,
          at.topLeft + corner,
          picture?.$1,
          picture?.$2 ?? Offset.zero,
          size,
          filled,
          blend,
          id,
          corner.dx + filled.center.dx,
          at.width,
          end: of.widget.end,
          fade: Fade(shown: shown),
          press: Run()..put(of.widget.shown.value),
          there: there,
        ),
      );
    }
    // The first keeps to the left end, the last to the right one, those between in between; what is in a field to where its words start.
    all.sort((a, b) => a.at.compareTo(b.at));
    for (final (i, sign) in all.indexed) {
      sign.keeps = piece._isField(at)
          ? (_rtl == sign.end ? 0 : 1)
          : i / math.max(all.length - 1, 1);
    }
    return all;
  }

  double place(_Sign sign) {
    final wide = _wide, way = _q.x;
    if (_next != null) return sign.at + _signsGive * (wide - sign.wide);
    if (sign.start case final start?) {
      final x = start + (sign.leaves ? _slides * way : 0);
      return _rtl ? wide - x : x;
    }
    if (sign.field case (:final from, :final to, :final far, :final own)?) {
      // Measured on Apple's: what is in the field shrinks and grows around the middle of the glass, buttons around their own.
      final by = sign.leaves ? 1 - .8 * way : .2 + .8 * way;
      return wide / 2 + (from + (to - from) * way) * (own ? by : 1) + far * by;
    }
    final off = sign.off * (1 - way);
    if (_whole case final whole?) {
      final by = _high / whole;
      return off +
          (!_isField
              ? wide * sign.at / sign.wide
              : _rtl == sign.end
              ? sign.at * by
              : wide - (sign.wide - sign.at) * by);
    }
    return sign.at + sign.keeps * (wide - sign.wide) + off;
  }

  /// How large [sign] is drawn, before the glass swells.
  double scale(_Sign sign) =>
      (sign.was + (1 - sign.was) * _q.x) *
      switch (_whole) {
        final whole? => _high / whole,
        null => _calm ? 1 : .2 + .8 * sign.fade.x,
      };

  // At the start of a way, [sign] is still where it was, and as large.
  void _keep(_Sign sign, double at, double size) {
    sign
      ..off = 0
      ..was = 1;
    sign
      ..off = at - place(sign)
      ..was = size / scale(sign);
  }

  /// A finger has the page [out] of the way by so much, 0 to 1. Whether that changes anything.
  bool lean(double out) {
    final next = _next;
    if (next == null) return false;
    final was = (_left.x, _right.x);
    _left.put(_to.left + _give * out * (next.left - _to.left));
    _right.put(_to.right + _give * out * (next.right - _to.right));
    return was != (_left.x, _right.x);
  }

  /// It becomes [piece], [at] its [place] on the next page, or [here] on the page itself.
  void become(
    _BarPieceState piece,
    Rect at,
    _Place place, {
    bool here = false,
  }) {
    _onPage = here;
    final now = still,
        next = _signsOf(piece, piece._marks(piece.widget), at, shown: false),
        old = [
          for (final sign in signs)
            (sign: sign, at: this.place(sign), size: scale(sign)),
        ];
    final field = piece._isField(at),
        turns = field != _isField,
        // A button by itself stays where it is, at the end of the glass that goes the less far.
        side = (at.left - now.left).abs() <= (at.right - now.right).abs()
            ? 0.0
            : 1.0;
    if (next.length == 1 && !field) next.single.keeps = side;
    if (old.length == 1 && !_isField) old.single.sign.keeps = side;
    double middle(Iterable<(double, _Sign)> all, bool field) {
      var low = double.infinity, high = -double.infinity;
      for (final (x, sign) in all) {
        if (sign.end) continue;
        final half = field ? sign.filled.width / 2 : 0;
        low = math.min(low, x - half);
        high = math.max(high, x + half);
      }
      return low > high ? 0 : (low + high) / 2;
    }

    final from =
            middle([for (final o in old) (o.at, o.sign)], _isField) -
            now.width / 2,
        to = middle([for (final s in next) (s.at, s)], field) - at.width / 2;

    _next = null;
    _whole = null;
    _isField = field;
    search = piece.widget.search;
    open = piece.widget.open;
    slot = place;
    signs.addAll(next);
    _go(piece, at, piece.widget.look);
    final slides = turns && !field && place.$1 != BarEnd.foot;
    for (final sign in next) {
      if (slides) sign.start = _rtl ? sign.wide - sign.at : sign.at;
      bool stays(_Sign was) => here
          ? was.id.seems(sign.id) ||
                was.of == sign.of && was.id.turnsInto(sign.id)
          : was.id == sign.id;
      final was = turns
          ? null
          : old.where((o) => stays(o.sign) && o.sign.fade.x > 0).firstOrNull;
      if (was == null) {
        _come(sign.fade, true, slides: slides);
        if (turns && !sign.end) {
          sign.field = (
            from: from,
            to: to,
            far: sign.at - to - at.width / 2,
            own: field,
          );
        }
        continue;
      }
      sign
        ..fade.take(was.sign.fade)
        ..press.put(was.sign.press.x * was.sign.there);
      // One that was on its way out comes back from there.
      if (sign.fade.x < 1) _come(sign.fade, true);
      _keep(sign, was.at, was.size);
      old.remove(was);
      signs.remove(was.sign);
      was.sign.dispose();
    }
    for (final (:sign, at: was, :size) in old) {
      sign
        ..leaves = true
        ..start = slides && !sign.end ? (_rtl ? now.width - was : was) : null
        ..field = turns && !sign.end
            ? (from: from, to: to, far: was - from - now.width / 2, own: !field)
            : null;
      _keep(sign, was, size);
      _come(sign.fade, false, slides: slides);
    }
    for (final sign in signs) {
      if (sign.press.x < 1) sign.press.go(1, spring(500, 0), null);
    }
    if (alone || there < 1) _show(true);
  }

  // Measured on Apple's: a group that only one of the pages has goes as the others set off, critically damped at 50 a second, and comes
  // .045 s after them.
  void _show(bool shown) => _calm
      ? _come(_there, shown)
      : _there.go(
          shown: shown,
          wait: math.max(_waits, 0) + (shown ? .045 : 0),
          time: shown ? .17 : .16,
          curve: shown ? Curves.decelerate : const CriticalSpring(50 * .16),
        );

  void _come(Fade fade, bool shown, {bool slides = false}) => fade.go(
    shown: shown,
    wait: math.max(_waits, 0) + (slides && shown ? _slidesIn.wait : 0),
    time: !slides
        ? _time
        : shown
        ? _slidesIn.time
        : _slidesOut,
    curve: Curves.decelerate,
  );

  void _go(_BarPieceState? piece, Rect at, GlassLook look) {
    _waits = _onPage ? 0 : _wait;
    _group = piece;
    _from = still;
    _to = at;
    final spring = _calm
        ? _calmSpring
        : _onPage
        ? _here
        : _spring;
    _left.go(at.left, spring, null);
    _right.go(at.right, spring, null);
    _q
      ..put(0)
      ..go(1, spring, null);
    if (look == _look) return;
    // Half way back it goes back from there.
    _tone
      ..put(look == _was ? 1 - own : 0)
      ..go(1, spring, null);
    _was = _look;
    _look = look;
  }

  /// How much of its look it has by now: a colour comes and goes in step with its width, as Apple's.
  double get own => _was == null ? 1 : _tone.x.clamp(0, 1);

  // Measured on Apple's: beside a field that becomes the next page's buttons it sets off so much later, and keeps apart from it for so long.
  static const _late = .06;

  /// It goes into the glass beside it, at [x], which will have that [look]: the next page has nothing in its place.
  void merge(double x, GlassLook look, {bool late = false, bool here = false}) {
    _onPage = here;
    final now = still,
        was = [
          for (final sign in signs)
            (sign: sign, at: place(sign), size: scale(sign)),
        ];
    _next = null;
    if (!_calm) _whole ??= now.height;
    _go(null, _calm ? _over(x, _to) : _speck(x, _to), look);
    if (_calm) _show(false);
    if (late) _waits += _late;
    for (final (:sign, :at, :size) in was) {
      sign
        ..field = null
        ..leaves = true;
      _keep(sign, at, size);
      _come(sign.fade, false);
      if (sign.press.x < 1) sign.press.go(1, spring(500, 0), null);
    }
  }

  // As the page grows out of something it doesn't wait so long for it: it covers the bar later, but all of it at once.
  static const _early = .046;

  /// The next page has nothing in its place, nor glass beside it.
  void leave({bool early = false, bool here = false}) {
    _onPage = here;
    _next = null;
    _waits = here ? 0 : _wait - (early ? _early : 0);
    _group = null;
    alone = true;
    _show(false);
    for (final sign in signs) {
      if (sign.press.x < 1) sign.press.go(1, spring(500, 0), null);
    }
  }

  /// It is where its page has it from now on, for as long as a way takes.
  void ride() {
    rides = true;
    _q
      ..put(0)
      ..go(1, _spring, null);
  }

  bool step(double dt) {
    var busy = false, on = dt;
    if (_waits > 0) {
      on = math.max(dt - _waits, 0);
      _waits -= dt;
      busy = true;
    }
    if (_waits <= 0) _motion?.fade();
    if (_onPage && _group != null && _group!.mounted) {
      // The page may move its bar meanwhile.
      final at = _group!._page?._at(_group!), by = at?.topLeft ?? _to.topLeft;
      if (by != _to.topLeft && at!.size == _to.size) {
        final d = by - _to.topLeft;
        _from = _from.shift(d);
        _to = at;
        _left.shift(d.dx);
        _right.shift(d.dx);
        busy = true;
      }
    }
    if (rides) {
      final at = _group?._page?._at(_group!);
      if (at != null && at != _to) {
        _from = _to = at;
        _left.put(at.left);
        _right.put(at.right);
        busy = true;
      }
    }
    for (final run in [_left, _right, _q]) {
      busy = run.step(on) || busy;
    }
    if (_was != null) {
      _tone.step(on) ? busy = true : _was = null;
    }
    // On one page a group that stays as it is does so.
    final rests = alone || rides || _onPage && (words || _from == _to);
    _swell.step(on, rests ? 0 : _q.v.abs());
    busy = _there.step(dt) || !_swell.still || busy;
    for (final sign in signs) {
      busy = sign.fade.step(dt) || busy;
      busy = sign.press.step(dt) || busy;
    }
    signs.removeWhere((sign) {
      final gone = sign.fade.x == 0 && sign.leaves;
      if (gone) sign.dispose();
      return gone;
    });
    return busy;
  }

  void press(double x) {
    final group = _group;
    if (group == null || !group.mounted) return;
    final by = sideways;
    int? found;
    var near = double.infinity;
    for (final sign in signs) {
      final i = group.widget.signs.entries
          .where((e) => e.value == sign.id)
          .firstOrNull
          ?.key;
      if (i == null) continue;
      final far = (place(sign) * by - x).abs();
      if (far < near) (near, found) = (far, i);
    }
    if (found != null) group.widget.press(found);
  }

  void dispose() {
    _motion?.dispose();
    for (final sign in signs) {
      sign.dispose();
    }
  }
}

// The groups on their way, over the pages. What a screen reader reads and the keyboard reaches is the next page's own group.
class _Flying extends StatefulWidget {
  const _Flying({required this.flight});

  final BarFlight flight;

  @override
  State<_Flying> createState() => _FlyingState();
}

class _FlyingState extends State<_Flying> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;

  @override
  void initState() {
    super.initState();
    // The first frame of the pages' way has passed since it was asked for, or more.
    widget.flight._go();
    _ticker = createTicker((_) => widget.flight._tick())..start();
  }

  // With the flight still on its way, the navigator goes.
  @override
  void dispose() {
    _ticker.dispose();
    widget.flight._drop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ListenableBuilder(
      listenable: widget.flight,
      builder: (context, _) => Stack(
        children: [
          if (widget.flight._tabs case (:final of, :final there, :final takes)?)
            Positioned.fill(
              child: _LentOver(
                key: ObjectKey(of),
                tabs: of,
                there: there.x,
                takes: takes,
              ),
            ),
          for (final title in widget.flight._titles)
            Positioned(
              left: title.at.dx,
              top: title.at.dy,
              child: IgnorePointer(
                // Its colour, as a new opacity alone wouldn't paint it again.
                child: RawImage(
                  image: title.image,
                  scale: title.dpr,
                  color: Color.fromRGBO(
                    255,
                    255,
                    255,
                    title.there.x.clamp(0, 1),
                  ),
                  colorBlendMode: BlendMode.modulate,
                ),
              ),
            ),
          Positioned.fill(child: _Groups(flight: widget.flight)),
        ],
      ),
    ),
  );
}

// The groups of the [flight] at the [ends] of the bars, or at all of them.
class _Groups extends StatelessWidget {
  const _Groups({required this.flight, this.ends});

  final BarFlight flight;
  final Set<BarEnd>? ends;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      for (final MapEntry(key: foot, value: joined) in flight._joined.entries)
        ..._bar([
          for (final piece in flight._flown)
            if ((piece.slot.$1 == BarEnd.foot) == foot &&
                (ends?.contains(piece.slot.$1) ?? true) &&
                piece.there > 0)
              piece,
        ], joined: joined),
    ],
  );

  // The groups of one bar. Those that are all there flow together where they come close.
  List<Widget> _bar(List<_Piece> pieces, {required bool joined}) {
    bool flows(_Piece piece) =>
        joined &&
        piece.there == 1 &&
        BarFlight._alike(piece._look, pieces.first._look);
    return [
      if (joined)
        Positioned.fill(
          child: GlassGroup.internal(
            // As in a bar with a search.
            spacing: 12,
            lean: false,
            child: Stack(
              children: [
                for (final piece in pieces)
                  if (flows(piece)) _pane(piece),
              ],
            ),
          ),
        ),
      for (final piece in pieces)
        if (!flows(piece)) _pane(piece),
    ];
  }

  Widget _pane(_Piece piece) => Positioned.fromRect(
    key: ObjectKey(piece),
    rect: piece.rect,
    child: Listener(
      onPointerDown: (_) => flight._fingers++,
      onPointerUp: (_) => flight._fingers--,
      onPointerCancel: (_) => flight._fingers--,
      child: GestureDetector(
        onTapUp: (tap) => piece.press(tap.localPosition.dx),
        child: _Lends(
          to: piece.menu,
          child: GlassPane(
            look: piece._look,
            from: switch (piece._was) {
              final was? => (look: was, share: piece.own),
              null => null,
            },
            shape: const GlassShape.capsule(),
            dpr: piece._dpr,
            motion: piece._motion,
            touch: piece._waits > 0 ? afterglow : null,
            share: piece.there < 1
                ? (glass: piece.there, words: piece.there)
                : null,
            child: CustomPaint(painter: _Signs(piece)),
          ),
        ),
      ),
    ),
  );
}

// [child], with one piece of glass in it, which [to] hears of before it is painted for the first time.
class _Lends extends SingleChildRenderObjectWidget {
  const _Lends({required this.to, super.child});

  final ValueSetter<GlassSourceBox>? to;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderLends(to);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderLends).to = to;
}

class _RenderLends extends RenderProxyBox {
  _RenderLends(this.to);

  ValueSetter<GlassSourceBox>? to;

  @override
  void performLayout() {
    super.performLayout();
    if (to case final to?) {
      if (loneGlassIn(child) case final glass?) to(glass);
    }
  }
}

class _Signs extends CustomPainter {
  _Signs(this.piece);

  final _Piece piece;

  // Our own: how blurred a sign is that is hardly there, in points.
  static const _blur = 5.0;

  @override
  void paint(Canvas canvas, Size size) {
    final by = piece.sideways;
    for (final sign in piece.signs) {
      final there = sign.fade.x * sign.there,
          lone = piece.alone ? piece.there : 1.0,
          k = by * piece.scale(sign);
      // On the screen the blur is as wide however large the sign is drawn.
      final picture = k > 0
          ? sign.blurred(
              piece._calm ? 0 : _blur * (1 - there * lone) / k,
              piece._dpr,
            )
          : null;
      if (picture == null) continue;
      final (image, room) = picture;
      final alpha = there * sign.press.x.clamp(0.0, 1.0);
      final paint = Paint()
        ..color = Color.from(alpha: alpha, red: 0, green: 0, blue: 0)
        ..blendMode = sign.blend
        ..filterQuality = FilterQuality.medium;
      canvas.drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        Offset(
                  piece.place(sign) * by,
                  size.height / 2 + (sign.pivot.dy - sign.box.height / 2) * k,
                ) -
                (sign.pivot + sign.corner) * k -
                Offset(room * k, room * k) / piece._dpr &
            Size(image.width * k, image.height * k) / piece._dpr,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Signs old) => true;
}
