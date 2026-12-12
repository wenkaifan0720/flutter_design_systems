/// A split button in Ledger's hand: a main action and the menu of the others
/// beside it, over ui_core's [RawSplitButton].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../parts/cap_center.dart';
import '../../parts/corners.dart';
import '../../parts/face.dart';
import '../../parts/pointer_wash.dart';
import '../../parts/option_paper.dart';
import '../../parts/presence.dart';
import '../../parts/side_inset.dart';
import '../../parts/state_face.dart';
import '../../theme.dart';
import '../../parts/content.dart';

import '../../parts/end_glyph.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// One of a [LedgerSplitButton]'s other actions: its [RawSplitAction.label]
/// and what it runs (null disables it).
typedef LedgerSplitAction = RawSplitAction;

/// A main action with the menu of its siblings beside it (Export, and as CSV
/// or as PDF): the two halves in one ring, parted by a rule, the
/// chevron's half opening a slip of paper under it with each action on its
/// own line. [filled] sets it as the page's one green action. A press stamps
/// a half (its fill takes the impression), the keyboard's focus rules the
/// double rule under the half it holds, Down opens the menu and the arrows
/// walk it; the chevron turns while it is open. The menu marks one action at
/// a time, as the select's list does, under its text: the pointer's
/// underline or the keyboard's double rule, whichever moved last (the
/// pointer moving the keys' place with it). Opened by a click it marks
/// none until the pointer or the keys move; opened by the keys, its first.
/// Beside the desktop's side bar it keeps to the space between the bar and
/// its end, its text wrapping. Each half stands at least the minimum tap target,
/// so the whole of it answers a tap. [onPressed] null disables the main
/// half; an action with no `onPressed` stands in pencil.
///
/// ```dart
/// LedgerSplitButton(Text('Export'), onPressed: () {}, actions: [LedgerSplitAction(label: 'As CSV', onPressed: () {}), LedgerSplitAction(label: 'As PDF', onPressed: () {})])
/// ```
class LedgerSplitButton extends StatelessWidget {
  /// The action [label]led, with [actions] in its menu.
  const LedgerSplitButton(
    this.label, {
    required this.onPressed,
    required this.actions,
    this.filled = false,
    this.menuLabel,
    this.style,
    super.key,
  });

  /// The main action's text.
  final Widget label;

  /// The main action; null disables it.
  final VoidCallback? onPressed;

  /// The menu's actions, in order.
  final List<LedgerSplitAction> actions;

  /// Whether it is the page's green action.
  final bool filled;

  /// What a screen reader calls the chevron; null: the shared text's "More
  /// options".
  final String? menuLabel;

