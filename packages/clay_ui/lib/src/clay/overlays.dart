/// Claymorphism's dialogs, sheets, action sheets and toasts.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'route_theme.dart';
import 'shared/corners.dart';
import 'shared/field_room.dart';
import 'surface.dart';
import 'theme.dart';
import 'shared/glyph_slot.dart';
import 'shared/slot.dart';

/// A button of a [ClayDialog].
@immutable
class ClayDialogAction {
  /// A button with [label].
  const ClayDialogAction({
    required this.label,
    required this.onPressed,
    this.isDefaultAction = false,
    this.isDestructiveAction = false,
  });

  /// The label.
  final Widget label;

  /// Called when pressed; null disables the button.
  final VoidCallback? onPressed;

  /// Whether it is the main button, in the accent colour.
  final bool isDefaultAction;

  /// Whether it destroys something. It is then red.
  final bool isDestructiveAction;
}

/// A dialog with a [title], [content] and buttons, [actions]. Show it with
/// [showClayDialog]. The first button gets the focus, so put the one that
/// cancels first.
///
/// ```dart
/// ClayDialog(title: const Text('Delete this habit?'), content: const Text('Its 42-day streak goes with it.'), actions: [ClayDialogAction(label: const Text('Keep'), onPressed: () {}), ClayDialogAction(label: const Text('Delete'), onPressed: () {}, isDefaultAction: true, isDestructiveAction: true)])
/// ```
class ClayDialog extends StatelessWidget {
  /// A dialog with [title].
  const ClayDialog({
    super.key,
    required this.title,
    this.icon,
    this.content,
    this.actions = const [],
    this.style,
  });

  /// The title, usually a [Text].
  final Widget title;

  /// An icon above the title.
  final Widget? icon;

  /// A text or other widgets below the title.
  final Widget? content;

  /// The buttons, with the one that cancels first. They are side by side, or
  /// below each other when they don't fit.
  final List<ClayDialogAction> actions;

  /// The style; it overrides [ClayThemeData.dialogStyle].
  ///
  /// Doesn't use `foregroundColor`.
  final ClayStyle? style;

  /// The largest width of a dialog, unless its style sets one.
  static const double maxWidth = 440;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.dialogStyle], const {});
    final routed = ModalRoute.of(context) is RawModalDialogRoute;
    final dialog = RawAlertDialog(
      title: clayTextOf(title) ?? '',
      content: content == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: ClaySpacing.small),
              child: DefaultTextStyle.merge(
                style: theme.textTheme.body.copyWith(color: c.textSecondary),
                child: content!,
              ),
            ),
      actions: [
        for (final a in actions)
          RawDialogAction(
            label: clayTextOf(a.label) ?? '',
            onPressed: a.onPressed,
            isDefaultAction: a.isDefaultAction,
            isDestructiveAction: a.isDestructiveAction,
          ),
      ],
      insetPadding: routed
          ? const EdgeInsets.all(ClaySpacing.large)
          : EdgeInsets.zero,
      constraints: layered.boxOf(
        const BoxConstraints.tightFor(width: maxWidth),
      ),
      actionSpacing: ClaySpacing.medium,
      minContentHeight: clayFieldRoom(context),
      stackedActionSpacing: ClaySpacing.medium,
      titleBuilder: (context, _) {
        final words = claySlot(
          title,
          theme.textTheme.headline
              .copyWith(fontSize: 22, height: 28 / 22, color: c.text)
              .merge(layered.textStyle),
          (w, s) => Text(w, style: s),
        );
        final glyph = icon;
        if (glyph == null) return words;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: ClayGlyphSlot(
                glyph,
                size: layered.iconSize ?? 24,
                color: c.accentText,
              ),
            ),
            const SizedBox(height: ClaySpacing.medium),
            words,
          ],
        );
      },
      actionsBuilder: (context, details, child) => Padding(
        padding: const EdgeInsets.only(top: ClaySpacing.large),
        child: child,
      ),
      frameBuilder: (context, details, child) => ClaySurface(
        decoration: clayStyledDecoration(
          ClaySurfaceDecoration.floating(
            c,
            color: layered.backgroundColor,
            radius: clayCornerRadius(theme, layered, RawCorner.extraLarge),
          ),
          theme,
          layered,
          RawCorner.extraLarge,
        ),
        child: Padding(
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.all(ClaySpacing.large),
          child: child,
        ),
      ),
      actionBuilder: (context, action, details) {
        final key = ClayButtonSurface(
          states: details.states,
          kind: action.isDefaultAction
              ? ClayButtonKind.filled
              : ClayButtonKind.clay,
          isDestructiveAction: action.isDestructiveAction,
          child: actions[details.index].label,
        );
        return details.stacked
            ? SizedBox(width: double.infinity, child: key)
            : key;
      },
    );
    if (routed) return dialog;
    return Align(
      alignment: AlignmentDirectional.topStart,
      widthFactor: 1,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: layered.boxOf(const BoxConstraints(maxWidth: maxWidth)),
        child: dialog,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(FlagProperty('icon', value: icon != null, ifTrue: 'icon'))
      ..add(IntProperty('actions', actions.length));
  }
}

