import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../parts/field_text.dart';
import '../parts/footer_band.dart';
import '../parts/layer.dart';
import '../parts/measure.dart';
import '../parts/mobile.dart';
import '../parts/report_height.dart';
import '../parts/side_inset.dart';
import '../theme.dart';
import 'acrylic.dart';
import 'button/button.dart' show Fluent2ActsFill;
import 'collections.dart' show Fluent2ScrollArea;
import 'field/field.dart' show Fluent2FormSection;
import 'sheet.dart';
import 'top_bar.dart';

/// A page: a top bar, the [body] and optionally a [footer], with Fluent's
/// margins. On a phone the bar stays at the top while the page scrolls; on the
/// desktop it scrolls away, and the content is at most 1120 wide.
///
/// Without a [topBar], a pushed page gets a back button and a sheet a close
/// button.
///
/// The page keeps its content above the tab bar of a [Fluent2AppShell], the
/// device's bottom inset and the keyboard.
///
/// ```dart
/// Fluent2Scaffold(topBar: const Fluent2AppBar(title: Text('Files')), body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: sections))
/// ```
class Fluent2Scaffold extends StatefulWidget {
  /// A page with [body].
  const Fluent2Scaffold({
    super.key,
    required this.body,
    this.topBar,
    this.footer,
    this.scroll = true,
    this.padding,
  });

  /// The page's content.
  final Widget body;

  /// The bar at the top, usually a [Fluent2AppBar] with a title. When null, a
  /// pushed page or a sheet still gets its back or close button;
  /// [Fluent2AppBar.none] shows no bar.
  final Widget? topBar;

  /// Shown at the bottom, above the device's inset, usually the page's main
  /// buttons.
  ///
  /// Leave it null on the first page of a tab, where the tab bar is; there, put
  /// the buttons at the end of the content.
  ///
  /// On a phone, one [Fluent2Button] is as wide as the page.
  final Widget? footer;

  /// Whether the page scrolls its [body]. Set it to false when [body] scrolls
  /// by itself, as a [ListView] does.
  final bool scroll;

  /// The space around the content; [insetsOf] when null.
  ///
  /// Use [EdgeInsets.zero] for a [body] that scrolls by itself, and put the
  /// space inside the scroll view: its scroll bar is then at the edge of the
  /// window, not beside the text. The bar and the footer keep their space.
  final EdgeInsetsGeometry? padding;

  /// The default space around a page's content.
  static EdgeInsets insetsOf(BuildContext context) =>
      Fluent2Layout.isWide(context)
      ? const EdgeInsets.fromLTRB(
          Fluent2ChromeMetrics.gutterWide,
          0,
          Fluent2ChromeMetrics.gutterWide,
          Fluent2ChromeMetrics.pageBottomWide,
        )
      : const EdgeInsets.fromLTRB(
          Fluent2ChromeMetrics.gutter,
          Fluent2Spacing.s,
          Fluent2ChromeMetrics.gutter,
          Fluent2ChromeMetrics.pageBottom,
        );

  @override
  State<Fluent2Scaffold> createState() => _Fluent2ScreenState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('scroll', value: scroll, ifFalse: 'scroll: false'))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      );
  }
}

class _Fluent2ScreenState extends State<Fluent2Scaffold> {
  double? _bar;

  // What is round the body differs with the width of the window. With a key the
  // body keeps its state, such as what somebody typed, when that changes.
  final _body = GlobalKey(debugLabel: 'body');

  void _measuredBar(double height) {
    if (height != _bar) setState(() => _bar = height);
  }

  Widget? _resolveBar(BuildContext context) {
    final authored = widget.topBar;
    if (authored != null) {
      return identical(authored, Fluent2AppBar.none) ? null : authored;
    }
    if (RawRoutePresentation.of(context) == RawRoutePresentation.root) {
      return null;
    }
    return const Fluent2AppBar();
  }

