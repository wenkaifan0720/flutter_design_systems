part of '../stint_windows_95.dart';

/// One of Stint's pages in its window: its title and what it can do on one line, its
/// views as tabs. In the hand it is the screen.
class _Page extends StatelessWidget {
  const _Page({
    required this.title,
    this.heading,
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

  /// What stands at the top in a window, if not [title].
  final String? heading;

  /// What the page is about, beside its title.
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
      EdgeInsets.all(context.isPhone ? 12 : context.px(8));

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
    final views = this.views, inset = marginsOf(context);
    final text = context.kit.text(context);
    final titled = _Titled.of(context);
    final head = back == null && acts.isEmpty && titled && facts.isEmpty
        ? null
        : Row(
            spacing: context.px(8),
            children: [
              if (back != null)
                _IconAct(
                  icon: Win95Icons.back,
                  label: context.words.back,
                  act: back,
                ),
              Expanded(
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: context.px(12),
                  runSpacing: context.px(6),
                  children: [
                    if (!titled || acts.isNotEmpty)
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.end,
                        spacing: context.px(8),
                        children: [
                          if (!titled)
                            Semantics(
                              header: true,
                              child: KitText(
                                heading ?? title,
                                style: text.title,
                              ),
                            ),
                          if (acts.isNotEmpty && facts.isNotEmpty) Facts(facts),
                        ],
                      ),
                    if (acts.isEmpty && facts.isNotEmpty) Facts(facts),
                    if (acts.isNotEmpty)
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: context.px(6),
                        runSpacing: context.px(6),
                        children: acts,
                      ),
                  ],
                ),
              ),
            ],
          );
    final top = context.px(head == null ? 8 : 6);
    return ColoredBox(
      color: context.look.colors.face,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (head != null)
            Padding(
              padding: EdgeInsets.fromLTRB(
                inset.left,
                context.px(6),
                inset.right,
                0,
              ),
              child: head,
            ),
          Expanded(
            child: views == null
                ? _content(context, inset.copyWith(top: top))
                : Padding(
                    padding: inset.copyWith(top: top),
                    child: Win95Tabs(
                      semanticLabel: views.label,
                      tabs: [
                        for (final (i, name) in _Win95Kit._namesOf(
                          context,
                          views,
                        ).indexed)
                          Win95Tab(
                            label: name,
                            semanticLabel: [
                              views.names[i],
                              ?views.badges[i]?.$2,
                            ].join(context.words.listSeparator),
                          ),
                      ],
                      selectedIndex: views.open,
                      onChanged: views.onChanged,
                      child: _content(context, EdgeInsets.all(context.px(8))),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _screen(BuildContext context) => ColoredBox(
    color: context.look.colors.face,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StintUnderSigns(
          ground: context.look.colors.face,
          child: _Bar(
            child: Win95AppBar(
              title: Text(title),
              icon: back == null ? const Win95Picture(_Pictures.clock) : null,
              automaticallyImplyLeading: false,
              leading: back == null
                  ? null
                  : _IconAct(
                      icon: Win95Icons.back,
                      label: context.words.back,
                      act: back,
                    ),
              actions: acts,
            ),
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

  /// Whether what it holds is as high as the window, and scrolls by itself.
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
        : Win95ScrollArea(
            controller: controller,
            // The list of tasks scrolls and their board doesn't: what stands over
            // both stays where it is.
            alwaysShown: switch (context.crew.c) {
              final c => c.place == Place.tasks && c.draft == null,
            },
            child: view,
          );
  }
}

/// Words and buttons in a window of their own over the page: a dialog, and from
/// the lower edge in the hand.
Future<T?> _raise<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) => context.inHand
    ? showWin95BottomSheet<T>(
        context: context,
        title: Text(title),
        builder: (context) => _InWindow(child: Builder(builder: builder)),
      )
    : showWin95Dialog<T>(
        context: context,
        builder: (context) => Win95Dialog(
          title: Text(title),
          width: 400,
          child: _InWindow(child: Builder(builder: builder)),
        ),
      );
