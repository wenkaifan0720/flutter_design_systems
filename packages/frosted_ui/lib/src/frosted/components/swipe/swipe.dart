import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/face.dart';
import '../../parts/panel.dart';
import '../../theme.dart';
import '../../parts/styled.dart';
import '../../parts/words.dart';

/// What a [FrostedSwipeAction] is highlighted as: [quiet] the tint in a hairline,
/// [accent] the ink act of something worth doing (Pin, Pay), [destructive] the
/// danger fill of a loss (Delete).
enum FrostedSwipeTone {
  /// The tint in a hairline.
  quiet,

  /// The ink act: something worth doing.
  accent,

  /// The danger fill: a loss.
  destructive,
}

/// One action a swiped row reveals: a [label] under a glyph on a tile of
/// its [tone].
@immutable
class FrostedSwipeAction {
  /// Creates a [FrostedSwipeAction].
  const FrostedSwipeAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.tone = FrostedSwipeTone.quiet,
  });

  /// The word, and what a screen reader calls the action.
  final Widget label;

  /// The glyph, from the Lucide set.
  final Widget icon;

  /// What the action does.
  final VoidCallback onPressed;

  /// How its tile is highlighted.
  final FrostedSwipeTone tone;
}

/// Actions revealed by swiping a row sideways: dragging the row uncovers tiles
/// ([FrostedSwipeAction], 84 wide with the 8 toward the row, corners of 14)
/// standing in the gap it leaves, the first nearest the edge. Let go past half
/// their width and the row settles open; short of that it settles shut. A press
/// on an open row closes it, a press on a tile does it and closes the row. With
/// [fullSwipe] a drag past 65% of the width does the first action on that edge
/// (the row's delete), its tile widening to say so. The arrows open a side from
/// the keyboard and Escape closes it; each action is also a custom action on
/// the row, so a screen reader reaches it without the gesture. ui_core's
/// [RawSwipeActions] is the behaviour. [initiallyOpen] starts the row open, its
/// trailing actions showing (the leading ones when it has no trailing): a
/// preview, or a one-time hint that the row swipes; it closes as any open row
/// does. The tiles are as tall as the row, and the row is at least a target
/// tall ([FrostedBreakpoints.hitTargetOf]).
///
/// ```dart
/// FrostedSwipeActions(trailing: [FrostedSwipeAction(label: Text('Delete'), icon: Icon(FrostedGlyphs.delete), tone: FrostedSwipeTone.destructive, onPressed: delete)], fullSwipe: true, child: row)
/// ```
class FrostedSwipeActions extends StatelessWidget {
  /// [child] with [leading] and [trailing] actions behind its edges.
  const FrostedSwipeActions({
    required this.child,
    this.leading = const [],
    this.trailing = const [],
    this.fullSwipe = false,
    this.initiallyOpen = false,
    this.style,
    super.key,
  });

  /// The row.
  final Widget child;

  /// The actions under the leading edge.
  final List<FrostedSwipeAction> leading;

  /// The actions under the trailing edge.
  final List<FrostedSwipeAction> trailing;

  /// Whether a drag most of the way across does the edge's first action.
  final bool fullSwipe;

  /// Whether it starts open: the trailing actions showing (the leading
  /// ones when it has no trailing).
  final bool initiallyOpen;

  static RawSwipeAction _behind(FrostedSwipeAction a) => RawSwipeAction(
    label: frostedPlainText(a.label) ?? '',
    onPressed: a.onPressed,
    isDestructiveAction: a.tone == FrostedSwipeTone.destructive,
    data: a,
  );

