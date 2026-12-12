import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../chrome_metrics.dart';
import '../components/pressable/pressable.dart';
import '../glyphs.dart';
import '../theme.dart';
import 'chosen_plate.dart';
import 'dim.dart';
import 'face.dart';
import 'menu_wake.dart';
import 'styled.dart';
import 'words.dart';
import 'soft_routes.dart' show frostedForming;

/// The look's floating panel, as a menu stands (`.menu`): the menu fill,
/// its hairline ring and soft drop, corners at [FrostedCorners.medium],
/// 6 in. Every part ui_core raises over the page (a popover, a hover
/// card, a combobox's list, a split button's or a menubar's menu, the
/// command palette) stands on it, so they read as one family with
/// [FrostedMenu]. Raised over the page, it is a slab of its own wherever its
/// part stands: a list dropping from a field on a card still frosts the card
/// and the text under it, rather than taking the card's glass as its own.
/// Built in place ([inPlace], a command palette set in a page) it stands on
/// the glass it is set in. Plumbing of the components.
class FrostedPanel extends StatelessWidget {
  /// A panel round [child], [width] wide (null: as wide as [child]).
  const FrostedPanel({
    required this.child,
    this.width,
    this.padding = const EdgeInsets.all(FrostedChromeMetrics.menuInset),
    this.presence,
    this.inPlace = false,
    super.key,
  });

  /// Whether the panel is set in the page rather than raised over it.
  final bool inPlace;

  /// What the panel holds.
  final Widget child;

  /// The panel's width; null sizes it to [child].
  final double? width;

  /// The space inside the surface.
  final EdgeInsets padding;

  /// ui_core's 0→1 spring as the panel opens: it grows from 96% with it,
  /// frosted from its first frame; null stands it whole.
  final Animation<double>? presence;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final s = FrostedStyleLayers(
      null,
      t.components.menu,
      const <WidgetState>{},
      t,
    );
    final (cut, corner) = s.surface(
      FrostedCorners.medium,
      FrostedStyleLayers.stockMedium,
      t.corner(RawCorner.large, FrostedChromeMetrics.menuRadius),
    );
    final room = s.padding?.resolve(Directionality.of(context)) ?? padding;
    // An app's outline for the panel (its own style, or that of the part it
    // is the face of): its rows run concentric inside it, its inset less.
    final offered = FrostedPartSurface.offeredTo(context);
    final given = offered?.outlineIn(t);
    final by =
        math.min(
          (offered?.padding ?? room).left,
          (offered?.padding ?? room).top,
        ) +
        frostedSideWidth(offered?.side);
    final rows = given != null
        ? FrostedStyleLayers.around(given, -by)?.copyWith(side: BorderSide.none)
        : s.within(
            FrostedCorners.medium,
            own: t.corner(RawCorner.large, FrostedChromeMetrics.menuItemRadius),
            by: by,
          );
    // A menu floats: the thick glass.
    final face = FrostedGlass(
      material: FrostedMaterial.slab,
      radius: BorderRadius.circular(corner),
      shape: cut,
      color: s.fill,
      shadows: [
        ...t.shadows.menu,
        BoxShadow(
          color: s.edge ?? t.glass.menuEdge,
          spreadRadius: FrostedStrokes.regular,
        ),
      ],
      clipChild: true,
      padding: room,
      child: rows == null ? child : FrostedNested(outline: rows, child: child),
    );
    // Raised, it reads the page behind it whatever glass its part stands on
    // (an overlay inherits from the field that opened it), and no focus of
    // that part clears it.
    final raised = inPlace
        ? face
        : FrostedOnGlass(
            on: false,
            child: FrostedClearing(level: 0, child: face),
          );
    final sized = width == null
        ? raised
        : SizedBox(width: width, child: raised);
    final grow = presence;
    if (grow == null) return sized;
    return AnimatedBuilder(
      animation: grow,
      // Its frost forms as it opens and melts as it closes
      // (FrostedPresence: the blur, tint and rows together).
      child: frostedForming(grow, sized),
      // Glass is never faded from above: under an Opacity its blur reads an
      // empty layer and draws a grey plate until the fade ends. It grows in
      // as its frost forms instead; closed (0) it is not drawn,
      // but its rows stay in the tree, so a menu or a popover opened by a
      // key can give its first row the focus on the frame it opens.
      builder: (context, child) {
        final v = grow.value;
        return _Drawn(
          drawn: v > 0,
          child: Transform.scale(
            scale: .96 + .04 * v.clamp(0.0, 1.2),
            child: child,
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('inPlace', inPlace))
      ..add(DoubleProperty('width', width))
      ..add(DiagnosticsProperty<EdgeInsets>('padding', padding))
      ..add(DiagnosticsProperty<Animation<double>>('presence', presence));
  }
}

/// [child] laid out and kept (its focus too), but drawn, hit and read out
/// only while [drawn].
class _Drawn extends SingleChildRenderObjectWidget {
  const _Drawn({required this.drawn, required super.child});

  final bool drawn;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderDrawn(drawn);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderDrawn).drawn = drawn;
}

class _RenderDrawn extends RenderProxyBox {
  _RenderDrawn(this._drawn);

