/// What Lacquer lays over a page: a dialog (a Deco panel, its corners
/// stepped, its ornament in its border, the page dimmed under it), a sheet
/// (a panel rising from the screen's foot, its top corners stepped, a
/// strung grip) and a toast (a lacquer slip with a brass border at the foot).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'border.dart';
import 'corners.dart';
import 'paint.dart';
import 'spring_value.dart';
import 'ornaments.dart';
import 'plate.dart';
import 'theme.dart';
import 'ground.dart';

/// A Deco panel: raised lacquer, its corners stepped twice alike on all
/// four (the top two only, without [foot]), its border the theme's
/// [LacquerFrame]. Nothing rises above its edge. The panel a dialog and a
/// sheet stand on.
///
/// ```dart
/// LacquerPanel(child: content)
/// ```
class LacquerPanel extends StatelessWidget {
  /// A panel round [child].
  const LacquerPanel({
    super.key,
    required this.child,
    this.foot = true,
    this.color,
    this.style,
  });

  /// What it holds.
  final Widget child;

  /// Whether its foot is stepped (false: a sheet meeting the screen's edge).
  final bool foot;

  /// Its lacquer, over the style's `fill` and the theme's raised lacquer.
  final Color? color;

  /// Overrides, over [LacquerThemeData.panelStyle]: `fill` (under [color]),
  /// `edge` (the frame's brass), `side` (a border round the outline, its own
  /// width), `shape` (any outline: the frame's two strings follow one that
  /// is not a [LacquerDecoBorder]), `borderRadius` or `corners` (each
  /// corner's cut, cut as [LacquerOrnament.step] says) and `shadows` (its
  /// depth; an empty list, none).
  ///
  /// Also `depth` its shadow (1 the design, 0 none), and the frame's own
  /// slots ([LacquerFrameSlots]: its band, pitch, corner mount and
  /// structure). A corner mount needs room inside: a dialog and a sheet
  /// make it; content of an app's own keeps
  /// clear of the corners (40 or so for a palmette).
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `depth`, `shadows` and the frame's slots.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.panelStyle], const {});
    final dir = Directionality.of(context);
    final outline = lacquerOutline(
      theme,
      RawCorner.large,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
      foot: foot,
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: outline.copyWith(side: BorderSide.none),
        shadows: lacquerShadows(layered, [
          BoxShadow(
            color: const Color(
              0xFF000000,
            ).withValues(alpha: c.brightness == Brightness.dark ? 0.6 : 0.18),
            blurRadius: 32,
            offset: const Offset(0, 14),
          ),
        ]),
      ),
      child: CustomPaint(
        painter: _PanelPainter(
          colors: c,
          outline: outline,
          fill: color ?? layered.backgroundColor ?? c.raised,
          edge: layered.sideColor,
          side: layered.side,
          stroke: theme.stroke,
          frame: LacquerFrameChoice.of(theme.ornament, layered),
          direction: dir,
        ),
        child: ClipPath(
          clipper: _OutlineClip(outline, dir),
          child: LacquerGroundScope(ground: LacquerGround.framed, child: child),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('foot', value: foot, ifFalse: 'square foot'))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

// The panel's part of a dialog's or a sheet's style: its frame as
// [frame] (the part's slots over the theme's, less a mount it has no room
// for).
LacquerStyle _panelOf(RawStyleOf layered, LacquerFrameChoice frame) {
  WidgetStateProperty<T>? all<T>(T? value) =>
      value == null ? null : WidgetStatePropertyAll<T>(value);
  return LacquerStyle(
    backgroundColor: all(layered.backgroundColor),
    sideColor: all(layered.sideColor),
    side: all(layered.side),
    shape: all(layered.shape),
    borderRadius: all(layered.borderRadius),
    corners: all(layered.corners),
    shadows: all(layered.shadows),
    slots: frame.slots,
  );
}

// A panel's frame for [layered] and the room its content keeps by
// [padding] (its own when null): the frame, and the padding grown to clear
// a corner mount; with less padding given than the mount needs, no mount.
(LacquerFrameChoice, EdgeInsets) _panelFrame(
  BuildContext context,
  RawStyleOf layered,
  EdgeInsetsGeometry? given,
  EdgeInsets own, {
  bool foot = true,
}) {
  final theme = LacquerTheme.of(context);
  final dir = Directionality.of(context);
  final frame = LacquerFrameChoice.of(theme.ornament, layered);
  final (cut, step) = lacquerOutlineCut(
    lacquerOutline(
      theme,
      RawCorner.large,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
      foot: foot,
    ),
    dir,
  );
  final room = LacquerFrameMetrics.mountRoom(frame.mount, cut, step);
  final pad = given?.resolve(dir);
  if (pad != null) {
    final least = [
      pad.left,
      pad.top,
      pad.right,
      if (foot) pad.bottom,
    ].reduce((a, b) => a < b ? a : b);
    return (least < room ? frame.unmounted : frame, pad);
  }
  return (
    frame,
    EdgeInsets.fromLTRB(
      own.left < room ? room : own.left,
      own.top < room ? room : own.top,
      own.right < room ? room : own.right,
      !foot || own.bottom >= room ? own.bottom : room,
    ),
  );
}

class _OutlineClip extends CustomClipper<Path> {
  const _OutlineClip(this.outline, this.direction);

  final OutlinedBorder outline;
  final TextDirection direction;

  @override
  Path getClip(Size size) =>
      outline.getOuterPath(Offset.zero & size, textDirection: direction);

  @override
  bool shouldReclip(_OutlineClip old) =>
      old.outline != outline || old.direction != direction;
}

class _PanelPainter extends CustomPainter {
  const _PanelPainter({
    required this.colors,
    required this.outline,
    required this.fill,
    required this.edge,
    required this.side,
    required this.stroke,
    required this.frame,
    required this.direction,
  });

  final LacquerColors colors;
  final OutlinedBorder outline;
  final Color fill;
  final Color? edge;
  final BorderSide? side;
  final double stroke;
  final LacquerFrameChoice frame;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final rect = Offset.zero & size;
    final face = outline.getOuterPath(rect, textDirection: direction);
    canvas.drawPath(face, Paint()..color = fill);
    canvas.drawPath(
      face,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.sheen, c.sheen.withValues(alpha: 0)],
          stops: const [0, 0.36],
        ).createShader(rect),
    );
    lacquerPaintOutlineFrame(
      canvas,
      rect,
      outline,
      c,
      frame.frame,
      fill: fill,
      edge: edge,
      stroke: stroke,
      side: side,
      direction: direction,
      pitch: frame.pitch,
      mount: frame.mount,
      structure: frame.structure,
    );
  }

  @override
  bool shouldRepaint(_PanelPainter old) =>
      old.frame != frame ||
      old.colors != colors ||
      old.outline != outline ||
      old.fill != fill ||
      old.edge != edge ||
      old.side != side ||
      old.stroke != stroke ||
      old.direction != direction;
}

