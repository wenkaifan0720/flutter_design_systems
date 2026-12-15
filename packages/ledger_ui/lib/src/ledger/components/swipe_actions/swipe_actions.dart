import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../../parts/end_glyph.dart';
import '../../style.dart';
import '../../parts/styled.dart';
import '../../parts/corners.dart';

/// What a [LedgerSwipeAction] stands for, and so what background it is struck on.
enum LedgerSwipeTone {
  /// A quiet action: the dark background, the paper's text (snooze, more).
  plain,

  /// The action that finishes the thing: the green (done, pay, keep).
  accent,

  /// The action that cannot be taken back: the vermilion (delete).
  destructive,
}

/// One action a [LedgerSwipeActions] row holds under it: a square the row's full
/// height filled with its [tone], its [icon]
/// over its [label] in the small capitals. The label is also what a screen
/// reader offers as the row's custom action.
///
/// ```dart
/// LedgerSwipeAction('Delete', icon: Icon(LucideIcons.trash2), tone: LedgerSwipeTone.destructive, onPressed: delete)
/// ```
class LedgerSwipeAction {
  /// An action worded [label] that calls [onPressed].
  const LedgerSwipeAction(
    this.label, {
    required this.onPressed,
    this.icon,
    this.tone = LedgerSwipeTone.plain,
  });

  /// The word on the square, and the name of its custom action.
  final String label;

  /// Called when the action is taken; the row closes as it actions.
  final VoidCallback onPressed;

  /// The action's glyph, over its label.
  final Widget? icon;

  /// The action's colour.
  final LedgerSwipeTone tone;
}

/// A list row that opens on its actions when dragged aside: [leading] actions wait
/// under its start edge and [trailing] actions under its end, squares the row's
/// full height, butted edge to edge in their tones with no gap. The row snaps
/// open past a share of its actions' width and shut below it, resists a drag
/// past them, and while open a tap on it closes it rather than opening the
/// record; an action closes the row as it actions. Every action is also offered to a
/// screen reader as a custom action on the row, so nothing here needs the
/// gesture. [initiallyOpen] starts it open on its trailing actions (its leading
/// ones when it has none): a preview, or a hint that the row swipes. Right to
/// left mirrors the edges. The drag, the snap and the actions are ui_core's
/// [RawSwipeActions]; the squares are Ledger's.
///
/// ```dart
/// LedgerSwipeActions(trailing: [LedgerSwipeAction('Delete', icon: Icon(LucideIcons.trash2), tone: LedgerSwipeTone.destructive, onPressed: delete)], child: row)
/// ```
class LedgerSwipeActions extends StatelessWidget {
  /// A row of [child] that opens on its [leading] and [trailing] actions.
  const LedgerSwipeActions({
    required this.child,
    this.leading = const [],
    this.trailing = const [],
    this.initiallyOpen = false,
    this.style,
    super.key,
  });

  /// The row. It lays no paper of its own: its actions are built only in the
  /// strip a drag uncovers, so at rest it shows the background it stands on.
  final Widget child;

  /// Actions revealed by dragging toward the end edge, the first nearest the
  /// start edge.
  final List<LedgerSwipeAction> leading;

  /// Actions revealed by dragging toward the start edge, the first nearest the
  /// end edge.
  final List<LedgerSwipeAction> trailing;

  /// Starts with the trailing actions shown (the leading ones with none).
  final bool initiallyOpen;

  /// The minimum width of an action when there is space.
  static const double actionWidth = 76;

  static RawSwipeAction _design(LedgerSwipeAction a) => RawSwipeAction(
    label: a.label,
    onPressed: a.onPressed,
    isDestructiveAction: a.tone == LedgerSwipeTone.destructive,
    data: a,
  );

  /// Its look, over `components.swipeActions`.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<LedgerSwipeAction>('leading', leading))
      ..add(IterableProperty<LedgerSwipeAction>('trailing', trailing))
      ..add(
        FlagProperty(
          'initiallyOpen',
          value: initiallyOpen,
          ifTrue: 'initiallyOpen',
        ),
      );
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.swipeActions], const {});
    final words = so.textStyleOver(t.tag);
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    );
    var width = actionWidth;
    for (final action in [...leading, ...trailing]) {
      painter.text = TextSpan(
        text: upperCaseFor(action.label, Localizations.maybeLocaleOf(context)),
        style: words,
      );
      painter.layout();
      width = math.max(width, painter.width.ceilToDouble() + 12);
    }
    painter.dispose();
    // A width the style gives: fixedSize pins each act, minimumSize and
    // maximumSize bound it.
    width = so.sized(BoxConstraints(minWidth: width, maxWidth: width)).minWidth;
    final count = math.max(1, math.max(leading.length, trailing.length));
    // The row slides within its own edges: it never runs into the page's
    // gutter, as an open row is cut where the list ends. The cut is at its
    // sides only, so what a row draws under its face (a focused row's
    // double rule) still shows.
    return ClipRect(
      clipper: const _SidesClipper(),
      child: LayoutBuilder(
        builder: (context, box) => RawSwipeActions(
          startActions: [for (final a in leading) _design(a)],
          endActions: [for (final a in trailing) _design(a)],
          actionExtent: math.max(1.0, math.min(width, box.maxWidth / count)),
          // A ledger's row never runs an act on a long swipe: it resists past
          // its acts, and an act is taken by its press.
          fullSwipe: false,
          initiallyOpen: initiallyOpen,
          actionBuilder: (context, action, details) =>
              _Cell(action: action.data! as LedgerSwipeAction, style: style),
          child: child,
        ),
      ),
    );
  }
}

/// The row's own width, and the height of a row above and below it.
class _SidesClipper extends CustomClipper<Rect> {
  const _SidesClipper();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, -size.height, size.width, 2 * size.height);

  @override
  bool shouldReclip(_SidesClipper oldClipper) => false;
}

/// The action's icon and label on a solid background.
class _Cell extends StatelessWidget {
  const _Cell({required this.action, this.style});

  final LedgerSwipeAction action;

  // The acts' style, over `components.swipeActions`.
  final LedgerStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.swipeActions], const {});
    final (own, ownInk) = switch (action.tone) {
      LedgerSwipeTone.plain => (t.surfaceInverse, t.textInverse),
      LedgerSwipeTone.accent => (t.accent, t.onAccent),
      LedgerSwipeTone.destructive => (t.danger, t.onDanger),
    };
    final fill = so.backgroundColor ?? own, ink = so.foregroundColor ?? ownInk;
    final room = so.padding(Directionality.of(context));
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: ledgerGivesCorners(so)
            ? ledgerRadius(t, so, RawCorner.none)
            : null,
        border: so.side == null ? null : Border.fromBorderSide(so.side!),
        boxShadow: so.lift(null),
      ),
      child: Padding(
        padding: room ?? EdgeInsets.zero,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: _gap,
            children: [
              if (action.icon != null)
                ledgerIcon(
                  context,
                  action.icon!,
                  size: so.iconSize ?? LedgerIconSize.i18,
                  color: ink,
                ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  upperCaseFor(
                    action.label,
                    Localizations.maybeLocaleOf(context),
                  ),
                  semanticsLabel: action.label,
                  maxLines: 1,
                  softWrap: false,
                  style: so.textStyleIn(t.tag, ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const double _gap = 4;
}
