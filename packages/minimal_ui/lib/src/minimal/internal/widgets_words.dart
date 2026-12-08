// Flutter's widgets words for MinimalApp, after the app's own: English, read in
// the direction of the locale's language, so an app in Arabic or Hebrew lays out
// from the right without Flutter's translations. An app's own
// WidgetsLocalizations delegate comes before it and wins.
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/widgets.dart';

/// Flutter's widgets words for any locale: English, in the direction of the
/// locale's language.
const LocalizationsDelegate<WidgetsLocalizations> minimalWidgetsWords =
    _WidgetsWords();

class _WidgetsWords extends LocalizationsDelegate<WidgetsLocalizations> {
  const _WidgetsWords();

  // The languages Flutter's own translations read right to left.
  static const _rightToLeft = {'ar', 'fa', 'he', 'ps', 'ur'};

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture<WidgetsLocalizations>(
        _rightToLeft.contains(locale.languageCode)
            ? const _RightToLeftWords()
            : const DefaultWidgetsLocalizations(),
      );

  @override
  bool shouldReload(_WidgetsWords old) => false;
}

class _RightToLeftWords extends DefaultWidgetsLocalizations {
  const _RightToLeftWords();

  @override
  TextDirection get textDirection => TextDirection.rtl;
}
