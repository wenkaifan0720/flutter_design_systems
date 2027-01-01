/// Dialogs, sheets, action sheets and toasts.
library;

import 'dart:math' as math;

import 'parts/part_style.dart';
import 'parts/glyph.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'button.dart';
import 'parts/key_paint.dart';
import 'parts/glaze_state.dart';
import 'route_theme.dart';
import 'surface.dart';
import 'parts/content.dart';
import 'theme.dart';
import 'parts/corners.dart';
import 'parts/field_room.dart';
import 'parts/own_tones.dart';

/// A button in a [GlossDialog].
@immutable
class GlossDialogAction {
  /// A button [label].
  const GlossDialogAction({
    required this.label,
    this.semanticLabel,
    required this.onPressed,
    this.isDefaultAction = false,
    this.isDestructiveAction = false,
  });

  /// Its text.
  final Widget label;

  /// The name for a screen reader, where the label isn't text.
  final String? semanticLabel;

  /// The name that is read aloud, and that typing finds.
  String get spokenLabel => semanticLabel ?? glossLabelText(label);

  /// Called when pressed; null disables the button.
  final VoidCallback? onPressed;

  /// Whether it is the dialog's main action, in the accent colour, or red with
  /// [isDestructiveAction].
  final bool isDefaultAction;

  /// Whether it destroys something.
  final bool isDestructiveAction;
}

/// A dialog with a [title], [content] and [actions], the confirming one last.
/// Long content scrolls, and buttons that don't fit side by side stand below
/// each other. The focus starts on the safe button, as on Keep beside Delete.
///
/// ```dart
/// GlossDialog(title: Text('Delete this week’s plan?'), content: const Text('The 7 dinners in it go back to your recipes.'), actions: [GlossDialogAction(label: Text('Keep'), onPressed: () {}), GlossDialogAction(label: Text('Delete'), onPressed: () {}, isDefaultAction: true, isDestructiveAction: true)])
/// ```
class GlossDialog extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A dialog titled [title].
  const GlossDialog({
    super.key,
    required this.title,
    this.content,
    this.actions = const [],
    this.style,
  });

  /// What it asks.
  final Widget title;

  /// What it says.
  final Widget? content;

  /// The buttons, in reading order, the confirming one last.
  final List<GlossDialogAction> actions;

  /// Its style, over [GlossThemeData.dialogStyle].
  final GlossStyle? style;

  /// The widest it gets, unless [style] sets a `fixedSize` or `maximumSize`, as
  /// for a picture.
  ///
  /// ```dart
  /// GlossDialog(style: const GlossStyle(maximumSize: WidgetStatePropertyAll(Size(760, double.infinity))), title: Text(name), content: picture)
  /// ```
  static const double maxWidth = 440;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).dialogStyle], const {}),
    _buildPart,
    pad: false,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.dialogStyle], const {});
    final direction = Directionality.of(context);
    // In its route a dialog stands a margin in from the screen's edges,
    // centred; shown at rest in a page it stands at its column's start with
    // no margin, as a card does. Either way it is as wide as it may be (up to
    // [maxWidth], or a style's fixedSize or maximumSize width), never shrunk
    // to its words.
    final routed = ModalRoute.of(context) is RawModalDialogRoute;
    final widest = switch ((
      layered.fixedSize?.width,
      layered.maximumSize?.width,
    )) {
      (final w?, _) when w.isFinite => w,
      (_, final w?) when w.isFinite => w,
      _ => maxWidth,
    };
    // ui_core's dialog lays it out, focuses its safe key and stacks its
    // keys; Gloss paints the panel, the words and the keys.
    final dialog = RawAlertDialog(
      title: glossLabelText(title),
      titleWidget: glossContent(
        title,
        style: theme.textTheme.title.merge(layered.textStyle),
      ),
      content: content == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: GlossSpacing.small),
              child: DefaultTextStyle.merge(
                style: theme.textTheme.body.copyWith(color: c.textSecondary),
                child: content!,
              ),
            ),
      actions: [
        for (final a in actions)
          RawDialogAction(
            label: a.spokenLabel,
            labelWidget: a.label,
            onPressed: a.onPressed,
            isDefaultAction: a.isDefaultAction,
            isDestructiveAction: a.isDestructiveAction,
          ),
      ],
      insetPadding: routed
          ? const EdgeInsets.all(GlossSpacing.large)
          : EdgeInsets.zero,
      constraints: BoxConstraints.tightFor(width: widest),
      actionSpacing: GlossSpacing.small,
      minContentHeight: glossFieldRoom(context),
      stackedActionSpacing: GlossSpacing.small,
      actionsBuilder: (context, details, child) => Padding(
        padding: const EdgeInsets.only(top: GlossSpacing.large),
        child: child,
      ),
      frameBuilder: (context, details, child) => GlossSurface(
        decoration: _panel(theme, style).copyWith(
          shape: glossMould(layered, theme),
          side: layered.side,
          depth: layered.depth,
          shadows: layered.shadows,
          corners: glossCornersOf(
            theme,
            layered,
            RawCorner.extraLarge,
            direction,
          ),
        ),
        child: GlossGroundScope(
          ground: GlossGround.glaze,
          child: Padding(
            padding:
                layered.padding(direction) ??
                const EdgeInsets.all(GlossSpacing.large),
            child: child,
          ),
        ),
      ),
      // A stacked key takes the panel's width.
      actionBuilder: (context, action, details) {
        final key = glossKeyPaint(
          context,
          details.states,
          kind: action.isDefaultAction ? GlossKeyKind.gel : GlossKeyKind.pearl,
          label: action.labelWidget ?? Text(action.label),
          destructive: action.isDestructiveAction,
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
        constraints: BoxConstraints(maxWidth: widest),
        child: dialog,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Object?>('title', title))
      ..add(IntProperty('actions', actions.length));
  }
}

