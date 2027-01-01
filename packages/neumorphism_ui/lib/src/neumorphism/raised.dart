// Surfaces raised over the page. Routing and overlays are Flutter's; their
// faces, motion, editing and focus treatment belong to Neumorphism.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'helpers/icon_slot.dart';

import 'controls.dart';
import 'frames.dart';
import 'helpers/corners.dart';
import 'helpers/beside.dart';
import 'helpers/veil.dart';
import 'component_themes.dart';
import 'route_theme.dart';
import 'styled.dart';
import 'shapes.dart';
import 'glyphs.dart';
import 'localizations.dart';
import 'theme.dart';
import 'helpers/reach.dart' show NeumorphicSurfacePlace, neumorphicAtEnd;
import 'helpers/cap_label.dart';
import 'helpers/whole_words.dart';
import 'helpers/actions.dart';
import 'helpers/text_entry.dart' show neumorphicLineHeight;
import 'chrome_metrics.dart';
import 'helpers/panel.dart';
import 'helpers/field_list.dart' show neumorphicFieldListGap;
import 'helpers/cell_bank.dart'
    show NeumorphicChosenBand, neumorphicWideControlMax;
import 'helpers/field_room.dart';
import 'helpers/moulded.dart';
import 'helpers/page_motion.dart' show neumorphicRouteStiffness;
import 'helpers/relief.dart';
import 'helpers/slot.dart';
import 'helpers/inner_shade.dart' show NeumorphicOutline;

class _WordsDelegate extends LocalizationsDelegate<NeumorphicLocalizations> {
  const _WordsDelegate(this.words);
  final NeumorphicLocalizations words;
  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<NeumorphicLocalizations> load(Locale locale) =>
      SynchronousFuture(words);
  @override
  bool shouldReload(_WordsDelegate old) => old.words != words;
}

class _Carried {
  _Carried(BuildContext context, BuildContext destination)
    : theme = NeumorphicTheme.of(context),
      direction = Directionality.of(context),
      words = NeumorphicLocalizations.of(context),
      locale = Localizations.maybeLocaleOf(context) ?? const Locale('en'),
      scaler = MediaQuery.textScalerOf(context),
      // MediaQuery's own flag, carried as it is where the surface was opened. Not a reading of Reduce Motion: that is
      // NeumorphicMotion.of's, through rawReduceMotionOf, which takes iOS's from the platform wherever it is read.
      disableAnimations = MediaQuery.disableAnimationsOf(context),
      motion = NeumorphicMotion.of(context),
      themes = InheritedTheme.capture(from: context, to: destination);
  final NeumorphicThemeData theme;
  final TextDirection direction;
  final NeumorphicLocalizations words;
  final Locale locale;
  final TextScaler scaler;
  final bool disableAnimations;
  final NeumorphicMotion motion;
  final CapturedThemes themes;

  Widget wrap(Widget child) => themes.wrap(
    Builder(
      builder: (context) => Localizations.override(
        context: context,
        locale: locale,
        delegates: [_WordsDelegate(words)],
        child: Directionality(
          textDirection: direction,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: scaler,
              disableAnimations: disableAnimations,
            ),
            child: NeumorphicRouteDefaults(child: child),
          ),
        ),
      ),
    ),
  );
}

// Consume Escape before focused widgets and the route's DismissIntent see it.
// One ordered stack closes only the topmost raised surface, including overlays
// which keep focus in the route beneath them.
class _EscapeLayer {
  _EscapeLayer(this.active, this.close);
  final bool Function() active;
  final VoidCallback close;
}

final _escapeLayers = <_EscapeLayer>[];
KeyEventResult _escapeKey(KeyEvent event) {
  if (event is! KeyDownEvent || event.logicalKey != LogicalKeyboardKey.escape) {
    return KeyEventResult.ignored;
  }
  for (final layer in _escapeLayers.reversed) {
    if (layer.active()) {
      layer.close();
      return KeyEventResult.handled;
    }
  }
  return KeyEventResult.ignored;
}

void _registerEscape(_EscapeLayer layer) {
  if (_escapeLayers.isEmpty) {
    FocusManager.instance.addEarlyKeyEventHandler(_escapeKey);
  }
  _escapeLayers.add(layer);
}

void _removeEscape(_EscapeLayer layer) {
  _escapeLayers.remove(layer);
  if (_escapeLayers.isEmpty) {
    FocusManager.instance.removeEarlyKeyEventHandler(_escapeKey);
  }
}

mixin _EscapeCloses<T> on PopupRoute<T> {
  late final _escape = _EscapeLayer(() => isCurrent, () {
    navigator?.maybePop();
  });
  @override
  void install() {
    super.install();
    _registerEscape(_escape);
  }

  @override
  void dispose() {
    _removeEscape(_escape);
    super.dispose();
  }
}

enum _RaisedKind { sheet, menu }

class _RaisedRoute<T> extends PopupRoute<T>
    with _EscapeCloses<T>, RawMenuRoute<T> {
  _RaisedRoute({
    required this.carried,
    required this.builder,
    required this.kind,
    required this.dismissible,
    required this.closeLabel,
  }) : super(
         requestFocus: true,
         traversalEdgeBehavior: TraversalEdgeBehavior.closedLoop,
       );
  final _Carried carried;
  final WidgetBuilder builder;
  final _RaisedKind kind;

  // Tab stays in a sheet.
  @override
  bool get tabCloses => kind == _RaisedKind.menu;

  final bool dismissible;
  final String closeLabel;
  CurvedAnimation? _curve;

  // A sheet that a key opens gives its first control the focus, as RawBottomSheetRoute does on a phone.
  @override
  void install() {
    final focus = FocusManager.instance;
    final opener = focus.primaryFocus;
    final byKey =
        kind == _RaisedKind.sheet &&
        opener != null &&
        opener is! FocusScopeNode &&
        focus.highlightMode == FocusHighlightMode.traditional;
    super.install();
    if (!byKey) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // After the navigator and an autofocus in the sheet.
      scheduleMicrotask(() {
        final page = subtreeContext;
        if (!isCurrent || page == null || !page.mounted) return;
        final scope = FocusScope.of(page);
        if (scope.hasPrimaryFocus) scope.nextFocus();
      });
    });
  }

  @override
  void dispose() {
    _curve?.dispose();
    super.dispose();
  }

  @override
  bool get barrierDismissible => dismissible;
  @override
  String get barrierLabel => closeLabel;
  @override
  Color? get barrierColor => null;
  @override
  Widget buildModalBarrier() {
    final barrier = super.buildModalBarrier();
    if (kind == _RaisedKind.menu) return barrier;
    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: ExcludeSemantics(
            child: carried.wrap(NeumorphicVeil(animation: animation!)),
          ),
        ),
        barrier,
      ],
    );
  }

  @override
  Duration get transitionDuration =>
      kind == _RaisedKind.menu ? carried.motion.state : carried.motion.raise;
  @override
  Duration get reverseTransitionDuration => carried.motion.leave;
  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => carried.wrap(
    kind == _RaisedKind.sheet
        ? _SheetHost(child: Builder(builder: builder))
        : Builder(builder: builder),
  );
  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curve = _curve ??= CurvedAnimation(
      parent: animation,
      curve: carried.motion.enter,
      reverseCurve: carried.motion.exit,
    );
    if (kind == _RaisedKind.menu) {
      return FadeTransition(opacity: curve, child: child);
    }
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, .025),
          end: Offset.zero,
        ).animate(curve),
        child: child,
      ),
    );
  }
}

Future<T?> _push<T>(
  BuildContext context,
  PopupRoute<T> route,
  bool root,
) async {
  final focus = FocusManager.instance.primaryFocus;
  final result = await Navigator.of(
    context,
    rootNavigator: root,
  ).push<T>(route);
  final owner = focus?.context;
  if (owner != null &&
      owner.mounted &&
      focus!.canRequestFocus &&
      (ModalRoute.of(owner)?.isCurrent ?? true)) {
    focus.requestFocus();
  }
  return result;
}

