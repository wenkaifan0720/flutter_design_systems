part of '../stint_liquid_glass_design.dart';

/// How far a page's parts stand from its sides, in line with its title and its lists; in a wide window in the middle of it.
EdgeInsets _sides(BuildContext context) => _Width.of(context) ?? GlassListSection.marginOf(context);

/// What a page leaves free at its sides.
class _Width extends InheritedWidget {
  const _Width({required this.sides, required super.child});

  final EdgeInsets sides;

  static EdgeInsets? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_Width>()?.sides;

  @override
  bool updateShouldNotify(_Width old) => sides != old.sides;
}

/// Where the pages start in the window, after its sidebar: a page's bar is told where the window begins, so that it keeps off the button that
/// shows the sidebar.
class _Beside extends InheritedWidget {
  const _Beside({required this.start, required super.child});

  final double start;

  static double of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_Beside>()?.start ?? 0;

  @override
  bool updateShouldNotify(_Beside old) => start != old.start;
}

/// How far the ends of a Mac's bar stand from its sides by themselves, and how high and wide a sign on it is.
const _barSide = 10.0, _barSign = 36.0;

/// How high a Mac's bar is, and its title, the largest words on a page.
const _barHigh = 64.0, _title = TextStyle(fontSize: 22, height: 26 / 22, fontWeight: FontWeight.w700);

/// How far the tab bar stands from the foot: into the home indicator where there is one, as on an iPhone, else 12.
double _footGap(EdgeInsets safe) => safe.bottom > 0 ? math.max(safe.bottom - 6, 12) : 12;

/// What floats over a page, and how much of it that takes at its top and its foot.
class _Room extends InheritedNotifier<ValueNotifier<double>> {
  const _Room({required this.top, required this.foot, required this.under, required ValueNotifier<double> field, required super.child}) : super(notifier: field);

  final double top, foot;

  /// How far over the screen's foot the field of a talk stands.
  final double under;

  /// How high that field is, which tells it once it is laid out; 0 before.
  ValueNotifier<double> get field => notifier!;

  /// How far up from the screen's foot the field reaches: what is said ends there, in the same frame in which the keyboard moves the field.
  double get fieldHigh => field.value == 0 ? 0 : field.value + under;

  static _Room of(BuildContext context) => maybeOf(context)!;
  static _Room? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_Room>();

  @override
  bool updateShouldNotify(_Room oldWidget) => super.updateShouldNotify(oldWidget) || top != oldWidget.top || foot != oldWidget.foot || under != oldWidget.under;
}

/// Whether what is built here lies in a page's bar, on glass.
class _InBar extends InheritedWidget {
  const _InBar({required super.child});
  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_InBar>() != null;
  @override
  bool updateShouldNotify(_InBar old) => false;
}

/// Whether the page's bar holds what a narrow one leaves to the page: its switch, and on Tasks the search and the filters.
class _InBarToo extends InheritedWidget {
  const _InBarToo({required this.taken, required super.child});

  final bool taken;

  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_InBarToo>()?.taken ?? false;

  @override
  bool updateShouldNotify(_InBarToo old) => taken != old.taken;
}

/// Whether what is built here floats over the page: its buttons are glass there, and plain on a card.
class _Floats extends InheritedWidget {
  const _Floats({required super.child});
  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_Floats>() != null;
  @override
  bool updateShouldNotify(_Floats old) => false;
}

/// One of Stint's pages: what is on it scrolls under a bar at its top and, on a phone, under the places at its foot. A page that lies over
/// another ([back]) has none of those, so that they go with the page they are on.
class _Page extends StatefulWidget {
  const _Page({
    super.key,
    required this.title,
    this.facts,
    this.brief,
    this.lead,
    this.mark,
    this.back,
    this.acts = const [],
    this.spot,
    this.views,
    this.switches,
    this.tasks = false,
    this.timed = false,
    this.scroll = true,
    this.fills = false,
    this.footer,
    this.talk = false,
    this.most = 1200,
    required this.body,
  });

  final String title;

  /// Words and a picture that go with the title.
  final String? facts;

  /// What stands in place of the [facts] where a narrow bar has no room for all of them.
  final String? brief;

  /// One quiet line right under the title, on its edge.
  final String? lead;
  final Widget? mark;
  final VoidCallback? back;

  /// What can be done, at the bar's end.
  final List<Widget> acts;

  /// Where the keys that a place shares with the others stand.
  final GlobalKey? spot;

  /// The page's views, which stay over it.
  final StudioViews? views;

