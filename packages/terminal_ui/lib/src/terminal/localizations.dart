/// The texts of Terminal's components.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'internal/texts.dart';

/// The texts of Terminal's components, in small letters as in a terminal, in
/// the 30 languages of `RawWidgetsLocalizations`.
///
/// To change some of them and keep the others in the user's language, extend
/// [DefaultTermLocalizations] with [DefaultTermLocalizations.forLocale]. Load
/// your class with a `LocalizationsDelegate<TermLocalizations>` in the app's
/// `localizationsDelegates`.
///
/// ```dart
/// class AppTexts extends DefaultTermLocalizations {
///   AppTexts(super.locale) : super.forLocale();
///
///   @override
///   String get noCommandLabel => 'unknown command';
/// }
/// ```
abstract class TermLocalizations {
  /// For classes that extend it.
  const TermLocalizations();

  /// The texts at [context].
  static TermLocalizations of(BuildContext context) =>
      Localizations.of<TermLocalizations>(context, TermLocalizations) ??
      forLocale(Localizations.maybeLocaleOf(context));

  /// Terminal's texts in the language of [locale], or in English if it doesn't
  /// have them.
  static TermLocalizations forLocale(Locale? locale) =>
      switch (locale?.languageCode) {
        'ar' => const _ArabicTermLocalizations(),
        'de' => const _GermanTermLocalizations(),
        final language?
            when language != 'en' &&
                supportedLocales.any((l) => l.languageCode == language) =>
          _SharedTermLocalizations.forLocale(locale!),
        _ => const DefaultTermLocalizations(),
      };

  /// The languages Terminal has texts in, those of `RawWidgetsLocalizations`.
  static const List<Locale> supportedLocales =
      RawWidgetsLocalizations.supportedLocales;

  /// A delegate for an app's `localizationsDelegates`, which loads the texts in
  /// the app's language.
  static const LocalizationsDelegate<TermLocalizations> delegate =
      _TermLocalizationsDelegate();

  /// A `TermAvatarGroup` of [names] for a screen reader: "2 people: Ada
  /// Lovelace, Alan Turing".
  String avatarGroupLabel(List<String> names);

  /// The name of a `TermPagination` for a screen reader: "pages".
  String get paginationLabel;

  /// The button to the page before: "previous page".
  String get previousPageLabel;

  /// The button to the page after: "next page".
  String get nextPageLabel;

  /// A page, from 1: "page 3".
  String pageLabel(int page);

  /// The current page, from 1: "page 2 of 5".
  String pagePositionLabel(int page, int count);

  /// The name of a `TermBreadcrumb` for a screen reader: "path".
  String get breadcrumbLabel;

  /// A step of `TermSteps`, from 1, with one of the four texts below as its
  /// [state]: "step 2 of 4, test, current".
  String stepLabel(int step, int count, String label, String state);

  /// A step that is still to come: "to come".
  String get stepUpcomingLabel;

  /// The open step: "current".
  String get stepCurrentLabel;

  /// A step that is done: "done".
  String get stepDoneLabel;

  /// A step that failed: "failed".
  String get stepFailedLabel;

  /// The remove button of a tag: "remove production".
  String removeLabel(String label);

  /// The checkbox for all rows of a `TermDataTable`'s page: "select page".
  String get selectPageLabel;

  /// The button of a `TermFileField`: "browse".
  String get browseLabel;

  /// The question of a `TermConfirmDialog`: "proceed?".
  String get confirmPrompt;

  /// The same question for a screen reader, with its answers: "proceed? yes or
  /// no, no by default".
  String get confirmPromptLabel;

  /// What a `TermConfirmDialog` asks to type: "type production to confirm".
  /// Keep [word] as it is given.
  String typedConfirmationLabel(String word);

  /// The label of the field for that word: "confirm".
  String get typedConfirmationFieldLabel;

  /// The text below a dialog that Escape cancels: "esc cancel".
  String get cancelKeyHint;

  /// A `TermPullToRefresh` that isn't pulled far enough yet: "pull to refresh".
  String get pullToRefreshLabel;

  /// A `TermPullToRefresh` that is pulled far enough: "let go to refresh".
  String get releaseToRefreshLabel;

  /// A `TermPullToRefresh` that is loading: "refreshing".
  String get refreshingLabel;

  /// A `TermPullToRefresh` that is done: "up to date".
  String get refreshedLabel;

