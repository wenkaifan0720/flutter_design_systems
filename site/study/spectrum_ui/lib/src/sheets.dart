part of '../stint_spectrum.dart';

/// A white sheet on the grey of the app. It runs to the window's foot. A phone
/// has room for one alone, and no grey round it.
class _Sheet extends StatelessWidget {
  const _Sheet({required this.child});

  final Widget child;

  /// The grey round it, which its shadow falls on: half of what is between two.
  static const room = EdgeInsets.fromLTRB(8, 4, 8, 0);

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    if (context.isPhone) {
      return ColoredBox(color: look.colors.base, child: child);
    }
    final corners = BorderRadius.vertical(
      top: Radius.circular(look.corners.panel),
    );
    // A page that comes in over another brings its grey along.
    return ColoredBox(
      color: look.colors.layer1,
      child: Padding(
        padding: room,
        child: SpectrumSurface(
          face: SpectrumFace(
            fill: look.colors.base,
            corners: corners,
            elevation: SpectrumElevation.elevated,
          ),
          child: ClipRRect(borderRadius: corners, child: child),
        ),
      ),
    );
  }
}

/// One of Stint's pages on its sheet. Its lines keep to a measure in the middle
/// of a wide one.
class _Page extends StatelessWidget {
  const _Page({
    this.bar,
    this.head,
    this.headStays = false,
    this.scroll = true,
    this.whole = false,
    this.narrow = false,
    this.footer,
    required this.body,
  });

  /// What stands over the page on a phone.
  final Widget? bar;

  /// What leads the page, and whether it stays while the [body] scrolls.
  final Widget? head;
  final bool headStays;
  final bool scroll;

  /// Whether the [body] brings the page's views along, as a task's does.
  final bool whole;

  /// Whether it is no wider than a talk, its name too.
  final bool narrow;
  final Widget? footer;
  final Widget body;

  /// The room at the page's sides.
  static double sideOf(BuildContext context) => context.isPhone ? 16 : 32;

  @override
  Widget build(BuildContext context) {
    final phone = context.isPhone, side = sideOf(context);
    final measure = switch (PageColumn.widthOf(context)) {
      final talk? => talk - 2 * side,
      null when narrow => 800.0,
      // As its side goes with a view, the page begins where it did.
      null when _HasSide.of(context) => 1200 - _Workbench.width,
      null => 1200.0,
    };
    return StintEdgeSigns(
      child: _Sheet(
        child: Builder(
          builder: (context) => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: LayoutBuilder(
              builder: (context, box) {
                final margins = EdgeInsets.symmetric(
                  horizontal: math.max(
                    side,
                    ((box.maxWidth - measure) / 2).floorToDouble(),
                  ),
                );
                final stays = headStays || !scroll;
                // A phone's views stand as far under the bar on every page.
                final low = context.isLow;
                final over = !phone
                    ? low
                          ? 16.0
                          : 32.0
                    : whole
                    ? 8.0
                    : 16.0;
                final foot = footer == null
                    ? MediaQuery.paddingOf(context).bottom
                    : 0.0;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (phone) ?bar,
                    if (head case final head? when stays)
                      Padding(
                        padding: margins.copyWith(top: phone ? 8 : over),
                        child: head,
                      ),
                    Expanded(
                      child: !scroll
                          ? Padding(
                              // As far under the head as what scrolls with it.
                              padding: margins.copyWith(
                                top: head == null
                                    ? over
                                    : phone || low
                                    ? 16
                                    : 24,
                              ),
                              child: body,
                            )
                          : StandsAtItsEnd(
                              child: SingleChildScrollView(
                                key: context.scrollKey,
                                padding: margins.copyWith(
                                  top: head != null && stays ? 20 : over,
                                  bottom: 32 + foot,
                                ),
                                child: InsidePage(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    spacing: phone ? 20 : 24,
                                    children: [if (!stays) ?head, body],
                                  ),
                                ),
                              ),
                            ),
                    ),
                    if (footer case final footer?)
                      Padding(
                        padding: margins.copyWith(
                          top: 12,
                          bottom: 16 + MediaQuery.paddingOf(context).bottom,
                        ),
                        child: footer,
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// A page's name, the way back before it and what can be done after it. On a
/// phone the bar says all of it.
class _Head extends StatelessWidget {
  const _Head({
    this.mark,
    required this.title,
    this.facts,
    this.back,
    this.acts = const [],
  });

  final Widget? mark;
  final String title;
  final String? facts;
  final VoidCallback? back;
  final List<Widget> acts;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      // Beside a task there is little room: what can be done goes under the
      // name, which no line cuts.
      final under =
          acts.isNotEmpty &&
          box.maxWidth < MediaQuery.textScalerOf(context).scale(320);
      final name = _name(context, acts: under ? const [] : acts);
      if (!under) return name;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          name,
          Wrap(spacing: 8, runSpacing: 8, children: acts),
        ],
      );
    },
  );

  Widget _name(BuildContext context, {required List<Widget> acts}) =>
      ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 32),
        child: Row(
          spacing: 8,
          children: [
            if (back case final back?)
              StintEdgeSign(
                sign: 8,
                atStart: true,
                child: context.kit.signButton(
                  context,
                  StudioSign.back,
                  context.words.back,
                  back,
                ),
              ),
            if (mark case final mark?)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 4),
                child: mark,
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: mark == null
                          ? context.type.heading.m
                          : context.type.title.xl,
                    ),
                  ),
                  if (facts case final facts?) Facts([facts]),
                ],
              ),
            ),
            for (final act in acts)
              if (act == acts.last && act is _Tool)
                StintEdgeSign(sign: 14, child: act)
              else
                act,
          ],
        ),
      );
}