/// The panel of a dialog or a sheet, in its [style].
GlossSurfaceDecoration _panel(GlossThemeData theme, [GlossStyle? style]) {
  final c = theme.colors;
  final layered = RawStyleOf([style, theme.dialogStyle], const {});
  var face =
      GlossSurfaceDecoration.porcelain(
        c,
        radius: glossCorner(theme, RawCorner.extraLarge),
      ).copyWith(
        top: glossInFinish(
          c,
          c.brightness == Brightness.light
              ? const Color(0xFFFFFFFF)
              : const Color(0xFF343A41),
        ),
        middle: glossInFinish(
          c,
          c.brightness == Brightness.light
              ? const Color(0xFFF7F8FA)
              : const Color(0xFF2B3036),
        ),
        bottom: glossInFinish(
          c,
          c.brightness == Brightness.light
              ? const Color(0xFFF1F3F5)
              : const Color(0xFF272B31),
        ),
        lift: 1,
      );
  if (layered.backgroundColor != null) {
    face = face.glazed(layered.backgroundColor!);
  }
  if (layered.sideColor != null) face = face.copyWith(edge: layered.sideColor);
  return face;
}

/// Shows the dialog that [builder] builds. Escape and back close it, and so
/// does a press outside unless [barrierDismissible] is false, which it is for
/// an [isAlert] dialog. Use that one for a question that needs an answer; a
/// screen reader reads it as an alert.
///
/// ```dart
/// showGlossDialog<bool>(context: context, isAlert: true, builder: (context) => const GlossDialog(title: Text('Delete?')))
/// ```
Future<T?> showGlossDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isAlert = false,
  bool? barrierDismissible,
}) {
  final theme = GlossTheme.of(context);
  final dressed = glossRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      motion: RawMotion.spring(
        dampingRatio: theme.motion.panelSpring.dampingRatio,
        stiffness: theme.motion.panel == GlossMotion.standard.panel
            ? _riseStiffness(320)
            : theme.motion.panelSpring.stiffness,
      ),
      closeMotion: RawMotion.spring(
        dampingRatio: _fallDamping,
        stiffness: _fallStiffness(320),
      ),
      isAlert: isAlert,
      barrierDismissible: barrierDismissible,
      barrierLabel: RawWidgetsLocalizations.of(context)
          .modalBarrierDismissLabel,
      barrierBuilder: _scrim(theme.colors.scrim, 320),
      builder: (context, details) => dressed(
        _Rise(
          animation: details.animation,
          ms: 320,
          scaleFrom: 0.96,
          child: Builder(builder: builder),
        ),
      ),
    ),
  );
}

/// The damping of the spring that closes dialogs and sheets.
const double _fallDamping = 1.02;

/// The stiffness for closing in [ms] milliseconds.
double _fallStiffness(int ms) => 640 * (320 / ms) * (320 / ms);

/// The stiffness for opening in the route's time.
double _riseStiffness(int ms) {
  final scale = _PanelCurve._span * 1000 / ms;
  return 520 * scale * scale;
}

/// How far a closing panel is, from 1 to 0. Every route uses it, at its own
/// speed.
final SpringSimulation _fall = SpringSimulation(
  SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: _fallStiffness(320),
    ratio: _fallDamping,
  ),
  1,
  0,
  0,
);

/// Turns the closing spring's position into the clock of the fade.
double _fallClock(double p) {
  const time = 0.32;
  if (p >= 1) return 1;
  if (p <= _fall.x(time)) return 0;
  var lo = 0.0;
  var hi = time;
  for (var i = 0; i < 24; i++) {
    final mid = (lo + hi) / 2;
    if (_fall.x(mid) > p) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  return 1 - (lo + hi) / 2 / time;
}

/// How visible a dialog or a sheet is while it opens, at [clock] of its route's
/// time.
double _arriving(double clock) =>
    Curves.easeOut.transform((clock / 0.5).clamp(0.0, 1.0));

/// How visible a dialog or a sheet is at presence [t] when open, dragged or
/// [closing].
double _shown(double t, {required bool closing}) {
  final p = t.clamp(0.0, 1.0);
  return closing
      ? Curves.easeIn.transform(_fallClock(p))
      : Curves.easeOut.transform((p / 0.9).clamp(0.0, 1.0));
}

/// A sheet that fades as it opens and closes in the middle of a wide window. At
/// the bottom, where it slides and can be dragged, it is never see-through.
class _Fade extends StatelessWidget {
  const _Fade({required this.sheet, required this.ms, required this.child});

  final RawBottomSheetDetails sheet;
  final int ms;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final animation = sheet.isDialog
        ? sheet.animation
        : kAlwaysCompleteAnimation;
    return _Arrival(
      animation: animation,
      ms: ms,
      shown: (clock) => clock != null
          ? _arriving(clock)
          : _shown(
              animation.value,
              closing: animation.status == AnimationStatus.reverse,
            ),
      child: child,
      builder: (context, shown, child) => Opacity(opacity: shown, child: child),
    );
  }
}

