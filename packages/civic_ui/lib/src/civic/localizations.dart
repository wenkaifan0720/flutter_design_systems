/// The texts that Civic words itself.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'internal/texts.dart';
import 'parts/bidi.dart';

/// Texts of the components, such as "Step 2 of 5", in the 30 languages of
/// `RawWidgetsLocalizations`.
///
/// To change some of them and keep the others in the user's language, extend
/// this class with [CivicLocalizations.forLocale]. Load your class with a
/// `LocalizationsDelegate<CivicLocalizations>` in the app's
/// `localizationsDelegates`.
///
/// ```dart
/// class AppTexts extends CivicLocalizations {
///   AppTexts(super.locale) : super.forLocale();
///
///   @override
///   String get pictureMissingLabel => 'No picture';
/// }
/// ```
@immutable
class CivicLocalizations {
  /// The English texts.
  const CivicLocalizations() : _translated = null;

  /// The texts in the language of [locale], for a subclass that changes some of
  /// them.
  CivicLocalizations.forLocale(Locale locale)
    : _translated = _translation(locale);

  // The texts in another language; null in English.
  final CivicLocalizations? _translated;

  // The texts for [locale], or null if they are in English.
  static CivicLocalizations? _translation(Locale locale) {
    final own = RawTranslations.forLocale(locale, civicTexts);
    if (own.isEnglish) return null;
    return _CivicLocalizationsShared(
      RawWidgetsLocalizations.forLocale(locale),
      own,
    );
  }

  /// The texts for [context].
  static CivicLocalizations of(BuildContext context) =>
      Localizations.of<CivicLocalizations>(context, CivicLocalizations) ??
      ((Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en'
          ? const CivicLocalizations()
          : _CivicLocalizationsShared(
              RawWidgetsLocalizations.of(context),
              RawTranslations.of(context, civicTexts),
            ));

  /// "Picture not available", for an image that can't be loaded.
  String get pictureMissingLabel =>
      _translated?.pictureMissingLabel ?? 'Picture not available';

  /// The hint for a screen reader on the handle of a list row.
  String get reorderGripHint =>
      _translated?.reorderGripHint ??
      'Opens a menu to move it. Alt with the up or down arrow moves it too';

  /// How many characters can still be typed, such as "You have 12 characters
  /// remaining".
  String characterCount(int left, int maxLength) {
    if (_translated case final words?) {
      return words.characterCount(left, maxLength);
    }
    String chars(int n) => n == 1
        ? '${civicIsolate('1')} character'
        : '${civicIsolate('$n')} characters';
    if (left == maxLength) return 'You can enter up to ${chars(maxLength)}';
    if (left >= 0) return 'You have ${chars(left)} remaining';
    return 'You have ${chars(-left)} too many';
  }

  /// "Hex code", for the text field of the colour picker.
  String get hexCodeLabel => _translated?.hexCodeLabel ?? 'Hex code';

  /// "Show all sections", above an accordion.
  String get showAllSectionsLabel =>
      _translated?.showAllSectionsLabel ?? 'Show all sections';

  /// "Hide all sections", above an accordion whose sections are all open.
  String get hideAllSectionsLabel =>
      _translated?.hideAllSectionsLabel ?? 'Hide all sections';

  /// "Page [page] of [count]". The first is 1.
  String pageOf(int page, int count) =>
      _translated?.pageOf(page, count) ?? 'Page $page of $count';

  /// "Step [step] of [count]". The first is 1.
  String stepOf(int step, int count) =>
      _translated?.stepOf(step, count) ?? 'Step $step of $count';

  /// The names in a group of avatars, such as "Ana, Ben and 3 others".
  String avatarsLabel(List<String> shown, int others) {
    if (_translated case final words?) return words.avatarsLabel(shown, others);
    if (others == 0) {
      if (shown.length < 2) return shown.join();
      return '${shown.sublist(0, shown.length - 1).join(', ')} and '
          '${shown.last}';
    }
    final rest = others == 1 ? '1 other' : '$others others';
    return '${shown.join(', ')} and $rest';
  }
}

// Civic's texts in another language when the app gives none: ui_core's where
// it has the text, else those of Civic's own table.
class _CivicLocalizationsShared extends CivicLocalizations {
  const _CivicLocalizationsShared(this._shared, this._own);

  final RawWidgetsLocalizations _shared;
  final RawTranslations _own;

  @override
  String get pictureMissingLabel => _shared.imageErrorLabel;

  @override
  String get hexCodeLabel => _shared.hexColorLabel;
  @override
  String get reorderGripHint =>
      _own.text('reorderGripHint', super.reorderGripHint);
  @override
  String get showAllSectionsLabel =>
      _own.text('showAllSectionsLabel', super.showAllSectionsLabel);
  @override
  String get hideAllSectionsLabel =>
      _own.text('hideAllSectionsLabel', super.hideAllSectionsLabel);

  @override
  String characterCount(int left, int maxLength) => left >= 0
      ? _shared.remainingTextFieldCharacterCount(left)
      : _own.text('tooManyCharacters', super.characterCount(left, maxLength), {
          'count': _shared.formatDecimal(-left),
        });

  @override
  String pageOf(int page, int count) => _shared.positionLabel(page, count);

  @override
  String stepOf(int step, int count) => _shared.tourStepLabel(step, count);

  @override
  String avatarsLabel(List<String> shown, int others) => others == 0
      ? shown.join(_shared.listSeparator)
      : [
          ...shown,
          '+${_shared.formatDecimal(others)}',
        ].join(_shared.listSeparator);
}
