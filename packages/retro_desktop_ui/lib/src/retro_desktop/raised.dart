// Popup surfaces share one route and overlay policy: a square window, captured
// theme and direction, keyboard dismissal, and instant motion by default.
import 'parts/marks.dart';

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'behavior.dart';
import 'component_themes.dart';
import 'acts.dart';
import 'device.dart';
import 'localizations.dart';
import 'parts/layout.dart';
import 'parts/list_lines.dart' show retroDesktopOptionPadding;
import 'press.dart';
import 'route_theme.dart';
import 'theme.dart';
import 'shapes.dart';
import 'tone.dart';
import 'parts/face.dart';
import 'parts/caps.dart';
import 'tokens.dart';
import 'parts/common.dart' show RetroDesktopLastInput, retroDesktopHeldWell;

import 'glyphs.dart' show RetroDesktopGlyph;
import 'parts/modal.dart';
import 'parts/actions.dart';
import 'frames.dart' show retroDesktopTitleBar, retroDesktopWindowFrame;
import 'parts/glyph.dart';
import 'parts/words.dart';

class _WordsDelegate extends LocalizationsDelegate<RetroDesktopLocalizations> {
  const _WordsDelegate(this.words);
  final RetroDesktopLocalizations words;
  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<RetroDesktopLocalizations> load(Locale locale) =>
      SynchronousFuture(words);
  @override
  bool shouldReload(_WordsDelegate old) => words != old.words;
}

class _SharedWordsDelegate
    extends LocalizationsDelegate<RawWidgetsLocalizations> {
  const _SharedWordsDelegate(this.words);
  final RawWidgetsLocalizations words;
  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<RawWidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture(words);
  @override
  bool shouldReload(_SharedWordsDelegate old) => words != old.words;
}

class _Carried {
  _Carried(BuildContext context, BuildContext destination)
    : theme = RetroDesktopTheme.of(context)
          .copyWith(colors: RetroDesktopTheme.of(context).page),
      motion = RetroDesktopMotion.of(context),
      direction = Directionality.of(context),
      words = RetroDesktopLocalizations.of(context),
      shared = RawWidgetsLocalizations.of(context),
      locale = Localizations.maybeLocaleOf(context) ?? const Locale('en'),
      media = MediaQuery.of(context),
      scroll =
          identical(
            ScrollConfiguration.of(context),
            ScrollConfiguration.of(destination),
          )
          ? null
          : ScrollConfiguration.of(context),
      themes = InheritedTheme.capture(
        from: retroDesktopThemesFrom(context),
        to: destination,
      );
  final RetroDesktopThemeData theme;
  final RetroDesktopTimings motion;
  final TextDirection direction;
  final RetroDesktopLocalizations words;
  final RawWidgetsLocalizations shared;
  final Locale locale;
  final MediaQueryData media;
  // The page's own, where it has one; else the app's, whose bars take the colours of its theme.
  final ScrollBehavior? scroll;
  final CapturedThemes themes;

  Widget _scrolling(Widget child) => switch (scroll) {
    final own? => ScrollConfiguration(behavior: own, child: child),
    null => child,
  };