/// A dialog: a Deco panel, its corners stepped, its ornament in its
/// border (the theme's [LacquerFrame]), its [title] in
/// Marcellus, its [content] and its [actions] at the foot.
/// Below 600 wide the actions share the row. Wider, they stand centred under
/// a centred title and text (the default [alignment]), the panel
/// symmetric; with the text at the start or the end they stand at the
/// row's end. When they do not fit they stack, the main one on top (ui_core's
/// `RawActionBar`). When it confirms a loss, its last action is
/// `LacquerButton.primary(isDestructiveAction: true)`.
///
/// ```dart
/// showLacquerDialog(context: context, builder: (context) => LacquerDialog(title: const Text('Remove this book?'), actions: [LacquerButton(onPressed: keep, child: const Text('Keep')), LacquerButton.primary(isDestructiveAction: true, onPressed: remove, child: const Text('Remove'))]))
/// ```
class LacquerDialog extends StatelessWidget {
  /// A dialog.
  const LacquerDialog({
    super.key,
    this.title,
    this.content,
    this.actions = const [],
    this.alignment = Alignment.center,
    this.style,
  });

  /// Its question or name.
  final Widget? title;

  /// What it says. It takes the space the title and the actions leave in
  /// the window: put a long one in a `SingleChildScrollView` and it scrolls
  /// inside the panel.
  final Widget? content;