/// A dialog that fades and grows from [scaleFrom] as it opens.
class _Rise extends StatelessWidget {
  const _Rise({
    required this.animation,
    required this.ms,
    required this.child,
    required this.scaleFrom,
  });

  final Animation<double> animation;
  final int ms;
  final Widget child;
  final double scaleFrom;

  @override
  Widget build(BuildContext context) => _Arrival(
    animation: animation,
    ms: ms,
    shown: (clock) => clock != null
        ? _arriving(clock)
        : _shown(
            animation.value,
            closing: animation.status == AnimationStatus.reverse,
          ),
    child: child,
    builder: (context, shown, child) => Opacity(
      opacity: shown,
      child: Transform.scale(
        scale: scaleFrom + (1 - scaleFrom) * animation.value,
        child: child,
      ),
    ),
  );
}

/// A curve like Gloss's panel spring, without a bounce.
class _PanelCurve extends Curve {
  const _PanelCurve();

  static final SpringSimulation _spring = SpringSimulation(
    SpringDescription.withDampingRatio(mass: 1, stiffness: 520, ratio: .9),
    0,
    1,
    0,
  );

  static final double _span = () {
    var t = 0.0;
    while (t < 3) {
      if ((_spring.x(t) - 1).abs() < 0.001 && _spring.dx(t).abs() < 0.01) {
        return t;
      }
      t += 0.005;
    }
    return 3.0;
  }();

  @override
  double transformInternal(double t) => _spring.x(t * _span);
}

/// A full-screen page that slides in from [from], a share of its size.
class _Arrive extends StatefulWidget {
  const _Arrive({
    required this.animation,
    required this.child,
    required this.from,
  });

  final Animation<double> animation;
  final Widget child;
  final Offset from;

  @override
  State<_Arrive> createState() => _ArriveState();
}

class _ArriveState extends State<_Arrive> {
  late CurvedAnimation _moved = _curve();
  late CurvedAnimation _faded = _fade();

  CurvedAnimation _curve() => CurvedAnimation(
    parent: widget.animation,
    curve: const _PanelCurve(),
    reverseCurve: Curves.easeInCubic,
  );

  CurvedAnimation _fade() => CurvedAnimation(
    parent: widget.animation,
    curve: const Interval(0, 0.5, curve: Curves.easeOut),
    reverseCurve: Curves.easeIn,
  );

  @override
  void didUpdateWidget(_Arrive old) {
    super.didUpdateWidget(old);
    if (old.animation != widget.animation) {
      _moved.dispose();
      _faded.dispose();
      _moved = _curve();
      _faded = _fade();
    }
  }

  @override
  void dispose() {
    _moved.dispose();
    _faded.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = rawReduceMotionOf(context);
    if (still) return FadeTransition(opacity: _faded, child: widget.child);
    return FadeTransition(
      opacity: _faded,
      child: AnimatedBuilder(
        animation: _moved,
        child: widget.child,
        builder: (context, child) {
          final t = _moved.value;
          return FractionalTranslation(
            translation: widget.from * (1 - t),
            child: child,
          );
        },
      ),
    );
  }
}

/// Shows a sheet with [builder]'s content: from the bottom on a phone, in the
/// middle and 560 wide in a window at least [dialogFrom] wide. Dragging it
/// down, pressing outside it or Escape closes it.
///
/// ```dart
/// showGlossSheet<void>(context: context, title: Text('Filters'), builder: (context) => const Text('Vegetarian'))
/// ```
Future<T?> showGlossSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  WidgetBuilder? footerBuilder,
  double? dialogFrom = 600,
}) {
  final theme = GlossTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  final dressed = glossRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    _SheetRoute<T>(
      dialogFrom: dialogFrom,
      motion: theme.motion,
      barrierLabel: words.modalBarrierDismissLabel,
      barrierBuilder: _scrim(theme.colors.scrim, 380),
      // Clear of a phone's status bar.
      useSafeArea: true,
      semanticLabel: title == null ? null : glossLabelText(title),
      builder: (context, details) => dressed(
        _Fade(
          sheet: details,
          ms: 380,
          child: _TapBeside(
            close: details.close,
            child: _Sheet(
              title: title,
              builder: builder,
              footer: footerBuilder,
              scrollController: details.scrollController,
            ),
          ),
        ),
      ),
    ),
  );
}

/// What covers the page behind a sheet. It fades in over [ms] and follows the
/// sheet while it is dragged.
RawBarrierBuilder _scrim(Color color, int ms) =>
    (context, animation) => rawReduceMotionOf(context)
    ? FadeTransition(
        opacity: animation,
        child: ColoredBox(color: color, child: const SizedBox.expand()),
      )
    : _Arrival(
        animation: animation,
        ms: ms,
        shown: (clock) => clock != null
            ? Curves.ease.transform(clock)
            : animation.status == AnimationStatus.reverse
            ? Curves.ease.transform(_fallClock(animation.value))
            : Curves.easeIn.transform(animation.value),
        builder: (context, shown, _) => ColoredBox(
          color: color.withValues(alpha: color.a * shown),
          child: const SizedBox.expand(),
        ),
      );

