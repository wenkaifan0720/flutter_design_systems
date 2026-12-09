/// Actions behind a list row, revealed by a swipe, painted on ui_core's
/// swipe actions; and swipe-to-delete.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../helpers/kit_paint.dart';
import '../component_themes.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'tag.dart';

/// One action a [MinimalSwipeActions] row reveals: a square the row's full
/// height on the muted background, holding the glyph over a short label in its
/// [tone]'s colour.
///
/// Destructive actions say `destructive: true` (the destructive colour): a
/// "Delete" is in the full text colour until it says so, as Minimal never reads a
/// label's words (they are a word in one language only). Every other word
/// is the full text colour, or a status's own colour — `success` for a "done",
/// `warning` for a snooze — and `neutral` is the quiet text colour of a "more".
///
/// ```dart
/// MinimalSwipeAction('Archive', icon: Icon(LucideIcons.archive), onPressed: archive)
/// ```
@immutable
class MinimalSwipeAction {
  /// An action saying [label] behind a row.
  const MinimalSwipeAction(
    this.label, {
    required this.onPressed,
    this.icon,
    this.destructive = false,
    this.tone,
  });

  /// The word under the glyph, and what a screen reader offers as the row's
  /// custom action.
  final String label;

  /// Runs it; the row closes after.
  final VoidCallback onPressed;

  /// A glyph over the label.
  final Widget? icon;

  /// The destructive register: the destructive colour, whatever [tone] says.
  final bool destructive;

  /// The text's colour; null takes the full text colour (the destructive colour for
  /// [destructive]).
  final MinimalTone? tone;

  /// The tone this action resolves to.
  MinimalTone get resolvedTone =>
      destructive ? MinimalTone.destructive : (tone ?? MinimalTone.primary);
}

/// Leading and trailing swipe actions for a list row: dragging the row
/// aside reveals square actions the row's full height on the muted background,
/// a hairline between each, with no rounding and no gap: the acts are
/// words, as everything in Minimal is; no block of colour stands behind
/// them.
///
/// The row snaps open past half its actions' width (or on a flick) and
/// closed below it; while open, a tap on the row closes it rather than
/// opening the row. Full swipe is opt-in ([allowsFullSwipe]): past 60 % of
/// the row the FIRST action on that edge grows to meet it and runs on
/// release (a [MinimalSwipeAction.destructive] one slides the row away first).
/// The keyboard opens a side with the arrows and focuses its first action
/// (Escape closes it, focus back in the row); every action is also offered
/// as a custom semantics action, so the row is fully usable without the
/// gesture. Right-to-left layouts mirror the edges. The behaviour is
/// ui_core's ([RawSwipeActions]); Minimal paints it.
///
/// ```dart
/// MinimalSwipeActions(trailing: [MinimalSwipeAction('Delete', destructive: true, icon: Icon(LucideIcons.trash2), onPressed: delete)], child: row)
/// ```
class MinimalSwipeActions extends StatelessWidget {
  /// [child] with actions behind it.
  const MinimalSwipeActions({
    super.key,
    required this.child,
    this.leading = const [],
    this.trailing = const [],
    this.allowsFullSwipe = false,
    this.initiallyOpen = false,
    this.style,
  });

  /// The row — usually a [MinimalThemeData.rowHeight] row with its own
  /// hairline.
  final Widget child;

  /// Actions revealed by a drag toward the trailing edge, first nearest the
  /// leading edge.
  final List<MinimalSwipeAction> leading;

  /// Actions revealed by a drag toward the leading edge, first nearest the
  /// trailing edge.
  final List<MinimalSwipeAction> trailing;

  /// A long swipe past 60 % of the row performs the first action on that
  /// edge.
  final bool allowsFullSwipe;

  /// Start with the trailing actions revealed (the leading ones when there
  /// are no trailing ones): a preview, or a one-time hint that the row
  /// swipes.
  final bool initiallyOpen;