  /// The values of a `TermSparkline` for a screen reader: "from 3 to 9, least
  /// 3, most 9".
  String sparklineLabel(String first, String last, String least, String most);

  /// A `TermSparkline` without values: "no values".
  String get noValuesLabel;

  /// The name of the colour at [index], from 0 to 15, for a screen reader:
  /// "bright red".
  String paletteColorName(int index);

  /// The last row of a `TermActionSheet`: "cancel".
  String get cancelLabel;

  /// The answer no of a `TermConfirmDialog`: "no".
  String get noLabel;

  /// The text below a sheet that Escape closes: "esc close".
  String get closeKeyHint;

  /// A `TermSkeleton` for a screen reader: "loading".
  String get loadingLabel;

  /// A `TermFileField` without a file: "no file chosen".
  String get noFileLabel;

  /// A search that is going on: "searching".
  String get searchingLabel;

  /// A search that failed: "search failed".
  String get searchFailedLabel;

  /// The button that searches again: "try again".
  String get retryLabel;

  /// A `TermCombobox` that finds nothing: "no match".
  String get noMatchLabel;

  /// The title of a `TermCommandPalette`: "commands".
  String get commandsLabel;

  /// The empty field of a `TermCommandPalette`: "type a command".
  String get commandHint;

  /// A `TermCommandPalette` that finds nothing: "no command matches".
  String get noCommandLabel;

  /// The button that shows a password: "show".
  String get showLabel;

  /// The button that hides a password: "hide".
  String get hideLabel;

  /// The name of a `TermOtpField` for a screen reader: "one-time code".
  String get oneTimeCodeLabel;

  /// The text about the keys below a `TermCommandPalette`: "↑↓ move · ⏎ run ·
  /// esc close".
  String get paletteKeysHint;
}

/// The English texts. Extend it for another language.
///
/// ```dart
/// const DefaultTermLocalizations().avatarGroupLabel(const ['Ada Lovelace'])
/// ```
class DefaultTermLocalizations implements TermLocalizations {
  /// The English texts.
  const DefaultTermLocalizations() : _translated = null;

  /// The texts in the language of [locale], for a subclass that changes some of
  /// them.
  DefaultTermLocalizations.forLocale(Locale locale)
    : _translated = TermLocalizations.forLocale(locale);

  // The texts in another language, for a subclass that changes some of them.
  final TermLocalizations? _translated;

  /// Loads the English texts, whatever [locale] is.
  static Future<TermLocalizations> load(Locale locale) =>
      SynchronousFuture<TermLocalizations>(const DefaultTermLocalizations());

  /// A delegate that loads the English texts in every language.
  static const LocalizationsDelegate<TermLocalizations> delegate =
      _DefaultTermLocalizationsDelegate();

  @override
  String avatarGroupLabel(List<String> names) {
    if (_translated case final words?) return words.avatarGroupLabel(names);
    final count = names.length;
    return '${count == 1 ? '1 person' : '$count people'}: ${names.join(', ')}';
  }

  @override
  String get paginationLabel => _translated?.paginationLabel ?? 'pages';

  @override
  String get previousPageLabel =>
      _translated?.previousPageLabel ?? 'previous page';

  @override
  String get nextPageLabel => _translated?.nextPageLabel ?? 'next page';

  @override
  String pageLabel(int page) => _translated?.pageLabel(page) ?? 'page $page';

  @override
  String pagePositionLabel(int page, int count) =>
      _translated?.pagePositionLabel(page, count) ?? 'page $page of $count';

  @override
  String get breadcrumbLabel => _translated?.breadcrumbLabel ?? 'path';

  @override
  String stepLabel(int step, int count, String label, String state) =>
      _translated?.stepLabel(step, count, label, state) ??
      'step $step of $count, $label, $state';

  @override
  String get stepUpcomingLabel => _translated?.stepUpcomingLabel ?? 'to come';

  @override
  String get stepCurrentLabel => _translated?.stepCurrentLabel ?? 'current';

  @override
  String get stepDoneLabel => _translated?.stepDoneLabel ?? 'done';

  @override
  String get stepFailedLabel => _translated?.stepFailedLabel ?? 'failed';

  @override
  String removeLabel(String label) =>
      _translated?.removeLabel(label) ?? 'remove $label';

  @override
  String get selectPageLabel => _translated?.selectPageLabel ?? 'select page';

