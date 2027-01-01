import 'dart:async';
import 'dart:ui' show clampDouble;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawListSelection, RawListSelectionItem, rawReduceMotionOf;

import 'closes_with_escape.dart';
import 'models.dart' show Place;
import 'studio/studio.dart' show StudioHost, StudioScope;

/// The page in the app's body, and how the next one takes its place.
///
/// From one page to the next there is no third. What is opened from a page comes
/// in over that page, though it belongs to another place, and what lies between
/// the two, a board or a list, is never seen: see [OpensOver].
class PageTurn extends StatefulWidget {
  /// [child] is the page.
  const PageTurn({super.key, this.place, required this.child});

  /// The place the page belongs to, where that isn't the one the app is at: in a
  /// window behind the front one.
  final Place? place;

  /// The page.
  final Widget child;

  /// Brings the page under [app] to its top: its lists where it has several, and
  /// at once with reduced motion.
  static void toTop(BuildContext app) {
    final still = rawReduceMotionOf(app);
    void scroll(Element element) {
      final widget = element.widget;
      // What is opened beside a list stays, and so do the words in a field.
      if (widget is PlaceOfPage && widget.opened || widget is EditableText) {
        return;
      }
      if (element case StatefulElement(state: ScrollableState(:final position))
          when position.axis == Axis.vertical) {
        if (position.pixels <= 0) return;
        if (still) return position.jumpTo(0);
        unawaited(
          position.animateTo(
            0,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
          ),
        );
        return;
      }
      element.visitChildren(scroll);
    }

    void find(Element element) =>
        element.visitChildren(element.widget is PageTurn ? scroll : find);
    app.visitChildElements(find);
  }

  static _PageTurnState? _of(BuildContext context) =>
      context.findAncestorStateOfType<_PageTurnState>();

  // Whether what [context] builds is on its way out, under or before another
  // page.
  static bool _hasLeft(BuildContext context) {
    final page = context.findAncestorWidgetOfExactType<_Kept>()?.page;
    final turn = _of(context);
    if (turn == null || page == null) return false;
    return !Widget.canUpdate(turn._page, page) &&
        !(turn._goesBack && Widget.canUpdate(turn._under!, page));
  }

  @override
  State<PageTurn> createState() => _PageTurnState();
}

class _PageTurnState extends State<PageTurn> {
  late Widget _page = widget.child;

  // The page that [_page] took the place of, for the frame in which it does.
  Widget? _before;

  // What stands over the page it was opened from, and that page: last what is on
  // top, and before it what that was opened from, where it leads back, too. And
  // the same of the page before.
  var _stack = <(_OpensOverState, Widget)>[], _stackBefore = _none;
  static const _none = <(_OpensOverState, Widget)>[];

  _OpensOverState? get _over => _stack.lastOrNull?.$1;
  Widget? get _under => _stack.lastOrNull?.$2;

  // Whether it is on its way back to that page.
  bool _goesBack = false;

  // Each page keeps what it holds as it goes under another and comes back.
  final _keys = <Object, GlobalKey<_KeptState>>{};

  // Whether a page has stood here. The first one leaves the keyboard where it
  // is: Tab begins with the app's bars.
  bool _stood = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _stood = true);
  }

  Object _name(Widget page) => (page.runtimeType, page.key);

  Widget _kept(Widget page) =>
      _Kept(key: _keys[_name(page)] ??= GlobalKey(), page: page);

  @override
  void didUpdateWidget(PageTurn old) {
    super.didUpdateWidget(old);
    final page = widget.child, under = _under;
    if (Widget.canUpdate(_page, page)) {
      _page = page;
      _goesBack = false;
      return;
    }
    if (under != null && Widget.canUpdate(under, page)) {
      if (_goesBack || _over!.widget.leadsBack?.call() == true) {
        final over = _over!;
        _goesBack = true;
        _stack.last = (over, page);
        over._uncover(_kept(page));
        return;
      }
      // It shows something else than it did, and begins with that.
      _keys.remove(_name(page));
    }
    _before = _page;
    _stackBefore = _stack;
    _page = page;
    _stack = [];
    _goesBack = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _before = null;
      _stackBefore = _none;
    });
  }

  // The page that [over], opened in [place], comes in over; null where that isn't
  // the whole page, or none was left for it. In a window that got narrower the
  // page left is the same place, with its list beside it: under what is open
  // there it would lie inside itself.
  Widget? _pageUnder(_OpensOverState over, Widget place) {
    final before = _before;
    if (before == null || !Widget.canUpdate(_page, place)) return null;
    final now = widget.place ?? _placeIn(context);
    if (now != null && _keys[_name(before)]?.currentState?._place == now) {
      return null;
    }
    _stack = [..._stackBefore, (over, before)];
    return _kept(before);
  }

  // [over] has the list of its own place under it from now on.
  void _letGo(_OpensOverState over) =>
      _stack.removeWhere((one) => one.$1 == over);

  // What [over] had opened is gone. Whether the page under it is the page now.
  bool _isBack(_OpensOverState over) {
    if (_over != over || !_goesBack) {
      _letGo(over);
      return false;
    }
    setState(() {
      _page = _stack.removeLast().$2;
      _goesBack = false;
    });
    _keys[_name(_page)]?.currentState?._focus.currentState?._takeAfterFrame();
    return true;
  }

  @override
  Widget build(BuildContext context) => _kept(_page);
}

