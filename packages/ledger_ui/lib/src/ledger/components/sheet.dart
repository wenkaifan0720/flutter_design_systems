import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../chrome_metrics.dart';
import '../parts/cap_center.dart';
import '../parts/corners.dart';
import '../parts/even_acts.dart';
import '../parts/grabber.dart';
import '../parts/narrow.dart';
import '../parts/pixel_center.dart';
import '../parts/presence.dart';
import '../theme.dart';
import 'host.dart';
import 'icon-button/icon_button.dart';
import '../parts/content.dart';

import '../parts/end_glyph.dart';
import '../style.dart';
import '../parts/styled.dart';

/// The title of a sheet, with its close button.
///
/// ```dart
/// LedgerSheetHead(title: Text('Category'), close: LedgerIconButton.outlined(Icon(LucideIcons.x), semanticLabel: 'Close', size: LedgerIconButtonSize.small, onPressed: () {}))
/// ```
class LedgerSheetHead extends StatelessWidget {
  /// A title bar with [title].
  const LedgerSheetHead({
    required this.title,
    this.close,
    this.leading,
    this.actions = const [],
    this.style,
    super.key,
  });

  /// The title.
  final Widget title;

  /// What is before the title.
  final Widget? leading;

  /// The close button at the end.
  final Widget? close;

  /// Buttons before the close button.
  final List<Widget> actions;

  /// Its style, over [LedgerComponentThemes.sheet].
  ///
  /// Doesn't use `overlayColor`, `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ledgerSlotProperty('title', title));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final wide = LedgerLayout.isWide(context);
    final so = LedgerStyleOf([style, t.components.sheet], const {});
    // The ink rule stands 12 under the title, outside that room (a
    // Container insets by the rule, as CSS's border does).
    return Container(
      constraints: so.sized(const BoxConstraints()),
      decoration: BoxDecoration(
        color: so.backgroundColor,
        borderRadius: ledgerGivesCorners(so)
            ? ledgerRadius(t, so, RawCorner.none)
            : null,
        border: Border(
          bottom: so.side ?? BorderSide(color: so.sideColor ?? t.headRule),
        ),
      ),
      padding:
          so.padding(Directionality.of(context)) ??
          EdgeInsets.only(
            top: wide
                ? LedgerChromeMetrics.sheetHeadTopWide
                : LedgerChromeMetrics.sheetHeadTop,
            bottom: LedgerChromeMetrics.sheetHeadFoot,
          ),
      child: Row(
        spacing: LedgerChromeMetrics.sheetHeadGap,
        children: [
          ?leading,
          Expanded(
            child: Semantics(
              header: true,
              child: ledgerCapCenter(
                t.sheetTitle,
                ledgerText(title, style: so.textStyleOver(t.sheetTitle)),
              ),
            ),
          ),
          ...actions,
          // On the column's end, as every part of the card: its whole target
          // inside the head, so a tap reaches all of it.
          ?close,
        ],
      ),
    );
  }
}

/// A sheet drawn in place: a bottom sheet on a phone, a dialog from 1024 wide.
///
/// [LedgerSheet.show] shows one over the page. It scrolls when its content
/// doesn't fit.
///
/// ```dart
/// LedgerSheetShell(title: Text('Add money'), foot: [LedgerButton.filled(Text('Confirm'), onPressed: add)], children: [amount, from])
/// ```
class LedgerSheetShell extends StatelessWidget {
  /// A sheet with [title] and [children].
  const LedgerSheetShell({
    required this.title,
    required this.children,
    this.foot = const [],
    this.showClose = true,
    this.onClose,
    this.closeKey,
    this.useSafeArea = false,
    this.style,
    super.key,
  });

  /// The title.
  final Widget title;

  /// The content.
  final List<Widget> children;

  /// The buttons at the bottom: one is as wide as the sheet, two share its
  /// width.
  final List<Widget> foot;

  /// Whether there is a close button.
  final bool showClose;

  /// Called by the close button; null closes the sheet.
  final VoidCallback? onClose;

  /// The key of the close button.
  final Key? closeKey;

  /// Whether to keep clear of a phone's home indicator.
  final bool useSafeArea;

