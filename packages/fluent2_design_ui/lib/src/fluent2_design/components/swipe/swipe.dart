import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../pressable/pressable.dart';
import '../../styled.dart';
import '../icon/icon.dart';
import '../../parts/words.dart';

/// One act a swiped row reveals, as a mail app's rows set them: its
/// [label] under its [icon] on a full-height pane of its [tone]'s solid
/// (archive in success's green, delete in danger's red, flag in warning's
/// orange, read in the brand, a quiet act in the informative grey).
///
/// ```dart
/// Fluent2SwipeAction(label: 'Archive', icon: Fluent2Icon(Fluent2Icons.archive), tone: Fluent2Tone.success, onPressed: archive)
/// ```
@immutable
class Fluent2SwipeAction {
  /// A swipe action labelled [label].
  const Fluent2SwipeAction({
    this.labelWidget,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.tone = Fluent2Tone.informative,
  });

  /// The word, and what a screen reader calls the act.
  final String label;

  /// [label] as a widget of the app's own, drawn in its place; [label]
  /// still names it (for a screen reader, search and type-ahead).
  final Widget? labelWidget;

  /// The act's glyph.
  final Widget icon;

  /// Called when the act is pressed or swiped through.
  final VoidCallback onPressed;

  /// The act's colour.
  final Fluent2Tone tone;
}

/// A row with acts revealed by a swipe, as a phone's mail app lays a
/// message's: dragging the row sideways uncovers full-height panes 80
/// wide in the tones' solids, the first nearest the edge. Let go past 40%
/// of their width, as Fluent opens a row, and the row settles open; short
/// of it, it settles shut. A press on a pane does its act and shuts the
/// row. With [fullSwipe] a drag past 60% of the width does the edge's
/// first act (a mail app's archive
/// or delete), its pane widening as it arms. The arrows open a side from the
/// keyboard and focus its first pane; Escape shuts it. Each act is also a
/// custom action on the row, so a screen reader or a pointer that cannot
/// swipe reaches it. [initiallyOpen] stands an edge open on the first
/// frame: the trailing one, the leading one when there is no trailing act.
/// The behaviour is the shared RawSwipeActions; Fluent 2 paints
/// the panes.
///
/// ```dart
/// Fluent2SwipeActions(leading: [Fluent2SwipeAction(label: 'Archive', icon: Fluent2Icon(Fluent2Icons.archive), tone: Fluent2Tone.success, onPressed: archive)], trailing: [Fluent2SwipeAction(label: 'Delete', icon: Fluent2Icon(Fluent2Icons.delete), tone: Fluent2Tone.danger, onPressed: delete)], child: row)
/// ```
class Fluent2SwipeActions extends StatelessWidget {
  /// Swipe actions on [child].
  const Fluent2SwipeActions({
    required this.child,
    this.leading = const [],
    this.trailing = const [],
    this.fullSwipe = false,
    this.initiallyOpen = false,
    this.style,
    super.key,
  });

  /// The row: opaque, so the panes show only in the gap it leaves.
  final Widget child;

  /// The acts a drag toward the end shows, the first nearest the edge.
  final List<Fluent2SwipeAction> leading;

  /// The acts a drag toward the start shows, the first nearest the edge.
  final List<Fluent2SwipeAction> trailing;

  /// Whether a drag past 60% of the row does its edge's first act.
  final bool fullSwipe;

  /// Whether an edge stands open on the first frame (the trailing one, the
  /// leading one when there is no trailing act): a preview, or a one-time
  /// hint that the row swipes.
  final bool initiallyOpen;

  /// One pane's width.
  static const double paneWidth = 80;

  static List<RawSwipeAction> _kit(List<Fluent2SwipeAction> acts) => [
    for (final a in acts)
      RawSwipeAction(
        label: a.label,
        onPressed: a.onPressed,
        isDestructiveAction: a.tone == Fluent2Tone.danger,
        data: a,
      ),
  ];

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.swipeActions]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.swipeActions],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    // The row slides inside its own bounds: the face moved aside is cut at
    // the row's start and end, never carried past the page's margin, and
    // only there, so a ring or shadow above and below stays whole. The whole row
    // shows the click cursor: it drags, and while it stands open a tap on
    // its strip shuts it (the row's own parts, absorbed while it is open,
    // show theirs when it is shut).
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: ClipRect(
        clipper: const _AlongTheRow(),
        child: RawSwipeActions(
          startActions: _kit(leading),
          endActions: _kit(trailing),
          actionExtent: paneWidth,
          fullSwipe: fullSwipe,
          // Fluent opens a row past 40% of its panes' width.
          openFraction: 0.4,
          initiallyOpen: initiallyOpen,
          actionBuilder: (context, action, state) => _Pane(
            action: action.data! as Fluent2SwipeAction,
            states: state.states,
          ),
          child: child,
        ),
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
        IterableProperty<Fluent2SwipeAction>(
          'leading',
          leading,
          defaultValue: const [],
        ),
      )
      ..add(
        IterableProperty<Fluent2SwipeAction>(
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

class _Pane extends StatelessWidget {
  const _Pane({required this.action, required this.states});

  final Fluent2SwipeAction action;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final colors = t.tone(action.tone);
    final ink = colors.onSolid;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        ColoredBox(
          color: colors.solid,
          child: ClipRect(
            child: OverflowBox(
              minWidth: Fluent2SwipeActions.paneWidth,
              maxWidth: Fluent2SwipeActions.paneWidth,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: t.spacing.xs,
                children: [
                  fluent2IconSlot(
                    action.icon,
                    size: Fluent2IconSize.i20,
                    color: ink,
                  ),
                  // Whole, 8 in from the pane's sides: drawn smaller where
                  // a large text size would run it past them, never cut.
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: t.spacing.s),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: fluent2Text(
                        action.labelWidget ?? Text(action.label),
                        maxLines: 1,
                        softWrap: false,
                        style: t.caption1Strong.c(ink),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (states.focused)
          const Positioned.fill(
            child: IgnorePointer(child: Fluent2FocusRing(radius: 0)),
          ),
      ],
    );
  }
}

// The row's clip: at its start and end only, open above and below by its own
// height. Its approximate rect is the clip itself, so a reader of the paint
// clip sees where it cuts.
class _AlongTheRow extends CustomClipper<Rect> {
  const _AlongTheRow();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, -size.height, size.width, 2 * size.height);

  @override
  Rect getApproximateClipRect(Size size) => getClip(size);

  @override
  bool shouldReclip(_AlongTheRow oldClipper) => false;
}