  /// Its buttons, the main one last.
  final List<Widget> actions;

  /// Where its title and text stands: centred (a formal dialog, the
  /// default), its actions centred under them from 600 wide; at the start
  /// (`AlignmentDirectional.centerStart`) or the end, the actions at the end.
  /// Only the horizontal part counts. The ornament is in its border either
  /// way.
  final AlignmentGeometry alignment;

  /// Overrides, over [LacquerThemeData.dialogStyle]: fill the panel,
  /// padding the space inside it, text style the title.
  ///
  /// Also `depth` its shadow (1 the design, 0 none); and `fixedSize`,
  /// `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `depth`
  /// and `shadows`.
  final LacquerStyle? style;

  /// The widest a dialog stands.
  static const double maxWidth = 440;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.dialogStyle], const {});
    final (frame, room) = _panelFrame(
      context,
      layered,
      layered.padding(Directionality.of(context)),
      const EdgeInsets.fromLTRB(28, 32, 28, 24),
    );
    final narrow = MediaQuery.widthOf(context) < 600;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // How far toward the end the words stand: -1 the start, 0 the middle.
    final x = switch (alignment) {
      AlignmentDirectional(:final start) => start,
      Alignment(:final x) => rtl ? -x : x,
      _ => alignment.resolve(Directionality.of(context)).x * (rtl ? -1 : 1),
    };
    final crown = x == 0;
    final align = crown
        ? TextAlign.center
        : x < 0
        ? TextAlign.start
        : TextAlign.end;
    return ConstrainedBox(
      constraints: lacquerConstraints(layered, maxWidth: maxWidth),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        namesRoute: title == null ? true : null,
        label: title == null
            ? RawWidgetsLocalizations.of(context).dialogLabel
            : null,
        child: LacquerPanel(
          style: _panelOf(layered, frame),
          child: Padding(
            padding: room,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title != null)
                  Semantics(
                    header: true,
                    namesRoute: true,
                    child: lacquerText(
                      title!,
                      textAlign: align,
                      style: theme.textTheme.title.merge(layered.textStyle),
                    ),
                  ),
                if (content != null) ...[
                  if (title != null)
                    const SizedBox(height: LacquerSpacing.medium),
                  // The words take the room the title and the actions leave,
                  // so a long one in a scroll view scrolls inside the panel.
                  Flexible(
                    child: DefaultTextStyle.merge(
                      style: theme.textTheme.body.copyWith(color: c.textMuted),
                      textAlign: align,
                      child: content!,
                    ),
                  ),
                ],
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: LacquerSpacing.large),
                  RawActionBar(
                    spacing: LacquerSpacing.small,
                    overflowSpacing: LacquerSpacing.small,
                    // Centred under a crowned dialog's centred title (a
                    // Deco panel is symmetric); at the end under words that
                    // start at the start.
                    alignment: crown
                        ? MainAxisAlignment.center
                        : MainAxisAlignment.end,
                    expanded: narrow,
                    children: actions,
                  ),
                ],
              ],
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
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: Alignment.center,
        ),
      )
      ..add(IntProperty('actions', actions.length));
  }
}

