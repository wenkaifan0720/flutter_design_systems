/// Floating action buttons, and the menu that one can open.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/physics.dart' show SpringSimulation;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../color.dart';
import '../component_themes.dart';
import '../elevation.dart';
import '../parts/cap_label.dart';
import '../parts/style_side.dart';
import '../parts/styled_content.dart';
import '../icons.dart';
import '../motion.dart';
import '../shape.dart';
import '../states.dart';
import '../theme.dart';
import '../internal/tokens/behavior.g.dart';
import '../internal/tokens/extended_fab_large_tokens.g.dart';
import '../internal/tokens/extended_fab_medium_tokens.g.dart';
import '../internal/tokens/extended_fab_primary_tokens.g.dart';
import '../internal/tokens/extended_fab_small_tokens.g.dart';
import '../internal/tokens/fab_baseline_tokens.g.dart';
import '../internal/tokens/fab_large_tokens.g.dart';
import '../internal/tokens/fab_medium_tokens.g.dart';
import '../internal/tokens/fab_menu_baseline_tokens.g.dart';
import '../internal/tokens/fab_primary_container_tokens.g.dart';
import '../internal/tokens/fab_secondary_container_tokens.g.dart';
import '../internal/tokens/filled_button_tokens.g.dart';
import '../internal/tokens/keys.g.dart';
import '../internal/tokens/scrim_tokens.g.dart';
import '../parts/style_layers.dart';
import 'overlays.dart' show ExpressiveBackHandle;
import '../parts/child_widgets.dart';

import 'package:ui_core/ui_core.dart';

import '../glyphs.dart';
import '../parts/corners.dart';

// ---------------------------------------------------------------------------
// Styles and sizes
// ---------------------------------------------------------------------------

/// The colours of a floating action button.
enum ExpressiveFabColor {
  /// A light main colour: the default.
  primaryContainer(
    ExpressiveFabPrimaryContainerTokens.containerColor,
    ExpressiveFabPrimaryContainerTokens.iconColor,
  ),

  /// A light secondary colour.
  secondaryContainer(
    ExpressiveFabSecondaryContainerTokens.containerColor,
    ExpressiveFabSecondaryContainerTokens.iconColor,
  ),

  /// A light tertiary colour.
  tertiaryContainer(
    ExpressiveColorRole.tertiaryContainer,
    ExpressiveColorRole.onTertiaryContainer,
  ),

  /// The main colour.
  primary(ExpressiveColorRole.primary, ExpressiveColorRole.onPrimary),

  /// The secondary colour.
  secondary(ExpressiveColorRole.secondary, ExpressiveColorRole.onSecondary),

  /// The tertiary colour.
  tertiary(ExpressiveColorRole.tertiary, ExpressiveColorRole.onTertiary);

  const ExpressiveFabColor(this.container, this.content);

  /// The background colour.
  final ExpressiveColorRole container;

  /// The colour of the icon and the label.
  final ExpressiveColorRole content;
}

/// The background, and the colour of the icon; weaker while disabled.
(Color, Color) _fabInk(
  ExpressiveColorScheme colors,
  ExpressiveFabColor color, {
  required bool enabled,
}) => enabled
    ? (colors.role(color.container), colors.role(color.content))
    : (
        colors
            .role(ExpressiveFilledButtonTokens.disabledContainerColor)
            .withValues(
              alpha: ExpressiveFilledButtonTokens.disabledContainerOpacity,
            ),
        colors
            .role(ExpressiveFilledButtonTokens.disabledLabelTextColor)
            .withValues(
              alpha: ExpressiveFilledButtonTokens.disabledLabelTextOpacity,
            ),
      );

/// The size of a floating action button.
enum ExpressiveFabSize {
  /// 56.
  standard,

  /// 80.
  medium,

  /// 96.
  large,
}

/// The shadow in each state.
ExpressiveStateElevation _elevation({required bool lowered}) => lowered
    ? const ExpressiveStateElevation(
        rest: ExpressiveExtendedFabPrimaryTokens.loweredContainerElevation,
        pressed:
            ExpressiveExtendedFabPrimaryTokens.loweredPressedContainerElevation,
        focused:
            ExpressiveExtendedFabPrimaryTokens.loweredFocusContainerElevation,
        hovered:
            ExpressiveExtendedFabPrimaryTokens.loweredHoverContainerElevation,
        disabled: ExpressiveElevationLevel.level0,
      )
    : const ExpressiveStateElevation(
        rest: ExpressiveFabPrimaryContainerTokens.containerElevation,
        pressed: ExpressiveFabPrimaryContainerTokens.pressedContainerElevation,
        focused: ExpressiveFabPrimaryContainerTokens.focusedContainerElevation,
        hovered: ExpressiveFabPrimaryContainerTokens.hoveredContainerElevation,
        disabled: ExpressiveElevationLevel.level0,
      );

/// How the shadow changes.
const ExpressiveMotionKey _elevationMotion = ExpressiveMotionKey.fastEffects;

/// The sizes of the button.
({double side, double icon, ExpressiveShapeKey shape}) _fabGeometry(
  ExpressiveFabSize size,
) => switch (size) {
  ExpressiveFabSize.standard => (
    side: ExpressiveFabBaselineTokens.containerHeight,
    icon: ExpressiveFabBaselineTokens.iconSize,
    shape: ExpressiveFabBaselineTokens.containerShape,
  ),
  ExpressiveFabSize.medium => (
    side: ExpressiveFabMediumTokens.containerHeight,
    icon: ExpressiveFabMediumTokens.iconSize,
    shape: ExpressiveFloatingActionButtonBehavior.mediumShape,
  ),
  ExpressiveFabSize.large => (
    side: ExpressiveFabLargeTokens.containerHeight,
    icon: ExpressiveFloatingActionButtonBehavior.largeIconSize,
    shape: ExpressiveFabLargeTokens.containerShape,
  ),
};