/// Gives [builder] how much of itself to show, as [shown] says for the time
/// since the sheet began to open, which is null once it is open. As it closes
/// it goes on from what it showed last, also half way in or after a drag.
class _Arrival extends StatefulWidget {
  const _Arrival({
    required this.animation,
    required this.ms,
    required this.shown,
    required this.builder,
    this.child,
  });

  final Animation<double> animation;
  final int ms;
  final double Function(double? clock) shown;
  final Widget Function(BuildContext context, double shown, Widget? child)
  builder;
  final Widget? child;

  @override
  State<_Arrival> createState() => _ArrivalState();
}

class _ArrivalState extends State<_Arrival>
    with SingleTickerProviderStateMixin {
  // The frame the route set out in (its spring took its first step in it),
  // while it is on its way in.
  Duration? _start;
  Ticker? _frames;

  // What it showed last, and how much of what closing shows that is.
  double _last = 0, _part = 1;

  @override
  void initState() {
    super.initState();
    widget.animation.addStatusListener(_status);
    if (widget.animation.status == AnimationStatus.forward) {
      _start = SchedulerBinding.instance.currentFrameTimeStamp;
      _frames = createTicker(_tick)..start();
    }
  }

  @override
  void didUpdateWidget(_Arrival old) {
    super.didUpdateWidget(old);
    if (old.animation != widget.animation) {
      old.animation.removeStatusListener(_status);
      widget.animation.addStatusListener(_status);
    }
  }

  double? get _clock {
    final start = _start;
    if (start == null) return null;
    final gone =
        (SchedulerBinding.instance.currentFrameTimeStamp - start)
            .inMicroseconds /
        (widget.ms * 1000);
    return gone < 1 ? gone : null;
  }

  // Frames on to the end of the route's time, after its spring has settled.
  void _tick(Duration _) {
    if (_clock == null) {
      _start = null;
      _frames!.stop();
    }
    setState(() {});
  }

  // Sent back on its way in, it leaves on its presence.
  void _status(AnimationStatus status) {
    _part = 1;
    if (status != AnimationStatus.reverse) return;
    if (_start != null) {
      _start = null;
      _frames!.stop();
    }
    final whole = widget.shown(null);
    if (whole > 0) _part = _last / whole;
  }

  @override
  void dispose() {
    widget.animation.removeStatusListener(_status);
    _frames?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.animation,
    child: widget.child,
    builder: (context, child) => widget.builder(
      context,
      _last = (widget.shown(_clock) * _part).clamp(0.0, 1.0),
      child,
    ),
  );
}

/// The route of a sheet. A screen reader closes it with its button, Escape or
/// back, so what covers the page isn't read.
class _SheetRoute<T> extends RawBottomSheetRoute<T> {
  _SheetRoute({
    super.settings,
    required super.builder,
    required String super.barrierLabel,
    required super.barrierBuilder,
    super.semanticLabel,
    super.snapSizes,
    super.useSafeArea,
    required super.dialogFrom,
    required GlossMotion motion,
    int ms = 380,
  }) : super(
         // As on every phone: the navigation bar can't be used under it.
         coversNavigationBar: true,
         motion: RawMotion.spring(
           dampingRatio: motion.panelSpring.dampingRatio,
           stiffness: motion.panel == GlossMotion.standard.panel
               ? _riseStiffness(ms)
               : motion.panelSpring.stiffness,
         ),
         closeMotion: RawMotion.spring(
           dampingRatio: _fallDamping,
           stiffness: _fallStiffness(ms),
         ),
       );

  @override
  bool get semanticsDismissible => false;
}

// How far a panel on the screen's bottom is painted on under it, its rim and its
// shadow there out of sight.
const double _extendBelow = 16;

/// Closes a sheet narrower than the window when the page beside it is pressed.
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
      // The route sets a dialog in the middle by its own height.
      heightFactor: RawBottomSheetRoute.isDialogOf(context) ? 1 : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: () {},
        child: child,
      ),
    ),
  );
}