/// Lays [builder]'s dialog over the page on the app's root navigator: the
/// page dims, the panel rises the last few pixels into place, and Escape
/// or a tap on the dim (unless [barrierDismissible] is false) closes it.
/// [isAlert] marks it an alert for a screen reader.
///
/// ```dart
/// showLacquerDialog<bool>(context: context, builder: (context) => const LacquerDialog(title: Text('Remove this book?')))
/// ```
Future<T?> showLacquerDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool? barrierDismissible,
  bool isAlert = false,
}) {
  final theme = LacquerTheme.of(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      motion: RawMotion.spring(
        dampingRatio: LacquerMotion.of(context).panelSpring.dampingRatio,
        stiffness: LacquerMotion.of(context).panelSpring.stiffness,
      ),
      isAlert: isAlert,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      builder: (context, details) => LacquerTheme(
        data: theme,
        child: _ClearOfKeyboard(
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(LacquerSpacing.large),
                child: _Rise(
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

class _ClearOfKeyboard extends StatelessWidget {
  const _ClearOfKeyboard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: MediaQuery.removeViewInsets(
      context: context,
      removeBottom: true,
      child: child,
    ),
  );
}

// The panel rises 10 px into place on the route's spring, opaque within
// its first third. Under Reduce Motion the route fades it.
class _Rise extends StatelessWidget {
  const _Rise({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    child: child,
    builder: (context, child) {
      final t = animation.value;
      return Opacity(
        opacity: (t / 0.3).clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, 10 * (1 - t)),
          child: child,
        ),
      );
    },
  );
}

class _SheetScroll extends InheritedWidget {
  const _SheetScroll({required this.controller, required super.child});

  final ScrollController controller;

  static ScrollController? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SheetScroll>()?.controller;

  @override
  bool updateShouldNotify(_SheetScroll old) => controller != old.controller;
}

class _AtTheFoot extends StatelessWidget {
  const _AtTheFoot({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    excludeFromSemantics: true,
    onTap: onTap,
    child: Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: onTap == null ? null : () {},
        child: child,
      ),
    ),
  );
}

/// A sheet: a Deco panel rising from the screen's foot, a strung grip at
/// its top (pressed, or Down on it, closes the sheet), a [title], a
/// close button, its [child] scrolling, and [footer] buttons sharing its
/// foot.
///
/// [showLacquerBottomSheet] raises one round its content.
///
/// ```dart
/// LacquerSheet(title: const Text('Move to shelf'), onClose: close, child: shelves)
/// ```
class LacquerSheet extends StatelessWidget {
  /// A sheet.
  const LacquerSheet({
    super.key,
    required this.child,
    this.title,
    this.onClose,
    this.footer = const [],
    this.style,
  });

  /// What it holds.
  final Widget child;

  /// Its name.
  final Widget? title;

  /// Called by its close button; shows one when given.
  final VoidCallback? onClose;

  /// Buttons at its foot, sharing the row.
  final List<Widget> footer;

  /// Overrides, over [LacquerThemeData.sheetStyle] and then
  /// [LacquerThemeData.dialogStyle]: `fill`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners` and `shadows` go to its panel
  /// ([LacquerPanel.style]); `textStyle` sets its title.
  ///
  /// Also `depth` its shadow (1 the design, 0 none); and `fixedSize`,
  /// `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `depth`
  /// and `shadows`.
  final LacquerStyle? style;

  /// The widest a sheet stands.
  static const double maxWidth = 560;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([
      style,
      theme.sheetStyle,
      theme.dialogStyle,
    ], const {});
    final media = MediaQuery.of(context);
    final words = RawWidgetsLocalizations.of(context);
    return ConstrainedBox(
      constraints: lacquerConstraints(
        layered,
        maxWidth: maxWidth,
        maxHeight: media.size.height * 0.9,
      ),
      child: Semantics(
        explicitChildNodes: true,
        child: LacquerPanel(
          foot: false,
          // Its top corners stand beside the grip, clear of the content
          // under it: a mount needs no more room.
          style: _panelOf(
            layered,
            LacquerFrameChoice.of(theme.ornament, layered),
          ),
          child: Padding(
            padding: EdgeInsets.only(bottom: media.padding.bottom),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: RawBottomSheetDragHandle(
                    builder: (context, states) => RawTapTargetPadding(
                      alignment: AlignmentDirectional.topCenter,
                      child: LacquerSpringValue(
                        value: states.contains(WidgetState.focused) ? 1 : 0,
                        spring: LacquerMotion.of(context).focusSpring,
                        spatial: false,
                        builder: (context, f, _) => CustomPaint(
                          size: const Size(72, 44),
                          painter: _GripPainter(c, f),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(28, 0, 16, 0),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: RawTapTargets.of(context).touch.height,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: title == null
                              ? const SizedBox()
                              : Semantics(
                                  header: true,
                                  child: lacquerText(
                                    title!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.title.merge(
                                      layered.textStyle,
                                    ),
                                  ),
                                ),
                        ),
                        if (onClose != null)
                          LacquerIconButton(
                            icon: lacquerGlyph(context, RawGlyph.close),
                            semanticLabel: words.closeButtonLabel,
                            onPressed: onClose,
                          ),
                      ],
                    ),
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    controller: _SheetScroll.of(context),
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        const EdgeInsets.fromLTRB(28, 12, 28, 24),
                    child: child,
                  ),
                ),
                if (footer.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(28, 0, 28, 24),
                    child: RawActionBar(
                      spacing: LacquerSpacing.small,
                      overflowSpacing: LacquerSpacing.small,
                      expanded: true,
                      children: footer,
                    ),
                  ),
              ],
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
      ..add(IntProperty('footer', footer.length));
  }
}

// The sheet's grip: a short double brass string with a pin at each end;
// keyboard focus inlays the end lines just beyond its pins.
class _GripPainter extends CustomPainter {
  const _GripPainter(this.colors, this.focus);

  final LacquerColors colors;
  final double focus;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final centre = Offset((size.width / 2).roundToDouble(), 18);
    final grip = Rect.fromCenter(center: centre, width: 36, height: 6);
    lacquerPaintEndLines(
      canvas,
      Rect.fromCenter(center: centre, width: 50, height: 16),
      c.accent,
      focus,
      inset: 0,
      reach: 1,
    );
    final line = Paint()..color = c.metal;
    canvas
      ..drawRect(
        Rect.fromLTWH(grip.left + 4, grip.top, grip.width - 8, 1.5),
        line,
      )
      ..drawRect(
        Rect.fromLTWH(grip.left + 4, grip.bottom - 1, grip.width - 8, 1),
        line,
      )
      ..drawCircle(Offset(grip.left + 1.5, centre.dy), 1.5, line)
      ..drawCircle(Offset(grip.right - 1.5, centre.dy), 1.5, line);
  }

  @override
  bool shouldRepaint(_GripPainter old) =>
      old.colors != colors || old.focus != focus;
}

// Raises [builder]'s sheet from the screen's foot on the app's root
// navigator: the page dims; a tap on the dim (unless [barrierDismissible]
// is false), Escape or a drag down closes it.
Future<T?> _showLacquerSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String? semanticLabel,
}) {
  final theme = LacquerTheme.of(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawBottomSheetRoute<T>(
      motion: RawMotion.spring(
        dampingRatio: LacquerMotion.of(context).panelSpring.dampingRatio,
        stiffness: LacquerMotion.of(context).panelSpring.stiffness,
      ),
      barrierColor: theme.colors.scrim,
      barrierDismissible: barrierDismissible,
      semanticLabel: semanticLabel,
      builder: (context, details) => LacquerTheme(
        data: theme,
        child: _SheetScroll(
          controller: details.scrollController,
          child: _AtTheFoot(
            onTap: barrierDismissible ? details.close : null,
            child: Builder(builder: builder),
          ),
        ),
      ),
    ),
  );
}