/// The colour over the page behind a dialog or a sheet.
RawBarrierBuilder _scrim(Color color) =>
    (context, animation) => AnimatedBuilder(
      animation: animation,
      builder: (context, _) => ColoredBox(
        color: color.withValues(
          alpha:
              color.a *
              Curves.easeOut.transform(animation.value.clamp(0.0, 1.0)),
        ),
        child: const SizedBox.expand(),
      ),
    );

/// Fades in [child] with [animation] while it grows from [from] of its size.
class _Inflate extends StatelessWidget {
  const _Inflate({
    required this.animation,
    required this.child,
    this.from = 0.94,
    this.rise = 12,
    this.alignment = Alignment.center,
  });

  final Animation<double> animation;
  final Widget child;
  final double from;
  final double rise;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final still = rawReduceMotionOf(context);
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = animation.value.clamp(0.0, 1.0);
        return Opacity(
          opacity: Curves.easeOut.transform((t / 0.6).clamp(0.0, 1.0)),
          child: still
              ? child
              : Transform.translate(
                  offset: Offset(0, (1 - t) * rise),
                  child: Transform.scale(
                    scale: from + (1 - from) * t,
                    alignment: alignment,
                    child: child,
                  ),
                ),
        );
      },
    );
  }
}

/// Shows a dialog over the page and completes with the value it is closed with.
/// Escape and going back close it. A press outside closes a dialog, but not an
/// alert ([isAlert]), unless you set [barrierDismissible].
///
/// ```dart
/// showClayDialog<bool>(context: context, isAlert: true, builder: (context) => const ClayDialog(title: Text('Delete this habit?')))
/// ```
Future<T?> showClayDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isAlert = false,
  bool? barrierDismissible,
}) {
  final theme = ClayTheme.of(context);
  final dressed = clayRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      motion: RawMotion.spring(
        dampingRatio: ClayTheme.of(context).motion.panelSpring.dampingRatio,
        stiffness: ClayTheme.of(context).motion.panelSpring.stiffness,
      ),
      closeMotion: const RawMotion.spring(dampingRatio: 1, stiffness: 900),
      isAlert: isAlert,
      barrierDismissible: barrierDismissible,
      barrierLabel: RawWidgetsLocalizations.of(context)
          .modalBarrierDismissLabel,
      barrierBuilder: _scrim(theme.colors.scrim),
      builder: (context, details) => dressed(
        _Inflate(
          animation: details.animation,
          child: Builder(builder: builder),
        ),
      ),
    ),
  );
}

/// Shows a sheet at the bottom of the screen, with a [title], a close button,
/// the content from [builder] and buttons from [footerBuilder]. A pull down, a
/// press outside, Escape and going back close it.
///
/// In a window of [dialogFrom] or wider it is in the middle, like a dialog;
/// null keeps it at the bottom. [style] overrides [ClayThemeData.sheetStyle]
/// and uses only `backgroundColor`.
///
/// ```dart
/// showClayBottomSheet<void>(context: context, title: 'Reminder time', builder: (context) => const Text('8:00'))
/// ```
Future<T?> showClayBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? title,
  WidgetBuilder? footerBuilder,
  ClayStyle? style,
  double? dialogFrom = 600,
}) {
  final theme = ClayTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  final dressed = clayRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    _SheetRoute<T>(
      dialogFrom: dialogFrom,
      spring: ClayTheme.of(context).motion.panelSpring,
      barrierLabel: words.modalBarrierDismissLabel,
      barrierBuilder: _scrim(theme.colors.scrim),
      semanticLabel: title,
      builder: (context, details) => dressed(
        _TapBeside(
          close: details.close,
          above: _overSlab(context),
          child: _Sheet(
            title: title,
            builder: builder,
            footer: footerBuilder,
            scrollController: details.scrollController,
            style: style,
          ),
        ),
      ),
    ),
  );
}

