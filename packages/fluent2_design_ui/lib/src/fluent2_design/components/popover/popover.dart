import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../parts/relief.dart';
import '../../icons.dart';
import '../../localizations.dart';
import '../../parts/arrow.dart';
import '../../parts/windows.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../host.dart';
import '../pressable/pressable.dart';
import '../tooltip/arrow_placement.dart';

import 'package:ui_core/ui_core.dart';

import '../icon/icon.dart';
import '../../parts/words.dart';

/// A teaching tip's act's space at its sides: Fluent's button (12) less its
/// 1 px stroke, as the button draws it; off the 4-pt grid on purpose.
const double _tipActionSide = 11;

/// A flyout's surface, Fluent's Popover `appearance`: [neutral] the surface (the
/// default), [brand] the brand fill, [inverted] the dark static plane.
enum Fluent2FlyoutAppearance {
  /// The neutral surface.
  neutral,

  /// The brand surface.
  brand,

  /// The inverted surface: dark on light, light on dark.
  inverted,
}

/// A flyout's space round its content, Fluent's Popover `size`: [small] 12 (a 6
/// arrow), [medium] 16 (the default, an 8 arrow), [large] 20.
enum Fluent2FlyoutSize {
  /// 12 round its content, a 6 arrow.
  small(12, 6),

  /// 16 round its content, an 8 arrow.
  medium(16, 8),

  /// 20 round its content, an 8 arrow.
  large(20, 8);

  /// A size of these measures.
  const Fluent2FlyoutSize(this.padding, this.arrow);

  /// The space round the flyout's content.
  final double padding;

  /// The arrow's height.
  final double arrow;
}

/// The fill and the text colour of a flyout's [appearance] in [t], and its edge
/// (a hairline on the dark neutral surface, as the menu draws one). A
/// neutral flyout is the menu's surface, so it takes its `fill`,
/// `foreground` and `edge` (or `side`'s colour) from the menu theme
/// ([Fluent2ThemeData.menuTheme]) where that sets them; the brand and
/// inverted appearances keep Fluent's own.
(Color, Color, Color) fluent2FlyoutColors(
  Fluent2ThemeData t,
  Fluent2FlyoutAppearance appearance,
) => switch (appearance) {
  Fluent2FlyoutAppearance.neutral => _neutralFace(
    t,
    Fluent2StyleOf([t.menuTheme], const {}),
  ),
  Fluent2FlyoutAppearance.brand => (
    t.colors.brandBackground,
    t.colors.neutralForegroundOnBrand,
    t.colors.transparentStroke,
  ),
  Fluent2FlyoutAppearance.inverted => (
    t.colors.neutralBackgroundStatic,
    t.colors.neutralForegroundStaticInverted,
    t.colors.transparentStroke,
  ),
};

(Color, Color, Color) _neutralFace(Fluent2ThemeData t, Fluent2StyleOf look) => (
  look.backgroundColor ?? t.colors.neutralBackground1,
  look.foregroundColor ?? t.colors.neutralForeground1,
  fluent2Border(
    t,
    look,
    t.isDark ? t.colors.neutralStroke2 : t.colors.transparentStroke,
  ).color,
);

/// Fluent 2's Popover surface (the Flyout of Fluent's desktop libraries,
/// so named beside the fields' anchored listbox holder), drawn in place: [child] in body1 on
/// the [appearance]'s surface, 4 corners, the size's space round it, `shadow16`;
/// with [arrowAt] its arrow on the edge facing the control ([arrowUp]: the
/// popover hangs under it), its centre [arrowAt] from the start. Open one
/// anchored to a control with [show]. Content that teaches a control is a
/// [Fluent2TeachingPopover].
///
/// ```dart
/// Fluent2Flyout(child: Text('Shared with 4 people'))
/// ```
class Fluent2Flyout extends StatelessWidget {
  /// A flyout anchored to [child] (Fluent's Popover).
  const Fluent2Flyout({
    required this.child,
    this.appearance = Fluent2FlyoutAppearance.neutral,
    this.size = Fluent2FlyoutSize.medium,
    this.arrowAt,
    this.arrowUp = true,
    this.minWidth = 0,
    this.maxWidth = 360,
    this.radius,
    this.style,
    super.key,
  }) : _placement = null,
       _teach = false,
       _shadows = null;

  const Fluent2Flyout._placed({
    required this.child,
    required this.appearance,
    required this.size,
    required Fluent2ArrowPlacement this._placement,
    this.minWidth = 0,
    this.maxWidth = 360,
    this.radius,
    this._teach = false,
    this._shadows,
  }) : style = null,
       arrowAt = null,
       arrowUp = true;