  @override
  String get browseLabel => _translated?.browseLabel ?? 'browse';

  @override
  String get confirmPrompt => _translated?.confirmPrompt ?? 'proceed?';

  @override
  String get confirmPromptLabel =>
      _translated?.confirmPromptLabel ?? 'proceed? yes or no, no by default';

  @override
  String typedConfirmationLabel(String word) =>
      _translated?.typedConfirmationLabel(word) ?? 'type $word to confirm';

  @override
  String get typedConfirmationFieldLabel =>
      _translated?.typedConfirmationFieldLabel ?? 'confirm';

  @override
  String get cancelKeyHint => _translated?.cancelKeyHint ?? 'esc cancel';

  @override
  String get pullToRefreshLabel =>
      _translated?.pullToRefreshLabel ?? 'pull to refresh';

  @override
  String get releaseToRefreshLabel =>
      _translated?.releaseToRefreshLabel ?? 'let go to refresh';

  @override
  String get refreshingLabel => _translated?.refreshingLabel ?? 'refreshing';

  @override
  String get refreshedLabel => _translated?.refreshedLabel ?? 'up to date';

  @override
  String sparklineLabel(String first, String last, String least, String most) =>
      _translated?.sparklineLabel(first, last, least, most) ??
      'from $first to $last, least $least, most $most';

  @override
  String get noValuesLabel => _translated?.noValuesLabel ?? 'no values';

  @override
  String paletteColorName(int index) =>
      _translated?.paletteColorName(index) ??
      _palette(index, const [
        'black',
        'red',
        'green',
        'yellow',
        'blue',
        'magenta',
        'cyan',
        'white',
      ], (name) => 'bright $name');

  @override
  String get cancelLabel => _translated?.cancelLabel ?? 'cancel';

  @override
  String get noLabel => _translated?.noLabel ?? 'no';

  @override
  String get closeKeyHint => _translated?.closeKeyHint ?? 'esc close';

  @override
  String get loadingLabel => _translated?.loadingLabel ?? 'loading';

  @override
  String get noFileLabel => _translated?.noFileLabel ?? 'no file chosen';

  @override
  String get searchingLabel => _translated?.searchingLabel ?? 'searching';

  @override
  String get searchFailedLabel =>
      _translated?.searchFailedLabel ?? 'search failed';

  @override
  String get retryLabel => _translated?.retryLabel ?? 'try again';

  @override
  String get noMatchLabel => _translated?.noMatchLabel ?? 'no match';

  @override
  String get commandsLabel => _translated?.commandsLabel ?? 'commands';

  @override
  String get commandHint => _translated?.commandHint ?? 'type a command';

  @override
  String get noCommandLabel =>
      _translated?.noCommandLabel ?? 'no command matches';

  @override
  String get showLabel => _translated?.showLabel ?? 'show';

  @override
  String get hideLabel => _translated?.hideLabel ?? 'hide';

  @override
  String get oneTimeCodeLabel =>
      _translated?.oneTimeCodeLabel ?? 'one-time code';

  @override
  String get paletteKeysHint =>
      _translated?.paletteKeysHint ?? '↑↓ move · ⏎ run · esc close';
}

// The texts in the other languages: ui_core's where it has them, in small
// letters, or else Terminal's own.
class _SharedTermLocalizations extends DefaultTermLocalizations {
  const _SharedTermLocalizations(this._shared, this._own, this._language);

  factory _SharedTermLocalizations.forLocale(Locale locale) =>
      _SharedTermLocalizations(
        RawWidgetsLocalizations.forLocale(locale),
        RawTranslations.forLocale(locale, termTexts),
        locale.languageCode,
      );

  final RawWidgetsLocalizations _shared;
  final RawTranslations _own;
  final String _language;

  // [text] with a small first letter. Turkish has two of them for an I.
  String _small(String text) {
    if (text.isEmpty) return text;
    final first = switch (text[0]) {
      'İ' => 'i',
      'I' when _language == 'tr' => 'ı',
      final letter => letter.toLowerCase(),
    };
    return '$first${text.substring(1)}';
  }

  // [text] with signs in it, in the reading direction of the language.
  String _keys(String text) =>
      const {'fa', 'he', 'ur'}.contains(_language) ? '$_rtl$text' : text;

  @override
  String avatarGroupLabel(List<String> names) =>
      names.join(_shared.listSeparator);

  @override
  String pageLabel(int page) => _small(_shared.pageNumberLabel(page));