/// Raises a [LacquerSheet] round [builder]'s content from the screen's foot,
/// named [title], with a close button and [footer] buttons. On a phone and
/// a tablet the sheet rises on `RawBottomSheetRoute` and stands on the
/// scaffold's bar of places, which stays whole under it, or on the screen's
/// foot where there is none; a screen's footer is part of the page under
/// its barrier, and the sheet covers it. On a desk (a window 1024 wide and
/// more, whatever the width of the pane it is opened from) it is Lacquer's
/// dialog instead, the same title, content and buttons centred over the
/// page.
///
/// ```dart
/// showLacquerBottomSheet(context: context, title: const Text('Move to shelf'), builder: (context) => shelves)
/// ```
Future<T?> showLacquerBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> footer = const [],
  bool barrierDismissible = true,
}) {
  // The route stands over the whole window, on the root navigator: the
  // window's width decides, not the width of the pane [context] is in.
  final window = MediaQuery.sizeOf(
    Navigator.of(context, rootNavigator: true).context,
  );
  if (window.width >= lacquerDeskWidth) {
    return showLacquerDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (context) => LacquerDialog(
        title: title,
        alignment: AlignmentDirectional.centerStart,
        content: Builder(builder: builder),
        actions: footer.isNotEmpty
            ? footer
            : [
                LacquerButton.text(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Text(
                    RawWidgetsLocalizations.of(context).closeButtonLabel,
                  ),
                ),
              ],
      ),
    );
  }
  return _showLacquerSheet<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    semanticLabel: lacquerTextOf(title),
    builder: (context) => LacquerSheet(
      title: title,
      footer: footer,
      onClose: () => Navigator.of(context).maybePop(),
      child: Builder(builder: builder),
    ),
  );
}

