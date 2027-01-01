/// Top bars, tabs, and the app's navigation: a bottom bar under 600 wide, a
/// rail to 1024 and a sidebar above, chosen by [GlossAppShell].
library;

import 'parts/part_style.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

export 'package:ui_core/ui_core.dart'
    show RawBranchBackBehavior, RawNavigationDestination;

import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'button.dart';
import 'fonts.dart';
import 'surface.dart';
import 'parts/content.dart';
import 'parts/glyph.dart';
import 'theme.dart';
import 'parts/corners.dart';
import 'parts/menu_parts.dart'
    show glossKeyedGlow, glossLitFloor, glossRowGlaze;

/// The bar at the top of a page: a back button when [onBack] is given, the
/// [title], and [actions] at the end. With [large], the title stands under the
/// bar in a larger style and moves into it as the page scrolls.
///
/// ```dart
/// GlossTopBar(title: Text('Shopping'), onBack: () {})
/// ```
class GlossTopBar extends StatelessWidget {
  /// The largest text scale in the bar; null sets no limit.
  final double? maxTextScale;

  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.topBarStyle].
  final GlossStyle? style;

  /// A bar titled [title].
  const GlossTopBar({
    this.style,
    this.maxTextScale = 1.5,
    super.key,
    required this.title,
    this.onBack,
    this.leading,
    this.actions = const [],
    this.large = false,
    this.bottom,
  });

  /// The button that leaves this page: a back button on a pushed page, a close
  /// button in a sheet, none on a first page. [key] goes to the button.
  ///
  /// ```dart
  /// GlossTopBar(title: Text('Recipe'), leading: GlossTopBar.autoLeading(context))
  /// ```
  static Widget? autoLeading(BuildContext context, {Key? key}) {
    final presentation = RawRoutePresentation.of(context);
    if (presentation == RawRoutePresentation.root) return null;
    final close = presentation == RawRoutePresentation.sheet;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final words = RawWidgetsLocalizations.of(context);
    return _backBead(
      key: key,
      onPressed: () => Navigator.of(context).maybePop(),
      tooltip: close ? words.closeButtonLabel : words.backButtonTooltip,
      glyph: close
          ? LucideIcons.x
          : rtl
          ? LucideIcons.chevronRight
          : LucideIcons.chevronLeft,
    );
  }

  // The way out is a pearl bead on the bar (the phone language's back
  // bead), its glyph a size under the bar's own glyphs.
  static Widget _backBead({
    Key? key,
    required VoidCallback? onPressed,
    required String tooltip,
    required IconData glyph,
  }) => GlossIconButton(
    key: key,
    onPressed: onPressed,
    tooltip: tooltip,
    icon: GlossRoleIcon(glyph, size: 18),
  );

  /// The page's name.
  final Widget title;

  /// Called by the back button; null leaves it out.
  final VoidCallback? onBack;

  /// What stands in place of the back button, usually [autoLeading].
  final Widget? leading;

  /// Buttons at the end, usually `GlossIconButton.plain` and at most one
  /// `GlossButton.filled`.
  final List<Widget> actions;

  /// Whether the title stands under the bar in a larger style, for an app's
  /// main pages. It moves into the bar as the page scrolls, in a [GlossScreen]
  /// or a [GlossSliverTopBar]. Beside a sidebar it stays in the bar.
  final bool large;

  /// Something under the title: a search field or tabs.
  final Widget? bottom;

  /// The bar's height, without the safe area.
  static const double height = 56;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).topBarStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final top = MediaQuery.paddingOf(context).top;
    final width = MediaQuery.sizeOf(context).width;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final titleStyle = glossLetterpress(theme.textTheme.title, c);
    // On a desk the place's name sits in the quiet strip with its keys, on
    // one line; the large title under the bar is a phone's and a tablet's.
    final large = this.large && width < GlossMetrics.sidebarBreakpoint;
    // Pinned in a scroll view, a large title slides under the row as the
    // page scrolls, and the row's own title fades in.
    final collapse = large ? _BarCollapseScope.maybeOf(context) : null;
    final lead =
        leading ??
        (onBack == null
            ? null
            : _backBead(
                onPressed: onBack,
                tooltip: RawWidgetsLocalizations.of(context).backButtonTooltip,
                glyph: rtl ? LucideIcons.chevronRight : LucideIcons.chevronLeft,
              ));
    return LayoutBuilder(
      builder: (context, box) {
        // The bar keeps to the page's column: on a wide screen its title
        // and its keys line up with the page's words.
        final margin = GlossSpacing.pageInset(width, box.maxWidth);
        final Widget compact = Padding(
          padding: EdgeInsetsDirectional.only(
            start: lead == null ? margin : GlossSpacing.medium,
            end: GlossSpacing.small,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Semantics(
              header: true,
              child: RawCapCenter(
                capHeightFactor: glossCapHeightFactor,
                // The bar's one line grows with the reader's text up to
                // 1.5x; the large title under it grows all the way, and
                // wraps.
                child: glossContent(
                  title,
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: maxTextScale ?? double.infinity),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: titleStyle,
                ),
              ),
            ),
          ),
        );
        final Widget largeTitle = Padding(
          padding: EdgeInsetsDirectional.only(
            start: margin,
            end: margin,
            bottom: GlossSpacing.medium,
          ),
          child: Semantics(
            header: true,
            child: glossContent(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: glossLetterpress(theme.textTheme.headline, c),
            ),
          ),
        );
        final row = SizedBox(
          height: height,
          child: Row(
            children: [
              if (lead != null)
                Padding(
                  // The bead's face on the page's margin (its tap target
                  // reaches 2 px past it on a touch screen).
                  padding: EdgeInsetsDirectional.only(start: margin - 2),
                  child: lead,
                ),
              Expanded(
                child: !large
                    ? compact
                    : collapse == null
                    ? const SizedBox.shrink()
                    : FadeTransition(
                        opacity: collapse.compactOpacity,
                        child: compact,
                      ),
              ),
              for (final (i, action) in actions.indexed) ...[
                if (i > 0) const SizedBox(width: GlossSpacing.tight),
                action,
              ],
              // The last bead's face on the page's margin, as the back bead's is
              // at the start.
              SizedBox(width: actions.isEmpty ? 0 : margin - 2),
            ],
          ),
        );
        return GlossBar(
          child: Padding(
            padding: EdgeInsets.only(top: top),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                row,
                if (large)
                  if (collapse == null)
                    largeTitle
                  else
                    Flexible(
                      child: _LargeTitleRegion(
                        collapse: collapse,
                        child: largeTitle,
                      ),
                    ),
                if (bottom != null)
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: margin,
                      end: margin,
                      bottom: GlossSpacing.medium,
                    ),
                    child: bottom,
                  ),
              ],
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
      ..add(DiagnosticsProperty<Object?>('title', title))
      ..add(FlagProperty('large', value: large, ifTrue: 'large'))
      ..add(FlagProperty('back', value: onBack != null, ifTrue: 'back'))
      ..add(FlagProperty('leading', value: leading != null, ifTrue: 'leading'));
  }
}

