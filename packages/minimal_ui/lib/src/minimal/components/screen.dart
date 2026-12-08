import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show HitTestEntry, HitTestResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../helpers/page_measure.dart';
import '../internal/material_text.dart';
import '../theme.dart';
import 'shell_frame.dart';
import 'states.dart';
import 'top_bar.dart';
import 'route_chrome.dart';

/// Root of every Minimal screen: the background, the safe areas, a scrolling
/// body by default, and chrome the route derives ([MinimalRouteChrome]).
///
/// Top contract: the page authors its [topBar] — a [MinimalAppBar], whose
/// register the route decides — or has none. A pushed page or a sheet page
/// that authors none still gets a bare [MinimalAppBar], because its way out
/// is the route's, never the page's. The bar is docked in the layout over
/// its own permanent hairline; content scrolls below it, never under it.
///
/// Bottom contract: screen-edge chrome occupies the bottom only through this
/// widget's slots. In scroll mode the body reserves the occluded height (the
/// safe-area inset, the shell's bar, or a floating control's allowance) in
/// its scroll padding; with `scroll: false` that allowance is published to
/// the body as MediaQuery bottom padding, so an inner scrollable reserves
/// it itself. A [footer] is docked on the background over a hairline and insets
/// by the true device safe area. On a nav root the shell's bar stands at a
/// phone's foot: the [footer] docks above it and a [floating] control floats
/// above it, so a form that is itself a place (an "Add" tab) keeps its Save
/// in the footer as the same form pushed does.
///
/// In a sheet the screen is as tall as its content (up to the card's cap):
/// the card, not the screen, is the surface.
///
/// From the compact width up (a rail or a sidebar beside the page, a
/// pointer at hand), a [footer] follows the page's content: it stands under
/// the body's last line in the page's column, over its own hairline, so
/// Save stays by the fields it saves rather than a window's height under
/// them; once the content is taller than the pane, it docks at the pane's
/// foot and the content scrolls above it. On a phone it docks as above.
///
/// On a wide window [maxWidth] holds the page to a measure in the middle
/// of its pane: the body, the [topBar]'s title and actions and the
/// [footer]'s content stand in one column, so an action never sits a
/// window's width from what it acts on, and a toast, centred on the pane,
/// stands on that column. [MinimalLayout.contentWidth] is Minimal's measure.
///
/// ```dart
/// MinimalScaffold(topBar: MinimalAppBar(title: 'Today', subtitle: 'Fri 28 Aug'), padding: EdgeInsets.zero, body: Column(children: rows))
/// ```
class MinimalScaffold extends StatelessWidget {
  /// A page around [body].
  const MinimalScaffold({
    super.key,
    required this.body,
    this.topBar,
    this.footer,
    this.floating,
    this.scroll = true,
    this.padding,
    this.fullBleed = false,
    this.maxWidth,
  }) : assert(
         footer == null || floating == null,
         'footer and floating both claim the bottom edge — pick one',
       );

  /// The page's content.
  final Widget body;

  /// The widest the page's column grows, its padding included: the body,
  /// the [topBar]'s title and actions and the [footer]'s content stand in
  /// it, centred in the pane; the bar's and the footer's hairlines still
  /// span the page. Null spans the page's whole width.
  final double? maxWidth;

  /// Usually a [MinimalAppBar]. Unset, a root has no bar and a pushed or
  /// sheet page gets the bare derived one.
  final Widget? topBar;

  /// Docked above the bottom edge on a phone (a sticky action, a
  /// [MinimalActionBar]); from the compact width up it follows the content
  /// and docks only when the content fills the pane. Gets the gutter and
  /// the footer's own hairline.
  final Widget? footer;

  /// A control floating over the body's bottom-trailing corner, the gutter
  /// in from the edge and [MinimalChromeMetrics.floatingGap] above the safe
  /// area (on a nav root, above the shell's bar). Content scrolls beneath it;
  /// the body reserves
  /// [MinimalChromeMetrics.floatingAllowance] for it.
  final Widget? floating;

  /// Wrap the body in a scroll view with [padding].
  final bool scroll;

  /// The body padding in scroll mode; [MinimalInsets.screen] by default. A
  /// list whose rows run edge to edge passes `EdgeInsets.zero`.
  final EdgeInsetsGeometry? padding;

  /// The body owns the top edge and runs behind the status bar (a hero, a
  /// canvas). A bar over it docks under the status bar as usual, and the
  /// body reads the occluded height as MediaQuery top padding.
  final bool fullBleed;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final mq = MediaQuery.of(context);
    final register = MinimalRouteChrome.of(context);
    final footer = this.footer;
    final bar =
        topBar ??
        (register == MinimalRouteChrome.root ? null : const MinimalAppBar());

    // The shell paints the nav bar itself over a nav root's foot and asks
    // the root to reserve its height through MinimalShellInsets: a footer
    // docks above it, a floating control floats above it. The allowance is
    // measured from the display edge, so it spans the device inset.
    final shellAllowance = MinimalShellInsets.of(context);
    final foot = math.max(mq.padding.bottom, shellAllowance);