  @override
  String pagePositionLabel(int page, int count) =>
      _shared.positionLabel(page, count);

  @override
  String stepLabel(int step, int count, String label, String state) => [
    _small(_shared.tourStepLabel(step, count)),
    label,
    state,
  ].join(_shared.listSeparator);

  @override
  String get paginationLabel => _small(_shared.paginationLabel);

  @override
  String get previousPageLabel => _small(_shared.previousPageTooltip);

  @override
  String get nextPageLabel => _small(_shared.nextPageTooltip);

  @override
  String get breadcrumbLabel => _small(_shared.breadcrumbLabel);

  @override
  String get stepUpcomingLabel => _small(_shared.upcomingStepLabel);

  @override
  String get stepCurrentLabel => _small(_shared.currentStepLabel);

  @override
  String get stepDoneLabel => _small(_shared.workStateLabel(RawWorkState.done));

  @override
  String get stepFailedLabel =>
      _small(_shared.workStateLabel(RawWorkState.failed));

  @override
  String get selectPageLabel => _small(_shared.selectAllButtonLabel);

  @override
  String get browseLabel => _small(_shared.chooseFileButtonLabel);

  @override
  String get typedConfirmationFieldLabel => _small(_shared.confirmButtonLabel);

  @override
  String get pullToRefreshLabel => _small(_shared.pullToRefreshLabel);

  @override
  String get releaseToRefreshLabel => _small(_shared.releaseToRefreshLabel);

  @override
  String get refreshingLabel => _small(_shared.refreshingMessage);

  @override
  String get refreshedLabel => _small(_shared.refreshedMessage);

  @override
  String get noValuesLabel => _small(_shared.noDataLabel);

  @override
  String get cancelLabel => _small(_shared.cancelButtonLabel);

  @override
  String get loadingLabel => _small(_shared.loadingLabel);

  @override
  String get searchingLabel => _small(_shared.loadingLabel);

  @override
  String get searchFailedLabel => _small(_shared.searchFailedMessage);

  @override
  String get retryLabel => _small(_shared.retryButtonLabel);

  @override
  String get noMatchLabel => _small(_shared.noResultsLabel);

  @override
  String get commandsLabel => _small(_shared.commandPaletteLabel);

  @override
  String get commandHint => _small(_shared.commandPaletteHint);

  @override
  String get noCommandLabel => _small(_shared.noResultsLabel);

  @override
  String get oneTimeCodeLabel => _small(_shared.oneTimeCodeLabel);

  @override
  String get confirmPrompt => _own.text('confirmPrompt', super.confirmPrompt);

  @override
  String get confirmPromptLabel =>
      _own.text('confirmPromptLabel', super.confirmPromptLabel);

  @override
  String get noLabel => _own.text('noLabel', super.noLabel);

  @override
  String get noFileLabel => _own.text('noFileLabel', super.noFileLabel);

  @override
  String get showLabel => _own.text('showLabel', super.showLabel);

  @override
  String get hideLabel => _own.text('hideLabel', super.hideLabel);

  @override
  String removeLabel(String label) => _small(_shared.removeForLabel(label));

  @override
  String typedConfirmationLabel(String word) => _own.text(
    'typedConfirmationLabel',
    super.typedConfirmationLabel(word),
    {'word': word},
  );

  @override
  String get cancelKeyHint => _keys('esc $cancelLabel');

  @override
  String get closeKeyHint => _keys('esc ${_small(_shared.closeButtonLabel)}');

  @override
  String get paletteKeysHint =>
      _keys(_own.text('paletteKeysHint', super.paletteKeysHint));

  @override
  String sparklineLabel(String first, String last, String least, String most) =>
      _small(
        [
          _shared.chartRangeLabel(first, last),
          _shared.chartExtremesLabel(least, most),
        ].join(_shared.listSeparator),
      );

  @override
  String paletteColorName(int index) => _palette(index, [
    for (final name in const [
      'black',
      'red',
      'green',
      'yellow',
      'blue',
      'magenta',
      'cyan',
      'white',
    ])
      _own.text(name, name),
  ], (name) => _own.text('bright', 'bright $name', {'color': name}));
}

/// The name of the colour at [index].
String _palette(
  int index,
  List<String> names,
  String Function(String name) bright,
) {
  RangeError.checkValueInInterval(index, 0, 15, 'index');
  return index < 8 ? names[index] : bright(names[index - 8]);
}