  @override
  Widget build(BuildContext context) {
    assert(
      !widget.scroll ||
          (widget.body is! ScrollView && widget.body is! Fluent2ScrollArea),
      'Fluent2Scaffold scrolls its page; a body that scrolls itself (a '
      '${widget.body.runtimeType}) takes scroll: false.',
    );
    final t = context.fluent2Theme;
    final mq = MediaQuery.of(context);
    final register = RawRoutePresentation.of(context);
    final bar = _resolveBar(context);
    if (register == RawRoutePresentation.sheet &&
        Fluent2SheetShell.around(context)) {
      return _onCard(context, bar);
    }
    final footer = widget.footer;
    final shellAllowance = RawShellInsets.of(context);
    assert(
      shellAllowance == 0 || footer == null,
      'a nav root never owns the bottom edge: the shell\'s tab bar stands '
      'there; move the footer to a pushed, sheet, or shell-free page',
    );
    final wide = Fluent2Layout.isWide(context);
    final side = Fluent2SideInset.of(context);
    final top = mq.padding.top;
    final bodyInset = footer == null ? mq.padding.bottom : 0.0;
    final reserve = math.max(bodyInset, shellAllowance);
    final direction = Directionality.of(context);
    final usual = Fluent2Scaffold.insetsOf(context);
    final room = (widget.padding ?? usual).resolve(direction);
    // The room of the bar and the footer, on the reading start and end sides:
    // the body's, but for a body that goes to the edges of the window.
    final edges = room.horizontal == 0 ? usual : room;
    final ltr = direction == TextDirection.ltr;
    final roomStart = ltr ? edges.left : edges.right;
    final roomEnd = ltr ? edges.right : edges.left;
    final pinned = !wide && bar != null;
    final barRoom = pinned
        ? (_bar ??
              top +
                  Fluent2Mobile.topBar(
                    t,
                    first: register == RawRoutePresentation.root,
                  ) +
                  1)
        : top;
    final ground = Fluent2Layer.backgroundOf(context);
    // On the desktop the bar spans the layer over the column: its ends on
    // the layer's gutters, never stopped at the column's 1120.
    final head = !pinned && bar != null
        ? Padding(
            padding: EdgeInsetsDirectional.only(
              start: side + roomStart,
              end: roomEnd,
            ),
            child: bar,
          )
        : null;

    Widget column(Widget content) {
      final inner = Padding(
        padding: EdgeInsetsDirectional.only(start: side),
        child: content,
      );
      // A body that goes to the edges of the window has them on a wide one too.
      if (!wide || (!widget.scroll && room.horizontal == 0)) return inner;
      final cap = Fluent2ChromeMetrics.pageMaxWidth + room.left + room.right;
      final gutter = Fluent2Layout.gutter(context);
      return LayoutBuilder(
        builder: (context, box) {
          // The column stops at 1120 only where that leaves the layer's end
          // clear by a gutter or more: stopped a few pixels short of the
          // gutter the head ends on, it reads as a missed edge, so it fills
          // the layer to that gutter instead. Inset at its end, the body
          // still fills its column.
          if (!box.hasBoundedWidth || box.maxWidth - cap < gutter) {
            return inner;
          }
          return Padding(
            padding: EdgeInsetsDirectional.only(end: box.maxWidth - cap),
            child: inner,
          );
        },
      );
    }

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
              child: Padding(
                padding: EdgeInsets.only(top: room.top + barRoom),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ?head,
                    column(
                      Padding(
                        padding: room.copyWith(
                          top: 0,
                          bottom: room.bottom + reserve,
                        ),
                        child: _held(widget.body),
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
      content = Padding(
        padding: EdgeInsets.only(top: barRoom + room.top),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?head,
            Expanded(
              child: column(
                Padding(
                  padding: EdgeInsets.only(left: room.left, right: room.right),
                  child: MediaQuery(
                    data: mq
                        .removeViewInsets(removeBottom: true)
                        .copyWith(
                          padding: mq.padding.copyWith(top: 0, bottom: reserve),
                        ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [Expanded(child: _held(widget.body))],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final stage = pinned
        ? Stack(
            fit: StackFit.expand,
            children: [
              content,
              Positioned(
                left: 0,
                top: 0,
                right: 0,
                child: Fluent2ReportHeight(
                  onHeight: _measuredBar,
                  child: Fluent2BarBand(
                    top: top,
                    // The look's own bar stands its ends by what they show;
                    // another bar keeps the gutter less 4.
                    child: bar is Fluent2AppBar
                        ? Padding(
                            padding: EdgeInsetsDirectional.only(start: side),
                            child: Fluent2BarGutter(
                              start: roomStart,
                              end: roomEnd,
                              child: bar,
                            ),
                          )
                        : Padding(
                            padding: EdgeInsetsDirectional.only(
                              start: side + roomStart - t.spacing.xs,
                              end: roomEnd - t.spacing.xs,
                            ),
                            child: bar,
                          ),
                  ),
                ),
              ),
            ],
          )
        : content;

    return RawStatusBarScrollToTop(
      child: ColoredBox(
        color: ground,
        child: DefaultTextStyle(
          // What an app puts here reads Fluent 2's typeface.
          style: fluent2MaterialBodyStyle(context.fluent2Theme),
          child: RawAboveKeyboard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: stage),
                if (footer != null)
                  Fluent2BottomStand(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: t.colors.neutralBackground1,
                        border: Border(
                          top: BorderSide(color: t.colors.neutralStroke2),
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          side + roomStart,
                          t.spacing.m,
                          roomEnd,
                          math.max(
                            t.spacing.m,
                            (mq.viewPadding.bottom - mq.viewInsets.bottom)
                                .clamp(0.0, double.infinity),
                          ),
                        ),
                        child: Fluent2FooterBand(
                          child: wide
                              ? _deskActs(context, footer, side: side)
                              : _acts(context, footer),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _held(Widget body) => KeyedSubtree(key: _body, child: body);

  /// Whether [body] is a form: a [Fluent2FormSection], or a column of only
  /// those and gaps.
  static bool _isForm(Widget body) => switch (body) {
    Fluent2FormSection() => true,
    Flex(:final children) =>
      children.any((child) => child is Fluent2FormSection) &&
          children.every(
            (child) => child is Fluent2FormSection || child is SizedBox,
          ),
    _ => false,
  };

  /// [footer] below 600 pixels wide, where a single button fills the width.
  static Widget _acts(BuildContext context, Widget footer) =>
      fluent2Roomy(context) ? footer : Fluent2ActsFill(child: footer);

  /// [footer] on the desktop: as wide as the form or the content above it.
  Widget _deskActs(
    BuildContext context,
    Widget footer, {
    required double side,
  }) {
    final gutter = Fluent2Layout.gutter(context);
    final form = _isForm(widget.body);
    return LayoutBuilder(
      builder: (context, box) {
        // [box] is the band less its start (side and room) and end room;
        // the column stops at 1120 from the side where the layer runs a
        // gutter or more past it.
        final room = box.maxWidth;
        final pageMax = Fluent2ChromeMetrics.pageMaxWidth;
        final column = room + side - pageMax >= gutter ? pageMax - side : room;
        final width = form ? math.min(fluent2FormMeasure, column) : column;
        return Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          child: SizedBox(width: width, child: footer),
        );
      },
    );
  }

  Widget _onCard(BuildContext context, Widget? bar) {
    final wide = Fluent2Layout.isWide(context);
    final room = Fluent2SheetShell.padding(context);
    final inset = wide ? 0.0 : MediaQuery.paddingOf(context).bottom;
    final footer = widget.footer;
    final parts = <Widget>[
      if (!wide) const Fluent2SheetHandle(),
      if (bar != null) ...[
        bar,
        const SizedBox(height: Fluent2ChromeMetrics.sheetBodyGap),
      ],
      if (widget.scroll)
        _held(widget.body)
      else
        Flexible(child: _held(widget.body)),
      if (footer != null) ...[
        const SizedBox(height: Fluent2ChromeMetrics.sheetFootGap),
        Fluent2FooterBand(child: _acts(context, footer)),
      ],
    ];
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: parts,
    );
    final pad = room.copyWith(bottom: room.bottom + inset);
    return DefaultTextStyle(
      // What an app puts here reads Fluent 2's typeface.
      style: fluent2MaterialBodyStyle(context.fluent2Theme),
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

/// The background of a phone's top bar, up to the top of the screen.
/// [Fluent2Scaffold] uses it.
class Fluent2BarBand extends StatelessWidget {
  /// The background of [child], with [top] pixels above it.
  const Fluent2BarBand({required this.top, required this.child, super.key});

  /// The height of the status bar.
  final double top;

  /// The bar.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    return Fluent2Acrylic(
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.colors.neutralStroke2)),
        ),
        child: Padding(
          padding: EdgeInsets.only(top: top),
          child: child,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('top', top));
  }
}

/// Hands the page's margins to a phone's top bar, so that its icons line up
/// with the content below. [Fluent2Scaffold] uses it.
class Fluent2BarGutter extends InheritedWidget {
  /// Hands [start] and [end] to the bar in [child].
  const Fluent2BarGutter({
    required this.start,
    required this.end,
    required super.child,
    super.key,
  });

  /// The margin at the bar's start.
  final double start;

  /// The margin at the bar's end.
  final double end;

  /// The nearest margins, or null outside a [Fluent2Scaffold]'s bar.
  static Fluent2BarGutter? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Fluent2BarGutter>();

  @override
  bool updateShouldNotify(Fluent2BarGutter oldWidget) =>
      start != oldWidget.start || end != oldWidget.end;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('start', start))
      ..add(DoubleProperty('end', end));
  }
}
