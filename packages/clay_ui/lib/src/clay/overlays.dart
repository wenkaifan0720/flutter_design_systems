/// Clay's surfaces over a page: a dialog, a sheet, a side sheet and an
/// action sheet that float up as clay over a dimmed background, and a toast.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'shared/corners.dart';
import 'surface.dart';
import 'theme.dart';
import 'shared/glyph_slot.dart';
import 'shared/slot.dart';

/// One key of a [ClayDialog].
@immutable
class ClayDialogAction {
  /// A key reading [label].
  const ClayDialogAction({
    required this.label,
    required this.onPressed,
    this.isDefaultAction = false,
    this.isDestructiveAction = false,
  });

  /// Its text.
  final Widget label;

  /// Called on a press.
  final VoidCallback? onPressed;

  /// Whether it is the dialog's one action: the coral key.
  final bool isDefaultAction;

  /// Whether it destroys something: the danger key (with [isDefaultAction]) or
  /// danger words.
  final bool isDestructiveAction;
}

/// A Clay dialog: a floating slab of white clay at the extra-large step, its
/// [title], its [content] in the secondary text colour, and its keys at its foot
/// (stacked full width when they do not fit side by side). The safe key takes
/// the focus as it opens.
///
/// ```dart
/// ClayDialog(title: const Text('Delete this habit?'), content: const Text('Its 42-day streak goes with it.'), actions: [ClayDialogAction(label: const Text('Keep'), onPressed: () {}), ClayDialogAction(label: const Text('Delete'), onPressed: () {}, isDefaultAction: true, isDestructiveAction: true)])
/// ```
class ClayDialog extends StatelessWidget {
  /// A dialog titled [title].
  const ClayDialog({
    super.key,
    required this.title,
    this.icon,
    this.content,
    this.actions = const [],
    this.style,
  });

  /// What the dialog asks or says.
  final Widget title;

  /// A glyph over the title (an [Icon] or any widget), in the accent's text colour
  /// at 24, as Material's `AlertDialog.icon` stands; null, none.
  final Widget? icon;

  /// More words under the title.
  final Widget? content;

  /// Its keys, the safe one first.
  final List<ClayDialogAction> actions;

  /// This dialog's own style, over [ClayThemeData.dialogStyle]: `fill` the
  /// slab.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `iconSize`,
  /// `depth` and `shadows`.
  final ClayStyle? style;

  /// The widest a dialog stands.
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

/// Clay's scrim: the background dimmed in the text colour's own hue as a surface arrives.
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

/// A surface floating up as clay: it fades in, rises 12 px and inflates
/// from [from] of its size, on its route's presence; no bounce.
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
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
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

/// Shows a [ClayDialog] (or any page [builder] paints) over a dimmed background:
/// it floats up and inflates into place. [isAlert] makes a screen reader
/// announce it as an alert; [barrierDismissible] lets a tap beside it close
/// it (true unless it is an alert).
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
      builder: (context, details) => ClayTheme(
        data: theme,
        child: _Inflate(
          animation: details.animation,
          child: Builder(builder: builder),
        ),
      ),
    ),
  );
}

/// Shows a Clay sheet: a slab of clay floating up from the foot of the screen
/// (edge to edge on a phone, its top corners at the extra-large step; a
/// floating card from 600 px), a grip pressed into its top, its [title] and a
/// close ball, [builder]'s content under them and [footerBuilder]'s keys at its
/// foot. A drag down or a tap beside it closes it; Escape and Android's back do
/// too.
///
/// [style] is this sheet's own, over [ClayThemeData.sheetStyle]: `fill` the
/// slab.
///
/// [style] reads only `fill`.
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
}) {
  final theme = ClayTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    _SheetRoute<T>(
      spring: ClayTheme.of(context).motion.panelSpring,
      barrierLabel: words.modalBarrierDismissLabel,
      barrierBuilder: _scrim(theme.colors.scrim),
      semanticLabel: title,
      builder: (context, details) => ClayTheme(
        data: theme,
        child: _TapBeside(
          close: details.close,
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

class _TapBeside extends StatelessWidget {
  const _TapBeside({required this.close, required this.child});

  final VoidCallback close;
  final Widget child;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onTap: close,
    child: Align(
      alignment: Alignment.bottomCenter,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: () {},
        child: child,
      ),
    ),
  );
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
    final framed = size.width >= 600;
    final side = framed
        ? ClaySpacing.large
        : ClaySpacing.pageMargin(size.width);
    final words = RawWidgetsLocalizations.of(context);
    final radius = theme.shapeScheme.corners.extraLarge;
    final panel = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
        Flexible(
          child: SingleChildScrollView(
            controller: scrollController,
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
        ),
        if (footer != null)
          Padding(
            padding: EdgeInsets.fromLTRB(
              side,
              ClaySpacing.small,
              side,
              ClaySpacing.large + (framed ? 0 : pad.bottom),
            ),
            child: Builder(builder: footer!),
          ),
      ],
    );
    final sheet = ClaySurface(
      decoration: ClaySurfaceDecoration.floating(
        c,
        color: layered.backgroundColor,
        radius: radius,
      ),
      child: framed
          ? panel
          : Padding(
              padding: EdgeInsets.only(bottom: radius),
              child: panel,
            ),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: framed ? 560 : double.infinity,
        maxHeight: size.height * 0.88,
      ),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: framed ? ClaySpacing.large : 0,
          left: framed ? ClaySpacing.large : 0,
          right: framed ? ClaySpacing.large : 0,
        ),
        child: framed
            ? sheet
            : ClipRect(
                clipper: const _ClipBelow(),
                child: Transform.translate(
                  offset: Offset(0, radius),
                  child: sheet,
                ),
              ),
      ),
    );
  }
}