/// Shows a dialog over the page and completes with the value it is closed with. [builder] usually returns a
/// [NeumorphicDialog]. Escape and going back close it, and a press outside does too, unless [barrierDismissible] is
/// false.
///
/// [closeLabel] is what a screen reader calls the place beside it, where a press closes it; null takes a text in the
/// app's language.
///
/// ```dart
/// showNeumorphicDialog<bool>(context, builder: (context) => NeumorphicDialog(title: Text('Keep this?'), actions: [NeumorphicButton.filled(onPressed: () => Navigator.pop(context, true), child: Text('Keep'))]))
/// ```
Future<T?> showNeumorphicDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
  String? closeLabel,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final carried = _Carried(context, navigator.context);
  return navigator.push(
    _NeumorphicDialogRoute<T>(
      barrierBuilder: (context, animation) =>
          carried.wrap(NeumorphicVeil(animation: animation)),
      barrierLabel: closeLabel ?? NeumorphicLocalizations.of(context).close,
      barrierDismissible: barrierDismissible,
      motion: RawMotion.spring(
        dampingRatio: 1,
        stiffness: neumorphicRouteStiffness(carried.theme.motion.raise),
      ),
      builder: (context, details) => carried.wrap(
        // The slab fades in as it rises a step (2.5% of the screen) to its place.
        FadeTransition(
          opacity: details.animation,
          child: SlideTransition(
            position: details.animation.drive(
              Tween(begin: const Offset(0, .025), end: Offset.zero),
            ),
            child: Builder(builder: builder),
          ),
        ),
      ),
    ),
  );
}

// ui_core's dialog route in the look's Escape order: the newest raised surface takes Escape first, so a dialog opened
// over a notice closes before the notice does.
class _NeumorphicDialogRoute<T> extends RawModalDialogRoute<T>
    with _EscapeCloses<T> {
  _NeumorphicDialogRoute({
    required super.builder,
    required super.barrierBuilder,
    super.barrierLabel,
    super.barrierDismissible,
    super.motion,
  });
}

/// A dialog with a [title], a [message], more [content] and buttons. Show it with [showNeumorphicDialog]. The first of
/// its [actions] gets the focus, so put the one that cancels first and the main one last.
///
/// It is at most 520 wide; a `maximumSize` in [style] changes that.
///
/// ```dart
/// NeumorphicDialog(title: Text('Save changes?'), message: Text('Your changes will be kept.'), actions: [NeumorphicButton.filled(onPressed: save, child: Text('Save'))])
/// ```
class NeumorphicDialog extends StatelessWidget {
  /// A dialog with [title].
  const NeumorphicDialog({
    super.key,
    required this.title,
    this.message,
    this.content = const [],
    this.actions = const [],
    this.mark,
    this.style,
  });

  /// The style; it overrides [NeumorphicThemeData.dialogStyle].
  final NeumorphicStyle? style;

  /// The title, usually a [Text].
  final Widget title;

  /// The text below the title.
  final Widget? message;

  /// Widgets below the message, such as a field.
  final List<Widget> content;

  /// The buttons, the main one last. They are side by side, or below each other when they don't fit.
  final List<Widget> actions;