// The grip: a short slot pressed into a panel's top. The whole panel drags (the
// route's); its close bead closes it for keys and screen readers.
class _Grip extends StatelessWidget {
  const _Grip();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      top: GlossSpacing.small,
      bottom: GlossSpacing.tight,
    ),
    child: Center(
      child: SizedBox(
        width: 40,
        height: 6,
        child: GlossSurface(
          decoration: GlossSurfaceDecoration.well(
            GlossTheme.of(context).colors,
          ),
        ),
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
  });

  final Widget? title;
  final WidgetBuilder builder;
  final WidgetBuilder? footer;

  // The route's: a drag on the words at their top moves the sheet.
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final size = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    final dialog = RawBottomSheetRoute.isDialogOf(context);
    final framed = size.width >= 600;
    // Edge to edge on a phone, the sheet's words stand on the page margin;
    // framed, inset by the panel's own.
    final side = framed
        ? GlossSpacing.large
        : GlossSpacing.pageMargin(size.width);
    final words = RawWidgetsLocalizations.of(context);
    final panel = RawScrollingBody(
      controller: scrollController,
      minChildHeight: glossFieldRoom(context),
      top: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (dialog)
            const SizedBox(height: GlossSpacing.small)
          else
            const _Grip(),
          SizedBox(
            height: 52,
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(start: side),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Semantics(
                        header: true,
                        child: glossContent(
                          title ?? const Text(''),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.title,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    end: framed ? GlossSpacing.regular : side,
                  ),
                  child: GlossIconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    tooltip: words.closeButtonLabel,
                    icon: const GlossRoleIcon(LucideIcons.x, size: 18),
                    style: const GlossStyle(
                      fixedSize: WidgetStatePropertyAll(Size(32, 32)),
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
                GlossSpacing.small,
                side,
                GlossSpacing.large + (framed ? 0 : pad.bottom),
              ),
              child: Builder(builder: footer!),
            )
          : null,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          side,
          GlossSpacing.small,
          side,
          footer != null
              ? GlossSpacing.regular
              : GlossSpacing.large + (framed ? 0 : pad.bottom),
        ),
        child: DefaultTextStyle.merge(
          style: theme.textTheme.body,
          child: Builder(builder: builder),
        ),
      ),
    );
    // A phone's panel runs off the screen's bottom, round at its top corners
    // only.
    final sheet = GlossSurface(
      decoration: framed
          ? _panel(theme)
          : _panel(theme).copyWith(
              corners: BorderRadius.vertical(
                top: Radius.circular(glossCorner(theme, RawCorner.extraLarge)),
              ),
            ),
      extendBelow: framed ? 0 : _extendBelow,
      child: GlossGroundScope(ground: GlossGround.glaze, child: panel),
    );
    // The route names it for a screen reader (its title).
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
                GlossSpacing.large,
                0,
                GlossSpacing.large,
                GlossSpacing.large,
              )
            : EdgeInsets.zero,
        child: sheet,
      ),
    );
  }
}

/// A page for a router that opens as a sheet: from the bottom on a phone, in
/// the middle and 560 wide in a window at least [dialogFrom] wide. It is 88% of
/// the screen tall, or as tall as its content with [drawer]; [fullScreen] shows
/// a whole page. Return it from a go_router route's `pageBuilder` with
/// `state.pageKey`.
///
/// ```dart
/// GlossSheetPage<void>(key: state.pageKey, child: const AddRecipePage())
/// ```
class GlossSheetPage<T> extends Page<T> {
  /// A sheet of [child].
  const GlossSheetPage({
    required this.child,
    this.drawer = false,
    this.fullScreen = false,
    this.dialogFrom = 600,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  });

  /// The sheet's content, usually a `GlossScreen`.
  final Widget child;

  /// Whether it is as tall as its content.
  final bool drawer;

  /// Whether it covers the whole screen.
  final bool fullScreen;

  /// The window width from which it opens in the middle; null always opens it
  /// from the bottom.
  final double? dialogFrom;

  @override
  Route<T> createRoute(BuildContext context) {
    final theme = GlossTheme.of(context);
    // The page as it stands now: a router that updates the page in place
    // hands the route the new one.
    Widget current(BuildContext context) {
      final page = ModalRoute.of(context)?.settings;
      return page is GlossSheetPage ? page.child : child;
    }

    final dressed = glossRouteTheme(context, rootNavigator: false);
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
              color: GlossTheme.of(context).colors.page,
              child: current(context),
            ),
          ),
        ),
        transitionsBuilder: (context, animation, _, child) => _Arrive(
          animation: animation,
          from: const Offset(0, 1),
          child: child,
        ),
      );
    }
    // A drawer stands at its content's height; a sheet rests at 88% of
    // the screen, its screen scrolling in it.
    return _SheetRoute<T>(
      motion: theme.motion,
      settings: this,
      barrierLabel: RawWidgetsLocalizations.of(context)
          .modalBarrierDismissLabel,
      barrierBuilder: _scrim(theme.colors.scrim, 300),
      snapSizes: drawer ? null : const [0.88],
      dialogFrom: dialogFrom,
      // Clear of a phone's status bar, however tall its content.
      useSafeArea: drawer,
      ms: 300,
      builder: (context, details) => scoped(
        _Fade(
          sheet: details,
          ms: 300,
          child: _TapBeside(
            close: details.close,
            child: _PageSheet(
              drawer: drawer,
              child: Builder(builder: current),
            ),
          ),
        ),
      ),
    );
  }
}

// A [GlossSheetPage] that is raised as a whole page.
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

/// The panel of a [GlossSheetPage].
class _PageSheet extends StatelessWidget {
  const _PageSheet({required this.drawer, required this.child});

