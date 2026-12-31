/// Dialogs, sheets, menus, tooltips and messages.
library;

import 'package:ui_core/ui_core.dart';

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'balloons.dart';
import 'controls.dart';
import 'parts/menu_open.dart';
import 'parts/menu_rows.dart' show comicIconColumn;
import 'parts/option_row.dart';
import 'parts/pop.dart';
import 'frames.dart';
import 'localizations.dart';
import 'press.dart';
import 'theme.dart';
import 'component_themes.dart';
import 'styled.dart';
import 'rows.dart';
import 'layout.dart';
import 'tell.dart';
import 'tones.dart';
import 'parts/footer_clear.dart';
import 'parts/list_open.dart';
import 'parts/message_line.dart';
import 'parts/cap_label.dart';
import 'ink.dart' show ComicDots, ComicScreen;
import 'parts/lettering.dart' show comicDisplayFor;
import 'parts/lettered.dart';
import 'parts/track.dart';
import 'parts/style_guard.dart';
import 'knobs.dart' show ComicSpace;
import 'parts/corners.dart';
import 'parts/content.dart';
import 'parts/field_room.dart';
import 'parts/glyph_box.dart';
import 'parts/glyph.dart';
import 'parts/route_theme.dart';

class _Carried {
  _Carried(BuildContext context, NavigatorState navigator)
    : this.into(context, navigator.context);

  // What [context] reads, carried into a part built under [to], one of its ancestors.
  _Carried.into(BuildContext context, BuildContext to)
    : themes = InheritedTheme.capture(from: comicThemesFrom(context), to: to),
      direction = Directionality.of(context),
      locale = Localizations.maybeLocaleOf(context),
      motion = ComicMotion.of(context),
      scrim = ComicTheme.of(context).colors.scrim,
      words = ComicLocalizations.of(context);
  final CapturedThemes themes;

  final TextDirection direction;
  final Locale? locale;
  final ComicMotion motion;
  final Color scrim;
  final ComicLocalizations words;

  Widget wrap(BuildContext context, Widget child) => Localizations.override(
    context: context,
    locale: locale,
    delegates: [_WordsDelegate(words)],
    child: themes.wrap(
      ComicRouteDefaults(
        child: Directionality(textDirection: direction, child: child),
      ),
    ),
  );
}

/// Gives a route on [navigator] the theme, text direction and language of
/// [context].
Widget Function(BuildContext, Widget) comicCarryTo(
  BuildContext context,
  NavigatorState navigator,
) => _Carried(context, navigator).wrap;

class _WordsDelegate extends LocalizationsDelegate<ComicLocalizations> {
  const _WordsDelegate(this.words);
  final ComicLocalizations words;
  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<ComicLocalizations> load(Locale locale) => SynchronousFuture(words);
  @override
  bool shouldReload(_WordsDelegate old) => !identical(words, old.words);
}

class _ComicRoute<T> extends PopupRoute<T> with ComicScreenedRoute<T> {
  _ComicRoute({
    required this.carried,
    required this.builder,
    required this.dismissible,
    required this.closeLabel,
    required this.dimBackground,
    this.drawer = false,
  }) : super(
         requestFocus: true,
         traversalEdgeBehavior: TraversalEdgeBehavior.closedLoop,
       );
  final _Carried carried;
  final WidgetBuilder builder;
  final bool dismissible;
  final bool dimBackground;

  /// Whether it comes from the side, at the full height of the window.
  final bool drawer;
  final String closeLabel;
  @override
  bool get barrierDismissible => dismissible;
  @override
  String get barrierLabel => closeLabel;
  // The page behind is screened (law 1): Ben-Day dots swell over it as the layer comes in, over an overprint of the
  // ground in dark mode, and the barrier under them takes the presses.
  @override
  Color? get barrierColor => null;

  @override
  Color? get screenColor => dimBackground ? carried.scrim : null;
  @override
  Duration get transitionDuration =>
      drawer ? carried.motion.travel : carried.motion.raise;
  @override
  Duration get reverseTransitionDuration => carried.motion.leave;

  bool _escape(KeyEvent event) {
    if (isCurrent &&
        event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      navigator?.maybePop();
      return true;
    }
    return false;
  }

  @override
  void install() {
    super.install();
    HardwareKeyboard.instance.addHandler(_escape);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_escape);
    super.dispose();
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => carried.wrap(
    context,
    Builder(
      builder: (context) => drawer
          ? _DrawerFrame(child: Builder(builder: builder))
          : builder(context),
    ),
  );
  // Motion is drawn, never faded (law 6): every frame of a raised layer is printed at full ink. A drawer travels
  // in from its edge and stops there, its overshoot held at the edge so it never comes loose from it; a menu pops
  // in, its overshoot a short bounce in place.
  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final travel = CurveTween(curve: _HeldAtEdge(carried.motion.enter));
    if (drawer) {
      return SlideTransition(
        position: Tween(
          begin: Offset(
            Directionality.of(context) == TextDirection.rtl ? 1 : -1,
            0,
          ),
          end: Offset.zero,
        ).chain(travel).animate(animation),
        child: child,
      );
    }
    return ScaleTransition(
      scale: Tween(
        begin: .92,
        end: 1.0,
      ).chain(CurveTween(curve: carried.motion.enter)).animate(animation),
      child: child,
    );
  }
}

/// A [curve] that never goes past its end.
class _HeldAtEdge extends Curve {
  const _HeldAtEdge(this.curve);
  final Curve curve;
  @override
  double transformInternal(double t) => math.min(curve.transform(t), 1);
}

Future<T?> _raise<T>(
  BuildContext context,
  WidgetBuilder builder, {
  bool drawer = false,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
  bool dimBackground = true,
  String? closeLabel,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final carried = _Carried(context, navigator);
  return navigator.push<T>(
    _ComicRoute<T>(
      carried: carried,
      builder: builder,
      dismissible: barrierDismissible,
      closeLabel:
          closeLabel ?? RawWidgetsLocalizations.of(context).closeButtonLabel,
      dimBackground: dimBackground,
      drawer: drawer,
    ),
  );
}

class _DrawerFrame extends StatelessWidget {
  const _DrawerFrame({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: SizedBox(
        // A strip of the page stays to press on.
        width: math.min(320, math.max(0, width - 56)),
        height: double.infinity,
        child: SafeArea(right: false, left: false, child: child),
      ),
    );
  }
}

/// Opens a navigation drawer from the side, for a phone. Completes with the
/// value given to [Navigator.pop].
///
/// ```dart
/// showComicNavigationDrawer<int>(context, builder: (context) => ComicNavigationDrawer(destinations: items, selectedIndex: at, onDestinationSelected: (i) => Navigator.of(context).pop(i)))
/// ```
Future<T?> showComicNavigationDrawer<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool useRootNavigator = true,
  String? closeLabel,
}) => _raise<T>(
  context,
  builder,
  drawer: true,
  useRootNavigator: useRootNavigator,
  closeLabel: closeLabel,
);

/// Opens a dialog and completes with the value given to [Navigator.pop].
///
/// With [barrierDismissible] false, a press beside it doesn't close it; Escape
/// and back still do.
///
/// ```dart
/// showComicDialog<void>(context, builder: (_) => ComicDialog(title: Text('Keep this issue?')))
/// ```
Future<T?> showComicDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
  String? closeLabel,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final carry = comicCarryTo(context, navigator);
  return navigator.push<T>(
    ComicDialogRoute<T>(
      screenColor: ComicTheme.of(context).colors.scrim,
      barrierDismissible: barrierDismissible,
      barrierLabel:
          closeLabel ?? RawWidgetsLocalizations.of(context).closeButtonLabel,
      builder: (context) => carry(context, Builder(builder: builder)),
    ),
  );
}

/// A dialog with a title, a text and buttons. Open it with [showComicDialog].
///
/// ```dart
/// ComicDialog(title: Text('Remove issue?'), message: Text('This cannot be undone.'), actions: [ComicButton.filled(onPressed: remove, child: Text('Remove'))])
/// ```
class ComicDialog extends StatelessWidget {
  /// A dialog with [title].
  const ComicDialog({
    super.key,
    this.style,
    required this.title,
    this.message,
    this.content = const [],
    this.actions = const [],
    this.tone,
    this.icon,
    this.lettered = true,
  });

  /// The title. It is also the name of the dialog for a screen reader.
  final Widget title;

  /// Whether the title is in capital letters, in the font for titles. Set false
  /// for names, such as the name of a file.
  final bool lettered;

  /// Its state, which adds an icon above the text; null for none.
  final ComicTone? tone;

  /// An icon in place of that of [tone].
  final Widget? icon;

  /// A short text below the title.
  final Widget? message;

  /// The content below the text, such as fields.
  final List<Widget> content;

  /// The buttons, the main one last. Without room for a row they are one above
  /// the other, with the main one on top.
  final List<Widget> actions;