  // A teaching popover's surface, drawn in place.
  const Fluent2Flyout._teaching({
    required this.child,
    required this.appearance,
    required this.arrowAt,
    required this.arrowUp,
    required this.maxWidth,
    required this.radius,
    this._shadows,
  }) : style = null,
       size = Fluent2FlyoutSize.medium,
       minWidth = 0,
       _placement = null,
       _teach = true;

  /// The anchor the flyout opens from.
  final Widget child;

  /// Fluent's `appearance`: the neutral, brand or inverted surface.
  final Fluent2FlyoutAppearance appearance;

  /// Fluent's `size`: the space round its content.
  final Fluent2FlyoutSize size;

  /// The arrow's centre from the popover's start edge; null draws none.
  final double? arrowAt;

  /// The arrow on the top edge (the popover under its control); false
  /// puts it at the foot.
  final bool arrowUp;

  /// The narrowest the flyout stands.
  final double minWidth;

  /// The widest the flyout stands.
  final double maxWidth;

  /// Its corners; null is the theme's [Fluent2ThemeData.radiusMedium] (a
  /// teaching popover's are [Fluent2ThemeData.radiusXLarge]).
  final double? radius;
  final Fluent2ArrowPlacement? _placement;

  // A teaching popover's surface: on Windows a TeachingTip's.
  final bool _teach;

  // A teaching popover's shadows, read from its own style.
  final List<BoxShadow>? _shadows;