/// The sizes of the button with a label.
({
  double height,
  double icon,
  double leading,
  double trailing,
  double gap,
  ExpressiveShapeKey shape,
  ExpressiveTypeKey text,
})
_extendedGeometry(ExpressiveFabSize size) => switch (size) {
  ExpressiveFabSize.standard => (
    height: ExpressiveExtendedFabSmallTokens.containerHeight,
    icon: ExpressiveExtendedFabSmallTokens.iconSize,
    leading: ExpressiveExtendedFabSmallTokens.leadingSpace,
    trailing: ExpressiveExtendedFabSmallTokens.trailingSpace,
    gap: ExpressiveExtendedFabSmallTokens.iconLabelSpace,
    shape: ExpressiveExtendedFabSmallTokens.containerShape,
    // `SmallExtendedFabTextStyle = TypographyKeyTokens.TitleMedium`.
    text: ExpressiveTypeKey.titleMedium,
  ),
  ExpressiveFabSize.medium => (
    height: ExpressiveExtendedFabMediumTokens.containerHeight,
    icon: ExpressiveExtendedFabMediumTokens.iconSize,
    leading: ExpressiveExtendedFabMediumTokens.leadingSpace,
    trailing: ExpressiveExtendedFabMediumTokens.trailingSpace,
    gap: ExpressiveFloatingActionButtonBehavior.mediumExtendedFabIconPadding,
    shape: ExpressiveFloatingActionButtonBehavior.mediumExtendedFabShape,
    // `MediumExtendedFabTextStyle = TypographyKeyTokens.TitleLarge`.
    text: ExpressiveTypeKey.titleLarge,
  ),
  ExpressiveFabSize.large => (
    height: ExpressiveExtendedFabLargeTokens.containerHeight,
    icon: ExpressiveExtendedFabLargeTokens.iconSize,
    leading: ExpressiveExtendedFabLargeTokens.leadingSpace,
    trailing: ExpressiveExtendedFabLargeTokens.trailingSpace,
    gap: ExpressiveFloatingActionButtonBehavior.largeExtendedFabIconPadding,
    shape: ExpressiveExtendedFabLargeTokens.containerShape,
    // `LargeExtendedFabTextStyle = TypographyKeyTokens.HeadlineSmall`.
    text: ExpressiveTypeKey.headlineSmall,
  ),
};

// ---------------------------------------------------------------------------
// FAB
// ---------------------------------------------------------------------------

