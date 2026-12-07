/// Detail folded under a line until it is asked for, in Ledger's hand.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../parts/cap_center.dart';
import '../../parts/face.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../../parts/content.dart';

import 'package:ui_core/ui_core.dart';

import '../../parts/end_glyph.dart';
import '../../style.dart';
import '../../parts/styled.dart';
import '../../parts/corners.dart';

/// Detail folded under a line (a fee's breakdown, the terms of a transfer):
/// the [title] in the medium on a line 48 tall with a hairline under it and
/// the chevron at its end, pointing down while open; a press opens or folds
/// it, the [child] unrolling under the line in Ledger's one motion (at once
/// with reduced motion). A pointer over the line darkens its words; the
/// keyboard's focus rules the double rule under it. A screen reader hears
/// the line as a button that is expanded or collapsed. [note] stands in the
/// mono at the line's end before the chevron (a sum, a count).
///
/// ```dart
/// LedgerDisclosure(title: Text('Fees'), note: Text(r'$2.40'), child: Text('Card fee'))
/// ```
class LedgerDisclosure extends StatefulWidget {
  /// A line titled [title] folding [child].
  const LedgerDisclosure({
    required this.title,
    required this.child,
    this.note,
    this.initiallyOpen = false,
    this.onChanged,
    this.style,
    super.key,
  });

  /// The line's words.
  final Widget title;

  /// What it folds.
  final Widget child;

  /// The mono note at the line's end.
  final Widget? note;

  /// Whether it stands open at first.
  final bool initiallyOpen;

  /// Called as it opens (true) or folds.
  final ValueChanged<bool>? onChanged;

  /// Its look, over `components.disclosure`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('title', title))
      ..add(ledgerSlotProperty('note', note, defaultValue: null))
      ..add(
        FlagProperty(
          'initiallyOpen',
          value: initiallyOpen,
          ifTrue: 'initiallyOpen',
        ),
      )
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  State<LedgerDisclosure> createState() => _LedgerDisclosureState();
}

class _LedgerDisclosureState extends State<LedgerDisclosure> {
  late bool _open = widget.initiallyOpen;
  final GlobalKey _body = GlobalKey();

  void _flip() {
    setState(() => _open = !_open);
    widget.onChanged?.call(_open);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final steps = LedgerMotion.of(context);
    final motion = steps.baseDuration;
    final rest = LedgerStyleOf(
      [widget.style, t.components.disclosure],
      {if (_open) WidgetState.selected},
    );
    final body = KeyedSubtree(
      key: _body,
      child: _open
          ? Padding(
              padding:
                  rest.padding(Directionality.of(context)) ??
                  const EdgeInsets.only(
                    top: LedgerSpacing.s12,
                    bottom: LedgerSpacing.s16,
                  ),
              child: widget.child,
            )
          : const SizedBox(width: double.infinity),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        LedgerPressable(
          onTap: _flip,
          semanticLabel: ledgerTextOf(widget.title),
          value: ledgerTextOf(widget.note),
          expanded: _open,
          // The ring stops above the row's hairline, never over it.
          ringInsets: const EdgeInsets.only(bottom: LedgerLayout.hairline),
          child: Builder(
            builder: (context) {
              final hot = LedgerPressStates.isHot(context);
              final so = LedgerStyleOf(
                [widget.style, t.components.disclosure],
                {
                  ...LedgerPressStates.of(context),
                  if (_open) WidgetState.selected,
                },
              );
              // The hairline drawn over the line's foot, not under it, so the
              // words and the chevron stand on the line's middle.
              return Container(
                constraints: so.sized(
                  BoxConstraints(minHeight: t.density.height(_line, least: 24)),
                ),
                decoration: so.backgroundColor == null && so.shadows == null
                    ? null
                    : BoxDecoration(
                        color: so.backgroundColor,
                        borderRadius: ledgerRadius(t, so, RawCorner.none),
                        boxShadow: so.lift(null),
                      ),
                foregroundDecoration: BoxDecoration(
                  border: Border(
                    bottom:
                        so.side ??
                        BorderSide(color: so.sideColor ?? t.hairline),
                  ),
                ),
                child: Row(
                  spacing: LedgerSpacing.s12,
                  children: [
                    Expanded(
                      child: LedgerSurface(
                        style: LedgerSurfaceStyle(
                          foregroundColor:
                              so.foregroundColor ??
                              (hot || _open ? t.textPrimary : t.textSecondary),
                        ),
                        builder: (context, s, _) => ledgerCapCenter(
                          t.rowTitle,
                          ledgerText(
                            widget.title,
                            style: so.textStyleIn(
                              t.rowTitle,
                              s.foregroundColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (widget.note case final n?)
                      ledgerCapCenter(
                        t.amount,
                        ledgerText(n, style: t.amount.colored(t.textPrimary)),
                      ),
                    LedgerRoleGlyph(
                      _open ? RawGlyph.expand : RawGlyph.chevronEnd,
                      // A right chevron turns to the reading end in a
                      // right-to-left page.
                      _open
                          ? LucideIcons.chevronDown
                          : LucideIcons.chevronRight,
                      size: so.iconSize ?? _glyph,
                      color: so.foregroundColor ?? t.textSecondary,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        ClipRect(
          // Under Reduce Motion the body lands at once, with no
          // AnimatedSize: at a zero duration it re-dirties its own layout
          // (an assertion in debug). The key keeps the body's state as the
          // setting flips.
          child: motion == Duration.zero
              ? body
              : AnimatedSize(
                  duration: motion,
                  curve: steps.baseCurve,
                  alignment: AlignmentDirectional.topStart,
                  child: body,
                ),
        ),
      ],
    );
  }

  static const double _line = 48;
  static const double _glyph = 18;
}