  Widget wrap(Widget child) => Builder(
    builder: (context) => MediaQuery(
      // Keep overlay geometry live while carrying local accessibility choices.
      data: MediaQuery.of(context).copyWith(
        textScaler: media.textScaler,
        disableAnimations: media.disableAnimations,
        accessibleNavigation: media.accessibleNavigation,
        boldText: media.boldText,
        highContrast: media.highContrast,
        invertColors: media.invertColors,
        alwaysUse24HourFormat: media.alwaysUse24HourFormat,
        onOffSwitchLabels: media.onOffSwitchLabels,
      ),
      child: themes.wrap(
        _scrolling(
          Directionality(
            textDirection: direction,
            child: RetroDesktopRouteDefaults(
              child: Builder(
                builder: (context) => Localizations.override(
                  context: context,
                  locale: locale,
                  delegates: [
                    _WordsDelegate(words),
                    _SharedWordsDelegate(shared),
                  ],
                  child: Directionality(textDirection: direction, child: child),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _EscapeLayer {
  _EscapeLayer(this.close, {this.active}) {
    if (_layers.isEmpty) FocusManager.instance.addEarlyKeyEventHandler(_key);
    _layers.add(this);
  }
  final VoidCallback close;
  final bool Function()? active;
  static final List<_EscapeLayer> _layers = [];
  static KeyEventResult _key(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    for (final layer in _layers.reversed.toList()) {
      if (layer.active?.call() ?? true) {
        layer.close();
        // Stop the enclosing route's DismissIntent from handling the same key.
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  void dispose() {
    _layers.remove(this);
    if (_layers.isEmpty) FocusManager.instance.removeEarlyKeyEventHandler(_key);
  }
}

mixin _EscapeCloses<T> on PopupRoute<T> {
  bool get escapeDismissible => barrierDismissible;
  late final _EscapeLayer _escape;
  @override
  void install() {
    super.install();
    _escape = _EscapeLayer(() {
      if (escapeDismissible) navigator?.maybePop();
    }, active: () => isCurrent);
  }

  @override
  void dispose() {
    _escape.dispose();
    super.dispose();
  }
}

// The look's menus and its bottom sheet: timed by the theme's raise and leave (zero, at once).
class _RaisedRoute<T> extends PopupRoute<T>
    with _EscapeCloses<T>, RetroDesktopModalRoute<T>, RawMenuRoute<T> {
  _RaisedRoute({
    required this.carried,
    required this.builder,
    required this.dismissible,
    required this.escapeDismissible,
    required this.label,
    this.sheet = false,
    this.modal = true,
  }) : super(
         requestFocus: true,
         traversalEdgeBehavior: TraversalEdgeBehavior.closedLoop,
       );
  final _Carried carried;
  final WidgetBuilder builder;
  final bool dismissible, sheet;

  /// Whether it makes the window below it inactive; a menu doesn't.
  final bool modal;
  @override
  bool get listsAsModal => modal;

  // Tab stays in a window; it leaves a menu.
  @override
  bool get tabCloses => !modal;
  @override
  final bool escapeDismissible;
  final String label;
  CurvedAnimation? _curve;
  @override
  void dispose() {
    _curve?.dispose();
    super.dispose();
  }

  @override
  bool get barrierDismissible => dismissible;
  @override
  String get barrierLabel => label;
  // Nothing behind a window is dimmed: no window of the period dimmed the
  // desktop. The window in front is the active one and blocks the rest.
  @override
  Color? get barrierColor => null;
  @override
  Duration get transitionDuration => carried.motion.raise;
  @override
  Duration get reverseTransitionDuration => carried.motion.leave;
  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => carried.wrap(
    FocusTraversalGroup(
      policy: RawReadingOrderTraversalPolicy(
        requestFocusCallback: FocusTraversalGroup.maybeOf(context)
            ?.requestFocusCallback,
      ),
      child: modal
          ? RawPageSemantics(child: Builder(builder: builder))
          : Builder(builder: builder),
    ),
  );
  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final eased = _curve ??= CurvedAnimation(
      parent: animation,
      curve: carried.motion.travelCurve,
      reverseCurve: carried.motion.leaveCurve,
    );
    return FadeTransition(
      opacity: eased,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0, sheet ? .15 : .02),
          end: Offset.zero,
        ).animate(eased),
        child: child,
      ),
    );
  }
}

// A dialog the look raises (showRetroDesktopDialog), on ui_core's RawModalDialogRoute: its focus taken and given back,
// Tab kept inside, a screen reader's dialog. It stands at once while the theme's raise is zero (the default and Reduce
// Motion), else fades and rises its 2 % on ui_core's spring within that time. Nothing behind it is dimmed; Escape
// closes it when [escapeDismissible] says so, apart from a press outside ([barrierDismissible]).
class _RaisedDialogRoute<T> extends RawModalDialogRoute<T>
    with
        _EscapeCloses<T>,
        RetroDesktopModalRoute<T>,
        RetroDesktopRouteStill<T> {
  _RaisedDialogRoute({
    required _Carried carried,
    required WidgetBuilder builder,
    required super.barrierDismissible,
    required this.escapeDismissible,
    required super.barrierLabel,
  }) : retroDesktopTime = carried.motion.raise,
       super(
         barrierColor: const Color(0x00000000),
         motion: RawMotion.spring(
           dampingRatio: 1,
           stiffness: retroDesktopRouteStiffness(carried.motion.raise),
         ),
         builder: (context, details) {
           final page = carried.wrap(
             FocusTraversalGroup(
               policy: RawReadingOrderTraversalPolicy(
                 requestFocusCallback: FocusTraversalGroup.maybeOf(context)
                     ?.requestFocusCallback,
               ),
               child: Builder(builder: builder),
             ),
           );
           if (carried.motion.raise == Duration.zero) return page;
           return FadeTransition(
             opacity: details.animation,
             child: SlideTransition(
               position: Tween<Offset>(
                 begin: const Offset(0, .02),
                 end: Offset.zero,
               ).animate(details.animation),
               child: page,
             ),
           );
         },
       );

  @override
  final Duration retroDesktopTime;

  @override
  final bool escapeDismissible;
}

// The look's bottom sheet on a phone (showRetroDesktopBottomSheet), on ui_core's RawBottomSheetRoute: it stands on the
// shell's strip and a page's foot, or on the keyboard, and a drag down closes it; its focus taken and given back, Tab
// kept inside. It stands at once while the theme's raise is zero (the default and Reduce Motion), else rises on
// ui_core's spring within that time. Nothing behind it is dimmed; Escape closes it when [escapeDismissible] says so,
// apart from a press outside ([barrierDismissible]). On a desk the sheet opens as a window ([_RaisedRoute]).
class _RaisedSheetRoute<T> extends RawBottomSheetRoute<T>
    with
        _EscapeCloses<T>,
        RetroDesktopModalRoute<T>,
        RetroDesktopRouteStill<T> {
  _RaisedSheetRoute({
    required _Carried carried,
    required WidgetBuilder builder,
    required super.barrierDismissible,
    required this.escapeDismissible,
    required super.barrierLabel,
  }) : retroDesktopTime = carried.motion.raise,
       super(
         // Over the navigation bar, as on every phone.
         coversNavigationBar: true,
         barrierColor: const Color(0x00000000),
         useSafeArea: true,
         motion: RawMotion.spring(
           dampingRatio: 1,
           stiffness: retroDesktopRouteStiffness(carried.motion.raise),
         ),
         builder: (context, details) => carried.wrap(
           FocusTraversalGroup(
             policy: RawReadingOrderTraversalPolicy(
               requestFocusCallback: FocusTraversalGroup.maybeOf(context)
                   ?.requestFocusCallback,
             ),
             child: Builder(builder: builder),
           ),
         ),
       );

  @override
  final Duration retroDesktopTime;

  @override
  final bool escapeDismissible;
}

// Whether [context] stands in a window the look raised on its own (a dialog, a bottom sheet), not one a page draws.
bool _inRaisedWindow(BuildContext context) => switch (ModalRoute.of(context)) {
  _RaisedRoute() || _RaisedDialogRoute() || _RaisedSheetRoute() => true,
  _ => false,
};

Future<T?> _show<T>(
  BuildContext context,
  WidgetBuilder builder, {
  bool root = true,
  bool dismissible = true,
  bool? escapeDismissible,
  bool sheet = false,
  bool modal = true,
  String? label,
}) async {
  final navigator = Navigator.of(context, rootNavigator: root);
  final focus = FocusManager.instance.primaryFocus;
  final carried = _Carried(context, navigator.context);
  final RetroDesktopModalRoute<T> route = modal && !sheet
      ? _RaisedDialogRoute<T>(
          carried: carried,
          builder: builder,
          barrierDismissible: dismissible,
          escapeDismissible: escapeDismissible ?? dismissible,
          barrierLabel: label ?? carried.shared.closeButtonLabel,
        )
      : sheet && !carried.theme.desk
      ? _RaisedSheetRoute<T>(
          carried: carried,
          builder: builder,
          barrierDismissible: dismissible,
          escapeDismissible: escapeDismissible ?? dismissible,
          barrierLabel: label ?? carried.shared.closeButtonLabel,
        )
      : _RaisedRoute<T>(
          carried: carried,
          builder: builder,
          dismissible: dismissible,
          escapeDismissible: escapeDismissible ?? dismissible,
          sheet: sheet,
          modal: modal,
          label: label ?? carried.shared.closeButtonLabel,
        );
  try {
    return await navigator.push<T>(route);
  } finally {
    // A menu an alert closed leaves the focus in the alert.
    if (!route.closedByModal &&
        focus?.context != null &&
        focus!.canRequestFocus) {
      focus.requestFocus();
    }
  }
}

class _RaisedSurface extends StatelessWidget {
  const _RaisedSurface({
    required this.child,
    required this.componentTheme,
    this.style,
    this.padding = const EdgeInsets.all(RetroDesktopSpacing.s16),
    this.scale = RetroDesktopSurfaceScale.surface,
    this.atFoot = false,
    this.open = false,
  });
  final Widget child;
  final RetroDesktopStyle componentTheme;
  final RetroDesktopStyle? style;
  final EdgeInsetsGeometry padding;
  final RetroDesktopSurfaceScale scale;

  /// Whether it is at the bottom of the screen, without rounded corners there.
  final bool atFoot;

  /// Runs off the screen's bottom: no edge is drawn along it.
  final bool open;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    return retroDesktopSurface(
      shadows: [
        BoxShadow(
          color: t.colors.shade.withValues(
            alpha: t.colors.brightness == Brightness.dark ? .95 : .8,
          ),
          offset: const Offset(2, 2),
        ),
      ],
      states: const {},
      component: componentTheme.over(
        RetroDesktopStyle(
          backgroundColor: WidgetStatePropertyAll(t.colors.platinum),
          shape: atFoot
              ? WidgetStatePropertyAll(
                  RetroDesktopShapes.topOnly(
                    t.shapes.large,
                    textDirection: Directionality.of(context),
                  ),
                )
              : null,
        ),
      ),
      style: style,
      padding: padding,
      scale: scale,
      openBottom: open,
      child: child,
    );
  }
}

// A window centred in its room, as Center stands it, but its top at least [least] down: below the menu bar. A window
// taller than what is left below it gets that much, and scrolls.
class _BelowBar extends SingleChildLayoutDelegate {
  const _BelowBar(this.least);
  final double least;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(
        maxWidth: constraints.maxWidth,
        maxHeight: math.max(0.0, constraints.maxHeight - least),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
    (size.width - childSize.width) / 2,
    math.max((size.height - childSize.height) / 2, least),
  );

  @override
  bool shouldRelayout(_BelowBar oldDelegate) => oldDelegate.least != least;
}

/// Opens a dialog and returns what it was closed with.
///
/// [barrierDismissible] is whether a press outside closes it. [escapeDismissible] is whether Escape does; null does the
/// same as for a press outside.
///
/// [closeLabel] is what a screen reader calls the place beside it, where a press closes it; null takes a text in the
/// app's language.
Future<T?> showRetroDesktopDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool? escapeDismissible,
  bool useRootNavigator = true,
  String? closeLabel,
}) => _show<T>(
  context,
  builder,
  root: useRootNavigator,
  dismissible: barrierDismissible,
  escapeDismissible: escapeDismissible,
  label: closeLabel,
);

/// The button that deletes something and is shown apart from the others, or null.
int? _apartAction(List<Widget> actions) {
  int? found;
  for (final (i, action) in actions.indexed) {
    final destroys = switch (action) {
      RetroDesktopDialogAction(
        :final isDestructiveAction,
        :final isDefaultAction,
      ) ||
      RetroDesktopButton(
        :final isDestructiveAction,
        :final isDefaultAction,
      ) => isDestructiveAction && !isDefaultAction,
      _ => false,
    };
    if (!destroys) continue;
    if (found != null) return null;
    found = i;
  }
  return actions.length > 1 ? found : null;
}

/// A dialog with a title, a text and buttons. Open it with [showRetroDesktopDialog].
///
/// ```dart
/// RetroDesktopDialog(title: Text('Save changes?'), message: Text('Your document has changed.'), actions: [RetroDesktopDialogAction(Text('Save'), value: true, isDefaultAction: true)])
/// ```
class RetroDesktopDialog extends StatelessWidget {
  /// A dialog called [title].
  const RetroDesktopDialog({
    super.key,
    required this.title,
    this.message,
    this.content = const [],
    this.actions = const [],
    this.tone,
    this.constraints = const BoxConstraints(maxWidth: 520),
    this.style,
  });

  /// The title.
  final Widget title;

  /// The text below the title.
  final Widget? message;

  /// Its least and greatest size; it is at most 520 wide unless you set it.
  final BoxConstraints constraints;

  /// Which icon it has: information, a warning or an error. Null for none, such as for a form.
  final RetroDesktopTone? tone;

  /// What is below the text, such as fields.
  final List<Widget> content;

  /// The buttons, the main one last. Where they don't fit beside each other, they are below each other with the main
  /// one at the top.
  ///
  /// A button that deletes something and isn't the main one is at the other side.
  final List<Widget> actions;

  /// {@macro retro_desktop.style}
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    // Where the window's room starts down the screen (its route stands on the whole screen): it stands centred in that
    // room, but never over the menu bar (at twice the text size on a phone, a tall alert cut the bar's last row).
    // Only a window raised on its own (showRetroDesktopDialog): one written into a page stands where the page puts it.
    final raised = _inRaisedWindow(context);
    final top =
        MediaQuery.paddingOf(context).top +
        MediaQuery.viewInsetsOf(context).top +
        RetroDesktopSpacing.s20;
    return SafeArea(
      child: Padding(
        padding:
            MediaQuery.viewInsetsOf(context) +
            const EdgeInsets.all(RetroDesktopSpacing.s20),
        child: ValueListenableBuilder<double>(
          valueListenable: retroDesktopBarFoot,
          // One kind of parent for the window's life, so a bar that moves keeps its focus and scroll.
          builder: (context, foot, window) => raised
              ? CustomSingleChildLayout(
                  delegate: _BelowBar(
                    foot > 0
                        ? math.max(0.0, foot + RetroDesktopSpacing.s8 - top)
                        : 0.0,
                  ),
                  child: window,
                )
              : Center(child: window),
          child: ConstrainedBox(
            constraints: constraints,
            // A window taller than the screen (twice the text size on a phone) scrolls whole, its frame with it, as a
            // page does: scrolled inside its frame, its buttons' row stood off its own line in a short window.
            child: SingleChildScrollView(
              child: RawPageSemantics(
                child: _RaisedSurface(
                  componentTheme: t.dialogTheme,
                  scale: RetroDesktopSurfaceScale.window,
                  style: style,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // The alert picture stands beside the words, as the
                          // period's alert boxes had it; in a window too narrow
                          // for both side by side it stands above them.
                          LayoutBuilder(
                            builder: (context, box) {
                              final words = Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Semantics(
                                    // Its own node: never merged with a
                                    // neighbour's label.
                                    container: true,
                                    header: true,
                                    namesRoute: true,
                                    child: retroDesktopWholeWords(
                                      (retroDesktopPlainText(title) ?? ''),
                                      t.textTheme.head,
                                      RetroDesktopSlotText(
                                        title,
                                        style: t.textTheme.head,
                                      ),
                                    ),
                                  ),
                                  if (message != null)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        top: RetroDesktopSpacing.s12,
                                      ),
                                      child: RetroDesktopSlotText(message!),
                                    ),
                                ],
                              );
                              if (tone == null) return words;
                              final art = retroDesktopAlertArt(t, tone!);
                              if (box.maxWidth < 200) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    art,
                                    const SizedBox(
                                      height: RetroDesktopSpacing.s12,
                                    ),
                                    words,
                                  ],
                                );
                              }
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  art,
                                  const SizedBox(
                                    width: RetroDesktopSpacing.s16,
                                  ),
                                  Expanded(child: words),
                                ],
                              );
                            },
                          ),
                          for (final item in content)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: RetroDesktopSpacing.s12,
                              ),
                              child: item,
                            ),
                        ],
                      ),
                      if (actions.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(
                            top: RetroDesktopSpacing.s16,
                          ),
                          child: RetroDesktopActionBar(
                            spacing: RetroDesktopSpacing.s8,
                            apart: _apartAction(actions),
                            children: actions,
                          ),
                        ),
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
      ..add(StringProperty('title', retroDesktopPlainText(title)))
      ..add(
        StringProperty(
          'message',
          retroDesktopPlainText(message),
          defaultValue: null,
        ),
      )
      ..add(EnumProperty<RetroDesktopTone>('tone', tone, defaultValue: null))
      ..add(
        DiagnosticsProperty<BoxConstraints>(
          'constraints',
          constraints,
          defaultValue: const BoxConstraints(maxWidth: 520),
        ),
      )
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// Opens a sheet at the bottom of a phone, or a window from 1024 wide, and returns what it was closed with.
///
/// [barrierDismissible] is whether a press outside closes it. [escapeDismissible] is whether Escape does; null does the
/// same as for a press outside.
///
/// [closeLabel] is what a screen reader calls the place beside it, where a press closes it; null takes a text in the
/// app's language.
Future<T?> showRetroDesktopBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool? escapeDismissible,
  bool useRootNavigator = true,
  String? closeLabel,
}) => _show<T>(
  context,
  builder,
  root: useRootNavigator,
  dismissible: barrierDismissible,
  escapeDismissible: escapeDismissible,
  sheet: true,
  label: closeLabel,
);

