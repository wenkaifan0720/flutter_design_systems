/// A list fetched again by a pull from its top, in Ledger's hand, on ui_core's
/// pull to refresh.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../localizations.dart';
import '../../theme.dart';
import '../progress/progress.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// A list fetched again by a pull from its top (the register's bank feed):
/// as it is pulled, a rule of the text colour draws out from the middle in the space
/// opened above the list, reaching the width when a letting go would fetch,
/// and the text under it change from Pull to fetch to Let go to fetch;
/// while [onRefresh] runs the ring turns there with Fetching, then the list
/// settles back. A screen reader offers the fetch as an action and hears
/// when it starts and ends. [child] is the scroll view.
///
/// ```dart
/// LedgerPullToRefresh(onRefresh: () async => fetch(), child: ListView(children: rows))
/// ```
class LedgerPullToRefresh extends StatelessWidget {
  /// [child] fetched again by [onRefresh] on a pull.
  const LedgerPullToRefresh({
    required this.onRefresh,
    required this.child,
    this.style,
    super.key,
  });

  /// Fetches; the indicator stays until it completes.
  final Future<void> Function() onRefresh;

  /// The scroll view.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.progress], const {});
    final rule = so.sized(BoxConstraints.tight(const Size(_rule, 2)));
    final words = LedgerLocalizations.of(context);
    return RawRefreshIndicator(
      onRefresh: onRefresh,
      restExtent: _rest,
      refreshLabel: words.fetchAgain,
      refreshingMessage: words.fetching,
      doneMessage: words.fetched,
      indicatorBuilder: (context, details) {
        final at = details.progress.clamp(0.0, 1.0);
        final fetching = details.mode == RawRefreshIndicatorMode.refresh;
        final armed = details.progress >= 1;
        final said = fetching
            ? words.fetching
            : armed
            ? words.letGoToFetch
            : words.pullToFetch;
        if (details.extent <= 0) return const SizedBox.shrink();
        return ClipRect(
          child: SizedBox(
            height: details.extent,
            child: OverflowBox(
              minHeight: 0,
              maxHeight: double.infinity,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: LedgerSpacing.s6,
                children: [
                  if (fetching)
                    LedgerProgressRing(
                      label: Text(words.fetching),
                      size: 20,
                      style: style,
                    )
                  else
                    SizedBox(
                      width: rule.maxWidth * at,
                      height: rule.maxHeight,
                      child: ColoredBox(
                        color: so.foregroundColor ?? t.textPrimary,
                      ),
                    ),
                  // A word longer than the line at a large text size (a
                  // language's "Refreshing") is set smaller rather than cut.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      upperCaseFor(said, Localizations.maybeLocaleOf(context)),
                      semanticsLabel: said,
                      maxLines: 1,
                      style: so.textStyleOver(t.meta.colored(t.textSecondary)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      child: child,
    );
  }

  static const double _rest = 56;
  static const double _rule = 64;

  /// Its look, over `components.progress`: the pull's rule (its text colour and
  /// size), its text, and the ring it hands it to while it fetches.
  ///
  /// Reads only `foreground`, `edge`, `minimumSize`, `maximumSize`, `fixedSize`
  /// and `textStyle`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ObjectFlagProperty<Object?>.has('onRefresh', onRefresh));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }
}