  /// Its look, over `components.button`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(IterableProperty<LedgerSplitAction>('actions', actions))
      ..add(FlagProperty('filled', value: filled, ifTrue: 'filled'))
      ..add(StringProperty('menuLabel', menuLabel, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final theme = filled ? t.components.filledButton : t.components.button;
    final so = LedgerStyleOf(
      [style, theme],
      {if (onPressed == null) WidgetState.disabled},
    );
    final direction = Directionality.of(context);
    final floor = so.tapTargetSize ?? RawTapTargets.of(context).sizeOn();
    final height = so
        .sized(
          BoxConstraints(
            minHeight: ledgerGrownHeight(
              context,
              t.density.height(_height, least: floor.height),
            ),
          ),
        )
        .minHeight;
    final fill = so.backgroundColor ?? (filled ? t.accent : t.surface);
    final ink = so.foregroundColor ?? (filled ? t.onAccent : t.textPrimary);
    final ring =
        so.side ??
        BorderSide(
          color: so.sideColor ?? (filled ? t.accent : t.borderStrong),
          width: _rule,
        );
    final words = so
        .textStyleOver(t.button)
        .colored(ink)
        .copyWith(leadingDistribution: TextLeadingDistribution.even);
    final outer = ledgerRadius(t, so, RawCorner.full);
    // The halves' corners sit inside the ring's, one rule in: concentric.
    final inner = ledgerNested(
      outer,
      ring.width,
      direction,
    ).resolve(direction).topLeft;
    return RawSplitButton(
      label: ledgerTextOf(label) ?? '',
      onPressed: onPressed,
      actions: actions,
      menuLabel: menuLabel,
      minimumSize: Size(floor.width, height),
      layoutBuilder: (context, main, toggle) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: outer,
          border: Border.fromBorderSide(ring),
          boxShadow: so.lift(
            filled && onPressed != null ? t.primaryShadow : null,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(ring.width),
          child: IntrinsicHeight(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                main,
                SizedBox(
                  width: ring.width,
                  child: ColoredBox(
                    color: filled
                        ? t.onAccent.withValues(alpha: _parting)
                        : t.border,
                  ),
                ),
                toggle,
              ],
            ),
          ),
        ),
      ),
      buttonBuilder: (context, details) {
        final RawSplitButtonDetails(part: part, states: states, isOpen: open) =
            details;
        final held = states.contains(WidgetState.pressed);
        final off = states.contains(WidgetState.disabled);
        final main = part == RawSplitPart.main;
        final corners = main
            ? BorderRadiusDirectional.horizontal(start: inner)
            : BorderRadiusDirectional.horizontal(end: inner);
        final half = LedgerStyleOf([style, theme], states);
        final own = half.backgroundColor ?? fill;
        final face = LedgerSurface(
          style: LedgerSurfaceStyle(
            foregroundColor:
                half.foregroundColor ??
                (off ? (filled ? ink : t.textTertiary) : ink),
            decoration: BoxDecoration(
              // Under a pointer a half goes toward the ink too, less far
              // than a press takes it.
              color: held
                  ? Color.lerp(
                      own,
                      t.textPrimary,
                      _impression +
                          (states.contains(WidgetState.hovered)
                              ? LedgerPointerWash.depth
                              : 0),
                    )
                  : LedgerPointerWash.shows(states)
                  ? Color.lerp(own, t.textPrimary, LedgerPointerWash.depth)
                  : own,
              borderRadius: corners.resolve(direction),
            ),
          ),
          builder: (context, s, _) => DecoratedBox(
            decoration: s.decoration,
            child: SizedBox(
              height: height - 2 * ring.width,
              width: main ? null : floor.width,
              child: main
                  ? Padding(
                      padding:
                          so.padding(direction) ??
                          const EdgeInsets.symmetric(horizontal: _pad),
                      child: Center(
                        widthFactor: 1,
                        child: ledgerCapCenter(
                          words,
                          ledgerText(
                            label,
                            maxLines: 1,
                            softWrap: false,
                            style: words.colored(s.foregroundColor),
                          ),
                        ),
                      ),
                    )
                  : Center(
                      child: LedgerEase(
                        value: open ? .5 : 0,
                        builder: (context, turns, glyph) => RotationTransition(
                          turns: AlwaysStoppedAnimation(turns),
                          child: glyph,
                        ),
                        child: LedgerRoleGlyph(
                          RawGlyph.dropdown,
                          LucideIcons.chevronDown,
                          size: so.iconSize ?? _glyph,
                          color: s.foregroundColor,
                        ),
                      ),
                    ),
            ),
          ),
        );
        return LedgerStateSurface(
          states: states,
          borderRadius: corners,
          sinks: false,
          child: off && filled ? Opacity(opacity: _off, child: face) : face,
        );
      },
      itemBuilder: (context, action, states) {
        final type = t.rowTitle.copyWith(
          leadingDistribution: TextLeadingDistribution.even,
        );
        // One current act (ui_core's highlightFollowsPointer: hovered when
        // the pointer moved last, focused when the keys did), marked under
        // its words as the select's options are, inside the slip's 16:
        // never a rule to the paper's edge.
        return ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: t.density.height(_row, least: floor.height),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: _itemPad),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: 1,
              child: LedgerOptionLabel(
                Text(action.label),
                states: states,
                style: type.colored(
                  action.enabled ? t.textPrimary : t.textTertiary,
                ),
                maxLines: null,
              ),
            ),
          ),
        );
      },
      surfaceBuilder: (context, info, items) {
        // Beside the desktop's side bar ui_core keeps the slip clear of the
        // bar; the slip keeps its end at the button's end, its words wrapping
        // in the room back to the bar, rather than slide past the button.
        final room = _endRoom(context, info) ?? info.maxSize.width;
        final menu = LedgerStyleOf([t.components.menu], const {});
        final corners = ledgerRadius(t, menu, RawCorner.small);
        return FadeTransition(
          opacity: info.animation.drive(ledgerPresence),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: info.maxSize.height,
              minWidth: math.min(_menuWidth, room),
              maxWidth: room,
            ),
            child: DecoratedBox(
              decoration: menu.paper(
                BoxDecoration(
                  color: t.surface,
                  borderRadius: corners,
                  border: Border.all(color: t.border),
                  boxShadow: t.menuShadow,
                ),
              ),
              child: ClipRRect(
                borderRadius: corners,
                child: SingleChildScrollView(
                  padding:
                      menu.padding(Directionality.of(context)) ??
                      const EdgeInsets.symmetric(vertical: _menuPad),
                  child: IntrinsicWidth(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, item) in items.indexed) ...[
                          if (i > 0)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: _itemPad,
                              ),
                              child: SizedBox(
                                height: _rule,
                                child: ColoredBox(color: t.hairline),
                              ),
                            ),
                          item,
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // The large act's 48 and its 22 at the main half's ends; the menu a slip
  // of 48 lines, 16 in, at least 200 wide, 4 above and below its lines.
  static const double _height = 48;
  static const double _pad = 22;
  static const double _glyph = 18;
  static const double _rule = 1;
  static const double _parting = .4;
  static const double _impression = .12;
  static const double _off = .45;
  static const double _row = 48;
  static const double _itemPad = LedgerSpacing.s16;
  static const double _menuPad = LedgerSpacing.s4;
  static const double _menuWidth = 200;

  /// The space from the button's end back to where ui_core keeps the slip
  /// (its margin past the side bar and the window's padding), beside a side
  /// bar and under or over the button; null elsewhere, or with less space
  /// than a menu's text needs (the slip then keeps its width and moves).
  static double? _endRoom(BuildContext context, RawPopoverInfo info) {
    if (!LedgerSideInset.besideOf(context) || !info.side.isVertical) {
      return null;
    }
    const margin = RawPopoverPlacement();
    final dir = Directionality.of(context);
    final pad = MediaQuery.paddingOf(context);
    final clear = RawPopoverPadding.of(context);
    final start = pad.left + clear.left + margin.margin;
    final anchor = info.anchorRect;
    final room = switch (dir) {
      TextDirection.ltr => anchor.right - start,
      TextDirection.rtl => start + info.maxSize.width - anchor.left,
    };
    return room < _leastRoom ? null : room;
  }

  // A menu's words at their least: two 16s and a short word or two.
  static const double _leastRoom = 120;
}