/// A sheet at the bottom of the screen, whose content scrolls. Open it with [showRetroDesktopBottomSheet].
///
/// With a [title] it has a close button. Without one, what is in it must close it.
///
/// ```dart
/// RetroDesktopBottomSheet(title: Text('Details'), child: const Text('Document details'))
/// ```
class RetroDesktopBottomSheet extends StatelessWidget {
  /// A sheet with [child] or [slivers].
  const RetroDesktopBottomSheet({
    super.key,
    this.title,
    this.child,
    this.slivers,
    this.controller,
    this.actions = const [],
    this.onClose,
    this.closeLabel,
    this.inPlace = false,
    this.style,
  }) : assert(
         (child == null) != (slivers == null),
         'Provide child or slivers.',
       );

  /// The title.
  final Widget? title;

  /// The name of the close button for a screen reader; null takes one in the app's language.
  final String? closeLabel;

  /// What is in it.
  final Widget? child;

  /// What is in it as slivers, such as for a long list, in place of [child].
  final List<Widget>? slivers;

  /// {@macro retro_desktop.controller}
  final ScrollController? controller;

  /// The buttons at the bottom.
  final List<Widget> actions;

  /// Called when the close button is pressed; null closes the sheet, if it has a [title].
  final VoidCallback? onClose;

  /// Whether what it is in already sets its height and keeps it clear of the keyboard.
  final bool inPlace;

  /// {@macro retro_desktop.style}
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final media = MediaQuery.of(context);
    // Raised, a sheet with a title always has a way to close it that shows: given no onClose, its close box closes
    // its route. Built anywhere else (a page that draws it), it has no route of its own to close; untitled (an action
    // sheet), it is a panel whose own choices, Cancel among them, are its way out.
    final close =
        onClose ??
        (title != null && !inPlace && _inRaisedWindow(context)
            ? () => Navigator.maybePop(context)
            : null);
    // A sheet with a title or a close is a window, as the side sheet is, at every width: its title bar carries both,
    // the close box at its start and the stripes while it is the front window. One with neither (an action sheet
    // shown in place) is a raised panel, its own choices its way out.
    final framed = title != null || close != null;

    // A sheet's actions stand as a dialog's do: at the trailing end, in
    // reading order, the confirming one last; stacked when they don't fit.
    final footer = Padding(
      padding: const EdgeInsets.only(top: RetroDesktopSpacing.s16),
      child: RetroDesktopActionBar(
        spacing: RetroDesktopSpacing.s8,
        apart: _apartAction(actions),
        children: actions,
      ),
    );
    final bodySlivers = slivers ?? [SliverToBoxAdapter(child: child)];
    // On a desk a sheet opens as a window in the alert's place, a third of the
    // way down the display, framed all round: docked to the display's foot it
    // stood over its own button with its shadow off screen.
    final floating = !inPlace && t.desk;
    // Raised on a phone, ui_core's sheet stands it on the screen's bottom, over the strip, or on the keyboard; its title
    // still names the route, as a dialog's does.
    final onSheet = !inPlace && ModalRoute.of(context) is _RaisedSheetRoute;
    final inner = LayoutBuilder(
      builder: (context, room) {
        // Placed in a scrolling page (a kit screen's body), the sheet has
        // no height to fill: it takes its content's, and the page scrolls.
        final bounded = room.hasBoundedHeight;
        // A narrow action can be taller than the sheet itself.
        // Keep every part reachable in one scroll view in that case.
        if (room.maxWidth < 240) {
          return CustomScrollView(
            controller: controller,
            shrinkWrap: !inPlace || !bounded,
            slivers: [
              ...bodySlivers,
              if (actions.isNotEmpty) SliverToBoxAdapter(child: footer),
            ],
          );
        }
        return _SheetLayout(
          room: room,
          inPlace: inPlace,
          controller: controller,
          heading: null,
          flowHeading: null,
          bodySlivers: bodySlivers,
          // A list's footer (a composer) stays where the hand is; only a
          // single body, a form or a page, may scroll with its ends.
          mayFlow: slivers == null,
          footer: actions.isNotEmpty ? footer : null,
        );
      },
    );
    Widget scope(Widget sheet) => inPlace
        ? sheet
        : RawPageSemantics(label: retroDesktopPlainText(title), child: sheet);
    final panel = scope(
      _RaisedSurface(
        componentTheme: t.sheetTheme,
        scale: RetroDesktopSurfaceScale.window,
        // A sheet at the foot stands on the foot: on a phone across it, from
        // 600 up a column of at most 560 in its middle.
        atFoot: !floating,
        open: onSheet,
        style: style,
        // On the screen's bottom it runs down under the home bar, what it holds clear of it.
        padding:
            (framed
                ? retroDesktopWindowFrame(t)
                : const EdgeInsets.all(RetroDesktopSpacing.s16)) +
            EdgeInsets.only(bottom: onSheet ? media.padding.bottom : 0),
        child: !framed
            ? inner
            : LayoutBuilder(
                builder: (context, room) {
                  final bar = retroDesktopTitleBar(
                    title: title ?? const Text(''),
                    onClose: close,
                    closeLabel: closeLabel,
                  );
                  // Where the body is narrow, the title wraps tall beside the boxes: the bar scrolls with the body
                  // and the actions, as one, so it never pushes them out of reach.
                  if (room.maxWidth - 2 * RetroDesktopSpacing.s12 < 240) {
                    return CustomScrollView(
                      controller: controller,
                      shrinkWrap: !inPlace || !room.hasBoundedHeight,
                      slivers: [
                        SliverToBoxAdapter(child: bar),
                        SliverPadding(
                          padding: const EdgeInsets.all(
                            RetroDesktopSpacing.s12,
                          ),
                          sliver: SliverMainAxisGroup(
                            slivers: [
                              ...bodySlivers,
                              if (actions.isNotEmpty)
                                SliverToBoxAdapter(child: footer),
                            ],
                          ),
                        ),
                      ],
                    );
                  }
                  // The title bar at its own height; the body, 12 in as a window's, takes what is left.
                  final body = Padding(
                    padding: const EdgeInsets.all(RetroDesktopSpacing.s12),
                    child: inner,
                  );
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      bar,
                      if (room.hasBoundedHeight)
                        Flexible(child: body)
                      else
                        body,
                    ],
                  );
                },
              ),
      ),
    );
    if (inPlace) return panel;
    if (onSheet) {
      return SafeArea(
        top: false,
        bottom: false,
        child: Align(
          alignment: Alignment.bottomCenter,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 560,
              maxHeight: media.size.height * .9,
            ),
            child: panel,
          ),
        ),
      );
    }
    return SafeArea(
      child: Padding(
        padding: floating
            ? EdgeInsets.fromLTRB(
                RetroDesktopSpacing.s16,
                RetroDesktopSpacing.s16,
                RetroDesktopSpacing.s16,
                16 + media.viewInsets.bottom,
              )
            : EdgeInsets.only(bottom: media.viewInsets.bottom),
        // On whole pixels: a third of the way down fell between two, and the sheet's hard shadow drew a half-toned
        // row at its foot.
        // (In an unbounded column, such as a page that shows it in place, it sits as an Align would.)
        child: _WholeAligned(
          floating ? const Alignment(0, -1 / 3) : Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 560,
              maxHeight: math.max(
                0,
                media.size.height * .9 - media.viewInsets.bottom,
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
      ..add(
        StringProperty(
          'title',
          retroDesktopPlainText(title),
          defaultValue: null,
        ),
      )
      ..add(StringProperty('closeLabel', closeLabel, defaultValue: null))
      ..add(IterableProperty<Widget>('slivers', slivers, defaultValue: null))
      ..add(
        DiagnosticsProperty<ScrollController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onClose', onClose))
      ..add(FlagProperty('inPlace', value: inPlace, ifTrue: 'inPlace'))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// Aligns its child as an Align does, on whole logical pixels where its room is bounded.
class _WholeAligned extends StatelessWidget {
  const _WholeAligned(this.alignment, {required this.child});
  final Alignment alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => box.hasBoundedWidth && box.hasBoundedHeight
        ? CustomSingleChildLayout(
            delegate: _WholeAlign(alignment),
            child: child,
          )
        : Align(alignment: alignment, child: child),
  );
}

class _WholeAlign extends SingleChildLayoutDelegate {
  const _WholeAlign(this.alignment);
  final Alignment alignment;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final at = alignment.alongOffset(
      Offset(size.width - childSize.width, size.height - childSize.height),
    );
    return Offset(at.dx.roundToDouble(), at.dy.roundToDouble());
  }

  @override
  bool shouldRelayout(_WholeAlign oldDelegate) =>
      oldDelegate.alignment != alignment;
}

/// Lays out a sheet: the title and the buttons stay, and the content scrolls between them.
class _SheetLayout extends StatefulWidget {
  const _SheetLayout({
    required this.room,
    required this.inPlace,
    required this.controller,
    required this.heading,
    required this.flowHeading,
    required this.bodySlivers,
    required this.footer,
    required this.mayFlow,
  });

  final BoxConstraints room;
  final bool inPlace, mayFlow;
  final ScrollController? controller;
  final Widget? heading, flowHeading, footer;
  final List<Widget> bodySlivers;

  @override
  State<_SheetLayout> createState() => _SheetLayoutState();
}

class _SheetLayoutState extends State<_SheetLayout> {
  bool _flow = false;
  double _pinned = 0;
  bool _checking = false;

  // A body that may flow goes from one layout to the other with its state: a field in it keeps the focus and its text.
  final _body = GlobalKey();
  List<Widget> get _bodySlivers => widget.mayFlow
      ? [KeyedSubtree(key: _body, child: widget.bodySlivers.single)]
      : widget.bodySlivers;

  @override
  void didUpdateWidget(_SheetLayout old) {
    super.didUpdateWidget(old);
    // A new room (a turned screen, the keyboard) measures afresh, pinned.
    if (old.room != widget.room) _flow = false;
  }

  void _measured(double pinned) {
    _pinned = pinned;
    if (_flow || _checking || !widget.mayFlow) return;
    _checking = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checking = false;
      if (!mounted || _flow) return;
      final height = widget.room.maxHeight;
      if (height - _pinned >= height / 3) return;
      setState(() => _flow = true);
      WidgetsBinding.instance.addPostFrameCallback((_) => _showTyped());
    });
  }

  // The line being typed in comes back into view in the other layout.
  void _showTyped() {
    final typed = FocusManager.instance.primaryFocus?.context;
    if (!mounted || typed == null || !typed.mounted) return;
    if (typed.findAncestorStateOfType<_SheetLayoutState>() != this) return;
    final editor = typed.findAncestorStateOfType<EditableTextState>();
    final selection = editor?.textEditingValue.selection;
    if (editor == null || selection == null) return;
    editor.bringIntoView(
      selection.isValid ? selection.extent : const TextPosition(offset: 0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bounded = widget.room.hasBoundedHeight;
    final heading = widget.heading == null
        ? null
        : Padding(
            padding: const EdgeInsets.only(bottom: RetroDesktopSpacing.s12),
            child: widget.heading,
          );
    final footer = widget.footer;
    if (_flow) {
      return CustomScrollView(
        controller: widget.controller,
        shrinkWrap: !widget.inPlace,
        slivers: [
          if (widget.flowHeading case final flowHeading?)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: RetroDesktopSpacing.s12),
                child: flowHeading,
              ),
            ),
          ..._bodySlivers,
          if (footer != null) SliverToBoxAdapter(child: footer),
        ],
      );
    }
    final body = CustomScrollView(
      controller: widget.controller,
      shrinkWrap: !widget.inPlace || !bounded,
      slivers: _bodySlivers,
    );
    if (!bounded) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [?heading, body, ?footer],
      );
    }
    return _Pinned(
      fill: widget.inPlace,
      onPinned: _measured,
      children: [
        heading ?? const SizedBox.shrink(),
        body,
        footer ?? const SizedBox.shrink(),
      ],
    );
  }
}