  bool _drawn;
  set drawn(bool value) {
    if (value == _drawn) return;
    _drawn = value;
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_drawn) super.paint(context, offset);
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      _drawn && super.hitTest(result, position: position);

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    if (_drawn) super.visitChildrenForSemantics(visitor);
  }
}

/// A row of a [FrostedPanel] painted for its [states]: 40 tall,
/// and at least a finger's target on every platform
/// ([FrostedBreakpoints.touchTargetOf]), so the row a tap reaches is the row a screen reader
/// outlines and no neighbour's; 10 in, corners 10; the check's column 16 wide when [checkable], then the
/// [label] in the link type, then [trailing]. The chosen row (`selected`)
/// stands on the chosen plate, the brighter glass every chosen chip, segment
/// and link stands on, with the check and its text in the text colour,
/// semibold; the list's one held row (`focused`: the keys', or the
/// pointer's where the list moves its highlight with the pointer) and a
/// press lay the quieter tint under a row that is not chosen, so neither
/// reads as a second choice and a resting pointer never lights a second
/// row. With [followsPointer] a pointer moving over the row gives it the
/// focus, for the lists whose highlight is the focus (a menu bar's or a
/// split button's menu). A [isDestructiveAction] row sets its text in the over
/// tone, as a `FrostedMenuItem`'s loss is. A disabled row fades. Plumbing
/// of the components.
class FrostedPanelRow extends StatelessWidget {
  /// A row saying [label] in [states].
  const FrostedPanelRow({
    required this.label,
    required this.states,
    this.leading,
    this.trailing,
    this.checkable = true,
    this.height = FrostedChromeMetrics.menuItem,
    this.followsPointer = false,
    this.isDestructiveAction = false,
    super.key,
  });

  /// Whether the row destroys something (Delete): its text in the over
  /// tone.
  final bool isDestructiveAction;

  /// Whether a pointer moving over the row gives it the focus (the row's
  /// own [Focus], above it), so the list's one lit row follows the pointer.
  final bool followsPointer;

  /// The row's words.
  final Widget label;

  /// The row's states, from ui_core.
  final Set<WidgetState> states;

  /// A glyph or swatch in the check's column, while the row is not chosen.
  final Widget? leading;

  /// A note or shortcut at the row's end.
  final Widget? trailing;

  /// Whether the row keeps the check's column.
  final bool checkable;