  /// The page's views where a bar with no room for them leaves them to the page, at its top.
  final StudioViews? switches;

  /// Whether it is the page of all tasks, whose bar finds and narrows them down as well.
  final bool tasks;

  /// Whether the timer belongs to it, which at a phone's and an iPad's foot floats over it.
  final bool timed;

  /// How wide a page is at the least whose bar has its switch in the middle, as Calendar's has Day to Year.
  static const switchFrom = 720.0;

  /// The same over the tasks, whose list gets narrow as one of them opens beside it and has to stay in its place.
  static const tasksFrom = 440.0;

  /// Whether the page scrolls its [body]. One that scrolls by itself may take the whole screen ([fills]), and leaves free what [_Room] says.
  final bool scroll, fills;

  /// What floats at the page's foot.
  final Widget? footer;

  /// Whether the page is a talk's: as Messages' white, not a list's grey.
  final bool talk;

  /// How wide what is on it gets, in the middle of a wide window.
  final double most;
  final Widget body;

  /// Whether it lies over the photograph of a link: a place's own page does, an opened talk keeps its ground.
  bool overPhotograph(BuildContext context) => _OverPhotograph.of(context) && !talk && back == null;

  /// How high the control between a page's views is that floats over it.
  static const viewsHigh = 36.0;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  final _scroll = PageScroll();
  final _field = ValueNotifier<double>(0);
  double _footerHigh = 0;