  /// Whether [context] is inside a sheet.
  static bool around(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_OnCard>() != null;

  /// The padding of a sheet.
  static EdgeInsets padding(BuildContext context) =>
      LedgerLayout.isWide(context)
      ? const EdgeInsets.fromLTRB(
          LedgerChromeMetrics.dialogPad,
          0,
          LedgerChromeMetrics.dialogPad,
          LedgerChromeMetrics.dialogPad,
        )
      : const EdgeInsets.fromLTRB(
          LedgerChromeMetrics.gutter,
          0,
          LedgerChromeMetrics.gutter,
          LedgerChromeMetrics.sheetFoot,
        );

  /// A row of buttons, laid out as at the bottom of a sheet.
  static Widget footOf(List<Widget> acts) => LedgerCardActsScope(
    child: Builder(
      builder: (context) {
        final row = LedgerEvenActs(
          gap: LedgerChromeMetrics.buttonRowGap,
          children: acts,
        );
        if (MediaQuery.widthOf(context) < LedgerLayout.measuredFrom) {
          return row;
        }
        return Align(
          alignment: AlignmentDirectional.centerEnd,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth:
                  acts.length * LedgerLayout.fieldMeasure +
                  (acts.length - 1) * LedgerChromeMetrics.buttonRowGap,
            ),
            child: row,
          ),
        );
      },
    ),
  );

  /// Its style, over [LedgerComponentThemes.sheet].
  ///
  /// Doesn't use `textStyle` and `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('title', title))
      ..add(FlagProperty('showClose', value: showClose, ifTrue: 'showClose'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onClose', onClose))
      ..add(DiagnosticsProperty<Key>('closeKey', closeKey, defaultValue: null))
      ..add(
        FlagProperty('useSafeArea', value: useSafeArea, ifTrue: 'useSafeArea'),
      );
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = LedgerLayout.isWide(context);
    final inset = useSafeArea && !wide
        ? MediaQuery.paddingOf(context).bottom
        : 0.0;
    final so = LedgerStyleOf([
      style,
      context.ledgerTheme.components.sheet,
    ], const {});
    final pad = so.padding(Directionality.of(context)) ?? padding(context);
    return LedgerSheetCard(
      style: style,
      child: SingleChildScrollView(
        padding: pad.copyWith(bottom: pad.bottom + inset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!wide) const LedgerGrabber(),
            LedgerSheetHead(
              title: title,
              close: showClose
                  ? LedgerIconButton.outlined(
                      const LedgerRoleGlyph(RawGlyph.close, LucideIcons.x),
                      key: closeKey,
                      semanticLabel: RawWidgetsLocalizations.of(context)
                          .closeButtonLabel,
                      size: LedgerIconButtonSize.small,
                      tapAlignment: AlignmentDirectional.centerEnd,
                      onPressed:
                          onClose ?? () => Navigator.of(context).maybePop(),
                    )
                  : null,
            ),
            const SizedBox(height: LedgerChromeMetrics.sheetBodyTop),
            ...children,
            if (foot.isNotEmpty) ...[
              const SizedBox(height: LedgerChromeMetrics.sheetFootTop),
              footOf(foot),
            ],
          ],
        ),
      ),
    );
  }
}

/// The background of a sheet, without a title or padding.
class LedgerSheetCard extends StatelessWidget {
  /// The background of a sheet around [child].
  const LedgerSheetCard({required this.child, this.style, super.key});

  /// What is on it.
  final Widget child;

  /// Its style, over [LedgerComponentThemes.sheet].
  ///
  /// Doesn't use `padding`, `textStyle` and `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final wide = LedgerLayout.isWide(context);
    final so = LedgerStyleOf([style, t.components.sheet], const {});
    final large = ledgerStep(t, RawCorner.large);
    final radius = !ledgerGivesCorners(so)
        ? (wide ? large : BorderRadius.vertical(top: large.topLeft))
        : ledgerRadiusOf(
            t,
            so,
            wide
                ? const RawCorners.all(RawCorner.large)
                : const RawCorners.only(
                    topStart: RawCorner.large,
                    topEnd: RawCorner.large,
                  ),
            bottom: wide,
          );
    final paper = so.paper(
      RawBoxDecoration(
        color: t.surface,
        borderRadius: radius,
        boxShadow: wide ? t.dialogShadow : t.sheetShadow,
      ),
    );
    return so.bounded(
      DecoratedBox(
        decoration: paper,
        child: ClipRRect(
          borderRadius: paper.borderRadius ?? BorderRadius.zero,
          child: _OnCard(child: child),
        ),
      ),
    );
  }
}

