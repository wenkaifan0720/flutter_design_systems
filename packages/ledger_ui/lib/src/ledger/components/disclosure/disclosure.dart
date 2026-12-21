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
import '../../parts/state_bleed.dart';
import '../../parts/title_line.dart';

/// Detail folded under a line (a fee's breakdown, the terms of a transfer):
/// the [title] in the medium on a line 48 tall with a hairline under it and
/// the chevron at its end, pointing down while open; a press opens or folds
/// it, the [child] unrolling under the line in Ledger's one motion (at once
/// with reduced motion). A pointer over the line darkens its text; the
/// keyboard's focus rules the double rule under it. A screen reader hears
/// the line as a button that is expanded or collapsed, and the open
/// [child] as a region named by the title. [note] stands in the mono at the
/// line's end before the chevron (a sum, a count). In a [LedgerAccordion]
/// its [value] makes it one of the accordion's sections.
///
/// Built on ui_core's RawDisclosure.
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
    this.open,
    this.onChanged,
    this.style,
    this.value,
    this.headingLevel,
    super.key,
  });

  /// Which section of a [LedgerAccordion] it is: the accordion keeps its
  /// open state by this value. Null: it keeps its own, and still joins the
  /// accordion's arrow keys.
  final Object? value;

  /// The title's level as a heading (1 to 6), as the page's outline places
  /// it; a [LedgerAccordion]'s sections take the accordion's. Given, or in an
  /// accordion, a screen reader hears the title as a heading too.
  final int? headingLevel;

  /// The line's text.
  final Widget title;

  /// What it folds.
  final Widget child;

  /// The mono note at the line's end.
  final Widget? note;

  /// Whether it stands open at first, when the page doesn't hold it.
  final bool initiallyOpen;

  /// Whether it is open, when the page holds it: a press tells [onChanged],
  /// and the page opens or folds it by this (as when a pick inside it is
  /// done). Null: it keeps its own, from [initiallyOpen].
  final bool? open;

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
      ..add(DiagnosticsProperty<bool>('open', open, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged));
    properties
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Object>('value', value, defaultValue: null))
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }

  @override
  State<LedgerDisclosure> createState() => _LedgerDisclosureState();
}