  _Pair get _ground => widget.talk && !widget.scroll ? _Ink.talk : _Ink.ground;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scroll.standIn(context);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: _build);

  Widget _build(BuildContext context, BoxConstraints box) {
    final page = widget, media = MediaQuery.of(context), safe = media.padding, keys = media.viewInsets.bottom;
    final host = context.workspace, frame = host.frameOf(context);
    // A task that is open is over its place, or beside it.
    final task = context.findAncestorWidgetOfExactType<TaskPage>() != null, first = page.back == null && !task;
    // The places at the foot, or the timer alone, go with the page of a place; a page over it has neither.
    final foots = frame != _Frame.side && first;
    final margin = GlassListSection.marginOf(context).left, room = box.maxWidth - safe.horizontal;
    // Without an inspector it is a form.
    final most = task && !_Sided.of(context) ? 760.0 : page.most;
    final side = math.max(margin, (room - most) / 2);
    final sides = EdgeInsets.only(left: safe.left + side, right: safe.right + side);
    // With a Mac's sizes the bar holds the page's switch in its middle, and its ends stand over the ends of the page.
    final desk = GlassDevice.of(context) == GlassDevice.desktop && frame == _Frame.side, taken = desk && room >= (page.tasks ? _Page.tasksFrom : _Page.switchFrom) && !largeText(context);
    final bar = GlassNavigationBar.topOf(context) + frame.barHigh;
    // Under the places along the top a page says its name on itself.
    final named = frame == _Frame.strip && first;
    final top =
        bar +
        (page.views != null && !taken
            ? _Page.viewsHigh + 20
            : page.lead != null && frame == _Frame.foot
            ? 0
            : named
            ? 4
            // The tasks' own room over them is for what the bar holds now.
            : page.tasks && taken && host.c.filters.chosen == 0
            ? -6
            : 10);
    final foot = keys > 0
        ? keys
        : foots
        ? frame == _Frame.foot
              ? _Foot.roomOf(context, timed: page.timed)
              : page.timed
              ? _Pill.room
              : safe.bottom
        : safe.bottom;
    // How much of the page the field for a comment covers.
    final covered = page.footer == null ? 0.0 : _footerHigh;
    // What scrolls here keeps its indicator between the bars.
    Widget under(Widget child, {required double foot}) => MediaQuery(
      data: media.copyWith(padding: safe.copyWith(top: bar, bottom: foot)),
      child: child,
    );
    final text = context.kit.text(context);
    final lead = page.lead == null || frame == _Frame.side ? null : Text(page.lead!, style: text.quiet);
    final head = [
      if (named) Semantics(header: true, child: Text(page.title, style: const TextStyle(fontSize: 34, height: 41 / 34, fontWeight: FontWeight.w700))),
      ?lead,
      if (named || lead != null) SizedBox(height: lead == null ? 10 : 14),
      if (page.switches case final views? when !taken) context.kit.views(context, views, wide: context.isPhone),
    ];
    final Widget body;
    if (page.scroll) {
      body = Padding(
        padding: EdgeInsets.only(bottom: keys),
        child: under(
          foot: foot,
          GlassList(
            key: context.scrollKey,
            background: false,
            controller: _scroll,
            padding: EdgeInsets.fromLTRB(sides.left, top, sides.right, (keys > 0 ? 0 : foot) + covered + 24),
            children: [
              InsidePage(
                child: head.isEmpty ? page.body : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [...head, page.body]),
              ),
            ],
          ),
        ),
      );
    } else if (page.fills) {
      // Messages' field stands 16 over the keyboard and 28 over the foot of the screen.
      final under = math.max(keys + 16, safe.bottom > 0 ? 28.0 : 16.0);
      body = _Room(top: top, foot: foot, under: under, field: _field, child: page.body);
    } else {
      body = Padding(
        padding: EdgeInsets.fromLTRB(sides.left, top, sides.right, 0),
        child: under(
          foot: foot + covered,
          head.isEmpty
              ? page.body
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ...head,
                    Expanded(child: page.body),
                  ],
                ),
        ),
      );
    }
    final rtl = Directionality.of(context) == TextDirection.rtl, photograph = page.overPhotograph(context);
    // Where this page starts in the window: a task beside its list keeps to the window's end.
    final from = context.findAncestorWidgetOfExactType<StintPane>()?.kind == StintPaneKind.detail ? media.size.width - box.maxWidth : _Beside.of(context);
    final ends = desk ? side - _barSide : 0.0;
    // The sign of an inspector stands at the window's end: where the page goes as far, the bar ends before it.
    final inspected = rtl ? safe.left : safe.right, sign = _Sided.of(context) ? math.max(0.0, _Sided.sign - inspected - side) : 0.0;
    return _Width(
      sides: sides,
      child: _InBarToo(taken: taken, child: AnimatedContainer(
        duration: rawReduceMotionOf(context) ? Duration.zero : const Duration(milliseconds: 200),
        color: _ground.at(context),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            if (photograph) Positioned.fill(child: _Photograph(under: frame != _Frame.foot)),
            Positioned.fill(child: body),
            // Under a talk's bar and its views, and under its field, what scrolls melts into the page. With a Mac's sizes it does so on every
            // page: the title stands there without glass, and a Mac's own edge would let the words under it through.
            if (!photograph && (page.fills || page.views != null && !taken || desk && page.scroll)) Positioned(top: 0, left: 0, right: 0, height: top, child: _Veil(_ground.at(context), shut: desk ? (bar - 12) / top : 0)),
            if (page.footer case final footer?)
              Positioned(
                left: sides.left,
                right: sides.right,
                bottom: keys > 0 ? keys + 12 : math.max(safe.bottom, 16),
                child: _Measured(
                  onSize: (size) {
                    if (mounted && size.height + 16 != _footerHigh) setState(() => _footerHigh = size.height + 16);
                  },
                  child: _Floats(child: footer),
                ),
              ),
            Positioned(
              // The same one whatever lies under it: over a list there is a ground which a board has not, and the search keeps the keyboard.
              key: const ValueKey('bar'),
              top: 0,
              // As far past the page as the window begins before it, so that its middle is the page's.
              left: rtl && !desk ? 0 : -from,
              right: rtl || desk ? -from : 0,
              child: MediaQuery(
                data: media.copyWith(
                  // A bar goes on over an inspector by itself; this one ends with the page.
                  padding: desk
                      ? safe.copyWith(left: safe.left + from + ends + (rtl ? inspected + sign : 0), right: safe.right + from + ends + (rtl ? 0 : inspected + sign))
                      : rtl
                      ? safe.copyWith(right: safe.right + from)
                      : safe.copyWith(left: safe.left + from),
                ),
                child: Builder(builder: (context) => _bar(context, frame, text, first: first, aside: task && from > _Beside.of(this.context) + 1, room: box.maxWidth)),
              ),
            ),
            if (page.views case final views? when !taken)
              Positioned(
                top: bar + (frame == _Frame.foot ? 6 : 0),
                left: sides.left,
                right: sides.right,
                child: _Views(views, wide: context.isPhone, floats: true),
              ),
            if (foots && frame == _Frame.foot) Positioned(left: 0, right: 0, bottom: 0, child: _Foot(key: host._foot, scroll: page.scroll ? _scroll : null, timed: page.timed)),
          ],
        ),
      )),
    );
  }

  /// The facts under the title, or the page's brief where the bar, [room] wide, has none for them between its keys: 16 at each side, a key of 44, and
  /// 12 from there.
  String? _said(double room) {
    final _Page(:facts, :brief) = widget;
    if (facts == null || brief == null) return facts;
    return textWidth(context, facts, const TextStyle(fontSize: 12)) <= room - 2 * (16 + 44 + 12) ? facts : brief;
  }

  /// How wide the search over the tasks is in a bar [room] wide: as much as the switch in its middle leaves, between 130 and 220. In a narrow bar
  /// the switch moves aside for it.
  double _findWide(BuildContext context, double room) {
    final w = context.words;
    final words = [for (final one in Arrangement.values) textWidth(context, w.arrangementName(one), const TextStyle(fontSize: 13, fontWeight: FontWeight.w500))];
    final middle = (words.reduce(math.max) + 24) * words.length + 8;
    final inner = room - 2 * GlassListSection.marginOf(context).left, signs = 2 * (_barSign + 8);
    final beside = (inner - middle) / 2 - signs - 24;
    return beside >= 130 ? math.min(beside, 220) : (inner - textWidth(context, widget.title, _title) - middle - signs - 32).clamp(90.0, 130.0);
  }

  Widget _bar(BuildContext context, _Frame frame, StudioText text, {required bool first, required bool aside, required double room}) {
    final page = widget, host = context.workspace, w = context.words, taken = _InBarToo.of(context), tasks = page.tasks && taken;
    // The keys share one glass, search the last of them in every place; what isn't a sign stands beside it.
    bool finds(Widget act) => act is _SignKey && act.sign == CupertinoIcons.search;
    // The bar of the tasks finds them itself.
    final search = tasks ? null : page.acts.where(finds).firstOrNull ?? (first ? host.searchAct : null), desk = GlassDevice.of(context) == GlassDevice.desktop;
    // A task that comes in over its place is left by the way back at the bar's start, as on a phone; beside its list, and on a Mac, by its cross.
    final cross = desk || aside ? null : page.acts.whereType<_SignKey>().where((act) => act.sign == StudioSign.close).firstOrNull;
    final keys = [...page.acts.where((act) => !finds(act) && act != cross), ?search];
    final acts = <Widget>[
      if (tasks) ...[
        SizedBox(
          width: _findWide(context, math.min(room, page.most)),
          child: context.kit.search(
            context,
            label: w.search,
            hint: w.findATask,
            clear: w.clear,
            controller: host.search,
            onChanged: (words) => host.c.filter((filters) => filters.search = words),
          ),
        ),
        FiltersKey(host, wide: false, board: host.c.arrangement == Arrangement.board),
      ],
      if (keys.whereType<_OnBar>() case final keys when keys.isNotEmpty) GlassButtonGroup(key: page.spot, items: [for (final key in keys) key.item(context)]),
      ...page.acts.where((act) => act is! _OnBar),
    ];
    final large = frame == _Frame.foot && first && page.mark == null;
    final middle = !taken
        ? null
        : tasks
        ? const _BoardOrList()
        : switch (page.views ?? page.switches) {
            final views? => _Views(views, wide: false, inBar: true),
            null => null,
          };
    // With a Mac's sizes the page has its own ground under the bar, which is the same over a list and a talk then: its switch stays.
    final edge = page.overPhotograph(context) || GlassDevice.of(context) != GlassDevice.desktop;
    return _InBar(
      child: GlassNavigationBar(
        title: frame == _Frame.side || frame == _Frame.strip && first ? middle : Text(page.title),
        subtitle: frame == _Frame.side ? null : stintText(_said(room)),
        large: large,
        titleInRow: large,
        controller: page.scroll && edge ? _scroll : null,
        scrollEdge: page.scroll && page.views == null && edge,
        leading: [
          if (page.back ?? cross?.onPressed case final back?)
            GlassButtonGroup(
              items: [GlassBarItem.back(onPressed: back, semanticLabel: w.back)],
            ),
          // Beside its list a task says its name itself.
          if (aside && frame == _Frame.side)
            Semantics(header: true, label: page.title, child: const SizedBox(width: 1, height: 1))
          // Beside the sidebar a page is named at the start of its bar.
          else if (frame == _Frame.side)
            Padding(
              padding: EdgeInsetsDirectional.only(start: desk ? 0 : 10),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: math.max(120, math.min(260, math.min(room, page.most) / 2 - 130))),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        page.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: desk ? _title : TextStyle(fontSize: page.facts == null && page.lead == null ? 22 : 17, height: 1.29, fontWeight: FontWeight.w600),
                      ),
                    ),
                    // Letters of Arabic go further under their line than others.
                    if (context.words.arabic) const SizedBox(height: 3),
                    if (page.facts ?? page.lead case final said?)
                      Text(
                        said,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: desk ? 11 : 12, height: desk ? 1.2 : 1.25, color: text.faint),
                      ),
                  ],
                ),
              ),
            ),
        ],
        trailing: !taken
            ? acts
            // What the bar is told of the window's sides holds for the bar. The name of a key that comes up under it has the whole page.
            : [for (final act in acts) MediaQuery(data: MediaQuery.of(context).copyWith(padding: MediaQuery.paddingOf(this.context)), child: act)],
      ),
    );
  }
}