class _SheetRoute<T> extends RawBottomSheetRoute<T> {
  _SheetRoute({
    super.settings,
    required super.builder,
    required String super.barrierLabel,
    required super.barrierBuilder,
    super.semanticLabel,
    super.snapSizes,
    required super.dialogFrom,
    required ({double dampingRatio, double stiffness}) spring,
  }) : super(
         // Over the navigation bar, as on every phone.
         coversNavigationBar: true,
         motion: RawMotion.spring(
           dampingRatio: spring.dampingRatio,
           stiffness: spring.stiffness,
         ),
         closeMotion: const RawMotion.spring(dampingRatio: 1, stiffness: 900),
       );

  @override
  bool get semanticsDismissible => false;
}

// What a tall slab leaves free over it: a phone's status bar, less the corner's height it stands below the screen's
// foot by.
double _overSlab(BuildContext context) {
  final top = MediaQuery.paddingOf(context).top;
  return MediaQuery.sizeOf(context).width >= 600
      ? top
      : math.max(0, top - ClayTheme.of(context).shapeScheme.corners.extraLarge);
}

class _TapBeside extends StatelessWidget {
  const _TapBeside({required this.close, required this.child, this.above = 0});

  final VoidCallback close;
  final Widget child;

  // The least room over [child].
  final double above;

  @override
  Widget build(BuildContext context) {
    final dialog = RawBottomSheetRoute.isDialogOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: close,
      child: Align(
        alignment: Alignment.bottomCenter,
        // The route sets a dialog in the middle by its own height.
        heightFactor: dialog ? 1 : null,
        child: Padding(
          padding: EdgeInsets.only(top: dialog ? 0 : above),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: () {},
            child: child,
          ),
        ),
      ),
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.title,
    required this.builder,
    required this.scrollController,
    this.footer,
    this.style,
  });

  final String? title;
  final WidgetBuilder builder;
  final WidgetBuilder? footer;
  final ScrollController scrollController;
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.sheetStyle], const {});
    final size = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    final dialog = RawBottomSheetRoute.isDialogOf(context);
    final framed = size.width >= 600;
    final side = framed
        ? ClaySpacing.large
        : ClaySpacing.pageMargin(size.width);
    final words = RawWidgetsLocalizations.of(context);
    final radius = theme.shapeScheme.corners.extraLarge;
    final panel = RawScrollingBody(
      controller: scrollController,
      minChildHeight: clayFieldRoom(context),
      top: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (dialog)
            const SizedBox(height: ClaySpacing.small)
          else
            // The grip: a short groove pressed into the slab's top.
            Padding(
              padding: const EdgeInsets.only(
                top: ClaySpacing.small + 2,
                bottom: ClaySpacing.tight,
              ),
              child: Center(
                child: SizedBox(
                  width: 44,
                  height: 6,
                  child: ClaySurface(
                    decoration: ClaySurfaceDecoration.well(c, radius: 3),
                  ),
                ),
              ),
            ),
          SizedBox(
            height: 56,
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(start: side),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Semantics(
                        header: true,
                        child: Text(
                          title ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.title.copyWith(color: c.text),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    end: framed ? ClaySpacing.regular : side,
                  ),
                  child: ClayIconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    tooltip: words.closeButtonLabel,
                    icon: clayGlyph(context, RawGlyph.close, size: 18),
                    style: const ClayStyle(
                      minimumSize: WidgetStatePropertyAll(Size(36, 36)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottom: footer != null
          ? Padding(
              padding: EdgeInsets.fromLTRB(
                side,
                ClaySpacing.small,
                side,
                ClaySpacing.large + (framed ? 0 : pad.bottom),
              ),
              child: Builder(builder: footer!),
            )
          : null,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          side,
          ClaySpacing.small,
          side,
          footer != null
              ? ClaySpacing.regular
              : ClaySpacing.large + (framed ? 0 : pad.bottom),
        ),
        child: DefaultTextStyle.merge(
          style: theme.textTheme.body.copyWith(color: c.text),
          child: Builder(builder: builder),
        ),
      ),
    );
    final sheet = ClaySurface(
      decoration: ClaySurfaceDecoration.floating(
        c,
        color: layered.backgroundColor,
        radius: radius,
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: framed ? 0 : radius),
        child: panel,
      ),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: framed ? 560 : double.infinity,
        maxHeight: size.height * 0.88,
      ),
      child: Padding(
        // Framed at the window's foot it keeps clear of its edges; round a
        // dialog the route leaves the room.
        padding: framed && !dialog
            ? const EdgeInsets.fromLTRB(
                ClaySpacing.large,
                0,
                ClaySpacing.large,
                ClaySpacing.large,
              )
            : EdgeInsets.zero,
        child: ClipRect(
          clipper: const _ClipBelow(),
          clipBehavior: framed ? Clip.none : Clip.hardEdge,
          child: Transform.translate(
            offset: Offset(0, framed ? 0 : radius),
            child: sheet,
          ),
        ),
      ),
    );
  }
}

