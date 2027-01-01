/// The panels over a page: [BrutalDialog], [BrutalSheet] with
/// [BrutalSheetPage], and the toasts of [BrutalToaster].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'lists.dart';
import 'route_theme.dart';
import 'shared/field_room.dart';
import 'shared/ruled_column.dart';
import 'shared/pointer_rule.dart';
import 'surface.dart';
import 'theme.dart';
import 'shared/slot.dart';

import 'shared/glyph_slot.dart';

/// An action at the bottom of a [BrutalDialog]. The default action has the
/// accent colour, or the danger colour with [isDestructiveAction].
///
/// ```dart
/// BrutalDialogAction(label: Text('Keep it'), onPressed: () => Navigator.pop(context))
/// ```
class BrutalDialogAction extends StatelessWidget {
  /// An action with a [label].
  const BrutalDialogAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.isDefaultAction = false,
    this.isDestructiveAction = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The label: a [Text] or any widget.
  final Widget label;

  /// Its style, over [BrutalThemeData.dialogActionStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `side`, `shape`, `padding`,
  /// `textStyle` and `mouseCursor`.
  final BrutalStyle? style;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// Whether it is the main action of the dialog; it then has the accent
  /// colour.
  final bool isDefaultAction;

  /// Whether the action destroys something; it is then in the danger colour.
  final bool isDestructiveAction;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final rest = isDefaultAction
        ? (isDestructiveAction ? c.danger : c.signal)
        : c.foreground.withValues(alpha: 0);
    final restWords = isDefaultAction
        ? (isDestructiveAction ? c.onDanger : c.onSignal)
        : (isDestructiveAction ? c.danger : c.foreground);
    return RawButton(
      mouseCursor: brutalCursor([style, theme.dialogActionStyle]),
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: brutalTextOf(label),
      excludeSemantics: brutalTextOf(label) != null,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.dialogActionStyle], states);
        final pressed = states.contains(WidgetState.pressed);
        final disabled = states.contains(WidgetState.disabled);
        final words =
            layered.foregroundColor ??
            (disabled
                ? c.disabled
                : pressed
                ? c.paper
                : restWords);
        return AnimatedBrutalSurface(
          motion: BrutalTheme.of(context).motion.color,
          decoration: layered.form(
            BrutalSurfaceDecoration(
              fill:
                  layered.backgroundColor ??
                  (disabled
                      ? c.foreground.withValues(alpha: 0)
                      : (pressed ? c.foreground : rest)),
              border: c.foreground.withValues(alpha: 0),
              foreground: words,
              borderWidth: 0,
            ),
          ),
          child: BrutalCellMark(
            states,
            focus: pressed || isDefaultAction ? words : c.foreground,
            ink: words,
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsets.symmetric(horizontal: BrutalSpacing.regular),
              child: Center(
                child: brutalSlot(
                  label,
                  layered
                      .text(theme.textTheme.label)
                      .copyWith(color: words, fontWeight: FontWeight.w700),
                  (w, s) => RawCapCenter(
                    capHeightFactor: BrutalTheme.of(context).capHeightFactor,
                    child: Text(
                      w,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: s,
                    ),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      )
      ..add(
        FlagProperty(
          'isDefaultAction',
          value: isDefaultAction,
          ifTrue: 'primary',
        ),
      )
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      );
  }
}

/// A dialog with a [title], a [content] and [actions]. Show it with
/// [showBrutalDialog].
///
/// The actions are side by side at its bottom. When a label doesn't fit, they
/// are one above the other, with the last one on top.
///
/// ```dart
/// BrutalDialog(title: Text('Cancel this ticket?'), content: const Text('Your seat goes back on sale.'), actions: [BrutalDialogAction(label: Text('Keep it'), onPressed: () => Navigator.pop(context)), BrutalDialogAction(label: Text('Cancel ticket'), isDefaultAction: true, isDestructiveAction: true, onPressed: () => Navigator.pop(context, true))])
/// ```
class BrutalDialog extends StatelessWidget {
  /// A dialog with a [title].
  const BrutalDialog({
    super.key,
    required this.title,
    this.icon,
    this.content,
    this.actions = const [],
    this.style,
  });

  /// An icon above the title.
  final Widget? icon;

  /// The title, a heading.
  final Widget title;

  /// The text below the title.
  final Widget? content;

  /// The actions, usually [BrutalDialogAction]s, with the main one last.
  final List<Widget> actions;

  /// The greatest width of a dialog.
  static const double maxWidth = 440;

  /// Its style, over [BrutalThemeData.dialogStyle].
  ///
  /// Uses `backgroundColor`, `sideColor` for the border and the lines between
  /// the actions, `foregroundColor`, `padding` for the title and the content,
  /// `textStyle` for the title, and `iconSize`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.dialogStyle], const {});
    final face = layered.on(
      BrutalSurfaceDecoration(
        fill: c.surface,
        border: theme.ruleColor,
        foreground: c.foreground,
        shadow: theme.shadowColor,
      ),
    );
    final pad =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.all(BrutalSpacing.large);
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: brutalTextOf(title),
      child: ConstrainedBox(
        constraints: layered.boxOf(const BoxConstraints(maxWidth: maxWidth)),
        child: BrutalSurface(
          decoration: face,
          // Its cells lie on the frame: they take its corners.
          clipBehavior: Clip.antiAlias,
          child: RawScrollingBody(
            minChildHeight: brutalFieldRoom(context),
            top: Padding(
              padding: pad.copyWith(bottom: 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (icon != null) ...[
                    IconTheme.merge(
                      data: IconThemeData(
                        size: layered.iconSize ?? 28,
                        color: face.foreground,
                      ),
                      child: icon!,
                    ),
                    const SizedBox(height: BrutalSpacing.medium),
                  ],
                  Semantics(
                    header: true,
                    child: brutalSlot(
                      title,
                      layered.text(
                        theme.textTheme.title.copyWith(color: face.foreground),
                      ),
                      (w, s) => Text(w, style: s),
                    ),
                  ),
                ],
              ),
            ),
            bottom: actions.isEmpty
                ? null
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BrutalRule(color: face.border),
                      // ui_core's action bar lays the cells: side by side in
                      // equal shares while every action's words fit its share,
                      // else one above another, full width, the main one on
                      // top. The rules between them are the dialog's ink
                      // showing through the bar's gaps.
                      ColoredBox(
                        color: face.border,
                        child: RawActionBar(
                          expanded: true,
                          spacing: theme.borderWidth,
                          overflowSpacing: theme.borderWidth,
                          children: [
                            for (final action in actions)
                              ColoredBox(
                                color: face.fill,
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minHeight: 56,
                                  ),
                                  child: action,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
            child: Padding(
              padding: pad.copyWith(
                top: content == null ? 0 : BrutalSpacing.medium,
              ),
              child: Align(
                alignment: AlignmentDirectional.topStart,
                heightFactor: 1,
                child: content == null
                    ? null
                    : DefaultTextStyle.merge(
                        style: theme.textTheme.body.copyWith(
                          color: face.foreground,
                        ),
                        child: content!,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(IntProperty('actions', actions.length));
  }
}

/// Shows the dialog of [builder], usually a [BrutalDialog], in the middle of
/// the window over a darker page.
///
/// Escape and the back button close it, and with [barrierDismissible] a tap
/// outside it too. A `PopScope` in the dialog can prevent that. The focus stays
/// in it, and returns to the widget that opened it. An on-screen keyboard
/// doesn't cover it.
///
/// ```dart
/// final cancel = await showBrutalDialog<bool>(context: context, builder: (context) => const BrutalDialog(title: Text('Cancel this ticket?')));
/// ```
Future<T?> showBrutalDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  final theme = BrutalTheme.of(context);
  final dressed = brutalRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      motion: RawMotion.spring(
        dampingRatio: BrutalTheme.of(context).motion.overlaySpring.dampingRatio,
        stiffness: BrutalTheme.of(context).motion.overlaySpring.stiffness,
      ),
      barrierDismissible: barrierDismissible,
      barrierLabel: RawWidgetsLocalizations.of(context)
          .modalBarrierDismissLabel,
      barrierColor: theme.colors.scrim,
      builder: (context, details) => dressed(
        RawAboveKeyboard(
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(BrutalSpacing.large),
                child: _Arrive(
                  animation: details.animation,
                  child: Builder(builder: builder),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

// A curve that holds a spring's overshoot to 0..1, for an opacity.
class _Clamp extends Curve {
  const _Clamp();

  @override
  double transformInternal(double t) => t.clamp(0.0, 1.0);
}

class _Arrive extends StatefulWidget {
  const _Arrive({required this.animation, required this.child, this.from});

  final Animation<double> animation;
  final Widget child;
  final Offset? from;

  @override
  State<_Arrive> createState() => _ArriveState();
}

class _ArriveState extends State<_Arrive> {
  late CurvedAnimation _eased = _curve();
  late CurvedAnimation _solid = _solidCurve();

  CurvedAnimation _curve() => CurvedAnimation(
    parent: widget.animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  // A flat face is never see-through for long: it is solid within the first
  // part of its move in and stays solid until the last part of its move out,
  // so the words beneath never show through it on the way. The spring can
  // pass 1 on its way; the fade holds there.
  CurvedAnimation _solidCurve() => CurvedAnimation(
    parent: widget.animation,
    curve: const Interval(0, 0.3, curve: _Clamp()),
  );

  @override
  void didUpdateWidget(_Arrive old) {
    super.didUpdateWidget(old);
    if (old.animation != widget.animation) {
      _eased.dispose();
      _solid.dispose();
      _eased = _curve();
      _solid = _solidCurve();
    }
  }

  @override
  void dispose() {
    _eased.dispose();
    _solid.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = rawReduceMotionOf(context);
    return FadeTransition(
      opacity: _solid,
      child: reduce
          ? widget.child
          : SlideTransition(
              position: Tween<Offset>(
                begin: widget.from ?? const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(_eased),
              child: widget.child,
            ),
    );
  }
}

/// Shows the sheet of [builder], usually a [BrutalSheet], over a darker page.
///
/// On a phone it comes up from the bottom of the window, and a drag down closes
/// it. In a window at least [dialogFrom] wide it is a dialog in the middle, 560
/// wide; null keeps it at the bottom.
///
/// Escape and the back button close it, and with [barrierDismissible] a tap
/// outside it too. The focus returns to the widget that opened it. An on-screen
/// keyboard doesn't cover it.
///
/// ```dart
/// showBrutalSheet<void>(context: context, builder: (context) => BrutalSheet(title: Text('Filter'), onClose: () => Navigator.pop(context), footer: [BrutalButton.filled(onPressed: apply, child: const Text('Show 12'))], child: const Text('Tonight')))
/// ```
Future<T?> showBrutalSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  double? dialogFrom = 600,
}) {
  final theme = BrutalTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  final dressed = brutalRouteTheme(context);
  return navigator.push<T>(
    _sheetRoute<T>(
      theme: theme,
      barrierLabel: words.modalBarrierDismissLabel,
      barrierDismissible: barrierDismissible,
      dialogFrom: dialogFrom,
      builder: (context) => dressed(
        Align(
          alignment: Alignment.bottomCenter,
          heightFactor: 1,
          child: Builder(builder: builder),
        ),
      ),
    ),
  );
}

// A sheet's route: ui_core's, on the overlays' spring (ζ 1, k 700: the
// 240 ms the sheet rose in before), over the look's scrim. A [BrutalSheet]
// in it takes the route's scroll controller, so its body hands drags over.
RawBottomSheetRoute<T> _sheetRoute<T>({
  required BrutalThemeData theme,
  required String barrierLabel,
  required WidgetBuilder builder,
  required double? dialogFrom,
  bool barrierDismissible = true,
  RouteSettings? settings,
}) => RawBottomSheetRoute<T>(
  // Clear of a phone's status bar, and over its navigation bar.
  useSafeArea: true,
  coversNavigationBar: true,
  dialogFrom: dialogFrom,
  motion: RawMotion.spring(
    dampingRatio: theme.motion.overlaySpring.dampingRatio,
    stiffness: theme.motion.overlaySpring.stiffness,
  ),
  settings: settings,
  barrierColor: theme.colors.scrim,
  barrierLabel: barrierLabel,
  barrierDismissible: barrierDismissible,
  builder: (context, details) => _SheetScroll(
    controller: details.scrollController,
    child: Builder(builder: builder),
  ),
);

// The scroll controller of the sheet route a [BrutalSheet] stands in.
class _SheetScroll extends InheritedWidget {
  const _SheetScroll({required this.controller, required super.child});

  final ScrollController controller;

  static ScrollController? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_SheetScroll>()?.controller;

  @override
  bool updateShouldNotify(_SheetScroll oldWidget) =>
      controller != oldWidget.controller;
}

/// A page of your router that is a sheet over the page below it. In go_router,
/// return it from the `pageBuilder` of a route, with `state.pageKey` as its
/// key.
///
/// On a phone it comes up from the bottom of the window. In a window at least
/// [dialogFrom] wide it is a dialog in the middle, 560 wide. It is 90% of the
/// window high, or as high as its content with [drawer]. A tap outside it,
/// Escape or a drag down closes it.
///
/// A page in it has a close button instead of a back button
/// ([RawRoutePresentation.sheet]).
///
/// ```dart
/// BrutalSheetPage<void>(key: state.pageKey, child: const AddPage())
/// ```
class BrutalSheetPage<T> extends Page<T> {
  /// A sheet with [child] in it.
  const BrutalSheetPage({
    required this.child,
    this.drawer = false,
    this.fullScreen = false,
    this.dialogFrom = 600,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  });

  /// The page in it, usually a `BrutalScreen`.
  final Widget child;

  /// Whether it is as high as its content, instead of 90% of the window.
  final bool drawer;

  /// Whether it covers the whole window, instead of being a sheet.
  final bool fullScreen;

  /// The width of the window from which it is a dialog in the middle; null
  /// keeps it at the bottom.
  final double? dialogFrom;

  @override
  Route<T> createRoute(BuildContext context) {
    final theme = BrutalTheme.of(context);
    // The page as it stands now: a router that updates the page in place
    // hands the route the new one.
    Widget current(BuildContext context) {
      final page = ModalRoute.of(context)?.settings;
      return page is BrutalSheetPage ? page.child : child;
    }

    final dressed = brutalRouteTheme(context, rootNavigator: false);
    Widget scoped(Widget child) => dressed(
      RawRoutePresentationScope(
        presentation: RawRoutePresentation.sheet,
        child: child,
      ),
    );
    if (fullScreen) {
      return _WholePageRoute<T>(
        settings: this,
        pageBuilder: (context, _, _) => scoped(
          Builder(
            builder: (context) => ColoredBox(
              color: BrutalTheme.of(context).colors.paper,
              child: current(context),
            ),
          ),
        ),
        transitionsBuilder: (context, animation, _, child) => _Arrive(
          animation: animation,
          from: const Offset(0, 0.25),
          child: child,
        ),
      );
    }
    return _sheetRoute<T>(
      theme: theme,
      settings: this,
      dialogFrom: dialogFrom,
      barrierLabel: RawWidgetsLocalizations.of(context)
          .modalBarrierDismissLabel,
      builder: (context) => scoped(
        Align(
          alignment: Alignment.bottomCenter,
          heightFactor: 1,
          child: _SheetFrame(drawer: drawer, child: current(context)),
        ),
      ),
    );
  }
}

// A [BrutalSheetPage] that is raised as a whole page.
class _WholePageRoute<T> extends PageRouteBuilder<T> with RawPageRouteTimes<T> {
  _WholePageRoute({
    required super.pageBuilder,
    required super.transitionsBuilder,
    super.settings,
  }) : super(fullscreenDialog: true);

  @override
  Duration get motionDuration => const Duration(milliseconds: 240);

  @override
  Duration get reverseMotionDuration => const Duration(milliseconds: 200);
}

/// The surface of a sheet page. From 600 it is a panel with a border and a
/// shadow, and the page in it is laid out as on a phone.
class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.drawer, required this.child});

  final bool drawer;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([theme.bottomSheetStyle], const {});
    final face = layered.on(
      BrutalSurfaceDecoration(
        fill: c.surface,
        border: theme.ruleColor,
        foreground: c.foreground,
        shadow: theme.shadowColor,
      ),
    );
    final media = MediaQuery.of(context);
    final framed = media.size.width >= 600;
    final tall = media.size.height * 0.9;
    final width = framed ? 560.0 : media.size.width;
    final screen = MediaQuery(
      data: media.copyWith(
        size: Size(width, media.size.height),
        padding: media.padding.copyWith(
          top: 0,
          left: framed ? 0 : null,
          right: framed ? 0 : null,
          bottom: framed ? 0 : null,
        ),
        viewPadding: media.viewPadding.copyWith(top: 0),
        // The frame stands clear of the keyboard; the screen need not.
        viewInsets: EdgeInsets.zero,
      ),
      child: child,
    );
    final sized = ConstrainedBox(
      // The page goes from one face to the other as the window changes.
      key: GlobalObjectKey(context),
      constraints: BoxConstraints(maxWidth: width, maxHeight: tall),
      child: SizedBox(height: drawer ? null : tall, child: screen),
    );
    return Padding(
      padding: EdgeInsets.only(
        bottom:
            media.viewInsets.bottom +
            (framed && !RawBottomSheetRoute.isDialogOf(context)
                ? BrutalSpacing.large
                : 0),
      ),
      child: framed
          ? BrutalSurface(
              decoration: face,
              clipBehavior: Clip.antiAlias,
              child: sized,
            )
          : ColoredBox(
              color: face.fill,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 2 * theme.borderWidth,
                    child: ColoredBox(color: face.border),
                  ),
                  Flexible(child: sized),
                ],
              ),
            ),
    );
  }
}

/// A panel with a [title], a close button, content that scrolls and buttons in
/// its [footer]. Show it with [showBrutalSheet].
///
/// On a phone it is as wide as the window, and from 600 on 560 wide, with a
/// border and a shadow. It is as high as its content, at most 85% of the
/// window.
///
/// ```dart
/// BrutalSheet(title: Text('Filter'), onClose: () => Navigator.pop(context), child: const Text('Tonight'))
/// ```
class BrutalSheet extends StatelessWidget {
  /// A sheet with a [child] or with [slivers].
  const BrutalSheet({
    super.key,
    this.title,
    this.onClose,
    this.closeLabel,
    this.controller,
    this.child,
    this.slivers,
    this.footer = const [],
    this.style,
  }) : assert(
         (child == null) != (slivers == null),
         'a sheet takes a child or slivers',
       );

  /// Its title, a heading.
  final Widget? title;

  /// Called when its close button is pressed; null shows no close button.
  final VoidCallback? onClose;

  /// The label of the close button for a screen reader; null uses "Close" in
  /// the reader's language.
  final String? closeLabel;

  /// The scroll controller of its content. Null uses that of the sheet's route,
  /// so that a drag on the content moves the sheet.
  final ScrollController? controller;

  /// The content as one widget. Give this or [slivers].
  final Widget? child;

  /// The content as slivers. Give this or [child].
  final List<Widget>? slivers;

  /// The widgets below the content, one under the other.
  final List<Widget> footer;

  /// Its style, over [BrutalThemeData.bottomSheetStyle].
  ///
  /// Uses `backgroundColor`, `sideColor` for the border and the lines,
  /// `foregroundColor`, `padding` for the content and `textStyle` for the
  /// title.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.bottomSheetStyle], const {});
    final face = layered.on(
      BrutalSurfaceDecoration(
        fill: c.surface,
        border: theme.ruleColor,
        foreground: c.foreground,
        shadow: theme.shadowColor,
      ),
    );
    final size = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    final framed = size.width >= 600;
    final words = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    // Clear of a phone's home bar at its end: what scrolls runs on to the
    // screen's bottom.
    final padding =
        (layered.padding(direction) ??
            const EdgeInsets.all(BrutalSpacing.large)) +
        EdgeInsets.only(bottom: framed || footer.isNotEmpty ? 0 : pad.bottom);
    final controller = this.controller ?? _SheetScroll.maybeOf(context);
    // Framed at the window's foot it keeps clear of it.
    final afoot =
        framed &&
        controller != null &&
        !RawBottomSheetRoute.isDialogOf(context);
    final body = DefaultTextStyle.merge(
      style: theme.textTheme.body.copyWith(color: face.foreground),
      child: slivers == null
          ? Padding(padding: padding, child: child)
          : CustomScrollView(
              controller: controller,
              shrinkWrap: true,
              slivers: [
                SliverPadding(
                  padding: padding,
                  sliver: SliverMainAxisGroup(slivers: slivers!),
                ),
              ],
            ),
    );
    final header = title == null && onClose == null
        ? null
        // The head is as tall as its title, which wraps as a dialog's does;
        // the close cell stands its whole height.
        : Stack(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: 56,
                  minWidth: double.infinity,
                ),
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: BrutalSpacing.large,
                    end: onClose == null ? 0 : 56 + theme.borderWidth,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    heightFactor: 1,
                    child: title == null
                        ? null
                        : Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: BrutalSpacing.small,
                            ),
                            child: Semantics(
                              header: true,
                              child: brutalSlot(
                                title!,
                                layered.text(
                                  theme.textTheme.title.copyWith(
                                    color: face.foreground,
                                  ),
                                ),
                                (w, s) => Text(
                                  w,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: s,
                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                  ),
                ),
              ),
              if (onClose != null)
                PositionedDirectional(
                  top: 0,
                  bottom: 0,
                  end: 0,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BrutalRule(vertical: true, color: face.border),
                      SizedBox(
                        width: 56,
                        child: _CloseCell(
                          label: closeLabel ?? words.closeButtonLabel,
                          onPressed: onClose!,
                          words: face.foreground,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
    final panel = LayoutBuilder(
      // What is in it goes from one face to the other as the window changes.
      key: GlobalObjectKey(context),
      builder: (context, constraints) => RawScrollingBody(
        // Given a height, the body takes what the head and foot leave.
        expand: constraints.minHeight > 0,
        // Slivers scroll by themselves.
        controller: slivers == null ? controller : null,
        childMayScroll: slivers != null,
        minChildHeight: brutalFieldRoom(context),
        top: header == null
            ? null
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  header,
                  BrutalRule(color: face.border),
                ],
              ),
        bottom: footer.isNotEmpty
            ? Padding(
                padding: EdgeInsets.fromLTRB(
                  BrutalSpacing.large,
                  0,
                  BrutalSpacing.large,
                  BrutalSpacing.large + (framed ? 0 : pad.bottom),
                ),
                // A child that draws nothing adds no gap.
                child: BrutalRuledColumn(
                  gap: BrutalSpacing.medium,
                  children: footer,
                ),
              )
            : null,
        child: body,
      ),
    );
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: brutalTextOf(title),
      child: ConstrainedBox(
        constraints: layered.boxOf(
          BoxConstraints(
            maxWidth: framed ? 560 : double.infinity,
            maxHeight: size.height * 0.85,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.only(bottom: afoot ? BrutalSpacing.large : 0),
          child: framed
              ? BrutalSurface(
                  decoration: face,
                  clipBehavior: Clip.antiAlias,
                  child: panel,
                )
              // The heavy rule is its top edge, so a height it is given
              // (a presenter that drags it) reaches its panel whole.
              : Container(
                  decoration: BoxDecoration(
                    color: face.fill,
                    border: Border(
                      top: BorderSide(
                        color: face.border,
                        width: 2 * theme.borderWidth,
                      ),
                    ),
                  ),
                  child: panel,
                ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(FlagProperty('onClose', value: onClose != null, ifTrue: 'closes'))
      ..add(IntProperty('footer', footer.length, defaultValue: 0));
  }
}

/// The square close button of a sheet.
class _CloseCell extends StatelessWidget {
  const _CloseCell({
    required this.label,
    required this.onPressed,
    required this.words,
  });

  final String label;
  final VoidCallback onPressed;
  final Color words;

  @override
  Widget build(BuildContext context) {
    final c = BrutalTheme.of(context).colors;
    return RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      builder: (context, states, _) {
        final lit = states.contains(WidgetState.pressed);
        return AnimatedBrutalSurface(
          motion: BrutalTheme.of(context).motion.color,
          decoration: BrutalSurfaceDecoration(
            fill: lit ? c.foreground : c.foreground.withValues(alpha: 0),
            border: c.foreground.withValues(alpha: 0),
            foreground: lit ? c.paper : words,
            borderWidth: 0,
          ),
          child: BrutalCellMark(
            states,
            focus: lit ? c.paper : c.foreground,
            ink: lit ? c.paper : words,
            child: Center(
              child: brutalGlyph(context, RawGlyph.close, size: 24),
            ),
          ),
        );
      },
    );
  }
}

/// Shows toasts over [child]. Put it in the `builder` of your app, above the
/// navigator, and show a toast with [showBrutalToast].
///
/// ```dart
/// BrutalToaster(child: app)
/// ```
class BrutalToaster extends StatelessWidget {
  /// Shows toasts over [child].
  const BrutalToaster({super.key, required this.child, this.style});

  /// The app.
  final Widget child;

  /// The style of its toasts, over [BrutalThemeData.toastStyle].
  ///
  /// Uses `backgroundColor`, `sideColor` for the border, `foregroundColor` for
  /// the text, the lines and the icon, `padding` for the text and `textStyle`
  /// for the message.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) => RawToaster(
    motion: RawMotion.spring(
      dampingRatio: BrutalTheme.of(context).motion.overlaySpring.dampingRatio,
      stiffness: BrutalTheme.of(context).motion.overlaySpring.stiffness,
    ),
    constraints: RawStyleOf([
      style,
      BrutalTheme.of(context).toastStyle,
    ], const {}).boxOf(const BoxConstraints(maxWidth: 480)),
    gap: BrutalSpacing.medium,
    toastBuilder: (context, details) => _Toast(details, style),
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
    );
  }
}

class _Toast extends StatelessWidget {
  const _Toast(this.details, this.style);

  final RawToastDetails details;
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final t = details.toast;
    final layered = RawStyleOf([style, theme.toastStyle], const {});
    // A raised Brutal surface, as a dialog, a menu and a list are: the
    // surface in the ink rule, on the hard ink shadow.
    final block = layered.backgroundColor ?? c.surface;
    final ink =
        layered.foregroundColor ??
        (block == c.surface ? c.foreground : c.onColor(block));
    final words = RawWidgetsLocalizations.of(context);
    Widget cell({
      required String label,
      required VoidCallback onPressed,
      required Widget Function(Color words) child,
      double? width,
    }) => SizedBox(
      width: width,
      child: RawButton(
        onPressed: onPressed,
        semanticLabel: label,
        builder: (context, states, _) {
          final lit = states.contains(WidgetState.pressed);
          final fg = lit ? block : ink;
          return AnimatedBrutalSurface(
            motion: BrutalTheme.of(context).motion.color,
            decoration: layered.form(
              BrutalSurfaceDecoration(
                fill: lit ? ink : ink.withValues(alpha: 0),
                border: ink.withValues(alpha: 0),
                foreground: fg,
                borderWidth: 0,
              ),
            ),
            child: BrutalCellMark(
              states,
              focus: fg,
              ink: fg,
              child: Center(child: child(fg)),
            ),
          );
        },
      ),
    );
    final rule = BrutalRule(vertical: true, color: ink);
    final opacity = details.animation.drive(
      Animatable<double>.fromCallback((v) => v.clamp(0.0, 1.0)),
    );
    return FadeTransition(
      opacity: opacity,
      child: Semantics(
        liveRegion: true,
        container: true,
        child: BrutalSurface(
          decoration: layered.form(
            BrutalSurfaceDecoration(
              fill: block,
              border:
                  layered.side?.color ?? layered.sideColor ?? theme.ruleColor,
              foreground: ink,
              shadow: theme.shadowColor,
              focus: details.focused
                  ? theme.focusColorOn(c.foreground)
                  : c.foreground.withValues(alpha: 0),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(
                          horizontal: BrutalSpacing.regular,
                          vertical: BrutalSpacing.medium,
                        ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (t.title != null)
                          Text(
                            t.title!,
                            style: theme.textTheme.label.copyWith(
                              color: ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        Text(
                          t.message,
                          style: layered.text(
                            theme.textTheme.body.copyWith(color: ink),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (t.actionLabel != null && details.runAction != null) ...[
                  rule,
                  cell(
                    label: t.actionLabel!,
                    onPressed: details.runAction!,
                    child: (fg) => Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: BrutalSpacing.regular,
                      ),
                      child: Text(
                        t.actionLabel!,
                        style: theme.textTheme.label.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                          decorationColor: fg,
                          decorationThickness: theme.borderWidth,
                        ),
                      ),
                    ),
                  ),
                ],
                rule,
                cell(
                  label: words.closeButtonLabel,
                  onPressed: details.dismiss,
                  width: 52,
                  child: (fg) =>
                      brutalGlyph(context, RawGlyph.close, size: 20, color: fg),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows a toast with a [message] in the nearest [BrutalToaster], with a button
/// when it has an [actionLabel].
///
/// It goes away after [duration]: 4 seconds by default, or 10 with an action.
/// It waits while the pointer is over it or it has the keyboard focus. With
/// [persist] it stays until it is closed.
///
/// ```dart
/// showBrutalToast(context, 'Ticket cancelled', actionLabel: 'Undo', onAction: () {})
/// ```
RawToastController showBrutalToast(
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