/// The page's own colour over what scrolls under a bar, thinning out towards the page.
class _Veil extends StatelessWidget {
  const _Veil(this.color, {this.foot = false, this.shut = 0});

  final Color color;

  /// How much of it, from the top, lets nothing through: a Mac's title stands on the page there, with no glass under it.
  final double shut;

  /// Whether it is at the page's foot.
  final bool foot;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: GlassLinearGradient(
          begin: foot ? Alignment.bottomCenter : Alignment.topCenter,
          end: foot ? Alignment.topCenter : Alignment.bottomCenter,
          colors: shut > 0 ? [color, color, color.withValues(alpha: 0)] : [color.withValues(alpha: foot ? .9 : .96), color.withValues(alpha: foot ? .7 : .86), color.withValues(alpha: 0)],
          stops: [0, shut > 0 ? shut : .6, 1],
        ),
      ),
    ),
  );
}

/// A phone's five places on glass, and the timer that runs over them, as a song plays over Music's.
class _Foot extends StatefulWidget {
  const _Foot({super.key, this.scroll, required this.timed});

  /// What scrolls under it: the bar gets small as one reads on, as Music's does.
  final ScrollController? scroll;

  /// Whether the timer stands over it.
  final bool timed;

  /// The room it takes at the page's foot: the bar, the timer over it, and the gaps.
  static double roomOf(BuildContext context, {required bool timed}) => _footGap(MediaQuery.paddingOf(context)) + 62 + (timed ? 8 + 48 : 0);