/// A sheet for a router, or for a `Navigator` with a list of pages: at the
/// bottom of a phone, and in the middle of a window of [dialogFrom] or wider. A
/// [ClayTopBar] in it has a close button in place of the back button.
///
/// It is as high as 88% of the screen, or with [drawer] as its content.
///
/// ```dart
/// ClaySheetPage<void>(key: state.pageKey, child: const EditHabitPage())
/// ```
class ClaySheetPage<T> extends Page<T> {
  /// A sheet that shows [child].
  const ClaySheetPage({
    required this.child,
    this.drawer = false,
    this.fullScreen = false,
    this.dialogFrom = 600,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  });

  /// The content, usually a [ClayScreen].
  final Widget child;

  /// Whether it is only as high as its content, and not 88% of the screen.
  final bool drawer;

  /// Whether it takes the whole screen.
  final bool fullScreen;

  /// The width of the window from which it is in the middle, like a dialog;
  /// null always keeps it at the bottom.
  final double? dialogFrom;

  @override
  Route<T> createRoute(BuildContext context) {
    final theme = ClayTheme.of(context);
    // The page as it stands now: a router that updates the page in place
    // hands the route the new one.
    Widget current(BuildContext context) {
      final page = ModalRoute.of(context)?.settings;
      return page is ClaySheetPage ? page.child : child;
    }

    final dressed = clayRouteTheme(context, rootNavigator: false);
    Widget scoped(Widget child) => dressed(
      RawRoutePresentationScope(
        presentation: RawRoutePresentation.sheet,
        child: child,
      ),
    );
    if (fullScreen) {
      // A whole page rising from the foot of the screen on the ground.
      final rise = Tween<Offset>(
        begin: const Offset(0, 1),
        end: Offset.zero,
      ).chain(CurveTween(curve: Curves.easeOutCubic));
      return _WholePageRoute<T>(
        settings: this,
        pageBuilder: (context, _, _) => scoped(
          Builder(
            builder: (context) => ColoredBox(
              color: ClayTheme.of(context).colors.background,
              child: current(context),
            ),
          ),
        ),
        transitionsBuilder: (context, animation, _, child) =>
            rawReduceMotionOf(context)
            ? FadeTransition(opacity: animation, child: child)
            : SlideTransition(position: animation.drive(rise), child: child),
      );
    }
    // A drawer stands at its content's height; a sheet rests at 88% of the
    // screen, its screen scrolling in it.
    return _SheetRoute<T>(
      spring: ClayTheme.of(context).motion.panelSpring,
      settings: this,
      barrierLabel: RawWidgetsLocalizations.of(context)
          .modalBarrierDismissLabel,
      barrierBuilder: _scrim(theme.colors.scrim),
      snapSizes: drawer ? null : const [0.88],
      dialogFrom: dialogFrom,
      builder: (context, details) => scoped(
        _TapBeside(
          close: details.close,
          // A sheet's 88 % of the screen leave the room themselves.
          above: drawer ? _overSlab(context) : 0,
          child: _PageSheet(
            drawer: drawer,
            child: Builder(builder: current),
          ),
        ),
      ),
    );
  }
}

