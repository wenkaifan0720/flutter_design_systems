/// Where a page is in the app.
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

/// One page of a [LedgerBreadcrumb].
@immutable
class LedgerCrumb {
  /// A page called [label].
  const LedgerCrumb(this.label, {this.onTap});

  /// Its name.
  final String label;

  /// Opens the page; null for the current one.
  final VoidCallback? onTap;
}

/// The pages above the current one, each of them a link.
///
/// ```dart
/// LedgerBreadcrumb([LedgerCrumb('Accounts', onTap: () {}), LedgerCrumb('Everyday', onTap: () {}), LedgerCrumb('October')])
/// ```
class LedgerBreadcrumb extends StatelessWidget {
  /// The way to the current page, which is the last of [crumbs].
  const LedgerBreadcrumb(this.crumbs, {this.style, super.key})
    : assert(crumbs.length > 0);

  /// The pages, the current one last.
  final List<LedgerCrumb> crumbs;

  /// Its style, over [LedgerComponentThemes.topBar]. `sideColor` is the colour of the slashes.
  ///
  /// Uses only `foregroundColor`, `sideColor`, `padding`, `textStyle` and `tapTargetSize`.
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
    final slash = IgnorePointer(
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: LedgerSpacing.s4),
          child: Text(
            '/',
            style: so.textStyleIn(t.meta, so.sideColor ?? t.textFaint),
          ),
        ),
      ),
    );
    final group = Semantics(
      container: true,
      explicitChildNodes: true,
      label: LedgerLocalizations.of(context).breadcrumb,
      // The steps and slashes stand face to face, a way back's target
      // reaching into the room between (ui_core's RawChipGroup).
      child: RawTapTargetScope(
        // A slash stands as far from a short step as from a long one.
        targets: RawTapTargets.of(context).inLine,
        child: RawChipGroup(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final (i, c) in crumbs.indexed)
              if (i == crumbs.length - 1 || c.onTap == null)
                RawValueSemantics(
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
      ),
    );
    final room = so.padding(Directionality.of(context));
    return room == null ? group : Padding(padding: room, child: group);
  }
}
