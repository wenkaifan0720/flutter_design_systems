part of '../stint_mac_os_9.dart';

/// What the desk gives the window of a page: where it stands, whether it is in
/// front, and what its boxes do.
class _Frame extends InheritedWidget {
  const _Frame({
    required this.active,
    required this.place,
    required this.collapsed,
    required this.least,
    required this.onPlaced,
    required this.onFront,
    required this.onZoom,
    required this.onCollapsed,
    this.onClose,
    required super.child,
  });

  final bool active, collapsed;
  final Rect place;
  final Size least;
  final ValueChanged<Rect> onPlaced;
  final VoidCallback onFront, onZoom;
  final ValueChanged<bool> onCollapsed;
  final VoidCallback? onClose;

  static _Frame? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Frame>();

  @override
  bool updateShouldNotify(_Frame old) =>
      active != old.active ||
      place != old.place ||
      collapsed != old.collapsed ||
      (onClose == null) != (old.onClose == null);
}

/// One of Stint's pages in its window: the title, a line that says what is in it,
/// its tools, its views as tabs. In the hand the window is the screen.
class _Page extends StatelessWidget {
  const _Page({
    required this.title,
    this.facts = const [],
    this.back,
    this.acts = const [],
    this.views,
    this.scroll = true,
    this.talk = false,
    this.footer,
    required this.body,
  });

  final String title;

  /// What the page is about, on the line under its title.
  final List<String> facts;
  final VoidCallback? back;
  final List<Widget> acts;

  /// The page's views, which stay while it scrolls.
  final StudioViews? views;
  final bool scroll;

  /// Whether it holds a talk, which scrolls by itself.
  final bool talk;
  final Widget? footer;
  final Widget body;

  static EdgeInsets marginsOf(BuildContext context) =>
      EdgeInsets.all(context.isPhone ? 12 : context.px(12));

  @override
  Widget build(BuildContext context) => RawRoutePresentationScope(
    presentation: back == null
        ? RawRoutePresentation.root
        : RawRoutePresentation.pushed,
    child: context.inHand ? _screen(context) : _window(context),
  );

  /// What the page holds, and the line under it. A row that is pulled sideways
  /// runs as far as the edges of the page it stands on.
  Widget _content(BuildContext context, EdgeInsets inset) => LayoutBuilder(
    builder: (context, box) => MediaQuery(
      data: context.isPhone
          ? MediaQuery.of(context).copyWith(
              size: Size(box.maxWidth, MediaQuery.sizeOf(context).height),
            )
          : MediaQuery.of(context),
      child: ClipRect(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: scroll
                  ? _Scrolls(
                      key: context.scrollKey,
                      padding: inset,
                      child: body,
                    )
                  : talk || context.inHand
                  ? Padding(padding: inset, child: body)
                  : _Scrolls(padding: inset, fills: true, child: body),
            ),
            if (footer case final footer?)
              Padding(
                padding: inset.copyWith(top: context.px(8)),
                child: SafeArea(
                  top: false,
                  left: false,
                  right: false,
                  child: footer,
                ),
              ),
          ],
        ),
      ),
    ),
  );

  Widget _window(BuildContext context) {
    final frame = _Frame.of(context), views = this.views;
    final inset = marginsOf(context);
    final tools = back == null && acts.isEmpty
        ? null
        : _Tools(back: back, acts: acts);
    Widget content = views == null
        ? _content(
            context,
            tools == null ? inset : inset.copyWith(top: context.px(8)),
          )
        : Padding(
            padding: inset.copyWith(top: context.px(tools == null ? 8 : 6)),
            child: MacOs9Tabs(
              semanticLabel: views.label,
              tabs: [
                for (final name in _MacOs9Kit._namesOf(context, views))
                  MacOs9Tab(label: name),
              ],
              selectedIndex: views.open,
              onChanged: views.onChanged,
              child: _content(context, EdgeInsets.all(context.px(8))),
            ),
          );
    if (tools != null) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              inset.left,
              context.px(8),
              inset.right,
              0,
            ),
            child: tools,
          ),
          Expanded(child: content),
        ],
      );
    }
    return MacOs9Window(
      title: Text(title),
      info: facts.isEmpty ? null : Text(facts.join(context.words.dot)),
      isActive: frame == null || frame.active ? null : false,
      onActivate: frame?.onFront,
      onClose: frame?.onClose,
      onZoom: frame?.onZoom,
      zoomLabel: context.words.zoom,
      isCollapsed: frame?.collapsed ?? false,
      onCollapsedChanged: frame?.onCollapsed,
      place: frame?.place,
      onPlaceChanged: frame?.onPlaced,
      minSize: frame?.least ?? const Size(200, 140),
      child: content,
    );
  }

  Widget _screen(BuildContext context) => ColoredBox(
    color: context.look.colors.face,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StintUnderSigns(
          ground: context.look.colors.face,
          child: MacOs9AppBar(
            title: Text(title),
            automaticallyImplyLeading: false,
            leading: back == null
                ? null
                : _IconAct(
                    icon: MacOs9Icons.back,
                    label: context.words.back,
                    act: back,
                    bare: true,
                  ),
            actions: acts,
          ),
        ),
        if (views case final views?)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: context.kit.views(context, views, wide: true),
          ),
        if (talk && facts.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Facts(facts),
          ),
        Expanded(child: _content(context, marginsOf(context))),
      ],
    ),
  );
}