  /// Opens [builder]'s content in a popover anchored to the control
  /// [context] belongs to (a [Builder] round it): above it by default
  /// (Fluent's `above`, centred), under it when there is no space, its
  /// arrow at the control unless [withArrow] is false; a tap outside or
  /// Escape dismisses it, completing with null. Focus is held inside it
  /// while open.
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    Fluent2FlyoutAppearance appearance = Fluent2FlyoutAppearance.neutral,
    Fluent2FlyoutSize size = Fluent2FlyoutSize.medium,
    bool withArrow = true,
    bool preferBelow = false,
    double minWidth = 0,
    double maxWidth = 360,
    String? label,
  }) {
    final navigator = Fluent2Host.navigatorOf(context);
    final box = context.findRenderObject()! as RenderBox;
    final overlay = navigator.overlay!.context.findRenderObject()! as RenderBox;
    final rect = Rect.fromPoints(
      box.localToGlobal(Offset.zero, ancestor: overlay),
      box.localToGlobal(box.size.bottomRight(Offset.zero), ancestor: overlay),
    );
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    final placement = Fluent2ArrowPlacement();
    return navigator.push(
      _PopoverRoute<T>(
        anchor: rect,
        barrier: RawWidgetsLocalizations.of(context).modalBarrierDismissLabel,
        placement: placement,
        gap: withArrow ? 0 : Fluent2Spacing.xs,
        preferBelow: preferBelow,
        builder: (popContext) => themes.wrap(
          Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            label: label ?? Fluent2Localizations.of(context).popover,
            child: withArrow
                ? Fluent2Flyout._placed(
                    appearance: appearance,
                    size: size,
                    placement: placement,
                    minWidth: minWidth,
                    maxWidth: maxWidth,
                    child: Builder(builder: builder),
                  )
                : Fluent2Flyout(
                    appearance: appearance,
                    size: size,
                    minWidth: minWidth,
                    maxWidth: maxWidth,
                    child: Builder(builder: builder),
                  ),
          ),
        ),
      ),
    );
  }

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.popover]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth`, `shadows` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.popover],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    var (fill, ink, edge) = fluent2FlyoutColors(t, appearance);
    // On Windows a neutral flyout no menu theme restyles is WinUI's: a
    // Flyout on acrylic in `SurfaceStrokeColorFlyout`, with no tail
    // (`FlyoutPresenter`), and a teaching popover a TeachingTip on
    // `SolidBackgroundFillColorTertiary` in `SurfaceStrokeColorDefault`
    // (`TeachingTip_themeresources.xaml`), its tail kept; both at
    // `OverlayCornerRadius`.
    final win = fluent2OnWindows(t) ? Fluent2WinColors.of(t) : null;
    final menuLook = Fluent2StyleOf([t.menuTheme], const {});
    final own =
        win != null &&
        appearance == Fluent2FlyoutAppearance.neutral &&
        menuLook.backgroundColor == null &&
        menuLook.foregroundColor == null &&
        menuLook.side == null &&
        menuLook.sideColor == null;
    var acrylic = false;
    if (own) {
      ink = win.textFillColorPrimary;
      if (_teach) {
        fill = win.solidBackgroundFillColorTertiary;
        edge = win.surfaceStrokeColorDefault;
      } else {
        acrylic = true;
      }
    }
    final radius =
        this.radius ?? (win != null ? t.radiusXLarge : t.radiusMedium);
    final cast =
        _shadows ??
        fluent2Shadows(
          Fluent2StyleOf([style, t.components.popover], const {}),
          t.shadows.shadow16,
        );
    final room = win != null && _teach
        ? Fluent2WinMetrics.teachingTipPadding
        : size.padding - 1;
    final body = DefaultTextStyle.merge(
      style: t.body1.c(ink),
      child: IconTheme.merge(
        data: IconThemeData(color: ink),
        child: child,
      ),
    );
    final surface = acrylic
        ? ConstrainedBox(
            constraints: BoxConstraints(minWidth: minWidth, maxWidth: maxWidth),
            child: Fluent2WinSurface(
              padding: EdgeInsets.all(room),
              shadows: cast,
              child: body,
            ),
          )
        : ConstrainedBox(
            constraints: BoxConstraints(minWidth: minWidth, maxWidth: maxWidth),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(color: edge),
                boxShadow: cast,
              ),
              child: Padding(padding: EdgeInsets.all(room), child: body),
            ),
          );
    final placed = _placement;
    final at = arrowAt;
    if (placed == null && at == null) return surface;
    return CustomPaint(
      // A WinUI flyout has no tail: the arrow's room stays as the gap.
      foregroundPainter: acrylic
          ? null
          : _PopoverArrowPainter(
              placed: placed,
              at: at,
              up: arrowUp,
              rtl: Directionality.of(context) == TextDirection.rtl,
              fill: fill,
              height: size.arrow,
              corner: radius,
            ),
      child: Padding(
        padding: placed != null
            ? EdgeInsets.symmetric(vertical: size.arrow)
            : EdgeInsets.only(
                top: arrowUp ? size.arrow : 0,
                bottom: arrowUp ? 0 : size.arrow,
              ),
        child: surface,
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
      ..add(
        EnumProperty<Fluent2FlyoutAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2FlyoutAppearance.neutral,
        ),
      )
      ..add(
        EnumProperty<Fluent2FlyoutSize>(
          'size',
          size,
          defaultValue: Fluent2FlyoutSize.medium,
        ),
      )
      ..add(DoubleProperty('arrowAt', arrowAt, defaultValue: null))
      ..add(FlagProperty('arrowUp', value: arrowUp, ifFalse: 'arrowUp: false'))
      ..add(DoubleProperty('minWidth', minWidth, defaultValue: 0))
      ..add(DoubleProperty('maxWidth', maxWidth, defaultValue: 360))
      ..add(DoubleProperty('radius', radius, defaultValue: null));
  }
}

class _PopoverArrowPainter extends CustomPainter {
  _PopoverArrowPainter({
    required this.placed,
    required this.at,
    required this.up,
    required this.rtl,
    required this.fill,
    required this.height,
    required this.corner,
  });

  /// Where the route placed it; null for one drawn in place.
  final Fluent2ArrowPlacement? placed;

  /// Drawn in place: the arrow's centre from the start edge, on the top
  /// edge when [up].
  final double? at;
  final bool up;
  final bool rtl;
  final Color fill;
  final double height;
  final double corner;

  @override
  void paint(Canvas canvas, Size size) {
    final p =
        placed ??
        (Fluent2ArrowPlacement()
          ..isAbove = !up
          ..offset = rtl ? size.width - at! : at!);
    fluent2PaintArrow(
      canvas,
      size,
      placement: p,
      fill: fill,
      height: height,
      corner: corner,
    );
  }

  // The route's placement is written during layout, after this was made.
  @override
  bool shouldRepaint(_PopoverArrowPainter old) => true;
}

/// The route a popover rides: no scrim, dismissed by a tap outside, laid
/// above (or under) its anchor, centred on it and kept 8 inside the
/// window.
class _PopoverRoute<T> extends PopupRoute<T> {
  _PopoverRoute({
    required this.anchor,
    required this.barrier,
    required this.placement,
    required this.gap,
    required this.preferBelow,
    required this.builder,
  });

  final Rect anchor;
  final String barrier;
  final Fluent2ArrowPlacement placement;
  final double gap;
  final bool preferBelow;
  final WidgetBuilder builder;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  String? get barrierLabel => barrier;

  @override
  Duration get transitionDuration => Fluent2Motion.of(
    navigator!.context,
    Fluent2Theme.of(navigator!.context).motion.normal,
  );

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => FadeTransition(
    // A tween's drive, not a CurvedAnimation: nothing to dispose when the
    // route goes.
    opacity: animation.drive(
      CurveTween(curve: Fluent2Theme.of(context).motion.decelerateMid),
    ),
    child: CustomSingleChildLayout(
      delegate: _Beside(anchor, placement, gap, preferBelow),
      child: builder(context),
    ),
  );
}

class _Beside extends SingleChildLayoutDelegate {
  _Beside(this.anchor, this.placement, this.gap, this.preferBelow);

  final Rect anchor;
  final Fluent2ArrowPlacement placement;
  final double gap;
  final bool preferBelow;

  static const double _edge = Fluent2Spacing.s;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen().deflate(const EdgeInsets.all(_edge));

  @override
  Offset getPositionForChild(Size size, Size child) {
    final aboveY = anchor.top - gap - child.height;
    final belowY = anchor.bottom + gap;
    final fitsAbove = aboveY >= _edge;
    final fitsBelow = belowY + child.height <= size.height - _edge;
    final above = preferBelow
        ? fitsAbove && !fitsBelow
        : fitsAbove || !fitsBelow;
    final x = (anchor.center.dx - child.width / 2)
        .clamp(_edge, math.max(_edge, size.width - _edge - child.width))
        .toDouble();
    placement
      ..isAbove = above
      ..offset = anchor.center.dx - x;
    final y = (above ? aboveY : belowY)
        .clamp(_edge, math.max(_edge, size.height - _edge - child.height))
        .toDouble();
    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_Beside old) =>
      old.anchor != anchor || old.gap != gap || old.preferBelow != preferBelow;
}

/// A teaching popover's footer button on its surface: the brand popover's
/// pair inverted (the primary the light fill in the brand's words, the
/// secondary the brand fill inside a light stroke), the neutral one's
/// Fluent's own primary and secondary. Plumbing of the teaching popover.
class _TeachButton extends StatelessWidget {
  const _TeachButton(
    this.label, {
    super.key,
    required this.onTap,
    required this.primary,
    required this.brand,
    this.autofocus = false,
  });

  final Widget label;
  final bool autofocus;
  final VoidCallback? onTap;
  final bool primary;
  final bool brand;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final radius = BorderRadius.circular(t.radiusMedium);
    return RawTapTargetPadding(
      minSize: Fluent2Layout.minTapTargetOf(context),
      child: Fluent2Pressable(
        onPressed: onTap,
        autofocus: autofocus,
        semanticLabel: fluent2PlainText(label),
        builder: (context, states) {
          final press = states.press;
          final Fluent2ButtonColors face;
          if (!brand) {
            face = Fluent2ButtonColors.of(
              t,
              primary
                  ? Fluent2ButtonAppearance.primary
                  : Fluent2ButtonAppearance.secondary,
              press,
            );
          } else if (primary) {
            // Fluent's brandForeground1 reads faintly on the light fill
            // in dark; the on-light brand words read clearly.
            final ink = press.pick(
              c.brandForegroundOnLight,
              c.brandForegroundOnLightHover,
              c.brandForegroundOnLightPressed,
              c.neutralForegroundDisabled,
            );
            face = Fluent2ButtonColors(
              fill: c.neutralForegroundOnBrand,
              stroke: c.transparentStroke,
              foreground: ink,
              glyph: ink,
            );
          } else {
            final base = Fluent2ButtonColors.of(
              t,
              Fluent2ButtonAppearance.primary,
              press,
            );
            face = Fluent2ButtonColors(
              fill: base.fill,
              stroke: c.neutralForegroundOnBrand,
              foreground: base.foreground,
              glyph: base.glyph,
            );
          }
          final rest =
              press == Fluent2Press.rest || press == Fluent2Press.hover;
          return Fluent2ButtonBox(
            colors: face,
            radius: radius,
            height: 32,
            minWidth: 96,
            // WinUI's elevation border round a TeachingTip's buttons.
            elevationBorder: !brand && rest && fluent2OnWindows(t)
                ? Fluent2WinElevationBorderPainter.of(
                    t,
                    primary
                        ? Fluent2WinElevationBorder.accent
                        : Fluent2WinElevationBorder.control,
                    radius,
                  )
                : null,
            padding: const EdgeInsets.symmetric(horizontal: _tipActionSide),
            child: fluent2Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.body1Strong.c(face.foreground),
            ),
          );
        },
      ),
    );
  }
}

/// Fluent 2's TeachingPopover: a coach mark that teaches one control in
/// place, anchored to it by its arrow: the [title] in subtitle2, the
/// [body] in body1, then its acts at the end (the [secondaryLabel]
/// before the [primaryLabel], "Got it"), the step ("[step] of [steps]")
/// at the start of a tour, and the dismiss at the title's end. On the
/// brand fill by default, at least 320 wide, 16 round its content, 8
/// corners. It stays until an act or the dismiss closes it. Open one
/// anchored to the control with [show]; drawn in place it points with
/// [arrowAt]. Read as a dialog named by its title.
///
/// ```dart
/// Fluent2TeachingPopover(title: Text('Pin your files'), body: Text('Pinned files stay at the top of Files for everyone on the team.'), primaryLabel: Text('Got it'), onPrimaryPressed: close, step: 1, steps: 3)
/// ```
class Fluent2TeachingPopover extends StatelessWidget {
  /// A teaching popover: [title] and [body] with its acts.
  const Fluent2TeachingPopover({
    required this.title,
    required this.body,
    this.primaryLabel,
    this.onPrimaryPressed,
    this.secondaryLabel,
    this.onSecondaryPressed,
    this.onDismiss,
    this.step,
    this.steps,
    this.appearance = Fluent2FlyoutAppearance.brand,
    this.arrowAt,
    this.arrowUp = true,
    this.dismissLabel,
    this.style,
    super.key,
  }) : _placement = null,
       _media = null,
       _tour = false;