/// The right-to-left mark.
const String _rtl = '\u200F';

/// [value] in Arabic digits.
String _arabicDigits(int value) => String.fromCharCodes(
  '$value'.codeUnits.map((c) => c >= 0x30 && c <= 0x39 ? c - 0x30 + 0x660 : c),
);

/// The Arabic texts.
class _ArabicTermLocalizations extends DefaultTermLocalizations {
  const _ArabicTermLocalizations();

  @override
  String avatarGroupLabel(List<String> names) {
    final n = names.length;
    final d = _arabicDigits(n);
    final hundred = n % 100;
    final count = switch (n) {
      0 => 'لا أحد',
      1 => 'شخص واحد',
      2 => 'شخصان',
      _ when hundred >= 3 && hundred <= 10 => '$d أشخاص',
      _ when hundred >= 11 && hundred <= 99 => '$d شخصًا',
      _ => '$d شخص',
    };
    return '$count: ${names.join('، ')}';
  }

  @override
  String get paginationLabel => 'الصفحات';

  @override
  String get previousPageLabel => 'الصفحة السابقة';

  @override
  String get nextPageLabel => 'الصفحة التالية';

  @override
  String pageLabel(int page) => 'الصفحة ${_arabicDigits(page)}';

  @override
  String pagePositionLabel(int page, int count) =>
      'الصفحة ${_arabicDigits(page)} من ${_arabicDigits(count)}';

  @override
  String get breadcrumbLabel => 'المسار';

  @override
  String stepLabel(int step, int count, String label, String state) =>
      'الخطوة ${_arabicDigits(step)} من ${_arabicDigits(count)}، $label، $state';

  @override
  String get stepUpcomingLabel => 'قادمة';

  @override
  String get stepCurrentLabel => 'الحالية';

  @override
  String get stepDoneLabel => 'مكتملة';

  @override
  String get stepFailedLabel => 'فشلت';

  @override
  String removeLabel(String label) => 'إزالة $label';

  @override
  String get selectPageLabel => 'تحديد الصفحة';

  @override
  String get browseLabel => 'استعراض';

  @override
  String get confirmPrompt => 'متابعة؟';

  @override
  String get confirmPromptLabel => 'متابعة؟ نعم أو لا، لا افتراضيًا';

  @override
  String typedConfirmationLabel(String word) => 'اكتب $word للتأكيد';

  @override
  String get typedConfirmationFieldLabel => 'تأكيد';

  @override
  String get cancelKeyHint => '${_rtl}esc إلغاء';

  @override
  String get pullToRefreshLabel => 'اسحب للتحديث';

  @override
  String get releaseToRefreshLabel => 'أفلِت للتحديث';

  @override
  String get refreshingLabel => 'جارٍ التحديث';

  @override
  String get refreshedLabel => 'محدَّث';

  @override
  String sparklineLabel(String first, String last, String least, String most) =>
      'من $first إلى $last، الأدنى $least، الأعلى $most';

  @override
  String get noValuesLabel => 'لا قيم';

  @override
  String paletteColorName(int index) => _palette(index, const [
    'أسود',
    'أحمر',
    'أخضر',
    'أصفر',
    'أزرق',
    'أرجواني',
    'سماوي',
    'أبيض',
  ], (name) => '$name فاتح');

  @override
  String get cancelLabel => 'إلغاء';

  @override
  String get noLabel => 'لا';

  @override
  String get closeKeyHint => '${_rtl}esc إغلاق';

  @override
  String get loadingLabel => 'جارٍ التحميل';

  @override
  String get noFileLabel => 'لم يُختر أي ملف';

  @override
  String get searchingLabel => 'جارٍ البحث';

  @override
  String get searchFailedLabel => 'تعذّر البحث';

  @override
  String get retryLabel => 'أعد المحاولة';

  @override
  String get noMatchLabel => 'لا تطابق';

  @override
  String get commandsLabel => 'الأوامر';

  @override
  String get commandHint => 'اكتب أمرًا';

  @override
  String get noCommandLabel => 'لا يطابقها أي أمر';

  @override
  String get showLabel => 'إظهار';

  @override
  String get hideLabel => 'إخفاء';

  @override
  String get oneTimeCodeLabel => 'رمز لمرة واحدة';

  @override
  String get paletteKeysHint => '$_rtl↑↓ تنقّل · ⏎ تشغيل · esc إغلاق';
}

