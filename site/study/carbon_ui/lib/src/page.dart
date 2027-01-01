part of '../stint_carbon.dart';

/// How wide what a page holds gets: its sixteen columns in a large window.
const _pageWidth = 1200.0;

/// One of Stint's pages: its name and what can be done at the head, its views as
/// tabs under them, and what it holds on Carbon's grid. A phone's name stands in
/// the dark header.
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
  final Widget? views;
  final bool scroll;
  final Widget? footer;
  final Widget body;

  /// The room at the page's sides.
  static double sideOf(BuildContext context) =>
      CarbonSpacing.pageMargin(MediaQuery.sizeOf(context).width);

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.colors.background,
    // It ends over a keyboard.
    child: Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: MediaQuery.removeViewInsets(
        context: context,
        removeBottom: true,
        child: LayoutBuilder(
          builder: (context, box) => _build(context, box.maxWidth),
        ),
      ),
    ),
  );

  Widget _build(BuildContext context, double width) {
    final least = sideOf(context), phone = context.isPhone;
    // A chat on its own is as wide as its talk, its head too.
    final column = PageColumn.widthOf(context);
    final most = column == null ? _pageWidth : column - 2 * least;
    final side = math.max(least, ((width - most) / 2).floorToDouble());
    final margins = EdgeInsets.symmetric(horizontal: side);
    final safe = MediaQuery.paddingOf(context).bottom;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (phone) ...[
          _bar(context),
          if (_isToday(context)) const _RunningLine(),
        ] else
          _head(context, margins),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (views case final views?)
                  Padding(
                    padding: margins.copyWith(bottom: phone ? 16 : 24),
                    child: views,
                  )
                else
                  SizedBox(height: phone ? 16 : 0),
                Expanded(
                  child: scroll
                      ? StandsAtItsEnd(
                          child: SingleChildScrollView(
                            key: context.scrollKey,
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            padding: margins.copyWith(
                              bottom:
                                  (phone ? 24 : 32) +
                                  (footer == null ? safe : 0),
                            ),
                            child: InsidePage(child: body),
                          ),
                        )
                      : Padding(
                          padding: margins,
                          child: column == null
                              ? body
                              : _PageSide(side, child: body),
                        ),
                ),
              ],
            ),
          ),
        ),
        if (footer case final footer?)
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: context.colors.borderSubtle00),
              ),
            ),
            child: Padding(
              padding: margins.copyWith(top: 16, bottom: 16 + safe),
              child: footer,
            ),
          ),
      ],
    );
  }

  /// Whether it is Today, and not a page over it.
  bool _isToday(BuildContext context) =>
      back == null &&
      mark == null &&
      title == context.words.today &&
      context.findAncestorWidgetOfExactType<TaskPage>() == null;

  /// A phone's: the console's dark header with the page's name.
  Widget _bar(BuildContext context) => _Dark(
    child: Builder(
      builder: (context) => StintUnderSigns(
        ground: context.colors.background,
        child: CarbonAppBar(
          onBack: back,
          title: Row(
            spacing: 12,
            children: [
              if (mark case final mark?)
                MediaQuery.withNoTextScaling(
                  child: SizedBox.square(
                    dimension: 24,
                    child: FittedBox(child: mark),
                  ),
                ),
              Expanded(child: _nameAndState(context)),
            ],
          ),
          actions: acts,
        ),
      ),
    ),
  );

  /// What goes on stands after the name, or under it where the header is too narrow
  /// for both.
  Widget _nameAndState(BuildContext context) {
    final style = context.type.headingCompact01, quiet = context.type.label01;
    final name = StintTitle(
      title,
      style: style,
      alignment: AlignmentDirectional.centerStart,
    );
    final facts = this.facts;
    if (facts == null || largeText(context)) return name;
    final state = Text(
      facts,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: quiet,
    );
    return LayoutBuilder(
      builder: (context, box) {
        final both =
            textWidth(context, title, style) + textWidth(context, facts, quiet);
        return both + 9 <= box.maxWidth
            ? Row(
                spacing: 8,
                children: [
                  Flexible(child: name),
                  state,
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [name, state],
              );
      },
    );
  }

  Widget _head(BuildContext context, EdgeInsets margins) => Padding(
    padding: margins.copyWith(top: 24, bottom: views == null ? 24 : 16),
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: context.look.fieldHeight),
      child: Row(
        spacing: 16,
        children: [
          if (back case final back?)
            context.kit.toEdge(
              context,
              -12,
              _Tool(
                CarbonIcons.arrowLeft,
                label: context.words.back,
                onPressed: back,
              ),
            ),
          Expanded(child: _named(context, context.type.heading04)),
          if (acts.isNotEmpty)
            Row(mainAxisSize: MainAxisSize.min, spacing: 8, children: acts),
        ],
      ),
    ),
  );

  Widget _named(BuildContext context, TextStyle style) => Row(
    spacing: context.isPhone ? 12 : 16,
    children: [
      ?mark,
      Expanded(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: StintTitle(
                title,
                style: style,
                alignment: AlignmentDirectional.centerStart,
              ),
            ),
            if (facts case final facts? when !largeText(context))
              Text(
                facts,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.label01,
              ),
          ],
        ),
      ),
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