    final inSheet = register == MinimalRouteChrome.sheet;
    final scrolled =
        scroll && !(body is MinimalLoadingState || body is MinimalErrorState);
    // From the compact width up the footer follows the content (see the
    // class doc): a column that shrinks to the body and then the footer,
    // the body's scroll view taking no more than the pane leaves it.
    final follows =
        footer != null &&
        !inSheet &&
        !fullBleed &&
        scrolled &&
        !MinimalLayout.isCompact(context);
    // Kept clear of toasts (ui_core's RawToasterKeepClear), so a toast
    // shown over the page never covers its act.
    final Widget? footerBar;
    if (footer == null) {
      footerBar = null;
    } else if (inSheet) {
      // The card's own footer: the hairline inset to the card's padding,
      // exactly as a [MinimalBottomSheet] draws it.
      footerBar = RawToasterKeepClear(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            MinimalChromeMetrics.sheetPad,
            0,
            MinimalChromeMetrics.sheetPad,
            MinimalSpacing.s12,
          ),
          child: Container(
            padding: const EdgeInsets.only(top: MinimalSpacing.s12),
            decoration: BoxDecoration(border: Border(top: t.rule)),
            child: footer,
          ),
        ),
      );
    } else if (follows) {
      // Under the body, its hairline the column's width as the sheet's is
      // the card's: the page's ground under it, nothing docked.
      footerBar = RawToasterKeepClear(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            MinimalChromeMetrics.gutter,
            0,
            MinimalChromeMetrics.gutter,
            MinimalSpacing.s12 +
                math.max(
                  (mq.viewPadding.bottom - mq.viewInsets.bottom).clamp(
                    0.0,
                    double.infinity,
                  ),
                  shellAllowance,
                ),
          ),
          child: MinimalPageMeasure.hold(
            Container(
              padding: const EdgeInsets.only(top: MinimalSpacing.s12),
              decoration: BoxDecoration(border: Border(top: t.rule)),
              child: footer,
            ),
            maxWidth: maxWidth,
            inset: 2 * MinimalChromeMetrics.gutter,
          ),
        ),
      );
    } else {
      footerBar = RawToasterKeepClear(
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            MinimalChromeMetrics.gutter,
            MinimalSpacing.s12,
            MinimalChromeMetrics.gutter,
            MinimalSpacing.s12,
          ),
          decoration: BoxDecoration(
            color: t.background,
            border: Border(top: t.rule),
          ),
          child: Padding(
            // The true device inset, less whatever an open keyboard already
            // covers; on a nav root, the shell's bar under it.
            padding: EdgeInsets.only(
              bottom: math.max(
                (mq.viewPadding.bottom - mq.viewInsets.bottom).clamp(
                  0.0,
                  double.infinity,
                ),
                shellAllowance,
              ),
            ),
            child: MinimalPageMeasure.hold(
              footer,
              maxWidth: maxWidth,
              inset: 2 * MinimalChromeMetrics.gutter,
            ),
          ),
        ),
      );
    }

    if (inSheet && !fullBleed) {
      return _SheetScreen(
        bar: bar,
        scroll: scroll,
        padding: (padding ?? _sheetPadding).resolve(Directionality.of(context)),
        footer: footerBar,
        body: body,
      );
    }

    // Ambient inset reaches the body only when no footer consumes it. The
    // shell's allowance and a floating control's are measured from the
    // display edge and already span the device inset, so they REPLACE the
    // ambient inset rather than stacking on it.
    // A footer consumes both: it stands over the shell's bar itself.
    final bodyInset = footer == null ? mq.padding.bottom : 0.0;
    final floatAllowance = floating != null
        ? foot + MinimalChromeMetrics.floatingAllowance
        : footer != null
        ? 0.0
        : shellAllowance;
    final bottomReserve = math.max(bodyInset, floatAllowance);

    final barHeight = bar == null ? 0.0 : MinimalChromeMetrics.barHeight;
    final basePad = (padding ?? MinimalInsets.screen).resolve(
      Directionality.of(context),
    );
    final measured = MinimalPageMeasure.hold(
      body,
      maxWidth: maxWidth,
      inset: scrolled ? basePad.horizontal : 0,
    );
    final pageBody = fullBleed
        ? MediaQuery(
            data: mq.copyWith(
              padding: mq.padding.copyWith(top: mq.padding.top + barHeight),
            ),
            child: measured,
          )
        : measured;
    // A loading or error state that IS the page has nothing to scroll: it
    // takes the height under the bar, so it stands in the middle of the
    // glass rather than at the top of an unbounded scroll view.
    final Widget content;
    if (scrolled) {
      content = MediaQuery.removePadding(
        context: context,
        removeBottom: true,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: basePad.copyWith(bottom: basePad.bottom + bottomReserve),
          child: pageBody,
        ),
      );
    } else {
      content = Padding(
        // Whatever the reserve is not already published below as the
        // allowance an inner scrollable consumes itself.
        padding: EdgeInsets.only(bottom: bottomReserve - floatAllowance),
        child: MediaQuery(
          data: mq.copyWith(
            padding: mq.padding.copyWith(bottom: floatAllowance),
          ),
          child: pageBody,
        ),
      );
    }

    // The page under its bar is one keyline region: what stands on it
    // starts on the gutter and ends on it (ui_core's keyline check).
    final region = content;

    final Widget frame;
    if (fullBleed) {
      frame = Stack(
        children: [
          Positioned.fill(child: region),
          if (bar != null)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ColoredBox(
                color: t.background,
                child: Padding(
                  padding: EdgeInsets.only(top: mq.padding.top),
                  child: bar,
                ),
              ),
            ),
        ],
      );
    } else {
      frame = SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?bar,
            // Following, the body takes what it needs up to what the pane
            // leaves the footer under it.
            if (follows) ...[
              Flexible(child: region),
              ?footerBar,
            ] else
              Expanded(child: region),
          ],
        ),
      );
    }

    final page = _PageFrame(
      color: t.background,
      child: DefaultTextStyle(
        style: minimalMaterialBody(t),
        child: Stack(
          children: [
            Positioned.fill(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: frame),
                  if (!follows) ?footerBar,
                ],
              ),
            ),
            if (floating != null)
              PositionedDirectional(
                end: MinimalChromeMetrics.gutter,
                bottom: foot + MinimalChromeMetrics.floatingGap,
                child: floating!,
              ),
          ],
        ),
      ),
    );
    final measure = maxWidth;
    return measure == null
        ? page
        : MinimalPageMeasure(maxWidth: measure, child: page);
  }

  static const EdgeInsets _sheetPadding = EdgeInsets.fromLTRB(
    MinimalChromeMetrics.sheetPad,
    MinimalSpacing.s4,
    MinimalChromeMetrics.sheetPad,
    MinimalChromeMetrics.sheetPad,
  );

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
      )
      ..add(FlagProperty('fullBleed', value: fullBleed, ifTrue: 'fullBleed'))
      ..add(DoubleProperty('maxWidth', maxWidth, defaultValue: null));
  }
}