/// A [GlossTopBar] for a [CustomScrollView]: put it first. It stays at the top,
/// and its large title moves into it as the page scrolls. A [GlossScreen] does
/// this by itself.
///
/// ```dart
/// CustomScrollView(slivers: [GlossSliverTopBar(bar: GlossTopBar(title: Text('Books'), large: true)), SliverList.list(children: rows)])
/// ```
class GlossSliverTopBar extends StatefulWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.sliverTopBarStyle].
  final GlossStyle? style;

  /// [bar], pinned.
  const GlossSliverTopBar({this.style, super.key, required this.bar});

  /// The bar.
  final GlossTopBar bar;

  @override
  State<GlossSliverTopBar> createState() => _GlossSliverTopBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<GlossTopBar>('bar', bar));
  }
}

class _GlossSliverTopBarState extends State<GlossSliverTopBar> {
  final _collapse = _BarCollapse();

  @override
  void dispose() {
    _collapse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _CollapsingBarSliver(
    collapse: _collapse,
    child: _BarCollapseScope(
      collapse: _collapse,
      child: glossPartBody(
        context,
        RawStyleOf([
          widget.style,
          GlossTheme.of(context).sliverTopBarStyle,
        ], const {}),
        (_) => widget.bar,
      ),
    ),
  );
}

// How far a large title has slid under its bar: 0 at rest, 1 once it is
// gone. The sliver sets it as the view scrolls; the row's title fades in
// on it without a rebuild.
class _BarCollapse extends Animation<double>
    with
        AnimationEagerListenerMixin,
        AnimationLocalListenersMixin,
        AnimationLocalStatusListenersMixin {
  double _value = 0;

  // The large title's height, as last laid out; 0 with none.
  double extent = 0;

  // The row's title comes in over the last part of the slide.
  late final Animation<double> compactOpacity = drive(
    CurveTween(curve: const Interval(0.6, 1)),
  );

  @override
  double get value => _value;

  set value(double next) {
    if (next == _value) return;
    final before = status;
    _value = next;
    notifyListeners();
    if (status != before) notifyStatusListeners(status);
  }

  @override
  AnimationStatus get status => _value <= 0
      ? AnimationStatus.dismissed
      : _value >= 1
      ? AnimationStatus.completed
      : AnimationStatus.forward;

  @override
  void dispose() {
    clearListeners();
    clearStatusListeners();
    super.dispose();
  }
}

class _BarCollapseScope extends InheritedWidget {
  const _BarCollapseScope({required this.collapse, required super.child});

  final _BarCollapse collapse;

  static _BarCollapse? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_BarCollapseScope>()?.collapse;

  @override
  bool updateShouldNotify(_BarCollapseScope oldWidget) =>
      collapse != oldWidget.collapse;
}

// Pins its bar at the view's top. At rest the bar is as tall as it lays
// out, its large title in it; as the view scrolls it gives up as much of
// the large title's height as the view has scrolled, so the content under
// it moves with the finger, and keeps the rest.
class _CollapsingBarSliver extends SingleChildRenderObjectWidget {
  const _CollapsingBarSliver({required this.collapse, required super.child});

  final _BarCollapse collapse;

  @override
  _RenderCollapsingBar createRenderObject(BuildContext context) =>
      _RenderCollapsingBar(collapse);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderCollapsingBar renderObject,
  ) => renderObject.collapse = collapse;
}

class _RenderCollapsingBar extends RenderSliverSingleBoxAdapter {
  _RenderCollapsingBar(this._collapse);

  _BarCollapse _collapse;
  set collapse(_BarCollapse value) {
    if (value == _collapse) return;
    _collapse = value;
    markNeedsLayout();
  }

  bool get _up =>
      applyGrowthDirectionToAxisDirection(
        constraints.axisDirection,
        constraints.growthDirection,
      ) ==
      AxisDirection.up;

  @override
  void performLayout() {
    final child = this.child;
    final constraints = this.constraints;
    if (child == null) {
      geometry = SliverGeometry.zero;
      return;
    }
    assert(
      constraints.axis == Axis.vertical,
      'A top bar heads a vertical view.',
    );
    // The bar at rest, its large title laid out in full.
    child.layout(
      constraints.asBoxConstraints(maxExtent: double.maxFinite),
      parentUsesSize: true,
    );
    final full = child.size.height;
    final large = math.min(_collapse.extent, full);
    final shrink = clampDouble(constraints.scrollOffset, 0, large);
    _collapse.value = large == 0 ? 0 : shrink / large;
    if (shrink > 0) {
      child.layout(
        constraints.asBoxConstraints(
          minExtent: full - shrink,
          maxExtent: full - shrink,
        ),
        parentUsesSize: true,
      );
    }
    final extent = child.size.height;
    // Pinned as Flutter's pinned headers are: over the content scrolled
    // under it, and still at the top when the view is pulled past its start.
    final room = math.max(
      0.0,
      constraints.remainingPaintExtent - constraints.overlap,
    );
    final layoutExtent = clampDouble(full - constraints.scrollOffset, 0, room);
    geometry = SliverGeometry(
      scrollExtent: full,
      paintOrigin: constraints.overlap,
      paintExtent: math.min(extent, room),
      layoutExtent: layoutExtent,
      maxPaintExtent: full,
      maxScrollObstructionExtent: full - large,
      cacheExtent: layoutExtent > 0
          ? -constraints.cacheOrigin + layoutExtent
          : layoutExtent,
      hasVisualOverflow: true,
    );
    (child.parentData! as SliverPhysicalParentData).paintOffset = Offset(
      0,
      _up ? geometry!.paintExtent - extent : 0,
    );
  }

