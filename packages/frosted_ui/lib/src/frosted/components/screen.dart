import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../parts/bleed.dart';
import '../parts/face.dart';
import '../parts/field_text.dart';
import '../parts/footer_band.dart';
import '../parts/grabber.dart';
import '../parts/measure.dart' show frostedMeasureFrom;
import '../parts/report_height.dart';
import '../parts/side_inset.dart';
import '../parts/styled.dart';
import '../theme.dart';
import 'glass.dart';
import 'icon-button/round_button.dart' show FrostedIconButtonSize;
import 'sheet.dart';
import 'top_bar.dart';

/// A page: a [topBar], the [body], and perhaps a [footer], over the theme's
/// backdrop, which stays in place while the page scrolls.
///
/// Without a [topBar] the page gets the bar that its route needs: a back
/// button, a close button on a sheet, or none on a first page.
/// `FrostedAppBar.none` leaves it out.
///
/// On a phone the content scrolls below the bar, and on a desktop the bar
/// scrolls along. The body keeps clear of the bar at the bottom, the safe area
/// and an on-screen keyboard. In a sheet the page is the content of the sheet.
///
/// ```dart
/// FrostedScaffold(topBar: const FrostedAppBar(title: Text('Spending'), caption: Text('October 2026')), body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: tiles))
/// ```
class FrostedScaffold extends StatefulWidget {
  /// A page with a [body].
  const FrostedScaffold({
    this.style,
    super.key,
    required this.body,
    this.topBar,
    this.footer,
    this.scroll = true,
    this.padding,
    this.lights = true,
    this.maxWidth,
  });

  /// The content.
  final Widget body;

  /// The bar at the top, usually a [FrostedAppBar]; null uses the one that the
  /// route needs.
  final Widget? topBar;

  /// What stays at the bottom, usually the main button of the page.
  ///
  /// On a phone it is on a bar of glass, and the page scrolls below it. Over
  /// the bar at the bottom, and on a desktop, it is on a floating panel. A
  /// single [FrostedButton] is as wide as the page on a phone, and from 600 on
  /// as wide as its label.
  final Widget? footer;

  /// Whether the page scrolls.
  final bool scroll;

  /// The space around the content; null uses the default.
  ///
  /// Use [EdgeInsets.zero] for a [body] that scrolls by itself, and put the
  /// space inside the scroll view: its scroll bar is then at the edge of the
  /// window, not beside the text. The bar and the footer keep their space.
  final EdgeInsetsGeometry? padding;

  /// Whether the theme's backdrop is behind the page; false uses its plain
  /// background.
  final bool lights;

  /// The greatest width of the content, with its padding, also for the bar and
  /// the footer; null uses the whole width.
  ///
  /// The content is in the middle of the page, beside the sidebar of a
  /// [FrostedAppShell] too. A form is easy to read at 720.
  final double? maxWidth;

  /// The padding of the bar for the [footer].
  static const EdgeInsets footerInsets = EdgeInsets.fromLTRB(
    FrostedChromeMetrics.gutter,
    FrostedChromeMetrics.actionBarTop,
    FrostedChromeMetrics.gutter,
    FrostedChromeMetrics.tabBarBottom,
  );

  /// Its style, over [FrostedComponentThemes.scaffold], for the surface round
  /// it, its text and its icons.
  final FrostedStyle? style;

  @override
  State<FrostedScaffold> createState() => _FrostedScaffoldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(FlagProperty('scroll', value: scroll, ifFalse: 'scroll: false'))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('lights', value: lights, ifFalse: 'lights: false'))
      ..add(DoubleProperty('maxWidth', maxWidth, defaultValue: null));
  }
}

class _FrostedScaffoldState extends State<FrostedScaffold> {
  /// The height of the bar with the status bar, or null before the first
  /// layout.
  double? _bar;

  /// Keeps the state of the bar when the page starts or stops to scroll or gets
  /// a footer.
  final _barKey = GlobalKey();

  void _measuredBar(double height) {
    if (height != _bar) setState(() => _bar = height);
  }

  /// The height of the footer, for which the page keeps space.
  double? _foot;

  void _measuredFoot(double height) {
    if (height != _foot) setState(() => _foot = height);
  }

