/// Panes ui_core's behaviours hold, painted in Material's hand: a scroll
/// area's scrollbar ([ExpressiveScrollArea], on `RawScrollArea`), two
/// panes and the handle between them ([ExpressiveResizable], on
/// `RawSplitView`) and the modal side sheet ([ExpressiveSheet], on
/// `RawSideSheetRoute`).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../elevation.dart';
import '../parts/focus_ring.dart';
import '../parts/part_style.dart';
import '../parts/style_layers.dart';
import '../component_themes.dart';
import '../parts/corners.dart';
import '../internal/tokens/keys.g.dart';
import '../internal/tokens/scrim_tokens.g.dart';
import '../motion.dart';
import '../spacing.dart';
import '../strings.dart';
import '../theme.dart';
import '../internal/tokens/drag_handle_tokens.g.dart';
import '../states.dart';
import 'icon_buttons.dart';
import 'lists.dart' show ExpressiveDivider;
import '../parts/child_widgets.dart';

import '../glyphs.dart';

// --- The scroll area ---------------------------------------------------------

/// Material's scrollbar (`_ScrollbarDefaultsM3`): 8dp, 12dp with its track
/// under a pointer, 2dp in from the edge, the full corner.
const double _barThickness = ExpressiveSpacing.s8;
const double _barThicknessHot = ExpressiveSpacing.s12;
const double _barMargin = ExpressiveSpacing.s2;