  @override
  double childMainAxisPosition(RenderBox child) => 0;
}

// The large title's place under the bar's row: as tall as the title, or as
// much of it as the bar has left. The title keeps its foot on the region's
// foot and slides up under the row, clipped there.
class _LargeTitleRegion extends SingleChildRenderObjectWidget {
  const _LargeTitleRegion({required this.collapse, super.child});

  final _BarCollapse collapse;

  @override
  _RenderLargeTitleRegion createRenderObject(BuildContext context) =>
      _RenderLargeTitleRegion(collapse);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderLargeTitleRegion renderObject,
  ) => renderObject.collapse = collapse;
}

class _RenderLargeTitleRegion extends RenderShiftedBox {
  _RenderLargeTitleRegion(this._collapse) : super(null);

  _BarCollapse _collapse;
  set collapse(_BarCollapse value) {
    if (value == _collapse) return;
    _collapse = value;
    markNeedsLayout();
  }

  bool _clipped = false;
  final _clip = LayerHandle<ClipRectLayer>();

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      _collapse.extent = 0;
      size = constraints.smallest;
      return;
    }
    child.layout(
      BoxConstraints(
        minWidth: constraints.minWidth,
        maxWidth: constraints.maxWidth,
      ),
      parentUsesSize: true,
    );
    final whole = child.size.height;
    _collapse.extent = whole;
    size = constraints.constrain(Size(child.size.width, whole));
    _clipped = size.height < whole;
    (child.parentData! as BoxParentData).offset = Offset(
      0,
      size.height - whole,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_clipped) {
      _clip.layer = null;
      super.paint(context, offset);
      return;
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      super.paint,
      oldLayer: _clip.layer,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      (Offset.zero & size).contains(position) &&
      super.hitTestChildren(result, position: position);

  // Clipped away under the row, the title leaves the semantics tree and the
  // bar's own title speaks for it.
  @override
  Rect? describeApproximatePaintClip(RenderObject child) =>
      _clipped ? Offset.zero & size : null;

  @override
  void detach() {
    _collapse.extent = 0;
    super.detach();
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }
}

// What ui_core's shell is handed for a place's glyph, which it never draws:
// Gloss's faces draw the destination's own widget.

/// One of an app's main pages, for [GlossAppShell], [GlossNavigationBar],
/// [GlossNavigationRail] and [GlossSidebar].
@immutable
class GlossDestination {
  /// A page called [label], with [icon].
  const GlossDestination({
    required this.icon,
    required this.label,
    this.semanticLabel,
    this.selectedIcon,
    this.key,
  });

  /// The key of its button in the navigation.
  final Key? key;

  /// The icon; an [Icon] takes the bar's size and colour.
  final Widget icon;

  /// The icon while it is selected; [icon] when null.
  final Widget? selectedIcon;

  /// Its name.
  final Widget label;

  /// The name for a screen reader, where the label isn't text.
  final String? semanticLabel;

  /// The name that is read aloud, and that typing finds.
  String get spokenLabel => semanticLabel ?? glossLabelText(label);
}

/// Paints a destination in a bar or a rail for its [states]: the icon with its
/// label below, recessed and in the accent colour when selected.
class _PocketFace extends StatelessWidget {
  const _PocketFace({
    required this.destination,
    required this.states,
    required this.style,
  });