/// The router's page for a route raised as a sheet: its screen on a slab
/// of clay floated up from the foot of the screen, a grip pressed into its
/// top, edge to edge on a phone and a floating card, 560 wide, from 600. It
/// stands at most 88% of the screen tall, or as tall as its content when
/// [drawer]; [fullScreen] raises a whole page instead. Its screen reads the
/// route as a sheet ([RawRoutePresentation.sheet]), so the bar's way out is a
/// close. A tap beside it, a drag down, Escape or Back closes it. A
/// go_router route's `pageBuilder` returns it with the route's
/// `state.pageKey`.
///
/// ```dart
/// ClaySheetPage<void>(key: state.pageKey, child: const EditHabitPage())
/// ```
class ClaySheetPage<T> extends Page<T> {
  /// A sheet of [child].
  const ClaySheetPage({
    required this.child,
    this.drawer = false,
    this.fullScreen = false,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  });

  /// The sheet's screen, usually a `ClayScreen`.
  final Widget child;

  /// Whether it stands as tall as its content rather than 88% of the
  /// screen.
  final bool drawer;

  /// Whether it is raised as a whole page rather than a sheet.
  final bool fullScreen;

  @override
  Route<T> createRoute(BuildContext context) {
    final theme = ClayTheme.of(context);
    // The page as it stands now: a router that updates the page in place
    // hands the route the new one.
    Widget current(BuildContext context) {
      final page = ModalRoute.of(context)?.settings;
      return page is ClaySheetPage ? page.child : child;
    }

    Widget scoped(Widget child) => ClayTheme(
      data: theme,
      child: RawRoutePresentationScope(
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
      return PageRouteBuilder<T>(
        settings: this,
        fullscreenDialog: true,
        transitionDuration: const Duration(milliseconds: 380),
        reverseTransitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (context, _, _) => scoped(
          ColoredBox(color: theme.colors.background, child: current(context)),
        ),
        transitionsBuilder: (context, animation, _, child) =>
            SlideTransition(position: animation.drive(rise), child: child),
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
      builder: (context, details) => scoped(
        _TapBeside(
          close: details.close,
          child: _PageSheet(
            drawer: drawer,
            child: Builder(builder: current),
          ),
        ),
      ),
    );
  }
}

/// A [ClaySheetPage]'s slab: the grip and the screen under it, framed as
/// [showClayBottomSheet]'s.
class _PageSheet extends StatelessWidget {
  const _PageSheet({required this.drawer, required this.child});

  final bool drawer;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final size = MediaQuery.sizeOf(context);
    final framed = size.width >= ClayMetrics.railBreakpoint;
    final radius = theme.shapeScheme.corners.extraLarge;
    final panel = Column(
      mainAxisSize: drawer ? MainAxisSize.min : MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The grip: a short groove pressed into the slab's top. The whole
        // slab drags (the route's); the screen's bar closes it for keys and
        // screen readers.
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
      child: framed
          ? panel
          : Padding(
              padding: EdgeInsets.only(bottom: radius),
              child: panel,
            ),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: framed ? 560 : double.infinity,
        maxHeight: size.height * 0.88,
      ),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: framed ? ClaySpacing.large : 0,
          left: framed ? ClaySpacing.large : 0,
          right: framed ? ClaySpacing.large : 0,
        ),
        child: framed
            ? sheet
            : ClipRect(
                clipper: const _ClipBelow(),
                child: Transform.translate(
                  offset: Offset(0, radius),
                  child: sheet,
                ),
              ),
      ),
    );
  }
}