  final bool drawer;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final size = MediaQuery.sizeOf(context);
    final dialog = RawBottomSheetRoute.isDialogOf(context);
    final framed = dialog || size.width >= GlossMetrics.railBreakpoint;
    final panel = Column(
      mainAxisSize: drawer ? MainAxisSize.min : MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!dialog) const _Grip(),
        if (drawer) Flexible(child: child) else Expanded(child: child),
      ],
    );
    // A phone's panel runs off the screen's bottom, round at its top corners
    // only.
    final sheet = GlossSurface(
      decoration: framed
          ? _panel(theme)
          : _panel(theme).copyWith(
              corners: BorderRadius.vertical(
                top: Radius.circular(glossCorner(theme, RawCorner.extraLarge)),
              ),
            ),
      extendBelow: framed ? 0 : _extendBelow,
      child: GlossGroundScope(ground: GlossGround.glaze, child: panel),
    );
    final body = ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: framed ? 560 : double.infinity,
        maxHeight: size.height * 0.88,
      ),
      child: Padding(
        // Framed at the window's foot it keeps clear of its edges; round a
        // dialog the route leaves the room.
        padding: framed && !dialog
            ? const EdgeInsets.fromLTRB(
                GlossSpacing.large,
                0,
                GlossSpacing.large,
                GlossSpacing.large,
              )
            : EdgeInsets.zero,
        child: sheet,
      ),
    );
    return body;
  }
}

/// Shows a sheet with [builder]'s content at the side, as tall as the page,
/// with its [title] and a close button. Dragging it to its [edge], pressing
/// outside it or Escape closes it.
///
/// ```dart
/// showGlossSideSheet<void>(context: context, title: Text('Filters'), builder: (context) => const Text('Vegetarian'))
/// ```
Future<T?> showGlossSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  WidgetBuilder? footerBuilder,
  RawSheetEdge edge = RawSheetEdge.end,
  double width = 380,
}) {
  final theme = GlossTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  // Over the whole window (a sidebar included), as a sheet and a dialog are.
  final dressed = glossRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    _SideSheetRoute<T>(
      edge: edge,
      width: width,
      barrierBuilder: _scrim(theme.colors.scrim, 340),
      barrierLabel: words.modalBarrierDismissLabel,
      semanticLabel: title == null ? null : glossLabelText(title),
      // The scrim follows the closing panel over 340 ms.
      motion: theme.motion.panelSpring,
      closeMotion: RawMotion.spring(
        dampingRatio: _fallDamping,
        stiffness: _fallStiffness(340),
      ),
      builder: (context, sheet) => dressed(
        _SidePanel(
          info: sheet,
          title: title,
          builder: builder,
          footer: footerBuilder,
        ),
      ),
    ),
  );
}

/// The route of a side sheet. A screen reader closes it with its button or
/// Escape, so what covers the page isn't read.
class _SideSheetRoute<T> extends RawSideSheetRoute<T> {
  _SideSheetRoute({
    required super.builder,
    super.edge,
    super.width,
    super.barrierBuilder,
    super.barrierLabel,
    super.semanticLabel,
    super.motion,
    super.closeMotion,
  });

  @override
  bool get semanticsDismissible => false;
}

class _SidePanel extends StatelessWidget {
  const _SidePanel({
    required this.info,
    required this.title,
    required this.builder,
    required this.footer,
  });