/// The width from which a window is a desk: a bottom sheet shows as a
/// dialog there, and a scaffold's places stand in a side column.
const double lacquerDeskWidth = 1024;

/// Shows a Lacquer side sheet: a tall lacquer panel sliding in from the
/// window's [edge] (its end by default), strung with brass along its inner
/// edge, its [title] and a close button at its top, [builder]'s content
/// under them and [footer] buttons at its foot. A tap beside it, a drag
/// toward its edge, Escape and Android's back close it.
///
/// ```dart
/// showLacquerSideSheet<void>(
///   context: context,
///   title: const Text('Filters'),
///   builder: (context) => const Text('Every shelf'),
/// );
/// ```
Future<T?> showLacquerSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> footer = const [],
  RawSheetEdge edge = RawSheetEdge.end,
  double width = 400,
}) {
  final theme = LacquerTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
      motion: RawMotion.spring(
        dampingRatio: LacquerMotion.of(context).panelSpring.dampingRatio,
        stiffness: LacquerMotion.of(context).panelSpring.stiffness,
      ),
      edge: edge,
      width: width,
      barrierColor: theme.colors.scrim,
      barrierLabel: words.modalBarrierDismissLabel,
      semanticLabel: lacquerTextOf(title),
      builder: (context, details) => LacquerTheme(
        data: theme,
        child: _SidePanel(
          details: details,
          title: title,
          footer: footer,
          builder: builder,
        ),
      ),
    ),
  );
}

class _SidePanel extends StatelessWidget {
  const _SidePanel({
    required this.details,
    required this.title,
    required this.footer,
    required this.builder,
  });