  /// An icon or a picture above the title.
  final Widget? mark;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final media = MediaQuery.of(context);
    // 520 is as wide as words read well; content that needs more asks for it.
    final asked = neumorphicStyleOf([
      style,
      t.dialogStyle,
    ], const {}).maximumSize?.width;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + media.viewInsets.bottom),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: asked != null && asked.isFinite
                  ? math.max(520, asked)
                  : 520,
            ),
            child: SingleChildScrollView(
              clipBehavior: Clip.none,
              child: Semantics(
                // On ui_core's dialog route the route is the dialog (its role and scope) and the title names it;
                // elsewhere (a specimen on a page) the slab scopes its own.
                scopesRoute: ModalRoute.of(context) is RawModalDialogRoute
                    ? null
                    : true,
                explicitChildNodes: true,
                child: NeumorphicSurface(
                  cast: NeumorphicSurfaceLevel.slab,
                  style: style,
                  themeStyle: t.dialogStyle,
                  outlined: true,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (mark != null) ...[
                        ExcludeSemantics(child: Center(child: mark)),
                        const SizedBox(height: 16),
                      ],
                      Semantics(
                        namesRoute: true,
                        header: true,
                        // Its words whole at the reader's text size (helpers/whole_words.dart).
                        child: LayoutBuilder(
                          builder: (context, box) => neumorphicLabel(
                            neumorphicText(
                              title,
                              style: _titleStyle(t),
                              textScaler: neumorphicWholeWordScaler(
                                context,
                                neumorphicStringOf(title) ?? '',
                                _titleStyle(t),
                                box.maxWidth,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (message != null) ...[
                        const SizedBox(height: 12),
                        neumorphicText(message!, style: t.textTheme.body),
                      ],
                      if (content.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        ...content,
                      ],
                      if (actions.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        ModalRoute.of(context) is RawModalDialogRoute
                            ? _SafeFocus(child: _Actions(children: actions))
                            : _Actions(children: actions),
                      ],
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<Widget>('message', message, defaultValue: null),
      );
  }
}

// As a dialog opens, the focus goes to its first action unless something inside it already took it.
class _SafeFocus extends StatefulWidget {
  const _SafeFocus({required this.child});
  final Widget child;
  @override
  State<_SafeFocus> createState() => _SafeFocusState();
}

class _SafeFocusState extends State<_SafeFocus> {
  final _bar = FocusNode(
    debugLabel: 'dialog actions',
    skipTraversal: true,
    canRequestFocus: false,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final scope = FocusScope.of(context);
      final primary = FocusManager.instance.primaryFocus;
      final inside =
          primary != null &&
          primary != scope &&
          primary.ancestors.contains(scope);
      if (inside) return;
      for (final node in _bar.traversalDescendants) {
        if (node.canRequestFocus) {
          node.requestFocus();
          return;
        }
      }
    });
  }

  @override
  void dispose() {
    _bar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Focus(focusNode: _bar, includeSemantics: false, child: widget.child);
}

// A slab's keys: side by side at the end while they fit; else stacked, each as wide as the slab, the main key (the
// last) on top.
class _Actions extends StatelessWidget {
  const _Actions({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => NeumorphicActionBar(children: children);
}

// A sheet below a desktop's width (showNeumorphicBottomSheet), on ui_core's RawBottomSheetRoute: it stands on the
// shell's tab bar and a page's foot standing on it, or on the keyboard where that is taller, the bar whole under the
// veil (a tap there closes it, as anywhere on the veil). The whole slab drags, and a drag down closes it. It rises on a
// spring as long as the theme's raise, whole all the way; the newest raised surface takes Escape first. From a
// desktop's width the sheet floats in the middle of the window ([_RaisedRoute]).
class _SheetRoute<T> extends RawBottomSheetRoute<T> with _EscapeCloses<T> {
  _SheetRoute({
    required _Carried carried,
    required WidgetBuilder builder,
    required super.barrierDismissible,
    required String super.barrierLabel,
  }) : _raise = carried.motion.raise,
       _leave = carried.motion.leave,
       super(
         // Over the navigation bar, as on every phone.
         coversNavigationBar: true,
         useSafeArea: true,
         motion: RawMotion.spring(
           dampingRatio: 1,
           stiffness: neumorphicRouteStiffness(carried.motion.raise),
         ),
         closeMotion: RawMotion.spring(
           dampingRatio: 1,
           stiffness: neumorphicRouteStiffness(carried.motion.leave),
         ),
         barrierBuilder: (context, animation) =>
             carried.wrap(NeumorphicVeil(animation: animation)),
         builder: (context, details) => carried.wrap(
           PrimaryScrollController(
             controller: details.scrollController,
             child: _SheetPlace(
               close: barrierDismissible ? details.close : null,
               child: Builder(builder: builder),
             ),
           ),
         ),
       );

  final Duration _raise;
  final Duration _leave;

  // With the theme's raise or leave cut to nothing (Reduce Motion, as NeumorphicMotion.of gives it) it stands and goes
  // at once, as the look's other raised surfaces do.
  @override
  Simulation createSimulation({required bool forward}) =>
      (forward ? _raise : _leave) == Duration.zero
      ? _AtOnce(forward ? 1 : 0)
      : super.createSimulation(forward: forward);
}

// Where it is going from the start.
class _AtOnce extends Simulation {
  _AtOnce(this.to);
  final double to;
  @override
  double x(double time) => to;
  @override
  double dx(double time) => 0;
  @override
  bool isDone(double time) => true;
}

// A sheet on ui_core's route: a slab at most 560 wide in the middle of the room's foot, at most nine tenths of the
// screen tall and 16 under its top inset (the room is already the screen less that inset and what stands under the
// sheet). A tap on the veil beside a narrower slab closes it, as one above it does.
class _SheetPlace extends StatelessWidget {
  const _SheetPlace({required this.close, required this.child});
  final VoidCallback? close;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final most = MediaQuery.heightOf(context) * .9;
    return SafeArea(
      top: false,
      bottom: false,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: close,
        child: LayoutBuilder(
          builder: (context, room) => Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 1,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: () {},
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 560,
                  maxHeight: math.max(0, math.min(room.maxHeight - 16, most)),
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// A sheet from a desktop's width: a phone-wide slab floating in the middle of the window, clear of its insets and the
// keyboard.
class _SheetHost extends StatelessWidget {
  const _SheetHost({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final height = math.max(
      0.0,
      media.size.height - media.viewInsets.bottom - media.padding.top - 16,
    );
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 560,
              maxHeight: math.min(height, media.size.height * .9),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Shows a sheet over the page and completes with the value it is closed with: at the bottom of a phone, and in the
/// middle of a window of 1024 or wider. [builder] usually returns a [NeumorphicBottomSheet].
///
/// Escape, going back and dragging it down close it, and a press outside does too, unless [barrierDismissible] is
/// false.
///
/// ```dart
/// showNeumorphicBottomSheet<void>(context, builder: (context) => NeumorphicBottomSheet(title: Text('Filters'), child: filters))
/// ```
Future<T?> showNeumorphicBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
  String? closeLabel,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final carried = _Carried(context, navigator.context);
  final label = closeLabel ?? NeumorphicLocalizations.of(context).close;
  return _push(
    context,
    carried.theme.desk
        ? _RaisedRoute<T>(
            carried: carried,
            builder: builder,
            kind: _RaisedKind.sheet,
            dismissible: barrierDismissible,
            closeLabel: label,
          )
        : _SheetRoute<T>(
            carried: carried,
            builder: builder,
            barrierDismissible: barrierDismissible,
            barrierLabel: label,
          ),
    useRootNavigator,
  );
}

/// The content of a sheet: a [title], a [child] or [slivers] that scroll, and [actions] at the bottom. Show it with
/// [showNeumorphicBottomSheet].
///
/// ```dart
/// NeumorphicBottomSheet(title: Text('Filters'), actions: [NeumorphicButton.filled(onPressed: apply, child: Text('Apply'))], child: filters)
/// ```
class NeumorphicBottomSheet extends StatelessWidget {
  /// A sheet with [child] or [slivers].
  const NeumorphicBottomSheet({
    super.key,
    this.title,
    this.child,
    this.slivers,
    this.controller,
    this.actions = const [],
    this.onClose,
    this.closeLabel,
    this.showClose = true,
    this.inPlace = false,
    this.style,
  }) : assert(child == null || slivers == null);

  /// The style; it overrides [NeumorphicThemeData.sheetStyle].
  final NeumorphicStyle? style;

  /// The title.
  final Widget? title;

  /// The content.
  final Widget? child;

  /// The content as slivers, such as for a long list, in place of [child].
  final List<Widget>? slivers;

  /// The scroll controller of the content; null creates one.
  final ScrollController? controller;

  /// The buttons at the bottom.
  final List<Widget> actions;

  /// Called when the close button is pressed; null closes the sheet.
  final VoidCallback? onClose;

  /// The name of the close button for a screen reader; null uses a text in the user's language.
  final String? closeLabel;

  /// Whether it has a close button.
  final bool showClose;

  /// Whether what it is in already sets its height and keeps it clear of the keyboard.
  final bool inPlace;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final route = inPlace ? null : ModalRoute.of(context);
    // Raised from a desktop's width the slab floats in the middle of the window: a grip says "drag me down" and means
    // nothing there, so it is left off (its close key stays).
    final floating = route is _RaisedRoute;
    // On ui_core's sheet route the whole slab drags, and its scroll view hands a drag down at its top to the sheet.
    final onSheet = route is _SheetRoute;
    final close =
        onClose ??
        (floating || onSheet ? () => Navigator.of(context).maybePop() : null);
    final header = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (floating)
          const SizedBox(height: 16)
        else
          ExcludeSemantics(
            child: SizedBox(
              height: NeumorphicChromeMetrics.targetOf(context).height,
              width: double.infinity,
              child: Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: t.colors.quiet,
                    borderRadius: BorderRadius.circular(
                      t.shapes.corner(2).radius,
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (title != null || showClose)
          Padding(
            // The close key's face ends on the body's keyline, 20 in, as the title starts on it (a dialog's does): at
            // 12 it would stand 8 px past the body's end and crowd the sheet's edge.
            padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    namesRoute: !inPlace,
                    // Its words whole at the reader's text size (helpers/whole_words.dart).
                    child: LayoutBuilder(
                      builder: (context, box) => neumorphicLabel(
                        neumorphicText(
                          title ?? const Text(''),
                          style: _titleStyle(t),
                          textScaler: neumorphicWholeWordScaler(
                            context,
                            neumorphicStringOf(title) ?? '',
                            _titleStyle(t),
                            box.maxWidth,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (showClose)
                  neumorphicAtEnd(
                    NeumorphicRoundButton(
                      neumorphicGlyph(context, RawGlyph.close),
                      semanticLabel:
                          closeLabel ??
                          NeumorphicLocalizations.of(context).close,
                      onPressed: close,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
    final own =
        controller ??
        (onSheet ? PrimaryScrollController.maybeOf(context) : null);
    // On the screen's bottom it runs down under the home bar, and what scrolls runs on too; its end and the actions
    // stand clear of the bar.
    final inset = onSheet ? MediaQuery.paddingOf(context).bottom : 0.0;
    final runsOn = onSheet && actions.isEmpty;
    final footer = actions.isNotEmpty
        ? Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + inset),
            child: _Actions(children: actions),
          )
        : runsOn
        ? null
        : const SizedBox(height: 20);
    return Semantics(
      scopesRoute: !inPlace,
      explicitChildNodes: true,
      child: NeumorphicSurface(
        cast: NeumorphicSurfaceLevel.slab,
        style: style,
        themeStyle: t.sheetStyle,
        outlined: true,
        extendBelow: onSheet ? 48 : 0,
        child: SafeArea(
          top: false,
          bottom: !inPlace && !onSheet,
          left: !inPlace,
          right: !inPlace,
          child: LayoutBuilder(
            builder: (context, box) => RawScrollingBody(
              controller: slivers == null ? own : null,
              expand: inPlace,
              // Slivers scroll by themselves.
              childMayScroll: slivers != null,
              // In a low window or with large text it all scrolls as soon as it does not fit.
              minChildHeight: inPlace
                  ? 0
                  : box.maxHeight < 400 ||
                        MediaQuery.textScalerOf(context).scale(1) > 1.3
                  ? double.infinity
                  : neumorphicFieldRoom(context),
              top: header,
              bottom: footer,
              child: slivers == null
                  ? Padding(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        0,
                        20,
                        runsOn ? 20 + inset : 0,
                      ),
                      child: child,
                    )
                  : CustomScrollView(
                      controller: own,
                      shrinkWrap: true,
                      slivers: [
                        ...slivers!,
                        if (runsOn)
                          SliverPadding(
                            padding: EdgeInsets.only(bottom: 20 + inset),
                          ),
                      ],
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
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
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
        DiagnosticsProperty<bool>('showClose', showClose, defaultValue: true),
      )
      ..add(DiagnosticsProperty<bool>('inPlace', inPlace, defaultValue: false));
  }
}

/// An option of a menu or a select, or a line between two of them.
@immutable
class NeumorphicMenuItem<T> {
  /// An option with [label] that stands for [value].
  const NeumorphicMenuItem(
    T this.value, {
    required this.label,
    this.icon,
    this.note,
    this.enabled = true,
    this.selected = false,
    this.danger = false,
  }) : divider = false;

  /// A line between two options.
  const NeumorphicMenuItem.divider()
    : value = null,
      label = null,
      icon = null,
      note = null,
      enabled = false,
      selected = false,
      danger = false,
      divider = true;

  /// The value it stands for.
  final T? value;

  /// The label.
  final Widget? label;

  /// A second text below the label.
  final Widget? note;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it can be chosen.
  final bool enabled;

  /// Whether it is marked as the chosen one.
  final bool selected;

  /// Whether it destroys something, such as deleting. It is then red, and has a warning mark if there is no [icon].
  final bool danger;

  /// Whether it is a line between two options.
  final bool divider;
}

/// A menu: a panel with a list of options. The arrow keys, Home, End and the first letter of an option move through it.
/// [showNeumorphicMenu] opens one beside a button.
///
/// ```dart
/// NeumorphicMenu<String>(items: const [NeumorphicMenuItem('copy', label: Text('Copy'))], onSelected: choose)
/// ```
class NeumorphicMenu<T> extends StatefulWidget {
  /// A menu with [items].
  const NeumorphicMenu({
    super.key,
    required this.items,
    this.onSelected,
    this.width,
    this.semanticLabel,
    this.autofocus = true,
    this.style,
    this.textStart,
  }) : assert((width ?? 1) > 0);

  /// The style; it overrides [NeumorphicThemeData.menuStyle]. It is for the panel and its rows.
  final NeumorphicStyle? style;

  /// How far from the start the labels begin, for the list of a select. Null is for an ordinary menu, which has space
  /// for icons there.
  final double? textStart;

  /// The options, in order.
  final List<NeumorphicMenuItem<T>> items;

  /// Called with the value of the chosen option.
  final ValueChanged<T>? onSelected;

  /// The width; null is as wide as the labels need, up to 280.
  final double? width;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;
  @override
  State<NeumorphicMenu<T>> createState() => _NeumorphicMenuState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('textStart', textStart, defaultValue: null))
      ..add(IterableProperty<NeumorphicMenuItem<T>>('items', items))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onSelected', onSelected))
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: true),
      );
  }
}

class _NeumorphicMenuState<T> extends State<NeumorphicMenu<T>> {
  final List<FocusNode> _nodes = [];
  final RawTypedLetters _letters = RawTypedLetters();
  bool _keyboardFocus = false;

  /// The space between the edge of the list and its rows.
  double _inset = neumorphicMenuInset;
  void _resizeNodes() {
    while (_nodes.length > widget.items.length) {
      _nodes.removeLast().dispose();
    }
    while (_nodes.length < widget.items.length) {
      _nodes.add(FocusNode());
    }
  }

  @override
  void initState() {
    super.initState();
    _resizeNodes();
    _keyboardFocus = HardwareKeyboard.instance.logicalKeysPressed.any(
      (key) =>
          key == LogicalKeyboardKey.enter ||
          key == LogicalKeyboardKey.space ||
          key == LogicalKeyboardKey.arrowDown ||
          key == LogicalKeyboardKey.arrowUp,
    );
    HardwareKeyboard.instance.addHandler(_keys);
  }

  /// Notes that the keyboard is in use, so that the option with the focus is raised.
  bool _keys(KeyEvent event) {
    if (event is KeyDownEvent && !_keyboardFocus && mounted) {
      setState(() => _keyboardFocus = true);
    }
    return false;
  }

  @override
  void didUpdateWidget(covariant NeumorphicMenu<T> old) {
    super.didUpdateWidget(old);
    _resizeNodes();
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_keys);
    _letters.dispose();
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  KeyEventResult _key(int index, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (!_keyboardFocus) setState(() => _keyboardFocus = true);
    final enabled = [
      for (var i = 0; i < widget.items.length; i++)
        if (!widget.items[i].divider && widget.items[i].enabled) i,
    ];
    if (enabled.isEmpty) return KeyEventResult.ignored;
    final at = enabled.indexOf(index);
    final key = event.logicalKey;
    int? target;
    if (key == LogicalKeyboardKey.arrowDown) {
      target = enabled[(at + 1) % enabled.length];
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      target = enabled[(at - 1 + enabled.length) % enabled.length];
    }
    if (key == LogicalKeyboardKey.home) target = enabled.first;
    if (key == LogicalKeyboardKey.end) target = enabled.last;
    final letter = target == null ? RawTypedLetters.letterOf(event) : null;
    if (letter != null) {
      final to = _letters.next(letter, [
        for (final i in enabled)
          neumorphicStringOf(widget.items[i].label) ?? '',
      ], at);
      if (to != null) target = enabled[to];
    }
    if (target == null) return KeyEventResult.ignored;
    _nodes[target].requestFocus();
    final context = _nodes[target].context;
    final row = context?.findRenderObject();
    if (context != null && row is RenderBox && row.attached) {
      // The row comes into view with the list's inset round it, so its lift is never cut by the list's edge.
      row.showOnScreen(
        rect: (Offset.zero & row.size).inflate(_inset),
        duration: NeumorphicMotion.of(context).move,
      );
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final menuLook = neumorphicStyleOf([widget.style, t.menuStyle], const {});
    final own = t.shapes.corner(t.shapes.slab);
    // A field's list whose options carry no glyph starts their words on the field's value.
    final field =
        widget.textStart == null ||
            widget.items.any((item) => item.icon != null)
        ? null
        : neumorphicFieldListInsets(
            widget.textStart!,
            frame:
                menuLook.shape?.dimensions
                    .resolve(Directionality.of(context))
                    .left ??
                0,
          );
    final inset = field?.panel ?? neumorphicMenuInset;
    _inset = inset;
    // A row's outline, concentric with the menu's: the menu's corners, an app's step on them too, moved in.
    OutlinedBorder rowBorderOf(int i) => NeumorphicShapes.inset(
      neumorphicCut(context, menuLook, own),
      inset +
          (menuLook.shape?.dimensions
                  .resolve(Directionality.of(context))
                  .left ??
              0),
    );
    var first = widget.items.indexWhere(
      (item) => item.enabled && !item.divider && item.selected,
    );
    if (first < 0) {
      first = widget.items.indexWhere((item) => item.enabled && !item.divider);
    }
    // Only a menu with a choice says which it is.
    final choosing = widget.items.any((item) => item.selected);
    final menu = Listener(
      onPointerDown: (_) {
        if (_keyboardFocus) setState(() => _keyboardFocus = false);
      },
      child: RawMenuSemantics(
        semanticLabel: widget.semanticLabel,
        child: NeumorphicSurface(
          cast: NeumorphicSurfaceLevel.part,
          style: widget.style,
          themeStyle: t.menuStyle,
          radius: t.shapes.slab,
          outlined: true,
          child: _MenuWidth(
            width: widget.width ?? 280,
            // As wide as its words, unless a width is given or an entry is more than words: a drawn one may not say
            // how wide it is.
            hugs:
                widget.width == null &&
                widget.items.every(
                  (item) =>
                      item.divider ||
                      neumorphicStringOf(item.label) != null &&
                          (item.note == null ||
                              neumorphicStringOf(item.note) != null),
                ),
            // A field's list starts at the field's width and widens to fit its widest entry, the chosen one in bold
            // with its check: an option's words never break onto a second line.
            least: widget.textStart != null && widget.width != null,
            inset: inset,
            child: SingleChildScrollView(
              // Room round the list so nearby recessed field edges do not peek through the popup's short cast
              // shadow as a second slab. It is inside the scroll, so a lit row's lift at the list's edge has the
              // inset to cast into rather than being cut by the scroll's edge.
              padding: EdgeInsets.all(inset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < widget.items.length; i++)
                    if (widget.items[i].divider)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: SizedBox(
                          height: neumorphicRuleWidth,
                          child: ColoredBox(color: t.colors.quiet),
                        ),
                      )
                    else
                      // The pointer's moves take the keys' place, as in a native menu: one place in the list, never
                      // a lifted row and a raised one at once. A move, not a row scrolled under a resting pointer:
                      // the pointer's row stands up, and the keys go on from it.
                      MouseRegion(
                        // Not a finger's hover: the web sends one as a finger lifts, and no
                        // exit follows it.
                        onHover: (event) {
                          if (event.kind == PointerDeviceKind.touch) return;
                          if (_keyboardFocus) {
                            setState(() => _keyboardFocus = false);
                          }
                          if (widget.items[i].enabled && !_nodes[i].hasFocus) {
                            _nodes[i].requestFocus();
                          }
                        },
                        child: NeumorphicTap(
                          semanticLabel: neumorphicStringOf(
                            widget.items[i].label,
                          ),
                          shape: rowBorderOf(i),
                          selected: choosing ? widget.items[i].selected : null,
                          onPressed:
                              !widget.items[i].enabled ||
                                  widget.onSelected == null
                              ? null
                              : () => widget.onSelected!(
                                  widget.items[i].value as T,
                                ),
                          focusNode: _nodes[i],
                          // The row draws the keys' place itself, as the one quiet
                          // sink the pointer's row has (below).
                          showFocus: false,
                          autofocus: widget.autofocus && i == first,
                          onKeyEvent: (_, event) => _key(i, event),
                          child: Builder(
                            builder: (context) {
                              final states = NeumorphicStatesScope.of(context);
                              final look = neumorphicStyleOf([
                                widget.style,
                                t.menuStyle,
                              ], states);
                              // The chosen row alone is pressed in at rest, under the pigment's wash; a row
                              // held under a finger presses in deeper while it is held; the pointer's row sinks a
                              // little into the panel, and the keys' place sinks the same a little deeper, only
                              // once the keys moved to it (autofocus alone is not keyboard input). The pointer's row
                              // sinks only while the pointer moved last: once the keys move, theirs is the one row,
                              // wherever the pointer rests.
                              final chosen = widget.items[i].selected;
                              // What destroys says so in red, its glyph and its words, while it can be used.
                              final danger =
                                  widget.items[i].danger &&
                                      widget.items[i].enabled
                                  ? t.colors.danger
                                  : null;
                              final held =
                                  !chosen &&
                                  states.contains(WidgetState.pressed);
                              final over =
                                  !chosen &&
                                  !held &&
                                  !_keyboardFocus &&
                                  states.contains(WidgetState.hovered);
                              final keys =
                                  _keyboardFocus &&
                                  !held &&
                                  states.contains(WidgetState.focused);
                              final row = CustomPaint(
                                painter:
                                    held ||
                                        (chosen && look.backgroundColor != null)
                                    ? _MenuRowRelief(
                                        t.colors,
                                        neumorphicElevation(t, look),
                                        look.backgroundColor ??
                                            t.colors.background,
                                        rowBorderOf(i),
                                      )
                                    : over || (keys && !chosen)
                                    ? NeumorphicPanelRowRaise(
                                        t.colors,
                                        neumorphicElevation(t, look),
                                        rowBorderOf(i),
                                        focus: keys,
                                      )
                                    : null,
                                foregroundPainter: keys && chosen
                                    ? NeumorphicPanelRowRaise(
                                        t.colors,
                                        neumorphicElevation(t, look),
                                        rowBorderOf(i),
                                        shadingOnly: true,
                                      )
                                    : null,
                                // As tall on pointer platforms too; a shorter row can expose a field edge below
                                // the popup.
                                child: Container(
                                  constraints: const BoxConstraints(
                                    minHeight: neumorphicOptionHeight,
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: field?.row ?? 10,
                                    vertical: 10,
                                  ),
                                  child: Row(
                                    children: [
                                      if (field == null) ...[
                                        SizedBox(
                                          width: math.max(
                                            20,
                                            look.iconSize ?? 20,
                                          ),
                                          child: widget.items[i].selected
                                              ? neumorphicGlyph(
                                                  context,
                                                  RawGlyph.check,
                                                  color:
                                                      look.foregroundColor ??
                                                      t
                                                          .colors
                                                          .pigmentTextOnTint,
                                                  size: look.iconSize,
                                                )
                                              // A row that destroys says so at its start: its own glyph, or the
                                              // warning mark where it has none (at the row's far end it read as
                                              // stray, apart from the words it qualifies).
                                              : widget.items[i].icon == null
                                              ? (widget.items[i].danger
                                                    ? Icon(
                                                        NeumorphicGlyphs
                                                            .triangleAlert,
                                                        color:
                                                            look.foregroundColor ??
                                                            danger,
                                                        size: look.iconSize,
                                                      )
                                                    : null)
                                              : neumorphicIconSlot(
                                                  widget.items[i].icon!,
                                                  color:
                                                      look.foregroundColor ??
                                                      danger,
                                                  size: look.iconSize,
                                                ),
                                        ),
                                        const SizedBox(width: 10),
                                      ],
                                      Expanded(
                                        child: neumorphicLabel(
                                          neumorphicText(
                                            widget.items[i].label!,
                                            style: t.textTheme.body
                                                .copyWith(
                                                  color: widget.items[i].enabled
                                                      ? danger ?? t.colors.text
                                                      : t.colors.textTertiary,
                                                  fontWeight:
                                                      widget.items[i].selected
                                                      ? FontWeight.w700
                                                      : FontWeight.w500,
                                                )
                                                .merge(look.textStyle)
                                                .copyWith(
                                                  color: look.foregroundColor,
                                                ),
                                          ),
                                        ),
                                      ),
                                      if (widget.items[i].danger &&
                                          field != null) ...[
                                        const SizedBox(width: 8),
                                        neumorphicGlyph(
                                          context,
                                          RawGlyph.warning,
                                          color: look.foregroundColor ?? danger,
                                          size: 16,
                                        ),
                                      ],
                                      if (widget.items[i].note != null) ...[
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: neumorphicText(
                                            widget.items[i].note!,
                                            style: t.textTheme.micro
                                                .merge(look.textStyle)
                                                .copyWith(
                                                  color: look.foregroundColor,
                                                ),
                                          ),
                                        ),
                                      ],
                                      if (field != null &&
                                          widget.items[i].selected) ...[
                                        const SizedBox(width: 10),
                                        neumorphicGlyph(
                                          context,
                                          RawGlyph.check,
                                          color:
                                              look.foregroundColor ??
                                              t.colors.pigmentTextOnTint,
                                          size: look.iconSize,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                              return NeumorphicChosenBand(
                                chosen: chosen && look.backgroundColor == null,
                                border: rowBorderOf(i),
                                child: row,
                              );
                            },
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
    // A field's list takes the field's width; any other menu, shown in place, keeps its raised width.
    return field != null
        ? menu
        : _keepsRaisedWidth(menu, least: 180, most: 320);
  }
}

class _MenuRowRelief extends CustomPainter {
  const _MenuRowRelief(this.colors, this.elevation, this.fill, this.border);
  final OutlinedBorder border;
  final NeumorphicColors colors;
  final NeumorphicReliefDepth elevation;
  final Color? fill;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final shape = border.neumorphicPath(box);
    final tint =
        fill ??
        Color.alphaBlend(
          colors.pigment.withValues(alpha: .08),
          colors.background,
        );
    // In dark mode a held row lifts its lip and deepens its shade further than in light mode: the wall's own pair sits
    // too close to the dark panel for a press to read.
    final night = colors.dark;
    neumorphicPaintPressed(
      canvas,
      shape,
      colors,
      light: night ? (const Offset(-2, -2), 4) : (const Offset(-1, -1), 3),
      lightColor: night
          ? Color.lerp(colors.background, colors.highlight, 3.4)
          : null,
      dark: night ? (const Offset(2, 2), 4) : (const Offset(1, 1), 3),
      darkColor: night
          ? colors.shadowInset.withValues(
              alpha: math.min(1, colors.shadowInset.a * 2),
            )
          : null,
      surface: RawLinearGradient(colors: [tint, tint]).createShader(box),
      tone: neumorphicIsColourSurface(fill, colors) ? fill : null,
      elevation: elevation,
    );
  }

  @override
  bool shouldRepaint(_MenuRowRelief old) =>
      old.colors != colors ||
      old.elevation != elevation ||
      old.fill != fill ||
      old.border != border;
}

/// The width of a menu: [width], or with [hugs] as wide as its labels need, up to [width]. With [least] it is at least
/// [width].
class _MenuWidth extends StatelessWidget {
  const _MenuWidth({
    required this.width,
    required this.least,
    required this.hugs,
    required this.inset,
    required this.child,
  });
  final double width;
  final bool least;
  final bool hugs;
  final double inset;
  final Widget child;

  // [child] carries the [inset] round its rows: a field's list is [width] wide at least, a menu [width] plus it.
  @override
  Widget build(BuildContext context) => least
      ? ConstrainedBox(
          constraints: BoxConstraints(minWidth: math.max(0, width)),
          child: IntrinsicWidth(child: child),
        )
      : hugs
      ? ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width + 2 * inset),
          child: IntrinsicWidth(child: child),
        )
      : SizedBox(width: width + 2 * inset, child: child);
}

class _AnchorLayout extends SingleChildLayoutDelegate {
  const _AnchorLayout(
    this.anchor,
    this.direction,
    this.padding, {
    this.width,
    this.tooltip = false,
    this.widens = false,
    this.align = RawPopoverAlign.start,
    this.gap = 4,
  });
  final Rect anchor;
  final TextDirection direction;
  final EdgeInsets padding;
  final double? width;
  final bool tooltip;

  /// Whether [width] is only the smallest width, for the list of a field.
  final bool widens;

  /// How it lines up with [anchor].
  final RawPopoverAlign align;

  /// The space between it and [anchor].
  final double gap;
  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final available = math.max(
      0.0,
      constraints.maxWidth - padding.horizontal - 16,
    );
    final w = math.min(
      widens
          ? math.max(width ?? 0, neumorphicWideControlMax)
          : width ?? (tooltip ? 280 : 320),
      available,
    );
    return BoxConstraints(
      maxWidth: w,
      minWidth: tooltip ? 0 : math.min(width ?? 180, w),
      maxHeight: math.max(0, constraints.maxHeight - padding.vertical - 16),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size child) {
    final below = size.height - padding.bottom - anchor.bottom - 4 - gap;
    final above = anchor.top - padding.top - 4 - gap;
    final preferBelow = tooltip
        ? above < child.height
        : below >= child.height || below >= above;
    final rtl = direction == TextDirection.rtl;
    final x = switch (tooltip ? RawPopoverAlign.center : align) {
      RawPopoverAlign.center => anchor.center.dx - child.width / 2,
      RawPopoverAlign.start when rtl => anchor.right - child.width,
      RawPopoverAlign.end when !rtl => anchor.right - child.width,
      _ => anchor.left,
    };
    final y = preferBelow
        ? anchor.bottom + gap
        : anchor.top - child.height - gap;
    final left = padding.left + 8, top = padding.top + 8;
    return Offset(
      x.clamp(
        left,
        math.max(left, size.width - padding.right - child.width - 8),
      ),
      y.clamp(
        top,
        math.max(top, size.height - padding.bottom - child.height - 8),
      ),
    );
  }

  @override
  bool shouldRelayout(_AnchorLayout old) =>
      old.anchor != anchor ||
      old.direction != direction ||
      old.padding != padding ||
      old.width != width ||
      old.tooltip != tooltip ||
      old.widens != widens ||
      old.align != align ||
      old.gap != gap;
}

/// Opens a menu beside [anchor], in screen coordinates, and completes with the value of the chosen option, or with null
/// if none is chosen.
///
/// [align] is whether it lines up with the start, the middle or the end of that place. [label] is its name for a screen
/// reader. With [matchWidth] it is as wide as that place. [textStart] is how far from the start the labels begin, for
/// the list of a select; null leaves space for icons there. [style] overrides [NeumorphicThemeData.menuStyle].
///
/// To tell a screen reader whether the menu is open, put a [RawOpener] round the button that opens it.
///
/// [closeLabel] is what a screen reader calls the place beside it, where a press closes it; null takes a text in the
/// app's language.
///
/// ```dart
/// showNeumorphicMenu<String>(context, anchor: rect, items: const [NeumorphicMenuItem('copy', label: Text('Copy'))])
/// ```
Future<T?> showNeumorphicMenu<T>(
  BuildContext context, {
  required Rect anchor,
  required List<NeumorphicMenuItem<T>> items,
  double? width,
  bool matchWidth = false,
  RawPopoverAlign align = RawPopoverAlign.start,
  bool useRootNavigator = true,
  String? label,
  String? closeLabel,
  NeumorphicStyle? style,
  double? textStart,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final box = navigator.context.findRenderObject() as RenderBox;
  final local = anchor.shift(-box.localToGlobal(Offset.zero));
  final carried = _Carried(context, navigator.context);
  // From a control in a popover (a select in a filter popover), the popover
  // stays open under it.
  return RawPopover.stayOpenWhile(
    context,
    _push(
      context,
      _RaisedRoute<T>(
        carried: carried,
        kind: _RaisedKind.menu,
        dismissible: true,
        closeLabel: closeLabel ?? carried.words.close,
        builder: (context) {
          final media = MediaQuery.of(context);
          return CustomSingleChildLayout(
            delegate: _AnchorLayout(
              local,
              carried.direction,
              media.padding + EdgeInsets.only(bottom: media.viewInsets.bottom),
              width: matchWidth ? anchor.width : width,
              widens: matchWidth && textStart != null,
              align: align,
              // A field's list stands clear of its field, as every field's list does.
              gap: textStart != null ? neumorphicFieldListGap : 4,
            ),
            child: NeumorphicMenu<T>(
              style: style,
              textStart: textStart,
              items: items,
              width: matchWidth ? anchor.width : width,
              semanticLabel: label,
              onSelected: (value) => Navigator.of(context).pop(value),
            ),
          );
        },
      ),
      useRootNavigator,
    ),
  );
}

/// An open tooltip or snack bar, to close it from your code.
abstract class NeumorphicRaised {
  /// Closes it. Calling it again does nothing.
  void dismiss();

  /// Completes when it is closed.
  Future<void> get closed;
}

class _Overlaid implements NeumorphicRaised {
  _Overlaid(this.overlay);
  final OverlayState overlay;
  OverlayEntry? entry;
  VoidCallback? leave, beforeDismiss;
  FocusScopeNode? focusScope;
  final _closed = Completer<void>();
  bool _going = false;
  @override
  Future<void> get closed => _closed.future;
  @override
  void dismiss() {
    if (_going) return;
    _going = true;
    beforeDismiss?.call();
    if (leave == null) {
      remove();
    } else {
      leave!();
    }
  }

  void remove() {
    if (entry == null) return;
    final old = entry!;
    entry = null;
    old.remove();
    old.dispose();
    complete();
  }

  void complete() {
    _going = true;
    if (!_closed.isCompleted) _closed.complete();
  }
}

class _OverlayMotion extends StatefulWidget {
  const _OverlayMotion({
    required this.handle,
    required this.motion,
    required this.child,
    this.rise = 0,
  });
  final _Overlaid handle;
  final NeumorphicMotion motion;
  final Widget child;
  final double rise;
  @override
  State<_OverlayMotion> createState() => _OverlayMotionState();
}

class _OverlayMotionState extends State<_OverlayMotion>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.motion.move,
    reverseDuration: widget.motion.leave,
  );
  @override
  void initState() {
    super.initState();
    widget.handle.leave = () =>
        _controller.reverse().then((_) => widget.handle.remove());
    _controller.forward();
  }

  @override
  void dispose() {
    widget.handle.leave = null;
    widget.handle.remove();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) {
      final value = widget.motion.enter.transform(_controller.value);
      return Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, widget.rise * (1 - value)),
          child: child,
        ),
      );
    },
  );
}

/// The panel of a tooltip. A [NeumorphicTooltip] shows it by itself.
///
/// ```dart
/// NeumorphicTooltipSurface(message: 'Share this view')
/// ```
class NeumorphicTooltipSurface extends StatelessWidget {
  /// A panel that says [message].
  const NeumorphicTooltipSurface({
    super.key,
    required this.message,
    this.style,
  });

  /// The style; it overrides [NeumorphicThemeData.tooltipStyle].
  final NeumorphicStyle? style;

  /// The text.
  final String message;
  @override
  Widget build(BuildContext context) => _keepsRaisedWidth(
    most: 280,
    NeumorphicSurface(
      cast: NeumorphicSurfaceLevel.part,
      style: style,
      themeStyle: NeumorphicTheme.of(context).tooltipStyle,
      radius: NeumorphicTheme.of(context).shapes.chip,
      outlined: true,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: _Balanced(
        message,
        style: NeumorphicTheme.of(context).textTheme.caption
            .merge(
              neumorphicStyleOf([
                style,
                NeumorphicTheme.of(context).tooltipStyle,
              ], const {}).textStyle,
            )
            // The tooltip's one message is read, in the ink: in the caption's quiet ink it would read faintly in
            // dark mode.
            .copyWith(
              color:
                  neumorphicStyleOf([
                    style,
                    NeumorphicTheme.of(context).tooltipStyle,
                  ], const {}).foregroundColor ??
                  NeumorphicTheme.of(context).colors.text,
            ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('message', message));
  }
}

/// A centred text, as narrow as its number of lines allows, so that no word is alone on the last line.
class _Balanced extends StatelessWidget {
  const _Balanced(this.text, {required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: DefaultTextStyle.of(context).style.merge(style),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: c.maxWidth);
      final lines = tp.computeLineMetrics().length;
      var width = tp.width;
      if (lines > 1) {
        var lo = 0.0, hi = c.maxWidth;
        for (var i = 0; i < 12 && hi - lo > 1; i++) {
          final mid = (lo + hi) / 2;
          tp.layout(maxWidth: mid);
          if (tp.computeLineMetrics().length > lines) {
            lo = mid;
          } else {
            hi = mid;
          }
        }
        width = hi;
      }
      tp.dispose();
      return SizedBox(
        width: math.min(width.ceilToDouble() + 1, c.maxWidth),
        child: Text(text, style: style, textAlign: TextAlign.center),
      );
    },
  );
}

/// Keeps [face] between [least] and [most] wide in a page, where it could be as wide as the page.
Widget _keepsRaisedWidth(
  Widget face, {
  double least = 0,
  required double most,
}) => Align(
  alignment: AlignmentDirectional.centerStart,
  widthFactor: 1,
  heightFactor: 1,
  child: ConstrainedBox(
    constraints: BoxConstraints(minWidth: least, maxWidth: most),
    child: face,
  ),
);

void _escapeOverlay(_Overlaid handle) {
  final layer = _EscapeLayer(() => !handle._closed.isCompleted, handle.dismiss);
  _registerEscape(layer);
  handle.closed.whenComplete(() => _removeEscape(layer));
}

/// Shows a tooltip beside [anchor], in screen coordinates. Close it with the [NeumorphicRaised] that you get back;
/// Escape closes it too. For the tooltip of a widget, use a [NeumorphicTooltip].
///
/// [style] overrides [NeumorphicThemeData.tooltipStyle].
///
/// ```dart
/// final tip = showNeumorphicTooltip(context, message: 'Share', anchor: rect);
/// ```
NeumorphicRaised showNeumorphicTooltip(
  BuildContext context, {
  required String message,
  required Rect anchor,
  NeumorphicStyle? style,
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  final box = overlay.context.findRenderObject() as RenderBox;
  final local = anchor.shift(-box.localToGlobal(Offset.zero));
  final carried = _Carried(context, overlay.context);
  final handle = _Overlaid(overlay);
  _escapeOverlay(handle);
  handle.entry = OverlayEntry(
    builder: (context) => carried.wrap(
      IgnorePointer(
        child: ExcludeSemantics(
          child: _OverlayMotion(
            handle: handle,
            motion: carried.motion,
            child: CustomSingleChildLayout(
              delegate: _AnchorLayout(
                local,
                carried.direction,
                MediaQuery.paddingOf(context),
                tooltip: true,
              ),
              child: NeumorphicTooltipSurface(message: message, style: style),
            ),
          ),
        ),
      ),
    ),
  );
  overlay.insert(handle.entry!);
  return handle;
}

/// A tooltip: a short text above [child] while a mouse is over it, when it gets the keyboard focus, or on a long press.
/// A screen reader reads it too.
///
/// ```dart
/// NeumorphicTooltip(message: 'Share', child: NeumorphicRoundButton(Icon(NeumorphicGlyphs.info), semanticLabel: 'Share', onPressed: share))
/// ```
class NeumorphicTooltip extends StatelessWidget {
  /// A tooltip for [child] with [message].
  const NeumorphicTooltip({
    super.key,
    required this.message,
    required this.child,
    this.wait = const Duration(milliseconds: 400),
    this.style,
  });

  /// The style; it overrides [NeumorphicThemeData.tooltipStyle].
  final NeumorphicStyle? style;

  /// The text.
  final String message;

  /// The widget it explains.
  final Widget child;

  /// How long the mouse has to be over [child] before the tooltip shows.
  final Duration wait;
  @override
  Widget build(BuildContext context) => RawTooltipSemantics(
    // ui_core's placement: above the control, centred on it, below where there is no room.
    child: RawTooltipPlacement(
      builder: (context, positionDelegate) => RawTooltip(
        semanticsTooltip: message,
        hoverDelay: wait,
        positionDelegate: positionDelegate,
        ignorePointer: true,
        // The tip fades on its own spring (_NeumorphicTipFade), from the way this animation runs; the tip stays in
        // the overlay until the spring has faded it out.
        animationStyle: _NeumorphicTipFade.life,
        tooltipBuilder: (context, animation) => RawTooltipContent(
          animation: animation,
          child: ExcludeSemantics(
            child: _NeumorphicTipFade(
              showing: animation,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 280),
                child: NeumorphicTooltipSurface(message: message, style: style),
              ),
            ),
          ),
        ),
        // Shows the tip while the control has the keys' focus, as a hover does.
        child: RawTooltipFocusTrigger(
          // The tip points at the child's middle: a round key under it stands its face there, not at its target's
          // start.
          child: NeumorphicSurfacePlace(
            alignment: AlignmentDirectional.center,
            child: child,
          ),
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('message', message))
      ..add(
        DiagnosticsProperty<Duration>(
          'wait',
          wait,
          defaultValue: const Duration(milliseconds: 400),
        ),
      );
  }
}

/// Fades a tooltip in and out, as [showing] says.
class _NeumorphicTipFade extends StatefulWidget {
  const _NeumorphicTipFade({required this.showing, required this.child});

  /// How long the [RawTooltip] keeps a hidden tooltip, so that it can fade out.
  static const AnimationStyle life = AnimationStyle(
    duration: Duration(milliseconds: 150),
    reverseDuration: Duration(milliseconds: 300),
  );

  final Animation<double> showing;
  final Widget child;

  @override
  State<_NeumorphicTipFade> createState() => _NeumorphicTipFadeState();
}

class _NeumorphicTipFadeState extends State<_NeumorphicTipFade>
    with SingleTickerProviderStateMixin {
  late final AnimationController _opacity = AnimationController(vsync: this);
  bool? _shown;

  @override
  void initState() {
    super.initState();
    widget.showing.addStatusListener(_follow);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _follow(widget.showing.status);
  }

  @override
  void didUpdateWidget(_NeumorphicTipFade old) {
    super.didUpdateWidget(old);
    if (old.showing != widget.showing) {
      old.showing.removeStatusListener(_follow);
      widget.showing.addStatusListener(_follow);
      _follow(widget.showing.status);
    }
  }

  @override
  void dispose() {
    widget.showing.removeStatusListener(_follow);
    _opacity.dispose();
    super.dispose();
  }

  void _follow(AnimationStatus status) {
    final shown = status.isForwardOrCompleted;
    if (shown == _shown) return;
    _shown = shown;
    _opacity.springTo(
      shown ? 1 : 0,
      RawMotionPolicy.of(context).effects(dampingRatio: 1, stiffness: 1600),
    );
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _opacity, child: widget.child);
}

/// The panel of a snack bar, with an icon for its [tone], an optional button and a close button. Show one with
/// [showNeumorphicSnackBar].
///
/// ```dart
/// NeumorphicSnackBar(message: Text('Saved'), tone: NeumorphicTone.success, actionLabel: Text('Undo'), onAction: undo)
/// ```
class NeumorphicSnackBar extends StatelessWidget {
  /// A panel that says [message].
  const NeumorphicSnackBar({
    required this.message,
    super.key,
    this.title,
    this.tone = NeumorphicTone.info,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
    this.dismissLabel,
    this.style,
    this.live = true,
  });

  /// Whether a screen reader reads it when it appears.
  final bool live;

  /// The style; it overrides [NeumorphicThemeData.snackBarStyle].
  final NeumorphicStyle? style;

  /// The text.
  final Widget message;

  /// The title above the text.
  final Widget? title;

  /// The label of its button; null shows none.
  final Widget? actionLabel;

  /// The name of the close button for a screen reader; null uses a text in the user's language.
  final String? dismissLabel;

  /// What the message means, which decides its icon.
  final NeumorphicTone tone;

  /// Called when its button is pressed.
  final VoidCallback? onAction;

  /// Called when the close button is pressed; null shows no such button.
  final VoidCallback? onDismiss;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([style, t.snackBarStyle], const {});
    final icon = switch (tone) {
      NeumorphicTone.info => RawGlyph.info,
      NeumorphicTone.success => RawGlyph.success,
      NeumorphicTone.warning => RawGlyph.warning,
      NeumorphicTone.danger => RawGlyph.error,
    };
    final titleStyle = t.textTheme.title
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    final messageStyle = t.textTheme.body
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    // The first line stands on the line of the keys beside it, the middle of their targets: from the top of the row
    // it sat a line above 'Undo' and the dismiss key. With no key it stays at the top. The dismiss key stands at the
    // medium line, as an icon key does; the act's link, at the touch floor, stands in a slot as tall, so the words, the
    // act and the key share one middle.
    final firstLine = neumorphicLineHeight(
      context,
      title != null ? titleStyle : messageStyle,
    );
    final floor = NeumorphicChromeMetrics.targetOf(context).height;
    final beside = onDismiss != null
        ? math.max(floor, NeumorphicChromeMetrics.lineOf(context))
        : floor;
    final lead = actionLabel != null || onDismiss != null
        ? math.max(0.0, (beside - firstLine) / 2)
        : 0.0;
    final glyph = look.iconSize ?? 22;
    final words = Padding(
      padding: EdgeInsets.only(top: lead),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) neumorphicText(title!, style: titleStyle),
          neumorphicText(message, style: messageStyle),
        ],
      ),
    );
    return Semantics(
      liveRegion: live,
      container: true,
      child: _keepsRaisedWidth(
        most: 560,
        NeumorphicSurface(
          cast: NeumorphicSurfaceLevel.slab,
          style: style,
          themeStyle: t.snackBarStyle,
          radius: t.shapes.well,
          outlined: true,
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                      top: lead + math.max(0.0, (firstLine - glyph) / 2),
                    ),
                    child: neumorphicIconSlot(
                      neumorphicGlyph(context, icon),
                      size: glyph,
                      color: look.foregroundColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    // The act stands at the words' end, its target level with them (on a line of its own under them
                    // its target would leave a tall empty band in the toast), while that costs the words no line: at
                    // twice the text it would hold the end and break the message one word to a line.
                    child: actionLabel == null
                        ? words
                        : NeumorphicBesideOrUnder(
                            need: 0,
                            centre: false,
                            mark: 0,
                            children: [
                              words,
                              ConstrainedBox(
                                constraints: BoxConstraints(minHeight: beside),
                                child: Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  widthFactor: 1,
                                  heightFactor: 1,
                                  // On one line with the words, and as large as
                                  // they are.
                                  child: NeumorphicLink(
                                    style: NeumorphicStyle(
                                      textStyle: WidgetStatePropertyAll(
                                        TextStyle(
                                          fontSize: messageStyle.fontSize,
                                          height: messageStyle.height,
                                          leadingDistribution:
                                              TextLeadingDistribution.even,
                                        ),
                                      ),
                                    ),
                                    onPressed: onAction,
                                    child: actionLabel!,
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                  if (onDismiss != null) ...[
                    const SizedBox(width: 8),
                    neumorphicAtEnd(
                      NeumorphicRoundButton(
                        neumorphicGlyph(context, RawGlyph.close),
                        semanticLabel:
                            dismissLabel ??
                            NeumorphicLocalizations.of(context).dismiss,
                        onPressed: onDismiss,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('live', live, defaultValue: true))
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('message', message))
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>(
          'actionLabel',
          actionLabel,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('dismissLabel', dismissLabel, defaultValue: null))
      ..add(
        EnumProperty<NeumorphicTone>(
          'tone',
          tone,
          defaultValue: NeumorphicTone.info,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onAction', onAction))
      ..add(ObjectFlagProperty<VoidCallback>.has('onDismiss', onDismiss));
  }
}

final _snackBars = Expando<_Overlaid>();

/// Shows a short message at the bottom of the screen: for 4 seconds, or for 10 with an action, or longer with a
/// [duration]. It stays while a mouse is over it or it has the focus. Escape closes it.
///
/// [style] overrides [NeumorphicThemeData.snackBarStyle].
///
/// [tone] is what the message means, which decides its icon. [bottom] is how much higher it is than usual, to stay
/// clear of a bar at the bottom. [dismissLabel] is the name of the close button for a screen reader; null takes a text
/// in the app's language.
///
/// ```dart
/// showNeumorphicSnackBar(context, message: 'Saved', actionLabel: 'Undo', onAction: undo)
/// ```
NeumorphicRaised showNeumorphicSnackBar(
  BuildContext context, {
  required String message,
  String? title,
  NeumorphicTone tone = NeumorphicTone.info,
  String? actionLabel,
  VoidCallback? onAction,
  Duration? duration,
  double bottom = 0,
  String? dismissLabel,
  NeumorphicStyle? style,
}) {
  // Time to read it, and with an act time to reach it: 4 s at least, 10 s with an action; a shorter [duration] is
  // raised to that.
  final least = actionLabel == null
      ? const Duration(seconds: 4)
      : const Duration(seconds: 10);
  final shown = duration == null || duration < least ? least : duration;
  // Under a toaster it queues there, where snack bars stack and wait their turn; a call that sets its own placement or
  // style stands on its own in the overlay.
  final toaster = bottom == 0 && dismissLabel == null && style == null
      ? RawToaster.maybeOf(context)
      : null;
  if (toaster != null) {
    return _Toasted(
      toaster.show(
        RawToast(
          message: message,
          title: title,
          actionLabel: actionLabel,
          onAction: onAction,
          duration: shown,
          data: tone,
        ),
      ),
    );
  }
  final overlay = Overlay.of(context, rootOverlay: true);
  final carried = _Carried(context, overlay.context);
  final focus = FocusManager.instance.primaryFocus;
  _snackBars[overlay]?.dismiss();
  final handle = _Overlaid(overlay);
  _snackBars[overlay] = handle;
  _escapeOverlay(handle);
  handle.closed.whenComplete(() {
    if (identical(_snackBars[overlay], handle)) _snackBars[overlay] = null;
  });
  handle.beforeDismiss = () {
    final owner = focus?.context;
    if ((handle.focusScope?.hasFocus ?? false) &&
        owner != null &&
        owner.mounted &&
        focus!.canRequestFocus &&
        (ModalRoute.of(owner)?.isCurrent ?? true)) {
      focus.requestFocus();
    }
  };
  void close() => handle.dismiss();
  handle.entry = OverlayEntry(
    builder: (context) => carried.wrap(
      _SnackHost(
        handle: handle,
        motion: carried.motion,
        duration: shown,
        bottom: bottom,
        onClose: close,
        hasAction: onAction != null,
        child: NeumorphicSnackBar(
          message: Text(message),
          style: style,
          title: neumorphicTextOf(title),
          tone: tone,
          actionLabel: neumorphicTextOf(actionLabel),
          onAction: onAction == null
              ? null
              : () {
                  onAction();
                  close();
                },
          onDismiss: close,
          dismissLabel: dismissLabel,
        ),
      ),
    ),
  );
  overlay.insert(handle.entry!);
  return handle;
}

class _Toasted implements NeumorphicRaised {
  _Toasted(this.handle);
  final RawToastController handle;

  @override
  void dismiss() => handle.dismiss();

  @override
  Future<void> get closed => handle.closed;
}

class _SnackHost extends StatefulWidget {
  const _SnackHost({
    required this.handle,
    required this.motion,
    required this.duration,
    required this.bottom,
    required this.hasAction,
    required this.onClose,
    required this.child,
  });
  final _Overlaid handle;
  final NeumorphicMotion motion;
  final Duration duration;
  final double bottom;
  final bool hasAction;
  final VoidCallback onClose;
  final Widget child;
  @override
  State<_SnackHost> createState() => _SnackHostState();
}

class _SnackHostState extends State<_SnackHost> {
  final _focus = FocusScopeNode();
  Timer? _timer;
  @override
  void initState() {
    super.initState();
    widget.handle.focusScope = _focus;
  }

  bool _hovered = false, _focused = false;
  void _wait() {
    _timer?.cancel();
    if (_hovered ||
        _focused ||
        (widget.hasAction && MediaQuery.accessibleNavigationOf(context))) {
      return;
    }
    _timer = Timer(widget.duration, widget.onClose);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _wait();
  }

  @override
  void dispose() {
    _timer?.cancel();
    widget.handle.focusScope = null;
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + widget.bottom + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: _OverlayMotion(
            handle: widget.handle,
            motion: widget.motion,
            rise: 12,
            child: FocusScope(
              node: _focus,
              includeSemantics: false,
              onFocusChange: (value) {
                _focused = value;
                _wait();
              },
              child: MouseRegion(
                onEnter: (_) {
                  _hovered = true;
                  _wait();
                },
                onExit: (_) {
                  _hovered = false;
                  _wait();
                },
                child: Dismissible(
                  key: ObjectKey(widget.handle),
                  direction: DismissDirection.down,
                  movementDuration: widget.motion.leave,
                  resizeDuration: null,
                  onDismissed: (_) => widget.onClose(),
                  child: SingleChildScrollView(child: widget.child),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The style of the title of a dialog or a sheet.
TextStyle _titleStyle(NeumorphicThemeData t) =>
    t.textTheme.text(24, 30, weight: FontWeight.w600);
