part of '../stint_pixel_art.dart';

/// A page of the game on its ground: its name and what can be done on one line,
/// its views under them, and what it holds.
class _Page extends StatelessWidget {
  const _Page({
    this.mark,
    required this.title,
    this.facts = const [],
    this.back,
    this.acts = const [],
    this.views,
    this.scroll = true,
    this.bleeds = false,
    this.footer,
    required this.body,
  });

  /// Whose page it is, before its name.
  final Widget? mark;
  final String title;
  final List<String> facts;
  final VoidCallback? back;
  final List<Widget> acts;

  /// The page's views, which stay while it scrolls.
  final Widget? views;
  final bool scroll;

  /// Whether what does not scroll with the page keeps its own margins, as a talk
  /// does: it scrolls over the page's whole width.
  final bool bleeds;
  final Widget? footer;
  final Widget body;

  static EdgeInsets marginsOf(BuildContext context) => EdgeInsets.all(
    context.grid.art(
      context.isPhone
          ? 7
          : MediaQuery.sizeOf(context).width < 1200
          ? 9
          : 12,
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final t = context.px.textTheme, grid = context.grid;
      final phone = context.isPhone, inset = marginsOf(context);
      // A page takes what a window of 1440 leaves it beside the menu, and stands
      // in the middle of a wider one.
      final most =
          1440 -
          _Menu.widthOf(context) -
          (_Sheeted.beside(context) ? _Sheeted.widthOf(context) : 0);
      final room = inset.copyWith(
        left: inset.left + grid.art(grid.floor((box.maxWidth - most) / 2)),
        right: inset.right + grid.art(grid.floor((box.maxWidth - most) / 2)),
      );
      final sides = box.maxWidth > most ? room : inset;
      // The same for each view of a page: what stands over them keeps its place.
      final bodyTop = grid.art(3);
      // In large type and large pixels a talk has only the height that its page's
      // head leaves it: the head is the name alone then.
      final low =
          bleeds &&
          !phone &&
          grid.floor(box.maxHeight) / context.readersSize < 160;
      final style = mark == null ? t.headline : t.title;
      // Enlarged, what can be done stands under the name; on a phone, where a
      // word of the name would break beside it.
      final under =
          acts.isNotEmpty &&
          !low &&
          (phone
              ? _PageName.breaks(
                  context,
                  title,
                  style: style,
                  width:
                      box.maxWidth -
                      sides.horizontal -
                      acts.length * (_keyWidthOf(context) + grid.art(5)) -
                      (back == null ? 0 : _keyWidthOf(context) + grid.art(6)),
                )
              : context.readersSize > 1 &&
                    box.maxWidth / context.readersSize < 560);
      final name = Semantics(
        header: true,
        child: _PageName(title, style: style),
      );
      final page = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StintRoom(
            padding: sides.copyWith(
              top: grid.art(phone ? 5 : 9),
              bottom: grid.art(phone ? 4 : 5),
            ),
            child: Row(
              children: [
                if (back case final back?) ...[
                  _IconAct(
                    icon: PixelIcons.back,
                    label: context.words.back,
                    act: back,
                  ),
                  const PixelGapX(6),
                ],
                if (mark case final mark? when !phone) ...[
                  mark,
                  const PixelGapX(6),
                ],
                Expanded(
                  child: facts.isEmpty || low
                      ? name
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [name, const PixelGapY(1), Facts(facts)],
                        ),
                ),
                if (!under)
                  for (final act in acts) ...[const PixelGapX(5), act],
              ],
            ),
          ),
          if (under)
            Padding(
              padding: sides.copyWith(top: 0, bottom: grid.art(5)),
              child: context.kit.run(acts),
            ),
          if (views case final views?)
            Padding(
              padding: sides.copyWith(top: 0, bottom: grid.art(5)),
              child: phone
                  ? views
                  : Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: views,
                    ),
            ),
          Expanded(
            // Tab walks what scrolls by itself, however far it has scrolled.
            child: FocusTraversalGroup(
              policy: StintPaneTraversalPolicy(
                requestFocusCallback: FocusTraversalGroup.maybeOf(context)
                    ?.requestFocusCallback,
              ),
              child: scroll
                  ? StandsAtItsEnd(
                      child: SingleChildScrollView(
                        key: context.scrollKey,
                        child: InsidePage(
                          child: StintRoom(
                            padding: sides.copyWith(top: bodyTop),
                            child: body,
                          ),
                        ),
                      ),
                    )
                  : bleeds
                  ? _Sides(sides, child: body)
                  : Padding(
                      padding: sides.copyWith(top: bodyTop, bottom: 0),
                      child: _Sides(EdgeInsets.zero, child: body),
                    ),
            ),
          ),
          if (footer case final footer?)
            SafeArea(
              top: false,
              left: false,
              right: false,
              child: Padding(
                padding: sides.copyWith(top: grid.art(4)),
                child: footer,
              ),
            ),
          // A phone's status bar stands on the first page of Today and Time: a page
          // opened from it covers both. It makes room for the keyboard.
          if (phone &&
              back == null &&
              _Status.timedIn(context) &&
              MediaQuery.viewInsetsOf(context).bottom == 0)
            const _Status(),
        ],
      );
      return RawRoutePresentationScope(
        presentation: back == null
            ? RawRoutePresentation.root
            : RawRoutePresentation.pushed,
        child: PixelPaint(
          painter: (canvas) => canvas.rect(
            0,
            0,
            canvas.width,
            canvas.height,
            context.px.colors.background,
          ),
          child: Padding(
            padding: EdgeInsets.only(
              top: MediaQuery.paddingOf(context).top,
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: MediaQuery.removeViewInsets(
              context: context,
              removeBottom: true,
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: page,
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// A page's name on one line, stepped down to its width as far as the words
/// under it are large. What is longer still goes on on a second line.
class _PageName extends StatelessWidget {
  const _PageName(this.name, {required this.style});

  final String name;
  final TextStyle style;

  // Whether [name] has room on one line, at the smallest it is stepped down to.
  static bool _fits(
    BuildContext context,
    String name,
    TextStyle style,
    double width,
  ) =>
      widthOfAll(context, [
        TextSpan(text: name),
      ], style.copyWith(fontSize: context.px.textTheme.body.fontSize)) <=
      width;

  /// Whether a word of [name] is wider than [width] when it goes on on a second
  /// line.
  static bool breaks(
    BuildContext context,
    String name, {
    required TextStyle style,
    required double width,
  }) =>
      !_fits(context, name, style, width) &&
      name
          .split(' ')
          .any(
            (word) =>
                widthOfAll(context, [
                  TextSpan(text: word),
                ], context.px.textTheme.title) >
                width,
          );

  @override
  Widget build(BuildContext context) {
    final t = context.px.textTheme;
    return LayoutBuilder(
      builder: (context, box) {
        final fits = _fits(context, name, style, box.maxWidth);
        return PixelText(
          name,
          fit: fits,
          maxLines: fits ? 1 : 2,
          overflow: TextOverflow.ellipsis,
          style: fits ? style : t.title,
        );
      },
    );
  }
}

/// How wide a key with a sign is: as high as a line of its label and what is round it.
double _keyWidthOf(BuildContext context) {
  final grid = context.grid;
  final line = TextPainter(
    text: TextSpan(text: ' ', style: context.px.textTheme.label),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final height = line.height;
  line.dispose();
  return math.max(grid.art(18), height + grid.art(6));
}

/// What a page leaves free beside its body, for a talk that scrolls over all of it.
class _Sides extends InheritedWidget {
  const _Sides(this.sides, {required super.child});

  final EdgeInsets sides;

  static EdgeInsets of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Sides>()?.sides ??
      _Page.marginsOf(context);

  @override
  bool updateShouldNotify(_Sides old) => sides != old.sides;
}

/// A [page], and what it is about on a sheet of its own at the window's end, as a
/// game keeps a character's: it stays the same page as its [side] comes and goes.
class _Sheeted extends StatelessWidget {
  const _Sheeted({required this.page, required this.side});

  final Widget page;
  final Widget? side;

  static double widthOf(BuildContext context) =>
      context.grid.round(332) * context.grid.unit;

  /// Whether a sheet stands beside the page.
  static bool beside(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_HasSheet>()?.has ?? false;

  @override
  Widget build(BuildContext context) {
    final c = context.px.colors, grid = context.grid;
    // Tab walks the page whole before its sheet, however far either has scrolled.
    Widget pane(Widget child) => FocusTraversalGroup(
      policy: StintPaneTraversalPolicy(
        requestFocusCallback: FocusTraversalGroup.maybeOf(context)
            ?.requestFocusCallback,
      ),
      child: child,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _HasSheet(side != null, child: pane(page))),
        if (side case final side?)
          RawToasterKeepClear(
            edge: RawKeepClearEdge.end,
            child: SizedBox(
              width: widthOf(context),
              child: StintPane.side(
                child: pane(
                  PixelPaint(
                    painter: (canvas) => canvas
                      ..rect(0, 0, canvas.width, canvas.height, c.surface.face)
                      ..startRect(0, 0, 1, canvas.height, c.edge),
                    child: PagePart(
                      child: SingleChildScrollView(
                        primary: false,
                        child: StintRoom(
                          padding: EdgeInsets.all(grid.art(10)),
                          child: _On.bare(child: side),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Whether the page has a sheet beside it.
class _HasSheet extends InheritedWidget {
  const _HasSheet(this.has, {required super.child});

  final bool has;

  @override
  bool updateShouldNotify(_HasSheet old) => has != old.has;
}