/// [child], a scroll view on [controller], with Material's scrollbar on its
/// end edge (or its bottom, [axis] horizontal): a pill thumb of `onSurface`
/// (10% light, 30% dark; 50% and 65% under a pointer; 60% and 75% while
/// dragged), 8dp wide, 12dp over a faint track while a pointer is on the
/// bar, fading out after the scroll stops. Under the keyboard the area
/// takes focus (its own tab stop) and wears the focus ring inside its
/// edge; the arrows scroll by a step, Page Up and Down by a page, Home and
/// End to the ends (ui_core's `RawScrollArea`).
///
/// ```dart
/// ExpressiveScrollArea(controller: scroll, child: ListView(controller: scroll, children: rows))
/// ```
class ExpressiveScrollArea extends StatelessWidget {
  /// A scroll area around [child], which scrolls on [controller].
  const ExpressiveScrollArea({
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.alwaysShown = false,
    this.focusable = true,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// Stateful visual overrides before the scroll area theme: the thumb
  /// (foregroundColor and shape, resolved for hovered and pressed), the
  /// track (backgroundColor) and its edge (side).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `side`, `shape`,
  /// `corners`, `padding` and `borderRadius`. `minimumSize`, `maximumSize` and
  /// `fixedSize` don't apply: the area takes its parent's size, and the thumb's
  /// length follows the scroll extent.
  final ExpressiveComponentThemeData? style;

  /// The controller [child] scrolls on.
  final ScrollController controller;

  /// The scroll view.
  final Widget child;

  /// The way it scrolls.
  final Axis axis;

  /// Whether the thumb stays while there is anything to scroll.
  final bool alwaysShown;

  /// Whether the area is a tab stop of its own.
  final bool focusable;

  /// What a screen reader calls the area.
  final String? semanticLabel;

  /// The area's focus node (with [focusable]); null lets it keep its own.
  final FocusNode? focusNode;

  /// Whether the area takes focus when first built (with [focusable]).
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final dark = t.brightness == Brightness.dark;
    final vertical = axis == Axis.vertical;
    return RawScrollArea(
      controller: controller,
      axis: axis,
      thickness: _barThicknessHot + 2 * _barMargin,
      minThumbLength: ExpressiveSpacing.s48,
      focusable: focusable,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      visibility: alwaysShown
          ? RawScrollbarVisibility.always
          : RawScrollbarVisibility.auto,
      trackBuilder: (context, thumb) {
        final own = ExpressivePartStyle(t.scrollAreaTheme, style, thumb.states);
        final edge =
            own.side ??
            BorderSide(color: c.onSurface.withValues(alpha: dark ? 0.25 : 0.1));
        return ExpressiveSpringValue(
          value: thumb.states.isEmpty ? 0 : 1,
          motion: ExpressiveMotionKey.fastEffects,
          builder: (context, shown, _) => Opacity(
            opacity: shown.clamp(0, 1),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color:
                    own.background ??
                    c.onSurface.withValues(alpha: dark ? 0.05 : 0.03),
                border: BorderDirectional(
                  start: vertical ? edge : BorderSide.none,
                  top: vertical ? BorderSide.none : edge,
                ),
              ),
            ),
          ),
        );
      },
      thumbBuilder: (context, thumb) {
        final dragged = thumb.states.contains(WidgetState.pressed);
        final hovered = thumb.states.contains(WidgetState.hovered);
        final alpha = dragged
            ? (dark ? 0.75 : 0.6)
            : hovered
            ? (dark ? 0.65 : 0.5)
            : (dark ? 0.3 : 0.1);
        final own = ExpressivePartStyle(t.scrollAreaTheme, style, thumb.states);
        final layered = t.scrollAreaTheme.layeredUnder(style);
        return ExpressiveSpringValue(
          value: thumb.visible ? 1 : 0,
          motion: ExpressiveMotionKey.fastEffects,
          builder: (context, shown, _) => Opacity(
            opacity: shown.clamp(0, 1),
            child: Padding(
              // A style's padding: the room round the thumb in its track.
              padding: own.padding ?? const EdgeInsets.all(_barMargin),
              child: Align(
                alignment: vertical
                    ? AlignmentDirectional.centerEnd
                    : Alignment.bottomCenter,
                child: ExpressiveSpringValue(
                  value: dragged || hovered ? _barThicknessHot : _barThickness,
                  motion: ExpressiveMotionKey.fastSpatial,
                  // An expanded thumb fills the loose constraints supplied by
                  // Align.
                  builder: (context, extent, _) => SizedBox(
                    width: vertical ? extent : double.infinity,
                    height: vertical ? double.infinity : extent,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color:
                            own.foreground ??
                            c.onSurface.withValues(alpha: alpha),
                        shape: expressiveOutline(
                          t,
                          layered,
                          thumb.states,
                          t.shapes.full,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      frameBuilder: (context, states, area) {
        final focused = states.contains(WidgetState.focused);
        return CustomPaint(
          foregroundPainter: focused
              ? _FrameRing(
                  shape: t.shapes.medium,
                  color: c.secondary,
                  halo: c.onSecondary,
                  thickness: ExpressiveFocusRing.thickness,
                  textDirection: Directionality.of(context),
                  inward: true,
                )
              : null,
          child: area,
        );
      },
      // Its track and thumb are the view's one bar: the app's scroll
      // behaviour draws none of its own over it on a desktop.
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ScrollController>('controller', controller))
      ..add(
        DiagnosticsProperty<Axis>('axis', axis, defaultValue: Axis.vertical),
      )
      ..add(
        FlagProperty('alwaysShown', value: alwaysShown, ifTrue: 'alwaysShown'),
      )
      ..add(
        DiagnosticsProperty<bool>('focusable', focusable, defaultValue: true),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// The focus ring round a part ui_core gives focus to: inside the edge of
/// a scroll area, outside a drag handle.
class _FrameRing extends CustomPainter {
  const _FrameRing({
    required this.shape,
    required this.color,
    required this.thickness,
    required this.textDirection,
    required this.inward,
    this.halo,
  });

  final OutlinedBorder shape;
  final Color color;
  final double thickness;
  final TextDirection textDirection;
  final bool inward;

  /// An inward ring's halo, under its stroke.
  final Color? halo;

  @override
  void paint(Canvas canvas, Size size) => expressivePaintFocusRing(
    canvas,
    Offset.zero & size,
    shape,
    color: color,
    thickness: thickness,
    offset: 2,
    textDirection: textDirection,
    inward: inward,
    halo: halo,
  );

  @override
  bool shouldRepaint(_FrameRing old) =>
      old.shape != shape ||
      old.color != color ||
      old.halo != halo ||
      old.thickness != thickness ||
      old.textDirection != textDirection ||
      old.inward != inward;
}

// --- The resizable panes -----------------------------------------------------

/// Compose's adaptive drag handle (`VerticalDragHandle`): a 4 x 48dp pill,
/// 12 x 52dp while dragged.
const Size _handle = Size(
  ExpressiveDragHandleTokens.width,
  ExpressiveDragHandleTokens.height,
);
const Size _handlePressed = Size(
  ExpressiveDragHandleTokens.draggedWidth,
  ExpressiveDragHandleTokens.draggedHeight,
);

/// [first] and [second] beside each other (or stacked, [axis] vertical)
/// across a 24dp gutter, the drag handle of Material's adaptive panes in
/// it (Compose's `VerticalDragHandle`): a 4 x 48dp pill of `outline`,
/// `onSurface` under a pointer or the keyboard, which springs to 12 x 52dp
/// while dragged and wears the focus ring under the keyboard. The handle
/// is ui_core's: drag it, or focus it and press the arrows (Enter folds the
/// first pane away and back); a screen reader hears it as an adjustable
/// "Resize" ([ExpressiveLocalizations.resize]) at its percentage.
///
/// ```dart
/// ExpressiveResizable(first: folders, second: messages, initialFraction: 0.3, minFirst: 200)
/// ```
class ExpressiveResizable extends StatelessWidget {
  /// [first] and [second], split.
  const ExpressiveResizable({
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.fraction,
    this.initialFraction = 0.5,
    this.onChanged,
    this.minFirst = 0,
    this.minSecond = 0,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : assert(
         minFirst >= 0 && minSecond >= 0,
         'a pane\'s minimum is not negative',
       ),
       assert(
         initialFraction >= 0 && initialFraction <= 1,
         'initialFraction is a share of the whole, 0 to 1',
       ),
       assert(
         fraction == null || (fraction >= 0 && fraction <= 1),
         'fraction is a share of the whole, 0 to 1',
       );

  /// The start (or top) pane.
  final Widget first;

  /// The end (or bottom) pane.
  final Widget second;

  /// Side by side ([Axis.horizontal]) or stacked.
  final Axis axis;

  /// The first pane's share of the space, when the parent holds it.
  final double? fraction;

  /// The first pane's share to start with, when [fraction] is null.
  final double initialFraction;

  /// Each new share.
  final ValueChanged<double>? onChanged;

  /// The first pane's least extent.
  final double minFirst;

  /// The second pane's least extent.
  final double minSecond;

  /// The drag handle's focus node; null lets the handle keep its own.
  final FocusNode? focusNode;

  /// Whether the drag handle takes focus when first built.
  final bool autofocus;

  /// Stateful visual overrides for the grip: its colour (foregroundColor, per state: hovered, focused and pressed light it), its outline (shape) and the focus ring (outline, focused).
  ///
  /// Reads only `foregroundColor`, `outline`, `side`, `shape`, `corners`,
  /// `minimumSize`, `borderRadius`, `maximumSize` and `fixedSize`.
  final ExpressiveComponentThemeData? style;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    return RawSplitView(
      first: first,
      second: second,
      axis: axis,
      fraction: fraction,
      initialFraction: initialFraction,
      onChanged: onChanged,
      minFirst: minFirst,
      minSecond: minSecond,
      focusNode: focusNode,
      autofocus: autofocus,
      dividerThickness: ExpressiveSpacing.s24,
      hitExtent: ExpressiveSpacing.s24,
      semanticLabel: ExpressiveLocalizations.of(context).resize,
      dividerBuilder: (context, states, axis) {
        final dragged = states.contains(WidgetState.pressed);
        final lit =
            dragged ||
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused);
        final focused =
            states.contains(WidgetState.focused) &&
            !states.contains(WidgetState.disabled);
        final own = ExpressivePartStyle(
          const ExpressiveComponentThemeData(),
          style,
          states,
        );
        final layered = const ExpressiveComponentThemeData().layeredUnder(
          style,
        );
        final grip = expressiveOutline(t, layered, states, t.shapes.full);
        final edge = own.side ?? BorderSide.none;
        final minimum = own.minimumSize;
        final most = own.maximumSize;
        final fixed = own.fixedSize;
        final size = dragged ? _handlePressed : _handle;
        final across = axis == Axis.horizontal;
        return Center(
          child: ExpressiveSpringSize(
            value: across ? size : Size(size.height, size.width),
            motion: ExpressiveMotionKey.fastSpatial,
            builder: (context, value, _) {
              // A style's least, most or own size, as the grip is drawn.
              final drawn = minimum == null && most == null && fixed == null
                  ? value
                  : expressiveStyleBounds(
                      value,
                      minimum: minimum,
                      maximum: most,
                      fixed: fixed,
                    ).constrain(value);
              final pill = SizedBox.fromSize(
                size: drawn,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: own.foreground ?? (lit ? c.onSurface : c.outline),
                    shape: grip.copyWith(side: edge),
                  ),
                ),
              );
              if (!focused) return pill;
              return CustomPaint(
                foregroundPainter: _FrameRing(
                  shape: grip,
                  color: own.outline ?? c.secondary,
                  thickness: ExpressiveFocusRing.thickness,
                  textDirection: Directionality.of(context),
                  inward: false,
                ),
                child: pill,
              );
            },
          ),
        );
      },
    );
  }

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
        DiagnosticsProperty<Axis>('axis', axis, defaultValue: Axis.horizontal),
      )
      ..add(DoubleProperty('fraction', fraction, defaultValue: null))
      ..add(
        DoubleProperty('initialFraction', initialFraction, defaultValue: 0.5),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>?>.has('onChanged', onChanged),
      )
      ..add(DoubleProperty('minFirst', minFirst, defaultValue: 0))
      ..add(DoubleProperty('minSecond', minSecond, defaultValue: 0))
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

// --- The side sheet ----------------------------------------------------------

/// Material's modal side sheet: the panel on `surfaceContainerLow` at
/// level 1, the large corner on its inner edge, its headline in
/// `titleLarge` `onSurfaceVariant` beside a close button, [child] under it
/// and [actions] in a row under a divider at its foot. Open it with
/// [ExpressiveSheet.show]: it slides in from the end edge (or the start)
/// over the scrim at 32%, closes on the scrim, Escape, its close button or
/// a fling toward its edge, and holds the keyboard inside while open
/// (ui_core's `RawSideSheetRoute`).
///
/// ```dart
/// ExpressiveSheet.show<void>(context, title: 'Filters', builder: (context) => filters)
/// ```
class ExpressiveSheet extends StatelessWidget {
  /// A side sheet's panel headed [title].
  const ExpressiveSheet({
    required this.child,
    this.title,
    this.actions = const <Widget>[],
    this.onClose,
    this.edge = RawSheetEdge.end,
    this.style,
    super.key,
  });

  /// Stateful visual overrides before the sheet theme: its background and foreground
  /// (backgroundColor, foregroundColor), its outline (shape, corners), the
  /// title's text (textStyle) and the body's padding.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `side`, `shape`,
  /// `corners`, `padding`, `textStyle`, `borderRadius`, `elevation` and
  /// `shadows`. `minimumSize`, `maximumSize` and `fixedSize` don't apply:
  /// [show]'s `width` sets the sheet's width and the screen its height.
  final ExpressiveComponentThemeData? style;

  /// Opens a side sheet holding [builder]'s content, headed [title], from
  /// [edge]; completes with the value it closes with.
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    String? title,
    List<Widget> actions = const <Widget>[],
    RawSheetEdge edge = RawSheetEdge.end,
    double width = 360,
    bool useRootNavigator = true,
  }) {
    final t = context.expressiveTheme;
    final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    return navigator.push<T>(
      RawSideSheetRoute<T>(
        edge: edge,
        width: width,
        semanticLabel: title,
        barrierLabel: ExpressiveLocalizations.of(context).close,
        barrierColor: t.colors
            .role(ExpressiveScrimTokens.containerColor)
            .withValues(alpha: ExpressiveScrimTokens.containerOpacity),
        builder: (context, sheet) => themes.wrap(
          ExpressiveSheet(
            title: title == null ? null : Text(title),
            actions: actions,
            edge: edge,
            onClose: sheet.close,
            child: Builder(builder: builder),
          ),
        ),
      ),
    );
  }

  /// What the sheet holds; it scrolls when taller than the space.
  final Widget child;

  /// The headline.
  final Widget? title;

  /// Buttons at the foot: a filled one and an outlined one, usually.
  final List<Widget> actions;

  /// The close button; none when null.
  final VoidCallback? onClose;

  /// The edge it stands on: its inner corners are the large ones.
  final RawSheetEdge edge;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final close = onClose;
    final title = this.title;
    final own = ExpressivePartStyle(t.sheetTheme, style);
    final layered = t.sheetTheme.layeredUnder(style);
    final ink = own.foreground ?? c.onSurfaceVariant;
    // A style's outline (shape or radius), else the inner edge's large
    // corners; a style's corners over either.
    final outline =
        layered.outlineIn(t, const <WidgetState>{}) ??
        t.shapes.of(
          edge == RawSheetEdge.end
              ? ExpressiveShapeKey.cornerLargeStart
              : ExpressiveShapeKey.cornerLargeEnd,
        );
    final corners = own.corners;
    return ExpressiveSurface(
      shape: corners == null
          ? outline
          : expressiveCornersOver(t, corners, outline),
      side: own.side ?? BorderSide.none,
      color: own.background ?? c.surfaceContainerLow,
      contentColor: ink,
      tonalElevation: ExpressiveElevationLevel.level1,
      shadowElevation: ExpressiveElevationLevel.level1,
      // A style's elevation or shadows in place of level 1's.
      componentStyle: ExpressiveComponentThemeData(
        elevation: layered.elevation,
        shadows: layered.shadows,
      ),
      // The safe area on the sheet's own edge: the start edge is the right
      // one, right to left.
      child: SafeArea(
        left:
            edge ==
            (Directionality.of(context) == TextDirection.rtl
                ? RawSheetEdge.end
                : RawSheetEdge.start),
        right:
            edge ==
            (Directionality.of(context) == TextDirection.rtl
                ? RawSheetEdge.start
                : RawSheetEdge.end),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (title != null || close != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: ExpressiveSpacing.s24,
                  end: ExpressiveSpacing.s12,
                  top: ExpressiveSpacing.s12,
                  bottom: ExpressiveSpacing.s4,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: ExpressiveSpacing.s56,
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: title == null
                            ? const SizedBox.shrink()
                            : Semantics(
                                header: true,
                                child: expressiveTextChild(
                                  title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: own.text(
                                    t.type.titleLarge,
                                    color: ink,
                                  ),
                                ),
                              ),
                      ),
                      if (close != null)
                        ExpressiveIconButton(
                          const ExpressiveGlyph(RawGlyph.close),
                          onPressed: close,
                          semanticLabel: ExpressiveLocalizations.of(context)
                              .close,
                        ),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: SingleChildScrollView(
                padding:
                    own.padding ??
                    const EdgeInsets.symmetric(
                      horizontal: ExpressiveSpacing.s24,
                      vertical: ExpressiveSpacing.s8,
                    ),
                child: child,
              ),
            ),
            if (actions.isNotEmpty) ...<Widget>[
              const ExpressiveDivider(),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  ExpressiveSpacing.s24,
                  ExpressiveSpacing.s16,
                  ExpressiveSpacing.s24,
                  ExpressiveSpacing.s24,
                ),
                child: Wrap(
                  spacing: ExpressiveSpacing.s8,
                  runSpacing: ExpressiveSpacing.s8,
                  children: actions,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onClose', onClose))
      ..add(
        DiagnosticsProperty<RawSheetEdge>(
          'edge',
          edge,
          defaultValue: RawSheetEdge.end,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
