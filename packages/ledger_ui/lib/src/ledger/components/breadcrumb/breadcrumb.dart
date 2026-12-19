/// Where a page stands in the book, in Ledger's hand.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/face.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../../localizations.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// One step of a [LedgerBreadcrumb]: its [label] and where a tap goes
/// ([onTap]; null on the page itself).
@immutable
class LedgerCrumb {
  /// A step worded [label].
  const LedgerCrumb(this.label, {this.onTap});

  /// Its text.
  final String label;

  /// Goes there; null for the page itself.
  final VoidCallback? onTap;
}

/// Where a page stands (Accounts / Everyday / October): each step in the
/// mono capitals, the ways back in the secondary text colour and the page itself in
/// the text colour, a slash between them in the faint text colour. A way back underlines
/// under a pointer and takes the double rule with focus; each is laid out
/// at the minimum tap target. A long trail wraps rather than cuts a word, and a
/// screen reader hears it as one navigation, the last step as the current
/// page.
///
/// ```dart
/// LedgerBreadcrumb([LedgerCrumb('Accounts', onTap: () {}), LedgerCrumb('Everyday', onTap: () {}), LedgerCrumb('October')])
/// ```
class LedgerBreadcrumb extends StatelessWidget {
  /// A trail of [crumbs], the page itself last.
  const LedgerBreadcrumb(this.crumbs, {this.style, super.key})
    : assert(crumbs.length > 0);

  /// The steps, the page itself last.
  final List<LedgerCrumb> crumbs;

  /// Its look, over `components.topBar`.
  ///
  /// `side`, `shape`, `borderRadius`, `corners`, `depth` and `shadows` don't
  /// apply: a breadcrumb is text and slashes, with no surface.
  ///
  /// Reads only `foreground`, `edge`, `padding`, `textStyle` and
  /// `tapTargetSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<LedgerCrumb>('crumbs', crumbs));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.topBar], const {});
    final slash = ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: LedgerSpacing.s4),
        child: Text(
          '/',
          style: so.textStyleIn(t.meta, so.sideColor ?? t.textFaint),
        ),
      ),
    );
    final group = Semantics(
      container: true,
      explicitChildNodes: true,
      label: LedgerLocalizations.of(context).breadcrumb,
      // The steps and slashes stand face to face, a way back's target
      // reaching into the room between (ui_core's RawChipGroup).
      child: RawChipGroup(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final (i, c) in crumbs.indexed)
            if (i == crumbs.length - 1 || c.onTap == null)
              Semantics(
                label: c.label,
                value: i == crumbs.length - 1
                    ? LedgerLocalizations.of(context).currentPage
                    : null,
                excludeSemantics: true,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // A long step wraps in its run rather than overflow it.
                    Flexible(
                      child: Text(
                        upperCaseFor(
                          c.label,
                          Localizations.maybeLocaleOf(context),
                        ),
                        style: so.textStyleIn(
                          t.meta.medium,
                          so.foregroundColor ?? t.textPrimary,
                        ),
                      ),
                    ),
                    if (i < crumbs.length - 1) slash,
                  ],
                ),
              )
            else
              // A way back carries the slash after it inside its target, so
              // the room a short step's target needs past its words falls
              // after the slash, never between the step and its slash: the
              // slashes stand evenly between the steps.
              RawTapTargetPadding(
                minSize: so.tapTargetSize,
                alignment: i == 0
                    ? AlignmentDirectional.centerStart
                    : AlignmentDirectional.center,
                child: LedgerPressable(
                  onTap: c.onTap,
                  role: LedgerPressRole.link,
                  semanticLabel: c.label,
                  child: Builder(
                    builder: (context) {
                      final hot = LedgerPressStates.isHot(context);
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: LedgerSurface(
                              style: LedgerSurfaceStyle(
                                foregroundColor: hot
                                    ? t.textPrimary
                                    : so.foregroundColor ?? t.textSecondary,
                              ),
                              builder: (context, s, _) => Text(
                                upperCaseFor(
                                  c.label,
                                  Localizations.maybeLocaleOf(context),
                                ),
                                semanticsLabel: c.label,
                                style: so
                                    .textStyleIn(t.meta, s.foregroundColor)
                                    .copyWith(
                                      decoration: hot
                                          ? TextDecoration.underline
                                          : TextDecoration.none,
                                      decorationColor: s.foregroundColor,
                                    ),
                              ),
                            ),
                          ),
                          slash,
                        ],
                      );
                    },
                  ),
                ),
              ),
        ],
      ),
    );
    final room = so.padding(Directionality.of(context));
    return room == null ? group : Padding(padding: room, child: group);
  }
}