/// Lays out a title, a content and buttons, and tells [onPinned] the height of the first and the last.
class _Pinned extends MultiChildRenderObjectWidget {
  const _Pinned({
    required this.fill,
    required this.onPinned,
    required super.children,
  });

  final bool fill;
  final ValueChanged<double> onPinned;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPinned(fill, onPinned: onPinned);

  @override
  void updateRenderObject(BuildContext context, _RenderPinned renderObject) {
    renderObject
      ..fill = fill
      ..onPinned = onPinned;
  }
}

class _PinnedParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderPinned extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _PinnedParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _PinnedParentData> {
  _RenderPinned(this._fill, {required this.onPinned});

  bool _fill;
  set fill(bool value) {
    if (_fill == value) return;
    _fill = value;
    markNeedsLayout();
  }

  ValueChanged<double> onPinned;
  bool _clipped = false;

  // The least of its body a short sheet shows: a finger's line.
  static const double _bodyLine = 48;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _PinnedParentData) {
      child.parentData = _PinnedParentData();
    }
  }

  @override
  void performLayout() {
    final heading = firstChild!;
    final body = childAfter(heading)!;
    final footer = childAfter(body)!;
    final width = constraints.maxWidth;
    final across = BoxConstraints(minWidth: width, maxWidth: width);
    heading.layout(across, parentUsesSize: true);
    footer.layout(across, parentUsesSize: true);
    final pinned = heading.size.height + footer.size.height;
    final room = constraints.maxHeight;
    // A sheet shorter than its ends and a line (opening, or a short screen with the keyboard up) keeps a finger's line
    // of its body: the heading gives way at the top, and the footer stays where the hand is.
    final rest = room.isFinite ? math.max(_bodyLine, room - pinned) : room;
    body.layout(
      _fill
          ? BoxConstraints.tightFor(width: width, height: rest)
          : across.copyWith(maxHeight: rest),
      parentUsesSize: true,
    );
    final whole = pinned + body.size.height;
    final gives = room.isFinite && whole > room
        ? math.min(whole - room, heading.size.height)
        : 0.0;
    (heading.parentData! as _PinnedParentData).offset = Offset(0, -gives);
    (body.parentData! as _PinnedParentData).offset = Offset(
      0,
      heading.size.height - gives,
    );
    (footer.parentData! as _PinnedParentData).offset = Offset(
      0,
      heading.size.height - gives + body.size.height,
    );
    size = constraints.constrain(Size(width, _fill ? room : whole - gives));
    _clipped = gives > 0 || whole - gives > size.height;
    onPinned(pinned);
  }

  final _clip = LayerHandle<ClipRectLayer>();

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_clipped) {
      _clip.layer = null;
      defaultPaint(context, offset);
      return;
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      defaultPaint,
      oldLayer: _clip.layer,
    );
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// An item of a [RetroDesktopMenu].
@immutable
class RetroDesktopMenuItem<T> {
  /// An item called [label] for [value].
  const RetroDesktopMenuItem(
    this.value,
    this.label, {
    this.icon,
    this.enabled = true,
    this.selected = false,
  });

  /// What the menu returns for it.
  final T value;

  /// Its label.
  final String label;

  /// The icon before its label.
  final Widget? icon;

  /// Whether it can be chosen.
  final bool enabled;

  /// Whether it is marked as the chosen one.
  final bool selected;
}

/// A list of actions to choose one from.
///
/// It is only the panel: a [RetroDesktopMenuAnchor] or [showRetroDesktopMenu] opens one.
///
/// ```dart
/// RetroDesktopMenu(semanticLabel: 'Document actions', items: const [RetroDesktopMenuItem('open', 'Open'), RetroDesktopMenuItem('rename', 'Rename')], onSelected: (_) {})
/// ```
class RetroDesktopMenu<T> extends StatefulWidget {
  /// A menu of [items].
  const RetroDesktopMenu({
    super.key,
    required this.items,
    this.onSelected,
    this.semanticLabel,
    this.style,
  });

  /// The items.
  final List<RetroDesktopMenuItem<T>> items;