  final RawSideSheetDetails info;
  final Widget? title;
  final WidgetBuilder builder;
  final WidgetBuilder? footer;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final pad = MediaQuery.paddingOf(context);
    // It runs the window's whole height, so its corners are square: a
    // rounded one would show the window's own top bar through it.
    final face = _panel(theme).copyWith(corners: BorderRadius.zero);
    return GlossSurface(
      decoration: face,
      child: GlossGroundScope(
        ground: GlossGround.glaze,
        child: Padding(
          padding: EdgeInsets.only(top: pad.top, bottom: pad.bottom),
          child: RawScrollingBody(
            minChildHeight: glossFieldRoom(context),
            expand: true,
            top: SizedBox(
              height: 64,
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: GlossSpacing.large,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Semantics(
                          header: true,
                          child: glossContent(
                            title ?? const Text(''),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.title,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: GlossSpacing.regular,
                    ),
                    child: GlossIconButton(
                      onPressed: info.close,
                      tooltip: words.closeButtonLabel,
                      icon: const GlossRoleIcon(LucideIcons.x, size: 18),
                      style: const GlossStyle(
                        fixedSize: WidgetStatePropertyAll(Size(32, 32)),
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
                      GlossSpacing.large,
                      GlossSpacing.small,
                      GlossSpacing.large,
                      GlossSpacing.large,
                    ),
                    child: Builder(builder: footer!),
                  ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                GlossSpacing.large,
                GlossSpacing.tight,
                GlossSpacing.large,
                GlossSpacing.large,
              ),
              child: DefaultTextStyle.merge(
                style: theme.textTheme.body,
                child: Builder(builder: builder),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A button in an action sheet.
@immutable
class GlossSheetAction<T> {
  /// A button [label] that closes the sheet with [value].
  const GlossSheetAction({
    required this.label,
    this.semanticLabel,
    required this.value,
    this.icon,
    this.isDestructiveAction = false,
    this.enabled = true,
  });

  /// Its text.
  final Widget label;

  /// The name for a screen reader, where the label isn't text.
  final String? semanticLabel;

  /// The name that is read aloud, and that typing finds.
  String get spokenLabel => semanticLabel ?? glossLabelText(label);

  /// What the sheet returns when it is pressed.
  final T value;

  /// An icon; an [Icon] takes the button's size and colour.
  final Widget? icon;

  /// Whether it destroys something, which makes its text red.
  final bool isDestructiveAction;

  /// Whether it can be used.
  final bool enabled;
}

/// Shows a list of actions with a cancel button: from the bottom on a phone, in
/// the middle in a window at least [dialogFrom] wide. Returns the value of the
/// one pressed, or null.
///
/// ```dart
/// showGlossActionSheet<String>(context: context, title: Text('Lemon risotto'), actions: const [GlossSheetAction(label: Text('Add to week'), value: 'add'), GlossSheetAction(label: Text('Delete'), value: 'delete', isDestructiveAction: true)])
/// ```
Future<T?> showGlossActionSheet<T>({
  required BuildContext context,
  required List<GlossSheetAction<T>> actions,
  Widget? title,
  Widget? message,
  Widget? cancelLabel,
  double? dialogFrom = 600,
}) {
  final theme = GlossTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  final dressed = glossRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    _SheetRoute<T>(
      dialogFrom: dialogFrom,
      motion: theme.motion,
      barrierLabel: words.modalBarrierDismissLabel,
      barrierBuilder: _scrim(theme.colors.scrim, 340),
      semanticLabel: title == null ? null : glossLabelText(title),
      // Clear of a phone's status bar.
      useSafeArea: true,
      ms: 340,
      builder: (context, details) => dressed(
        _Fade(
          sheet: details,
          ms: 340,
          child: _TapBeside(
            close: details.close,
            child: _ActionSheet<T>(
              title: title,
              message: message,
              actions: actions,
              cancelLabel: cancelLabel ?? Text(words.cancelButtonLabel),
              scrollController: details.scrollController,
            ),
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

  final Widget? title;
  final Widget? message;
  final List<GlossSheetAction<T>> actions;
  final Widget cancelLabel;

  // The route's: a drag on the keys at their top moves the sheet.
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final size = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    final navigator = Navigator.of(context);
    final dialog = RawBottomSheetRoute.isDialogOf(context);
    final framed = dialog || size.width >= 600;
    final named = title != null || message != null;
    final panel = framed
        ? _panel(theme)
        : _panel(theme).copyWith(
            corners: BorderRadius.vertical(
              top: Radius.circular(glossCorner(theme, RawCorner.extraLarge)),
            ),
          );
    final cancel = GlossButton.text(
      child: cancelLabel,
      onPressed: () => navigator.pop(),
    );
    // More keys than fit scroll under the title, to the panel's edge.
    final keys = ClipRRect(
      borderRadius: panel.corners ?? BorderRadius.circular(panel.radius ?? 0),
      child: RawScrollingBody(
        controller: scrollController,
        minChildHeight: glossFieldRoom(context),
        top: framed && !named
            ? null
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!framed) const _Grip(),
                  if (named)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        GlossSpacing.regular,
                        framed ? GlossSpacing.regular : GlossSpacing.small,
                        GlossSpacing.regular,
                        GlossSpacing.small,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (title != null)
                            Semantics(
                              header: true,
                              child: glossContent(
                                title!,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.label.copyWith(
                                  color: c.textSecondary,
                                ),
                              ),
                            ),
                          if (message != null) ...[
                            const SizedBox(height: GlossSpacing.tight),
                            glossContent(
                              message!,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.secondary,
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
        bottom: framed
            ? null
            : Padding(
                padding: EdgeInsets.fromLTRB(
                  GlossSpacing.regular,
                  0,
                  GlossSpacing.regular,
                  GlossSpacing.small + pad.bottom,
                ),
                child: cancel,
              ),
        child: Padding(
          // The rest of the gap to the title scrolls: there the first key's
          // shadow falls.
          padding: EdgeInsets.fromLTRB(
            GlossSpacing.regular,
            GlossSpacing.regular - (named ? GlossSpacing.small : 0),
            GlossSpacing.regular,
            framed ? GlossSpacing.regular : GlossSpacing.small,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, a) in actions.indexed) ...[
                if (i > 0) const SizedBox(height: GlossSpacing.small),
                GlossButton(
                  icon: a.icon,
                  isDestructiveAction: a.isDestructiveAction,
                  onPressed: a.enabled ? () => navigator.pop<T>(a.value) : null,
                  child: a.label,
                ),
              ],
            ],
          ),
        ),
      ),
    );
    // The route names it for a screen reader (its title).
    return Semantics(
      explicitChildNodes: true,
      child: framed
          ? ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Padding(
                // Room at the window's bottom; round a dialog the route leaves
                // it.
                padding: dialog
                    ? EdgeInsets.zero
                    : EdgeInsets.fromLTRB(
                        GlossSpacing.small,
                        0,
                        GlossSpacing.small,
                        GlossSpacing.small + pad.bottom,
                      ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Flexible(
                      child: GlossSurface(
                        decoration: panel,
                        child: GlossGroundScope(
                          ground: GlossGround.glaze,
                          child: keys,
                        ),
                      ),
                    ),
                    const SizedBox(height: GlossSpacing.small),
                    GlossSurface(
                      decoration: panel,
                      child: GlossGroundScope(
                        ground: GlossGround.glaze,
                        child: Padding(
                          padding: const EdgeInsets.all(GlossSpacing.small),
                          child: cancel,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          // A phone's: one panel that runs off the screen's bottom.
          : GlossSurface(
              decoration: panel,
              extendBelow: _extendBelow,
              child: GlossGroundScope(ground: GlossGround.glaze, child: keys),
            ),
    );
  }
}

// [words] at their nearest tone, their hue kept, that reads at 4.5:1 on the
// light where words stand on [face] (from its crown's fall to its middle): in
// dark mode a coloured word on the moonlit pearl. Words that read are kept.
Color _readableOn(GlossSurfaceDecoration face, Color words) =>
    words == const GlossColors.dark().jadeText
    ? const Color(0xff7ff8c7)
    : words;

/// Shows toasts. Put it once under [GlossTheme] and above the navigator, then
/// call [showGlossToast]. [GlossApp] includes it.
///
/// ```dart
/// GlossToaster(child: child)
/// ```
class GlossToaster extends StatelessWidget {
  /// Toasts over [child].
  const GlossToaster({super.key, required this.child});

  /// The app.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawToaster(
    motion: RawMotion.spring(
      dampingRatio: GlossTheme.of(context).motion.panelSpring.dampingRatio,
      stiffness: GlossTheme.of(context).motion.panelSpring.stiffness,
    ),
    constraints: const BoxConstraints(maxWidth: 480),
    padding: const EdgeInsets.fromLTRB(
      GlossSpacing.regular,
      GlossSpacing.regular,
      GlossSpacing.regular,
      GlossSpacing.large,
    ),
    gap: GlossSpacing.medium,
    toastBuilder: (context, details) => _Toast(details),
    child: child,
  );
}

class _Toast extends StatelessWidget {
  const _Toast(this.details);

  final RawToastDetails details;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final t = details.toast;
    final words = RawWidgetsLocalizations.of(context);
    final opacity = details.animation.drive(
      Animatable<double>.fromCallback((v) => v.clamp(0.0, 1.0)),
    );
    final layered = RawStyleOf([theme.toastStyle], const {});
    var face =
        GlossSurfaceDecoration.pearl(
          c,
          radius: math.min(26, theme.shapeScheme.corners.fullMaxRadius ?? 26),
        ).copyWith(
          lens: c.brightness == Brightness.light ? 0.55 : 0.2,
          focus: glossFocusOf(c, focused: details.focused),
        );
    if (layered.backgroundColor != null) {
      face = face.glazed(layered.backgroundColor!);
    }
    if (layered.sideColor != null) {
      face = face.copyWith(edge: layered.sideColor);
    }
    return FadeTransition(
      opacity: opacity,
      child: AnimatedBuilder(
        animation: details.animation,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, (1 - details.animation.value) * 16),
          child: child,
        ),
        child: Semantics(
          liveRegion: true,
          container: true,
          child: GlossGlazePointerSurface(
            enabled: true,
            decoration: face,
            child: GlossGroundScope(
              ground: GlossGround.glaze,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: Padding(
                  padding:
                      layered.padding(Directionality.of(context)) ??
                      const EdgeInsetsDirectional.only(
                        start: GlossSpacing.large - 4,
                        end: GlossSpacing.small - 2,
                      ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: GlossSpacing.medium,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (t.title != null)
                                glossContent(
                                  t.titleWidget ?? Text(t.title!),
                                  style: theme.textTheme.label,
                                ),
                              Text(
                                t.message,
                                style: theme.textTheme.body.copyWith(
                                  fontSize: 15,
                                  height: 20 / 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (t.actionLabel != null &&
                          details.runAction != null) ...[
                        const SizedBox(width: GlossSpacing.regular),
                        GlossButton.text(
                          onPressed: details.runAction,
                          // Jade on the pearl, as light as it must be in
                          // dark mode to read there.
                          style: GlossStyle(
                            foregroundColor: WidgetStatePropertyAll(
                              _readableOn(face, c.jadeText),
                            ),
                            // The size of the words it answers.
                            textStyle: const WidgetStatePropertyAll(
                              TextStyle(
                                fontSize: 15,
                                height: 20 / 15,
                                leadingDistribution:
                                    TextLeadingDistribution.even,
                              ),
                            ),
                          ),
                          child: t.actionWidget ?? Text(t.actionLabel!),
                        ),
                        const SizedBox(width: GlossSpacing.tight),
                      ],
                      GlossIconButton.plain(
                        onPressed: details.dismiss,
                        tooltip: words.closeButtonLabel,
                        icon: const GlossRoleIcon(LucideIcons.x, size: 18),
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
}

/// Shows [message] at the bottom of the screen for [duration], with an optional
/// button [actionLabel] that calls [onAction]. It stays four seconds by
/// default, ten with a button.
///
/// ```dart
/// showGlossToast(context, Text('Added to Thursday'), actionLabel: Text('Undo'))
/// ```
RawToastController showGlossToast(
  BuildContext context,
  Widget message, {
  Widget? title,
  Widget? actionLabel,
  VoidCallback? onAction,
  Duration? duration,
}) {
  final floor = Duration(seconds: actionLabel == null ? 4 : 10);
  return RawToaster.of(context).show(
    RawToast(
      message: glossLabelText(message),
      messageWidget: message,
      title: title == null ? null : glossLabelText(title),
      titleWidget: title,
      actionLabel: actionLabel == null ? null : glossLabelText(actionLabel),
      actionWidget: actionLabel,
      onAction: onAction,
      duration: duration ?? floor,
    ),
  );
}
