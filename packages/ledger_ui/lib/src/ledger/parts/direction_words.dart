import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Flutter's widgets localizations with the reading direction of the app's
/// language: right to left for the languages written so, left to right in
/// English for the rest. LedgerApp gives it after the app's own delegates,
/// so an app in Arabic lays out right to left without adding Flutter's own
/// translations; an app's own `WidgetsLocalizations` delegate comes first
/// and wins.
const LocalizationsDelegate<WidgetsLocalizations>
ledgerWidgetsLocalizationsDelegate = _WidgetsWords();

/// The same as [ledgerWidgetsLocalizationsDelegate].
@Deprecated(
  'Use ledgerWidgetsLocalizationsDelegate. This was deprecated in ledger_ui 4.1.0.',
)
const LocalizationsDelegate<WidgetsLocalizations> ledgerWidgetsWords =
    ledgerWidgetsLocalizationsDelegate;

class _WidgetsWords extends LocalizationsDelegate<WidgetsLocalizations> {
  const _WidgetsWords();

  // The languages written right to left, as Flutter's own translations list
  // them.
  static const _rightToLeft = {'ar', 'fa', 'he', 'ps', 'sd', 'ur', 'yi'};

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture<WidgetsLocalizations>(
        _rightToLeft.contains(locale.languageCode)
            ? const _DirectedWidgetsWords(TextDirection.rtl)
            : const DefaultWidgetsLocalizations(),
      );

  @override
  bool shouldReload(_WidgetsWords old) => false;
}

class _DirectedWidgetsWords extends DefaultWidgetsLocalizations {
  const _DirectedWidgetsWords(this.textDirection);

  @override
  final TextDirection textDirection;
}