class _LedgerDisclosureState extends State<LedgerDisclosure> {
  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final steps = LedgerMotion.of(context);
    final section = _LedgerAccordionScope.maybeOf(context);
    final words = ledgerTextOf(widget.title);
    return RawDisclosure(
      value: widget.value,
      expanded: widget.open,
      initiallyExpanded: widget.initiallyOpen,
      onExpansionChanged: widget.onChanged,
      heading: section != null || widget.headingLevel != null,
      headingLevel: widget.headingLevel ?? section?.headingLevel,
      regionLabel: words,
      // The body unrolls in Ledger's one motion.
      motion: RawMotion.timed(
        duration: steps.baseDuration,
        curve: steps.baseCurve,
      ),
      headerBuilder: (context, details) => _line(context, details, words),
      bodyBuilder: (context, details) {
        final rest = LedgerStyleOf(
          [widget.style, t.components.disclosure],
          {if (details.isExpanded) WidgetState.selected},
        );
        return AnimatedBuilder(
          animation: details.animation,
          child: Padding(
            padding:
                rest.padding(Directionality.of(context)) ??
                const EdgeInsets.only(
                  top: LedgerSpacing.s12,
                  bottom: LedgerSpacing.s16,
                ),
            child: widget.child,
          ),
          builder: (context, child) => ClipRect(
            child: Align(
              alignment: AlignmentDirectional.topStart,
              heightFactor: details.animation.value.clamp(0.0, 1.0),
              child: child,
            ),
          ),
        );
      },
    );
  }

  Widget _line(
    BuildContext context,
    RawDisclosureDetails details,
    String? words,
  ) {
    final t = context.ledgerTheme;
    final open = details.isExpanded;
    return StateBleed(
      by: _bleed,
      child: LedgerPressable(
        onTap: details.toggle,
        semanticLabel: words,
        value: ledgerTextOf(widget.note),
        // The ring stops above the row's hairline, never over it.
        ringInsets: const EdgeInsets.only(bottom: LedgerLayout.hairline),
        child: Builder(
          builder: (context) {
            final hot = LedgerPressStates.isHot(context);
            final so = LedgerStyleOf(
              [widget.style, t.components.disclosure],
              {
                ...LedgerPressStates.of(context),
                if (open) WidgetState.selected,
              },
            );
            final note = widget.note;
            final title = LedgerSurface(
              style: LedgerSurfaceStyle(
                foregroundColor:
                    so.foregroundColor ??
                    (hot || open ? t.textPrimary : t.textSecondary),
              ),
              builder: (context, s, _) => ledgerCapCenter(
                t.rowTitle,
                ledgerText(
                  widget.title,
                  style: so.textStyleIn(t.rowTitle, s.foregroundColor),
                ),
              ),
            );
            // The hairline drawn over the line's foot, not under it, so the
            // words and the chevron stand on the line's middle.
            return Container(
              constraints: so.sized(
                BoxConstraints(
                  minHeight: t.density.height(_lineHeight, least: 24),
                ),
              ),
              decoration: so.backgroundColor == null && so.shadows == null
                  ? null
                  : BoxDecoration(
                      color: so.backgroundColor,
                      borderRadius: ledgerRadius(t, so, RawCorner.none),
                      boxShadow: so.lift(null),
                    ),
              // The words and the chevron stay on the column's keylines and
              // the line's hairline with them; the hover's fill reaches the
              // line's own padding past them on each side.
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: _bleed),
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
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
                        child: note == null
                            ? title
                            : LedgerTitleLine(
                                gap: LedgerSpacing.s12,
                                title: title,
                                end: ledgerCapCenter(
                                  t.amount,
                                  ledgerText(
                                    note,
                                    style: t.amount.colored(t.textPrimary),
                                  ),
                                ),
                              ),
                      ),
                      LedgerRoleGlyph(
                        open ? RawGlyph.expand : RawGlyph.chevronEnd,
                        // A right chevron turns to the reading end in a
                        // right-to-left page.
                        open
                            ? LucideIcons.chevronDown
                            : LucideIcons.chevronRight,
                        size: so.iconSize ?? _glyph,
                        color: so.foregroundColor ?? t.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  static const double _lineHeight = 48;
  static const double _glyph = 18;

  // The line's padding round its words: (48 - 20) / 2.
  static const double _bleed = LedgerSpacing.s14;
}

/// Disclosures one under another, each line ruled off from the next: a fee
/// schedule's sections, an account's questions. Several may be open at once
/// ([multiple], the default) or one ([multiple] false), the open one folding
/// on its own press unless [collapsible] is false.
///
/// Give each [LedgerDisclosure] a `value`: the accordion keeps which are
/// open, from [initiallyExpanded], or the page does with [expanded] and
/// [onExpansionChanged]. Each line is a tab stop; with one focused, Up and
/// Down move to the previous and next line, Home and End to the first and
/// last, wrapping at the ends. A screen reader hears each line as a heading
/// (at [headingLevel]), expanded or collapsed. Built on ui_core's
/// RawAccordion.
///
/// ```dart
/// LedgerAccordion<String>(multiple: false, children: const [LedgerDisclosure(value: 'fees', title: Text('Fees'), child: Text('Card fee')), LedgerDisclosure(value: 'terms', title: Text('Terms'), child: Text('Arrives in 1 day'))])
/// ```
class LedgerAccordion<T> extends StatelessWidget {
  /// An accordion of [children], usually [LedgerDisclosure]s.
  const LedgerAccordion({
    super.key,
    required this.children,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = true,
    this.collapsible = true,
    this.headingLevel,
  });

  /// The sections, top to bottom.
  final List<Widget> children;

  /// The values of the open sections, when the page holds them; null keeps
  /// them here, from [initiallyExpanded].
  final Set<T>? expanded;

  /// The sections open on first build, when the page does not hold them.
  final Set<T> initiallyExpanded;

  /// Told the open sections' values as a person opens or folds one.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several sections may be open at once. Defaults to true.
  final bool multiple;

  /// Whether the open section of a one-open accordion ([multiple] false)
  /// folds on its own press. Defaults to true.
  final bool collapsible;

  /// The sections' level as headings, 1 to 6; a disclosure's own
  /// `headingLevel` wins.
  final int? headingLevel;

  @override
  Widget build(BuildContext context) => RawAccordion<T>(
    expanded: expanded,
    initiallyExpanded: initiallyExpanded,
    onExpansionChanged: onExpansionChanged,
    multiple: multiple,
    collapsible: collapsible,
    child: _LedgerAccordionScope(
      headingLevel: headingLevel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('expanded', expanded, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initiallyExpanded',
          initiallyExpanded,
          defaultValue: const <Never>{},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(FlagProperty('multiple', value: multiple, ifFalse: 'one open'))
      ..add(
        FlagProperty(
          'collapsible',
          value: collapsible,
          ifFalse: 'not collapsible',
        ),
      )
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

// Tells a LedgerDisclosure it is a section of a LedgerAccordion: a heading,
// at the accordion's level.
class _LedgerAccordionScope extends InheritedWidget {
  const _LedgerAccordionScope({
    required this.headingLevel,
    required super.child,
  });

  final int? headingLevel;

  static _LedgerAccordionScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_LedgerAccordionScope>();

  @override
  bool updateShouldNotify(_LedgerAccordionScope old) =>
      headingLevel != old.headingLevel;
}