  final RawSideSheetDetails details;
  final Widget? title;
  final List<Widget> footer;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final pad = MediaQuery.paddingOf(context);
    final layered = RawStyleOf([theme.sheetStyle], const {});
    final inner =
        layered.side ?? BorderSide(color: c.metal, width: theme.stroke);
    return Semantics(
      explicitChildNodes: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: layered.backgroundColor ?? c.raised,
          border: details.side == AxisDirection.left
              ? Border(right: inner)
              : Border(left: inner),
          boxShadow: lacquerShadows(layered, [
            BoxShadow(
              color: const Color(0xFF000000).withValues(alpha: 0.3),
              blurRadius: 18,
            ),
          ]),
        ),
        child: Padding(
          padding: EdgeInsets.only(top: pad.top, bottom: pad.bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: title == null
                          ? const SizedBox.shrink()
                          : Semantics(
                              header: true,
                              child: lacquerText(
                                title!,
                                style: theme.textTheme.title.copyWith(
                                  color: c.text,
                                ),
                              ),
                            ),
                    ),
                    LacquerIconButton(
                      onPressed: details.close,
                      semanticLabel: words.closeButtonLabel,
                      icon: lacquerGlyph(context, RawGlyph.close),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: theme.stroke,
                child: ColoredBox(color: c.line),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(LacquerSpacing.large),
                  child: DefaultTextStyle(
                    style: theme.textTheme.body.copyWith(color: c.text),
                    child: Builder(builder: builder),
                  ),
                ),
              ),
              if (footer.isNotEmpty) ...[
                SizedBox(
                  height: theme.stroke,
                  child: ColoredBox(color: c.line),
                ),
                Padding(
                  padding: const EdgeInsets.all(LacquerSpacing.regular),
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: LacquerSpacing.small,
                    runSpacing: LacquerSpacing.small,
                    children: footer,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// One choice of [showLacquerActionSheet].
@immutable
class LacquerSheetAction<T> {
  /// A choice named [label] that gives [value].
  const LacquerSheetAction({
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

  /// Its glyph, before the text.
  final Widget? icon;

  /// Whether it destroys something: its text in the danger red.
  final bool isDestructiveAction;

  /// Whether it can be chosen.
  final bool enabled;
}

/// Shows a Lacquer action sheet: a sheet rising from the screen's foot
/// with its [title] in tracked capitals, its [message], a button for each
/// action and Cancel under a hairline. Gives back the chosen action's
/// value, or null.
///
/// ```dart
/// showLacquerActionSheet<String>(
///   context: context,
///   title: const Text('Orlando'),
///   actions: const [
///     LacquerSheetAction(label: Text('Move to shelf'), value: 'move'),
///     LacquerSheetAction(label: Text('Remove'), value: 'remove', isDestructiveAction: true),
///   ],
/// );
/// ```
Future<T?> showLacquerActionSheet<T>({
  required BuildContext context,
  required List<LacquerSheetAction<T>> actions,
  Widget? title,
  Widget? message,
  String? cancelLabel,
}) {
  final words = RawWidgetsLocalizations.of(context);
  return _showLacquerSheet<T>(
    context: context,
    semanticLabel: lacquerTextOf(title),
    builder: (context) => _ActionSheet<T>(
      title: title,
      message: message,
      actions: actions,
      cancelLabel: cancelLabel ?? words.cancelButtonLabel,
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

  final Widget? title;
  final Widget? message;
  final List<LacquerSheetAction<T>> actions;
  final String cancelLabel;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final navigator = Navigator.of(context);
    final pad = MediaQuery.paddingOf(context);
    final layered = RawStyleOf([theme.sheetStyle], const {});
    final (frame, room) = _panelFrame(
      context,
      layered,
      null,
      const EdgeInsets.fromLTRB(24, 28, 24, 16),
      foot: false,
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: LacquerSheet.maxWidth),
      child: Semantics(
        explicitChildNodes: true,
        child: LacquerPanel(
          foot: false,
          style: _panelOf(layered, frame),
          child: Padding(
            padding: room.copyWith(bottom: room.bottom + pad.bottom),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title != null)
                  Semantics(
                    header: true,
                    child: lacquerText(
                      title!,
                      caps: true,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.label.copyWith(color: c.accent),
                    ),
                  ),
                if (message != null) ...[
                  const SizedBox(height: LacquerSpacing.small),
                  lacquerText(
                    message!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.secondary.copyWith(
                      color: c.textMuted,
                    ),
                  ),
                ],
                if (title != null || message != null)
                  const SizedBox(height: LacquerSpacing.large),
                for (final (i, a) in actions.indexed) ...[
                  if (i > 0) const SizedBox(height: LacquerSpacing.small),
                  LacquerButton(
                    icon: a.icon,
                    isDestructiveAction: a.isDestructiveAction,
                    onPressed: a.enabled
                        ? () => navigator.pop<T>(a.value)
                        : null,
                    child: a.label,
                  ),
                ],
                const SizedBox(height: LacquerSpacing.regular),
                SizedBox(
                  height: theme.stroke,
                  child: ColoredBox(color: c.line),
                ),
                const SizedBox(height: LacquerSpacing.small),
                LacquerButton.text(
                  onPressed: () => navigator.pop(),
                  child: Text(cancelLabel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows [showLacquerToast]'s toasts over [child]: install it once, under
/// [LacquerTheme] (`LacquerHost` does).
///
/// ```dart
/// LacquerToaster(child: app)
/// ```
class LacquerToaster extends StatelessWidget {
  /// A toaster over [child].
  const LacquerToaster({super.key, required this.child, this.style});

  /// The app.
  final Widget child;

  /// Overrides, over [LacquerThemeData.toastStyle]: fill the slip,
  /// foreground its text.
  ///
  /// Also `padding` the space inside it; `depth` its shadow (1 the design, 0
  /// none); and `fixedSize`, `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) => RawToaster(
    motion: RawMotion.spring(
      dampingRatio: LacquerMotion.of(context).panelSpring.dampingRatio,
      stiffness: LacquerMotion.of(context).panelSpring.stiffness,
    ),
    constraints: const BoxConstraints(maxWidth: 440),
    toastBuilder: (context, details) => _Toast(details, style),
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
    );
  }
}

class _Toast extends StatelessWidget {
  const _Toast(this.details, this.style);

  final RawToastDetails details;
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final t = details.toast;
    final layered = RawStyleOf([style, theme.toastStyle], const {});
    final ink = layered.foregroundColor ?? c.text;
    final words = RawWidgetsLocalizations.of(context);
    final opacity = details.animation.drive(
      Animatable<double>.fromCallback((v) => v.clamp(0.0, 1.0)),
    );
    final shape = lacquerShape(
      theme,
      RawCorner.small,
      side: BorderSide(
        color: Color.lerp(c.line, c.metal, 0.45)!,
        width: theme.stroke,
      ),
      styleSide: layered.side,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    return FadeTransition(
      opacity: opacity,
      child: Semantics(
        liveRegion: true,
        container: true,
        child: LacquerSpringValue(
          value: details.focused ? 1 : 0,
          spring: LacquerMotion.of(context).focusSpring,
          spatial: false,
          builder: (context, f, child) => CustomPaint(
            foregroundPainter: _EndLines(c.accent, f),
            child: CustomPaint(
              foregroundPainter: LacquerTrimPainter(
                theme.trim,
                c.metal,
                outline: shape,
                direction: Directionality.of(context),
                stroke: theme.stroke,
              ),
              child: child,
            ),
          ),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: layered.backgroundColor ?? c.raised,
              shape: shape,
              shadows: lacquerShadows(layered, [
                BoxShadow(
                  color: const Color(0xFF000000).withValues(
                    alpha: c.brightness == Brightness.dark ? 0.5 : 0.2,
                  ),
                  // By day one close shadow: a lacquer panel lies near the page.
                  blurRadius: c.brightness == Brightness.dark ? 18 : 10,
                  offset: Offset(0, c.brightness == Brightness.dark ? 8 : 4),
                ),
              ]),
            ),
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsetsDirectional.fromSTEB(18, 4, 4, 4),
              child: ConstrainedBox(
                constraints: lacquerConstraints(layered, minHeight: 52),
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 12),
                      child: LacquerLozenge(size: 7, color: c.metal),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: LacquerSpacing.small,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (t.title != null)
                              Text(
                                upperCaseFor(
                                  t.title!,
                                  Localizations.maybeLocaleOf(context),
                                ),
                                semanticsLabel: t.title,
                                style: theme.textTheme.label.copyWith(
                                  color: c.accent,
                                ),
                              ),
                            Text(
                              t.message,
                              style: theme.textTheme.body
                                  .copyWith(color: ink)
                                  .merge(layered.textStyle),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (t.actionLabel != null && details.runAction != null)
                      LacquerButton.text(
                        onPressed: details.runAction,
                        child: Text(t.actionLabel!),
                      ),
                    LacquerIconButton(
                      icon: lacquerGlyph(context, RawGlyph.close),
                      semanticLabel: words.closeButtonLabel,
                      onPressed: details.dismiss,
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

class _EndLines extends CustomPainter {
  const _EndLines(this.color, this.t);

  final Color color;
  final double t;

  @override
  void paint(Canvas canvas, Size size) =>
      lacquerPaintEndLines(canvas, Offset.zero & size, color, t, inset: 5);

  @override
  bool shouldRepaint(_EndLines old) => old.color != color || old.t != t;
}

/// Shows a toast at the foot of the screen: [message] (and a [title]),
/// with an [actionLabel] button calling [onAction]. It leaves after
/// [duration], never under 4 s, or under 10 s with an action, so it can be
/// read and reached; null keeps it until it is closed.
///
/// ```dart
/// showLacquerToast(context, 'Book moved to Finished', actionLabel: 'Undo', onAction: undo)
/// ```
RawToastController showLacquerToast(
  BuildContext context,
  String message, {
  String? title,
  String? actionLabel,
  VoidCallback? onAction,
  Duration? duration = const Duration(seconds: 4),
}) => RawToaster.of(context).show(
  RawToast(
    message: message,
    title: title,
    actionLabel: actionLabel,
    onAction: onAction,
    duration: switch (duration) {
      null => null,
      final d when actionLabel != null && d < _toastWithAction =>
        _toastWithAction,
      final d when d < _toastLeast => _toastLeast,
      final d => d,
    },
  ),
);

// The least a toast stays: one to read, one with an action to reach.
const Duration _toastLeast = Duration(seconds: 4);
const Duration _toastWithAction = Duration(seconds: 10);