  /// The row's least height: the theme's medium control height
  /// ([FrostedControlHeights]) when that is taller, and never under a
  /// finger's target ([FrostedBreakpoints.touchTargetOf]).
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final chosen = states.contains(WidgetState.selected);
    // In a menu ui_core raises, the row with the focus, once a key or the
    // pointer moved (FrostedMenuWake: not the row it gives the focus as a
    // pointer opens it), whatever the focus highlight mode (the web's is
    // touch's until a key is pressed, so `focused` would wait for a key);
    // in a list, the row ui_core holds (`focused`).
    final awake = FrostedMenuWake.of(context);
    final held = awake == null
        ? states.contains(WidgetState.focused)
        : awake && (Focus.maybeOf(context)?.hasPrimaryFocus ?? false);
    // Held, the frost under the row clears; pressed, the row's plate lights.
    final pressed = states.contains(WidgetState.pressed);
    final lit = pressed || held;
    final off = states.contains(WidgetState.disabled);
    final corner = BorderRadius.circular(
      t.corner(RawCorner.large, FrostedChromeMetrics.menuItemRadius),
    );
    // The outline an app's style gives the panel's rows (FrostedNested),
    // concentric with the panel's; else the look's own.
    final nested = FrostedNested.of(context);
    final outline = nested ?? RoundedRectangleBorder(borderRadius: corner);
    const inset = EdgeInsets.symmetric(
      horizontal: FrostedChromeMetrics.menuItemInset,
    );
    final content = Row(
      spacing: FrostedChromeMetrics.menuItemGap,
      children: [
        if (checkable || leading != null)
          SizedBox(
            width: FrostedChromeMetrics.menuItemGlyph,
            child: chosen && checkable
                ? FrostedGlyph(
                    RawGlyph.check,
                    size: FrostedChromeMetrics.menuItemGlyph,
                    color: t.colorScheme.textPrimary,
                  )
                : leading,
          ),
        Expanded(
          child: frostedText(
            context,
            label,
            chosen
                ? t.textTheme.link.semibold.c(
                    isDestructiveAction
                        ? t.colorScheme.over
                        : t.colorScheme.textPrimary,
                  )
                : t.textTheme.link.c(
                    isDestructiveAction
                        ? t.colorScheme.over
                        : lit
                        ? t.colorScheme.textPrimary
                        : t.colorScheme.textSecondary,
                  ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (trailing case final trailing?)
          DefaultTextStyle.merge(
            style: t.textTheme.labelMedium.c(t.colorScheme.textTertiary),
            child: trailing,
          ),
      ],
    );
    final row = SizedBox(
      height: math.max(
        math.max(height, t.controlHeights.atDensity(t.density).medium),
        FrostedBreakpoints.touchTargetOf(context),
      ),
      // The keyboard's row catches the light along its rim; one the pointer
      // holds only clears.
      child: FrostedCleared(
        level: held ? 1 : 0,
        lit: held && FrostedLastInput.keyed ? 1 : 0,
        outline: outline,
        inside: true,
        child: chosen
            ? FrostedChosenPlate(
                radius: corner,
                shape: nested,
                padding: inset,
                child: content,
              )
            : FrostedGlass(
                material: FrostedMaterial.paint,
                radius: corner,
                shape: nested,
                color: pressed ? t.glass.tint : null,
                padding: inset,
                child: content,
              ),
      ),
    );
    final dimmed = FrostedDim(off: off, child: row);
    if (!followsPointer || off) return dimmed;
    return MouseRegion(
      onHover: (e) {
        // Not a finger's hover: the web sends one as a finger lifts, and no
        // exit follows it.
        if (e.kind == PointerDeviceKind.touch) return;
        final node = Focus.maybeOf(context);
        if (node != null && node.canRequestFocus && !node.hasPrimaryFocus) {
          node.requestFocus();
        }
      },
      child: dimmed,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<bool>('isDestructiveAction', isDestructiveAction),
      )
      ..add(DiagnosticsProperty<bool>('followsPointer', followsPointer))
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(DiagnosticsProperty<bool>('checkable', checkable))
      ..add(DoubleProperty('height', height));
  }
}

/// [child]'s frost cleared ([FrostedFocusRing]) while [states] say the
/// keyboard holds it (ui_core puts `focused` in the set only when focus came
/// by the keyboard), and a little under a pointer.
Widget frostedRingFor(
  Set<WidgetState> states,
  Widget child, {
  double radius = 0,
  OutlinedBorder? shape,
}) => FrostedFocusRing(
  shown: states.contains(WidgetState.focused),
  hovered: states.contains(WidgetState.hovered),
  radius: radius,
  shape: shape,
  child: child,
);