/// A floating button for the one main action of a page.
///
/// In an `ExpressiveAppShell`, give the action to its `action` instead, which
/// places the button for you.
class ExpressiveFloatingActionButton extends StatelessWidget {
  /// A floating button with [icon].
  const ExpressiveFloatingActionButton({
    required this.icon,
    required this.onPressed,
    this.style,
    this.semanticLabel,
    this.size = ExpressiveFabSize.standard,
    this.color = ExpressiveFabColor.primaryContainer,
    this.lowered = false,
    this.tooltip,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : label = null,
       expanded = true,
       mark = null;

  /// A floating button with an icon and a [label].
  ///
  /// While [expanded] is false, only the icon is shown. An
  /// [ExpressiveFabScrollExpansion] changes it when the page is scrolled.
  const ExpressiveFloatingActionButton.extended({
    required this.icon,
    required Widget this.label,
    required this.onPressed,
    this.style,
    this.expanded = true,
    this.size = ExpressiveFabSize.standard,
    this.color = ExpressiveFabColor.primaryContainer,
    this.lowered = false,
    this.tooltip,
    this.focusNode,
    this.autofocus = false,
    this.mark,
    super.key,
  }) : semanticLabel = null;

  /// The icon, such as an [Icon] with one of [ExpressiveSymbols].
  final Widget icon;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// A label beside the icon; null for a button with only an icon.
  final Widget? label;

  /// Whether the label is shown.
  final bool expanded;

  /// A widget in place of the icon, such as a logo, for a button with a
  /// [label].
  final Widget? mark;

  /// Its style, over [ExpressiveThemeData.floatingActionButtonTheme].
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// The name for a screen reader, such as `New message`. With a [label] it
  /// isn't needed.
  final String? semanticLabel;

  /// The size.
  final ExpressiveFabSize size;

  /// The colours.
  final ExpressiveFabColor color;

  /// Whether its shadow is lower, for a button over something that already
  /// floats.
  final bool lowered;

  /// The text of its tooltip.
  final String? tooltip;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    if (label != null) return _buildExtended(context);
    final t = context.expressiveTheme;
    final g = _fabGeometry(size);
    final (container, content) = _fabInk(
      t.colors,
      color,
      enabled: onPressed != null,
    );
    return ExpressivePressable(
      style: style,
      componentStyle: t.floatingActionButtonTheme,
      shapes: ExpressivePressShapes.all(t.shapes.of(g.shape)),
      motion: ExpressiveFloatingActionButtonBehavior.expandSizeMotion,
      color: container,
      contentColor: content,
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      tooltip: tooltip,
      elevation: _elevation(lowered: lowered),
      elevationMotion: _elevationMotion,
      tonalElevation: ExpressiveFabPrimaryContainerTokens.containerElevation,
      focusNode: focusNode,
      autofocus: autofocus,
      child: ExpressiveStyledContent(
        minimumSize: Size.square(g.side),
        iconSize: g.icon,
        child: expressivePlainIconChild(icon),
      ),
    );
  }

  Widget _buildExtended(BuildContext context) {
    final t = context.expressiveTheme;
    final g = _extendedGeometry(size);
    final (container, content) = _fabInk(
      t.colors,
      color,
      enabled: onPressed != null,
    );
    return ExpressivePressable(
      style: style,
      componentStyle: t.floatingActionButtonTheme,
      shapes: ExpressivePressShapes.all(t.shapes.of(g.shape)),
      motion: ExpressiveFloatingActionButtonBehavior.expandSizeMotion,
      color: container,
      contentColor: content,
      onPressed: onPressed,
      semanticLabel: expressiveChildText(label),
      tooltip: tooltip,
      elevation: _elevation(lowered: lowered),
      elevationMotion: _elevationMotion,
      tonalElevation: ExpressiveFabPrimaryContainerTokens.containerElevation,
      focusNode: focusNode,
      autofocus: autofocus,
      child: _ExpandTransition(
        expanded: expanded,
        builder: (context, width, alpha) {
          // Compose drops the label once the collapse has settled.
          final collapsed = !expanded && width == 0 && alpha == 0;
          return _ExtendedWidth(
            progress: width,
            minWidth: g.height,
            child: ExpressiveStyledContent(
              minimumSize: Size.square(g.height),
              iconSize: g.icon,
              textStyle: t.type.of(g.text),
              padding: EdgeInsetsDirectional.only(
                start: g.leading,
                end: g.trailing,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (mark case final mark?)
                    // Decoration: the FAB announces its label, not the mark.
                    ExcludeSemantics(
                      child: SizedBox.square(dimension: g.icon, child: mark),
                    )
                  else
                    expressivePlainIconChild(icon),
                  if (!collapsed)
                    Flexible(
                      child: ExcludeSemantics(
                        child: Opacity(
                          opacity: alpha.clamp(0.0, 1.0),
                          child: Padding(
                            padding: EdgeInsetsDirectional.only(start: g.gap),
                            child: expressiveCapLabel(
                              expressiveTextChild(
                                label!,
                                maxLines: 1,
                                softWrap: false,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: true))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<ExpressiveFabSize>(
          'size',
          size,
          defaultValue: ExpressiveFabSize.standard,
        ),
      )
      ..add(
        EnumProperty<ExpressiveFabColor>(
          'color',
          color,
          defaultValue: ExpressiveFabColor.primaryContainer,
        ),
      )
      ..add(FlagProperty('lowered', value: lowered, ifTrue: 'lowered'))
      ..add(StringProperty('tooltip', tooltip, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

// ---------------------------------------------------------------------------
// Extended FAB
// ---------------------------------------------------------------------------

/// When the change of width is over.
final Tolerance _transitionTolerance = Tolerance(
  distance: 1 / 100,
  velocity: rawSpringTolerance.velocity,
);

/// The timing with which the items of the menu appear, one after the other.
class _StaggerSimulation extends Simulation {
  _StaggerSimulation(
    SpringDescription spring,
    double from,
    double to,
    double velocity,
  ) : _spring = rawSpringSimulation(
        spring,
        from: from,
        to: to,
        velocity: velocity,
      ),
      _to = to {
    const step = Duration.millisecondsPerSecond;
    var ms = 0;
    while (!_spring.isDone(ms / step) &&
        (_spring.x((ms + 1) / step) - to).abs() > _staggerThreshold) {
      ms++;
    }
    _settle = ms / step;
  }

  /// One item.
  static const double _staggerThreshold = 1;

  final SpringSimulation _spring;
  final double _to;
  late final double _settle;

  @override
  double x(double time) => time >= _settle ? _to : _spring.x(time);

  @override
  double dx(double time) => time >= _settle ? 0 : _spring.dx(time);

  @override
  bool isDone(double time) => time >= _settle;
}

/// The change between the button with its label and the button without it.
class _ExpandTransition extends StatefulWidget {
  const _ExpandTransition({required this.expanded, required this.builder});

  final bool expanded;
  final Widget Function(BuildContext context, double width, double alpha)
  builder;

  @override
  State<_ExpandTransition> createState() => _ExpandTransitionState();
}

class _ExpandTransitionState extends State<_ExpandTransition>
    with TickerProviderStateMixin {
  late final AnimationController _width = AnimationController.unbounded(
    vsync: this,
    value: widget.expanded ? 1 : 0,
  );
  late final AnimationController _alpha = AnimationController.unbounded(
    vsync: this,
    value: widget.expanded ? 1 : 0,
  );
  late final Listenable _both = Listenable.merge([_width, _alpha]);

  @override
  void didUpdateWidget(_ExpandTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.expanded == oldWidget.expanded) return;
    final motion = ExpressiveMotion.of(context);
    final target = widget.expanded ? 1.0 : 0.0;
    _width.springTo(
      target,
      motion.spring(ExpressiveFloatingActionButtonBehavior.expandSizeMotion),
      tolerance: _transitionTolerance,
    );
    _alpha.springTo(
      target,
      motion.spring(ExpressiveFloatingActionButtonBehavior.expandOpacityMotion),
      tolerance: _transitionTolerance,
    );
  }

  @override
  void dispose() {
    _width.dispose();
    _alpha.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _both,
    builder: (context, _) =>
        widget.builder(context, _width.value, _alpha.value),
  );
}

/// A width between that of the icon alone and that of the whole button.
class _ExtendedWidth extends SingleChildRenderObjectWidget {
  const _ExtendedWidth({
    required this.progress,
    required this.minWidth,
    required super.child,
  });

  final double progress;
  final double minWidth;

  @override
  _RenderExtendedWidth createRenderObject(BuildContext context) =>
      _RenderExtendedWidth(progress, minWidth, Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderExtendedWidth renderObject,
  ) {
    renderObject
      ..progress = progress
      ..minWidth = minWidth
      ..textDirection = Directionality.of(context);
  }
}

class _RenderExtendedWidth extends RenderShiftedBox {
  _RenderExtendedWidth(this._progress, this._minWidth, this._textDirection)
    : super(null);

  double _progress;
  set progress(double value) {
    if (value == _progress) return;
    _progress = value;
    markNeedsLayout();
  }

  double _minWidth;
  set minWidth(double value) {
    if (value == _minWidth) return;
    _minWidth = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  double _widthFor(double natural) =>
      math.max(0, _minWidth + (natural - _minWidth) * _progress);

  @override
  double computeMinIntrinsicWidth(double height) =>
      _widthFor(child?.getMaxIntrinsicWidth(height) ?? 0);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _widthFor(child?.getMaxIntrinsicWidth(height) ?? 0);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final natural = child.getDryLayout(
      BoxConstraints(
        maxWidth: constraints.maxWidth,
        maxHeight: constraints.maxHeight,
      ),
    );
    return constraints.constrain(
      Size(_widthFor(natural.width), natural.height),
    );
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(
      BoxConstraints(
        maxWidth: constraints.maxWidth,
        maxHeight: constraints.maxHeight,
      ),
      parentUsesSize: true,
    );
    size = constraints.constrain(
      Size(_widthFor(child.size.width), child.size.height),
    );
    final dy = (size.height - child.size.height) / 2;
    final dx = _textDirection == TextDirection.rtl
        ? size.width - child.size.width
        : 0.0;
    (child.parentData! as BoxParentData).offset = Offset(dx, dy);
  }
}

/// Hides the label of a floating action button while the page is scrolled down,
/// and shows it when it is scrolled up.
///
/// [child] is what scrolls. [builder] puts it and the button together, usually
/// in a `Stack`.
class ExpressiveFabScrollExpansion extends StatefulWidget {
  /// Follows how [child] is scrolled.
  const ExpressiveFabScrollExpansion({
    required this.builder,
    required this.child,
    super.key,
  });

  /// Builds the page. `expanded` is whether the button shows its label.
  final Widget Function(BuildContext context, bool expanded, Widget child)
  builder;

  /// What scrolls.
  final Widget child;

  @override
  State<ExpressiveFabScrollExpansion> createState() =>
      _ExpressiveFabScrollExpansionState();
}

class _ExpressiveFabScrollExpansionState
    extends State<ExpressiveFabScrollExpansion> {
  bool _expanded = true;

  bool _onScroll(ScrollUpdateNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    final delta = n.scrollDelta ?? 0;
    final expanded = n.metrics.pixels <= n.metrics.minScrollExtent
        ? true
        : delta > 0
        ? false
        : delta < 0
        ? true
        : _expanded;
    if (expanded != _expanded) setState(() => _expanded = expanded);
    return false;
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    _expanded,
    NotificationListener<ScrollUpdateNotification>(
      onNotification: _onScroll,
      child: widget.child,
    ),
  );
}

// ---------------------------------------------------------------------------
// FAB menu
// ---------------------------------------------------------------------------

/// One action in an [ExpressiveFabMenu].
@immutable
class ExpressiveFabMenuItem {
  /// An action with an icon and a label.
  const ExpressiveFabMenuItem({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.style,
    this.key,
  });

  /// Its style, over the menu's [ExpressiveFabMenu.itemStyle].
  ///
  /// Doesn't use `corners`, `padding`, `minimumSize`, `textStyle` and
  /// `iconSize`. Also uses `mouseCursor` and `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// The icon, such as an [Icon] with one of [ExpressiveSymbols].
  final Widget icon;

  /// The label.
  final Widget label;

  /// Called when pressed. The menu then closes.
  final void Function(BuildContext context) onPressed;

  /// A key for the item, such as for a tour.
  final Key? key;
}

/// The colours of a menu: a light one for the closed button and the items, and
/// a strong one for the open button.
enum ExpressiveFabMenuColor {
  /// The main colour.
  primary(
    ExpressiveColorRole.primaryContainer,
    ExpressiveColorRole.onPrimaryContainer,
    ExpressiveColorRole.primary,
    ExpressiveColorRole.onPrimary,
  ),

  /// The secondary colour.
  secondary(
    ExpressiveColorRole.secondaryContainer,
    ExpressiveColorRole.onSecondaryContainer,
    ExpressiveColorRole.secondary,
    ExpressiveColorRole.onSecondary,
  ),

  /// The tertiary colour.
  tertiary(
    ExpressiveColorRole.tertiaryContainer,
    ExpressiveColorRole.onTertiaryContainer,
    ExpressiveColorRole.tertiary,
    ExpressiveColorRole.onTertiary,
  ),

  /// The strong main colour for everything, for a page on which the light one
  /// is hard to see.
  vibrant(
    ExpressiveColorRole.primary,
    ExpressiveColorRole.onPrimary,
    ExpressiveColorRole.primary,
    ExpressiveColorRole.onPrimary,
  );

  const ExpressiveFabMenuColor(
    this.container,
    this.onContainer,
    this.open,
    this.onOpen,
  );

  /// The background of the closed button and of the items.
  final ExpressiveColorRole container;

  /// The icons and labels on [container].
  final ExpressiveColorRole onContainer;

  /// The background of the open button.
  final ExpressiveColorRole open;

  /// The icon of the open button.
  final ExpressiveColorRole onOpen;
}

/// A floating action button that opens a few actions above it.
///
/// Use one on a page, with two to five actions. It keeps by itself whether it
/// is open, or you give it [expanded] and [onExpandedChanged]. An action,
/// Escape or the back button closes it.
class ExpressiveFabMenu extends StatefulWidget {
  /// A button with [icon] that opens [items].
  const ExpressiveFabMenu({
    required this.icon,
    required this.items,
    this.semanticLabel,
    this.closeIcon = const ExpressiveGlyph(RawGlyph.close),
    this.expanded,
    this.initiallyExpanded = false,
    this.onExpandedChanged,
    this.size = ExpressiveFabSize.standard,
    this.color = ExpressiveFabMenuColor.primary,
    this.alignment = CrossAxisAlignment.end,
    this.padded = true,
    this.overlayItems = false,
    this.scrim = false,
    this.buttonKey,
    this.style,
    this.itemStyle,
    super.key,
  }) : assert(
         alignment == CrossAxisAlignment.start ||
             alignment == CrossAxisAlignment.center ||
             alignment == CrossAxisAlignment.end,
         'A FAB menu aligns its items start, center or end.',
       ),
       assert(
         !scrim || overlayItems,
         'A FAB menu dims the screen only when its items open in the '
         'overlay (overlayItems: true).',
       );

  /// The style of the button, over
  /// [ExpressiveThemeData.floatingActionButtonTheme].
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// The style of all items, below each item's own.
  final ExpressiveComponentThemeData? itemStyle;

  /// The icon while closed.
  final Widget icon;

  /// The actions, from top to bottom.
  final List<ExpressiveFabMenuItem> items;

  /// The name of the button for a screen reader, such as `Create`.
  final String? semanticLabel;

  /// The icon while open.
  final Widget closeIcon;

  /// Whether it is open, when you keep that yourself.
  final bool? expanded;

  /// Whether it is open at the start, when it keeps that itself.
  final bool initiallyExpanded;

  /// Called when the user opens or closes it.
  final ValueChanged<bool>? onExpandedChanged;

  /// The size of the closed button. The open one is always 56.
  final ExpressiveFabSize size;

  /// The colours.
  final ExpressiveFabMenuColor color;

  /// On which side the items and the button line up.
  final CrossAxisAlignment alignment;

  /// Whether there is a space of 16 around it. Set it to false when the widget
  /// around it has that already.
  final bool padded;

  /// Whether the items open over the page instead of in the menu's own space,
  /// so that the menu never takes more space than its button.
  final bool overlayItems;

  /// Whether the page is dimmed while it is open. A tap there closes the menu.
  /// It needs [overlayItems].
  final bool scrim;

  /// A key for the button, such as for a tour.
  final Key? buttonKey;

  /// Wraps its widgets in a test.
  @visibleForTesting
  static Widget Function(String part, Widget child)? debugPartWrapper;

  @override
  State<ExpressiveFabMenu> createState() => _ExpressiveFabMenuState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'itemStyle',
          itemStyle,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(IterableProperty<ExpressiveFabMenuItem>('items', items))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>(
          'closeIcon',
          closeIcon,
          defaultValue: const ExpressiveGlyph(RawGlyph.close),
        ),
      )
      ..add(
        DiagnosticsProperty<bool?>('expanded', expanded, defaultValue: null),
      )
      ..add(
        FlagProperty(
          'initiallyExpanded',
          value: initiallyExpanded,
          ifTrue: 'initiallyExpanded',
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<bool>?>.has(
          'onExpandedChanged',
          onExpandedChanged,
        ),
      )
      ..add(
        EnumProperty<ExpressiveFabSize>(
          'size',
          size,
          defaultValue: ExpressiveFabSize.standard,
        ),
      )
      ..add(
        EnumProperty<ExpressiveFabMenuColor>(
          'color',
          color,
          defaultValue: ExpressiveFabMenuColor.primary,
        ),
      )
      ..add(
        DiagnosticsProperty<CrossAxisAlignment>(
          'alignment',
          alignment,
          defaultValue: CrossAxisAlignment.end,
        ),
      )
      ..add(DiagnosticsProperty<bool>('padded', padded, defaultValue: true))
      ..add(
        FlagProperty(
          'overlayItems',
          value: overlayItems,
          ifTrue: 'overlayItems',
        ),
      )
      ..add(FlagProperty('scrim', value: scrim, ifTrue: 'scrim'))
      ..add(
        DiagnosticsProperty<Key?>('buttonKey', buttonKey, defaultValue: null),
      );
  }
}

class _ExpressiveFabMenuState extends State<ExpressiveFabMenu>
    with TickerProviderStateMixin {
  late bool _own = widget.initiallyExpanded;
  bool get _expanded => widget.expanded ?? _own;

  /// How far it is open, from 0 to 1.
  late final AnimationController _toggle = AnimationController.unbounded(
    vsync: this,
    value: _expanded ? 1 : 0,
  );

  /// How many items are shown, counted from the bottom.
  late final AnimationController _stagger = AnimationController.unbounded(
    vsync: this,
    value: _expanded ? widget.items.length.toDouble() : 0,
  );

  final List<AnimationController> _widths = <AnimationController>[];
  final List<AnimationController> _alphas = <AnimationController>[];
  final List<double> _targets = <double>[];
  final List<FocusNode> _itemFocus = <FocusNode>[];
  final FocusNode _toggleFocus = FocusNode(
    debugLabel: 'ExpressiveFabMenu toggle',
  );

  /// Whether the keyboard is choosing the item, and not the pointer.
  bool _keysLead = false;

  /// The item under the pointer, or null.
  int? _pointerOn;

  /// The item to which the pointer moved the focus.
  FocusNode? _pointerFocus;
  final Set<int> _pending = <int>{};
  bool _startScheduled = false;

  /// Where the items are placed when they open over the page.
  final LayerLink _anchor = LayerLink();
  final OverlayPortalController _portal = OverlayPortalController();

  late final ExpressiveBackHandle _back = ExpressiveBackHandle(
    onBack: () => _request(false),
    onEscape: _escape,
  );

  int get _shown => _stagger.value.truncate().clamp(0, widget.items.length);

  @override
  void initState() {
    super.initState();
    _syncItems();
    _stagger.addListener(_staggered);
    _portal.show();
  }

  void _syncItems() {
    final n = widget.items.length;
    final shown = _shown;
    while (_widths.length < n) {
      final i = _widths.length;
      final visible = i >= n - shown ? 1.0 : 0.0;
      _widths.add(AnimationController.unbounded(vsync: this, value: visible));
      _alphas.add(AnimationController.unbounded(vsync: this, value: visible));
      _targets.add(visible);
      _itemFocus.add(
        FocusNode(debugLabel: 'ExpressiveFabMenu item $i')
          ..addListener(_focusMoved),
      );
    }
    while (_widths.length > n) {
      _widths.removeLast().dispose();
      _alphas.removeLast().dispose();
      _targets.removeLast();
      _itemFocus.removeLast().dispose();
    }
  }

  /// Shows or hides each item when its turn comes.
  void _focusMoved() {
    if (!mounted) return;
    setState(() {
      for (final f in _itemFocus) {
        if (f.hasPrimaryFocus && f != _pointerFocus) _keysLead = true;
      }
    });
  }

  /// Gives the focus back to the button when the menu closes.
  void _giveBackFocus() {
    if (!_itemFocus.any((f) => f.hasFocus)) return;
    if (!(ModalRoute.isCurrentOf(context) ?? true)) return;
    _toggleFocus.requestFocus();
  }

  void _staggered() {
    final n = widget.items.length;
    final shown = _shown;
    for (var i = 0; i < n; i++) {
      final target = i >= n - shown ? 1.0 : 0.0;
      if (_targets[i] == target) continue;
      _targets[i] = target;
      _pending.add(i);
    }
    if (_pending.isEmpty || _startScheduled) return;
    _startScheduled = true;
    WidgetsBinding.instance.scheduleFrameCallback((_) {
      _startScheduled = false;
      if (mounted) _startItems();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _startItems() {
    final motion = ExpressiveMotion.of(context);
    for (final i in _pending) {
      if (i >= _widths.length) continue;
      _widths[i].springTo(
        _targets[i],
        motion.spring(
          ExpressiveFloatingActionButtonMenuBehavior.itemWidthMotion,
        ),
        tolerance: _transitionTolerance,
      );
      _alphas[i].springTo(
        _targets[i],
        motion.spring(
          ExpressiveFloatingActionButtonMenuBehavior.itemAlphaMotion,
        ),
        tolerance: _transitionTolerance,
      );
    }
    _pending.clear();
  }

  @override
  void didUpdateWidget(ExpressiveFabMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items.length != widget.items.length) {
      _syncItems();
      _staggered();
    }
    final was = oldWidget.expanded ?? _own;
    if (widget.expanded != null && widget.expanded != was) {
      if (widget.expanded!) {
        _keysLead = false;
        _pointerOn = null;
        _pointerFocus = null;
      } else {
        _giveBackFocus();
      }
      _run(widget.expanded!);
    }
  }

  @override
  void dispose() {
    _back.dispose();
    _stagger.removeListener(_staggered);
    _toggle.dispose();
    _stagger.dispose();
    for (final c in <AnimationController>[..._widths, ..._alphas]) {
      c.dispose();
    }
    for (final f in _itemFocus) {
      f
        ..removeListener(_focusMoved)
        ..dispose();
    }
    _toggleFocus.dispose();
    super.dispose();
  }

  void _run(bool expanded) {
    final motion = ExpressiveMotion.of(context);
    // Compose's thresholds: `animateFloatAsState`'s default 0.01 for the
    // toggle, and `visibilityThreshold = 1` (one item) for the stagger
    // ([_StaggerSimulation]).
    _toggle.springTo(
      expanded ? 1 : 0,
      motion.spring(ExpressiveFloatingActionButtonMenuBehavior.toggleMotion),
      tolerance: _transitionTolerance,
    );
    _stagger.animateWith(
      _StaggerSimulation(
        motion.spring(ExpressiveFloatingActionButtonMenuBehavior.staggerMotion),
        _stagger.value,
        expanded ? widget.items.length.toDouble() : 0,
        _stagger.velocity,
      ),
    );
  }

  void _request(bool expanded) {
    if (expanded == _expanded) return;
    // Closing lets the back go at once, so a pop right after reaches the
    // page; the rebuild holds it again if a caller keeps the menu open.
    if (!expanded) {
      _back.release();
      _giveBackFocus();
    }
    setState(() {
      if (widget.expanded == null) _own = expanded;
      if (expanded) {
        _keysLead = false;
        _pointerOn = null;
        _pointerFocus = null;
      }
    });
    if (widget.expanded == null) _run(expanded);
    widget.onExpandedChanged?.call(expanded);
  }

  @override
  Widget build(BuildContext context) {
    _back.sync(context, open: _expanded);
    final t = context.expressiveTheme;
    final horizontal = widget.padded
        ? ExpressiveFloatingActionButtonMenuBehavior.paddingHorizontal
        : 0.0;
    final bottom = widget.padded
        ? ExpressiveFloatingActionButtonMenuBehavior.buttonPaddingBottom
        : 0.0;
    final button = _button(t);
    // Compose spaces the items by `FabMenuItemSpacingVertical.roundToPx()`:
    // whole device pixels.
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final spacing =
        (ExpressiveFabMenuBaselineTokens.listItemBetweenSpace * dpr)
            .roundToDouble() /
        dpr;
    Widget items() => FocusTraversalGroup(
      policy: ReadingOrderTraversalPolicy(
        requestFocusCallback: FocusTraversalGroup.maybeOf(context)
            ?.requestFocusCallback,
      ),
      // A key among the items: the keys' item is the lit one. Escape
      // closes the menu, as Back does.
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onKeyEvent: (node, event) {
          if (_escapes(event)) return KeyEventResult.handled;
          if (event is! KeyUpEvent &&
              !_keysLead &&
              !_modifiers.contains(event.logicalKey)) {
            setState(() {
              _keysLead = true;
              _pointerFocus = null;
            });
          }
          return KeyEventResult.ignored;
        },
        child: Semantics(
          // Compose reads the items before the toggle
          // (`traversalIndex = -0.9f`).
          sortKey: const OrdinalSortKey(-0.9),
          explicitChildNodes: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: widget.alignment,
            children: <Widget>[
              for (var i = 0; i < widget.items.length; i++) ...[
                if (i > 0) SizedBox(height: spacing),
                _item(t, i),
              ],
            ],
          ),
        ),
      ),
    );
    final itemMotion = Listenable.merge(<Listenable>[..._widths, ..._alphas]);
    if (widget.overlayItems) {
      final (Alignment target, Alignment follower) = switch (widget.alignment) {
        CrossAxisAlignment.start => (Alignment.topLeft, Alignment.bottomLeft),
        CrossAxisAlignment.center => (
          Alignment.topCenter,
          Alignment.bottomCenter,
        ),
        _ => (Alignment.topRight, Alignment.bottomRight),
      };
      final rtl = Directionality.of(context) == TextDirection.rtl;
      Alignment flip(Alignment a) => rtl ? Alignment(-a.x, a.y) : a;
      final followItems = Align(
        alignment: AlignmentDirectional.topStart,
        child: CompositedTransformFollower(
          link: _anchor,
          showWhenUnlinked: false,
          targetAnchor: flip(target),
          followerAnchor: flip(follower),
          offset: const Offset(
            0,
            -ExpressiveFabMenuBaselineTokens.closeButtonBetweenSpace,
          ),
          child: AnimatedBuilder(
            animation: itemMotion,
            builder: (context, _) => _alphas.any((a) => a.value != 0)
                ? items()
                : const SizedBox.shrink(),
          ),
        ),
      );
      final scrim = widget.scrim;
      return Padding(
        padding: EdgeInsetsDirectional.only(
          start: horizontal,
          end: horizontal,
          bottom: bottom,
        ),
        child: CompositedTransformTarget(
          link: _anchor,
          // A node of its own holds what is over the page: with something else
          // over it too, such as a tour, a screen reader lost the toggle.
          child: Semantics(
            container: scrim,
            child: OverlayPortal(
              controller: _portal,
              overlayChildBuilder: (context) => !scrim
                  ? followItems
                  : Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        _scrim(t),
                        followItems,
                        // Above the scrim, the toggle stands where its box
                        // holds its place.
                        Align(
                          alignment: AlignmentDirectional.topStart,
                          child: CompositedTransformFollower(
                            link: _anchor,
                            showWhenUnlinked: false,
                            child: button,
                          ),
                        ),
                      ],
                    ),
              child: scrim ? SizedBox.fromSize(size: _boxSize) : button,
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: horizontal,
        end: horizontal,
        bottom: bottom,
      ),
      child: AnimatedBuilder(
        animation: itemMotion,
        builder: (context, button) {
          // Compose keeps every item laid out (a hidden one zero wide) but
          // clips the column to zero height until an item shows.
          final anyVisible = _alphas.any((a) => a.value != 0);
          // Compose clamps the menu to its constraints and scrolls the
          // items when they do not fit.
          return LayoutBuilder(
            builder: (context, constraints) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: widget.alignment,
              children: <Widget>[
                if (anyVisible) ...<Widget>[
                  if (constraints.hasBoundedHeight)
                    Flexible(
                      child: SingleChildScrollView(
                        primary: false,
                        child: items(),
                      ),
                    )
                  else
                    items(),
                  const SizedBox(
                    height:
                        ExpressiveFabMenuBaselineTokens.closeButtonBetweenSpace,
                  ),
                ] else
                  ClipRect(
                    child: SizedBox(
                      height: 0,
                      child: OverflowBox(
                        fit: OverflowBoxFit.deferToChild,
                        alignment: AlignmentDirectional.topCenter,
                        minHeight: 0,
                        maxHeight: double.infinity,
                        child: items(),
                      ),
                    ),
                  ),
                button!,
              ],
            ),
          );
        },
        child: button,
      ),
    );
  }

  /// The size of the closed button.
  Size get _boxSize {
    final t = context.expressiveTheme;
    final visual = t.floatingActionButtonTheme.layeredUnder(widget.style);
    final states = <WidgetState>{if (_expanded) WidgetState.selected};
    final geometry = _fabGeometry(widget.size);
    final shape = visual.outlineIn(t, states);
    final outline = expressiveStyleOutline(visual.outline, states);
    final side =
        expressiveStyleSide(visual.side, states) ??
        BorderSide.none.copyWith(
          color: outline,
          style: outline == null ? null : BorderStyle.solid,
        );
    final inset =
        shape
            ?.copyWith(side: side)
            .dimensions
            .resolve(Directionality.of(context)) ??
        EdgeInsets.all(side.strokeInset);
    final padding = (visual.padding?.resolve(states) ?? EdgeInsets.zero)
        .resolve(Directionality.of(context));
    final icon = visual.iconSize?.resolve(states) ?? geometry.icon;
    final minimum = visual.minimumSize?.resolve(states);
    return Size(
      math.max(
        minimum?.width ?? t.density.width(geometry.side),
        icon + inset.horizontal + padding.horizontal,
      ),
      math.max(
        minimum?.height ?? t.density.height(geometry.side),
        icon + inset.vertical + padding.vertical,
      ),
    );
  }

  /// Dims the page behind the open menu.
  Widget _scrim(ExpressiveThemeData t) => AnimatedBuilder(
    animation: _toggle,
    builder: (context, _) {
      final shown = _toggle.value.clamp(0.0, 1.0);
      if (shown == 0 && !_expanded) return const SizedBox.shrink();
      final expanded = _expanded;
      return IgnorePointer(
        ignoring: !expanded,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: () => _request(false),
          child: ColoredBox(
            color: t.colors
                .role(ExpressiveScrimTokens.containerColor)
                .withValues(
                  alpha: ExpressiveScrimTokens.containerOpacity * shown,
                ),
          ),
        ),
      );
    },
  );

  Widget _item(ExpressiveThemeData t, int i) {
    final item = widget.items[i];
    final alpha = _alphas[i].value;
    final visible = alpha != 0;
    final align = switch (widget.alignment) {
      CrossAxisAlignment.start => AlignmentDirectional.centerStart,
      CrossAxisAlignment.center => AlignmentDirectional.center,
      _ => AlignmentDirectional.centerEnd,
    };
    final label = _debugWrap(
      'item-$i-label',
      expressiveCapLabel(
        expressiveTextChild(
          item.label,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
    final style = (widget.itemStyle ?? const ExpressiveComponentThemeData())
        .layeredUnder(item.style);
    final own = t.floatingActionButtonTheme.layeredUnder(style);
    final content = t.colors.role(widget.color.onContainer);
    // One lit item: with the keys among the items, the focused one (the
    // keys' with the focus indicator, else the pointer's, which moved the
    // focus there); else the one the pointer moved over. Its layer is the
    // item's own colour, so a pointer resting on an item the keys left
    // lights nothing; a press keeps its ripple.
    final keysIn = _itemFocus.any((f) => f.hasPrimaryFocus);
    final focused = _itemFocus[i].hasPrimaryFocus;
    final ring = visible && keysIn && focused && _keysLead;
    final plate = visible && (keysIn ? focused && !_keysLead : _pointerOn == i);
    final layer = ring || plate
        ? own.overlayColor?.resolve({
                ring ? WidgetState.focused : WidgetState.hovered,
              }) ??
              t.stateLayers.layerOf(content, {
                ring ? WidgetState.focused : WidgetState.hovered,
              })
        : null;
    Color lit(Color base) =>
        layer == null ? base : Color.alphaBlend(layer, base);
    final pill = ExpressivePressable(
      key: item.key,
      style: style.copyWith(
        backgroundColor: own.backgroundColor == null
            ? null
            : WidgetStateProperty.resolveWith((states) {
                final base = own.backgroundColor!.resolve(states);
                return base == null ? null : lit(base);
              }),
        overlayColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.pressed)
              ? own.overlayColor?.resolve(states)
              : const Color(0x00000000),
        ),
      ),
      componentStyle: t.floatingActionButtonTheme,
      focusRing: ring,
      shapes: ExpressivePressShapes.all(
        t.shapes.of(ExpressiveFabMenuBaselineTokens.listItemContainerShape),
      ),
      motion: ExpressiveFloatingActionButtonMenuBehavior.itemWidthMotion,
      color: lit(t.colors.role(widget.color.container)),
      contentColor: content,
      // Compose's items provide LocalMinimumInteractiveComponentSize 0.
      minimumInteractiveSize: false,
      focusNode: _itemFocus[i],
      semanticLabel: expressiveChildText(item.label),
      onPressed: visible
          ? () {
              item.onPressed(context);
              _request(false);
            }
          : null,
      // The pill is its content's width times the item's width progress,
      // the content aligned to the menu's side and clipped by the pill. A
      // hidden item is zero wide and Compose does not place its content
      // (its nodes sit at the item's origin); nothing of it is painted.
      child: !visible
          ? SizedBox(
              width: 0,
              height: ExpressiveFabMenuBaselineTokens.listItemContainerHeight,
              child: OverflowBox(
                alignment: AlignmentDirectional.topStart,
                minWidth: 0,
                minHeight: 0,
                maxWidth: double.infinity,
                maxHeight: double.infinity,
                child: label,
              ),
            )
          : Align(
              alignment: align,
              widthFactor: math.max(0, _widths[i].value),
              child: ExpressiveStyledContent(
                minimumSize: const Size.square(
                  ExpressiveFabMenuBaselineTokens.listItemContainerHeight,
                ),
                padding: const EdgeInsetsDirectional.only(
                  start: ExpressiveFabMenuBaselineTokens.listItemLeadingSpace,
                  end: ExpressiveFabMenuBaselineTokens.listItemTrailingSpace,
                ),
                textStyle: t.type.of(ExpressiveTypeKey.titleMedium),
                iconSize: ExpressiveFabMenuBaselineTokens.listItemIconSize,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    expressivePlainIconChild(item.icon),
                    const SizedBox(
                      width: ExpressiveFabMenuBaselineTokens
                          .listItemIconLabelSpace,
                    ),
                    Flexible(child: ExcludeSemantics(child: label)),
                  ],
                ),
              ),
            ),
    );
    return IgnorePointer(
      ignoring: !visible,
      child: ExcludeSemantics(
        excluding: !visible,
        child: Opacity(
          opacity: alpha.clamp(0.0, 1.0),
          child: MouseRegion(
            // The pointer moving, not an item appearing under it, lights
            // an item; not a finger's hover: the web sends one as a finger
            // lifts, and no exit follows it.
            onHover: (event) {
              if (event.kind != PointerDeviceKind.touch) _pointerOver(i);
            },
            onExit: (_) {
              if (_pointerOn == i) setState(() => _pointerOn = null);
            },
            child: _debugWrap('item-$i', pill),
          ),
        ),
      ),
    );
  }

  /// Closes the menu and gives the button the focus, also when a finger or a
  /// mouse opened it.
  void _escape() {
    _request(false);
    if (_toggleFocus.canRequestFocus) _toggleFocus.requestFocus();
  }

  /// Closes the menu on Escape.
  bool _escapes(KeyEvent event) {
    if (!_expanded ||
        event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return false;
    }
    _escape();
    return true;
  }

  /// Highlights item [i] under the pointer.
  void _pointerOver(int i) {
    final focus = _itemFocus[i];
    final keysIn = _itemFocus.any((f) => f.hasPrimaryFocus);
    if (_pointerOn == i && !_keysLead && (!keysIn || focus.hasPrimaryFocus)) {
      return;
    }
    setState(() {
      _pointerOn = i;
      _keysLead = false;
      if (keysIn) _pointerFocus = focus;
    });
    if (keysIn && !focus.hasPrimaryFocus && focus.canRequestFocus) {
      focus.requestFocus();
    }
  }

  Widget _button(ExpressiveThemeData t) {
    final (double side, double corner, double icon) = switch (widget.size) {
      ExpressiveFabSize.standard => (
        ExpressiveFabBaselineTokens.containerHeight,
        ExpressiveFloatingActionButtonMenuBehavior.toggleInitialCornerRadius,
        ExpressiveFabBaselineTokens.iconSize,
      ),
      ExpressiveFabSize.medium => (
        ExpressiveFabMediumTokens.containerHeight,
        ExpressiveFloatingActionButtonMenuBehavior
            .toggleMediumInitialCornerRadius,
        ExpressiveFabMediumTokens.iconSize,
      ),
      ExpressiveFabSize.large => (
        ExpressiveFabLargeTokens.containerHeight,
        ExpressiveFloatingActionButtonMenuBehavior
            .toggleLargeInitialCornerRadius,
        ExpressiveFloatingActionButtonMenuBehavior.toggleLargeInitialIconSize,
      ),
    };
    const openSide = ExpressiveFabMenuBaselineTokens.closeButtonContainerHeight;
    const openCorner =
        ExpressiveFabMenuBaselineTokens.closeButtonContainerHeight * 0.5;
    const openIcon = ExpressiveFabMenuBaselineTokens.closeButtonIconSize;
    final expanded = _expanded;
    // The pressable springs the corner and the colours to their targets on
    // the toggle's own spring (the curve [_toggle] runs); the size and the
    // glyph follow [_toggle] here.
    final button = ExpressivePressable(
      key: widget.buttonKey,
      style: widget.style,
      componentStyle: t.floatingActionButtonTheme,
      shapes: ExpressivePressShapes.all(
        ExpressiveCornerBorder.all(
          ExpressiveCornerSize.dp(expanded ? openCorner : corner),
        ),
      ),
      motion: ExpressiveFloatingActionButtonMenuBehavior.toggleMotion,
      colorMotion: ExpressiveFloatingActionButtonMenuBehavior.toggleMotion,
      color: t.colors.role(
        expanded ? widget.color.open : widget.color.container,
      ),
      contentColor: t.colors.role(
        expanded ? widget.color.onOpen : widget.color.onContainer,
      ),
      elevation: const ExpressiveStateElevation.all(
        ExpressiveFabPrimaryContainerTokens.containerElevation,
      ),
      role: ExpressivePressRole.toggle,
      selected: expanded,
      semanticLabel: widget.semanticLabel,
      focusNode: _toggleFocus,
      onPressed: () => _request(!expanded),
      child: AnimatedBuilder(
        animation: _toggle,
        builder: (context, _) {
          final p = _toggle.value;
          final s = math.max(0.0, side + (openSide - side) * p);
          final i = math.max(0.0, icon + (openIcon - icon) * p);
          return ExpressiveStyledContent(
            minimumSize: Size.square(s),
            iconSize: i,
            child: expressivePlainIconChild(
              p > 0.5 ? widget.closeIcon : widget.icon,
            ),
          );
        },
      ),
    );
    // Compose keeps the closed size's box and aligns the morphing button to
    // its top end. Tab or Down from the open toggle moves into the items;
    // Escape closes the menu, as Back does.
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (node, event) {
        if (_escapes(event)) return KeyEventResult.handled;
        final into =
            (event.logicalKey == LogicalKeyboardKey.tab &&
                !HardwareKeyboard.instance.isShiftPressed) ||
            event.logicalKey == LogicalKeyboardKey.arrowDown;
        if (_expanded &&
            event is KeyDownEvent &&
            into &&
            _itemFocus.isNotEmpty) {
          setState(() {
            _keysLead = true;
            _pointerFocus = null;
          });
          _itemFocus.first.requestFocus();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: _boxSize.width,
          minHeight: _boxSize.height,
        ),
        child: Align(
          widthFactor: 1,
          heightFactor: 1,
          alignment: AlignmentDirectional.topEnd,
          child: _debugWrap('toggle', button),
        ),
      ),
    );
  }

  /// Keys such as Shift, which do nothing here.
  static final Set<LogicalKeyboardKey> _modifiers = <LogicalKeyboardKey>{
    LogicalKeyboardKey.shift,
    LogicalKeyboardKey.shiftLeft,
    LogicalKeyboardKey.shiftRight,
    LogicalKeyboardKey.control,
    LogicalKeyboardKey.controlLeft,
    LogicalKeyboardKey.controlRight,
    LogicalKeyboardKey.alt,
    LogicalKeyboardKey.altLeft,
    LogicalKeyboardKey.altRight,
    LogicalKeyboardKey.meta,
    LogicalKeyboardKey.metaLeft,
    LogicalKeyboardKey.metaRight,
  };

  static Widget _debugWrap(String part, Widget child) {
    final wrap = ExpressiveFabMenu.debugPartWrapper;
    return wrap == null ? child : wrap(part, child);
  }
}