/// The bar over a phone's page.
Widget _barOf(
  BuildContext context, {
  required String title,
  String? facts,
  VoidCallback? back,
  List<Widget> acts = const [],
}) => SpectrumAppBar(
  automaticallyImplyLeading: false,
  leading: back == null
      ? null
      : context.kit.signButton(
          context,
          StudioSign.back,
          context.words.back,
          back,
        ),
  title: facts == null
      ? StintTitle(title)
      : Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StintTitle(title),
            Text(
              facts,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.kit.text(context).quiet,
            ),
          ],
        ),
  actions: acts,
);

/// A [page], with what belongs to it on a sheet of its own at the window's end.
/// It stays the same page as its [side] comes and goes.
class _Workbench extends StatelessWidget {
  const _Workbench({required this.page, required this.side});

  final Widget page;
  final Widget? side;

  /// The side's room, the grey round it too.
  static const width = 376.0;

  /// Whether a page of at least [page] has its side beside it in [room].
  static bool fits(BuildContext context, double room, {double page = 544}) =>
      room / MediaQuery.textScalerOf(context).scale(1) >= page + width;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: _HasSide(
          side != null,
          // Tab walks a sheet whole before the one beside it.
          child: FocusTraversalGroup(
            policy: StintPaneTraversalPolicy(
              requestFocusCallback: FocusTraversalGroup.maybeOf(context)
                  ?.requestFocusCallback,
            ),
            child: page,
          ),
        ),
      ),
      if (side case final side?)
        SizedBox(
          width: width,
          child: StintPane.side(
            child: StintEdgeSigns(
              child: _Sheet(
                child: PagePart(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
                    child: side,
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

/// Whether a page has a sheet beside it: its lines are shorter then.
class _HasSide extends InheritedWidget {
  const _HasSide(this.hasSide, {required super.child});

  final bool hasSide;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_HasSide>()?.hasSide ?? false;

  @override
  bool updateShouldNotify(_HasSide oldWidget) => hasSide != oldWidget.hasSide;
}

/// A title over a part of a page, and what stands at its end.
class _Heading extends StatelessWidget {
  const _Heading(this.title, {this.end});

  final String title;
  final Widget? end;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 32),
    child: Row(
      spacing: 8,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: context.type.title.l),
          ),
        ),
        if (end case final end?)
          DefaultTextStyle.merge(
            style: context.kit.text(context).quiet,
            child: end,
          ),
      ],
    ),
  );
}

/// A talk over its field. It runs over the page's margins, so that the talk
/// scrolls at the sheet's edge and no card's shadow is cut.
class _TalkFrame extends StatelessWidget {
  const _TalkFrame({required this.talk, required this.field});

  final Widget talk, field;

  @override
  Widget build(BuildContext context) {
    final side = _Page.sideOf(context), phone = context.isPhone;
    final low = context.isLow;
    final ground = context.colors.base;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -side,
          right: -side,
          top: 0,
          bottom: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(child: talk),
                    // What scrolls away fades under the tabs.
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      height: 16,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [ground, ground.withValues(alpha: 0)],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  side,
                  phone || low ? 8 : 12,
                  side,
                  (phone || low ? 12 : 24) +
                      MediaQuery.paddingOf(context).bottom,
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
