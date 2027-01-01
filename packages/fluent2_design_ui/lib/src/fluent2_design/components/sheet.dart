import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../icons.dart';
import '../parts/corners.dart';
import '../parts/field_room.dart';
import '../parts/field_text.dart';
import '../parts/measure.dart';
import '../parts/mobile.dart';
import '../parts/relief.dart';
import '../parts/route_motion.dart';
import '../parts/words.dart';
import '../styled.dart';
import '../theme.dart';
import 'button/button.dart';
import 'host.dart';
import 'icon/icon.dart';

/// The header of a sheet: a title with optional buttons at both ends.
///
/// ```dart
/// Fluent2SheetHead(title: Text('Share'), close: Fluent2IconButton(Fluent2Icon(Fluent2Icons.dismiss), semanticLabel: 'Close', onPressed: close))
/// ```
class Fluent2SheetHead extends StatelessWidget {
  /// A header with [title].
  const Fluent2SheetHead({
    required this.title,
    this.close,
    this.leading,
    this.actions = const [],
    this.style,
    super.key,
  });

  /// The title; an empty `Text` shows none.
  final Widget title;

  /// Shown at the start, such as a back button.
  final Widget? leading;

  /// The close button at the end; null shows none.
  final Widget? close;

  /// More buttons, before [close].
  final List<Widget> actions;

  /// Its style, around the whole component; see [Fluent2Styled]. The components
  /// inside use [Fluent2ComponentThemes.bottomSheet].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) =>
      Fluent2Styled(layers: [style], child: _buildPart(context));

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: Fluent2ChromeMetrics.sheetHead,
      ),
      child: Row(
        spacing: t.spacing.s,
        children: [
          ?leading,
          Expanded(
            child: fluent2PlainText(title) == ''
                ? const SizedBox.shrink()
                : Semantics(
                    header: true,
                    child: fluent2Text(title, style: t.subtitle1),
                  ),
          ),
          ...actions,
          ?close,
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties.add(fluent2WidgetProperty('title', title));
  }
}

/// The small bar at the top of a phone's sheet.
class Fluent2SheetHandle extends StatelessWidget {
  /// A handle.
  const Fluent2SheetHandle({this.style, super.key});