// The place the app is at, and the app; null outside the studio.
Place? _placeIn(BuildContext context) =>
    context.getInheritedWidgetOfExactType<StudioScope>()?.notifier!.c.place;
StudioHost? _studioOf(BuildContext context) =>
    context.getInheritedWidgetOfExactType<StudioScope>()?.host.currentState;

class _Kept extends StatefulWidget {
  const _Kept({super.key, required this.page});

  final Widget page;

  @override
  State<_Kept> createState() => _KeptState();
}

class _KeptState extends State<_Kept> {
  Place? _place;
  final _focus = GlobalKey<PageFocusState>();

  @override
  Widget build(BuildContext context) {
    final turn = PageTurn._of(context)!;
    final next = turn._goesBack ? turn._under! : turn._page;
    if (_place == null || Widget.canUpdate(next, widget.page)) {
      _place = turn.widget.place ?? _placeIn(context);
    }
    return PlaceOfPage(
      _place,
      storage: PageStorage.maybeOf(context),
      child: PageFocus(
        key: _focus,
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: _keep,
          child: widget.page,
        ),
      ),
    );
  }

  // A list tells the storage where it stands once it is at rest. One may go
  // elsewhere while it still moves.
  bool _keep(ScrollUpdateNotification moved) {
    final at = moved.metrics, list = moved.context;
    if (list == null || at is PageMetrics) return false;
    final down = clampDouble(at.pixels, at.minScrollExtent, at.maxScrollExtent);
    PageStorage.maybeOf(list)?.writeState(list, down);
    if (_place case final place?
        when at.axis == Axis.vertical && moved.depth <= 1) {
      _studioOf(context)?.leftAt[place] = down;
    }
    return false;
  }
}

/// A page as the keyboard has it: what takes the place of another page takes the
/// focus, too.
///
/// The control that led there may be gone with its page. Flutter gives the focus
/// to what had it before that one then, as often as not a button beside the page:
/// Space would press it, unseen. With the focus on the page, and on nothing in it,
/// Tab goes to its first control. A page that comes back gives it to the control
/// that had it there.
///
/// A list beside the page that chooses as the arrows go through it, such as a
/// Mac's sidebar, keeps the focus while the pages follow its rows.
class PageFocus extends StatefulWidget {
  /// Round the page [child].
  const PageFocus({super.key, required this.child});

  /// The page.
  final Widget child;

  @override
  State<PageFocus> createState() => PageFocusState();
}

/// The state of a [PageFocus].
class PageFocusState extends State<PageFocus> {
  // Tab and the arrows go on beside it, as if it were none.
  final _scope = FocusScopeNode(
    debugLabel: 'PageFocus',
    traversalEdgeBehavior: TraversalEdgeBehavior.parentScope,
    directionalTraversalEdgeBehavior: TraversalEdgeBehavior.parentScope,
  );

  @override
  void initState() {
    super.initState();
    if (PageTurn._of(context)?._stood ?? false) _takeAfterFrame();
  }

  @override
  void dispose() {
    _scope.dispose();
    super.dispose();
  }

