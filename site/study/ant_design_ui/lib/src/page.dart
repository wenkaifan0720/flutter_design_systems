part of '../stint_ant_design.dart';

/// One of Stint's pages: cards on the grey of the app, no wider than 1200 in the
/// middle of a wide window. A phone has its bar over it.
class _Page extends StatelessWidget {
  const _Page({
    this.bar,
    this.head,
    this.under,
    this.scroll = true,
    this.measure = 1200,
    this.footer,
    required this.body,
  });

  /// What stands over the page on a phone, and what stays [under] it: the views
  /// of the page.
  final Widget? bar, under;

  /// What leads the page on a wider window.
  final Widget? head;
  final bool scroll;
  final Widget? footer;
  final Widget body;

  /// The greatest width of its column.
  final double measure;

  /// The room at the page's sides.
  static double sideOf(BuildContext context) => context.isPhone ? 12 : 24;

  @override
  Widget build(BuildContext context) {
    final phone = context.isPhone, side = sideOf(context);
    final colors = context.colors, safe = MediaQuery.paddingOf(context).bottom;
    return StintEdgeSigns(
      child: ColoredBox(
        color: colors.layout,
        child: LayoutBuilder(
          builder: (context, box) {
            final margins = EdgeInsets.symmetric(
              horizontal: math.max(
                side,
                ((box.maxWidth - measure) / 2).floorToDouble(),
              ),
            );
            final head = phone ? null : this.head;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (phone) ?bar,
                if (phone && under != null)
                  _InCard(
                    child: context.look.isMobile
                        ? under!
                        // In a narrow window on a computer the views keep no
                        // room at their sides of their own.
                        : DecoratedBox(
                            decoration: BoxDecoration(
                              color: colors.container,
                              border: Border(
                                bottom: BorderSide(color: colors.border),
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: side),
                              child: under,
                            ),
                          ),
                  ),
                if (!scroll && head != null)
                  Padding(
                    padding: margins.copyWith(top: side),
                    child: head,
                  ),
                Expanded(
                  child: scroll
                      ? StandsAtItsEnd(
                          child: SingleChildScrollView(
                            key: context.scrollKey,
                            padding: margins.copyWith(
                              top: side,
                              bottom: side + (footer == null ? safe : 0),
                            ),
                            child: InsidePage(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: context.look.metrics.base,
                                children: [?head, body],
                              ),
                            ),
                          ),
                        )
                      : Padding(
                          padding: margins.copyWith(
                            top: head == null ? side : 16,
                          ),
                          child: body,
                        ),
                ),
                if (footer case final footer?)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.container,
                      border: Border(top: BorderSide(color: colors.split)),
                    ),
                    child: Padding(
                      padding: margins.copyWith(
                        top: phone ? 12 : 16,
                        bottom: (phone ? 12 : 16) + safe,
                      ),
                      child: footer,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A page's name, the way back before it and what can be done at its end. On a
/// phone the bar says all of it.
class _Head extends StatelessWidget {
  const _Head({
    required this.title,
    this.over,
    this.back,
    this.acts = const [],
  });

  final String title;

  /// A quiet line over the name.
  final Widget? over;
  final VoidCallback? back;
  final List<Widget> acts;

  @override
  Widget build(BuildContext context) {
    final name = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ?over,
        Semantics(
          header: true,
          child: Text(title, style: context.type.heading3),
        ),
      ],
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: double.infinity,
        // As high with a button in it as without one.
        minHeight: math.max(
          context.look.metrics.controlHeight,
          RawTapTargets.of(context).sizeOn().height,
        ),
      ),
      // What can be done goes under a name that needs the room.
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 8,
        children: [
          if (back case final back?)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                StintEdgeSign(
                  sign: 9,
                  atStart: true,
                  child: context.kit.signButton(
                    context,
                    StudioSign.back,
                    context.words.back,
                    back,
                  ),
                ),
                Flexible(child: name),
              ],
            )
          else
            name,
          if (acts.isNotEmpty)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                ...acts.take(acts.length - 1),
                if (acts.last case final _Tool sign)
                  StintEdgeSign(sign: 10, child: sign)
                else
                  acts.last,
              ],
            ),
        ],
      ),
    );
  }
}