  /// Called with the value of the item that is chosen.
  final ValueChanged<T>? onSelected;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// {@macro retro_desktop.style}
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;
  @override
  State<RetroDesktopMenu<T>> createState() => _MenuState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RetroDesktopMenuItem<T>>('items', items))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onSelected', onSelected))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _MenuState<T> extends State<RetroDesktopMenu<T>> {
  final List<FocusNode> _nodes = [];

  // Whether the keyboard is on one of the rows: then its row is the lit one.
  bool _focusInside = false;

  // Whether the keyboard drives the menu: opened from it, or a key has moved
  // in it since. Otherwise the focused first row stays unlit (lit read as
  // chosen), and the row under the pointer is lit, or the chosen one.
  bool _keyed = false;

  // Whether the pointer is over the rows.
  bool _pointerInside = false;

  // The row the pointer last lit, if it has lit one since the menu opened.
  int? _pointed;

  // The pointer moved over row [i]: it takes the lit row from the keys, and the keys' place, so they go on from it.
  // One current row, as the period's menus had: the pointer resting on one row while the keys lit another lit both.
  void _point(int i) {
    if (!widget.items[i].enabled) return;
    if (_keyed || _pointed != i || !_pointerInside) {
      setState(() {
        _keyed = false;
        _pointed = i;
        _pointerInside = true;
      });
    }
    if (!_nodes[i].hasFocus) _nodes[i].requestFocus();
  }

  void _sync() {
    while (_nodes.length < widget.items.length) {
      _nodes.add(FocusNode());
    }
  }

  @override
  void initState() {
    super.initState();
    // Opened from the keyboard, it lights its focused row; by a click, the row under the pointer.
    _keyed = RetroDesktopLastInput.byKey;
    _sync();
  }

  @override
  void didUpdateWidget(covariant RetroDesktopMenu<T> old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final enabled = [
      for (var i = 0; i < widget.items.length; i++)
        if (widget.items[i].enabled) i,
    ];
    if (enabled.isEmpty) return KeyEventResult.ignored;
    final current = enabled.indexWhere((i) => _nodes[i].hasFocus);
    final key = event.logicalKey;
    int? next;
    if (key == LogicalKeyboardKey.arrowDown) {
      next = (current + 1) % enabled.length;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      next = (current - 1 + enabled.length) % enabled.length;
    }
    if (key == LogicalKeyboardKey.home) next = 0;
    if (key == LogicalKeyboardKey.end) next = enabled.length - 1;
    if (next == null) {
      // A typed letter goes to a row (RawTypeToFind), which is lit then.
      if (!_keyed && (event.character?.trim().isNotEmpty ?? false)) {
        setState(() => _keyed = true);
      }
      return KeyEventResult.ignored;
    }
    if (!_keyed) {
      // With no row lit yet, the first key lights the first row (or the last,
      // going up) rather than stepping past the unlit focused one; after the
      // pointer lit one, the keys go on from it.
      final lit =
          _pointed != null ||
          widget.items.any((item) => item.enabled && item.selected);
      if (!lit) {
        next =
            key == LogicalKeyboardKey.arrowUp || key == LogicalKeyboardKey.end
            ? enabled.length - 1
            : 0;
      }
      setState(() => _keyed = true);
    }
    final target = _nodes[enabled[next]];
    target.requestFocus();
    final targetContext = target.context;
    if (targetContext != null) {
      unawaited(
        Scrollable.ensureVisible(
          targetContext,
          duration: RetroDesktopMotion.of(context).move,
          curve: RetroDesktopMotion.of(context).moveCurve,
        ),
      );
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final chosen = widget.items.indexWhere(
      (item) => item.enabled && item.selected,
    );
    // The menu opens on the chosen row, or on the first it can act on.
    final first = chosen >= 0
        ? chosen
        : widget.items.indexWhere((item) => item.enabled);
    // A field's list: its rows run from rim to rim, the classic list's bar,
    // and their words start where the field's do (the field's 8 px in).
    final field = _FieldList.of(context);
    // The lit row is the period's bar from rim to rim, square, in a menu as in
    // a field's list (inset 4 with rounded ends, it was a modern chip).
    const OutlinedBorder itemShape = RoundedRectangleBorder();
    // Rows without a glyph keep their words in line with those that have one.
    final glyphs = widget.items.any((item) => item.icon != null);
    // A list with a choice keeps a column at the rows' end for the chosen one's tick.
    final marks = widget.items.any((item) => item.selected);
    return RawMenuSemantics(
      semanticLabel: widget.semanticLabel,
      child: _RaisedSurface(
        componentTheme: t.menuTheme,
        style: widget.style,
        padding: const EdgeInsets.symmetric(vertical: RetroDesktopSpacing.s4),
        child: RawTypeToFind(
          inMenu: true,
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            includeSemantics: false,
            onKeyEvent: _key,
            onFocusChange: (inside) => setState(() => _focusInside = inside),
            child: MouseRegion(
              opaque: false,
              // Only the pointer's move takes the lit row from the keys (_point): a menu opened from the keys under a
              // resting pointer keeps its keys' row.
              onEnter: (_) => setState(() => _pointerInside = true),
              onExit: (_) => setState(() => _pointerInside = false),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < widget.items.length; i++)
                      MouseRegion(
                        opaque: false,
                        // Not a finger's hover: the web sends one as a finger lifts, and no
                        // exit follows it.
                        onHover: (e) {
                          if (e.kind != PointerDeviceKind.touch) _point(i);
                        },
                        child: RetroDesktopPressable(
                          focusShape: itemShape,
                          ringInside: true,
                          focusNode: _nodes[i],
                          autofocus: i == first,
                          label: widget.items[i].label,
                          // Only a menu with a choice says which it is.
                          selected: marks ? widget.items[i].selected : null,
                          onPressed:
                              widget.items[i].enabled &&
                                  widget.onSelected != null
                              ? () => widget.onSelected!(widget.items[i].value)
                              : null,
                          // The keyboard's row is lit, as the period's menus lit it, and the lit row is the focus
                          // feedback: no ring round it. Driven by the pointer, the row under it is lit, or with
                          // the pointer off the rows the chosen one.
                          // Claimed from inside the press (a Builder's context, as
                          // the slider's thumb claims): from the builder's own
                          // context the claim missed, and the press drew its ring
                          // round the row too, hidden in the lit fill until a row
                          // stood focused and unlit.
                          builder: (context, states) => Builder(
                            builder: (context) {
                              RetroDesktopHighlightClaim.maybeOf(context)
                                  ?.claim(context, states);
                              final chosen = widget.items[i].selected;
                              final lit = _keyed
                                  ? states.contains(WidgetState.focused) ||
                                        (chosen && !_focusInside)
                                  : _pointerInside
                                  ? states.contains(WidgetState.hovered) &&
                                        widget.items[i].enabled
                                  : chosen;
                              final ink = lit
                                  ? t.colors.onHighlight
                                  : t.colors.text;
                              // The chosen row, unlit, stands in the look's held well, as a chosen toggle does, its
                              // words on the list's line and its tick at the end: seen at a glance while the pointer
                              // or the keyboard lights another row in the highlight's bar, which no well resembles.
                              return retroDesktopHeldWell(
                                t,
                                held: chosen && !lit,
                                sink: false,
                                child: DecoratedBox(
                                  decoration: ShapeDecoration(
                                    shape: itemShape,
                                    color: lit ? t.colors.highlight : null,
                                  ),
                                  // A menu's rows in the chrome's face, as its bar's
                                  // titles and its button's words are; a field's list
                                  // in the field's.
                                  child: DefaultTextStyle.merge(
                                    style:
                                        (field
                                                ? const TextStyle()
                                                : t.textTheme.chrome)
                                            .copyWith(
                                              color: lit
                                                  ? t.colors.onHighlight
                                                  : t.colors.text,
                                            ),
                                    child: Padding(
                                      padding: field
                                          ? retroDesktopOptionPadding(t)
                                          : EdgeInsets.symmetric(
                                              horizontal: 16,
                                              vertical:
                                                  t.device ==
                                                      RetroDesktopDevice.desktop
                                                  ? 6
                                                  : 10,
                                            ),
                                      child: Row(
                                        children: [
                                          if (widget.items[i].icon != null) ...[
                                            retroDesktopGlyph(
                                              widget.items[i].icon,
                                              size: 18,
                                              color: lit
                                                  ? t.colors.onHighlight
                                                  : t.colors.text,
                                            ),
                                            const SizedBox(
                                              width: RetroDesktopSpacing.s8,
                                            ),
                                          ] else if (glyphs)
                                            // The glyph column's room: a glyph (18) and its gap.
                                            const SizedBox(
                                              width:
                                                  18 + RetroDesktopSpacing.s8,
                                            ),
                                          Expanded(
                                            child: RetroDesktopCaps(
                                              Text(widget.items[i].label),
                                            ),
                                          ),
                                          if (marks)
                                            SizedBox(
                                              width: 20,
                                              child: chosen
                                                  ? Align(
                                                      alignment:
                                                          AlignmentDirectional
                                                              .centerEnd,
                                                      child: RetroDesktopGlyph(
                                                        RawGlyph.check,
                                                        size: 14,
                                                        color: ink,
                                                      ),
                                                    )
                                                  : null,
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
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
      ),
    );
  }
}

// Marks a menu as a field's list (a select's), opened by showRetroDesktopMenu
// with matchWidth.
class _FieldList extends InheritedWidget {
  const _FieldList({required this.on, required super.child});
  final bool on;
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_FieldList>()?.on ?? false;
  @override
  bool updateShouldNotify(_FieldList old) => on != old.on;
}

class _AnchorLayout extends SingleChildLayoutDelegate {
  const _AnchorLayout(
    this.anchor,
    this.direction, {
    this.width,
    this.least,
    this.tooltip = false,
    this.align = RawPopoverAlign.start,
  });
  final Rect anchor;
  final TextDirection direction;
  final RawPopoverAlign align;
  final double? width;
  // The least width, when the menu may grow past it to [width].
  final double? least;
  final bool tooltip;

  // A menu is never taller than this: a long list scrolls inside it, beside
  // its anchor, rather than running the screen's height.
  static const double tallest = 400;

  // The room beside the anchor, below it and above it, inside the screen's
  // 8 px margin and the 4 px gap.
  double _below(double height) => height - 8 - (anchor.bottom + 4);
  double _above() => anchor.top - 4 - 8;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final room = math.max(0.0, constraints.maxWidth - 16);
    final w = math.min(width ?? (tooltip ? 320 : 280), room);
    final screen = math.max(0.0, constraints.maxHeight - 16);
    // A menu fits the larger side of its anchor, so it opens beside it.
    final side = math.max(_below(constraints.maxHeight), _above());
    return BoxConstraints(
      minWidth: tooltip ? 0 : math.min(least ?? w, w),
      maxWidth: w,
      maxHeight: tooltip
          ? screen
          : math.max(0, math.min(tallest, math.min(screen, side))),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final left = tooltip || align == RawPopoverAlign.center
        ? anchor.center.dx - childSize.width / 2
        : (direction == TextDirection.rtl) == (align == RawPopoverAlign.start)
        ? anchor.right - childSize.width
        : anchor.left;
    // A menu hangs from its button, touching it; a tooltip stands 4 off what it names. (The menu stood 4 below the
    // button's target, 7 below its face, detached from it.)
    final gap = tooltip ? 4.0 : 0.0;
    var top = anchor.bottom + gap;
    if (tooltip
        ? anchor.top >= childSize.height + 12 ||
              top + childSize.height > size.height - 8
        // Below while it fits, else on the side with more room.
        : childSize.height > _below(size.height) &&
              _above() > _below(size.height)) {
      top = anchor.top - childSize.height - gap;
    }
    return Offset(
      left.clamp(8, math.max(8, size.width - childSize.width - 8)),
      top.clamp(8, math.max(8, size.height - childSize.height - 8)),
    );
  }

  @override
  bool shouldRelayout(_AnchorLayout old) =>
      anchor != old.anchor ||
      direction != old.direction ||
      width != old.width ||
      least != old.least ||
      align != old.align ||
      tooltip != old.tooltip;
}

Widget _hugIf(bool hug, Widget child) =>
    hug ? IntrinsicWidth(child: child) : child;

/// Opens a menu beside [anchor], a rectangle on the screen, and returns the value of the chosen item, or null.
///
/// [matchWidth] makes it at least as wide as [anchor], as the list of a field is. [align] is the side of [anchor] it
/// keeps to. [style] doesn't use `tapTargetSize`.
Future<T?> showRetroDesktopMenu<T>(
  BuildContext context, {
  required Rect anchor,
  required List<RetroDesktopMenuItem<T>> items,
  double? width,
  bool matchWidth = false,
  RawPopoverAlign align = RawPopoverAlign.start,
  bool useRootNavigator = true,
  String? label,
  String? closeLabel,
  RetroDesktopStyle? style,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final origin = navigator.context.findRenderObject() as RenderBox?;
  var local = origin == null
      ? anchor
      : anchor.shift(-origin.localToGlobal(Offset.zero));
  final direction = Directionality.of(context);
  // A field's list hangs from the field, touching it; while the field holds the focus, it hangs past the field's
  // focus ring instead, so the ring closes round the field (a list on the ring's foot left it a three-sided bracket).
  final ring = RetroDesktopTheme.of(context).focus;
  if (matchWidth && !ring.inside && _holdsFocus(context)) {
    final clear = ring.gap + ring.width;
    local = Rect.fromLTRB(
      local.left,
      local.top - clear,
      local.right,
      local.bottom + clear,
    );
  }
  // From a control in a popover (a select in a filter popover), the popover
  // stays open under it.
  return RawPopover.stayOpenWhile(
    context,
    _show<T>(
      context,
      (context) {
        final media = MediaQuery.of(context);
        final inset =
            media.padding + EdgeInsets.only(bottom: media.viewInsets.bottom);
        return Padding(
          padding: inset,
          child: CustomSingleChildLayout(
            // A field's list: at least as wide as the field, on its leading
            // edge, as wide as its longest item up to 320.
            delegate: _AnchorLayout(
              local.shift(-Offset(inset.left, inset.top)),
              direction,
              width: matchWidth ? math.max(anchor.width, 320) : width,
              least: matchWidth ? anchor.width : null,
              align: align,
            ),
            child: _hugIf(
              matchWidth,
              _FieldList(
                on: matchWidth,
                child: RetroDesktopMenu<T>(
                  items: items,
                  semanticLabel: label,
                  style: style,
                  onSelected: (value) => Navigator.pop(context, value),
                ),
              ),
            ),
          ),
        );
      },
      root: useRootNavigator,
      // A menu leaves the window it drops from active.
      modal: false,
      label: closeLabel,
    ),
  );
}

/// Whether the focus is in the widget at [context].
bool _holdsFocus(BuildContext context) {
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null) return false;
  if (identical(focused, context)) return true;
  var inside = false;
  focused.visitAncestorElements((element) {
    inside = identical(element, context);
    return !inside;
  });
  return inside;
}

/// An open tooltip or toast, to close it from your code.
abstract class RetroDesktopRaised {
  /// Closes it. Calling it again does nothing.
  void dismiss();

  /// Completes when it is closed.
  Future<void> get closed;
}

class _OverlayHandle implements RetroDesktopRaised {
  _OverlayHandle(this.overlay, {bool Function()? active}) {
    _escape = _EscapeLayer(dismiss, active: active);
  }
  late final _EscapeLayer _escape;
  final OverlayState overlay;
  OverlayEntry? entry;
  VoidCallback? leave, beforeDismiss;
  final _closed = Completer<void>();
  bool _leaving = false;
  @override
  Future<void> get closed => _closed.future;
  @override
  void dismiss() {
    if (_leaving) return;
    _leaving = true;
    _escape.dispose();
    beforeDismiss?.call();
    if (leave == null) {
      remove();
    } else {
      leave!();
    }
  }

  void remove() {
    _leaving = true;
    _escape.dispose();
    final held = entry;
    entry = null;
    if (held != null) {
      held.remove();
      held.dispose();
    }
    if (!_closed.isCompleted) _closed.complete();
  }

  void unmounted() => remove();
}

class _OverlayTransition extends StatefulWidget {
  const _OverlayTransition({
    required this.handle,
    required this.motion,
    required this.child,
  });
  final _OverlayHandle handle;
  final RetroDesktopTimings motion;
  final Widget child;
  @override
  State<_OverlayTransition> createState() => _OverlayTransitionState();
}

class _OverlayTransitionState extends State<_OverlayTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation = AnimationController(
    vsync: this,
    duration: widget.motion.raise,
    reverseDuration: widget.motion.leave,
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _animation,
    curve: widget.motion.raiseCurve,
    reverseCurve: widget.motion.leaveCurve,
  );
  @override
  void initState() {
    super.initState();
    widget.handle.leave = () {
      if (!mounted || widget.motion.leave == Duration.zero) {
        widget.handle.remove();
      } else {
        _animation.reverse().whenComplete(widget.handle.remove);
      }
    };
    _animation.forward();
  }

  @override
  void dispose() {
    widget.handle.leave = null;
    widget.handle.unmounted();
    _curve.dispose();
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _curve, child: widget.child);
}

/// The panel of a tooltip. A [RetroDesktopTooltip] shows it by itself.
///
/// ```dart
/// RetroDesktopTooltipSurface(message: 'Save this document')
/// ```
class RetroDesktopTooltipSurface extends StatelessWidget {
  /// A panel that says [message].
  const RetroDesktopTooltipSurface({
    super.key,
    required this.message,
    this.content,
    this.style,
  });

  /// The text.
  final String message;

  /// A widget in place of [message].
  final Widget? content;

  /// {@macro retro_desktop.style}
  final RetroDesktopStyle? style;
  @override
  // A label as wide as its words, at its column's start, wherever it is set: stretched across a window it read as a
  // text field.
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    widthFactor: 1,
    heightFactor: 1,
    child: _RaisedSurface(
      componentTheme: RetroDesktopTheme.of(context).tooltipTheme,
      scale: RetroDesktopSurfaceScale.control,
      style: style,
      padding: const EdgeInsets.symmetric(
        horizontal: RetroDesktopSpacing.s10,
        vertical: RetroDesktopSpacing.s6,
      ),
      child: RetroDesktopSlotText(content ?? Text(message)),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('message', message))
      ..add(DiagnosticsProperty<Widget>('content', content, defaultValue: null))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// Shows a tooltip beside [anchor], a rectangle on the screen, until it is closed from your code.
///
/// For a widget of your own, use a [RetroDesktopTooltip]. [style] doesn't use `tapTargetSize`.
RetroDesktopRaised showRetroDesktopTooltip(
  BuildContext context, {
  required String message,
  required Rect anchor,
  RetroDesktopStyle? style,
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  final box = overlay.context.findRenderObject() as RenderBox;
  final local = anchor.shift(-box.localToGlobal(Offset.zero));
  final carried = _Carried(context, overlay.context);
  final route = ModalRoute.of(context);
  final handle = _OverlayHandle(
    overlay,
    active: () => route?.isCurrent ?? true,
  );
  handle.entry = OverlayEntry(
    builder: (context) => carried.wrap(
      IgnorePointer(
        child: ExcludeSemantics(
          child: _OverlayTransition(
            handle: handle,
            motion: carried.motion,
            child: Builder(
              builder: (context) {
                final media = MediaQuery.of(context);
                final inset =
                    media.padding +
                    EdgeInsets.only(bottom: media.viewInsets.bottom);
                return Padding(
                  padding: inset,
                  child: CustomSingleChildLayout(
                    delegate: _AnchorLayout(
                      local.shift(-Offset(inset.left, inset.top)),
                      carried.direction,
                      tooltip: true,
                    ),
                    child: RetroDesktopTooltipSurface(
                      message: message,
                      style: style,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
  overlay.insert(handle.entry!);
  return handle;
}

/// A short text about [child], shown while the mouse is over it, while it has the focus or when it is held.
///
/// Some people never see it, so put nothing into it that they must know.
///
/// ```dart
/// RetroDesktopTooltip(message: 'Save this document', child: RetroDesktopButton(Text('Save'), isDefaultAction: true, onPressed: () {}))
/// ```
class RetroDesktopTooltip extends StatelessWidget {
  /// A tooltip that says [message].
  const RetroDesktopTooltip({
    super.key,
    required this.message,
    this.content,
    required this.child,
    this.waitDuration = const Duration(milliseconds: 400),
    this.style,
  });

  /// The text.
  final String message;

  /// A widget in place of [message]. A screen reader still reads [message].
  final Widget? content;

  /// What it is about.
  final Widget child;

  /// How long the mouse must be over [child].
  final Duration waitDuration;

  /// {@macro retro_desktop.style}
  final RetroDesktopStyle? style;

  @override
  Widget build(BuildContext context) => RawTooltipSemantics(
    // ui_core's placement: above the control, centred on it, below where there is no room.
    child: RawTooltipPlacement(
      builder: (context, positionDelegate) => RawTooltip(
        semanticsTooltip: message,
        hoverDelay: waitDuration,
        positionDelegate: positionDelegate,
        ignorePointer: content == null,
        animationStyle: _TipSpring.life,
        tooltipBuilder: (context, animation) => RawTooltipContent(
          animation: animation,
          child: ExcludeSemantics(
            child: _TipSpring(
              showing: animation,
              builder: (context, presence) => _RaisedPresence(
                showing: animation,
                presence: presence,
                child: RetroDesktopTooltipSurface(
                  message: message,
                  content: content,
                  style: style,
                ),
              ),
            ),
          ),
        ),
        // Shows the tip while the control has the keys' focus, as a hover does.
        child: RawTooltipFocusTrigger(child: child),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('message', message))
      ..add(DiagnosticsProperty<Widget>('content', content, defaultValue: null))
      ..add(
        DiagnosticsProperty<Duration>(
          'waitDuration',
          waitDuration,
          defaultValue: const Duration(milliseconds: 400),
        ),
      )
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// A tooltip's presence on ui_core's effects spring (critically damped, k 1600; under Reduce Motion a short fade),
// following the way [showing], the RawTooltip's animation, runs: forward springs it to 1, reverse to 0.
class _TipSpring extends StatefulWidget {
  const _TipSpring({required this.showing, required this.builder});

  // How long the RawTooltip keeps a hidden tip in the overlay: longer than the spring takes to fade it out (about
  // 230 ms).
  static const AnimationStyle life = AnimationStyle(
    duration: Duration(milliseconds: 150),
    reverseDuration: Duration(milliseconds: 300),
  );

  final Animation<double> showing;
  final Widget Function(BuildContext context, Animation<double> presence)
  builder;

  @override
  State<_TipSpring> createState() => _TipSpringState();
}

class _TipSpringState extends State<_TipSpring>
    with SingleTickerProviderStateMixin {
  late final AnimationController _presence = AnimationController(vsync: this);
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
  void didUpdateWidget(_TipSpring old) {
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
    _presence.dispose();
    super.dispose();
  }

  void _follow(AnimationStatus status) {
    final shown = status.isForwardOrCompleted;
    if (shown == _shown) return;
    _shown = shown;
    _presence.springTo(
      shown ? 1 : 0,
      RawMotionPolicy.of(context).effects(dampingRatio: 1, stiffness: 1600),
    );
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _presence);
}

// A surface that [showing] shows and hides, as the look raises it: whole from the moment it shows and gone from the
// moment it hides while the theme's raise and leave are zero (the default and Reduce Motion), else fading with its
// spring, [presence]. Gone, it takes no pointer.
class _RaisedPresence extends StatelessWidget {
  const _RaisedPresence({
    required this.showing,
    required this.presence,
    required this.child,
  });

  final Animation<double> showing;
  final Animation<double> presence;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final motion = RetroDesktopMotion.of(context);
    if (motion.raise != Duration.zero || motion.leave != Duration.zero) {
      return FadeTransition(opacity: presence, child: child);
    }
    return AnimatedBuilder(
      animation: showing,
      child: child,
      builder: (context, child) {
        // Not the spring's own status, which is forward on its way to 0 too.
        final shown = showing.status.isForwardOrCompleted;
        return IgnorePointer(
          ignoring: !shown,
          child: Opacity(opacity: shown ? 1 : 0, child: child),
        );
      },
    );
  }
}

/// The panel of a toast. Show one with [showRetroDesktopSnackBar].
///
/// ```dart
/// RetroDesktopSnackBar(Text('Document saved'), actionLabel: Text('Undo'), onAction: () {})
/// ```
class RetroDesktopSnackBar extends StatelessWidget {
  /// A panel that says [message].
  const RetroDesktopSnackBar(
    this.message, {
    super.key,
    this.title,
    this.tone = RetroDesktopTone.info,
    this.actionLabel,
    this.onAction,
    this.onDismissed,
    this.dismissLabel,
    this.style,
  });

  /// The text.
  final Widget message;

  /// Which icon it has.
  final RetroDesktopTone tone;

  /// The title above the text.
  final Widget? title;

  /// The label of its button; null for none.
  final Widget? actionLabel;

  /// The name of the close button for a screen reader; null takes one in the app's language.
  final String? dismissLabel;

  /// Called when its button is pressed.
  final VoidCallback? onAction;

  /// Called when the close button is pressed; null shows no such button.
  final VoidCallback? onDismissed;

  /// {@macro retro_desktop.style}
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    // A notice is as wide as its words and keys need, up to its room (the toaster's 520), from its start; the toaster
    // stands it on the room's middle. One with a title spans its room, which the toaster makes as wide as it needs.
    final fits = title == null;
    final face = Semantics(
      liveRegion: true,
      child: _RaisedSurface(
        componentTheme: t.snackBarTheme,
        style: style,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: fits
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.stretch,
          children: [
            if (title != null) ...[
              RetroDesktopSlotText(title!, style: t.textTheme.sub),
              const SizedBox(height: RetroDesktopSpacing.s6),
            ],
            _NoticeLine(
              mark: RetroDesktopOnCaps(
                // On the message's first line at any text size.
                child: SizedBox.square(
                  dimension: 20,
                  child: Center(child: retroDesktopAlertArt(t, tone, size: 16)),
                ),
              ),
              message: RetroDesktopSlotText(message),
              keys: actionLabel == null && onDismissed == null
                  ? null
                  : RawWrap(
                      alignment: WrapAlignment.end,
                      spacing: RetroDesktopSpacing.s8,
                      runSpacing: RetroDesktopSpacing.s8,
                      children: [
                        if (actionLabel != null)
                          RetroDesktopButton(actionLabel!, onPressed: onAction),
                        if (onDismissed != null)
                          RetroDesktopButton(
                            Text(
                              dismissLabel ??
                                  RawWidgetsLocalizations.of(context)
                                      .modalBarrierDismissLabel,
                            ),
                            onPressed: onDismissed,
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
    return fits
        ? Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            heightFactor: 1,
            child: face,
          )
        : face;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('message', retroDesktopPlainText(message)))
      ..add(
        EnumProperty<RetroDesktopTone>(
          'tone',
          tone,
          defaultValue: RetroDesktopTone.info,
        ),
      )
      ..add(
        StringProperty(
          'title',
          retroDesktopPlainText(title),
          defaultValue: null,
        ),
      )
      ..add(
        StringProperty(
          'actionLabel',
          retroDesktopPlainText(actionLabel),
          defaultValue: null,
        ),
      )
      ..add(StringProperty('dismissLabel', dismissLabel, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onAction', onAction))
      ..add(ObjectFlagProperty<VoidCallback>.has('onDismissed', onDismissed))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// Lays out a toast: the text and the buttons beside each other, or below each other where there is no space.
class _NoticeLine extends MultiChildRenderObjectWidget {
  _NoticeLine({required Widget mark, required Widget message, Widget? keys})
    : super(children: [mark, message, ?keys]);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderNoticeLine(Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderNoticeLine renderObject,
  ) {
    renderObject.direction = Directionality.of(context);
  }
}

class _NoticeLineData extends ContainerBoxParentData<RenderBox> {}

class _RenderNoticeLine extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _NoticeLineData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _NoticeLineData> {
  _RenderNoticeLine(this._direction);

  // The room after the mark, and between the words and the keys, beside them or above them.
  static const double _markGap = RetroDesktopSpacing.s10;
  static const double _keysGap = RetroDesktopSpacing.s16;
  static const double _keysDrop = RetroDesktopSpacing.s8;

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _NoticeLineData) {
      child.parentData = _NoticeLineData();
    }
  }

  RenderBox get _mark => firstChild!;
  RenderBox get _message => childAfter(_mark)!;
  RenderBox? get _keys => childAfter(_message);

  @override
  double computeMinIntrinsicWidth(double height) =>
      _mark.getMinIntrinsicWidth(height) +
      _markGap +
      _message.getMinIntrinsicWidth(double.infinity);

  @override
  double computeMaxIntrinsicWidth(double height) {
    final keys = _keys;
    return _mark.getMaxIntrinsicWidth(height) +
        _markGap +
        _message.getMaxIntrinsicWidth(double.infinity) +
        (keys == null ? 0 : _keysGap + keys.getMaxIntrinsicWidth(height));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, dry: true);

  @override
  void performLayout() {
    size = _layout(constraints, dry: false);
  }

  Size _layout(BoxConstraints constraints, {required bool dry}) {
    final max = constraints.maxWidth;
    Size lay(RenderBox child, BoxConstraints c) {
      if (dry) return child.getDryLayout(c);
      child.layout(c, parentUsesSize: true);
      return child.size;
    }

    final mark = lay(_mark, const BoxConstraints());
    final lead = mark.width + _markGap;
    final keys = _keys == null
        ? Size.zero
        : lay(_keys!, BoxConstraints(maxWidth: max));
    final whole = _message.getMaxIntrinsicWidth(double.infinity);
    final beside = _keys == null ? 0.0 : _keysGap + keys.width;
    final oneLine = lead + whole + beside <= max;
    final words = lay(
      _message,
      BoxConstraints(maxWidth: math.max(0.0, oneLine ? whole : max - lead)),
    );
    final double width;
    final double height;
    Offset markAt, wordsAt, keysAt;
    if (oneLine) {
      width = constraints.hasTightWidth
          ? max
          : constraints.constrainWidth(lead + words.width + beside);
      height = math.max(math.max(mark.height, words.height), keys.height);
      wordsAt = Offset(lead, (height - words.height) / 2);
      markAt = Offset(0, wordsAt.dy);
      keysAt = Offset(width - keys.width, (height - keys.height) / 2);
    } else {
      width = constraints.hasTightWidth
          ? max
          : constraints.constrainWidth(
              math.max(lead + words.width, keys.width),
            );
      final top = math.max(mark.height, words.height);
      height = _keys == null ? top : top + _keysDrop + keys.height;
      markAt = Offset.zero;
      wordsAt = Offset(lead, 0);
      keysAt = Offset(width - keys.width, top + _keysDrop);
    }
    if (!dry) {
      Offset side(Offset at, Size child) => _direction == TextDirection.rtl
          ? Offset(width - at.dx - child.width, at.dy)
          : at;
      (_mark.parentData! as _NoticeLineData).offset = side(markAt, mark);
      (_message.parentData! as _NoticeLineData).offset = side(wordsAt, words);
      if (_keys != null) {
        (_keys!.parentData! as _NoticeLineData).offset = side(keysAt, keys);
      }
    }
    return constraints.constrain(Size(width, height));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

/// What all toasts share, so that a new one takes the place of the last.
const Object _oneNotice = #retroDesktopNotice;

/// The settings of a toast.
@immutable
class _NoticeLook {
  const _NoticeLook(this.carried, this.tone, this.dismissLabel, this.style);
  final _Carried carried;
  final RetroDesktopTone tone;
  final String? dismissLabel;
  final RetroDesktopStyle? style;
}

/// An open toast.
class _NoticeHandle implements RetroDesktopRaised {
  _NoticeHandle({bool Function()? active}) {
    _escape = _EscapeLayer(dismiss, active: active);
  }
  late final _EscapeLayer _escape;
  final _closed = Completer<void>();
  RawToastController? _toast;
  bool _dismissed = false;

  void attach(_RetroDesktopToasterState? toaster, RawToast toast) {
    final shown = toaster?._show(toast);
    if (shown == null) return _end();
    // A new notice takes the place of the one showing: that one is closed.
    toaster!._current?._replaced();
    toaster._current = this;
    _toaster = toaster;
    _toast = shown;
    shown.closed.whenComplete(_end);
    if (_dismissed) shown.dismiss();
  }

  _RetroDesktopToasterState? _toaster;

  void _replaced() {
    _toast = null;
    _end();
  }

  void _end() {
    if (_closed.isCompleted) return;
    if (identical(_toaster?._current, this)) _toaster!._current = null;
    _escape.dispose();
    _closed.complete();
  }

  @override
  Future<void> get closed => _closed.future;

  @override
  void dismiss() {
    if (_dismissed) return;
    _dismissed = true;
    _toast?.dismiss();
  }
}

/// Shows toasts for an app without a [RetroDesktopToaster].
final Expando<_RootToaster> _rootToasters = Expando('retro-desktop-toaster');

/// Shows toasts above an app without a [RetroDesktopToaster].
class _RootToaster {
  _RootToaster(this.overlay) {
    overlay.insert(entry);
  }

  final OverlayState overlay;
  final key = GlobalKey<_RetroDesktopToasterState>();
  late final OverlayEntry entry = OverlayEntry(
    builder: (context) =>
        RetroDesktopToaster(key: key, child: const SizedBox.expand()),
  );
  int _notices = 0;

  void hold(_NoticeHandle notice) {
    _notices++;
    notice.closed.whenComplete(() {
      _notices--;
      _leaveWhenEmpty();
    });
  }

  // Once nothing shows or waits, the leaving notice's motion included, after the frame that took it away.
  void _leaveWhenEmpty() {
    if (_notices > 0) return;
    final binding = WidgetsBinding.instance;
    binding.addPostFrameCallback((_) {
      if (_notices > 0 || !identical(_rootToasters[overlay], this)) return;
      final toaster = key.currentState?._toaster.currentState;
      if (toaster != null &&
          (toaster.shownCount > 0 || toaster.waitingCount > 0)) {
        return _leaveWhenEmpty();
      }
      _rootToasters[overlay] = null;
      entry
        ..remove()
        ..dispose();
    });
    binding.ensureVisualUpdate();
  }
}

/// Shows a toast at the bottom of the screen, in place of the last one.
///
/// It closes after [duration]: 5 seconds without one, and 10 if it has a button. It stays while the mouse or the focus
/// is on it, and with a button also while a screen reader is on.
///
/// [tone] decides which icon it has. [dismissLabel] is the name of the close button for a screen reader; null takes a
/// text in the app's language.
RetroDesktopRaised showRetroDesktopSnackBar(
  BuildContext context,
  String message, {
  String? title,
  RetroDesktopTone tone = RetroDesktopTone.info,
  String? actionLabel,
  VoidCallback? onAction,
  String? dismissLabel,
  Duration? duration,
  RetroDesktopStyle? style,
}) {
  final route = ModalRoute.of(context);
  final handle = _NoticeHandle(active: () => route?.isCurrent ?? true);
  final near = context.findAncestorStateOfType<_RetroDesktopToasterState>();
  final overlay = Overlay.of(context, rootOverlay: true);
  final carried = _Carried(context, near?.context ?? overlay.context);
  final toast = RawToast(
    message: message,
    title: title,
    actionLabel: actionLabel,
    onAction: onAction,
    // An action the reader's screen reader reaches here must not expire, wherever the toaster stands.
    duration: carried.media.accessibleNavigation && onAction != null
        ? null
        : duration ?? Duration(seconds: onAction == null ? 5 : 10),
    id: _oneNotice,
    data: _NoticeLook(carried, tone, dismissLabel, style),
  );
  if (near != null) {
    handle.attach(near, toast);
    return handle;
  }
  final root = _rootToasters[overlay] ??= _RootToaster(overlay);
  root.hold(handle);
  final known = root.key.currentState;
  if (known != null) {
    handle.attach(known, toast);
  } else {
    // The entry builds next frame; the first notice waits for it.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => handle.attach(root.key.currentState, toast),
    );
  }
  return handle;
}

/// Where toasts appear, above [child]. [RetroDesktopHost] has one by itself.
///
/// They stay clear of the keyboard and of a bar at the bottom of the screen.
///
/// ```dart
/// RetroDesktopToaster(child: app)
/// ```
class RetroDesktopToaster extends StatefulWidget {
  /// Toasts above [child].
  const RetroDesktopToaster({super.key, required this.child});

  /// What they are above.
  final Widget child;

  @override
  State<RetroDesktopToaster> createState() => _RetroDesktopToasterState();
}

class _RetroDesktopToasterState extends State<RetroDesktopToaster> {
  final GlobalKey<RawToasterState> _toaster = GlobalKey();

  // The notice showing, which the next one replaces.
  _NoticeHandle? _current;

  RawToastController? _show(RawToast toast) =>
      _toaster.currentState?.show(toast);

  Widget _notice(BuildContext context, RawToastDetails v) {
    final look = v.toast.data;
    final notice = RetroDesktopSnackBar(
      Text(v.toast.message),
      title: switch (v.toast.title) {
        final words? => Text(words),
        _ => null,
      },
      tone: look is _NoticeLook ? look.tone : RetroDesktopTone.info,
      actionLabel: switch (v.toast.actionLabel) {
        final words? => Text(words),
        _ => null,
      },
      onAction: v.runAction,
      onDismissed: v.dismiss,
      dismissLabel: look is _NoticeLook ? look.dismissLabel : null,
      style: look is _NoticeLook ? look.style : null,
    );
    // With its keys under its words it is narrower than the room the toaster gives it.
    final face = v.toast.title == null
        ? Center(heightFactor: 1, child: notice)
        : notice;
    if (look is! _NoticeLook) return face;
    // The look's motion: instant, as the period was, unless the theme gives a notice's rise or fall a time.
    final motion = look.carried.motion;
    if (v.exiting && motion.leave == Duration.zero) {
      return const SizedBox.shrink();
    }
    final shown = look.carried.wrap(face);
    if (!v.exiting && motion.raise == Duration.zero) return shown;
    return AnimatedBuilder(
      animation: v.animation,
      builder: (context, child) =>
          Opacity(opacity: v.animation.value.clamp(0.0, 1.0), child: child),
      child: shown,
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final side = RetroDesktopTheme.of(context).desk
        ? RetroDesktopSpacing.s16
        : RetroDesktopSpacing.s12;
    return RawToaster(
      key: _toaster,
      maxVisible: 1,
      // On a phone a long notice stands as far in from the screen's sides as the page's window, so their edges line up.
      padding: EdgeInsets.fromLTRB(
        side,
        RetroDesktopSpacing.s16,
        side,
        RetroDesktopSpacing.s16 +
            math.max(media.viewInsets.bottom - media.padding.bottom, 0.0),
      ),
      constraints: const BoxConstraints(maxWidth: 520),
      toastBuilder: _notice,
      child: widget.child,
    );
  }
}

/// A button that opens a menu.
///
/// ```dart
/// RetroDesktopMenuAnchor(items: const [RetroDesktopMenuItem('open', 'Open')], builder: (context, open) => RetroDesktopButton(Text('Actions'), onPressed: open), onSelected: (_) {})
/// ```
class RetroDesktopMenuAnchor<T> extends StatefulWidget {
  /// A menu of [items] at the button that [builder] builds.
  const RetroDesktopMenuAnchor({
    super.key,
    required this.items,
    required this.builder,
    this.onSelected,
    this.style,
  });

  /// The items.
  final List<RetroDesktopMenuItem<T>> items;

  /// Builds the button; call the function you are given to open the menu.
  final Widget Function(BuildContext, VoidCallback?) builder;

  /// Called with the value of the chosen item; null disables it.
  final ValueChanged<T>? onSelected;

  /// {@macro retro_desktop.style}
  final RetroDesktopStyle? style;
  @override
  State<RetroDesktopMenuAnchor<T>> createState() => _MenuAnchorState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RetroDesktopMenuItem<T>>('items', items))
      ..add(
        ObjectFlagProperty<Widget Function(BuildContext, VoidCallback?)>.has(
          'builder',
          builder,
        ),
      )
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onSelected', onSelected))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _MenuAnchorState<T> extends State<RetroDesktopMenuAnchor<T>> {
  bool _opening = false;
  Future<void> _show() async {
    if (_opening || widget.onSelected == null || widget.items.isEmpty) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    setState(() => _opening = true);
    try {
      final value = await showRetroDesktopMenu<T>(
        context,
        anchor: box.localToGlobal(Offset.zero) & box.size,
        items: widget.items,
        style: widget.style,
      );
      if (mounted && value != null) widget.onSelected?.call(value);
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) => RawOpener(
    isOpen: _opening,
    child: Builder(
      builder: (context) => widget.builder(
        context,
        widget.onSelected != null && widget.items.isNotEmpty ? _show : null,
      ),
    ),
  );
}

/// A button of a dialog, which closes it and returns [value].
///
/// ```dart
/// RetroDesktopDialogAction(Text('Save'), value: true, isDefaultAction: true)
/// ```
class RetroDesktopDialogAction<T> extends StatelessWidget {
  /// A button called [label].
  const RetroDesktopDialogAction(
    this.label, {
    super.key,
    this.value,
    this.onPressed,
    this.enabled = true,
    this.isDefaultAction = false,
    this.isDestructiveAction = false,
  });

  /// Its label.
  final Widget label;

  /// What the dialog returns.
  final T? value;

  /// {@macro retro_desktop.onPressed}
  final VoidCallback? onPressed;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it is the main button.
  final bool isDefaultAction;

  /// Whether it deletes something: a stop sign is before its label.
  final bool isDestructiveAction;
  @override
  Widget build(BuildContext context) {
    final action = enabled
        ? () {
            Navigator.of(context).pop<T>(value);
            onPressed?.call();
          }
        : null;
    return RetroDesktopButton(
      label,
      isDefaultAction: isDefaultAction,
      isDestructiveAction: isDestructiveAction,
      onPressed: action,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', retroDesktopPlainText(label)))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(
        FlagProperty(
          'isDefaultAction',
          value: isDefaultAction,
          ifTrue: 'isDefaultAction',
        ),
      )
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'isDestructiveAction',
        ),
      );
  }
}