  void _takeAfterFrame() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted || _isFollowing) return;
    // Under a dialog the page has it once that closes.
    _isCovered
        ? _scope.enclosingScope?.setFirstFocus(_scope)
        : _scope.requestFocus();
  });

  // Whether the page is what a list beside it chose, by an arrow or a click, and
  // the next arrow goes on there. One opened otherwise, as from Search, has
  // another row than the one with the focus.
  static bool get _isFollowing {
    final focus = FocusManager.instance.primaryFocus, at = focus?.context;
    if (at?.findAncestorWidgetOfExactType<PageFocus>() != null) return false;
    Object? row;
    var follows = false;
    at?.visitAncestorElements((element) {
      switch (element.widget) {
        case RawListSelectionItem(:final value):
          row ??= value;
        case RawListSelection(:final selected, arrowsSelect: true):
          // On the way to a row that isn't built yet the list has it, no stop
          // for Tab.
          follows = row == null ? focus!.skipTraversal : selected.contains(row);
          return false;
      }
      return true;
    });
    return follows;
  }

  bool get _isCovered {
    ModalRoute<Object?>? route = ModalRoute.of(context);
    while (route != null && route.isCurrent) {
      final round = route.navigator?.context;
      route = round == null ? null : ModalRoute.of(round);
    }
    return route != null;
  }

  @override
  Widget build(BuildContext context) =>
      FocusScope(node: _scope, child: widget.child);
}

/// The place the page round it belongs to. On its way out a page is still of its
/// own, where the app is at the next one.
class PlaceOfPage extends InheritedWidget {
  /// [child] belongs to [place].
  const PlaceOfPage(
    this.place, {
    super.key,
    this.storage,
    this.opened = false,
    required super.child,
  });

  /// The place; null outside the studio.
  final Place? place;

  /// Where the places keep how far they are scrolled.
  final PageStorageBucket? storage;

  /// Whether the page is one that was opened in the place, such as a task, and
  /// not the place itself.
  final bool opened;

  static PlaceOfPage? _around(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PlaceOfPage>();

  /// The place of the page round [context], or null where there is none.
  static Place? of(BuildContext context) => _around(context)?.place;

  /// The place whose own page is round [context]; null in one opened there.
  static Place? ownOf(BuildContext context) => switch (_around(context)) {
    PlaceOfPage(:final place, opened: false) => place,
    _ => null,
  };

  /// The [storage] of the place whose own page is round [context].
  static PageStorageBucket? storageOf(BuildContext context) =>
      ownOf(context) == null ? null : _around(context)?.storage;

  @override
  bool updateShouldNotify(PlaceOfPage old) =>
      place != old.place || storage != old.storage || opened != old.opened;
}

/// A page that was opened in a place, over its list or beside it. It begins at its
/// top, and has no part in how far the place is scrolled.
class OpenedPage extends StatelessWidget {
  /// [child] is the page.
  const OpenedPage({super.key, required this.child});

  /// The page.
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      PlaceOfPage(PlaceOfPage.of(context), opened: true, child: child);
}

/// Builds with the ID of what is open in a place, again with every change of
/// [changes]. A page on its way out keeps what was open in it.
class WhatIsOpen extends StatefulWidget {
  /// [builder] is given what [opened] says.
  const WhatIsOpen({
    super.key,
    required this.changes,
    required this.opened,
    required this.builder,
  });

  /// What tells of a change.
  final Listenable changes;

  /// The ID of what is open, or null.
  final String? Function() opened;

  /// Builds the place.
  final Widget Function(BuildContext context, String? id) builder;

  @override
  State<WhatIsOpen> createState() => _WhatIsOpenState();
}

class _WhatIsOpenState extends State<WhatIsOpen> {
  String? _id;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.changes,
    builder: (context, _) {
      if (!PageTurn._hasLeft(context)) _id = widget.opened();
      return widget.builder(context, _id);
    },
  );
}

/// The list of a place, and over it what is opened, in a navigator of their own.
///
/// What was opened from a page of another place comes in over that page
/// ([PageTurn]), and has the list under it once it stands there; with [leadsBack]
/// it keeps that page and uncovers it as it leaves. What is open from the start
/// stands there at once.
class OpensOver extends StatefulWidget {
  /// [page] over [list] while something is [opened].
  const OpensOver({
    super.key,
    required this.place,
    this.navigator,
    required this.opened,
    this.elsewhere = false,
    this.leadsBack,
    required this.close,
    required this.route,
    required this.list,
    required this.page,
  });

  /// The place this is all of, as the app's body has it.
  final Widget place;

  /// The key of the navigator, where the look asks it for something.
  final GlobalKey<NavigatorState>? navigator;

  /// The ID of what is open over the list, or null.
  final String? opened;

  /// Whether what was open is still, but beside the list now: it goes from over it
  /// without a movement.
  final bool elsewhere;

  /// Whether the page that takes the place of this one is the one that was left
  /// for it. Null where what is opened leads back to the list.
  final bool Function()? leadsBack;

  /// Closes what is open.
  final VoidCallback close;

  /// The look's way from page to page.
  final Route<void> Function(WidgetBuilder builder) route;

  /// The list.
  final WidgetBuilder list;

