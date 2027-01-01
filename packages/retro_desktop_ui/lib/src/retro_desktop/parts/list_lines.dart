/// What a field's list says without options: none fit, it is searching, or the search failed.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../device.dart';
import '../theme.dart';
import 'caps.dart';
import 'common.dart';

/// The space around an option in a field's list.
EdgeInsetsGeometry retroDesktopOptionPadding(RetroDesktopThemeData t) {
  final high = t.device == RetroDesktopDevice.desktop ? 6.0 : 10.0;
  return EdgeInsetsDirectional.fromSTEB(
    8 * t.density.horizontal,
    high,
    12,
    high,
  );
}

/// Says that no option fits.
Widget retroDesktopNoMatches(BuildContext context) {
  final t = RetroDesktopTheme.of(context);
  return _listWide(
    Padding(
      padding: retroDesktopOptionPadding(t),
      child: Text(
        RawWidgetsLocalizations.of(context).noResultsLabel,
        style: t.textTheme.body.copyWith(color: t.colors.textSecondary),
      ),
    ),
  );
}

// A line said in the list stands as wide as the list's options would, the field's width, at its start; not just as wide
// as its words.
Widget _listWide(Widget line) => Align(
  alignment: AlignmentDirectional.centerStart,
  heightFactor: 1,
  child: line,
);

/// Says that it is still searching.
Widget retroDesktopSearching(BuildContext context) {
  final t = RetroDesktopTheme.of(context);
  return _listWide(
    Padding(
      padding: retroDesktopOptionPadding(t),
      child: Text(
        RawWidgetsLocalizations.of(context).loadingLabel,
        style: t.textTheme.body.copyWith(color: t.colors.textSecondary),
      ),
    ),
  );
}

/// Says that the search failed, with a row to try again.
Widget retroDesktopSearchFailed(BuildContext context, RawSearchError failed) {
  final t = RetroDesktopTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: retroDesktopOptionPadding(t),
        child: ExcludeSemantics(
          child: Text(
            words.searchFailedMessage,
            style: t.textTheme.body.copyWith(color: t.colors.textSecondary),
          ),
        ),
      ),
      Semantics(
        button: true,
        onTap: failed.retry,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: failed.retry,
            child: retroDesktopHighlightRow(
              context,
              highlighted: failed.focused,
              shape: const RoundedRectangleBorder(),
              padding: retroDesktopOptionPadding(t),
              child: RetroDesktopCaps(Text(words.retryButtonLabel)),
            ),
          ),
        ),
      ),
    ],
  );
}