  static const _signs = {
    Place.today: CupertinoIcons.sun_max_fill,
    Place.tasks: CupertinoIcons.checkmark_circle_fill,
    Place.projects: CupertinoIcons.folder_fill,
    Place.chats: CupertinoIcons.chat_bubble_2_fill,
    Place.time: CupertinoIcons.clock_fill,
  };

  @override
  State<_Foot> createState() => _FootState();
}

class _FootState extends State<_Foot> {
  // One bar for all pages: the one it stands on, and whose place that is. A page that is left goes under the next one as it was.
  _PageState? _page;
  Place _at = Place.today;

  @override
  Widget build(BuildContext context) {
    final host = context.workspace, w = context.words, scroll = widget.scroll;
    context.crew;
    final page = context.findAncestorStateOfType<_PageState>();
    if (page != _page) {
      _page = page;
      _at = host.shown.inBar;
    }
    final at = _at;
    const places = Place.tabs;
    return Padding(
      padding: EdgeInsets.fromLTRB(21, 0, 21, _footGap(MediaQuery.paddingOf(context))),
      child: GlassTabBar(
        semanticLabel: w.workspace,
        index: math.max(0, places.indexOf(at)),
        onChanged: (i) => host.go(places[i]),
        onChosenAgain: () => host.go(at),
        controller: scroll,
        shrinksOnScroll: scroll != null,
        accessory: widget.timed ? _Playing(key: host.timerSpot) : null,
        tabs: [
          for (final place in places)
            GlassTab(
              label: w.nameOf(place),
              icon: GlassBadge(count: host.waitingIn(place), semanticLabel: host.waitingWords(place), place: GlassBadgePlace.icon, child: Icon(_Foot._signs[place])),
            ),
        ],
      ),
    );
  }
}

/// Tells its child's size after each layout that changes it.
class _Measured extends SingleChildRenderObjectWidget {
  const _Measured({required this.onSize, required super.child});
  final ValueChanged<Size> onSize;
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMeasured(onSize);
  @override
  void updateRenderObject(BuildContext context, _RenderMeasured renderObject) => renderObject.onSize = onSize;
}

class _RenderMeasured extends RenderProxyBox {
  _RenderMeasured(this._onSize);
  ValueChanged<Size> _onSize;
  Size? _told;

  // A new reader hears the size again, after the next layout.
  set onSize(ValueChanged<Size> value) {
    _onSize = value;
    _told = null;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    super.performLayout();
    final size = this.size;
    if (size == _told) return;
    _told = size;
    WidgetsBinding.instance.addPostFrameCallback((_) => _onSize(size));
  }
}

