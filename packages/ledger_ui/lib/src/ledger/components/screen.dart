import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../parts/bar_slot.dart';
import '../parts/footer_band.dart';
import '../parts/grabber.dart';
import '../parts/side_inset.dart';
import '../theme.dart';
import 'sheet.dart';
import 'top_bar.dart';
import '../parts/rules.dart';

/// A page: its app bar, its [body] and buttons at its bottom.
///
/// The body scrolls by itself, inside the page's margins. Buttons in [footer]
/// can't be on a page with a tab bar.
///
/// ```dart
/// LedgerScreen(topBar: const LedgerTopBar(title: Text('Goals'), meta: Text('Wednesday, October 28')), body: goals)
/// ```
///
/// ```dart
/// LedgerScreen.form(topBar: const LedgerTopBar(title: Text('New entry')), footer: save, body: form)
/// ```
class LedgerScreen extends StatelessWidget {
  /// A page showing [body].
  const LedgerScreen({
    super.key,
    required this.body,
    this.topBar,
    this.footer,
    this.scrollable = true,
    this.padding,
    this.backdrop,
  }) : _form = false;

  /// A page with a form or the details of one thing, at most
  /// [LedgerLayout.formMeasure] wide.
  const LedgerScreen.form({
    super.key,
    required this.body,
    this.topBar,
    this.footer,
    this.scrollable = true,
    this.padding,
    this.backdrop,
  }) : _form = true;

  final bool _form;

  /// What the page shows.
  final Widget body;

  /// The app bar; null shows a [LedgerTopBar] without a title,
  /// [LedgerTopBar.none] none.
  final Widget? topBar;

  /// The buttons at the bottom, on a page without a tab bar.
  final Widget? footer;

  /// Whether the page scrolls the body; false if the body scrolls by itself.
  final bool scrollable;

  /// The space around the body; null takes the page's margins.
  ///
  /// Use [EdgeInsets.zero] for a [body] that scrolls by itself, and put the
  /// space inside the scroll view: its scroll bar is then at the edge of the
  /// window, not beside the text. The bar and the footer keep their space.
  final EdgeInsetsGeometry? padding;

  /// What is behind the body, such as a [LedgerWatermark].
  final Widget? backdrop;

  /// The space around the buttons in [footer].
  static const EdgeInsets footerInsets = EdgeInsets.fromLTRB(
    LedgerChromeMetrics.gutter,
    LedgerChromeMetrics.footerTop,
    LedgerChromeMetrics.gutter,
    LedgerChromeMetrics.footerFoot,
  );

  /// The space above a form on a phone.
  static const double _formTop = 24;