// A [ClaySheetPage] that is raised as a whole page.
class _WholePageRoute<T> extends PageRouteBuilder<T> with RawPageRouteTimes<T> {
  _WholePageRoute({
    required super.pageBuilder,
    required super.transitionsBuilder,
    super.settings,
  }) : super(fullscreenDialog: true);

  @override
  Duration get motionDuration => const Duration(milliseconds: 380);

  @override
  Duration get reverseMotionDuration => const Duration(milliseconds: 300);
}

/// The panel of a [ClaySheetPage].
class _PageSheet extends StatelessWidget {
  const _PageSheet({required this.drawer, required this.child});

  final bool drawer;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final size = MediaQuery.sizeOf(context);
    final dialog = RawBottomSheetRoute.isDialogOf(context);
    final framed = dialog || size.width >= ClayMetrics.railBreakpoint;
    final radius = theme.shapeScheme.corners.extraLarge;
    final panel = Column(
      mainAxisSize: drawer ? MainAxisSize.min : MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The grip: a short groove pressed into the slab's top. The whole
        // slab drags (the route's); the screen's bar closes it for keys and
        // screen readers.
        if (!dialog)
          Padding(
            padding: const EdgeInsets.only(
              top: ClaySpacing.small,
              bottom: ClaySpacing.tight,
            ),
            child: Center(
              child: SizedBox(
                width: 44,
                height: 6,
                child: ClaySurface(
                  decoration: ClaySurfaceDecoration.well(c, radius: 3),
                ),
              ),
            ),
          ),
        if (drawer) Flexible(child: child) else Expanded(child: child),
      ],
    );
    // A phone's slab runs a corner's height past the screen's foot, so only
    // its top corners show.
    final sheet = ClaySurface(
      decoration: ClaySurfaceDecoration.floating(
        c,
        color: RawStyleOf([theme.sheetStyle], const {}).backgroundColor,
        radius: radius,
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: framed ? 0 : radius),
        child: panel,
      ),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: framed ? 560 : double.infinity,
        maxHeight: size.height * 0.88,
      ),
      child: Padding(
        // Framed at the window's foot it keeps clear of its edges; round a
        // dialog the route leaves the room.
        padding: framed && !dialog
            ? const EdgeInsets.fromLTRB(
                ClaySpacing.large,
                0,
                ClaySpacing.large,
                ClaySpacing.large,
              )
            : EdgeInsets.zero,
        child: ClipRect(
          clipper: const _ClipBelow(),
          clipBehavior: framed ? Clip.none : Clip.hardEdge,
          child: Transform.translate(
            offset: Offset(0, framed ? 0 : radius),
            child: sheet,
          ),
        ),
      ),
    );
  }
}

/// Shows a sheet at the side of the window, the [edge], with a [title], a close
/// button, the content from [builder] and buttons from [footerBuilder]. A press
/// outside, a drag towards the edge, Escape and going back close it.
///
/// [style] overrides [ClayThemeData.sheetStyle] and uses only
/// `backgroundColor`.
///
/// ```dart
/// showClaySideSheet<void>(context: context, title: 'Filters', builder: (context) => const Text('Every habit'))
/// ```
Future<T?> showClaySideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? title,
  WidgetBuilder? footerBuilder,
  RawSheetEdge edge = RawSheetEdge.end,
  double width = 400,
  ClayStyle? style,
}) {
  final theme = ClayTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  // Over the whole window (a sidebar included), as a sheet and a dialog are.
  final dressed = clayRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    _SideSheetRoute<T>(
      spring: ClayTheme.of(context).motion.panelSpring,
      edge: edge,
      width: width,
      barrierBuilder: _scrim(theme.colors.scrim),
      barrierLabel: words.modalBarrierDismissLabel,
      semanticLabel: title,
      builder: (context, sheet) => dressed(
        _SidePanel(
          info: sheet,
          title: title,
          builder: builder,
          footer: footerBuilder,
          style: style,
        ),
      ),
    ),
  );
}