  const Fluent2TeachingPopover._placed({
    required this.title,
    required this.body,
    required this.primaryLabel,
    required this.onPrimaryPressed,
    required this.secondaryLabel,
    required this.onSecondaryPressed,
    required this.onDismiss,
    required this.step,
    required this.steps,
    required this.appearance,
    required this.dismissLabel,
    required Fluent2ArrowPlacement this._placement,
  }) : style = null,
       arrowAt = null,
       arrowUp = true,
       _media = null,
       _tour = false;

  // A tour's step (Fluent2Tour): drawn in place on the brand fill with no
  // arrow, [media] over the title, the primary act taking the first focus.
  const Fluent2TeachingPopover._tour({
    required this.title,
    required this.body,
    required this.primaryLabel,
    required this.onPrimaryPressed,
    required this.secondaryLabel,
    required this.onSecondaryPressed,
    required this.onDismiss,
    required this.step,
    required this.steps,
    required this.dismissLabel,
    required this._media,
  }) : _tour = true,
       _placement = null,
       style = null,
       appearance = Fluent2FlyoutAppearance.brand,
       arrowAt = null,
       arrowUp = true;

  /// The tip's title.
  final Widget title;

  /// The tip's words.
  final Widget body;

  /// The primary act's words; null is "Got it" in the app's language.
  final Widget? primaryLabel;