/// The bar over a phone's page.
Widget _barOf(
  BuildContext context, {
  required String title,
  String? facts,
  VoidCallback? back,
  List<Widget> acts = const [],
}) => ColoredBox(
  color: context.colors.container,
  child: AntNavBar(
    automaticallyImplyLeading: false,
    leading: back == null
        ? null
        : context.kit.signButton(
            context,
            StudioSign.back,
            context.words.back,
            back,
          ),
    title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
    subtitle: facts == null
        ? null
        : Text(facts, maxLines: 1, overflow: TextOverflow.ellipsis),
    actions: acts,
  ),
);

/// A card as high as the page, for what scrolls in it.
class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors, corner = context.look.corners.lg;
    return AntSurface(
      face: AntFace(fill: c.container, line: c.borderSecondary, radius: corner),
      child: Padding(
        padding: const EdgeInsets.all(1),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(corner - 1),
          child: _InCard(child: child),
        ),
      ),
    );
  }
}

/// What a talk is about, for the page of the talk under it.
class _Beside extends InheritedWidget {
  const _Beside({required this.side, required super.child});

  final Widget? side;

  static Widget? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Beside>()?.side;

  @override
  bool updateShouldNotify(_Beside old) => side != old.side;
}

/// The page of a talk: a card with whose it is, its views and the one that is
/// open, and what it is about on a card of its own beside it. On a phone the bar
/// and the page itself.
class _TalkPage extends StatelessWidget {
  const _TalkPage({
    required this.mark,
    required this.title,
    required this.facts,
    required this.views,
    required this.act,
    required this.back,
    required this.scroll,
    required this.body,
  });

  final Widget mark;
  final String title;
  final List<String> facts;
  final Widget? views, act;
  final VoidCallback? back;
  final bool scroll;
  final Widget body;