  /// Its style, over [ComicComponentThemes.dialogStyle].
  final ComicStyle? style;
  @override
  Widget build(BuildContext context) => _ModalPanel(
    style: style,
    title: comicTextOf(title),
    lettered: lettered,
    children: [
      if (icon != null || tone != null)
        ExcludeSemantics(child: icon ?? ComicToneMark(tone!)),
      if (message != null)
        comicText(message!, ComicTheme.of(context).type.body),
      ...content,
      if (actions.isNotEmpty)
        // The actions stand at the trailing end in reading order, the confirming one last, as Material's and
        // Cupertino's dialogs set theirs; stacked, one column at the dialog's width, the confirming one on top.
        RawActionBar(
          spacing: ComicSpace.close,
          overflowSpacing: ComicSpace.close,
          children: actions,
        ),
    ],
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        FlagProperty(
          'lettered',
          value: lettered,
          ifFalse: 'as written',
          defaultValue: true,
        ),
      )
      ..add(EnumProperty<ComicTone>('tone', tone, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

class _ModalPanel extends StatelessWidget {
  const _ModalPanel({
    this.title,
    required this.children,
    this.style,
    this.lettered = true,
  });
  final ComicStyle? style;
  final String? title;
  final bool lettered;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context), t = ComicTheme.of(context);
    // 520 is as wide as words read well; content that needs more asks for it.
    final asked = comicStyleOf([
      style,
      t.components.dialogStyle,
    ], const {}).maximumSize?.width;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          ComicSpace.gap,
          ComicSpace.gap,
          ComicSpace.gap,
          media.viewInsets.bottom + 16,
        ),
        child: Align(
          alignment: Alignment.center,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: asked != null && asked.isFinite
                  ? math.max(520, asked + comicRaisedPlate * t.depth)
                  : 520,
              maxHeight: math.max(
                0,
                media.size.height -
                    media.viewInsets.bottom -
                    media.padding.vertical -
                    32,
              ),
            ),
            child: Semantics(
              scopesRoute: true,
              explicitChildNodes: true,
              child: SingleChildScrollView(
                // The panel stands on its print, which the scroll view would clip: the print's room is inside it.
                padding: EdgeInsetsDirectional.only(
                  end: comicRaisedPlate * t.depth,
                  bottom: comicRaisedPlate * t.depth,
                ),
                child: _RaisedFrame(
                  style: style,
                  theme: t.components.dialogStyle,
                  corner: RawCorner.large,
                  plate: true,
                  child: ComicColumn(
                    gap: 16,
                    skipEmpty: true,
                    children: [
                      if (title != null)
                        Semantics(
                          namesRoute: true,
                          header: true,
                          child: lettered
                              ? ComicCapLabel(
                                  child: Text(
                                    title!,
                                    style: comicDisplayFor(
                                      title!,
                                      t.type.panel,
                                      locale: Localizations.maybeLocaleOf(
                                        context,
                                      ),
                                    ),
                                  ),
                                )
                              // As written, in the text face at a heading's
                              // weight: a name keeps its own letters.
                              : Text(
                                  title!,
                                  style: t.type.text(
                                    t.desk ? 24 : 20,
                                    1.25,
                                    weight: FontWeight.w800,
                                  ),
                                ),
                        ),
                      ...children,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens a sheet from the bottom edge. The user can drag it down to close it.
///
/// In a window at least [dialogFrom] wide it is a dialog in the middle; null
/// keeps it at the bottom. It covers the navigation bar of an app shell, unless
/// [useRootNavigator] is false.
///
/// ```dart
/// showComicBottomSheet<void>(context, builder: (_) => ComicBottomSheet(title: Text('Details'), child: Text('Issue 12')))
/// ```
Future<T?> showComicBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
  String? closeLabel,
  double? dialogFrom = 600,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final carry = comicCarryTo(context, navigator);
  return navigator.push<T>(
    ComicBottomSheetRoute<T>(
      dialogFrom: dialogFrom,
      screenColor: ComicTheme.of(context).colors.scrim,
      barrierDismissible: barrierDismissible,
      barrierLabel:
          closeLabel ?? RawWidgetsLocalizations.of(context).closeButtonLabel,
      builder: (context, sheet) => carry(
        context,
        _SheetScope(
          sheet: sheet,
          child: SafeArea(
            top: false,
            bottom: false,
            child: LayoutBuilder(
              builder: (context, room) => ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: math.max(48, room.maxHeight - 24),
                ),
                child: Builder(builder: builder),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

// The open sheet round a ComicBottomSheet, whose scroll view takes the sheet's controller (the hand-over to its drag).
class _SheetScope extends InheritedWidget {
  const _SheetScope({required this.sheet, required super.child});
  final RawBottomSheetDetails sheet;

  static ScrollController? scrollOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_SheetScope>()
      ?.sheet
      .scrollController;

  @override
  bool updateShouldNotify(_SheetScope old) =>
      sheet.scrollController != old.sheet.scrollController;
}

/// The route of a dialog. Use [showComicDialog] to open one.
class ComicDialogRoute<T> extends RawModalDialogRoute<T> {
  /// A route for the dialog that [builder] builds.
  ComicDialogRoute({
    required Color screenColor,
    required WidgetBuilder builder,
    super.barrierDismissible,
    super.barrierLabel,
    super.settings,
  }) : super(
         motion: const RawMotion.spring(dampingRatio: .6, stiffness: 900),
         barrierBuilder: (context, animation) =>
             ComicScreenScrim(animation: animation, color: screenColor),
         builder: (context, dialog) =>
             _Pop(animation: dialog.animation, child: builder(context)),
       );

  @override
  Simulation createSimulation({required bool forward}) {
    final way = super.createSimulation(forward: forward);
    return forward ? way : _CutAway(way);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}

// A panel's way out, over once no more than [seen] of it is left. Nothing fades
// here: until its spring had ended, the panel would stand there at full ink.
class _CutAway extends Simulation {
  _CutAway(this.way) : super(tolerance: way.tolerance);

  final Simulation way;

  // Under half a pixel of a panel's pop or rise.
  static const double seen = .02;

  // The time after which it stays within that: the spring swings back past it.
  late final double _end = () {
    const step = .004;
    var last = 0.0;
    for (var t = 0.0; t < 5 && !way.isDone(t); t += step) {
      if (way.x(t).abs() > seen) last = t + step;
    }
    return last;
  }();

  @override
  double x(double time) => way.x(time);

  @override
  double dx(double time) => way.dx(time);

  @override
  bool isDone(double time) => time >= _end || way.isDone(time);

  // A toast, which the toaster takes away when its spring has ended.
  static Widget toast(Animation<double> animation, Widget child) =>
      AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (context, child) => Opacity(
          opacity:
              animation.status == AnimationStatus.reverse &&
                  animation.value <= seen
              ? 0
              : 1,
          child: child,
        ),
      );
}

// The face's pop: .92 to 1 on the route's presence, which passes 1 and comes back. A theme's still motion holds it.
class _Pop extends StatelessWidget {
  const _Pop({required this.animation, required this.child});
  final Animation<double> animation;
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      ComicMotion.of(context).raise == Duration.zero
      ? child
      : AnimatedBuilder(
          animation: animation,
          builder: (context, child) =>
              Transform.scale(scale: .92 + .08 * animation.value, child: child),
          child: child,
        );
}

/// The route of a sheet. Use [showComicBottomSheet] to open one.
///
/// In a window at least [dialogFrom] wide, 600 by default, it is a dialog in
/// the middle; null keeps it at the bottom.
class ComicBottomSheetRoute<T> extends RawBottomSheetRoute<T> {
  /// A route for the sheet that [builder] builds.
  ComicBottomSheetRoute({
    required Color screenColor,
    required super.builder,
    super.barrierDismissible,
    super.barrierLabel,
    super.settings,
    super.dialogFrom = 600,
  }) : super(
         // Over the navigation bar, as on every phone.
         coversNavigationBar: true,
         useSafeArea: true,
         motion: const RawMotion.spring(dampingRatio: .75, stiffness: 600),
         barrierBuilder: (context, animation) =>
             ComicScreenScrim(animation: animation, color: screenColor),
       );

  /// The greatest width of the sheet.
  static const double maxWidth = 640;

  // In the middle it goes as a dialog does; at the bottom it slides away.
  @override
  Simulation createSimulation({required bool forward}) {
    final way = super.createSimulation(forward: forward);
    final from = dialogFrom;
    final window = navigator!.context
        .getInheritedWidgetOfExactType<MediaQuery>()
        ?.data
        .size
        .width;
    return forward || from == null || window == null || window < from
        ? way
        : _CutAway(way);
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Align(
    alignment: Alignment.bottomCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: maxWidth),
      child: super.buildPage(context, animation, secondaryAnimation),
    ),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}

ShapeDecoration _sheetPaint(
  Color color,
  ShapeBorder shape, {
  required bool atBottom,
}) => atBottom
    ? _AtBottom(color: color, shape: shape)
    : ShapeDecoration(color: color, shape: shape);

// A panel on the screen's bottom, painted on past it: its line and its corners
// there are out of sight.
class _AtBottom extends ShapeDecoration {
  const _AtBottom({super.color, required super.shape});

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _AtBottomPainter(super.createBoxPainter(onChanged));
}

class _AtBottomPainter extends BoxPainter {
  _AtBottomPainter(this._panel);

  final BoxPainter _panel;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final box = configuration.size!;
    _panel.paint(
      canvas,
      offset,
      configuration.copyWith(size: Size(box.width, box.height + 48)),
    );
  }

  @override
  void dispose() {
    _panel.dispose();
    super.dispose();
  }
}

/// A sheet with a title, content and buttons. Open it with
/// [showComicBottomSheet].
///
/// ```dart
/// ComicBottomSheet(title: Text('Details'), child: Text('Issue 12'))
/// ```
class ComicBottomSheet extends StatelessWidget {
  /// A sheet with [child] or [slivers]; give one of them.
  const ComicBottomSheet({
    super.key,
    this.style,
    this.title,
    this.child,
    this.slivers,
    this.controller,
    this.actions = const [],
    this.onClose,
    this.closeLabel,
    this.showClose = true,
  }) : assert((child == null) != (slivers == null));

  /// The title.
  final Widget? title;

  /// The content.
  final Widget? child;

  /// The content as slivers, such as for a long list, instead of [child].
  final List<Widget>? slivers;

  /// The scroll controller of the content. When null, a drag on the content can
  /// also move the sheet.
  final ScrollController? controller;

  /// The buttons at the bottom, the main one last.
  final List<Widget> actions;

  /// Called by the close button, instead of closing the sheet.
  final VoidCallback? onClose;

  /// The name of the close button for a screen reader; "Close" in the app's
  /// language when null.
  final String? closeLabel;

  /// Whether it has a close button. With [onClose] it always has one.
  final bool showClose;

  /// Its style, over [ComicComponentThemes.sheetStyle].
  ///
  /// Doesn't use `foregroundColor` and `textStyle`.
  final ComicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context),
        safe = MediaQuery.paddingOf(context).bottom;
    final look = comicStyleOf([style, t.components.sheetStyle], const {}),
        rim = comicBorderSide(
          t,
          comicStyleOf([style, t.components.sheetStyle], const {}),
          t.colors.darkModeLine,
          3,
        );
    final own = controller ?? _SheetScope.scrollOf(context);
    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      child: comicSized(
        look,
        AnimatedComicShape(
          shape: comicPartShape(t, look, RawCorner.large),
          builder: (context, shape) => DecoratedBox(
            decoration: _sheetPaint(
              look.backgroundColor ?? t.colors.card,
              (shape ?? const RoundedRectangleBorder()).copyWith(side: rim),
              atBottom:
                  _SheetScope.scrollOf(context) != null &&
                  !RawBottomSheetRoute.isDialogOf(context),
            ),
            child: Padding(
              padding: (shape?.dimensions ?? EdgeInsets.zero).add(
                shape == null ? EdgeInsets.zero : EdgeInsets.all(rim.width + 6),
              ),
              child: LayoutBuilder(
                builder: (context, box) => RawScrollingBody(
                  controller: slivers == null ? own : null,
                  expand: box.hasTightHeight,
                  // Slivers scroll by themselves.
                  childMayScroll: slivers != null,
                  minChildHeight: comicFieldRoom(context),
                  top: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: ComicSpace.close),
                      if (title != null || onClose != null || showClose)
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            16,
                            0,
                            8,
                            8,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: title == null
                                    ? const SizedBox.shrink()
                                    : Semantics(
                                        header: true,
                                        namesRoute: true,
                                        child: ComicCapLabel(
                                          child: comicText(
                                            title!,
                                            comicDisplayFor(
                                              (comicTextOf(title) ?? ''),
                                              t.type.panel,
                                              locale:
                                                  Localizations.maybeLocaleOf(
                                                    context,
                                                  ),
                                            ),
                                          ),
                                        ),
                                      ),
                              ),
                              if (onClose != null || showClose)
                                ComicIconButton(
                                  const ComicGlyph(RawGlyph.close),
                                  semanticLabel:
                                      closeLabel ??
                                      RawWidgetsLocalizations.of(context)
                                          .closeButtonLabel,
                                  onPressed:
                                      onClose ??
                                      () => Navigator.of(context).maybePop(),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  bottom: actions.isNotEmpty
                      ? ComicRuled(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              ComicSpace.gap,
                              ComicSpace.near,
                              ComicSpace.gap,
                              14 + safe,
                            ),
                            // On a phone the actions stack, each across the sheet; from 600 wide they keep to their
                            // words in one line, as a dialog's (ui_core's checks: a sheet's spanning acts are a fault).
                            child: t.width >= 600
                                ? OverflowBar(
                                    spacing: ComicSpace.close,
                                    overflowSpacing: 8,
                                    overflowDirection: VerticalDirection.up,
                                    children: actions,
                                  )
                                : ComicColumn(
                                    gap: 8,
                                    skipEmpty: true,
                                    children: actions,
                                  ),
                          ),
                        )
                      : SizedBox(height: safe),
                  child: slivers != null
                      ? CustomScrollView(
                          controller: own,
                          shrinkWrap: true,
                          slivers: slivers!,
                        )
                      : Padding(
                          padding:
                              look.padding(Directionality.of(context)) ??
                              const EdgeInsets.all(ComicSpace.gap),
                          child: child,
                        ),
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
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(IterableProperty<Widget>('slivers', slivers, defaultValue: null))
      ..add(
        DiagnosticsProperty<ScrollController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onClose', onClose))
      ..add(StringProperty('closeLabel', closeLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'showClose',
          value: showClose,
          ifFalse: 'showClose: false',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

/// A choice in a [ComicMenu].
@immutable
class ComicMenuItem<T> {
  /// A choice with [label], for [value].
  const ComicMenuItem(
    this.value,
    this.label, {
    this.labelWidget,
    this.icon,
    this.enabled = true,
    this.selected = false,
  });

  /// A widget in place of [label], which is still what a screen reader reads
  /// and what the user can type to find it.
  final Widget? labelWidget;

  /// The value it stands for.
  final T value;

  /// The label.
  final String label;

  /// An icon before the label; null for none.
  final Widget? icon;

  /// Whether it can be chosen.
  final bool enabled;

  /// Whether it is the current choice, with a check mark.
  final bool selected;
}

/// A menu. To open one from a button use [ComicMenuAnchor] or [showComicMenu].
///
/// The arrow keys, Home, End and typing the first letters move through it, and
/// Enter chooses.
///
/// ```dart
/// ComicMenu<String>(items: const [ComicMenuItem('save', 'Save')], onSelected: save)
/// ```
class ComicMenu<T> extends StatefulWidget {
  /// A menu that stays in the page.
  const ComicMenu({
    super.key,
    this.style,
    required this.items,
    this.onSelected,
    this.autofocus = false,
    this.textStart,
  }) : _raised = false,
       _quiet = false;

  /// A menu above the page.
  const ComicMenu._raised({
    super.key,
    this.style,
    required this.items,
    this.onSelected,
    this.autofocus = false,
    this.textStart,
    this._quiet = false,
  }) : _raised = true;

  final bool _raised;

  // Opened by the pointer: no item is active until the pointer reaches one or a key is pressed.
  final bool _quiet;

  /// The choices, in order.
  final List<ComicMenuItem<T>> items;

  /// The distance from the edge of the menu to the texts, to line them up with
  /// those of a field; null for the usual distance.
  final double? textStart;

  /// Called with the value of the choice; null disables the menu.
  final ValueChanged<T>? onSelected;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [ComicComponentThemes.menuStyle].
  ///
  /// Also uses `iconSize` and `tapTargetSize`.
  final ComicStyle? style;
  @override
  State<ComicMenu<T>> createState() => _ComicMenuState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ComicMenuItem<T>>('items', items))
      ..add(DoubleProperty('textStart', textStart, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onSelected', onSelected))
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

class _ComicMenuState<T> extends State<ComicMenu<T>> {
  final _nodes = <FocusNode>[];

  /// The choice that the pointer or the keys reached last.
  int? _active;

  /// Whether no choice is highlighted yet, because the menu was opened with a
  /// pointer.
  late bool _quiet = widget._quiet;

  /// Whether the pointer moved last, and not a key.
  bool _pointer = false;

  void _sync() {
    while (_nodes.length < widget.items.length) {
      final i = _nodes.length;
      _nodes.add(
        FocusNode()..addListener(() {
          if (_nodes.length > i &&
              _nodes[i].hasFocus &&
              _active != i &&
              !_quiet) {
            setState(() => _active = i);
          }
        }),
      );
    }
    while (_nodes.length > widget.items.length) {
      _nodes.removeLast().dispose();
    }
    if (_active != null && _active! >= _nodes.length) _active = null;
  }

  /// Highlights the choice at [i], which the pointer is on.
  void _reach(int i) {
    if (!widget.items[i].enabled || widget.onSelected == null) return;
    _quiet = false;
    if (_active != i || !_pointer) {
      setState(() {
        _active = i;
        _pointer = true;
      });
    }
    if (!_nodes[i].hasFocus) _nodes[i].requestFocus();
  }

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(covariant ComicMenu<T> old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _run?.cancel();
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  /// The letters typed so far. They are forgotten after a short pause.
  String _typed = '';
  Timer? _run;
  static const _typeAhead = Duration(milliseconds: 700);

  KeyEventResult _key(int index, KeyEvent event) {
    if (event is! KeyDownEvent || widget.onSelected == null) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final enabled = [
      for (var i = 0; i < widget.items.length; i++)
        if (widget.items[i].enabled) i,
    ];
    if (enabled.isEmpty) return KeyEventResult.ignored;
    // From here the keys move the active item, so it shows the keyboard's print.
    if (_pointer) setState(() => _pointer = false);
    // The chosen item shows that it is chosen, so in a quiet menu too the arrows go on from it.
    if ((key == LogicalKeyboardKey.arrowDown ||
            key == LogicalKeyboardKey.arrowUp) &&
        widget.items[index].selected) {
      _quiet = false;
    }
    // A quiet menu's first key lights the item the keys stand on (the chosen one, or the first), or the last going
    // up (Up, End, Shift+Tab), and takes nothing: Enter, Space and Tab light it too, so nothing unseen is ever taken
    // and Tab never passes over a row it never showed. After that, Tab moves the focus as Flutter's traversal does.
    final wasQuiet = _quiet;
    if (_quiet) {
      final tab = key == LogicalKeyboardKey.tab;
      final up =
          key == LogicalKeyboardKey.arrowUp ||
          key == LogicalKeyboardKey.end ||
          (tab && HardwareKeyboard.instance.isShiftPressed);
      if (up ||
          tab ||
          key == LogicalKeyboardKey.arrowDown ||
          key == LogicalKeyboardKey.home ||
          key == LogicalKeyboardKey.enter ||
          key == LogicalKeyboardKey.numpadEnter ||
          key == LogicalKeyboardKey.space) {
        _quiet = false;
        _go(
          up
              ? enabled.last
              : enabled.contains(index)
              ? index
              : enabled.first,
          backwards: !up,
        );
        return KeyEventResult.handled;
      }
    }
    // A typed letter jumps to the next item its words start with; letters typed in a run spell the start.
    final typed = _letter(event);
    if (typed != null) {
      _quiet = false;
      _typed += typed;
      _run?.cancel();
      _run = Timer(_typeAhead, () => _typed = '');
      final from = enabled.indexOf(index);
      // One letter looks past the active item, so the same letter steps through the items it starts; a longer run
      // keeps the active item while it still fits. In a quiet menu nothing is active yet: the search starts on the
      // item the keys stand on.
      final skip = _typed.length == 1 && !wasQuiet ? 1 : 0;
      for (var n = 0; n < enabled.length; n++) {
        final i = enabled[(from + skip + n) % enabled.length];
        if (widget.items[i].label.toLowerCase().startsWith(_typed)) {
          _go(i, backwards: false);
          break;
        }
      }
      return KeyEventResult.handled;
    }
    final backwards = key == LogicalKeyboardKey.arrowUp;
    if (!backwards &&
        key != LogicalKeyboardKey.arrowDown &&
        key != LogicalKeyboardKey.home &&
        key != LogicalKeyboardKey.end) {
      return KeyEventResult.ignored;
    }
    final current = enabled.indexOf(index);
    _go(
      key == LogicalKeyboardKey.home
          ? enabled.first
          : key == LogicalKeyboardKey.end
          ? enabled.last
          : enabled[(current + (backwards ? -1 : 1)) % enabled.length],
      backwards: backwards || key == LogicalKeyboardKey.home,
    );
    return KeyEventResult.handled;
  }

  /// The letter of [event]; null for any other key.
  static String? _letter(KeyEvent event) {
    final character = event.character;
    if (character == null || character.length != 1) return null;
    final unit = character.codeUnitAt(0);
    if (unit <= 0x20 || unit == 0x7f) return null;
    final keys = HardwareKeyboard.instance;
    if (keys.isControlPressed || keys.isMetaPressed || keys.isAltPressed) {
      return null;
    }
    return character.toLowerCase();
  }

  /// Moves the focus to the choice at [next] and scrolls to it.
  void _go(int next, {required bool backwards}) {
    final node = _nodes[next];
    // The item the keys already stand on gains no focus, so it is lit here.
    if (_active != next) setState(() => _active = next);
    node.requestFocus();
    final binding = WidgetsBinding.instance;
    binding.addPostFrameCallback((_) {
      if (!mounted || !node.hasFocus) return;
      final target = node.context;
      if (target == null) return;
      unawaited(
        Scrollable.ensureVisible(
          target,
          alignmentPolicy: backwards
              ? ScrollPositionAlignmentPolicy.keepVisibleAtStart
              : ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ),
      );
    });
    binding.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final current = widget.items.indexWhere(
      (item) => item.enabled && item.selected,
    );
    final first = current >= 0
        ? current
        : widget.items.indexWhere((item) => item.enabled);
    final look = comicStyleOf([widget.style, t.components.menuStyle], const {});
    final frame = comicPartShape(t, look, RawCorner.medium);
    // A row sits 4 px inside the rim, so its corner is the menu's minus that inset: concentric, never a square
    // block inside a rounded menu. Its wash takes the same outline.
    final inset = comicBorderSide(t, look, t.colors.darkModeLine, 3).width + 4;
    final row = comicInsetShape(frame, inset);
    // The words' start inside a row: the menu's own 12, or the field's words when it opened from one.
    final start = widget.textStart == null
        ? 12.0
        : math.max(6.0, widget.textStart! - inset);
    // A raised menu stands on its plate over the page, and a long one scrolls inside its rim.
    return _RaisedFrame(
      style: widget.style,
      theme: t.components.menuStyle,
      disabled: widget.onSelected == null,
      padding: const EdgeInsets.all(ComicSpace.tight),
      plate: widget._raised,
      scrolls: widget._raised,
      // As wide as its words, unless an option is more than words: a drawn one may not say how wide it is.
      hugs: widget.items.every(
        (item) =>
            item.labelWidget == null || comicTextOf(item.labelWidget) != null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < widget.items.length; i++)
            MouseRegion(
              onEnter: (_) => _reach(i),
              // Not a finger's hover: the web sends one as a finger lifts, and no
              // exit follows it.
              onHover: (e) {
                if (e.kind != PointerDeviceKind.touch) _reach(i);
              },
              child: ComicPressable(
                look: look,
                focusNode: _nodes[i],
                autofocus:
                    widget.autofocus && i == first && widget.onSelected != null,
                semanticLabel: widget.items[i].label,
                selected: widget.items[i].selected,
                onPressed: !widget.items[i].enabled || widget.onSelected == null
                    ? null
                    : () => widget.onSelected!(widget.items[i].value),
                keys: (_, event) => _key(i, event),
                outline: WidgetStatePropertyAll(row),
                // The active row's shade and the keyboard's print are the menu's own, below: the shade follows the
                // keys as well as the pointer, and the print marks the keys' row inside its outline, since a row
                // lifted over the next would cover it.
                tint: false,
                ring: false,
                builder: (context, states) => ComicOptionRow(
                  label:
                      widget.items[i].labelWidget ??
                      Text(widget.items[i].label),
                  icon: comicIconColumn(widget.items[i].icon, [
                    for (final item in widget.items) item.icon,
                  ]),
                  chosen: widget.items[i].selected,
                  lit: _active == i && states.enabled,
                  keyed: states.focused && states.enabled && !_pointer,
                  states: states,
                  start: start,
                  shape: row,
                  look: look,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AnchorLayout extends SingleChildLayoutDelegate {
  const _AnchorLayout(
    this.anchor,
    this.direction, {
    this.tooltip = false,
    this.matchAnchorWidth = false,
    this.align = RawPopoverAlign.start,
    this.print = 0,
  });
  final Rect anchor;
  final TextDirection direction;

  // How far its print reaches under it: above its anchor it stands as far off as below, print and all.
  final double print;
  final bool tooltip;
  final bool matchAnchorWidth;
  final RawPopoverAlign align;
  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final available = math.max(0.0, constraints.maxWidth - 16);
    final width = anchor.width.clamp(0.0, available);
    return BoxConstraints(
      minWidth: matchAnchorWidth ? width : 0,
      maxWidth: matchAnchorWidth ? width : math.min(320, available),
      maxHeight: math.max(0, constraints.maxHeight - 16),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final x = tooltip || align == RawPopoverAlign.center
        ? anchor.center.dx - childSize.width / 2
        : (direction == TextDirection.rtl) == (align == RawPopoverAlign.start)
        ? anchor.right - childSize.width
        : anchor.left;
    var y = anchor.bottom + _menuGap;
    if (y + childSize.height > size.height - 8) {
      y = anchor.top - childSize.height - _menuGap - print;
    }
    return Offset(
      x.clamp(8, math.max(8, size.width - childSize.width - 8)),
      y.clamp(8, math.max(8, size.height - childSize.height - 8)),
    );
  }

  @override
  bool shouldRelayout(_AnchorLayout old) =>
      anchor != old.anchor ||
      direction != old.direction ||
      tooltip != old.tooltip ||
      align != old.align ||
      print != old.print ||
      matchAnchorWidth != old.matchAnchorWidth;
}

// The paper between a control and the menu or the list it opens.
const double _menuGap = 6;

// The keys that open a menu: one is down while a menu opens from the keyboard (a press runs on the key's down).
final _openingKeys = <LogicalKeyboardKey>{
  LogicalKeyboardKey.enter,
  LogicalKeyboardKey.numpadEnter,
  LogicalKeyboardKey.space,
  LogicalKeyboardKey.select,
  LogicalKeyboardKey.arrowDown,
  LogicalKeyboardKey.arrowUp,
};

bool _openedByKeys() =>
    HardwareKeyboard.instance.logicalKeysPressed.any(_openingKeys.contains);

/// Opens a menu at [anchor] and completes with the value that was chosen, or
/// null.
///
/// [anchor] is in the coordinates of the whole window. [align] is the edge of
/// it that the menu keeps to, and [matchAnchorWidth] makes the menu as wide as
/// a field.
///
/// [style] is over [ComicComponentThemes.menuStyle]. It also uses `iconSize`
/// and `tapTargetSize`.
///
/// ```dart
/// final value = await showComicMenu(context, anchor: rect, items: const [ComicMenuItem('save', 'Save')]);
/// ```
Future<T?> showComicMenu<T>(
  BuildContext context, {
  ComicStyle? style,
  required Rect anchor,
  required List<ComicMenuItem<T>> items,
  bool matchAnchorWidth = false,
  RawPopoverAlign align = RawPopoverAlign.start,
  bool useRootNavigator = true,
  String? closeLabel,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final box = navigator.overlay!.context.findRenderObject()! as RenderBox;
  final local = anchor.shift(-box.localToGlobal(Offset.zero));
  // Opened from the keys, it lights its first item (or the chosen one); opened by the pointer, none until it moves.
  final quiet = !_openedByKeys();
  // From a control in a popover (a select in a filter popover), the popover
  // stays open under it.
  return RawPopover.stayOpenWhile(
    context,
    _raise<T>(
      context,
      (context) => CustomSingleChildLayout(
        delegate: _AnchorLayout(
          local,
          Directionality.of(context),
          matchAnchorWidth: matchAnchorWidth,
          align: align,
          print: comicRaisedPlate * ComicTheme.of(context).depth,
        ),
        // The menu scrolls inside its own rim when the window is short: its frame stays whole.
        child: ComicMenu<T>._raised(
          style: style,
          autofocus: true,
          quiet: quiet,
          items: items,
          // A select's list sets its words on the field's (a list that opens from a field).
          textStart: matchAnchorWidth
              ? comicFieldInset(ComicTheme.of(context)).start
              : null,
          onSelected: (value) => Navigator.of(context).pop(value),
        ),
      ),
      useRootNavigator: useRootNavigator,
      closeLabel: closeLabel,
      dimBackground: false,
    ),
  );
}

/// A button that opens a menu, or a field that opens a list with
/// [matchAnchorWidth].
///
/// The menu opens at the choice that is [ComicMenuItem.selected].
///
/// ```dart
/// ComicMenuAnchor<String>(items: const [ComicMenuItem('save', 'Save')], builder: (context, open) => ComicButton.filled(onPressed: open, child: Text('More')))
/// ```
class ComicMenuAnchor<T> extends StatelessWidget {
  /// A menu of [items] for what [builder] builds.
  const ComicMenuAnchor({
    super.key,
    this.style,
    required this.items,
    required this.builder,
    this.onSelected,
    this.matchAnchorWidth = false,
  });

  /// The choices, in order.
  final List<ComicMenuItem<T>> items;

  /// The style of the menu, over [ComicComponentThemes.menuStyle].
  ///
  /// Also uses `iconSize` and `tapTargetSize`.
  final ComicStyle? style;

  /// Builds the button. Give the function to its `onPressed`, to open the menu.
  final Widget Function(BuildContext context, VoidCallback open) builder;

  /// Called with the value that was chosen, but not when the menu is closed
  /// without a choice.
  final ValueChanged<T>? onSelected;

  /// Whether the menu is as wide as the button, as for a field.
  final bool matchAnchorWidth;
  @override
  Widget build(BuildContext context) => _MenuAnchorHost<T>(anchor: this);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ComicMenuItem<T>>('items', items))
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, VoidCallback open)
        >.has('builder', builder),
      )
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onSelected', onSelected))
      ..add(
        FlagProperty(
          'matchAnchorWidth',
          value: matchAnchorWidth,
          ifTrue: 'matchAnchorWidth',
          defaultValue: false,
        ),
      );
  }
}

// Keeps whether a ComicMenuAnchor's menu is up, for its anchor to announce (ComicMenuOpen).
class _MenuAnchorHost<T> extends StatefulWidget {
  const _MenuAnchorHost({required this.anchor});

  final ComicMenuAnchor<T> anchor;

  @override
  State<_MenuAnchorHost<T>> createState() => _MenuAnchorHostState<T>();
}

class _MenuAnchorHostState<T> extends State<_MenuAnchorHost<T>> {
  bool _open = false;

  /// Gives the focus back to the button when the menu closes.
  final _anchorFocus = FocusNode(
    debugLabel: 'ComicMenuAnchor',
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  void dispose() {
    _anchorFocus.dispose();
    super.dispose();
  }

  void _refocus() =>
      _anchorFocus.traversalDescendants.firstOrNull?.requestFocus();

  Future<void> _show(BuildContext anchorContext) async {
    final room = anchorContext.findRenderObject();
    if (room is! RenderBox || !room.hasSize) return;
    // A dropdown's face may stand narrower than the room it is given (comicDropdownWidth): open from the face.
    final box = comicAnchorBoxOf(room);
    final anchor = widget.anchor;
    setState(() => _open = true);
    final result =
        await showComicMenu<T>(
          anchorContext,
          anchor: box.localToGlobal(Offset.zero) & box.size,
          items: anchor.items,
          style: anchor.style,
          matchAnchorWidth: anchor.matchAnchorWidth,
        ).whenComplete(() {
          if (!mounted) return;
          setState(() => _open = false);
          _refocus();
        });
    if (result != null && anchorContext.mounted) {
      widget.anchor.onSelected?.call(result);
    }
  }

  @override
  Widget build(BuildContext context) => ComicMenuOpen(
    open: _open,
    child: Focus(
      focusNode: _anchorFocus,
      includeSemantics: false,
      child: Builder(
        builder: (anchorContext) =>
            widget.anchor.builder(anchorContext, () => _show(anchorContext)),
      ),
    ),
  );
}

/// A tooltip or a message that is open, to close it from your code.
abstract class ComicRaised {
  /// Closes it.
  void dismiss();

  /// Completes when it is gone.
  Future<void> get closed;
}

class _Overlaid implements ComicRaised {
  OverlayEntry? entry;
  Timer? timer;
  VoidCallback? leave;
  final _closed = Completer<void>();
  bool going = false;
  @override
  Future<void> get closed => _closed.future;
  @override
  void dismiss() {
    if (going) return;
    going = true;
    timer?.cancel();
    if (leave != null) {
      leave!();
    } else {
      remove();
    }
  }

  void remove() {
    timer?.cancel();
    final old = entry;
    entry = null;
    old?.remove();
    old?.dispose();
    finish();
  }

  void finish() {
    going = true;
    timer?.cancel();
    leave = null;
    if (!_closed.isCompleted) _closed.complete();
  }
}

class _OverlayMotion extends StatefulWidget {
  const _OverlayMotion({
    required this.handle,
    required this.motion,
    required this.child,
  });
  final _Overlaid handle;
  final ComicMotion motion;
  final Widget child;
  @override
  State<_OverlayMotion> createState() => _OverlayMotionState();
}

class _OverlayMotionState extends State<_OverlayMotion>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.motion.raise,
    reverseDuration: widget.motion.leave,
  );
  @override
  void initState() {
    super.initState();
    widget.handle.leave = () => _controller.reverse().whenCompleteOrCancel(() {
      if (mounted) widget.handle.remove();
    });
    _controller.forward();
  }

  @override
  void dispose() {
    // Its overlay went away under it, never dismissed: the entry ends with it.
    final entry = widget.handle.entry;
    widget.handle.entry = null;
    entry
      ?..remove()
      ..dispose();
    widget.handle.finish();
    _controller.dispose();
    super.dispose();
  }

  @override
  // A short pop from .92, opaque from its first frame, and cut away at the end: nothing fades (law 6).
  Widget build(BuildContext context) => ScaleTransition(
    scale: Tween<double>(begin: .92, end: 1).animate(_controller),
    child: widget.child,
  );
}

/// A text in the balloon of a tooltip, without a control. Use [ComicTooltip] to
/// explain a control.
///
/// ```dart
/// ComicTooltipBox(message: 'Save this issue')
/// ```
class ComicTooltipBox extends StatelessWidget {
  /// A balloon with [message].
  const ComicTooltipBox({super.key, required this.message, this.style});

  /// The text.
  final String message;

  /// Its style, over [ComicComponentThemes.tooltipStyle].
  ///
  /// Doesn't use `minimumSize`, `maximumSize` and `fixedSize`.
  final ComicStyle? style;
  @override
  Widget build(BuildContext context) => ComicBalloon(
    Text(message),
    small: true,
    style: ComicStyle.layered([
      style,
      ComicTheme.of(context).components.tooltipStyle,
      // A box at the medium step, or the corners a style gives it.
      ComicStyle(
        shape: WidgetStatePropertyAll(
          comicPartShape(
            ComicTheme.of(context),
            comicStyleOf([
              style,
              ComicTheme.of(context).components.tooltipStyle,
            ], const {}),
            RawCorner.medium,
          ),
        ),
      ),
    ]),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('message', message))
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows a tooltip at [anchor], which is in the coordinates of the whole
/// window. Escape closes it.
///
/// A [ComicTooltip] does this by itself. [style] is over
/// [ComicComponentThemes.tooltipStyle]; it doesn't use `minimumSize`,
/// `maximumSize` and `fixedSize`.
///
/// ```dart
/// showComicTooltip(context, message: 'Save this issue', anchor: rect)
/// ```
ComicRaised showComicTooltip(
  BuildContext context, {
  ComicStyle? style,
  required String message,
  required Rect anchor,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final overlay = navigator.overlay!;
  final box = overlay.context.findRenderObject()! as RenderBox;
  final local = anchor.shift(-box.localToGlobal(Offset.zero));
  final carried = _Carried(context, navigator);
  final handle = _Overlaid();
  bool escape(KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      handle.dismiss();
      return true;
    }
    return false;
  }

  HardwareKeyboard.instance.addHandler(escape);
  handle.closed.whenComplete(
    () => HardwareKeyboard.instance.removeHandler(escape),
  );
  handle.entry = OverlayEntry(
    builder: (context) => carried.wrap(
      context,
      IgnorePointer(
        child: ExcludeSemantics(
          child: _OverlayMotion(
            handle: handle,
            motion: carried.motion,
            child: CustomSingleChildLayout(
              delegate: _AnchorLayout(local, carried.direction, tooltip: true),
              child: ComicTooltipBox(style: style, message: message),
            ),
          ),
        ),
      ),
    ),
  );
  overlay.insert(handle.entry!);
  return handle;
}

/// A short text that explains [child].
///
/// It appears when a pointer rests on [child], when the keyboard's focus is on
/// it, and after a long press. It is below [child], or above when there is too
/// little room. A screen reader reads it after the control's name.
///
/// ```dart
/// ComicTooltip(message: 'Save this issue', child: ComicIconButton(const Icon(ComicGlyphs.bookmark), semanticLabel: 'Save', onPressed: save))
/// ```
class ComicTooltip extends StatelessWidget {
  /// A tooltip for [child].
  const ComicTooltip({
    super.key,
    this.style,
    required this.message,
    required this.child,
    this.waitDuration = const Duration(milliseconds: 400),
  });

  /// The text. With an empty one there is no tooltip.
  final String message;

  /// The control.
  final Widget child;

  /// How long the pointer rests on [child] before the tooltip appears.
  final Duration waitDuration;

  /// Its style, over [ComicComponentThemes.tooltipStyle].
  ///
  /// Doesn't use `minimumSize`, `maximumSize` and `fixedSize`.
  final ComicStyle? style;

  // Under the child and centred on it, 6 px off; above it where too little room is left below.
  static const _placement = RawPopoverPlacement(
    side: RawPopoverSide.below,
    align: RawPopoverAlign.center,
    gap: 6,
    preferredExtent: 48,
    matchAnchorWidth: false,
  );

  @override
  Widget build(BuildContext context) {
    if (message.isEmpty) return child;
    final spring = RawMotionPolicy.of(context)
        .effects(dampingRatio: 1, stiffness: 1600);
    // The balloon comes and goes on its own spring. RawTooltip's animation says only whether it shows: at once when it
    // shows, and while it hides, as long as the spring takes to close from open, so the balloon stays until it has
    // closed.
    final closing = _settleTime(spring);
    return RawTooltipSemantics(
      child: RawTooltipPlacement(
        placement: _placement,
        builder: (context, positionDelegate) => RawTooltip(
          semanticsTooltip: message,
          hoverDelay: waitDuration,
          animationStyle: AnimationStyle(
            duration: Duration.zero,
            reverseDuration: closing,
          ),
          positionDelegate: positionDelegate,
          tooltipBuilder: (context, shown) => ExcludeSemantics(
            child: _TipPresence(
              shown: shown,
              spring: spring,
              builder: (context, presence) => AnimatedBuilder(
                animation: presence,
                // A short pop from .92, opaque from its first frame, and cut away at the end: nothing fades (law 6).
                // Under Reduce Motion it stands at its size.
                builder: (context, face) => presence.isDismissed
                    ? const SizedBox.shrink()
                    : Transform.scale(
                        scale: rawReduceMotionOf(context)
                            ? 1
                            : .92 + .08 * presence.value.clamp(0, 1),
                        child: face,
                      ),
                child: comicOnPage(
                  ComicLettered.pageOf(context),
                  ComicTooltipBox(message: message, style: style),
                ),
              ),
            ),
          ),
          child: RawTooltipFocusTrigger(child: child),
        ),
      ),
    );
  }

  // How long [spring] takes to close the balloon from open: until its simulation is done, to the millisecond above.
  static Duration _settleTime(SpringDescription spring) {
    final closing = rawSpringSimulation(spring, from: 1, to: 0);
    var ms = 1;
    while (ms < 5000 && !closing.isDone(ms / 1000)) {
      ms++;
    }
    return Duration(milliseconds: ms);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('message', message))
      ..add(
        DiagnosticsProperty<Duration>(
          'waitDuration',
          waitDuration,
          defaultValue: const Duration(milliseconds: 400),
        ),
      )
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

// A balloon's presence, 0 to 1, on [spring]: toward 1 while [shown] runs forward or has completed, toward 0 while it
// runs back.
class _TipPresence extends StatefulWidget {
  const _TipPresence({
    required this.shown,
    required this.spring,
    required this.builder,
  });

  final Animation<double> shown;
  final SpringDescription spring;
  final Widget Function(BuildContext context, Animation<double> presence)
  builder;

  @override
  State<_TipPresence> createState() => _TipPresenceState();
}

class _TipPresenceState extends State<_TipPresence>
    with SingleTickerProviderStateMixin {
  // Bounded: a balloon's presence is a pop, 0 to 1.
  late final AnimationController _presence = AnimationController(vsync: this);

  @override
  void initState() {
    super.initState();
    _presence.addStatusListener(_settled);
    widget.shown.addStatusListener(_follow);
    _follow(widget.shown.status);
  }

  @override
  void didUpdateWidget(_TipPresence oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.shown != widget.shown) {
      oldWidget.shown.removeStatusListener(_follow);
      widget.shown.addStatusListener(_follow);
      _follow(widget.shown.status);
    }
  }

  @override
  void dispose() {
    widget.shown.removeStatusListener(_follow);
    _presence.dispose();
    super.dispose();
  }

  void _follow(AnimationStatus status) {
    final target = status.isForwardOrCompleted ? 1.0 : 0.0;
    if (_presence.value == target && !_presence.isAnimating) return;
    _presence.springTo(target, widget.spring);
  }

  // The spring started or came to rest: whether the tip is gone may change.
  void _settled(AnimationStatus status) {
    if (mounted) setState(() {});
  }

  // A hiding tip is gone once its spring has closed it, as ui_core's tooltip
  // took it away then. RawTooltip's own animation can run on (it lasts as
  // long as a close from fully open), and the tip would stay in place,
  // unseen, where a pointer could bring it back.
  bool get _gone =>
      !widget.shown.isForwardOrCompleted &&
      !_presence.isAnimating &&
      _presence.value == 0;

  @override
  Widget build(BuildContext context) =>
      _gone ? const SizedBox.shrink() : widget.builder(context, _presence);
}

/// A message at the bottom edge, which can have a button. Show it with
/// [showComicSnackBar].
///
/// ```dart
/// ComicSnackBar(Text('Saved to your collection'), actionLabel: 'Undo', onAction: undo)
/// ```
class ComicSnackBar extends StatelessWidget {
  /// A message shown by [showComicSnackBar].
  const ComicSnackBar._toasted(
    this.message, {
    this.style,
    this.title,
    this.tone,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
    this.dismissLabel,
  }) : _live = false;

  /// A message with a text. [showComicSnackBar] makes one and closes it after a
  /// time.
  const ComicSnackBar(
    this.message, {
    super.key,
    this.style,
    this.title,
    this.tone,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
    this.dismissLabel,
  }) : _live = true;

  /// Whether a screen reader reads it when it appears.
  final bool _live;

  /// The text.
  final Widget message;

  /// Its state, which adds an icon; null for none.
  final ComicTone? tone;

  /// A title above the text; null for none.
  final Widget? title;

  /// The label of the button; null for no button. Set [onAction] too.
  final String? actionLabel;

  /// Called when the button is pressed; null for no button.
  final VoidCallback? onAction;

  /// Called by the button that closes it; null for no such button.
  final VoidCallback? onDismiss;

  /// The name of the close button for a screen reader; "Dismiss" in the app's
  /// language when null.
  final String? dismissLabel;

  /// Its style, over [ComicComponentThemes.snackBarStyle].
  final ComicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final words = tone == null
        ? comicText(message, t.type.body)
        : Row(
            // The mark stands where the actions do: in the middle of the words.
            // Under a title it stands at their first line.
            crossAxisAlignment: title == null
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(child: ComicToneMark(tone!)),
              const SizedBox(width: ComicSpace.near),
              Expanded(child: comicText(message, t.type.body)),
            ],
          );
    final surface = comicStyleOf([style, t.components.snackBarStyle], const {});
    final rim = comicBorderSide(t, surface, t.colors.darkModeLine, 3);
    final inset = t.desk ? ComicSpace.wide : ComicSpace.gap;
    final pad =
        (surface.padding(Directionality.of(context)) ?? EdgeInsets.all(inset))
            .resolve(Directionality.of(context));
    final end = Directionality.of(context) == TextDirection.rtl
        ? pad.left
        : pad.right;
    final shape = comicInsetShape(
      comicPartShape(t, surface, RawCorner.medium),
      rim.width + end,
    );
    final actionStyle = ComicStyle(
      shape: WidgetStatePropertyAll(shape),
      // In one line with the words, it is as large as they are.
      textStyle: WidgetStatePropertyAll(
        TextStyle(fontSize: t.type.body.fontSize),
      ),
    );
    final actions = <Widget>[
      // The action is the act, as a Material SnackBarAction takes the accent; the dismiss stays a plain key.
      if (onAction != null && actionLabel != null)
        ComicButton.filled(
          style: actionStyle,
          onPressed: onAction,
          child: Text(actionLabel!),
        ),
      if (onDismiss != null)
        // As tall as the action beside it: one row, one height. The words stand on the line of the action's, not of
        // this glyph.
        IgnoreBaseline(
          child: ComicIconButton(
            const ComicGlyph(RawGlyph.clear),
            style: actionStyle,
            // Its size takes the density again: the field's height before it.
            size: ComicTrack.fieldHeight(context) - t.density.heightDelta,
            semanticLabel:
                dismissLabel ?? ComicLocalizations.of(context).dismiss,
            onPressed: onDismiss,
          ),
        ),
    ];
    // An announcement with no heading keeps its actions at the end of the message's line, as a Material SnackBar
    // does, while the words fit beside them or the actions take at most a quarter of a phone's bar (the words then
    // wrap beside them); past that they stand on a line under the words. On a desktop it is one strip whatever its
    // words: a second line would make a tall bar at desktop width. On a phone the actions always stood under the
    // words, a tall box for "Changes saved" and its dismiss.
    final inline = title == null && actions.isNotEmpty;
    return Semantics(
      liveRegion: _live,
      child: _RaisedFrame(
        style: style,
        theme: t.components.snackBarStyle,
        padding: EdgeInsets.all(inset),
        plate: true,
        child: inline
            ? ComicMessageLine(
                gap: ComicSpace.gap,
                // The message's descenders stood on the action's rim: a beat of room between the words and the
                // actions under them.
                runGap: ComicSpace.near,
                actionOverflowThreshold: t.desk ? 1 : .25,
                message: words,
                actions: _actionRun(actions),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (title != null) ...[
                    ComicCapLabel(
                      child: comicText(
                        title!,
                        comicDisplayFor(
                          (comicTextOf(title) ?? ''),
                          t.type.panel,
                          locale: Localizations.maybeLocaleOf(context),
                        ),
                      ),
                    ),
                    const SizedBox(height: ComicSpace.close),
                  ],
                  words,
                  // The message's descenders stood on the action's rim: a beat of room between the words and the
                  // actions.
                  if (actions.isNotEmpty) ...[
                    const SizedBox(height: ComicSpace.near),
                    _actionRun(actions),
                  ],
                ],
              ),
      ),
    );
  }

  // The actions in one run, at the end of the room they are given.
  static Widget _actionRun(List<Widget> actions) => RawWrap(
    alignment: WrapAlignment.end,
    // Centred across the run: the dismiss keeps a full finger's target around a face that density makes shorter; on
    // the run's top its face would stand 2 px under the action's at the comfortable and compact densities, as
    // ui_core's DesignRowCheck measures.
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: ComicSpace.close,
    runSpacing: ComicSpace.close,
    children: actions,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('message', message))
      ..add(EnumProperty<ComicTone>('tone', tone, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(StringProperty('actionLabel', actionLabel, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onAction', onAction))
      ..add(ObjectFlagProperty<VoidCallback>.has('onDismiss', onDismiss))
      ..add(StringProperty('dismissLabel', dismissLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows [message] in a [ComicSnackBar] at the bottom edge.
///
/// It closes after [duration]: when null, after 4 seconds, or 10 with a button.
/// With a screen reader, one with a button stays until the user closes it. Up
/// to three are shown at once.
///
/// [style] is over [ComicComponentThemes.snackBarStyle].
///
/// ```dart
/// showComicSnackBar(context, 'Saved', actionLabel: 'Undo', onAction: undo)
/// ```
ComicRaised showComicSnackBar(
  BuildContext context,
  String message, {
  ComicStyle? style,
  String? title,
  ComicTone? tone,
  String? actionLabel,
  VoidCallback? onAction,
  Duration? duration,
  String? dismissLabel,
}) {
  final shown =
      duration ??
      (actionLabel != null && onAction != null
          ? const Duration(seconds: 10)
          : const Duration(seconds: 4));
  final handle = _Toasted();
  final app = _AppToasts.of(context);
  if (app != null) {
    handle.attach(
      app.show(
        RawToast(
          message: message,
          title: title,
          actionLabel: actionLabel,
          onAction: onAction,
          duration: shown,
          data: _ToastShown(
            carried: _Carried.into(context, app.context),
            shell: 0,
            hosted: true,
            style: style,
            tone: tone,
            dismissLabel: dismissLabel,
          ),
        ),
      ),
    );
    return handle;
  }
  final navigator = Navigator.of(context);
  final overlay = navigator.overlay!;
  final words = ComicLocalizations.of(context);
  final host = _toasters[overlay] ??= _ToastHost(overlay, words);
  host.raise(
    RawToast(
      message: message,
      title: title,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: shown,
      data: _ToastShown(
        carried: _Carried(context, navigator),
        shell: math.max(
          RawShellInsets.of(context),
          ComicFooterClear.of(context, overlay),
        ),
        style: style,
        tone: tone,
        dismissLabel: dismissLabel,
      ),
    ),
    handle,
  );
  return handle;
}

final _toasters = Expando<_ToastHost>();

class _ToastShown {
  const _ToastShown({
    required this.carried,
    required this.shell,
    this.hosted = false,
    this.style,
    this.tone,
    this.dismissLabel,
  });
  final _Carried carried;
  final double shell;

  // In the app's toaster, which keeps it clear of the bars and the keyboard itself.
  final bool hosted;
  final ComicStyle? style;
  final ComicTone? tone;
  final String? dismissLabel;
}

/// Removes an overlay entry together with its overlay.
class _OverlayLifetime extends StatefulWidget {
  const _OverlayLifetime({required this.entry, required this.child});

  final OverlayEntry entry;
  final Widget child;

  @override
  State<_OverlayLifetime> createState() => _OverlayLifetimeState();
}

class _OverlayLifetimeState extends State<_OverlayLifetime> {
  @override
  void dispose() {
    widget.entry
      ..remove()
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Shows the messages of an app that has no [ComicHost].
class _ToastHost {
  _ToastHost(OverlayState overlay, ComicLocalizations words) {
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _OverlayLifetime(
        entry: entry,
        child: RawToaster(
          key: key,
          regionLabel: words.notifications,
          toastBuilder: _toastFace,
          child: const SizedBox.expand(),
        ),
      ),
    );
    overlay.insert(entry);
  }

  final key = GlobalKey<RawToasterState>();

  void raise(RawToast toast, _Toasted handle) {
    final now = key.currentState;
    if (now != null) {
      handle.attach(now.show(toast));
      return;
    }
    // The first toast waits for the frame that builds the toaster.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = key.currentState;
      if (state == null) {
        handle.finish();
      } else {
        handle.attach(state.show(toast));
      }
    });
  }

  static Widget _toastFace(BuildContext context, RawToastDetails view) {
    final toast = view.toast;
    final data = toast.data;
    if (data is _ToastLine) return _lineFace(context, view, data);
    final shown = data! as _ToastShown;
    return shown.carried.wrap(
      context,
      Transform.translate(
        offset: Offset(
          0,
          shown.hosted
              ? 0
              : -math.max(shown.shell, MediaQuery.viewInsetsOf(context).bottom),
        ),
        child: AnimatedBuilder(
          animation: view.animation,
          builder: (context, child) {
            final here = view.animation.value.clamp(0.0, 1.0);
            // Opaque paper from its first frame, sliding its last 16 px: the page never shows through (law 6).
            return Transform.translate(
              offset: Offset(0, (1 - here) * 16),
              child: child,
            );
          },
          child: _CutAway.toast(
            view.animation,
            Padding(
              padding: EdgeInsets.only(
                top: view.index == 0 ? 0 : ComicSpace.close,
              ),
              child: ComicSnackBar._toasted(
                Text(toast.message),
                style: shown.style,
                title: toast.title == null ? null : Text(toast.title!),
                tone: shown.tone,
                actionLabel: toast.actionLabel,
                onAction: view.runAction,
                onDismiss: view.dismiss,
                dismissLabel: shown.dismissLabel,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// A toast's face in the app's toaster: centred, 420 at most, a short pop from .92, opaque from its first frame and cut
// away at the end: nothing fades (law 6).
Widget _lineFace(BuildContext context, RawToastDetails view, _ToastLine line) =>
    line.carried.wrap(
      context,
      Padding(
        padding: EdgeInsets.only(top: view.index == 0 ? 0 : ComicSpace.close),
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: AnimatedBuilder(
              animation: view.animation,
              builder: (context, face) => Transform.scale(
                scale: .92 + .08 * view.animation.value.clamp(0.0, 1.0),
                child: face,
              ),
              child: _CutAway.toast(
                view.animation,
                ComicToast._toasted(
                  Text(view.toast.message),
                  tone: line.tone,
                  icon: line.icon,
                  style: line.style,
                ),
              ),
            ),
          ),
        ),
      ),
    );

/// Shows the messages of an app above all its pages.
///
/// A [ComicHost] has it already.
class ComicAppToaster extends StatefulWidget {
  /// Shows messages over [child].
  const ComicAppToaster({super.key, required this.child});

  /// The app.
  final Widget child;

  @override
  State<ComicAppToaster> createState() => _ComicAppToasterState();
}

class _ComicAppToasterState extends State<ComicAppToaster> {
  final _toaster = GlobalKey<RawToasterState>(debugLabel: 'ComicAppToaster');

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.maybeOf(context);
    Widget toaster = RawToaster(
      key: _toaster,
      regionLabel: ComicLocalizations.of(context).notifications,
      toastBuilder: _ToastHost._toastFace,
      // The app under the toasts reads the window as it is.
      child: media == null
          ? widget.child
          : MediaQuery(data: media, child: widget.child),
    );
    if (media != null) {
      // The keyboard is an edge the toasts keep clear of, as the safe inset is: they stand above it or above a bar
      // the toaster keeps them clear of, whichever is higher.
      toaster = MediaQuery(
        data: media.copyWith(
          padding: media.padding.copyWith(
            bottom: math.max(media.padding.bottom, media.viewInsets.bottom),
          ),
        ),
        child: toaster,
      );
    }
    return _AppToasts(toaster: _toaster, child: toaster);
  }
}

// Marks the app's toaster for what is raised under it.
class _AppToasts extends InheritedWidget {
  const _AppToasts({required this.toaster, required super.child});

  final GlobalKey<RawToasterState> toaster;

  // The app's toaster above [context]; null without a [ComicHost].
  static RawToasterState? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_AppToasts>()?.toaster.currentState;

  @override
  bool updateShouldNotify(_AppToasts oldWidget) => oldWidget.toaster != toaster;
}

class _Toasted implements ComicRaised {
  RawToastController? _handle;
  bool _dismissed = false;
  final _closed = Completer<void>();

  // A newer toast took its place: it is gone, and its handle no longer reaches the newer one.
  void release() {
    _handle = null;
    finish();
  }

  void attach(RawToastController handle) {
    _handle = handle;
    handle.closed.whenComplete(finish);
    if (_dismissed) handle.dismiss();
  }

  void finish() {
    if (!_closed.isCompleted) _closed.complete();
  }

  @override
  Future<void> get closed => _closed.future;

  @override
  void dismiss() {
    _dismissed = true;
    _handle?.dismiss();
  }
}

/// A short message without a button, such as "Saved". Show it with
/// [showComicToast].
///
/// For a message with a button use a [ComicSnackBar].
///
/// ```dart
/// ComicToast(Text('Link copied'), tone: ComicTone.success)
/// ```
class ComicToast extends StatelessWidget {
  /// A message with a text.
  const ComicToast(this.message, {super.key, this.tone, this.icon, this.style})
    : _live = true;

  /// A message shown by [showComicToast].
  const ComicToast._toasted(this.message, {this.tone, this.icon, this.style})
    : _live = false;

  /// Whether a screen reader reads it when it appears.
  final bool _live;

  /// The text, of one line if possible.
  final Widget message;

  /// Its state, which adds an icon; null for none.
  final ComicTone? tone;

  /// An icon before the text, when there is no [tone]; null for none.
  final Widget? icon;

  /// Its style, over [ComicComponentThemes.toastStyle] and
  /// [ComicComponentThemes.snackBarStyle].
  final ComicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([
      style,
      t.components.toastStyle,
      t.components.snackBarStyle,
    ], const {});
    return Semantics(
      liveRegion: _live,
      container: true,
      label: comicTextOf(message),
      excludeSemantics: true,
      child: _RaisedFrame(
        style: style,
        theme: ComicStyle.layered([
          t.components.toastStyle,
          t.components.snackBarStyle,
        ]),
        plate: true,
        padding: const EdgeInsets.symmetric(
          horizontal: ComicSpace.gap,
          vertical: ComicSpace.close,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (tone != null) ...[
              ComicToneMark(tone!),
              const SizedBox(width: ComicSpace.close),
            ] else if (icon != null) ...[
              ComicGlyphBox(icon!, size: 20, color: t.colors.text),
              const SizedBox(width: ComicSpace.close),
            ],
            Flexible(
              child: comicText(
                message,
                comicTextStyle(
                  t.type.body.copyWith(fontWeight: FontWeight.w700),
                  look,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('message', message))
      ..add(EnumProperty<ComicTone>('tone', tone, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

final _toasts = Expando<_Overlaid>();

// The toast standing in each app toaster, which the next one replaces.
final _hostedToasts = Expando<_Toasted>();
const Object _comicToastId = #comicToast;

class _ToastLine {
  const _ToastLine({required this.carried, this.tone, this.icon, this.style});
  final _Carried carried;
  final ComicTone? tone;
  final Widget? icon;
  final ComicStyle? style;
}

/// Shows [message] in a [ComicToast] at the bottom edge for [duration]. It
/// replaces the one that is open.
///
/// For a message with a button use [showComicSnackBar].
///
/// [style] is over [ComicComponentThemes.toastStyle] and
/// [ComicComponentThemes.snackBarStyle].
///
/// ```dart
/// showComicToast(context, 'Link copied', tone: ComicTone.success)
/// ```
ComicRaised showComicToast(
  BuildContext context,
  String message, {
  ComicTone? tone,
  Widget? icon,
  ComicStyle? style,
  Duration duration = const Duration(seconds: 4),
}) {
  final app = _AppToasts.of(context);
  if (app != null) {
    _hostedToasts[app]?.release();
    final handle = _Toasted();
    _hostedToasts[app] = handle;
    handle.closed.whenComplete(() {
      if (identical(_hostedToasts[app], handle)) _hostedToasts[app] = null;
    });
    handle.attach(
      app.show(
        RawToast(
          // One toast at a time: the next takes this one's place, its time restarted.
          id: _comicToastId,
          message: message,
          duration: duration,
          data: _ToastLine(
            carried: _Carried.into(context, app.context),
            tone: tone,
            icon: icon,
            style: style,
          ),
        ),
      ),
    );
    return handle;
  }
  final navigator = Navigator.of(context);
  final overlay = navigator.overlay!;
  _toasts[overlay]?.dismiss();
  final carried = _Carried(context, navigator);
  final shellAllowance = math.max(
    RawShellInsets.of(context),
    ComicFooterClear.of(context, overlay),
  );
  final handle = _Overlaid();
  _toasts[overlay] = handle;
  handle.closed.whenComplete(() {
    if (identical(_toasts[overlay], handle)) _toasts[overlay] = null;
  });
  handle.entry = OverlayEntry(
    builder: (context) => carried.wrap(
      context,
      _OverlayMotion(
        handle: handle,
        motion: carried.motion,
        child: IgnorePointer(
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                24 +
                    math.max(
                      shellAllowance,
                      MediaQuery.viewInsetsOf(context).bottom,
                    ),
              ),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: ComicToast(
                    Text(message),
                    tone: tone,
                    icon: icon,
                    style: style,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  overlay.insert(handle.entry!);
  handle.timer = Timer(duration, handle.dismiss);
  return handle;
}

/// How far the hard shadow of a dialog, a menu or a message is from it.
const double comicRaisedPlate = 4;

class _RaisedFrame extends StatelessWidget {
  const _RaisedFrame({
    required this.child,
    required this.theme,
    this.style,
    this.shape,
    this.corner = RawCorner.medium,
    this.padding,
    this.plate = false,
    this.disabled = false,
    this.scrolls = false,
    this.hugs = false,
  });
  final Widget child;
  final ComicStyle? style;
  final ComicStyle theme;

  /// The shape; null for a rectangle with the corners of [corner].
  final OutlinedBorder? shape;

  /// The size of the corners.
  final RawCorner corner;
  final EdgeInsetsGeometry? padding;

  /// Whether it is disabled.
  final bool disabled;
  final bool plate;

  /// Whether its content scrolls inside the border.
  final bool scrolls;

  /// Whether it is only as wide as its content, when it [scrolls].
  final bool hugs;

  static const double _least = 180;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context),
        look = comicStyleOf(
          [style, theme],
          {if (disabled) WidgetState.disabled},
        );
    final rim = comicBorderSide(t, look, t.colors.darkModeLine, 3);
    final fill = look.backgroundColor ?? t.colors.card;
    final direction = Directionality.of(context);
    final inner = look.padding(direction) ?? padding ?? comicPanelInset(t);
    Widget content = child;
    if (look.foregroundColor != null) {
      content = ComicLetteringScope(look.foregroundColor!, child: content);
    }
    if (look.textStyle != null) {
      content = DefaultTextStyle.merge(style: look.textStyle!, child: content);
    }
    // An app's size slots size the whole surface, plate and all.
    return comicSized(
      look,
      AnimatedComicShape(
        shape: look.shape ?? shape ?? comicPartShape(t, look, corner),
        builder: (context, outline) {
          final edge = EdgeInsets.all(rim.width)
              .add(outline?.dimensions ?? EdgeInsets.zero);
          final Widget face = DecoratedBox(
            decoration: ShapeDecoration(
              color: fill,
              shape: (outline ?? const RoundedRectangleBorder()).copyWith(
                side: rim,
              ),
            ),
            child: scrolls
                ? Padding(
                    padding: edge,
                    child: SingleChildScrollView(
                      child: hugs
                          ? IntrinsicWidth(
                              child: Padding(padding: inner, child: content),
                            )
                          : Padding(padding: inner, child: content),
                    ),
                  )
                : Padding(padding: inner.add(edge), child: content),
          );
          if (!plate) return face;
          final Widget raised = scrolls
              ? ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: _least),
                  child: face,
                )
              : face;
          return CustomPaint(
            painter: _PlatePainter(
              outline ?? const RoundedRectangleBorder(),
              ComicTheme.of(context).print.plate ?? rim.color,
              direction,
              ComicTheme.of(context).print.step(
                comicRaisedPlate * ComicTheme.of(context).depth,
                direction,
              ),
            ),
            child: raised,
          );
        },
      ),
    );
  }
}

/// Draws the hard shadow behind a dialog, a menu or a message.
class _PlatePainter extends CustomPainter {
  const _PlatePainter(this.outline, this.ink, this.direction, this.plate);
  final ShapeBorder outline;
  final Color ink;
  final TextDirection direction;
  final Offset plate;
  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    outline.getOuterPath(
      (Offset.zero & size).shift(plate),
      textDirection: direction,
    ),
    Paint()..color = ink,
  );

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_PlatePainter old) =>
      old.outline != outline ||
      old.ink != ink ||
      old.direction != direction ||
      old.plate != plate;
}

/// The background and border of a menu, for content of your own.
class ComicRaisedFrame extends StatelessWidget {
  /// A background with a border around [child].
  const ComicRaisedFrame({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(ComicSpace.tight),
    this.shape,
    this.style,
    this.plate = true,
  });

  /// Its style, over [ComicComponentThemes.menuStyle].
  final ComicStyle? style;

  /// The content.
  final Widget child;

  /// The space inside the border.
  final EdgeInsetsGeometry padding;

  /// The shape; medium corners when null.
  final OutlinedBorder? shape;

  /// Whether it has a hard shadow, as something above the page. Set false for
  /// one in the page.
  final bool plate;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    return _RaisedFrame(
      style: style,
      theme: t.components.menuStyle,
      shape: shape,
      padding: padding,
      plate: plate,
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: const EdgeInsets.all(ComicSpace.tight),
        ),
      )
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(
        FlagProperty(
          'plate',
          value: plate,
          ifFalse: 'plate: false',
          defaultValue: true,
        ),
      );
  }
}

/// The distance from the edge of a field's list to its texts, so that they line
/// up with the text in the field.
///
/// [style] uses only `sideColor` and `side`.
double comicFieldListTextStart(ComicThemeData t, [ComicStyle? style]) {
  final look = comicStyleOf([style, t.components.menuStyle], const {});
  final inset = comicBorderSide(t, look, t.colors.darkModeLine, 3).width + 4;
  return math.max(6.0, comicFieldInset(t).start - inset);
}

/// The shape of a highlighted row in a [ComicRaisedFrame].
OutlinedBorder comicMenuRowShape(ComicThemeData t) {
  final look = comicStyleOf([t.components.menuStyle], const {});
  return comicInsetShape(
    comicPartShape(t, look, RawCorner.medium),
    comicBorderSide(t, look, t.colors.darkModeLine, 3).width + 4,
  );
}

/// A row of a menu or a list that you build yourself. For a menu of simple
/// choices use a [ComicMenu].
class ComicMenuRowBox extends StatelessWidget {
  /// A row with [label], in [states].
  const ComicMenuRowBox({
    super.key,
    required this.states,
    required this.label,
    this.icon,
    this.iconSize = 20,
    this.note,
    this.trailing,
    this.checked = false,
    this.mark = true,
    this.lead,
    this.start,
    this.isDestructiveAction = false,
    this.shape,
    this.style,
    this.foreground,
    this.ground,
    this.textStyle,
  });

  /// The distance from the start of the row to its text; 12 when null. In a
  /// list of a field, use [comicFieldListTextStart].
  final double? start;

  /// Whether the action destroys something, such as deleting. It then has the
  /// colour of errors.
  final bool isDestructiveAction;

  /// The shape of the highlight; [comicMenuRowShape] when null.
  final OutlinedBorder? shape;

  /// Its style, over [ComicComponentThemes.menuStyle].
  final ComicStyle? style;

  /// The colour of the text and icons, when the row isn't [checked] or
  /// destructive; the theme's text colour when null.
  final Color? foreground;

  /// The background colour; that of a card when null.
  final Color? ground;

  /// A text style over the usual one. Its colour isn't used; set [foreground].
  final TextStyle? textStyle;

  /// The states, such as hovered, focused, pressed and disabled.
  final Set<WidgetState> states;

  /// The label.
  final Widget label;

  /// An icon before the label; null for none.
  final Widget? icon;

  /// The size of the icon.
  final double iconSize;

  /// A text below the label; null for none.
  final Widget? note;

  /// A widget at the end, such as a keyboard shortcut; null for none.
  final Widget? trailing;

  /// Whether it is the current choice.
  final bool checked;

  /// Whether a [checked] row also has a check mark.
  final bool mark;

  /// More space before the text, for a row that belongs to the one above.
  final double? lead;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final enabled = !states.contains(WidgetState.disabled);
    final lit =
        enabled &&
        (states.contains(WidgetState.focused) ||
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.selected));
    final ink = checked
        ? t.colors.onCaption
        : enabled
        ? (isDestructiveAction
              ? t.colors.tones.danger
              : (foreground ?? t.colors.text))
        : t.colors.textSecondary;
    final outline = shape ?? comicMenuRowShape(t);
    final side = comicDisabledRowSide(
      t,
      comicStyleOf([style, t.components.menuStyle], states),
    );
    final decoration = ShapeDecoration(
      shape: side == null ? outline : outline.copyWith(side: side),
      color: checked ? t.colors.caption : ground ?? t.colors.card,
    );
    final name = comicText(
      label,
      t.type.body.merge(textStyle).copyWith(color: ink),
    );
    // The keys' and the pointer's row carries a rule of ink at its start, as wide as a plate is deep: the dots
    // under it alone stood 15 of 255 from its neighbours, too faint to find at a glance.
    final words = CustomPaint(
      painter: lit ? _LitRule(ink, outline, Directionality.of(context)) : null,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          (start ?? 12) + (lead ?? 0),
          12,
          12,
          12,
        ),
        child: IconTheme.merge(
          data: IconThemeData(color: ink),
          child: Row(
            children: [
              if (icon != null) ...[
                ComicGlyphBox(icon!, size: iconSize),
                const SizedBox(width: ComicSpace.close),
              ],
              Expanded(
                child: switch (note) {
                  null => ComicCapLabel(child: name),
                  // Two lines stand on the row's middle together.
                  final note => Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      name,
                      comicText(
                        note,
                        t.type.small.copyWith(color: t.colors.textSecondary),
                      ),
                    ],
                  ),
                },
              ),
              if (trailing != null) ...[
                const SizedBox(width: ComicSpace.close),
                // Words (a shortcut's) put their capitals on the row's middle, as the label's are: centred by
                // their box, small words sit high. An icon is centred as it is.
                if (trailing is Text)
                  ComicCapLabel(
                    child: DefaultTextStyle.merge(
                      style: t.type.small.copyWith(color: ink),
                      child: trailing!,
                    ),
                  )
                else
                  DefaultTextStyle.merge(
                    style: t.type.small.copyWith(color: ink),
                    child: trailing!,
                  ),
              ],
              if (checked && mark) ...[
                const SizedBox(width: ComicSpace.close),
                const ExcludeSemantics(
                  child: ComicGlyph(RawGlyph.check, size: 20),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    return ComicHighlight(
      states: {
        if (lit) WidgetState.hovered,
        if (lit && states.contains(WidgetState.pressed)) WidgetState.pressed,
      },
      shape: outline,
      ring: false,
      tintColor: checked ? t.colors.onCaption : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: comicTargetOf(context)),
        child: side == null
            ? DecoratedBox(decoration: decoration, child: words)
            : ComicStateDecoration(decoration: decoration, child: words),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DoubleProperty('start', start, defaultValue: null))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'isDestructiveAction',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(ColorProperty('foreground', foreground, defaultValue: null))
      ..add(ColorProperty('ground', ground, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(DoubleProperty('iconSize', iconSize, defaultValue: 20))
      ..add(DiagnosticsProperty<Widget>('note', note, defaultValue: null))
      ..add(
        FlagProperty(
          'checked',
          value: checked,
          ifTrue: 'checked',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'mark',
          value: mark,
          ifFalse: 'no mark',
          defaultValue: true,
        ),
      )
      ..add(DoubleProperty('lead', lead, defaultValue: null));
  }
}

/// A text field with a list of matching [options] to choose from.
///
/// For options from a server give a [search]. For a few fixed options use a
/// [ComicSelect].
///
/// ```dart
/// ComicCombobox<String>(labelText: 'City', options: const ['Lisbon', 'London', 'Lyon'], onSelected: pick)
/// ```
class ComicCombobox<T extends Object> extends StatefulWidget {
  /// A field for one of the [options].
  const ComicCombobox({
    super.key,
    this.style,
    required this.options,
    this.displayStringForOption,
    this.onSelected,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.initialValue,
    this.maxOptions = 6,
    this.isOptionEnabled,
    this.focusNode,
    this.autofocus = false,
    this.search,
    this.debounceDuration,
  });

  /// The options, in order. With a [search] they aren't used.
  final List<T> options;

  /// Finds the options for the typed text, instead of [options].
  ///
  /// The list says when it is still searching. If the search throws an error,
  /// the list has a button to try again.
  final RawOptionSearch<T>? search;

  /// How long the user must stop typing before [search] runs; null searches
  /// after every change.
  final Duration? debounceDuration;

  /// Whether an option can be chosen; all can when null.
  final bool Function(T option)? isOptionEnabled;

  /// The text of an option; its `toString` when null.
  final String Function(T option)? displayStringForOption;

  /// Called with the option that was chosen.
  final ValueChanged<T>? onSelected;

  /// The label.
  final String? labelText;

  /// A hint while it is empty.
  final String? hintText;

  /// A text below the field.
  final String? helperText;

  /// The error text under it; null when there is no error. An empty text only
  /// colours the field.
  ///
  /// In a [ComicFormField], give the error to that instead.
  final String? errorText;

  /// The text at the start. When it is the text of one of the [options], that
  /// one is chosen.
  final String? initialValue;

  /// The most options to show for a typed text. While nothing is typed, all are
  /// shown.
  final int maxOptions;

  /// The style of the list, over [ComicComponentThemes.menuStyle].
  final ComicStyle? style;

  /// {@macro comic.focusNode}
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  State<ComicCombobox<T>> createState() => _ComicComboboxState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(
        ObjectFlagProperty<String Function(T option)>.has(
          'displayStringForOption',
          displayStringForOption,
        ),
      )
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onSelected', onSelected))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('initialValue', initialValue, defaultValue: null))
      ..add(IntProperty('maxOptions', maxOptions, defaultValue: 6))
      ..add(
        ObjectFlagProperty<bool Function(T option)>.has(
          'isOptionEnabled',
          isOptionEnabled,
        ),
      )
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(ObjectFlagProperty<RawOptionSearch<T>>.has('search', search))
      ..add(
        DiagnosticsProperty<Duration>(
          'debounceDuration',
          debounceDuration,
          defaultValue: null,
        ),
      );
  }
}

class _ComicComboboxState<T extends Object> extends State<ComicCombobox<T>> {
  late final TextEditingController _text = TextEditingController(
    text: widget.initialValue,
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  String _words(T option) =>
      widget.displayStringForOption?.call(option) ?? option.toString();

  /// The option that was chosen last.
  late T? _taken = widget.options
      .where((option) => _words(option) == widget.initialValue)
      .firstOrNull;

  void _take(T option) {
    setState(() => _taken = option);
    widget.onSelected?.call(option);
  }

  bool _chosen(T option) => option == _taken && _text.text == _words(option);

  Iterable<T> _search(String text) {
    final query = text.trim().toLowerCase();
    // No words yet: every option, so Down opens the list on an empty field.
    if (query.isEmpty) return widget.options;
    return widget.options
        .where((option) => _words(option).toLowerCase().contains(query))
        .take(widget.maxOptions);
  }

  @override
  Widget build(BuildContext context) => comicDropdownWidth(
    context,
    RawCombobox<T>(
      controller: _text,
      focusNode: widget.focusNode,
      search: widget.search ?? _search,
      debounceDuration: widget.debounceDuration,
      displayStringForOption: _words,
      // The option taken: an opened list starts on it.
      value: _taken,
      isOptionEnabled: widget.isOptionEnabled,
      // The pointer's row and the keys' wear the same dots: one place, the pointer moving it, so two rows never read
      // as two current options.
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      onSelected: _take,
      semanticLabel: widget.labelText,
      fieldBuilder: (context, field) => ComicListOpen(
        open: field.isOpen,
        child: ComicTextField(
          controller: field.controller,
          focusNode: field.focusNode,
          autofocus: widget.autofocus,
          labelText: widget.labelText,
          hintText: widget.hintText,
          helperText: widget.helperText,
          errorText: widget.errorText,
          // It ends in the select's chevron, pointing up while the list shows: the field opens a list as a select
          // does.
          trailing: ComicGlyph(
            field.isOpen ? RawGlyph.collapse : RawGlyph.dropdown,
          ),
          // Enter takes the highlighted option and the field keeps the focus, as a combobox's does: Flutter's own
          // finish to a done action would drop it. The take runs here, with no onSubmitted: a field told of a submit
          // that keeps its focus has its text input restarted, and in a browser the restarted input takes no typing.
          onEditingComplete: field.submit,
        ),
      ),
      // Its options' words start on the field's words. ui_core marks the value selected; Comic prints the chosen option yellow and checked while the field holds its
      // words, so the face takes the keys' and the pointer's states alone.
      optionBuilder: (context, option, states) => comicFieldOption(
        context,
        Text(_words(option)),
        states,
        chosen: _chosen(option),
        style: widget.style,
      ),
      // The list starts on the field's face, which the focus lifts toward the start.
      // Two panels, a gutter of paper between them, as a select's, and never less than clears the focused field's print:
      // the two prints touching would double at the end and notch the corner.
      surfaceBuilder: (_, list) => comicListOnLiftedField(
        context,
        Padding(
          padding: EdgeInsets.only(
            // Opened below.
            top: math.max(_menuGap, ComicTheme.of(context).focus.width + 3),
            // Opened above: the list's own print, then the paper.
            bottom: _menuGap + comicRaisedPlate * ComicTheme.of(context).depth,
          ),
          child: ComicRaisedFrame(style: widget.style, child: list),
        ),
      ),
      emptyBuilder: (context) => comicSearchNote(
        context,
        RawWidgetsLocalizations.of(context).noResultsLabel,
        widget.style,
      ),
      // The search's states, when an app searches (Comic's own match over the options never waits).
      loadingBuilder: widget.search == null
          ? null
          : (context) => comicSearchNote(
              context,
              RawWidgetsLocalizations.of(context).loadingLabel,
              widget.style,
            ),
      errorBuilder: widget.search == null
          ? null
          : (context, failure) =>
                comicSearchFailed(context, failure, widget.style),
    ),
  );
}

/// A text in the list of a field, such as "No results".
///
/// [style] uses only `sideColor` and `side`.
Widget comicSearchNote(
  BuildContext context,
  String words, [
  ComicStyle? style,
]) {
  final t = ComicTheme.of(context);
  return SizedBox(
    width: double.infinity,
    child: Padding(
      padding: EdgeInsets.symmetric(
        horizontal: comicFieldListTextStart(t, style),
        vertical: 10,
      ),
      child: Text(
        words,
        style: t.type.body.copyWith(color: t.colors.textSecondary),
      ),
    ),
  );
}

/// The list of a field after a search has failed, with a button to try again.
///
/// [style] uses only `sideColor` and `side`.
Widget comicSearchFailed(
  BuildContext context,
  RawSearchError failure, [
  ComicStyle? style,
]) {
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      // The list's own node says it as it appears.
      ExcludeSemantics(
        child: comicSearchNote(context, words.searchFailedMessage, style),
      ),
      RawButton(
        onPressed: failure.retry,
        semanticLabel: words.retryButtonLabel,
        builder: (context, states, _) => ComicMenuRowBox(
          states: {
            if (failure.focused || states.contains(WidgetState.hovered))
              WidgetState.focused,
          },
          label: Text(words.retryButtonLabel),
          start: comicFieldListTextStart(ComicTheme.of(context), style),
        ),
      ),
    ],
  );
}

/// The pattern of dots over the page behind a dialog.
///
/// ```dart
/// ComicScreenScrim(animation: animation, color: ComicTheme.of(context).colors.scrim)
/// ```
class ComicScreenScrim extends StatelessWidget {
  /// A pattern of dots in [color].
  const ComicScreenScrim({
    super.key,
    required this.animation,
    required this.color,
  });

  /// How far the dialog has appeared, from 0 to 1.
  final Animation<double> animation;

  /// The colour. Its opacity sets how much of the page the dots cover.
  final Color color;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
    final colors = ComicTheme.maybeOf(context)?.colors;
    final ground = colors != null && colors.brightness == Brightness.dark
        ? colors.background
        : null;
    // Staggered rows half a pitch apart put two dots in each pitch square: they cover 2 pi r^2 / pitch^2 of it.
    final full = comicScrimPitch * math.sqrt(color.a / (2 * math.pi));
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) => SizedBox.expand(
          child: CustomPaint(
            // Dark mode's dots blend with the page under them: a cached picture of them alone would lose it.
            willChange: ground != null,
            painter: _ScrimPainter(
              color.withValues(alpha: 1),
              ComicTheme.maybeOf(context)?.screen ?? const ComicDots(),
              // The tone grows with the dots' area, so evenly with the route.
              full * math.sqrt(animation.value.clamp(0.0, 1.0)),
              dpr,
              ground?.withValues(
                alpha: _nightDim * animation.value.clamp(0.0, 1.0),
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
      ..add(DiagnosticsProperty<Animation<double>>('animation', animation))
      ..add(ColorProperty('color', color));
  }
}

// How much of the dark page the ground's overprint takes back.
const double _nightDim = .65;

class _ScrimPainter extends CustomPainter {
  const _ScrimPainter(this.ink, this.screen, this.radius, this.dpr, [this.dim]);
  final Color ink;
  final ComicScreen screen;
  final double radius, dpr;

  void _dots(Canvas canvas, Rect rect) => screen.paint(
    canvas,
    rect,
    ink,
    dpr: dpr,
    pitch: comicScrimPitch,
    radius: radius,
  );

  // Dark mode's overprint of the page's ground, under the dots; null in light mode.
  final Color? dim;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final dim = this.dim;
    if (dim == null) {
      if (radius <= 0) return;
      // In light mode the dots only darken: where the page is darker than they are, on a letter, it stays as it is.
      canvas.saveLayer(rect, Paint()..blendMode = BlendMode.darken);
      _dots(canvas, rect);
      canvas.restore();
      return;
    }
    canvas.drawRect(rect, Paint()..color = dim);
    if (radius <= 0) return;
    // The dots only lighten: where the dimmed page is lighter than they are, on a letter, it stays as it is.
    canvas.saveLayer(rect, Paint()..blendMode = BlendMode.lighten);
    _dots(canvas, rect);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ScrimPainter old) =>
      old.ink != ink ||
      old.dim != dim ||
      old.radius != radius ||
      old.dpr != dpr ||
      old.screen != screen;
}

/// Covers the page behind a route with a pattern of dots.
///
/// Don't give the route a `barrierColor`.
///
/// ```dart
/// class IssueRoute<T> extends RawDialogRoute<T> with ComicScreenedRoute<T> { IssueRoute({required super.pageBuilder}) : super(barrierColor: null, barrierLabel: 'Close'); @override Color? get screenColor => const Color(0x99000000); }
/// ```
mixin ComicScreenedRoute<T> on ModalRoute<T> {
  /// The colour of the dots; null for none.
  Color? get screenColor;

  @override
  Widget buildModalBarrier() {
    final barrier = super.buildModalBarrier();
    final ink = screenColor;
    if (ink == null || offstage) return barrier;
    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: ComicScreenScrim(animation: animation!, color: ink),
        ),
        barrier,
      ],
    );
  }
}

/// The distance between the dots over a page, and their radius.
const double comicScrimPitch = 6, comicScrimRadius = 1.25;

// The rule at a lit row's start, inside the row's outline.
class _LitRule extends CustomPainter {
  _LitRule(this.ink, this.outline, this.direction);

  final Color ink;
  final OutlinedBorder outline;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = Offset.zero & size;
    final rule = direction == TextDirection.rtl
        ? Rect.fromLTRB(
            size.width - comicRaisedPlate,
            0,
            size.width,
            size.height,
          )
        : Rect.fromLTRB(0, 0, comicRaisedPlate, size.height);
    canvas
      ..save()
      ..clipPath(outline.getOuterPath(whole, textDirection: direction))
      ..drawRect(rule, Paint()..color = ink)
      ..restore();
  }

  @override
  bool shouldRepaint(_LitRule oldDelegate) =>
      oldDelegate.ink != ink ||
      oldDelegate.outline != outline ||
      oldDelegate.direction != direction;
}