  final GlossDestination destination;
  final Set<WidgetState> states;
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final chosen = states.contains(WidgetState.selected);
    final layered = RawStyleOf(
      [style, theme.navigationStyle],
      {...states, if (chosen) WidgetState.selected},
    );
    final pressed = states.contains(WidgetState.pressed);
    final words =
        layered.foregroundColor ?? (chosen ? c.jadeText : c.textSecondary);
    final pocket = GlossSurfaceDecoration.well(c).copyWith(
      lift: chosen ? -1 : (pressed ? -0.5 : 0),
      top: chosen || pressed ? null : c.well.withValues(alpha: 0),
      middle: chosen || pressed ? null : c.well.withValues(alpha: 0),
      bottom: chosen || pressed ? null : c.well.withValues(alpha: 0),
      lip: chosen || pressed ? null : c.lip.withValues(alpha: 0),
      foreground: words,
      // A mouse lays no light round a place's sign.
      focus: glossGlazeOf(c, states.difference(const {WidgetState.hovered})),
      // An app's corners for the pocket, else its capsule.
      corners: glossCornersOf(
        theme,
        layered,
        RawCorner.full,
        Directionality.of(context),
      ),
    );
    return RawTapTargetPadding(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 56,
            height: 32,
            child: AnimatedGlossSurface(
              decoration: pocket,
              child: Center(
                child: IconTheme.merge(
                  data: const IconThemeData(size: 22),
                  child: chosen
                      ? destination.selectedIcon ?? destination.icon
                      : destination.icon,
                ),
              ),
            ),
          ),
          const SizedBox(height: GlossSpacing.tight),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: GlossSpacing.grid / 2,
            ),
            child: glossContent(
              destination.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: glossLetterpress(
                theme.textTheme.caption.copyWith(
                  fontSize: 12,
                  height: 16 / 12,
                  color: words,
                  fontWeight: chosen ? FontWeight.w700 : FontWeight.w600,
                  fontVariations: glossWeightAxis(
                    chosen ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
                c,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Paints a destination in a sidebar for its [states]: a row, highlighted when
/// selected.
class _SideFace extends StatelessWidget {
  const _SideFace({
    required this.destination,
    required this.states,
    required this.style,
  });

  final GlossDestination destination;
  final Set<WidgetState> states;
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final chosen = states.contains(WidgetState.selected);
    final layered = RawStyleOf(
      [style, theme.navigationStyle],
      {...states, if (chosen) WidgetState.selected},
    );
    final pressed = states.contains(WidgetState.pressed);
    final keyed = states.contains(WidgetState.focused) ? 1.0 : 0.0;
    final light = c.brightness == Brightness.light;
    final shade = light ? const Color(0x0F183048) : const Color(0x14FFFFFF);
    final radius = glossCorner(theme, RawCorner.small);
    GlossSurfaceDecoration face;
    if (chosen) {
      // The panel's own floor lit under the current place, a jade gel level
      // with it, not a plate set on it; with the keys on it the gel's light
      // glows up from its foot.
      final glow = glossKeyedGlow(c);
      face = glossLitFloor(
        c,
        radius: radius,
      ).copyWith(glow: glow.withValues(alpha: glow.a * keyed));
    } else {
      // Under the pointer or the keys the row takes the even pale glaze, the
      // keys' the gel's light glowing up from its foot; no edge lights.
      face = glossRowGlaze(
        c,
        highlight: states.contains(WidgetState.hovered) ? 1 : 0,
        keyed: keyed,
        radius: radius,
      );
    }
    // A press shades it a breath.
    if (pressed) {
      face = face.copyWith(
        top: Color.alphaBlend(shade, face.top),
        middle: Color.alphaBlend(shade, face.middle),
        bottom: Color.alphaBlend(shade, face.bottom),
      );
    }
    final words = layered.foregroundColor ?? c.text;
    return RawTapTargetPadding(
      child: SizedBox(
        height: math.max(40, theme.controlHeight - 4),
        child: AnimatedGlossSurface(
          decoration: face.copyWith(
            foreground: words,
            corners: glossCornersOf(
              theme,
              layered,
              RawCorner.small,
              Directionality.of(context),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: GlossSpacing.medium,
            ),
            child: Row(
              children: [
                IconTheme.merge(
                  data: IconThemeData(
                    size: 20,
                    color: chosen ? c.jadeText : c.textSecondary,
                  ),
                  child: chosen
                      ? destination.selectedIcon ?? destination.icon
                      : destination.icon,
                ),
                const SizedBox(width: GlossSpacing.medium),
                Expanded(
                  child: RawCapCenter(
                    capHeightFactor: glossCapHeightFactor,
                    child: glossContent(
                      destination.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.label.copyWith(
                        fontSize: 15,
                        color: words,
                        fontWeight: chosen ? FontWeight.w700 : FontWeight.w500,
                        fontVariations: glossWeightAxis(
                          chosen ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A destination in a bar, rail or sidebar used by itself, where each is a Tab
/// stop. In a [GlossAppShell] ui_core's shell handles them.
class _Place extends StatelessWidget {
  const _Place({
    required this.destination,
    required this.chosen,
    required this.onPressed,
    required this.face,
  });

  final GlossDestination destination;
  final bool chosen;
  final VoidCallback onPressed;
  final Widget Function(Set<WidgetState> states) face;

  @override
  Widget build(BuildContext context) => KeyedSubtree(
    key: destination.key,
    child: RawButton(
      onPressed: onPressed,
      selected: chosen,
      semanticSelected: chosen,
      semanticLabel: destination.spokenLabel,
      excludeSemantics: true,
      builder: (context, states, _) => face(states),
    ),
  );
}

// A shell-built rail's or sidebar's: the shell chooses.
void _ignore(int _) {}

// Chrome words grow with the reader's text only so far (1.3x), as a
// platform's bars do: past that they would crowd out the glyphs they name.
Widget _clamped(Widget child) =>
    MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: child);

/// The bottom bar with its [places] and the [action] at its end.
Widget _barFrame(BuildContext context, List<Widget> places, Widget? action) {
  final bottom = MediaQuery.paddingOf(context).bottom;
  return _clamped(
    GlossBar(
      edge: AxisDirection.up,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottom),
        child: SizedBox(
          height: GlossNavigationBar.height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final place in places) Expanded(child: place),
              if (action != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: GlossSpacing.small,
                    end: GlossSpacing.regular,
                  ),
                  child: Center(child: action),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The rail with its [places], and [leading] above them.
Widget _railFrame(BuildContext context, List<Widget> places, Widget? leading) {
  final top = MediaQuery.paddingOf(context).top;
  return _clamped(
    GlossBar(
      edge: AxisDirection.right,
      child: RawNavigationSafeArea(
        child: SizedBox(
          width: GlossNavigationRail.width,
          // In a low window, as a phone held sideways, the places scroll.
          child: PrimaryScrollController.none(
            child: RawScrollingBody(
              expand: true,
              minChildHeight: 72,
              child: Padding(
                padding: EdgeInsets.only(
                  top: top + GlossSpacing.medium,
                  bottom: MediaQuery.paddingOf(context).bottom,
                ),
                child: Column(
                  children: [
                    if (leading != null) ...[
                      leading,
                      const SizedBox(height: GlossSpacing.large),
                    ],
                    for (final place in places)
                      SizedBox(height: 72, child: place),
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

/// The sidebar with its [places], [header] above and [footer] at the bottom.
Widget _sideFrame(
  BuildContext context,
  List<Widget> places,
  Widget? header,
  Widget? footer,
) {
  final theme = GlossTheme.of(context);
  final top = MediaQuery.paddingOf(context).top;
  return GlossBar(
    edge: AxisDirection.right,
    child: RawNavigationSafeArea(
      child: SizedBox(
        width: GlossSidebar.width,
        // In a low window the places scroll between the header and the footer.
        child: PrimaryScrollController.none(
          child: RawScrollingBody(
            expand: true,
            minChildHeight: 96,
            // A head starts in the top bar's band (GlossTopBar.height); without
            // one the places start a margin down.
            padding: EdgeInsets.fromLTRB(
              GlossSpacing.medium,
              top + (header == null ? GlossSpacing.regular : 0),
              GlossSpacing.medium,
              GlossSpacing.regular,
            ),
            top: header == null
                ? null
                : Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: GlossSpacing.medium,
                      bottom: GlossSpacing.large,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: GlossTopBar.height,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: DefaultTextStyle(
                          style: glossLetterpress(
                            theme.textTheme.title,
                            theme.colors,
                          ),
                          child: header,
                        ),
                      ),
                    ),
                  ),
            bottom: footer,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final place in places)
                  Padding(
                    padding: const EdgeInsets.only(bottom: GlossSpacing.tight),
                    child: place,
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// The navigation bar at the bottom of a phone.
///
/// ```dart
/// GlossNavigationBar(destinations: const [GlossDestination(icon: Icon(LucideIcons.house), label: Text('Today')), GlossDestination(icon: Icon(LucideIcons.bookOpen), label: Text('Recipes'))], selectedIndex: 0, onDestinationSelected: (index) {})
/// ```
class GlossNavigationBar extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A bar with [destinations], [selectedIndex] selected.
  const GlossNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.action,
    this.style,
  });

  /// The destinations.
  final List<GlossDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the destination pressed.
  final ValueChanged<int> onDestinationSelected;

  /// The app's main action, as a round button at the end of the bar.
  final Widget? action;

  /// Its style, over [GlossThemeData.navigationBarStyle] and
  /// [GlossThemeData.navigationStyle].
  final GlossStyle? style;

  /// The bar's height, without the safe area.
  static const double height = 68;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([
      style,
      GlossTheme.of(context).navigationBarStyle,
      GlossTheme.of(context).navigationStyle,
    ], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) => _barFrame(context, [
    RawNavigationGroup(
      mode: RawNavigationMode.bar,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, d) in destinations.indexed)
            Expanded(
              child: RawNavigationItem(
                index: i,
                child: _Place(
                  destination: d,
                  chosen: i == selectedIndex,
                  onPressed: () => onDestinationSelected(i),
                  face: (states) => _PocketFace(
                    destination: d,
                    states: states,
                    style: GlossStyle.layered([
                      style,
                      GlossTheme.of(context).navigationBarStyle,
                    ]),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  ], action);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>(
          'destinations',
          destinations.map((d) => d.spokenLabel),
        ),
      )
      ..add(IntProperty('selectedIndex', selectedIndex));
  }
}

/// The narrow navigation at the side of a tablet, with an icon and a label for
/// each destination.
///
/// ```dart
/// GlossNavigationRail(destinations: const [GlossDestination(icon: Icon(LucideIcons.house), label: Text('Today')), GlossDestination(icon: Icon(LucideIcons.bookOpen), label: Text('Recipes'))], selectedIndex: 0, onDestinationSelected: (index) {})
/// ```
class GlossNavigationRail extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A rail with [destinations], [selectedIndex] selected.
  const GlossNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.leading,
    this.style,
  }) : _places = null;

  // A rail round places ui_core's shell presses ([GlossAppShell]).
  const GlossNavigationRail._shell(
    this._places, {
    required this.selectedIndex,
    this.leading,
  }) : destinations = const [],
       onDestinationSelected = _ignore,
       style = null;

  final List<Widget>? _places;

  /// The destinations.
  final List<GlossDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the destination pressed.
  final ValueChanged<int> onDestinationSelected;

  /// Something above the destinations, such as a logo.
  final Widget? leading;

  /// Its style, over [GlossThemeData.navigationRailStyle] and
  /// [GlossThemeData.navigationStyle].
  final GlossStyle? style;

  /// The rail's width.
  static const double width = 88;

  @override
  Widget build(BuildContext context) => RawNavigationGroup(
    mode: RawNavigationMode.rail,
    selectedIndex: selectedIndex,
    count: destinations.length,
    child: glossPartBody(
      context,
      RawStyleOf([
        style,
        GlossTheme.of(context).navigationRailStyle,
        GlossTheme.of(context).navigationStyle,
      ], const {}),
      _buildPart,
    ),
  );

  Widget _buildPart(BuildContext context) => _railFrame(
    context,
    _places ??
        [
          for (final (i, d) in destinations.indexed)
            RawNavigationItem(
              index: i,
              child: _Place(
                destination: d,
                chosen: i == selectedIndex,
                onPressed: () => onDestinationSelected(i),
                face: (states) => _PocketFace(
                  destination: d,
                  states: states,
                  style: GlossStyle.layered([
                    style,
                    GlossTheme.of(context).navigationRailStyle,
                  ]),
                ),
              ),
            ),
        ],
    leading,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>(
          'destinations',
          destinations.map((d) => d.spokenLabel),
        ),
      )
      ..add(IntProperty('selectedIndex', selectedIndex));
  }
}

/// The wide navigation at the side of a desktop window, with a row for each
/// destination.
///
/// ```dart
/// GlossSidebar(destinations: const [GlossDestination(icon: Icon(LucideIcons.house), label: Text('Today')), GlossDestination(icon: Icon(LucideIcons.bookOpen), label: Text('Recipes'))], selectedIndex: 0, onDestinationSelected: (index) {})
/// ```
class GlossSidebar extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A sidebar with [destinations], [selectedIndex] selected.
  const GlossSidebar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.header,
    this.footer,
    this.style,
  }) : _places = null;

  // A sidebar round places ui_core's shell presses ([GlossAppShell]).
  const GlossSidebar._shell(
    this._places, {
    required this.selectedIndex,
    this.header,
    this.footer,
  }) : destinations = const [],
       onDestinationSelected = _ignore,
       style = null;

  final List<Widget>? _places;

  /// The destinations.
  final List<GlossDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the destination pressed.
  final ValueChanged<int> onDestinationSelected;

  /// Something above the destinations, such as the app's name.
  final Widget? header;

  /// Something at the bottom, such as the account.
  final Widget? footer;

  /// Its style, over [GlossThemeData.sidebarStyle] and
  /// [GlossThemeData.navigationStyle].
  final GlossStyle? style;

  /// The sidebar's width.
  static const double width = 248;

  @override
  Widget build(BuildContext context) => RawNavigationGroup(
    mode: RawNavigationMode.sidebar,
    selectedIndex: selectedIndex,
    count: destinations.length,
    child: glossPartBody(
      context,
      RawStyleOf([
        style,
        GlossTheme.of(context).sidebarStyle,
        GlossTheme.of(context).navigationStyle,
      ], const {}),
      _buildPart,
    ),
  );

  Widget _buildPart(BuildContext context) => _sideFrame(
    context,
    _places ??
        [
          for (final (i, d) in destinations.indexed)
            RawNavigationItem(
              index: i,
              child: _Place(
                destination: d,
                chosen: i == selectedIndex,
                onPressed: () => onDestinationSelected(i),
                face: (states) => _SideFace(
                  destination: d,
                  states: states,
                  style: GlossStyle.layered([
                    style,
                    GlossTheme.of(context).sidebarStyle,
                  ]),
                ),
              ),
            ),
        ],
    header,
    footer,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>(
          'destinations',
          destinations.map((d) => d.spokenLabel),
        ),
      )
      ..add(IntProperty('selectedIndex', selectedIndex));
  }
}

/// An app's navigation: a bottom bar on a phone, a rail from 600 wide and a
/// sidebar from 1024. Each destination keeps its own pages, built from
/// [branches].
///
/// A page pushed with `Navigator.of(context).push` opens beside the navigation;
/// on a phone it covers the bottom bar unless [hideBarOnPush] is false. Push it
/// on the root navigator to cover everything. For go_router's
/// `StatefulShellRoute` use [GlossAppShell.router].
///
/// ```dart
/// GlossAppShell(header: const GlossBrand('Shelf'), destinations: const [GlossDestination(icon: Icon(LucideIcons.bookOpen), label: Text('Books')), GlossDestination(icon: Icon(LucideIcons.settings), label: Text('Settings'))], branches: [(context) => const Text('Books'), (context) => const Text('Settings')])
/// ```
class GlossAppShell extends StatefulWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.appShellStyle].
  final GlossStyle? style;

  /// Navigation with [destinations], each with its first page from [branches].
  const GlossAppShell({
    this.style,
    super.key,
    required this.destinations,
    required List<WidgetBuilder> this.branches,
    this.selectedIndex,
    this.onDestinationSelected,
    this.header,
    this.footer,
    this.action,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.hideBarOnPush = true,
  }) : body = null,
       showBar = true,
       assert(
         destinations.length == branches.length,
         'Each place has its root page.',
       );

  /// Navigation around [body], for a router that keeps the pages itself, such
  /// as go_router's `StatefulNavigationShell`. Set [showBar] to false to hide a
  /// phone's bar on a pushed page.
  ///
  /// ```dart
  /// GlossAppShell.router(destinations: const [GlossDestination(icon: Icon(LucideIcons.bookOpen), label: Text('Books')), GlossDestination(icon: Icon(LucideIcons.settings), label: Text('Settings'))], selectedIndex: 0, onDestinationSelected: (index) {}, body: const Text('Books'))
  /// ```
  const GlossAppShell.router({
    this.style,
    super.key,
    required this.destinations,
    required Widget this.body,
    required int this.selectedIndex,
    required ValueChanged<int> this.onDestinationSelected,
    this.header,
    this.footer,
    this.action,
    this.showBar = true,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = false;

  /// The app's main pages, two to five.
  final List<GlossDestination> destinations;

  /// The first page of each destination, in the same order; null in
  /// [GlossAppShell.router].
  final List<WidgetBuilder>? branches;

  /// The router's current page, in [GlossAppShell.router].
  final Widget? body;

  /// The selected destination; null keeps it inside, starting with the first.
  final int? selectedIndex;

  /// Called with the index of the destination pressed. Pressing the selected
  /// one goes back to its first page.
  final ValueChanged<int>? onDestinationSelected;

  /// What stands above the destinations in the rail and the sidebar: usually a
  /// [GlossBrand].
  final Widget? header;

  /// What stands at the bottom of the sidebar, such as the account.
  final Widget? footer;

  /// The app's main action, a [GlossActKey]: at the end of the bottom bar, or
  /// under [header] in the rail and the sidebar.
  final Widget? action;

  /// Navigator keys for the destinations, to push a page from outside, as from
  /// a notification; null creates them.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where back goes from a destination's first page.
  final RawBranchBackBehavior backBehavior;

  /// Whether a pushed page hides the bottom bar on a phone.
  final bool hideBarOnPush;

  /// Whether a phone's bottom bar is shown, in [GlossAppShell.router].
  final bool showBar;

  @override
  State<GlossAppShell> createState() => _GlossAppShellState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>('destinations', [
          for (final d in destinations) d.spokenLabel,
        ]),
      )
      ..add(IntProperty('branches', branches?.length, defaultValue: null))
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(
        EnumProperty<RawBranchBackBehavior>(
          'backBehavior',
          backBehavior,
          defaultValue: RawBranchBackBehavior.firstDestination,
        ),
      )
      ..add(
        FlagProperty(
          'hideBarOnPush',
          value: hideBarOnPush,
          ifFalse: 'bar kept under pushed pages',
        ),
      )
      ..add(FlagProperty('showBar', value: showBar, ifFalse: 'bar hidden'));
  }
}

class _GlossAppShellState extends State<GlossAppShell> {
  int _own = 0;

  int get _selected => widget.selectedIndex ?? _own;

  void _select(int index) {
    if (widget.selectedIndex == null) setState(() => _own = index);
    widget.onDestinationSelected?.call(index);
  }

  // Gloss's own widths: the rail from 600, the sidebar from 1024, a little
  // before ui_core's 1200, where a desk's window has room for it.
  static RawNavigationMode _modeFor(double width) =>
      width < GlossMetrics.railBreakpoint
      ? RawNavigationMode.bar
      : width < GlossMetrics.sidebarBreakpoint
      ? RawNavigationMode.rail
      : RawNavigationMode.sidebar;

  Widget _place(
    BuildContext context,
    RawNavigationDestination destination,
    RawDestinationDetails details,
  ) {
    // ui_core's shell draws nothing of a place's glyph: each destination
    // rides in its data, and Gloss's faces draw its widget.
    final d = destination.data! as GlossDestination;
    return KeyedSubtree(
      key: d.key,
      child: details.mode == RawNavigationMode.sidebar
          ? _SideFace(destination: d, states: details.states, style: null)
          : _PocketFace(destination: d, states: details.states, style: null),
    );
  }

  // The brand, and the act under it, atop a rail or a sidebar.
  Widget? _head(bool wide) {
    final act = widget.action;
    if (act == null) return widget.header;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: wide
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        ?widget.header,
        // In a sidebar the act stands on the start line the name and the
        // places' glyphs keep, a gap under the name's band.
        Padding(
          padding: EdgeInsets.only(
            top: wide && widget.header != null
                ? GlossSpacing.large
                : GlossSpacing.small,
            bottom: GlossSpacing.small,
          ),
          child: act,
        ),
      ],
    );
  }

  Widget _navigation(BuildContext context, RawNavigationDetails details) =>
      switch (details.mode) {
        RawNavigationMode.sidebar => GlossSidebar._shell(
          details.destinations,
          selectedIndex: details.selectedIndex,
          header: _head(true),
          footer: widget.footer,
        ),
        RawNavigationMode.rail => GlossNavigationRail._shell(
          details.destinations,
          selectedIndex: details.selectedIndex,
          leading: _head(false),
        ),
        // The bar: the places as the tab bar, the act in a cell of its own
        // beside them, outside the tabs.
        _ => _barFrame(context, [
          details.group(
            Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final place in details.destinations)
                  Expanded(child: place),
              ],
            ),
          ),
        ], widget.action),
      };

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([widget.style, GlossTheme.of(context).appShellStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final branches = widget.branches;
    final shell = branches == null
        ? RawAdaptiveShell(
            destinations: [
              for (final d in widget.destinations)
                RawNavigationDestination(
                  label: d.spokenLabel,
                  labelWidget: d.label,
                  icon: d.icon,
                  data: d,
                ),
            ],
            selectedIndex: _selected,
            onDestinationSelected: _select,
            modeForWidth: _modeFor,
            showNavigation: widget.showBar,
            destinationBuilder: _place,
            navigationBuilder: _navigation,
            body: widget.body!,
          )
        : RawAdaptiveShell.branches(
            destinations: [
              for (final d in widget.destinations)
                RawNavigationDestination(
                  label: d.spokenLabel,
                  labelWidget: d.label,
                  icon: d.icon,
                  data: d,
                ),
            ],
            branches: branches,
            navigatorKeys: widget.navigatorKeys,
            backBehavior: widget.backBehavior,
            hideBarOnPush: widget.hideBarOnPush,
            selectedIndex: _selected,
            onDestinationSelected: _select,
            modeForWidth: _modeFor,
            destinationBuilder: _place,
            navigationBuilder: _navigation,
          );
    return ColoredBox(color: theme.colors.page, child: shell);
  }
}

/// The app's name above the navigation, or its first letter in a rail. A screen
/// reader reads the name once, as a heading.
///
/// ```dart
/// const GlossBrand('Shelf')
/// ```
class GlossBrand extends StatelessWidget {
  /// The largest text scale for the name; null sets no limit.
  final double? maxTextScale;

  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.brandStyle].
  final GlossStyle? style;

  /// The app's [name].
  const GlossBrand(this.name, {this.style, this.maxTextScale = 1.5, super.key});

  /// The app's name.
  final String name;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).brandStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 120;
        final style = glossLetterpress(theme.textTheme.title, theme.colors);
        return Semantics(
          header: true,
          label: name,
          child: ExcludeSemantics(
            // Narrow, atop a rail, its initial is centred.
            child: narrow
                ? Padding(
                    padding: const EdgeInsets.all(GlossSpacing.regular),
                    child: Text(
                      name.isEmpty
                          ? name
                          : upperCaseFor(
                              name.characters.first,
                              Localizations.maybeLocaleOf(context),
                            ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: style,
                    ),
                  )
                // Wide, atop a sidebar, the name stands in the top bar's band
                // with its capitals centred as the bar's title's are, so the
                // two share a line, and on the start line of the places'
                // glyphs. Like the bar's title it grows up to 1.5x.
                : SizedBox(
                    height: GlossTopBar.height,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: RawCapCenter(
                        capHeightFactor: glossCapHeightFactor,
                        child: Text(
                          name,
                          textScaler: MediaQuery.textScalerOf(context).clamp(
                            maxScaleFactor: maxTextScale ?? double.infinity,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: style,
                        ),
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
    properties.add(StringProperty('name', name));
  }
}

/// The app's main action in a [GlossAppShell], such as adding something: a
/// round button with [icon] in a phone's bar and a rail, a button with [label]
/// too in a sidebar. It is in the accent colour unless [accent] is false.
///
/// ```dart
/// GlossActKey(icon: const Icon(LucideIcons.plus), label: 'Add book', onPressed: () {})
/// ```
class GlossActKey extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.actKeyStyle].
  final GlossStyle? style;

  /// An action [label] with [icon].
  const GlossActKey({
    this.style,
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.accent = true,
  });

  /// The icon; an [Icon] takes the button's size and colour.
  final Widget icon;

  /// The label in a sidebar, elsewhere the tooltip and the name for a screen
  /// reader. An empty one shows the icon alone everywhere.
  final String label;

  /// Called when pressed; null disables the button.
  final VoidCallback? onPressed;

  /// Whether it is in the accent colour.
  final bool accent;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).actKeyStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final wide =
        label.isNotEmpty &&
        MediaQuery.sizeOf(context).width >= GlossMetrics.sidebarBreakpoint;
    if (wide) {
      final glyph = IconTheme.merge(
        data: const IconThemeData(size: 18),
        child: icon,
      );
      return accent
          ? GlossButton.filled(
              onPressed: onPressed,
              icon: glyph,
              child: Text(label),
            )
          : GlossButton(onPressed: onPressed, icon: glyph, child: Text(label));
    }
    return accent
        ? GlossIconButton.filled(
            onPressed: onPressed,
            tooltip: label,
            icon: icon,
          )
        : GlossIconButton(onPressed: onPressed, tooltip: label, icon: icon);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Object?>('label', label))
      ..add(FlagProperty('accent', value: accent, ifFalse: 'pearl'));
  }
}

/// Tabs: a thumb slides to the selected one. They are one Tab stop with the
/// arrow keys between them.
///
/// ```dart
/// GlossTabBar(tabs: const [Text('Ingredients'), Text('Method')], selectedIndex: 0, onTap: (index) {})
/// ```
class GlossTabBar extends StatefulWidget {
  /// The largest text scale for the tabs; null sets no limit.
  final double? maxTextScale;

  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Tabs labelled [tabs], [selectedIndex] selected.
  const GlossTabBar({
    this.maxTextScale = 1.5,
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTap,
    this.expand,
    this.style,
  });

  /// The tabs' labels.
  final List<Widget> tabs;

  /// The current tab.
  final int selectedIndex;

  /// Called with the index of the tab pressed.
  final ValueChanged<int> onTap;

  /// Whether they fill their row; null does so in a window under 600 wide.
  final bool? expand;

  /// Its style, over [GlossThemeData.tabBarStyle].
  final GlossStyle? style;

  @override
  State<GlossTabBar> createState() => _GlossTabBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<Widget>('tabs', tabs))
      ..add(IntProperty('selectedIndex', selectedIndex));
  }
}

class _GlossTabBarState extends State<GlossTabBar>
    with TickerProviderStateMixin {
  late RawTabController _tabs = _controller();

  // The tab last reported (or given): a choice is reported once, even while
  // the thumb's spring runs on and the parent has not chosen it yet.
  late int _reported = widget.selectedIndex;

  // The thumb's spring is Gloss's (a little give as it lands).
  RawTabController _controller() => RawTabController(
    motion: const RawMotion.spring(dampingRatio: 0.8, stiffness: 600),
    length: widget.tabs.length,
    initialIndex: widget.selectedIndex,
    vsync: this,
  )..addListener(_chosen);

  void _chosen() {
    if (_tabs.index == _reported) return;
    _reported = _tabs.index;
    widget.onTap(_tabs.index);
  }

  // How far in its trough a tab lies.
  static const double _inset = 3;

  @override
  void didUpdateWidget(GlossTabBar old) {
    super.didUpdateWidget(old);
    _reported = widget.selectedIndex;
    if (old.tabs.length != widget.tabs.length) {
      _tabs.dispose();
      _tabs = _controller();
    } else if (_tabs.index != widget.selectedIndex) {
      _tabs.animateTo(widget.selectedIndex);
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  // A tab's words grow with the reader's text up to 1.5x: past that two tabs no longer share a phone's width.
  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([widget.style, GlossTheme.of(context).tabBarStyle], const {}),
    _buildPart,
    decorate: false,
    pad: false,
  );

  Widget _buildPart(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: widget.maxTextScale ?? double.infinity,
    child: Builder(builder: _build),
  );

  Widget _build(BuildContext context) {
    final tabs = widget.tabs;
    assert(tabs.length >= 2, 'A tab bar has two tabs or more.');
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final fill = widget.expand ?? MediaQuery.sizeOf(context).width < 600;
    final styles = RawStyleOf([widget.style, theme.tabBarStyle], const {});
    final height = glossBodySize(
      styles,
      Size(0, theme.controlHeight - 4),
    ).height;
    final outer = glossCornersOf(
      theme,
      styles,
      RawCorner.full,
      Directionality.of(context),
    );
    final mould = glossMould(styles, theme);
    var trough = GlossSurfaceDecoration.well(c).copyWith(
      corners: outer,
      shape: mould,
      side: styles.side,
      edge: styles.sideColor,
      depth: styles.depth,
      shadows: styles.shadows,
    );
    if (styles.backgroundColor != null) {
      trough = trough.glazed(styles.backgroundColor!);
    }
    final label = theme.textTheme.label.copyWith(fontSize: 15);
    final painter = TextPainter(textDirection: TextDirection.ltr);
    var widest = 0.0;
    for (final t in tabs) {
      painter
        ..text = TextSpan(text: glossLabelText(t), style: label)
        ..layout();
      widest = math.max(widest, painter.width);
    }
    painter.dispose();
    final slot =
        widest * MediaQuery.textScalerOf(context).scale(1) +
        2 * GlossSpacing.large;
    const inset = _inset;
    return LayoutBuilder(
      builder: (context, box) {
        final natural = !fill && tabs.any((t) => t is! Text);
        final width = natural
            ? null
            : fill && box.hasBoundedWidth
            ? box.maxWidth
            : math.min(
                slot * tabs.length + 2 * inset,
                box.hasBoundedWidth ? box.maxWidth : double.infinity,
              );
        final strip = Padding(
          padding: const EdgeInsets.all(inset),
          child: RawTabBar(
            controller: _tabs,
            tabs: [
              for (final t in tabs)
                RawTab(label: glossLabelText(t), labelWidget: t),
            ],
            indicatorBuilder: (context, details) => GlossSurface(
              decoration: GlossSurfaceDecoration.pearl(c).copyWith(
                lift: .75,
                corners: glossCornersInset(outer, inset),
                shape: glossInsetMould(mould, inset),
              ),
            ),
            tabBuilder: (context, tab, details) =>
                _tab(context, tab, details, height - 2 * inset),
          ),
        );
        final bar = SizedBox(
          width: width,
          height: height,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(child: GlossSurface(decoration: trough)),
              if (natural) strip else Positioned.fill(child: strip),
            ],
          ),
        );
        return Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: natural ? IntrinsicWidth(child: bar) : bar,
        );
      },
    );
  }

  Widget _tab(
    BuildContext context,
    RawTab tab,
    RawTabDetails details,
    double height,
  ) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final label = theme.textTheme.label.copyWith(fontSize: 15);
    final chosen = details.selection >= 0.5;
    final layered = RawStyleOf(
      [widget.style, theme.tabBarStyle],
      {...details.states, if (chosen) WidgetState.selected},
    );
    final weight = chosen ? FontWeight.w700 : FontWeight.w600;
    final pointed =
        details.states.contains(WidgetState.hovered) &&
        !details.states.contains(WidgetState.disabled);
    return RawTapTargetPadding(
      child: SizedBox(
        height: height,
        child: GlossGlazeHighlight(
          // Under a mouse the words alone answer.
          focused: details.states.contains(WidgetState.focused),
          pressed: details.states.contains(WidgetState.pressed),
          inside: true,
          // The glaze lies where the chosen tab's plate does.
          corners: glossCornersInset(
            glossCornersOf(
              theme,
              layered,
              RawCorner.full,
              Directionality.of(context),
            ),
            _inset,
          ),
          child: Center(
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsets.symmetric(horizontal: GlossSpacing.small),
              // Too long for its tab at a large size: a little smaller, never
              // cut.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: RawCapCenter(
                  capHeightFactor: glossCapHeightFactor,
                  child: glossContent(
                    tab.labelWidget ?? Text(tab.label),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: label
                        .copyWith(
                          color:
                              layered.foregroundColor ??
                              (chosen || pointed ? c.text : c.textSecondary),
                          fontWeight: weight,
                          fontVariations: glossWeightAxis(weight),
                        )
                        .merge(layered.textStyle),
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