  /// The talk in its card, on a wider window.
  Widget card(BuildContext context) {
    final kit = context.kit, c = context.colors;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              24,
              12,
              24,
              views == null ? 12 : 4,
            ),
            child: Row(
              spacing: 12,
              children: [
                if (back case final back?)
                  StintEdgeSign(
                    sign: 9,
                    atStart: true,
                    child: kit.signButton(
                      context,
                      StudioSign.back,
                      context.words.back,
                      back,
                    ),
                  ),
                mark,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(title, style: context.type.heading5),
                      ),
                      // In large type a low window has room for the name alone.
                      if (!context.isLow || !largeText(context)) Facts(facts),
                    ],
                  ),
                ),
                if (act case final act?) StintEdgeSign(sign: 3, child: act),
              ],
            ),
          ),
          // The line runs across the card, under the views and beside them.
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.borderSecondary)),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(24, 0, 24, views == null ? 1 : 0),
              child: views,
            ),
          ),
          Expanded(
            child: scroll
                ? SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: body,
                  )
                : body,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => context.isPhone
      ? _Page(
          bar: _barOf(
            context,
            title: title,
            facts: facts.isEmpty ? null : facts.join(context.words.dot),
            back: back,
            acts: [?act],
          ),
          under: views == null
              ? null
              // As far under the bar as on every other page.
              : ColoredBox(
                  color: context.colors.container,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: views,
                  ),
                ),
          scroll: scroll,
          body: body,
        )
      : _Page(
          scroll: false,
          body: Padding(
            padding: const EdgeInsets.only(bottom: 24),
            // One row with a side and without, so that the views stay.
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 24,
              children: [
                Expanded(child: PagePart(child: card(context))),
                if (_Beside.of(context) case final side?)
                  SizedBox(
                    width: 320,
                    child: PagePart(
                      child: _Panel(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: side,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
}

/// White from one edge of a phone's window to the other, under [child] and in the
/// room over it: what stands over the page's list belongs to the bar. The line
/// under the page's views runs as far.
class _OnWhite extends InheritedWidget {
  _OnWhite({bool lined = false, required Widget child})
    : super(
        child: Builder(
          builder: (context) => CustomPaint(
            painter: _WhitePainter(
              context.colors.container,
              lined ? context.colors.border : null,
            ),
            child: child,
          ),
        ),
      );

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OnWhite>() != null;

  @override
  bool updateShouldNotify(_OnWhite oldWidget) => false;
}

class _WhitePainter extends CustomPainter {
  const _WhitePainter(this.color, this.line);

  final Color color;
  final Color? line;

  // The room at the page's sides, and between two things on it.
  static const _room = 12.0;

  @override
  void paint(Canvas canvas, Size size) {
    final right = size.width + _room;
    canvas.drawRect(
      Rect.fromLTRB(-_room, -_room, right, size.height),
      Paint()..color = color,
    );
    if (line case final line?) {
      canvas.drawRect(
        Rect.fromLTRB(-_room, size.height - 1, right, size.height),
        Paint()..color = line,
      );
    }
  }

  @override
  bool shouldRepaint(_WhitePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.line != line;
}

/// A field of a phone's form, in a card: a row of its own, that begins where the
/// card's words do, with a line under it where another follows.
class _FormRow extends SingleChildRenderObjectWidget {
  const _FormRow({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFormRow(
    context.colors.border,
    _InCard.sideOf(context) ?? 12,
    Directionality.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, _RenderFormRow row) => row
    ..line = context.colors.border
    ..reach = _InCard.sideOf(context) ?? 12
    ..direction = Directionality.of(context);
}

class _RenderFormRow extends RenderShiftedBox {
  _RenderFormRow(this._line, this._reach, this._direction) : super(null);

  // What a field keeps round itself at its sides, and the part of it over and
  // under it that the form's own room makes up for.
  static const _side = 12.0, _over = 8.0;

  Color _line;
  set line(Color value) {
    if (value == _line) return;
    _line = value;
    markNeedsPaint();
  }

  // How far its line runs past the form, to the card's edge.
  double _reach;
  set reach(double value) {
    if (value == _reach) return;
    _reach = value;
    markNeedsPaint();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    // The last of the fields that belong together looks past them.
    RenderBox last = this;
    var under = size.height;
    while (true) {
      final data = last.parentData, column = last.parent;
      if (data is! FlexParentData || column is! RenderFlex) return;
      final next = data.nextSibling;
      if (next == null) {
        last = column;
        continue;
      }
      final below = (next.parentData! as FlexParentData).offset.dy;
      under += below - data.offset.dy - last.size.height;
      break;
    }
    // Right over the ground of the next one.
    final y = under - _over - 1, ltr = _direction == TextDirection.ltr;
    context.canvas.drawRect(
      Rect.fromLTRB(
        ltr ? 0 : -_reach,
        y.floorToDouble(),
        size.width + (ltr ? _reach : 0),
        y.floorToDouble() + 1,
      ).shift(offset),
      Paint()..color = _line,
    );
  }

  Size _sizeIn(BoxConstraints constraints, ChildLayouter layout) {
    final size = layout(
      child!,
      constraints.copyWith(
        minWidth: constraints.minWidth + 2 * _side,
        maxWidth: constraints.maxWidth + 2 * _side,
        minHeight: 0,
        maxHeight: constraints.maxHeight + 2 * _over,
      ),
    );
    return constraints.constrain(
      Size(size.width - 2 * _side, size.height - 2 * _over),
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      child!.getMinIntrinsicHeight(width + 2 * _side) - 2 * _over;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      child!.getMaxIntrinsicHeight(width + 2 * _side) - 2 * _over;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _sizeIn(constraints, ChildLayoutHelper.dryLayoutChild);

  @override
  void performLayout() {
    size = _sizeIn(constraints, ChildLayoutHelper.layoutChild);
    (child!.parentData! as BoxParentData).offset = const Offset(-_side, -_over);
  }
}

/// Marks what stands in a card already: a group in it draws none of its own.
class _InCard extends InheritedWidget {
  const _InCard({this.side = 12, required super.child});

  /// The room a phone's card has at its sides, which a line under a field runs
  /// across.
  final double side;

  static bool of(BuildContext context) => sideOf(context) != null;

  static double? sideOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InCard>()?.side;

  @override
  bool updateShouldNotify(_InCard oldWidget) => side != oldWidget.side;
}

/// Marks a part of the page whose title stands on the grey, its content in cards
/// of their own.
class _OnGrey extends InheritedWidget {
  const _OnGrey({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OnGrey>() != null;

  @override
  bool updateShouldNotify(_OnGrey oldWidget) => false;
}

/// Whether a row stands in a list that keeps the room at its sides.
class _InList extends InheritedWidget {
  const _InList({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InList>() != null;

  @override
  bool updateShouldNotify(_InList oldWidget) => false;
}

/// What belongs together, in a card under its title; in a card already, under
/// the title alone.
class _Card extends StatelessWidget {
  const _Card({this.title, this.end, this.padding, required this.child});

  final String? title;
  final Widget? end;

  /// The room in it, where that is not the card's own.
  final EdgeInsets? padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => _InCard.of(context)
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            if (title case final title?) _Title(title, end: end),
            child,
          ],
        )
      : AntCard(
          title: title == null ? null : Text(title!),
          extra: end == null ? null : _quiet(context, end!),
          style: padding == null
              ? null
              : AntStyle(padding: WidgetStatePropertyAll(padding)),
          child: _InCard(child: child),
        );
}

Widget _quiet(BuildContext context, Widget child) => DefaultTextStyle.merge(
  style: context.kit.text(context).quiet,
  child: child,
);

/// A title over a part of a page, and what stands after it.
class _Title extends StatelessWidget {
  const _Title(this.title, {this.end, this.close = false});

  final String title;
  final Widget? end;

  /// Whether what comes after it stands right beside it, not at the end.
  final bool close;

  @override
  Widget build(BuildContext context) {
    final words = Semantics(
      header: true,
      child: Text(title, style: context.type.heading5),
    );
    return Row(
      spacing: 8,
      children: [
        if (close) Flexible(child: words) else Expanded(child: words),
        if (end case final end?) _quiet(context, end),
      ],
    );
  }
}

/// A line between two rows on a phone, from where their words begin.
class _Rule extends StatelessWidget {
  const _Rule({this.inset = 0});

  final double inset;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(start: inset),
    child: SizedBox(
      height: 1,
      child: ColoredBox(
        color: context.isPhone
            ? context.colors.border
            : context.colors.borderSecondary,
      ),
    ),
  );
}

/// A talk over its field.
class _TalkFrame extends StatelessWidget {
  const _TalkFrame({
    required this.talk,
    required this.field,
    this.onGrey = false,
  });

  final Widget talk, field;

  /// Whether it stands on the page itself rather than on the white of a talk.
  final bool onGrey;

  @override
  Widget build(BuildContext context) {
    final phone = context.isPhone;
    final side = phone
        ? 12.0
        : onGrey
        ? 0.0
        : 24.0;
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: talk),
        Padding(
          padding: EdgeInsets.fromLTRB(
            side,
            8,
            side,
            (phone ? 12 : 16) + MediaQuery.paddingOf(context).bottom,
          ),
          child: field,
        ),
      ],
    );
    if (!phone) return column;
    // It runs over the page's margins, on the white of a talk.
    const over = -12.0;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: over,
          right: over,
          top: over,
          bottom: 0,
          child: ColoredBox(
            color: onGrey ? context.colors.layout : context.colors.container,
            child: column,
          ),
        ),
      ],
    );
  }
}