/// The way back and what a page can do, on a line of its own.
class _Tools extends StatelessWidget {
  const _Tools({this.back, required this.acts});

  final VoidCallback? back;
  final List<Widget> acts;

  @override
  Widget build(BuildContext context) => Row(
    spacing: context.px(8),
    children: [
      if (back != null)
        _IconAct(icon: MacOs9Icons.back, label: context.words.back, act: back),
      Expanded(
        child: Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: context.px(8),
          runSpacing: context.px(6),
          children: acts,
        ),
      ),
    ],
  );
}

/// A phone's screen, as high as the keyboard leaves it.
class _OverKeyboard extends StatelessWidget {
  const _OverKeyboard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.look.colors.face,
    child: Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: MediaQuery.removeViewInsets(
        context: context,
        removeBottom: true,
        child: child,
      ),
    ),
  );
}

/// What scrolls in a window, with its scroll bar beside it; under a finger on a
/// phone there is none.
class _Scrolls extends StatefulWidget {
  const _Scrolls({
    super.key,
    required this.padding,
    this.fills = false,
    required this.child,
  });

  final EdgeInsets padding;

  /// Whether what it holds is as high as the window, and scrolls by itself: the
  /// window has its scroll bar all the same, at rest.
  final bool fills;
  final Widget child;

  @override
  State<_Scrolls> createState() => _ScrollsState();
}

class _ScrollsState extends State<_Scrolls> {
  final controller = PageScroll();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    controller.standIn(context);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Tab walks what scrolls by itself, however far it has scrolled.
    Widget inOnePiece(Widget child) => FocusTraversalGroup(
      policy: StintPaneTraversalPolicy(
        requestFocusCallback: FocusTraversalGroup.maybeOf(context)
            ?.requestFocusCallback,
      ),
      child: child,
    );
    final page = LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        controller: controller,
        padding: widget.padding,
        child: widget.fills
            ? SizedBox(
                height: math.max(0, box.maxHeight - widget.padding.vertical),
                child: inOnePiece(widget.child),
              )
            : InsidePage(child: widget.child),
      ),
    );
    final view = widget.fills ? page : inOnePiece(page);
    return context.inHand
        ? view
        : MacOs9ScrollArea(controller: controller, child: view);
  }
}

/// Words and buttons in a window of their own over the page: a dialog, and from
/// the lower edge in the hand.
Future<T?> _raise<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) => context.inHand
    ? showMacOs9BottomSheet<T>(
        context: context,
        title: Text(title),
        builder: (context) => _InWindow(child: Builder(builder: builder)),
      )
    : showMacOs9Dialog<T>(
        context: context,
        builder: (context) => MacOs9Dialog(
          title: Text(title),
          width: 400,
          child: _InWindow(child: Builder(builder: builder)),
        ),
      );