  /// This part's style, over the theme's `components.swipeActions`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.swipeActions],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    var extent = FrostedChromeMetrics.swipeBlock;
    for (final action in [...leading, ...trailing]) {
      final text = TextPainter(
        text: TextSpan(
          text: upperCaseFor(
            frostedPlainText(action.label) ?? '',
            Localizations.maybeLocaleOf(context),
          ),
          style: context.frostedTheme.textTheme.overline,
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final required =
          text.width.ceilToDouble() + FrostedChromeMetrics.swipeGap + 12;
      if (required > extent) extent = required;
      text.dispose();
    }
    return ClipRect(
      // The row slides within its own lane: what it leaves behind goes under
      // the lane's start or end, never out over the page's gutter (ui_core
      // clips the actions only). The lane reaches as far as a tile's focus
      // ring along the swipe and is open above and below, as ui_core's strip
      // is, so no shadow is cut there.
      clipper: const _Lane(
        FrostedChromeMetrics.focusRingGap + FrostedChromeMetrics.focusRingWidth,
      ),
      // A pointer drags the row too: the open hand over it while it has acts
      // to show, open or shut (a part in the row that takes a press, and the
      // acts once shown, keep their own cursor).
      child: MouseRegion(
        cursor: leading.isEmpty && trailing.isEmpty
            ? MouseCursor.defer
            : SystemMouseCursors.grab,
        child: RawSwipeActions(
          startActions: [for (final a in leading) _behind(a)],
          endActions: [for (final a in trailing) _behind(a)],
          actionExtent: extent,
          fullSwipe: fullSwipe,
          fullSwipeFraction: FrostedChromeMetrics.swipeFull,
          initiallyOpen: initiallyOpen,
          actionBuilder: (tileContext, action, state) => _Tile(
            action.data! as FrostedSwipeAction,
            state.states,
            Directionality.of(context),
          ),
          // The tiles stand as tall as the row, so the row is at least a
          // target tall: the floor, 40.
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: FrostedBreakpoints.hitTargetOf(context),
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(
        IterableProperty<FrostedSwipeAction>(
          'leading',
          leading,
          defaultValue: const [],
        ),
      )
      ..add(
        IterableProperty<FrostedSwipeAction>(
          'trailing',
          trailing,
          defaultValue: const [],
        ),
      )
      ..add(FlagProperty('fullSwipe', value: fullSwipe, ifTrue: 'fullSwipe'))
      ..add(
        FlagProperty(
          'initiallyOpen',
          value: initiallyOpen,
          ifTrue: 'initiallyOpen',
        ),
      );
  }
}

class _Lane extends CustomClipper<Rect> {
  const _Lane(this.reach);

  final double reach;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-reach, -size.height, size.width + reach, 2 * size.height);

  // The clip itself, so a reader of the paint clip sees where it cuts.
  @override
  Rect getApproximateClipRect(Size size) => getClip(size);

  @override
  bool shouldReclip(_Lane old) => old.reach != reach;
}

/// One revealed tile: the glyph over the word on its tone's typeface, a gap of
/// 8 toward the row; its surface dims while pressed and wears the focus ring
/// from the keyboard.
class _Tile extends StatelessWidget {
  const _Tile(this.action, this.states, this.direction);

  final FrostedSwipeAction action;
  final Set<WidgetState> states;

  /// The page's direction. ui_core lays the end side's tiles out reversed
  /// (its first nearest the edge), which the gap toward the row follows;
  /// the surface's words read in the page's own direction, so a word cut at
  /// large text loses its end, not its start.
  final TextDirection direction;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final (
      Color ink,
      Color? fill,
      List<Gradient> gradients,
      Color? ring,
      Color? sheen,
      List<BoxShadow> shadows,
    ) = switch (action.tone) {
      FrostedSwipeTone.quiet => (
        t.colorScheme.textPrimary,
        t.glass.tint,
        const <Gradient>[],
        t.colorScheme.border,
        null,
        const <BoxShadow>[],
      ),
      FrostedSwipeTone.accent => (
        t.colorScheme.onButton,
        null,
        <Gradient>[t.colorScheme.buttonFill],
        null,
        t.colorScheme.buttonSheen,
        // Flat, as the other tones are: the tiles lie in the row's lane,
        // under its edges, where a button's drop was cut flat at their foot.
        const <BoxShadow>[],
      ),
      FrostedSwipeTone.destructive => (
        t.colorScheme.onDanger,
        t.colorScheme.danger,
        const <Gradient>[],
        null,
        t.colorScheme.buttonSheen,
        const <BoxShadow>[],
      ),
    };
    final face = FrostedGlass(
      material: FrostedMaterial.paint,
      radius: BorderRadius.circular(
        t.corner(RawCorner.medium, FrostedCorners.r14),
      ),
      color: fill,
      gradients: gradients,
      ring: ring,
      sheen: sheen,
      shadows: shadows,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: FrostedSpacing.s4,
        children: [
          IconTheme.merge(
            data: IconThemeData(size: FrostedIconSize.i20, color: ink),
            child: action.icon,
          ),
          frostedText(
            context,
            frostedUpper(
              action.label,
              locale: Localizations.maybeLocaleOf(context),
            ),
            t.textTheme.overline.c(ink),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
    return Padding(
      // The tiles lie in a row whose start is the row's edge.
      padding: const EdgeInsetsDirectional.only(
        end: FrostedChromeMetrics.swipeGap,
      ),
      child: Directionality(
        textDirection: direction,
        child: frostedRingFor(
          states,
          states.contains(WidgetState.pressed)
              ? Opacity(opacity: 0.7, child: face)
              : face,
          radius: t.corner(RawCorner.medium, FrostedCorners.r14),
        ),
      ),
    );
  }
}