/// Marks what is inside a sheet, for [LedgerSheetShell.around].
class _OnCard extends InheritedWidget {
  const _OnCard({required super.child});

  @override
  bool updateShouldNotify(_OnCard oldWidget) => false;
}

/// Shows a sheet over the page: a bottom sheet on a phone, a dialog from 1024
/// wide.
///
/// ```dart
/// final picked = await LedgerSheet.show<String>(context, title: 'Category', builder: (context) => [options]);
/// ```
abstract final class LedgerSheet {
  /// The times and curves of the theme for an animation of your own. Ledger's
  /// own sheets don't use them.
  static AnimationStyle motionOf(BuildContext context) {
    if (LedgerMotion.isReduced(context)) return AnimationStyle.noAnimation;
    final motion = LedgerTheme.of(context).motion;
    return AnimationStyle(
      duration: motion.slowDuration,
      curve: Curves.easeOutCubic,
      reverseDuration: motion.baseDuration,
      reverseCurve: Curves.easeInCubic,
    );
  }

  /// The greatest height of a sheet.
  static double maxHeight(BuildContext context) {
    final screen = MediaQuery.heightOf(context);
    return screen *
        (LedgerLayout.isWide(context)
            ? LedgerChromeMetrics.dialogMaxShare
            : LedgerChromeMetrics.sheetMaxShare);
  }

  /// The width of a dialog, narrower for one that only asks something.
  static double dialogWidth({bool confirm = false}) => confirm
      ? LedgerChromeMetrics.dialogNarrow
      : LedgerChromeMetrics.dialogWidth;

