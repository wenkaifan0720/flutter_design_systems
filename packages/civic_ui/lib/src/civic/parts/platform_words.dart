import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/widgets.dart';

/// Flutter's widget words for any locale: English, read in the direction of
/// the locale's language (right to left for Arabic, Persian, Hebrew, Urdu
/// and the like), so a [CivicApp] in such a language lays out from the right
/// without the app adding Flutter's own translations. An app's own
/// `WidgetsLocalizations` delegate comes before it and wins.
const LocalizationsDelegate<Object?> civicWidgetsLocalizationsDelegate =
    _WidgetsWords();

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