  /// Its style, around the whole component; see [Fluent2Styled]. The components
  /// inside use [Fluent2ComponentThemes.bottomSheet].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) =>
      Fluent2Styled(layers: [style], child: _buildPart(context));

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    return Padding(
      padding: EdgeInsets.only(bottom: t.spacing.xs),
      child: Center(
        child: Container(
          width: Fluent2ChromeMetrics.handleWidth,
          height: Fluent2ChromeMetrics.handleHeight,
          decoration: BoxDecoration(
            color: t.colors.neutralStroke1,
            borderRadius: BorderRadius.circular(
              Fluent2ChromeMetrics.handleHeight / 2,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
  }
}

/// A sheet with a title, content and buttons, drawn in place: a sheet at the
/// bottom on a phone, a dialog from a window width of 600. To open one, use
/// [Fluent2Sheet.show].
///
/// ```dart
/// Fluent2SheetShell(title: 'Share file', foot: [Fluent2Button(onPressed: close, child: Text('Cancel')), Fluent2Button(appearance: Fluent2ButtonAppearance.primary, onPressed: share, child: Text('Share'))], children: [people, message])
/// ```
class Fluent2SheetShell extends StatelessWidget {
  /// A sheet with [title] and [children].
  const Fluent2SheetShell({
    required this.title,
    required this.children,
    this.foot = const [],
    this.close = true,
    this.onClose,
    this.closeKey,
    this.safe = false,
    super.key,
  });

  /// The title; an empty one shows none.
  final String title;

  /// The content, in order.
  final List<Widget> children;

  /// The buttons at the bottom, the main one last.
  final List<Widget> foot;

  /// Whether it has a close button.
  final bool close;

  /// Called when the close button is pressed; when null, it closes the sheet.
  final VoidCallback? onClose;

  /// The key of the close button, as for a test.
  final Key? closeKey;

  /// Whether it leaves room for the phone's home indicator at the bottom.
  final bool safe;

  /// Whether [context] is inside a sheet.
  static bool around(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_OnCard>() != null;

  /// The space inside a sheet.
  static EdgeInsets padding(BuildContext context) =>
      Fluent2Layout.isWide(context)
      ? const EdgeInsets.all(Fluent2ChromeMetrics.dialogPadding)
      : const EdgeInsets.fromLTRB(
          Fluent2ChromeMetrics.sheetSide,
          Fluent2ChromeMetrics.sheetTop,
          Fluent2ChromeMetrics.sheetSide,
          Fluent2ChromeMetrics.sheetBottom,
        );

  /// Lays out the buttons of a sheet: with equal widths on a phone, at the end
  /// from a window width of 600, and one below the other when they don't fit.
  static Widget footOf(List<Widget> acts) => Builder(
    builder: (context) => Fluent2ActsFill(
      child: RawActionBar(
        expanded: !fluent2Roomy(context),
        spacing: Fluent2Spacing.s,
        overflowSpacing: Fluent2Spacing.s,
        children: acts,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final wide = Fluent2Layout.isWide(context);
    final inset = safe && !wide ? MediaQuery.paddingOf(context).bottom : 0.0;
    final pad = padding(context);
    return Fluent2SheetCard(
      child: SingleChildScrollView(
        padding: pad.copyWith(bottom: pad.bottom + inset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!wide) const Fluent2SheetHandle(),
            Fluent2SheetHead(
              title: Text(title),
              close: close
                  ? Fluent2IconButton(
                      const Fluent2Icon(Fluent2Icons.dismiss),
                      key: closeKey,
                      semanticLabel: RawWidgetsLocalizations.of(context)
                          .closeButtonLabel,
                      onPressed:
                          onClose ?? () => Navigator.of(context).maybePop(),
                    )
                  : null,
            ),
            const SizedBox(height: Fluent2ChromeMetrics.sheetBodyGap),
            ...children,
            if (foot.isNotEmpty) ...[
              const SizedBox(height: Fluent2ChromeMetrics.dialogActionsGap),
              footOf(foot),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title))
      ..add(FlagProperty('close', value: close, ifFalse: 'close: false'))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onClose', onClose))
      ..add(DiagnosticsProperty<Key>('closeKey', closeKey, defaultValue: null))
      ..add(FlagProperty('safe', value: safe, ifTrue: 'safe'));
  }
}

/// Where a [Fluent2SheetCard] is.
enum _SheetPlace { bottom, dialog, side }

/// The surface of a sheet, with its corners and its shadow. [Fluent2Sheet.show]
/// and [Fluent2SheetPage] use it by themselves.
class Fluent2SheetCard extends StatelessWidget {
  /// The surface of a bottom sheet on a phone, of a dialog on a wider window.
  const Fluent2SheetCard({required this.child, this.style, super.key})
    : _place = null;

  /// The surface of a sheet at the bottom.
  const Fluent2SheetCard.bottom({required this.child, this.style, super.key})
    : _place = _SheetPlace.bottom;

  /// The surface of a dialog.
  const Fluent2SheetCard.dialog({required this.child, this.style, super.key})
    : _place = _SheetPlace.dialog;

  /// The surface of a panel at the end of the window.
  const Fluent2SheetCard.side({required this.child, this.style, super.key})
    : _place = _SheetPlace.side;

  /// The content.
  final Widget child;

  /// Its style, over [Fluent2ThemeData.bottomSheetTheme], or over
  /// [Fluent2ThemeData.dialogTheme] for a dialog.
  ///
  /// Uses only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `depth` and `shadows`.
  final Fluent2Style? style;

  final _SheetPlace? _place;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final at =
        _place ??
        (Fluent2Layout.isWide(context)
            ? _SheetPlace.dialog
            : _SheetPlace.bottom);
    // The theme's sheet or dialog style lends its corner to the sheet's free corners; the corners at
    // the window's edge stay square.
    final look = Fluent2StyleOf([
      style,
      at == _SheetPlace.dialog ? t.dialogTheme : t.bottomSheetTheme,
    ], const {});

    final step = Fluent2Mobile.sheetCorner(t);
    final own = Fluent2Mobile.sheetRadius(t);
    final pill = 2 * own * 3;
    final r = Radius.circular(fluent2CornerOf(look.shape, pill, own));
    // A style's corners, on the free ones alone: a bottom sheet's top, a
    // dialog's four, a side drawer's inner edge (its start).
    final held = look.partCorners(
      t,
      at == _SheetPlace.side ? RawCorner.none : step,
    );
    final BorderRadiusGeometry radius = held != null
        ? switch (at) {
            _SheetPlace.bottom => fluent2CornerRadii(
              t,
              held,
              pill,
              bottomStart: false,
              bottomEnd: false,
            ),
            _SheetPlace.dialog => fluent2CornerRadii(t, held, pill),
            _SheetPlace.side => fluent2CornerRadii(
              t,
              held,
              pill,
              topEnd: false,
              bottomEnd: false,
            ),
          }
        : switch (at) {
            _SheetPlace.bottom => BorderRadius.vertical(top: r),
            _SheetPlace.dialog => BorderRadius.all(r),
            _SheetPlace.side => BorderRadius.zero,
          };
    final rim = look.side?.color ?? look.sideColor;
    return DefaultTextStyle(
      // What an app puts here reads Fluent 2's typeface.
      style: fluent2MaterialBodyStyle(context.fluent2Theme),
      child: DecoratedBox(
        decoration: RawBoxDecoration(
          color: look.backgroundColor ?? t.colors.neutralBackground1,
          borderRadius: radius,
          border: rim != null || (t.isDark && at == _SheetPlace.dialog)
              ? Border.all(
                  color: rim ?? t.colors.neutralStroke2,
                  width: look.side?.width ?? t.strokes.thin,
                )
              : null,
          boxShadow: fluent2Shadows(
            look,
            at == _SheetPlace.bottom ? t.shadows.shadow28 : t.shadows.shadow64,
          ),
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: _OnCard(child: child),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
  }
}

class _OnCard extends InheritedWidget {
  const _OnCard({required super.child});

  @override
  bool updateShouldNotify(_OnCard oldWidget) => false;
}

/// A panel at the side of the window, with a title, a close button, content
/// that scrolls and buttons at the bottom. Open it with [showFluent2Sheet].
///
/// [show] opens a sheet instead: from the bottom on a phone, as a dialog on a
/// wider window.
///
/// ```dart
/// final picked = await Fluent2Sheet.show<String>(context, title: 'Move to', builder: (context) => folders);
/// ```
class Fluent2Sheet extends StatelessWidget {
  /// A panel with [title] and [child].
  const Fluent2Sheet({
    this.style,
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
    this.onClose,
  });

  /// The title.
  final Widget title;

  /// The content.
  final Widget child;

  /// The buttons at the bottom, the main one last.
  final List<Widget> actions;

  /// Called when the close button is pressed; when null, it closes the panel.
  final VoidCallback? onClose;

  /// Its style, around the whole component; see [Fluent2Styled]. The components
  /// inside use [Fluent2ComponentThemes.bottomSheet].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) =>
      Fluent2Styled(layers: [style], child: _buildPart(context));

  Widget _buildPart(BuildContext context) => RawPageSemantics(
    label: fluent2PlainText(title),
    child: Fluent2SheetCard.side(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Fluent2ChromeMetrics.dialogPadding),
          child: RawScrollingBody(
            minChildHeight: fluent2FieldRoom(context),
            expand: true,
            top: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Fluent2SheetHead(
                  title: title,
                  close: Fluent2IconButton(
                    const Fluent2Icon(Fluent2Icons.dismiss),
                    semanticLabel: RawWidgetsLocalizations.of(context)
                        .closeButtonLabel,
                    onPressed:
                        onClose ?? () => Navigator.of(context).maybePop(),
                  ),
                ),
                const SizedBox(height: Fluent2ChromeMetrics.sheetBodyGap),
              ],
            ),
            bottom: actions.isEmpty
                ? null
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(
                        height: Fluent2ChromeMetrics.dialogActionsGap,
                      ),
                      Fluent2SheetShell.footOf(actions),
                    ],
                  ),
            child: child,
          ),
        ),
      ),
    ),
  );

  /// The animation for a sheet that you open with a route of Flutter's; none
  /// with reduced motion.
  static AnimationStyle motionOf(BuildContext context) =>
      Fluent2Motion.on(context)
      ? AnimationStyle(
          duration: Fluent2Theme.of(context).motion.gentle,
          curve: Fluent2Theme.of(context).motion.decelerateMid,
          reverseDuration: Fluent2Theme.of(context).motion.normal,
          reverseCurve: Fluent2Theme.of(context).motion.accelerateMid,
        )
      : AnimationStyle.noAnimation;

  /// The largest height of a sheet in this window.
  static double maxHeight(BuildContext context) {
    final screen = MediaQuery.sizeOf(context).height;
    return Fluent2Layout.isWide(context)
        ? screen - Fluent2ChromeMetrics.dialogMargin * 2
        : screen * Fluent2ChromeMetrics.sheetMaxFraction;
  }

  /// Opens a sheet over the whole app: from the bottom on a phone, as a dialog
  /// from a window width of 600. It returns the value it was closed with, or
  /// null when the user closes it without one.
  ///
  /// [builder] gives the content. [foot] gives the buttons. [close] is whether
  /// it has a close button. An empty [title] shows none.
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required List<Widget> Function(BuildContext context) builder,
    List<Widget> Function(BuildContext context)? foot,
    bool close = true,
  }) {
    final t = context.fluent2Theme;
    final navigator = Fluent2Host.navigatorOf(context);
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    final most = maxHeight(context);
    Widget shell(BuildContext sheetContext) => RawRoutePresentationScope(
      presentation: RawRoutePresentation.sheet,
      child: Fluent2SheetShell(
        title: title,
        close: close,
        safe: true,
        foot: foot?.call(sheetContext) ?? const [],
        children: builder(sheetContext),
      ),
    );
    if (Fluent2Layout.isWide(context)) {
      return navigator.push(
        RawModalDialogRoute<T>(
          motion: const RawMotion.spring(
            dampingRatio: Fluent2Motion.springDamping,
            stiffness: Fluent2Motion.springGentle,
          ),
          barrierDismissible: true,
          barrierLabel: RawWidgetsLocalizations.of(context)
              .modalBarrierDismissLabel,
          barrierColor: t.overlay,
          // No title: ui_core's word for a dialog, in the app's language.
          semanticLabel: title.isEmpty ? null : title,
          builder: (sheetContext, details) => themes.wrap(
            fluent2Fade(
              details.animation,
              RawAboveKeyboard(
                child: Builder(
                  builder: (sheetContext) => Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: Fluent2ChromeMetrics.dialogWidth,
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
      fluent2SheetRoute<T>(context, title: title, shell: shell),
    );
  }

  /// The route of a [Fluent2SheetPage]. With [drawer] it is only as tall as its
  /// content on a phone, and a panel at the side on a wider window.
  static Route<T> pageRoute<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    RouteSettings? settings,
    bool drawer = false,
  }) {
    final t = context.fluent2Theme;
    final most = maxHeight(context);
    Widget card(BuildContext sheetContext, _SheetPlace? place) =>
        RawRoutePresentationScope(
          presentation: RawRoutePresentation.sheet,
          child: _PageSheetCard(place: place, child: builder(sheetContext)),
        );
    if (Fluent2Layout.isWide(context)) {
      if (drawer) {
        return RawSideSheetRoute<T>(
          motion: const RawMotion.spring(
            dampingRatio: Fluent2Motion.springDamping,
            stiffness: Fluent2Motion.springGentle,
          ),
          settings: settings,
          width: Fluent2ChromeMetrics.drawerWidth,
          barrierLabel: RawWidgetsLocalizations.of(context)
              .modalBarrierDismissLabel,
          barrierColor: t.overlay,
          builder: (sheetContext, _) => card(sheetContext, _SheetPlace.side),
        );
      }
      return RawModalDialogRoute<T>(
        motion: const RawMotion.spring(
          dampingRatio: Fluent2Motion.springDamping,
          stiffness: Fluent2Motion.springGentle,
        ),
        settings: settings,
        barrierDismissible: true,
        barrierLabel: RawWidgetsLocalizations.of(context)
            .modalBarrierDismissLabel,
        barrierColor: t.overlay,
        builder: (sheetContext, details) => fluent2Fade(
          details.animation,
          RawAboveKeyboard(
            child: Builder(
              builder: (sheetContext) => Center(
                child: SizedBox(
                  width: Fluent2ChromeMetrics.dialogWidth,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: most),
                    child: card(sheetContext, _SheetPlace.dialog),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    // A page sheet stands at the tallest a sheet stands (a share of the room
    // over the keyboard); a drawer as tall as its content.
    return RawBottomSheetRoute<T>(
      // Over the navigation bar, as on every phone.
      coversNavigationBar: true,
      motion: const RawMotion.spring(
        dampingRatio: Fluent2Motion.springDamping,
        stiffness: Fluent2Motion.springGentle,
      ),
      settings: settings,
      barrierColor: t.overlay,
      barrierLabel: RawWidgetsLocalizations.of(context)
          .modalBarrierDismissLabel,
      snapSizes: drawer ? null : const [Fluent2ChromeMetrics.sheetMaxFraction],
      // Clear of a phone's status bar, however tall its content.
      useSafeArea: drawer,
      constraints: const BoxConstraints(
        maxWidth: Fluent2ChromeMetrics.dialogWidth,
      ),
      builder: (sheetContext, details) => ConstrainedBox(
        constraints: BoxConstraints(minWidth: double.infinity, maxHeight: most),
        child: PrimaryScrollController(
          controller: details.scrollController,
          child: card(sheetContext, _SheetPlace.bottom),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(fluent2WidgetProperty('title', title))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onClose', onClose));
  }
}

/// The route of a sheet at the bottom of a phone, as tall as its content. [shell]
/// builds the [Fluent2SheetShell].
Route<T> fluent2SheetRoute<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder shell,
}) {
  final t = context.fluent2Theme;
  final navigator = Fluent2Host.navigatorOf(context);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final most = Fluent2Sheet.maxHeight(context);
  return RawBottomSheetRoute<T>(
    // Clear of a phone's status bar, and over its navigation bar.
    useSafeArea: true,
    coversNavigationBar: true,
    motion: const RawMotion.spring(
      dampingRatio: Fluent2Motion.springDamping,
      stiffness: Fluent2Motion.springGentle,
    ),
    barrierLabel: RawWidgetsLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: t.overlay,
    // No title: ui_core's word for a sheet, in the app's language.
    semanticLabel: title.isEmpty ? null : title,
    // A tablet's sheet stands no wider than the desktop's dialog, as
    // showFluent2BottomSheet's, centred over the window's foot.
    constraints: const BoxConstraints(
      maxWidth: Fluent2ChromeMetrics.dialogWidth,
    ),
    builder: (sheetContext, details) => themes.wrap(
      ConstrainedBox(
        constraints: BoxConstraints(minWidth: double.infinity, maxHeight: most),
        child: PrimaryScrollController(
          controller: details.scrollController,
          child: shell(sheetContext),
        ),
      ),
    ),
  );
}

/// The surface of a sheet page.
class _PageSheetCard extends StatelessWidget {
  const _PageSheetCard({required this.child, this.place});

  final Widget child;
  final _SheetPlace? place;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final inner = MediaQuery(
      data: mq.copyWith(
        padding: mq.padding.copyWith(top: 0),
        viewPadding: mq.viewPadding.copyWith(top: 0),
      ),
      child: child,
    );
    return switch (place) {
      null => Fluent2SheetCard(child: inner),
      _SheetPlace.bottom => Fluent2SheetCard.bottom(child: inner),
      _SheetPlace.dialog => Fluent2SheetCard.dialog(child: inner),
      _SheetPlace.side => Fluent2SheetCard.side(child: inner),
    };
  }
}
