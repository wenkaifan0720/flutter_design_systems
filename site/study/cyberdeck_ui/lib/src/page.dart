part of '../stint_cyberdeck.dart';

/// One of Stint's pages: its name in the line of its buttons on the deck's
/// bar, its views under it, and what it holds on the grid.
class _Page extends StatelessWidget {
  const _Page({
    required this.title,
    this.facts,
    this.mark,
    this.back,
    this.acts = const [],
    this.views,
    this.scroll = true,
    this.footer,
    required this.body,
  });

  final String title;

  /// What is said under the name.
  final String? facts;
  final Widget? mark;
  final VoidCallback? back;
  final List<Widget> acts;

  /// The page's views.
  final Widget? views;
  final bool scroll;
  final Widget? footer;
  final Widget body;

  /// The room at the page's sides.
  static double sideOf(BuildContext context) =>
      CyberdeckSpacing.pageMargin(MediaQuery.sizeOf(context).width);

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, box) => _build(context, box.maxWidth));

  Widget _build(BuildContext context, double width) {
    final least = sideOf(context), wide = !context.isPhone;
    // What a page holds is at most as wide as [_pageWidth].
    // A chat on its own is as wide as its talk, its bar's words too.
    final column = PageColumn.widthOf(context);
    final most = column == null ? _pageWidth : column - 2 * least;
    final side = math.max(least, ((width - most) / 2).floorToDouble());
    final margins = EdgeInsets.symmetric(horizontal: side);
    final media = MediaQuery.of(context);
    final foot = 16 + (footer == null ? media.padding.bottom : 0.0);
    // The views stand still over a page that scrolls and one that doesn't.
    final page = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (views case final views?)
          Padding(padding: margins.copyWith(top: 12, bottom: 12), child: views)
        else
          SizedBox(height: wide ? 8 : 12),
        Expanded(
          child: scroll
              ? StandsAtItsEnd(
                  child: SingleChildScrollView(
                    key: context.scrollKey,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: margins.copyWith(bottom: foot),
                    child: InsidePage(child: body),
                  ),
                )
              : Padding(
                  padding: margins,
                  child: column == null ? body : _PageSide(side, child: body),
                ),
        ),
      ],
    );
    return CyberdeckScreen(
      topBar: CyberdeckAppBar(
        title: _name(context),
        onBack: back,
        backLabel: context.words.back,
        actions: acts,
        readouts: _isPlace(context) ? _readouts(context, width) : const [],
        style: CyberdeckStyle(
          padding: WidgetStatePropertyAll(
            EdgeInsetsDirectional.fromSTEB(
              side - (back == null ? 0 : 8),
              wide ? 14 : 8,
              // A sign has room of its own, a button with a face has none.
              side - (acts.lastOrNull is _Tool ? 8 : 0),
              wide ? 14 : 10,
            ),
          ),
        ),
      ),
      scroll: false,
      showBus: false,
      maxWidth: double.infinity,
      style: const CyberdeckStyle(
        padding: WidgetStatePropertyAll(EdgeInsets.zero),
      ),
      footer: footer == null
          ? null
          : Padding(
              padding: EdgeInsets.symmetric(horizontal: side - least),
              child: footer,
            ),
      body: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        child: page,
      ),
    );
  }

  /// Whether it is one of the places, and not a page over it or beside it. Today
  /// is none: what runs is large on it.
  bool _isPlace(BuildContext context) =>
      back == null &&
      mark == null &&
      title != context.words.greeting &&
      context.findAncestorWidgetOfExactType<TaskPage>() == null;

  /// How many are at work and what the week comes to, for the line under a
  /// place's name.
  List<CyberdeckReadout> _readouts(BuildContext context, double width) {
    final crew = context.crew, c = crew.c, w = c.words;
    if (c.state != DataState.ready || largeText(context)) return const [];
    final week = mondayOf(studyToday);
    return [
      CyberdeckReadout(
        label: Text(w.atWork),
        value: Text(w.number(crew.atWork.length)),
        tone: CyberdeckTagTone.info,
      ),
      // One line: the list beside an open task has no room for it.
      if (width >= 560)
        CyberdeckReadout(
          label: Text(w.thisWeek),
          value: Text(w.duration(c.totalMinutes(week))),
        ),
    ];
  }

  Widget _name(BuildContext context) {
    // One size on every page.
    final type = context.look.textTheme, style = type.title;
    // Drawn in capitals, heard as it is written.
    Widget name(TextStyle style) => Semantics(
      label: title,
      excludeSemantics: true,
      child: StintTitle(
        context.capitals(title),
        style: style,
        alignment: AlignmentDirectional.centerStart,
      ),
    );
    // As high as the bar's buttons, with facts under it too: every page's bar
    // is as high as the next one's.
    if (mark == null && facts == null) {
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: name(style),
        ),
      );
    }
    return Row(
      spacing: 12,
      children: [
        // The line of the buttons is as high as they are.
        if (mark case final mark?) MediaQuery.withNoTextScaling(child: mark),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              name(style.copyWith(height: 1)),
              if (facts case final facts? when !largeText(context))
                Text(
                  facts,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.secondary.copyWith(height: 16 / 13.5),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A part of a page under its name.
class _Section extends StatelessWidget {
  const _Section({required this.title, this.end, required this.child});

  final String title;
  final Widget? end;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CyberdeckSectionHeader(
        title: Text(title),
        // As large at the end of every list.
        trailing: switch (end) {
          final end? => DefaultTextStyle.merge(
            style: context.kit.text(context).small,
            child: end,
          ),
          _ => null,
        },
      ),
      child,
    ],
  );
}

/// The room at the sides of a chat that is one column in the middle of its page:
/// its talk scrolls from there, too.
class _PageSide extends InheritedWidget {
  const _PageSide(this.side, {required super.child});

  final double side;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PageSide>()?.side ??
      _Page.sideOf(context);

  @override
  bool updateShouldNotify(_PageSide old) => side != old.side;
}

/// A talk over its field. It runs over the page's margins, so that the talk
/// scrolls at the window's edge.
class _TalkFrame extends StatelessWidget {
  const _TalkFrame({
    required this.talk,
    required this.field,
    this.beside = false,
  });

  final Widget talk, field;

  /// Whether something stands at its end, where it then stops short.
  final bool beside;

  @override
  Widget build(BuildContext context) {
    final side = _PageSide.of(context), phone = context.isPhone;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        PositionedDirectional(
          start: -side,
          end: beside ? 0 : -side,
          top: 0,
          bottom: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: ClipRect(child: talk)),
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  side,
                  8,
                  beside ? 0 : side,
                  (phone ? 12 : 20) + MediaQuery.paddingOf(context).bottom,
                ),
                child: field,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A message of a talk on the wire that runs along it: whoever speaks is a node
/// on it. Maya's own words stand on her side of it.
class _OnWire extends StatelessWidget {
  const _OnWire(this.line);

  final MessageLine line;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _WirePainter(
      color: context.colors.rule,
      at: context.kit.along(36) / 2,
      // The first of a day begins at its picture.
      from: line.startsDay ? context.kit.down(20) + 18 : 0,
      direction: Directionality.of(context),
    ),
    child: line,
  );
}

class _WirePainter extends CustomPainter {
  const _WirePainter({
    required this.color,
    required this.at,
    required this.from,
    required this.direction,
  });

  final Color color;
  final double at, from;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final x = direction == TextDirection.rtl ? size.width - at : at;
    if (size.height <= from) return;
    canvas.drawLine(
      Offset(x, from),
      Offset(x, size.height),
      Paint()
        ..color = color
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_WirePainter old) =>
      color != old.color ||
      at != old.at ||
      from != old.from ||
      direction != old.direction;
}