  Widget? _resolveBar(BuildContext context) {
    final authored = topBar;
    if (authored != null) {
      return identical(authored, LedgerTopBar.none) ? null : authored;
    }
    return const LedgerTopBar();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('scrollable', value: scrollable, ifTrue: 'scrollable'))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final mq = MediaQuery.of(context);
    final register = RawRoutePresentation.of(context);
    final bar = _resolveBar(context);
    if (register == RawRoutePresentation.sheet &&
        LedgerSheetShell.around(context)) {
      return _onCard(context, bar);
    }
    final shellAllowance = RawShellInsets.of(context);
    assert(
      shellAllowance == 0 || footer == null,
      'a nav root never owns the bottom edge: the shell\'s tab bar stands '
      'there; move the footer to a pushed, sheet, or shell-free page',
    );
    final wide = LedgerLayout.isWide(context);
    final side = LedgerSideInset.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final pushed = register != RawRoutePresentation.root;
    // The strip stands over the page on a phone; the page starts under it.
    // Beside a side bar or a rail (a tablet's) the masthead heads the page
    // instead: the side bar carries the wordmark and the owner.
    final strip = !wide && bar != null && !LedgerSideInset.besideOf(context);
    final top = mq.padding.top + (strip ? LedgerChromeMetrics.topBarHeight : 0);
    // The shell's allowance already spans the device inset, as does the
    // footer's band: a max, never a sum.
    final bodyInset = footer == null ? mq.padding.bottom : 0.0;
    final reserve = math.max(bodyInset, shellAllowance);
    final usual = wide
        ? LedgerInsets.screenWide
        : pushed
        ? LedgerInsets.screenPushed
        : LedgerInsets.screen;
    final room = padding?.resolve(Directionality.of(context)) ?? usual;
    // The room of the bar and the footer: the body's, but for a body that goes
    // to the edges of the window.
    final edges = room.horizontal == 0 ? usual : room;
    Widget? masthead = bar == null
        ? null
        : LedgerBarSlotScope(slot: LedgerBarSlot.masthead, child: bar);
    if (masthead != null && edges != room) {
      masthead = Padding(
        padding: EdgeInsets.only(left: edges.left, right: edges.right),
        child: masthead,
      );
    }
    // A phone's first section stands 28 under the masthead (a pushed page
    // has none, and starts 28 under its bar), a form's column 24
    // (`.form-col`); a page with no head starts at its top.
    final firstGap = !wide && masthead != null
        ? SizedBox(
            height: _form ? _formTop : LedgerChromeMetrics.firstSectionGap,
          )
        : null;
    final column = _form ? LedgerLayout.formColumn(body) : body;
    Widget page(Widget content) => Padding(
      padding: EdgeInsetsDirectional.only(start: side),
      child: content,
    );
    // On a phone the page scrolls under the strip's band, not behind it: the
    // strip is opaque paper, and a field brought into view (focused after a
    // form's check) stands under it rather than behind it.
    final under = scrollable && strip ? top : 0.0;
    final Widget content;
    if (scrollable) {
      content = MediaQuery.removePadding(
        context: context,
        removeTop: true,
        removeBottom: true,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: page(
            Stack(
              children: [
                if (backdrop != null)
                  Positioned(
                    left: 0,
                    top: top - under,
                    right: 0,
                    bottom: 0,
                    child: ClipRect(child: backdrop),
                  ),
                // The page for the keyline check: its masthead and its
                // sections on the gutter.
                Padding(
                  padding: room.copyWith(
                    top: room.top + top - under,
                    bottom: room.bottom + reserve,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [?masthead, ?firstGap, column],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } else {
      // The page's own scrollable spends the reserve.
      content = page(
        Padding(
          padding: EdgeInsets.only(
            top: top + room.top,
            left: room.left,
            right: room.right,
          ),
          child: MediaQuery(
            data: mq
                .removeViewInsets(removeBottom: true)
                .copyWith(
                  padding: mq.padding.copyWith(top: 0, bottom: reserve),
                ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ?masthead,
                ?firstGap,
                Expanded(child: column),
              ],
            ),
          ),
        ),
      );
    }
    // The paper's grain and the margin rule ([LedgerThemeData.marks]) lie
    // under the page, still as the page scrolls over them: the margin rule
    // stands in the start gutter, clear of the column.
    final paper = t.marks.paper, rules = t.marks.rules;
    final start = rtl ? edges.right : edges.left;
    return RawStatusBarScrollToTop(
      child: ColoredBox(
        color: t.background,
        child: CustomPaint(
          painter: LedgerPaperPainter.draws(paper, rules)
              ? LedgerPaperPainter(
                  grain: paper.grain,
                  color: t.hairline,
                  margin: rules.margin
                      ? side + math.max(_marginLeast, start - _marginClear)
                      : null,
                  marginColor: t.danger.withValues(alpha: _marginInk),
                  rtl: rtl,
                )
              : null,
          child: RawAboveKeyboard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(top: under, child: content),
                      if (strip)
                        Positioned(
                          left: 0,
                          top: 0,
                          right: 0,
                          child: LedgerBarSlotScope(
                            slot: LedgerBarSlot.strip,
                            child: bar,
                          ),
                        ),
                    ],
                  ),
                ),
                if (footer != null)
                  LedgerBottomStand(
                    // The band's acts stand 16 under its hairline (a Container
                    // insets by the hairline, as CSS's border does).
                    child: Container(
                      decoration: BoxDecoration(
                        color: t.background,
                        border: Border(top: BorderSide(color: t.hairline)),
                      ),
                      // Its sides are the page's, so its acts stand on the
                      // column's edges (a page's own padding included).
                      padding: footerInsets.copyWith(
                        left: (rtl ? 0 : side) + edges.left,
                        right: (rtl ? side : 0) + edges.right,
                        bottom: math.max(
                          footerInsets.bottom,
                          // An open keyboard swallows the home-indicator
                          // region, so the footer hugs it.
                          (mq.viewPadding.bottom - mq.viewInsets.bottom).clamp(
                            0.0,
                            double.infinity,
                          ),
                        ),
                      ),
                      // A form's acts stand on its column's measure, as its
                      // fields do.
                      child: _form
                          ? LedgerLayout.formColumn(
                              LedgerFooterBand(child: footer!),
                            )
                          : LedgerFooterBand(child: footer!),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // The margin rule: 10 clear of the column's start, at least 6 in from
  // the page's edge, in the vermilion at .45.
  static const double _marginClear = 10;
  static const double _marginLeast = 6;
  static const double _marginInk = .45;

  /// The page inside a sheet.
  Widget _onCard(BuildContext context, Widget? bar) {
    final wide = LedgerLayout.isWide(context);
    final room = LedgerSheetShell.padding(context);
    final inset = wide ? 0.0 : MediaQuery.paddingOf(context).bottom;
    final parts = <Widget>[
      if (!wide) const LedgerGrabber(),
      if (bar != null) ...[
        bar,
        const SizedBox(height: LedgerChromeMetrics.sheetBodyTop),
      ],
      if (scrollable) body else Flexible(child: body),
      if (footer != null) ...[
        const SizedBox(height: LedgerChromeMetrics.sheetFootTop),
        LedgerFooterBand(child: footer!),
      ],
    ];
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: parts,
    );
    final pad = room.copyWith(bottom: room.bottom + inset);
    return scrollable
        ? SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: pad,
            child: column,
          )
        : Padding(padding: pad, child: column);
  }
}