/// What Material's Scaffold gave a Minimal page: the background under it, the
/// page laid out above an open keyboard (which the page then reads as no
/// inset), a tap on the status bar on iOS and macOS scrolling the page's
/// primary scroll view to its top, and a [ScrollNotificationObserver] for
/// what reads its scrolling.
class _PageFrame extends StatefulWidget {
  const _PageFrame({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  State<_PageFrame> createState() => _PageFrameState();
}

class _PageFrameState extends State<_PageFrame> with WidgetsBindingObserver {
  // The status bar's strip, hit-tested at the screen's origin so only the
  // page in front takes the tap, as Material's Scaffold does.
  final GlobalKey _statusBar = GlobalKey();

  bool get _onApple => switch (RawPlatformScope.of(context)) {
    TargetPlatform.iOS || TargetPlatform.macOS => true,
    _ => false,
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void handleStatusBarTap() {
    super.handleStatusBarTap();
    final controller = PrimaryScrollController.maybeOf(context);
    if (_onApple && controller != null && controller.hasClients && _inFront()) {
      controller.animateTo(
        0,
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeOutCirc,
      );
    }
  }

  bool _inFront() {
    final strip = _statusBar.currentContext?.findRenderObject();
    if (strip == null) return false;
    final result = HitTestResult();
    WidgetsBinding.instance.hitTestInView(
      result,
      Offset.zero,
      View.of(context).viewId,
    );
    return result.path.any((HitTestEntry entry) => entry.target == strip);
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    Widget page = Padding(
      padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
      child: MediaQuery.removeViewInsets(
        context: context,
        removeBottom: true,
        child: widget.child,
      ),
    );
    if (_onApple) {
      page = Stack(
        children: [
          Positioned.fill(child: page),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: mq.padding.top,
            child: MetaData(
              key: _statusBar,
              behavior: HitTestBehavior.translucent,
              child: const SizedBox.expand(),
            ),
          ),
        ],
      );
    }
    return ScrollNotificationObserver(
      child: ColoredBox(color: widget.color, child: page),
    );
  }
}

/// A screen standing in a sheet card: the header, the body and the footer
/// stacked as tall as they are, the body scrolling once the card reaches
/// its cap. The card is the surface, so the screen paints no background.
class _SheetScreen extends StatelessWidget {
  const _SheetScreen({
    required this.bar,
    required this.scroll,
    required this.padding,
    required this.footer,
    required this.body,
  });

  final Widget? bar;
  final bool scroll;
  final EdgeInsets padding;
  final Widget? footer;
  final Widget body;

  @override
  Widget build(BuildContext context) => DefaultTextStyle(
    style: minimalMaterialBody(context.minimalTheme),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (bar != null) ...[
          const SizedBox.square(dimension: MinimalSpacing.s4),
          bar!,
        ],
        Flexible(
          child: scroll
              ? SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: padding,
                  child: body,
                )
              : Padding(padding: padding, child: body),
        ),
        ?footer,
      ],
    ),
  );
}