  /// The revealed squares' style, over `components.swipeActions`, for each
  /// square's state (`pressed`, `focused`, `hovered`): `fill` its background,
  /// `side` (or `edge`) the rule toward the row, `overlay` its overlay,
  /// `foreground` its word's and glyph's colour (over every action's tone),
  /// `textStyle` the word's type, `iconColor` and `iconSize` the glyph,
  /// `padding` its space, and `minimumSize`, `maximumSize` and `fixedSize`
  /// the least width of a square (the widest word still widens them). The
  /// squares butt into one strip under the row and take their taps from
  /// ui_core's: `shape`, `borderRadius`, `corners`, `shadows`, `depth`
  /// and `tapTargetSize` do not apply.
  final MinimalStyle? style;

  /// The least width each revealed action takes. A word wider than that at
  /// the current text size (a larger text, a longer language) widens every
  /// square on the row to it, so no word runs into its square's edge.
  static const double actionWidth = 64;

  /// The squares' width on this row: [actionWidth], or the widest word with
  /// its square's side space where that is wider.
  double _extent(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.swipeActions], const {});
    final type = so.text(_ActionCell.labelStyleOf(t), t.foreground);
    final air = so.paddingIn(context)?.horizontal ?? 2 * _ActionCell.padH;
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    var extent = so.boxSize(const Size(actionWidth, 0)).width;
    for (final a in [...leading, ...trailing]) {
      final word = TextPainter(
        text: TextSpan(text: a.label, style: type),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      extent = math.max(extent, (word.width + air).ceilToDouble());
      word.dispose();
    }
    return extent;
  }

  static RawSwipeAction _design(MinimalSwipeAction a) => RawSwipeAction(
    label: a.label,
    onPressed: () {
      HapticFeedback.selectionClick();
      a.onPressed();
    },
    isDestructiveAction: a.destructive,
    data: a,
  );

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    // The row slides within its own box: what moves past the list's edge
    // is cut there, never hanging past the hairlines or over a neighbour.
    return ClipRect(
      child: RawSwipeActions(
        // The arrow, as over every Minimal control but a link.
        mouseCursor: SystemMouseCursors.basic,
        startActions: [for (final a in leading) _design(a)],
        endActions: [for (final a in trailing) _design(a)],
        actionExtent: _extent(context),
        fullSwipe: allowsFullSwipe,
        initiallyOpen: initiallyOpen,
        actionBuilder: (context, action, state) => _ActionCell(
          action: action.data! as MinimalSwipeAction,
          state: state,
          styles: [style, t.components.swipeActions],
        ),
        // The row's own ground, so the actions stay hidden under it until
        // it moves.
        child: ColoredBox(color: t.background, child: child),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<MinimalSwipeAction>('leading', leading))
      ..add(IterableProperty<MinimalSwipeAction>('trailing', trailing))
      ..add(
        FlagProperty(
          'allowsFullSwipe',
          value: allowsFullSwipe,
          ifTrue: 'allowsFullSwipe',
        ),
      )
      ..add(
        FlagProperty(
          'initiallyOpen',
          value: initiallyOpen,
          ifTrue: 'initiallyOpen',
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// One revealed square: the muted background with a hairline on its side toward
/// the row (between two squares, and between the row and the inner one;
/// none at the row's outer edge), the
/// glyph over the label in the tone's colour when the row is tall enough to
/// carry both at the current text scale, else the label alone; the word is
/// what says what the square does.
class _ActionCell extends StatelessWidget {
  const _ActionCell({
    required this.action,
    required this.state,
    required this.styles,
  });

  final MinimalSwipeAction action;
  final RawSwipeActionDetails state;

  /// The square's styles, the first set slot winning: the row's, then its
  /// theme's.
  final List<MinimalStyle?> styles;

  /// The cell's space above and below its content, and between the glyph and
  /// the label.
  static const double _padV = 3;
  static const double _gap = MinimalSpacing.s2;
  static const double _glyph = MinimalIconSize.i14;

  /// The cell's space at each side of its word: a word that widens the
  /// squares (larger text, a longer word) keeps 12 px from the divider and
  /// the row's end, as a button keeps its text off its edge.
  static const double padH = MinimalSpacing.s12;

  /// The label's type, before its colour.
  static TextStyle labelStyleOf(MinimalThemeData t) => t.caption.medium;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final states = state.states;
    final so = RawStyleOf(styles, states);
    // The accent is the page's one act, so a swipe's word never wears it.
    final ink =
        so.foregroundColor ??
        switch (action.resolvedTone) {
          MinimalTone.primary => t.foreground,
          MinimalTone.success => t.successText,
          MinimalTone.warning => t.warningText,
          MinimalTone.destructive => t.destructiveText,
          MinimalTone.neutral => t.mutedForeground,
        };
    final labelStyle = so.text(labelStyleOf(t), ink);
    final icon = action.icon;
    final glyph = so.iconSize ?? _glyph;
    final room =
        so.paddingIn(context) ??
        const EdgeInsets.symmetric(horizontal: padH, vertical: _padV);
    // The press wash and the focus ring lie inside the square: its
    // neighbours butt against it.
    return Container(
      foregroundDecoration: BoxDecoration(
        color:
            so.resolvedOverlayColor ??
            (states.down ? t.foreground.withValues(alpha: 0.08) : null),
        border: states.ring
            ? Border.fromBorderSide(
                minimalLineSide(
                  t.ring,
                  t.focusWidth,
                ).copyWith(strokeAlign: BorderSide.strokeAlignInside),
              )
            : null,
      ),
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: so.backgroundColor ?? t.muted,
            // The strip runs from the row's edge inward (ui_core reverses
            // the end side), so the side toward the row is the end.
            border: BorderDirectional(end: so.rule(t.rule)),
          ),
          child: LayoutBuilder(
            builder: (context, c) {
              final size = labelStyle.fontSize ?? 12;
              final line =
                  MediaQuery.textScalerOf(context).scale(size) *
                  (labelStyle.height ?? 1.2);
              final both =
                  icon != null &&
                  c.maxHeight >= room.vertical + glyph + _gap + line;
              return Center(
                child: Padding(
                  padding: room,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (both) ...[
                        minimalGlyph(
                          icon,
                          size: glyph,
                          color: so.iconColor ?? ink,
                        ),
                        const SizedBox.square(dimension: _gap),
                      ],
                      // The row widens its squares to the widest word; a
                      // word that still overruns (a rounding) shrinks to fit
                      // rather than losing its end: the word is the action.
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            action.label,
                            style: labelStyle,
                            maxLines: 1,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Swipe-to-delete for a list row, pulled from the trailing edge only.
///
/// ONE direction, endToStart: a row that dismisses both ways deletes on a
/// mis-swipe toward the back gesture. Under the row lies the muted background,
/// square and full-bleed like the row itself, with the trash glyph and
/// [label] in [MinimalThemeData.destructiveText] at the trailing gutter, so the
/// intent is legible before the finger commits. A short swipe holds the
/// row open on that word (a tap on it deletes; a tap on the row closes it);
/// a swipe past 40 % of the row, let go, slides the row away and deletes.
/// The keyboard opens it with the arrow toward the leading edge and focuses
/// the word (Escape closes it), and a screen reader gets the same act as a
/// custom action named [label]. The behaviour is ui_core's
/// ([RawSwipeActions], a destructive edge); Minimal paints it.
///
/// UNDO IS THE PAGE'S BUSINESS: this slides the row away and calls
/// [onDismissed]; the page removes the record, keeps it in hand and offers
/// the way back through `showMinimalSnackBar(context, 'Deleted',
/// actionLabel: 'Undo', onAction: restore)`.
///
/// ```dart
/// MinimalDismissible(key: ValueKey(habit.id), onDismissed: () => remove(habit), child: row)
/// ```
class MinimalDismissible extends StatelessWidget {
  /// [child], swiped away to dismiss it.
  const MinimalDismissible({
    required super.key,
    required this.onDismissed,
    required this.child,
    this.label,
    this.style,
  });

  /// Called once the row has left; the page owns the record and the undo.
  final VoidCallback onDismissed;

  /// The row.
  final Widget child;

  /// The word on the background behind the row.
  final String? label;

  /// The background's style, over `components.dismissible`, for its state
  /// (`pressed`, `focused`, `hovered`): `fill` its colour, `overlay` its
  /// overlay, `foreground` and `textStyle` its word's colour and text style, `iconColor`
  /// and `iconSize` the trash glyph, `padding` its space, and `minimumSize`,
  /// `maximumSize` and `fixedSize` its width held open. The background is
  /// square and full-bleed under the row, and its tap is ui_core's: `shape`,
  /// `borderRadius`, `corners`, `side`, `edge`, `shadows`, `depth` and
  /// `tapTargetSize` do not apply.
  final MinimalStyle? style;

  /// How far past the row's width a let-go swipe deletes: Flutter's
  /// `Dismissible`'s threshold, which this row kept before.
  static const double deleteFraction = 0.4;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final styles = [style, t.components.dismissible];
    final so = RawStyleOf(styles, const {});
    final words = label ?? MinimalLocalizations.of(context).delete;
    final type = so.text(t.control, so.foregroundColor ?? t.destructiveText);
    final glyph = so.iconSize ?? MinimalIconSize.i16;
    final direction = Directionality.of(context);
    final gutter =
        so.paddingIn(context) ?? MinimalInsets.gutter.resolve(direction);
    // The ground held open is as wide as its glyph and word in the gutters.
    final word = TextPainter(
      text: TextSpan(text: words, style: type),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final extent = so
        .boxSize(
          Size(
            (gutter.horizontal + glyph + MinimalSpacing.s8 + word.width)
                .ceilToDouble(),
            0,
          ),
        )
        .width;
    word.dispose();
    // The row leaves through its list's edge, not over what stands beyond.
    return ClipRect(
      child: RawSwipeActions(
        // The arrow, as over every Minimal control but a link.
        mouseCursor: SystemMouseCursors.basic,
        endActions: [
          RawSwipeAction(
            label: words,
            onPressed: onDismissed,
            isDestructiveAction: true,
          ),
        ],
        actionExtent: extent,
        fullSwipeFraction: deleteFraction,
        actionBuilder: (context, action, details) {
          final states = details.states;
          final ds = RawStyleOf(styles, states);
          // The press wash and the focus ring lie inside the ground, as a
          // swipe action's do.
          return Container(
            foregroundDecoration: BoxDecoration(
              color:
                  ds.resolvedOverlayColor ??
                  (states.down ? t.foreground.withValues(alpha: 0.08) : null),
              border: states.ring
                  ? Border.fromBorderSide(
                      minimalLineSide(
                        t.ring,
                        t.focusWidth,
                      ).copyWith(strokeAlign: BorderSide.strokeAlignInside),
                    )
                  : null,
            ),
            // The ground stands still as the row uncovers it, its word at
            // the trailing gutter: laid out at its whole width however
            // little of it shows yet. It reads in the page's direction:
            // ui_core lays an end side's actions out mirrored, to order
            // them from the row's edge.
            child: Directionality(
              textDirection: direction,
              child: ExcludeSemantics(
                child: ClipRect(
                  child: LayoutBuilder(
                    builder: (context, c) => OverflowBox(
                      alignment: AlignmentDirectional.centerEnd,
                      minWidth: math.max(c.maxWidth, extent),
                      maxWidth: math.max(c.maxWidth, extent),
                      child: ColoredBox(
                        color: ds.backgroundColor ?? t.muted,
                        child: Padding(
                          padding: gutter,
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                MinimalIcon(
                                  LucideIcons.trash2,
                                  size: glyph,
                                  color: ds.iconColor ?? t.destructiveText,
                                ),
                                const SizedBox.square(
                                  dimension: MinimalSpacing.s8,
                                ),
                                Flexible(
                                  child: Text(
                                    words,
                                    style: ds.text(
                                      t.control,
                                      ds.foregroundColor ?? t.destructiveText,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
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
              ),
            ),
          );
        },
        // The row's own ground, so the word stays hidden under it until it
        // moves.
        child: ColoredBox(color: t.background, child: child),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onDismissed', onDismissed))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