  /// Shows a sheet with [title], the content of [builder] and the buttons of
  /// [foot].
  ///
  /// [confirm] is for a question: its dialog is narrower. The result is what
  /// the sheet is popped with, or null when it is dismissed.
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required List<Widget> Function(BuildContext context) builder,
    List<Widget> Function(BuildContext context)? foot,
    bool close = true,
    bool confirm = false,
  }) => _showSheet(
    context,
    title: title,
    confirm: confirm,
    builder: (sheetContext) => LedgerSheetShell(
      title: Text(title),
      showClose: close,
      useSafeArea: true,
      foot: foot?.call(sheetContext) ?? const [],
      children: builder(sheetContext),
    ),
  );

  static Future<T?> _showSheet<T>(
    BuildContext context, {
    required String title,
    required WidgetBuilder builder,
    bool confirm = false,
  }) {
    final t = context.ledgerTheme;
    final navigator = LedgerHost.navigatorOf(context);
    // As showModalBottomSheet does: the caller's themes ride along.
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    final most = maxHeight(context);
    Widget shell(BuildContext sheetContext) => RawRoutePresentationScope(
      presentation: RawRoutePresentation.sheet,
      child: builder(sheetContext),
    );
    if (LedgerLayout.isWide(context)) {
      return navigator.push(
        RawModalDialogRoute<T>(
          barrierDismissible: true,
          barrierColor: t.overlay,
          semanticLabel: title,
          builder: (sheetContext, details) => themes.wrap(
            FadeTransition(
              opacity: details.animation.drive(ledgerPresence),
              child: RawAboveKeyboard(
                child: Builder(
                  builder: (sheetContext) => LedgerPixelCenter(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: dialogWidth(confirm: confirm),
                        maxHeight: most,
                      ),
                      child: shell(sheetContext),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return navigator.push(
      RawBottomSheetRoute<T>(
        // Over the navigation bar, as on every phone.
        coversNavigationBar: true,
        barrierColor: t.overlay,
        semanticLabel: title,
        // The keyboard rides outside the card (ui_core stands the sheet on
        // it): the card keeps its geometry and simply sits higher.
        builder: (sheetContext, details) =>
            themes.wrap(_SheetMeasure(most: most, child: shell(sheetContext))),
      ),
    );
  }

  /// The route of a [LedgerSheetPage].
  ///
  /// [drawer] makes the sheet only as high as its content, [confirm] the dialog
  /// narrower.
  static Route<T> pageRoute<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    RouteSettings? settings,
    bool drawer = false,
    bool confirm = false,
  }) {
    final t = context.ledgerTheme;
    // Measured on the presenting screen: the modal layer sits above the app's
    // own insets and would report none.
    final most = maxHeight(context);
    Widget card(BuildContext sheetContext) => RawRoutePresentationScope(
      presentation: RawRoutePresentation.sheet,
      child: _PageSheetCard(child: builder(sheetContext)),
    );
    if (LedgerLayout.isWide(context)) {
      return RawModalDialogRoute<T>(
        settings: settings,
        barrierDismissible: true,
        barrierColor: t.overlay,
        builder: (sheetContext, details) => FadeTransition(
          opacity: details.animation.drive(ledgerPresence),
          child: RawAboveKeyboard(
            child: Builder(
              builder: (sheetContext) => LedgerPixelCenter(
                child: SizedBox(
                  width: dialogWidth(confirm: confirm),
                  height: drawer ? null : most,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: most),
                    child: card(sheetContext),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return RawBottomSheetRoute<T>(
      // Over the navigation bar, as on every phone.
      coversNavigationBar: true,
      settings: settings,
      barrierColor: t.overlay,
      builder: (sheetContext, details) => _SheetMeasure(
        most: most,
        // A page stands at the tallest a sheet stands, the keyboard taking
        // its foot; a drawer at its content's height.
        full: !drawer,
        child: card(sheetContext),
      ),
    );
  }
}

/// Shows a sheet whose content and buttons share a value, [initial] at first,
/// that is lost when the sheet goes without them: a day before Done.
///
/// The sheet owns it, so it goes with the sheet even when the page under it is
/// taken away.
Future<T?> ledgerShowDraftSheet<T, D>(
  BuildContext context, {
  required String title,
  required D initial,
  required Widget Function(ValueNotifier<D> draft) builder,
  required List<Widget> Function(BuildContext context, ValueNotifier<D> draft)
  foot,
}) => LedgerSheet._showSheet(
  context,
  title: title,
  builder: (context) => _DraftSheet<D>(
    title: title,
    initial: initial,
    builder: builder,
    foot: foot,
  ),
);

class _DraftSheet<D> extends StatefulWidget {
  const _DraftSheet({
    required this.title,
    required this.initial,
    required this.builder,
    required this.foot,
  });

  final String title;
  final D initial;
  final Widget Function(ValueNotifier<D> draft) builder;
  final List<Widget> Function(BuildContext context, ValueNotifier<D> draft)
  foot;

  @override
  State<_DraftSheet<D>> createState() => _DraftSheetState<D>();
}

class _DraftSheetState<D> extends State<_DraftSheet<D>> {
  late final _draft = ValueNotifier<D>(widget.initial);

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LedgerSheetShell(
    title: Text(widget.title),
    useSafeArea: true,
    foot: widget.foot(context, _draft),
    children: [widget.builder(_draft)],
  );
}

/// The greatest size of a phone's sheet.
class _SheetMeasure extends StatelessWidget {
  const _SheetMeasure({
    required this.most,
    required this.child,
    this.full = false,
  });

  final double most;
  final bool full;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, room) {
      // The keyboard as the navigator's screen tells it: the route takes it
      // off the sheet's own MediaQuery, and the sheet's room (which changes
      // with it, so this rebuilds) is the navigator's, not the window's (a
      // preview's stage).
      final navigator = Navigator.maybeOf(context);
      final keyboard = navigator == null
          ? 0.0
          : MediaQuery.viewInsetsOf(navigator.context).bottom;
      return Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: LedgerLayout.sheetMeasure,
            maxHeight: math.max(0.0, most - keyboard),
          ),
          child: full
              ? SizedBox(height: math.max(0.0, most - keyboard), child: child)
              : child,
        ),
      );
    },
  );
}

/// The sheet around a page.
class _PageSheetCard extends StatelessWidget {
  const _PageSheetCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return LedgerSheetCard(
      child: MediaQuery(
        data: mq.copyWith(
          padding: mq.padding.copyWith(top: 0),
          viewPadding: mq.viewPadding.copyWith(top: 0),
        ),
        child: child,
      ),
    );
  }
}