  /// What is open, by its ID.
  final Widget Function(BuildContext context, String id) page;

  @override
  State<OpensOver> createState() => _OpensOverState();
}

class _OpensOverState extends State<OpensOver> {
  late final _navigator = widget.navigator ?? GlobalKey<NavigatorState>();

  // Both routes are built again with it.
  final _changes = _Changes();

  _PageTurnState? _turn;

  // The page what is opened comes in over, in the place of the list.
  Widget? _under;

  // While it leaves, a page still shows what it showed.
  late String? _id = widget.opened;
  Route<void>? _route;
  bool _due = false;

  @override
  void initState() {
    super.initState();
    if (widget.opened == null) return;
    _turn = PageTurn._of(context);
    _under = _turn?._pageUnder(this, widget.place);
    if (_under != null) _syncAfterFrame();
  }

  @override
  void didUpdateWidget(OpensOver old) {
    super.didUpdateWidget(old);
    _id = widget.opened ?? _id;
    if (widget.opened != null) _stands();
    _changes.tell();
    if ((widget.opened == null) != (_route == null)) _syncAfterFrame();
  }

  @override
  void dispose() {
    _turn?._letGo(this);
    _changes.dispose();
    super.dispose();
  }

  void _uncover(Widget page) {
    _under = page;
    _changes.tell();
  }

  void _syncAfterFrame() {
    if (_due) return;
    _due = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _due = false;
      if (mounted) _sync();
    });
  }

  void _sync() {
    final route = _route;
    if (widget.opened != null) {
      if (route != null) return;
      _navigator.currentState!.push(_open());
      if (_route case final TransitionRoute<void> route) {
        route.animation!.addStatusListener((_) => _stands());
      }
      return _stands();
    }
    if (route == null) return;
    _route = null;
    // Under another route, or with a step back of its own, it has no movement to
    // show.
    if (widget.elsewhere || !route.isCurrent || route.willHandlePopInternally) {
      route.navigator?.removeRoute(route);
    } else {
      route.navigator?.pop();
    }
    if (route is! TransitionRoute<void>) _left();
  }

  Route<void> _open() {
    final route = _route = widget.route(
      (_) => ListenableBuilder(
        listenable: _changes,
        builder: (context, _) => ClosesWithEscape(
          close: () => _navigator.currentState?.maybePop(),
          child: KeyedSubtree(
            key: ValueKey(_id),
            child: OpenedPage(child: widget.page(context, _id!)),
          ),
        ),
      ),
    );
    route.popped.whenComplete(() {
      if (!identical(_route, route)) return;
      _route = null;
      if (mounted && widget.opened != null) widget.close();
    });
    if (route is TransitionRoute<void>) route.completed.whenComplete(_left);
    return route;
  }

  // Once it stands there, the list is under it, for the way back.
  void _stands() {
    final route = _route;
    if (!mounted || _under == null || widget.leadsBack != null) return;
    if (route == null ||
        route is TransitionRoute<void> && !route.animation!.isCompleted) {
      return;
    }
    _under = null;
    _turn!._letGo(this);
    _changes.tell();
  }

  // What was opened is gone.
  void _left() {
    if (!mounted || _under == null || _route != null) return;
    if (_turn!._isBack(this)) return;
    _under = null;
    _changes.tell();
  }

  @override
  Widget build(BuildContext context) {
    final places = PageStorage.of(context);
    return NavigatorPopHandler<void>(
      onPopWithResult: (_) => _navigator.currentState?.maybePop(),
      // The routes keep nodes of their own, as the app's navigator's do. Under a
      // container that merges, a route's node comes only when a list opens over it,
      // and on the web the field's input moves into it and loses the focus the tap
      // just gave it.
      child: Semantics(
        explicitChildNodes: true,
        child: Navigator(
          key: _navigator,
          onGenerateInitialRoutes: (_, _) => [
            PageRouteBuilder<void>(
              transitionDuration: Duration.zero,
              reverseTransitionDuration: Duration.zero,
              // A route has a storage of its own, which goes with this navigator.
              // The list is kept with the other places.
              pageBuilder: (_, _, _) => PageStorage(
                bucket: places,
                child: ListenableBuilder(
                  listenable: _changes,
                  builder: (context, _) => switch (_under) {
                    final page?
                        when widget.opened != null || _turn!._goesBack =>
                      page,
                    _ => widget.list(context),
                  },
                ),
              ),
            ),
            if (_id != null && _under == null) _open(),
          ],
        ),
      ),
    );
  }
}

class _Changes extends ChangeNotifier {
  void tell() => notifyListeners();
}