class _SideSheetRoute<T> extends RawSideSheetRoute<T> {
  _SideSheetRoute({
    required super.builder,
    super.edge,
    super.width,
    super.barrierBuilder,
    super.barrierLabel,
    super.semanticLabel,
    required ({double dampingRatio, double stiffness}) spring,
  }) : super(
         motion: RawMotion.spring(
           dampingRatio: spring.dampingRatio,
           stiffness: spring.stiffness,
         ),
         closeMotion: const RawMotion.spring(dampingRatio: 1, stiffness: 900),
       );

  @override
  bool get semanticsDismissible => false;
}

class _SidePanel extends StatelessWidget {
  const _SidePanel({
    required this.info,
    required this.title,
    required this.builder,
    required this.footer,
    required this.style,
  });

  final RawSideSheetDetails info;
  final String? title;
  final WidgetBuilder builder;
  final WidgetBuilder? footer;
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.sheetStyle], const {});
    final words = RawWidgetsLocalizations.of(context);
    final pad = MediaQuery.paddingOf(context);
    // It floats a little in from the window's edges, as every Clay slab
    // floats over its ground, so its corners round whole.
    return Padding(
      padding: EdgeInsets.fromLTRB(
        ClaySpacing.small,
        ClaySpacing.small + pad.top,
        ClaySpacing.small,
        ClaySpacing.small + pad.bottom,
      ),
      child: ClaySurface(
        decoration: ClaySurfaceDecoration.floating(
          c,
          color: layered.backgroundColor,
          radius: theme.shapeScheme.corners.extraLarge,
        ),
        child: RawScrollingBody(
          minChildHeight: clayFieldRoom(context),
          expand: true,
          top: SizedBox(
            height: 72,
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: ClaySpacing.large,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Semantics(
                        header: true,
                        child: Text(
                          title ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.title.copyWith(color: c.text),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: ClaySpacing.regular,
                  ),
                  child: ClayIconButton(
                    onPressed: info.close,
                    tooltip: words.closeButtonLabel,
                    icon: clayGlyph(context, RawGlyph.close, size: 18),
                    style: const ClayStyle(
                      minimumSize: WidgetStatePropertyAll(Size(36, 36)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottom: footer == null
              ? null
              : Padding(
                  padding: const EdgeInsets.fromLTRB(
                    ClaySpacing.large,
                    ClaySpacing.small,
                    ClaySpacing.large,
                    ClaySpacing.large,
                  ),
                  child: Builder(builder: footer!),
                ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              ClaySpacing.large,
              ClaySpacing.tight,
              ClaySpacing.large,
              ClaySpacing.large,
            ),
            child: DefaultTextStyle.merge(
              style: theme.textTheme.body.copyWith(color: c.text),
              child: Builder(builder: builder),
            ),
          ),
        ),
      ),
    );
  }
}

/// An action of [showClayActionSheet].
@immutable
class ClaySheetAction<T> {
  /// An action with [label] that gives [value].
  const ClaySheetAction({
    required this.label,
    required this.value,
    this.icon,
    this.isDestructiveAction = false,
    this.enabled = true,
  });

  /// The label.
  final Widget label;

  /// The value that [showClayActionSheet] completes with when it is chosen.
  final T value;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it destroys something. Its button is then red.
  final bool isDestructiveAction;

  /// Whether it can be chosen.
  final bool enabled;
}

/// Shows [actions] in a sheet with a Cancel button, and completes with the
/// value of the chosen one, or with null. In a window of [dialogFrom] or wider
/// it is in the middle, like a dialog.
///
/// ```dart
/// showClayActionSheet<String>(context: context, title: 'Drink water', actions: const [ClaySheetAction(label: Text('Pause'), value: 'pause'), ClaySheetAction(label: Text('Delete'), value: 'delete', isDestructiveAction: true)])
/// ```
Future<T?> showClayActionSheet<T>({
  required BuildContext context,
  required List<ClaySheetAction<T>> actions,
  String? title,
  String? message,
  String? cancelLabel,
  double? dialogFrom = 600,
}) {
  final theme = ClayTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  final dressed = clayRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    _SheetRoute<T>(
      dialogFrom: dialogFrom,
      spring: ClayTheme.of(context).motion.panelSpring,
      barrierLabel: words.modalBarrierDismissLabel,
      barrierBuilder: _scrim(theme.colors.scrim),
      semanticLabel: title,
      builder: (context, details) => dressed(
        _TapBeside(
          close: details.close,
          above: MediaQuery.paddingOf(context).top,
          child: _ActionSheet<T>(
            title: title,
            message: message,
            actions: actions,
            cancelLabel: cancelLabel ?? words.cancelButtonLabel,
            scrollController: details.scrollController,
          ),
        ),
      ),
    ),
  );
}

class _ActionSheet<T> extends StatelessWidget {
  const _ActionSheet({
    required this.title,
    required this.message,
    required this.actions,
    required this.cancelLabel,
    required this.scrollController,
  });

  final String? title;
  final String? message;
  final List<ClaySheetAction<T>> actions;
  final String cancelLabel;

  // The route's: a drag on the keys at their top moves the sheet.
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final pad = MediaQuery.paddingOf(context);
    final navigator = Navigator.of(context);
    final face = ClaySurfaceDecoration.floating(
      c,
      radius: theme.shapeScheme.corners.extraLarge,
    );
    // The route names it for a screen reader (its title).
    return Semantics(
      explicitChildNodes: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          // Room at the window's bottom, or the home bar's where that is more;
          // round a dialog the route leaves it.
          padding: RawBottomSheetRoute.isDialogOf(context)
              ? EdgeInsets.zero
              : EdgeInsets.fromLTRB(
                  ClaySpacing.small,
                  0,
                  ClaySpacing.small,
                  math.max(ClaySpacing.small, pad.bottom),
                ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // More keys than fit scroll under the title, to the slab's edge.
              Flexible(
                child: ClaySurface(
                  decoration: face,
                  child: RawClipRRect(
                    borderRadius: BorderRadius.circular(
                      theme.shapeScheme.corners.extraLarge,
                    ),
                    child: RawScrollingBody(
                      controller: scrollController,
                      minChildHeight: clayFieldRoom(context),
                      top: title == null && message == null
                          ? null
                          : Padding(
                              padding: const EdgeInsets.fromLTRB(
                                ClaySpacing.regular,
                                ClaySpacing.regular,
                                ClaySpacing.regular,
                                ClaySpacing.small,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (title != null)
                                    Semantics(
                                      header: true,
                                      child: Text(
                                        title!,
                                        textAlign: TextAlign.center,
                                        style: theme.textTheme.label.copyWith(
                                          color: c.textSecondary,
                                        ),
                                      ),
                                    ),
                                  if (message != null) ...[
                                    const SizedBox(height: ClaySpacing.tight),
                                    Text(
                                      message!,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.secondary,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                      child: Padding(
                        // The rest of the gap to the title scrolls: there the first
                        // key's shadow falls.
                        padding: EdgeInsets.fromLTRB(
                          ClaySpacing.regular,
                          ClaySpacing.regular -
                              (title == null && message == null
                                  ? 0
                                  : ClaySpacing.small),
                          ClaySpacing.regular,
                          ClaySpacing.regular,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final (i, a) in actions.indexed) ...[
                              if (i > 0)
                                const SizedBox(height: ClaySpacing.small),
                              ClayButton(
                                icon: a.icon,
                                isDestructiveAction: a.isDestructiveAction,
                                onPressed: a.enabled
                                    ? () => navigator.pop<T>(a.value)
                                    : null,
                                child: a.label,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: ClaySpacing.small),
              ClaySurface(
                decoration: face,
                child: Padding(
                  padding: const EdgeInsets.all(ClaySpacing.small),
                  child: ClayButton.text(
                    onPressed: () => navigator.pop(),
                    child: Text(cancelLabel),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows toasts over [child]: short messages at the bottom of the screen. Call
/// [showClayToast] to show one. A [ClayHost] has a toaster already.
///
/// ```dart
/// ClayToaster(child: child)
/// ```
class ClayToaster extends StatelessWidget {
  /// Shows toasts over [child].
  const ClayToaster({super.key, required this.child, this.style});

  /// The app.
  final Widget child;

  /// The style; it overrides [ClayThemeData.toastStyle].
  ///
  /// Doesn't use `foregroundColor` and `iconSize`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) => RawToaster(
    motion: RawMotion.spring(
      dampingRatio: ClayTheme.of(context).motion.panelSpring.dampingRatio,
      stiffness: ClayTheme.of(context).motion.panelSpring.stiffness,
    ),
    constraints: const BoxConstraints(maxWidth: 480),
    padding: const EdgeInsets.fromLTRB(
      ClaySpacing.regular,
      ClaySpacing.regular,
      ClaySpacing.regular,
      ClaySpacing.large,
    ),
    gap: ClaySpacing.medium,
    toastBuilder: (context, details) => _Toast(details, style),
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<ClayStyle>('style', style));
  }
}

class _Toast extends StatelessWidget {
  const _Toast(this.details, this.style);

  final RawToastDetails details;
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final t = details.toast;
    final words = RawWidgetsLocalizations.of(context);
    final layered = RawStyleOf([style, theme.toastStyle], const {});
    final said = theme.textTheme.body
        .copyWith(fontSize: 15, height: 20 / 15, color: c.text)
        .merge(layered.textStyle);
    final face = clayStyledDecoration(
      ClaySurfaceDecoration.floating(
        c,
        color: layered.backgroundColor,
        radius: theme.shapeScheme.corners.large,
      ),
      theme,
      layered,
      RawCorner.large,
    ).copyWith(focus: details.focused ? 1 : 0);
    return _Inflate(
      animation: details.animation,
      from: 0.96,
      rise: 16,
      alignment: Alignment.bottomCenter,
      child: Semantics(
        liveRegion: true,
        container: true,
        child: ClaySurface(
          decoration: face,
          child: ConstrainedBox(
            constraints: layered.boxOf(const BoxConstraints(minHeight: 56)),
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsetsDirectional.only(
                    start: ClaySpacing.roomy,
                    end: ClaySpacing.small,
                  ),
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: ClaySpacing.medium,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (t.title != null)
                            Text(
                              t.title!,
                              style: theme.textTheme.label.copyWith(
                                color: c.text,
                              ),
                            ),
                          Text(t.message, style: said),
                        ],
                      ),
                    ),
                  ),
                  if (t.actionLabel != null && details.runAction != null) ...[
                    const SizedBox(width: ClaySpacing.regular),
                    // On one line with the words, and as large as they are.
                    ClayButton.text(
                      style: ClayStyle.from(
                        textStyle: TextStyle(
                          fontSize: said.fontSize,
                          height: said.height,
                          leadingDistribution: TextLeadingDistribution.even,
                        ),
                      ),
                      onPressed: details.runAction,
                      child: Text(t.actionLabel!),
                    ),
                    const SizedBox(width: ClaySpacing.small),
                  ],
                  ClayIconButton.plain(
                    onPressed: details.dismiss,
                    tooltip: words.closeButtonLabel,
                    icon: clayGlyph(context, RawGlyph.close, size: 18),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows a toast with [message] at the bottom of the screen, and with a button
/// if you give [actionLabel] and [onAction]. It needs a [ClayToaster], which a
/// [ClayHost] has.
///
/// It goes after [duration]: by default after 4 seconds, or 10 with a button.
/// With [persist] it stays until the user closes it.
///
/// ```dart
/// showClayToast(context, 'Habit archived', actionLabel: 'Undo', onAction: undo)
/// ```
RawToastController showClayToast(
  BuildContext context,
  String message, {
  String? title,
  String? actionLabel,
  VoidCallback? onAction,
  Duration? duration,
  bool persist = false,
}) => RawToaster.of(context).show(
  RawToast(
    message: message,
    title: title,
    actionLabel: actionLabel,
    onAction: onAction,
    duration: persist
        ? null
        : duration ?? Duration(seconds: actionLabel == null ? 4 : 10),
  ),
);

/// Clips only what is below the bottom, so that the shadow of a sheet still
/// shows above it and beside it.
class _ClipBelow extends CustomClipper<Rect> {
  const _ClipBelow();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-size.width, -size.height, size.width * 2, size.height);

  @override
  bool shouldReclip(_ClipBelow oldClipper) => false;
}