/// Shows a Clay side sheet: a tall slab of clay floating in from the
/// window's [edge] (its end by default), its [title] and a close ball at its
/// top, [builder]'s content under them and [footerBuilder]'s keys at its
/// foot. A tap beside it, a drag toward its edge, Escape and Android's back
/// close it.
///
/// [style] is this sheet's own, over [ClayThemeData.sheetStyle]: `fill` the
/// slab.
///
/// [style] reads only `fill`.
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
  return Navigator.of(context, rootNavigator: true).push<T>(
    _SideSheetRoute<T>(
      spring: ClayTheme.of(context).motion.panelSpring,
      edge: edge,
      width: width,
      barrierBuilder: _scrim(theme.colors.scrim),
      barrierLabel: words.modalBarrierDismissLabel,
      semanticLabel: title,
      builder: (context, sheet) => ClayTheme(
        data: theme,
        child: _SidePanel(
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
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
                            style: theme.textTheme.title.copyWith(
                              color: c.text,
                            ),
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
            Expanded(
              child: SingleChildScrollView(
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
            if (footer != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  ClaySpacing.large,
                  ClaySpacing.small,
                  ClaySpacing.large,
                  ClaySpacing.large,
                ),
                child: Builder(builder: footer!),
              ),
          ],
        ),
      ),
    );
  }
}

/// One choice of a Clay action sheet.
@immutable
class ClaySheetAction<T> {
  /// A choice named [label] that gives [value].
  const ClaySheetAction({
    required this.label,
    required this.value,
    this.icon,
    this.isDestructiveAction = false,
    this.enabled = true,
  });

  /// Its text.
  final Widget label;

  /// What choosing it gives back.
  final T value;

  /// Its glyph, before the text: an [Icon] or any widget.
  final Widget? icon;

  /// Whether it destroys something: its text in the danger text colour.
  final bool isDestructiveAction;

  /// Whether it can be chosen.
  final bool enabled;
}

/// Shows a Clay action sheet: a slab floating up from the foot of the
/// screen with its [title], [message] and a key per action, and a second
/// slab under it holding Cancel. Gives back the chosen action's value, or
/// null.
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
}) {
  final theme = ClayTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    _SheetRoute<T>(
      spring: ClayTheme.of(context).motion.panelSpring,
      barrierLabel: words.modalBarrierDismissLabel,
      barrierBuilder: _scrim(theme.colors.scrim),
      semanticLabel: title,
      builder: (context, details) => ClayTheme(
        data: theme,
        child: _TapBeside(
          close: details.close,
          child: _ActionSheet<T>(
            title: title,
            message: message,
            actions: actions,
            cancelLabel: cancelLabel ?? words.cancelButtonLabel,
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
  });

  final String? title;
  final String? message;
  final List<ClaySheetAction<T>> actions;
  final String cancelLabel;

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
          padding: EdgeInsets.fromLTRB(
            ClaySpacing.small,
            0,
            ClaySpacing.small,
            ClaySpacing.small + pad.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClaySurface(
                decoration: face,
                child: Padding(
                  padding: const EdgeInsets.all(ClaySpacing.regular),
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
                      if (title != null || message != null)
                        const SizedBox(height: ClaySpacing.regular),
                      for (final (i, a) in actions.indexed) ...[
                        if (i > 0) const SizedBox(height: ClaySpacing.small),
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

/// Puts Clay's toasts over [child]: short notes floating up from the foot of
/// the screen as small slabs of white clay, an action and a close ball at
/// their end. Wrap an app's pages in it (a `MaterialApp`'s builder) and show
/// one with [showClayToast].
///
/// ```dart
/// ClayToaster(child: child)
/// ```
class ClayToaster extends StatelessWidget {
  /// Toasts over [child].
  const ClayToaster({super.key, required this.child, this.style});

  /// The app.
  final Widget child;

  /// The toasts' own style, over [ClayThemeData.toastStyle]: `fill` the
  /// slab.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `depth` and
  /// `shadows`.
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
                          Text(
                            t.message,
                            style: theme.textTheme.body
                                .copyWith(
                                  fontSize: 15,
                                  height: 20 / 15,
                                  color: c.text,
                                )
                                .merge(layered.textStyle),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (t.actionLabel != null && details.runAction != null) ...[
                    const SizedBox(width: ClaySpacing.small),
                    ClayButton.text(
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

/// Shows a toast reading [message] under the nearest [ClayToaster], with an
/// action ([actionLabel], [onAction]) when given. It goes after [duration]
/// (never while the pointer or the focus rests on it): unless given, 4 s, or
/// 10 s with an action, time to reach its key. [persist] keeps it until it is
/// dismissed.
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

/// Cuts what runs past the foot of its box, and nothing else: a phone's sheet
/// runs a corner's height past the screen's foot, so only its top corners
/// show, and its shadow still falls above and beside it.
class _ClipBelow extends CustomClipper<Rect> {
  const _ClipBelow();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-size.width, -size.height, size.width * 2, size.height);

  @override
  bool shouldReclip(_ClipBelow oldClipper) => false;
}