  /// The bar of this page: its own, that of the route when
  /// [FrostedScaffold.topBar] is null, or none with [FrostedAppBar.none].
  Widget? _resolveBar(BuildContext context) {
    final authored = widget.topBar;
    if (authored != null) {
      return identical(authored, FrostedAppBar.none) ? null : authored;
    }
    if (RawRoutePresentation.of(context) == RawRoutePresentation.root) {
      return null;
    }
    return const FrostedAppBar();
  }

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [widget.style, FrostedTheme.of(context).components.scaffold],
    child: RawStatusBarScrollToTop(child: _buildPart(context)),
  );

  Widget _buildPart(BuildContext context) {
    final measure = widget.maxWidth;
    if (measure == null) return _page(context, EdgeInsetsDirectional.zero);
    final side = FrostedSideInset.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final past = box.maxWidth.isFinite
            ? math.max(0.0, box.maxWidth - side - measure)
            : 0.0;
        // Half on either side, in whole pixels.
        final start = (past / 2).floorToDouble();
        return _page(
          context,
          EdgeInsetsDirectional.only(start: start, end: past - start),
        );
      },
    );
  }

  /// The page, with the space [past] on both sides.
  Widget _page(BuildContext context, EdgeInsetsDirectional past) {
    final t = context.frostedTheme;
    final mq = MediaQuery.of(context);
    final register = RawRoutePresentation.of(context);
    final resolved = _resolveBar(context);
    final bar = resolved == null
        ? null
        : KeyedSubtree(key: _barKey, child: resolved);
    // A bar with a key in it is as high as the key.
    final keyed =
        register != RawRoutePresentation.root ||
        resolved is FrostedAppBar &&
            (resolved.actions.isNotEmpty || resolved.leading != null);
    if (register == RawRoutePresentation.sheet &&
        FrostedSheetShell.around(context)) {
      return _onCard(context, bar);
    }
    final footer = widget.footer;
    final shellAllowance = RawShellInsets.of(context);
    assert(
      shellAllowance == 0 || footer == null,
      'a nav root never owns the bottom edge: the shell\'s tab bar stands '
      'there; move the footer to a pushed, sheet, or shell-free page',
    );
    final wide = FrostedBreakpoints.isWide(context);
    // Where the page doesn't own the window's foot (a tab bar under it, a
    // desktop's column), the footer floats on a slab.
    final barUnder = FrostedShellFoot.barUnder(
      context,
      root: register == RawRoutePresentation.root,
    );
    final floats = footer != null && (wide || barUnder);
    // An open keyboard swallows the home-indicator region, so the footer
    // hugs it.
    final safe = (mq.viewPadding.bottom - mq.viewInsets.bottom).clamp(
      0.0,
      double.infinity,
    );
    // The page stands over a phone's keyboard, its foot with it, and the
    // backdrop runs on behind the keys. Over a tab bar the shell tells it only
    // what of the keyboard reaches past the bar.
    final lift = mq.viewInsets.bottom;
    final slabFoot = barUnder
        ? math.min(lift, FrostedChromeMetrics.tabBarBottom)
        : math.max(FrostedChromeMetrics.tabBarBottom, safe);
    final side = FrostedSideInset.of(context);
    final top = mq.padding.top;
    // The shell's allowance already spans the device inset: a max, never a
    // sum. A footer's band spans it too, and the page runs on under it, so
    // its height is the reserve; until it is measured (a page's first frame),
    // the standard band's.
    final reserve = footer == null
        ? math.max(mq.padding.bottom, shellAllowance - lift)
        : _foot ??
              (floats
                  ? FrostedChromeMetrics.slabHeight + slabFoot
                  : FrostedScaffold.footerInsets.top +
                        FrostedChromeMetrics.buttonHeight +
                        math.max(
                          FrostedScaffold.footerInsets.bottom,
                          mq.viewPadding.bottom,
                        ));
    final usual = wide ? FrostedInsets.screenWide : FrostedInsets.screen;
    final room = widget.padding?.resolve(Directionality.of(context)) ?? usual;
    // The room of the bar and the footer: the body's, but for a body that goes
    // to the edges of the window.
    final edges = room.horizontal == 0 ? usual : room;
    // A phone's bar is pinned over the page; the desktop's stands in it.
    final pinned = !wide && bar != null;
    // Until the bar is measured (a page's first frame), its room is the
    // standard bar's, its foot's hairline included, so a fresh page stands
    // where it settles rather than a pixel off for one frame.
    final barRoom = pinned
        ? (_bar ??
              top +
                  FrostedChromeMetrics.barInset * 2 +
                  math.max(
                    FrostedChromeMetrics.barControl,
                    keyed ? FrostedIconButtonSize.regular.of(context) : 0,
                  ) +
                  FrostedStrokes.regular)
        : top;
    // `.main`'s gap between the bar and the first tile: under the pinned
    // bar's room on a phone, after the bar in the column on the desktop.
    final barGap = bar == null ? 0.0 : FrostedBreakpoints.gap(context);
    final head = <Widget>[
      if (!pinned && bar != null) ...[
        if (edges == room)
          bar
        else
          Padding(
            padding: EdgeInsets.only(left: edges.left, right: edges.right),
            child: bar,
          ),
        SizedBox(height: barGap),
      ],
    ];

    // The sidebar stands at the reading start: the left, right to left the
    // right.
    final outside = past
        .add(EdgeInsetsDirectional.only(start: side))
        .resolve(Directionality.of(context));
    Widget page(Widget content) => Padding(
      padding: EdgeInsetsDirectional.only(start: side),
      child: content,
    );

    Widget pinnedBar() => Positioned(
      left: 0,
      top: 0,
      right: 0,
      child: RepaintBoundary(
        child: FrostedReportHeight(
          onHeight: _measuredBar,
          child: _FrostBar(
            top: top,
            child: page(
              Padding(
                padding: EdgeInsets.only(
                  left: edges.left,
                  right: edges.right,
                ).add(past),
                child: bar!,
              ),
            ),
          ),
        ),
      ),
    );

    final Widget content;
    if (widget.scroll) {
      content = LayoutBuilder(
        builder: (context, viewport) => MediaQuery.removePadding(
          context: context,
          removeTop: true,
          removeBottom: true,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: viewport.maxHeight),
              child: _InSight(
                view: viewport.maxHeight,
                over: barRoom,
                under: reserve,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    page(
                      // A strip run on under the gutters (the chips, the
                      // tabs) takes a tap there.
                      FrostedBleedArea(
                        // The page's content holds its cards to the page's
                        // margins; ui_core_test's keyline check reads it.
                        child: Padding(
                          padding: room
                              .copyWith(
                                top: room.top + barRoom + (pinned ? barGap : 0),
                                bottom: room.bottom + reserve,
                              )
                              .add(past),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [...head, widget.body],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    } else {
      // The page's own scrollable spends the reserve.
      content = Stack(
        children: [
          Positioned.fill(
            child: page(
              FrostedBleedArea(
                child: Padding(
                  padding: EdgeInsets.only(
                    // A body to the edges goes up to the bar, too.
                    top:
                        barRoom +
                        room.top +
                        (pinned && edges == room ? barGap : 0),
                    left: room.left,
                    right: room.right,
                  ).add(past),
                  child: MediaQuery(
                    data: mq.copyWith(
                      padding: mq.padding.copyWith(top: 0, bottom: reserve),
                      viewInsets: mq.viewInsets.copyWith(bottom: 0),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ...head,
                        Expanded(child: widget.body),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    // From 600 wide a footer's one act is as wide as its words, at the end; a
    // row of acts takes the whole width still.
    Widget foot(Widget footer) => FrostedFooterBand(
      child: MediaQuery.sizeOf(context).width < frostedMeasureFrom
          ? footer
          : Align(
              alignment: AlignmentDirectional.centerEnd,
              heightFactor: 1,
              child: footer,
            ),
    );

    // The footer stands over the page's foot on the bar's glass, as a phone's
    // bar over its head: the page passes under it, blurred, and rests a
    // margin over it (its measured height is the page's reserve).
    Widget footBand(Widget footer) => Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: RepaintBoundary(
        child: FrostedReportHeight(
          onHeight: _measuredFoot,
          child: FrostedBottomStand(
            child: FrostedFootGlass(
              padding: FrostedScaffold.footerInsets.copyWith(
                left:
                    outside.left +
                    (wide ? edges.left : FrostedScaffold.footerInsets.left),
                right:
                    outside.right +
                    (wide ? edges.right : FrostedScaffold.footerInsets.right),
                bottom: math.max(FrostedScaffold.footerInsets.bottom, safe),
              ),
              child: foot(footer),
            ),
          ),
        ),
      ),
    );

    // The footer floats on the tab bar's slab, its edges on the column's
    // (a gutter's in from the window's on a phone), the tab bar's own room
    // over the bar under it, 12 (or the system's inset) over the window's
    // foot at desktop width; the page rests a margin over it.
    Widget footSlab(Widget footer) => Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: RepaintBoundary(
        child: FrostedReportHeight(
          onHeight: _measuredFoot,
          child: FrostedBottomStand(
            child: Padding(
              padding: EdgeInsets.only(
                left:
                    outside.left +
                    (wide ? edges.left : FrostedChromeMetrics.tabBarSide),
                right:
                    outside.right +
                    (wide ? edges.right : FrostedChromeMetrics.tabBarSide),
                bottom: slabFoot,
              ),
              child: FrostedFootSlab(child: foot(footer)),
            ),
          ),
        ),
      ),
    );

    // The backdrop stands still behind the page; the page's glass reads it
    // once between them (a BackdropGroup), the bars over them read it all.
    final stage = Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(child: ColoredBox(color: t.colorScheme.background)),
        if (widget.lights) const FrostedBackdropView(),
        Padding(
          padding: EdgeInsets.only(bottom: lift),
          child: MediaQuery.removeViewInsets(
            context: context,
            removeBottom: true,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Words straight on the backdrop take the ink that reads on
                // it. The page, its bar and its footer are painted apart, so
                // that a change in one leaves what the others' glass shows.
                RepaintBoundary(
                  child: BackdropGroup(
                    child: widget.lights
                        ? FrostedPageForeground(child: content)
                        : content,
                  ),
                ),
                if (pinned) pinnedBar(),
                if (footer != null)
                  floats ? footSlab(footer) : footBand(footer),
              ],
            ),
          ),
        ),
      ],
    );

    final drawn = DefaultTextStyle(
      // What an app puts here reads Frosted's typeface.
      style: frostedMaterialBodyStyle(context.frostedTheme),
      child: stage,
    );
    // An app's outline for the page: the page, its backdrop and its bars are
    // cut to it, so a bar at a corner runs with the page's corner.
    final outline = FrostedStyleLayers(
      widget.style,
      t.components.scaffold,
    ).outline;
    if (outline == null) return drawn;
    return ClipPath(
      clipper: ShapeBorderClipper(
        shape: outline,
        textDirection: Directionality.of(context),
      ),
      child: drawn,
    );
  }

  /// The page as the content of a sheet: the handle on a phone, the bar as its
  /// header, the body and the footer. It scrolls when it is higher than the
  /// sheet.
  Widget _onCard(BuildContext context, Widget? bar) {
    final wide = FrostedBreakpoints.isWide(context);
    final room = FrostedSheetShell.padding(context);
    final inset = wide ? 0.0 : MediaQuery.paddingOf(context).bottom;
    final footer = widget.footer;
    final parts = <Widget>[
      if (!wide) const FrostedGrabber(),
      if (bar != null) ...[
        bar,
        const SizedBox(height: FrostedChromeMetrics.sheetBodyGap),
      ],
      if (widget.scroll) widget.body else Flexible(child: widget.body),
      if (footer != null) ...[
        const SizedBox(height: FrostedChromeMetrics.sheetFootGap),
        FrostedFooterBand(child: footer),
      ],
    ];
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: parts,
    );
    final pad = room.copyWith(bottom: room.bottom + inset);
    return DefaultTextStyle(
      // What an app puts here reads Frosted's typeface.
      style: frostedMaterialBodyStyle(context.frostedTheme),
      child: widget.scroll
          ? SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: pad,
              child: column,
            )
          : Padding(padding: pad, child: column),
    );
  }
}

/// The content that scrolls. What has to be visible, such as the line that is
/// typed, is moved clear of the bar and the footer.
class _InSight extends SingleChildRenderObjectWidget {
  const _InSight({
    required this.view,
    required this.over,
    required this.under,
    required super.child,
  });

  /// The height of the page, and how much of it the bar and the footer cover.
  final double view, over, under;

  @override
  _RenderInSight createRenderObject(BuildContext context) =>
      _RenderInSight(view, over, under);

  @override
  void updateRenderObject(BuildContext context, _RenderInSight renderObject) =>
      renderObject
        ..view = view
        ..over = over
        ..under = under;
}

class _RenderInSight extends RenderProxyBox implements RawPaintsNothing {
  _RenderInSight(this.view, this.over, this.under);

  double view, over, under;

  @override
  void showOnScreen({
    RenderObject? descendant,
    Rect? rect,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
  }) {
    var asked = rect ?? (descendant ?? this).paintBounds;
    if (descendant != null && descendant != this) {
      asked = MatrixUtils.transformRect(descendant.getTransformTo(this), asked);
    }
    // What is taller than the room between the two asks for itself alone.
    if (asked.height <= view - over - under) {
      asked = EdgeInsets.only(top: over, bottom: under).inflateRect(asked);
    }
    super.showOnScreen(rect: asked, duration: duration, curve: curve);
  }
}

/// The glass behind the bar of a phone and behind the status bar, with a line
/// at the bottom. The page scrolls below it.
class _FrostBar extends StatelessWidget {
  const _FrostBar({required this.top, required this.child});

  final double top;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    return FrostedGlass(
      material: FrostedMaterial.bar,
      radius: BorderRadius.zero,
      edge: frostedLitEdge(t, t.colorScheme.border),
      edges: const EdgeInsets.only(bottom: FrostedStrokes.regular),
      ring: const Color(0x00000000),
      sheen: const Color(0x00000000),
      padding: EdgeInsets.only(top: top),
      child: child,
    );
  }
}