/// The German texts.
class _GermanTermLocalizations extends DefaultTermLocalizations {
  const _GermanTermLocalizations();

  @override
  String avatarGroupLabel(List<String> names) {
    final n = names.length;
    return '${n == 1 ? '1 Person' : '$n Personen'}: ${names.join(', ')}';
  }

  @override
  String get paginationLabel => 'Seiten';

  @override
  String get previousPageLabel => 'vorherige Seite';

  @override
  String get nextPageLabel => 'nächste Seite';

  @override
  String pageLabel(int page) => 'Seite $page';

  @override
  String pagePositionLabel(int page, int count) => 'Seite $page von $count';

  @override
  String get breadcrumbLabel => 'Pfad';

  @override
  String stepLabel(int step, int count, String label, String state) =>
      'Schritt $step von $count, $label, $state';

  @override
  String get stepUpcomingLabel => 'ausstehend';

  @override
  String get stepCurrentLabel => 'aktuell';

  @override
  String get stepDoneLabel => 'erledigt';

  @override
  String get stepFailedLabel => 'fehlgeschlagen';

  @override
  String removeLabel(String label) => '$label entfernen';

  @override
  String get selectPageLabel => 'Seite auswählen';

  @override
  String get browseLabel => 'durchsuchen';

  @override
  String get confirmPrompt => 'fortfahren?';

  @override
  String get confirmPromptLabel =>
      'fortfahren? ja oder nein, standardmäßig nein';

  @override
  String typedConfirmationLabel(String word) =>
      '$word eingeben, um zu bestätigen';

  @override
  String get typedConfirmationFieldLabel => 'bestätigen';

  @override
  String get cancelKeyHint => 'esc abbrechen';

  @override
  String get pullToRefreshLabel => 'zum Aktualisieren ziehen';

  @override
  String get releaseToRefreshLabel => 'zum Aktualisieren loslassen';

  @override
  String get refreshingLabel => 'wird aktualisiert';

  @override
  String get refreshedLabel => 'aktuell';

  @override
  String sparklineLabel(String first, String last, String least, String most) =>
      'von $first bis $last, Minimum $least, Maximum $most';

  @override
  String get noValuesLabel => 'keine Werte';

  @override
  String paletteColorName(int index) => _palette(index, const [
    'Schwarz',
    'Rot',
    'Grün',
    'Gelb',
    'Blau',
    'Magenta',
    'Cyan',
    'Weiß',
  ], (name) => 'helles $name');

  @override
  String get cancelLabel => 'abbrechen';

  @override
  String get noLabel => 'nein';

  @override
  String get closeKeyHint => 'esc schließen';

  @override
  String get loadingLabel => 'wird geladen';

  @override
  String get noFileLabel => 'keine Datei ausgewählt';

  @override
  String get searchingLabel => 'wird gesucht';

  @override
  String get searchFailedLabel => 'Suche fehlgeschlagen';

  @override
  String get retryLabel => 'erneut versuchen';

  @override
  String get noMatchLabel => 'kein Treffer';

  @override
  String get commandsLabel => 'Befehle';

  @override
  String get commandHint => 'Befehl eingeben';

  @override
  String get noCommandLabel => 'kein passender Befehl';

  @override
  String get showLabel => 'anzeigen';

  @override
  String get hideLabel => 'verbergen';

  @override
  String get oneTimeCodeLabel => 'Einmalcode';

  @override
  String get paletteKeysHint => '↑↓ bewegen · ⏎ ausführen · esc schließen';
}

class _TermLocalizationsDelegate
    extends LocalizationsDelegate<TermLocalizations> {
  const _TermLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<TermLocalizations> load(Locale locale) =>
      SynchronousFuture<TermLocalizations>(TermLocalizations.forLocale(locale));

  @override
  bool shouldReload(_TermLocalizationsDelegate old) => false;

  @override
  String toString() => 'TermLocalizations.delegate(30 locales)';
}

class _DefaultTermLocalizationsDelegate
    extends LocalizationsDelegate<TermLocalizations> {
  const _DefaultTermLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<TermLocalizations> load(Locale locale) =>
      DefaultTermLocalizations.load(locale);

  @override
  bool shouldReload(_DefaultTermLocalizationsDelegate old) => false;

  @override
  String toString() => 'DefaultTermLocalizations.delegate(en)';
}