  /// Called by the primary act.
  final VoidCallback? onPrimaryPressed;

  /// The second act ("Not now", "Back"); null draws none.
  final Widget? secondaryLabel;

  /// Called by the second act.
  final VoidCallback? onSecondaryPressed;

  /// The dismiss at the title's end; null draws none.
  final VoidCallback? onDismiss;

  /// This step of a tour (1-based) and how many there are; null for a
  /// single tip.
  final int? step;

  /// How many steps the tour has; null for a single tip.
  final int? steps;

  /// [Fluent2FlyoutAppearance.brand] (the default) or the neutral surface.
  final Fluent2FlyoutAppearance appearance;

  /// Drawn in place: the arrow's centre from the start edge.
  final double? arrowAt;

  /// Drawn in place: the arrow on the top edge.
  final bool arrowUp;

  /// The dismiss's name; null is "Dismiss" in the app's language.
  final String? dismissLabel;
  final Fluent2ArrowPlacement? _placement;

  // A tour step's picture over the title.
  final Widget? _media;

  // A tour's step: its primary act takes the first focus.
  final bool _tour;

  /// Opens a teaching popover anchored to the control [context] belongs
  /// to (a [Builder] round it), its arrow at it. An act or the dismiss
  /// closes it, completing with true for the primary act, false for the
  /// secondary and null for the dismiss; the callbacks run after it
  /// closes. A tap outside leaves it open.
  static Future<bool?> show(
    BuildContext context, {
    required String title,
    required String body,
    String? primaryLabel,
    VoidCallback? onPrimaryPressed,
    String? secondaryLabel,
    VoidCallback? onSecondaryPressed,
    bool dismissible = true,
    int? step,
    int? steps,
    Fluent2FlyoutAppearance appearance = Fluent2FlyoutAppearance.brand,
    bool preferBelow = true,
  }) async {
    final navigator = Fluent2Host.navigatorOf(context);
    final box = context.findRenderObject()! as RenderBox;
    final overlay = navigator.overlay!.context.findRenderObject()! as RenderBox;
    final rect = Rect.fromPoints(
      box.localToGlobal(Offset.zero, ancestor: overlay),
      box.localToGlobal(box.size.bottomRight(Offset.zero), ancestor: overlay),
    );
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    final placement = Fluent2ArrowPlacement();
    final result = await navigator.push(
      _TeachRoute(
        anchor: rect,
        placement: placement,
        preferBelow: preferBelow,
        barrier: Fluent2Localizations.of(context).teachingTip,
        builder: (popContext) => themes.wrap(
          Fluent2TeachingPopover._placed(
            title: Text(title),
            body: Text(body),
            primaryLabel: primaryLabel == null ? null : Text(primaryLabel),
            onPrimaryPressed: () => Navigator.of(popContext).pop(true),
            secondaryLabel: secondaryLabel == null
                ? null
                : Text(secondaryLabel),
            onSecondaryPressed: secondaryLabel == null
                ? null
                : () => Navigator.of(popContext).pop(false),
            onDismiss: dismissible
                ? () => Navigator.of(popContext).pop()
                : null,
            step: step,
            steps: steps,
            appearance: appearance,
            dismissLabel: null,
            placement: placement,
          ),
        ),
      ),
    );
    if (result == true) onPrimaryPressed?.call();
    if (result == false) onSecondaryPressed?.call();
    return result;
  }

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.teachingPopover]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth`, `shadows` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.teachingPopover],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final brand = appearance == Fluent2FlyoutAppearance.brand;
    final (_, ink, _) = fluent2FlyoutColors(t, appearance);
    final quiet = brand ? ink : t.textSecondary;
    final dismiss = onDismiss;
    final words = Fluent2Localizations.of(context);
    // "2 of 3" in the app's words, so a right-to-left language orders it.
    final count = step != null && steps != null
        ? RawWidgetsLocalizations.of(context).positionLabel(step!, steps!)
        : null;
    final win = fluent2OnWindows(t);
    // A tour step's picture, 12 over the title.
    final media = _media == null
        ? null
        : Padding(
            padding: EdgeInsets.only(bottom: t.spacing.m),
            child: _media,
          );
    // A tour step's words: in a short window they scroll, its buttons stay in
    // view. Elsewhere they stand as they are.
    Widget wordsOf(List<Widget> children) {
      final column = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
      return _tour
          ? Flexible(
              child: SingleChildScrollView(key: ValueKey(step), child: column),
            )
          : column;
    }

    final Widget content = win
        // WinUI's TeachingTip: the title semibold with the subtitle under
        // it (`TitleTextBlock`, `SubtitleTextBlock`), then the action and
        // the close button side by side in equal columns 8 apart, 12 under
        // the words
        // (`TeachingTipMainContentPresentMargin`,
        // `TeachingTipLeftButtonMargin`/`RightButtonMargin`); the step
        // (Fluent 2's own) over them.
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              wordsOf([
                ?media,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: fluent2Text(title, style: t.body1Strong.c(ink)),
                      ),
                    ),
                    if (dismiss != null)
                      Fluent2IconButton(
                        const Fluent2Icon(Fluent2Icons.dismiss),
                        semanticLabel: dismissLabel ?? words.dismiss,
                        size: Fluent2ButtonSize.small,
                        appearance: Fluent2ButtonAppearance.transparent,
                        color: quiet,
                        onPressed: dismiss,
                      ),
                  ],
                ),
                fluent2Text(body, style: t.body1.c(ink)),
                if (count != null) ...[
                  const SizedBox(height: Fluent2WinMetrics.teachingTipGap),
                  Text(
                    count,
                    style: t.caption1.figuresIn(t).c(quiet),
                    semanticsLabel: words.stepOf(step!, steps!),
                  ),
                ],
              ]),
              const SizedBox(height: Fluent2WinMetrics.teachingTipGap),
              Row(
                children: [
                  Expanded(
                    child: _TeachButton(
                      primaryLabel ?? Text(words.gotIt),
                      key: const ValueKey('primary'),
                      autofocus: _tour,
                      onTap: onPrimaryPressed,
                      primary: true,
                      brand: brand,
                    ),
                  ),
                  if (secondaryLabel != null) ...[
                    const SizedBox(
                      width: Fluent2WinMetrics.teachingTipButtonSpacing,
                    ),
                    Expanded(
                      child: _TeachButton(
                        secondaryLabel!,
                        key: const ValueKey('secondary'),
                        onTap: onSecondaryPressed,
                        primary: false,
                        brand: brand,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              wordsOf([
                ?media,
                Padding(
                  padding: EdgeInsets.only(bottom: t.spacing.s),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: fluent2Text(title, style: t.subtitle2.c(ink)),
                        ),
                      ),
                      if (dismiss != null)
                        Fluent2IconButton(
                          const Fluent2Icon(Fluent2Icons.dismiss),
                          semanticLabel: dismissLabel ?? words.dismiss,
                          size: Fluent2ButtonSize.small,
                          appearance: Fluent2ButtonAppearance.transparent,
                          color: quiet,
                          onPressed: dismiss,
                        ),
                    ],
                  ),
                ),
                fluent2Text(body, style: t.body1.c(ink)),
              ]),
              SizedBox(height: t.spacing.xxl),
              Row(
                children: [
                  if (count != null)
                    Text(
                      count,
                      style: t.caption1.figuresIn(t).c(quiet),
                      semanticsLabel: words.stepOf(step!, steps!),
                    ),
                  // The acts at the end, each whole: past the row's room (a large
                  // text size) they run on to a second line, never cut.
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.end,
                      spacing: t.spacing.s,
                      runSpacing: t.spacing.s,
                      children: [
                        if (secondaryLabel != null)
                          _TeachButton(
                            secondaryLabel!,
                            key: const ValueKey('secondary'),
                            onTap: onSecondaryPressed,
                            primary: false,
                            brand: brand,
                          ),
                        _TeachButton(
                          primaryLabel ?? Text(words.gotIt),
                          key: const ValueKey('primary'),
                          autofocus: _tour,
                          onTap: onPrimaryPressed,
                          primary: true,
                          brand: brand,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          );
    final placed = _placement;
    final widest = win ? Fluent2WinMetrics.teachingTipMaxWidth : 360.0;
    final cast = fluent2Shadows(
      Fluent2StyleOf([style, t.components.teachingPopover], const {}),
      t.shadows.shadow16,
    );
    final pop = placed != null
        ? Fluent2Flyout._placed(
            appearance: appearance,
            size: Fluent2FlyoutSize.medium,
            placement: placed,
            maxWidth: widest,
            radius: t.radiusXLarge,
            teach: true,
            shadows: cast,
            child: content,
          )
        : Fluent2Flyout._teaching(
            appearance: appearance,
            arrowAt: arrowAt,
            arrowUp: arrowUp,
            maxWidth: widest,
            radius: t.radiusXLarge,
            shadows: cast,
            child: content,
          );
    return Semantics(
      scopesRoute: placed != null,
      namesRoute: placed != null,
      explicitChildNodes: true,
      label: fluent2PlainText(title),
      child: LayoutBuilder(
        // At least 320 wide where the window has the room, at most its 360
        // even where a column stretches it: it stands at the start.
        builder: (context, box) {
          final sized = ConstrainedBox(
            constraints: BoxConstraints(minWidth: math.min(320, box.maxWidth)),
            child: pop,
          );
          // Placed by its route, it is laid out at its own size already.
          if (placed != null) return sized;
          return Align(
            alignment: AlignmentDirectional.topStart,
            widthFactor: box.hasBoundedWidth ? null : 1,
            heightFactor: 1,
            child: sized,
          );
        },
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
      ..add(fluent2WidgetProperty('body', body))
      ..add(
        fluent2WidgetProperty('primaryLabel', primaryLabel, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<VoidCallback?>.has(
          'onPrimaryPressed',
          onPrimaryPressed,
        ),
      )
      ..add(
        fluent2WidgetProperty(
          'secondaryLabel',
          secondaryLabel,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback?>.has(
          'onSecondaryPressed',
          onSecondaryPressed,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onDismiss', onDismiss))
      ..add(IntProperty('step', step, defaultValue: null))
      ..add(IntProperty('steps', steps, defaultValue: null))
      ..add(
        EnumProperty<Fluent2FlyoutAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2FlyoutAppearance.brand,
        ),
      )
      ..add(DoubleProperty('arrowAt', arrowAt, defaultValue: null))
      ..add(FlagProperty('arrowUp', value: arrowUp, ifFalse: 'arrowUp: false'))
      ..add(StringProperty('dismissLabel', dismissLabel, defaultValue: null));
  }
}

/// The route a teaching popover rides: as a popover's, but a tap outside
/// leaves it open (it stays until an act or the dismiss).
class _TeachRoute extends _PopoverRoute<bool> {
  _TeachRoute({
    required super.anchor,
    required super.placement,
    required super.preferBelow,
    required super.builder,
    required super.barrier,
  }) : super(gap: 0);

  @override
  bool get barrierDismissible => false;
}

// ---------------------------------------------------------------------------
// Tour
// ---------------------------------------------------------------------------

/// One step of a [Fluent2Tour]: the part it points at and what its card says.
@immutable
class Fluent2TourStep {
  /// A step pointing at [target]; with none its card stands in the middle of
  /// the screen (a welcome, a last word).
  const Fluent2TourStep({
    this.target,
    required this.title,
    required this.body,
    this.media,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the part the step points at; null: no part.
  final GlobalKey? target;

  /// What the step is about: its card's title, and the name a screen reader
  /// hears with the step's place ("Search, Step 1 of 3").
  final String title;

  /// What the card says.
  final String body;

  /// A picture over the title; null: none.
  final Widget? media;

  /// The side of the target the card stands on; it flips to the other side
  /// when that one lacks room.
  final RawPopoverSide side;

  /// Whether the target takes pointers through the spotlight.
  final bool targetInteractive;
}

/// A tour: walks a person through a screen a step at a time, each part it points at lit in a hole in the
/// dim, and Fluent's teaching popover beside it on the brand fill, with no
/// arrow (the spotlight points): the step's title with the dismiss (Skip) at
/// its end, its words, the step's place ("1 of 3") at the start and Back
/// and Next or Done at the end.
///
/// [step] is the step shown, null for none: the page holds it, as a tab
/// bar's index. Next moves on and finishes on the last step ([onFinish]),
/// Back returns a step, Skip or Escape ends the tour early ([onSkip]); each
/// calls [onStepChanged] with the step to show, null when it ends. The
/// target is scrolled into view and followed through scrolls and resizes;
/// the card stands beside it on [Fluent2TourStep.side], flipping when that
/// side lacks room, mirrored right to left. Focus moves into the card on
/// Next, Tab stays inside it, and returns to where it was when the tour
/// ends; each step is announced with its title and its place, and the
/// screen behind is hidden from a screen reader.
///
/// ```dart
/// Fluent2Tour(steps: [Fluent2TourStep(target: searchKey, title: 'Search', body: 'Find any task by its words.')], step: step, onStepChanged: (s) => setState(() => step = s), child: page)
/// ```
class Fluent2Tour extends StatelessWidget {
  /// A tour of [child] through [steps], at [step].
  const Fluent2Tour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    required this.child,
    this.onFinish,
    this.onSkip,
  });

  /// The steps, in order.
  final List<Fluent2TourStep> steps;

  /// The step shown; null: no tour.
  final int? step;

  /// Called with the step to show next; null when the tour ends.
  final ValueChanged<int?> onStepChanged;

  /// Called when Done ends the tour on its last step.
  final VoidCallback? onFinish;

  /// Called when Skip or Escape ends the tour early.
  final VoidCallback? onSkip;

  /// The screen the tour walks.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.title,
            placement: RawPopoverPlacement(
              side: s.side,
              gap: Fluent2Spacing.s,
              margin: Fluent2Spacing.s,
            ),
            padding: const EdgeInsets.all(Fluent2Spacing.xs),
            radius: t.radiusMedium,
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      barrierBuilder: (context, hole, radius) => RawTourBarrier(
        hole: hole,
        radius: radius,
        // The smoke behind a dialog.
        color: fluent2OnWindows(t)
            ? Fluent2WinColors.of(t).smokeFillColorDefault
            : t.overlay,
      ),
      cardBuilder: (context, tour) =>
          _TourCard(step: steps[tour.step], tour: tour),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<Fluent2TourStep>('steps', steps))
      ..add(IntProperty('step', step, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onStepChanged',
          onStepChanged,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onFinish', onFinish))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onSkip', onSkip));
  }
}

// A tour's card: Fluent's teaching popover at its least width.
const double _tourWidth = 320;

// A step's card: Fluent's teaching popover drawn in place on the brand
// fill, as wide as its least, with no arrow (the spotlight points).
class _TourCard extends StatelessWidget {
  const _TourCard({required this.step, required this.tour});

  final Fluent2TourStep step;
  final RawTourDetails tour;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, box) => SizedBox(
        width: math.min(_tourWidth, box.maxWidth),
        child: Fluent2TeachingPopover._tour(
          media: step.media,
          title: Text(step.title),
          body: Text(step.body),
          primaryLabel: Text(
            tour.isLast ? words.doneButtonLabel : words.tourNextButtonLabel,
          ),
          onPrimaryPressed: tour.next,
          secondaryLabel: tour.back == null
              ? null
              : Text(words.backButtonTooltip),
          onSecondaryPressed: tour.back,
          // Skip is the dismiss at the title's end, on every step but the
          // last, which Done ends.
          onDismiss: tour.isLast ? null : tour.skip,
          dismissLabel: words.tourSkipButtonLabel,
          step: tour.step + 1,
          steps: tour.count,
        ),
      ),
    );
  }
}
