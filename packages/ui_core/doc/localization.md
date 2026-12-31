# Localization

The words a behaviour says on its own ("Close sheet", "Slide 2 of 5", a sorted column's hint) come from
`RawWidgetsLocalizations`, each also a parameter on its behaviour. So does the general text a design system shows or says by
itself (Cancel, Close, Today, Next month, Select date, "2 of 5", "3 items selected"), under `MaterialLocalizations`' names where
Flutter has the word: a design system reads them from `RawWidgetsLocalizations.of(context)` rather than writing English. English
is the default, with nothing to set up under `MaterialApp`, `CupertinoApp` or `WidgetsApp`.

ui_core speaks 30 languages (`RawWidgetsLocalizations.supportedLocales`): its dates, plurals and digits come from
Unicode CLDR, as Flutter's do, and its words are Material's own translations where Material has the word. Opt in
with its delegates, which also give Flutter's own widgets (`WidgetsLocalizations`) their words and each language its
reading direction, so an app needs no `flutter_localizations`:

```dart
import 'package:ui_core/ui_core.dart';

const localizationsDelegates = RawWidgetsLocalizations.delegates;
const supportedLocales = RawWidgetsLocalizations.supportedLocales;
```

Pass them to your app's `localizationsDelegates` and `supportedLocales` (`WidgetsApp`, `CupertinoApp` or
`MaterialApp`). Of the two, `RawWidgetsLocalizations.widgetsDelegate` is Flutter's `WidgetsLocalizations` in ui_core's
languages, `flutter_localizations`' own translations: Arabic, Hebrew, Persian and Urdu read right to left, and a
reorderable list's moves and a text field's menu are worded. An app that has `flutter_localizations` may list
`GlobalWidgetsLocalizations.delegate` before it, for its other languages; the first listed wins. A Material app
adds `material_ui`'s `GlobalMaterialLocalizations.delegates` too (the Material, Cupertino and Widgets delegates for
your app's own Flutter widgets), without which a Material `TextField` under a language other than English asserts.
A design system supplies its own Material and Cupertino text in the app's language: it is drawn with `material_ui` and
`cupertino_ui`, whose words are types of their own, and loads them itself. A locale ui_core does not speak gets English. For a language of your own,
extend `DefaultRawWidgetsLocalizations`, override the words you translate, and add a delegate for
your subclass to `localizationsDelegates`; a word added in a later version then stays English until you
translate it. The texts that only your design system has go into a table of its own, which `RawTranslations.of` reads in the
app's language. A date or time picker's title (`datePickerHelpText`, `timePickerDialHelpText`) is read through
`RawPickerWords` and overridden in the same subclass. A date range picker's words, a time picker's others, a popup
menu's and a scrim's names and the weekdays' narrow names (`formatNarrowWeekday`: S M T W T F S) are
`RawWidgetsLocalizations`' own, under `MaterialLocalizations`' names; Material's short date (`formatShortDate`, "Nov 9,
2026") is `formatMediumDate`. `RawWidgetsLocalizations` also says the day a week starts on (`firstDayOfWeek`), which a
calendar follows unless told otherwise.

## Change one text

To say a text in other words and keep all others in the user's language, extend `DefaultRawWidgetsLocalizations` with its
`forLocale` constructor, and put a delegate for your class first in `localizationsDelegates`:

```dart
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The app's own search text. All others are in the user's language.
class AppTexts extends DefaultRawWidgetsLocalizations {
  AppTexts(this.locale) : super.forLocale(locale);

  final Locale locale;

  @override
  String get searchFieldLabel => switch (locale.languageCode) {
    'en' => 'Find',
    'de' => 'Finden',
    _ => super.searchFieldLabel,
  };
}

class AppTextsDelegate extends LocalizationsDelegate<RawWidgetsLocalizations> {
  const AppTextsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<RawWidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture<RawWidgetsLocalizations>(AppTexts(locale));

  @override
  bool shouldReload(AppTextsDelegate old) => false;
}

const appTextDelegates = [
  AppTextsDelegate(),
  RawWidgetsLocalizations.widgetsDelegate,
];
```

The class that has a design system's own texts works the same way. With `comic_ui`, for instance, extend
`ComicLocalizationsEn` with `ComicLocalizationsEn.forLocale`.

`RawWidgetsLocalizations.forLocale(locale)` gives you all texts of a language without a `BuildContext`.

## Numbers, dates and capitals

For number and chart labels, use `formatDecimal`, `parseDecimal` and `formatPercent`. For words in capitals (a legend, an
overline), use `upperCaseFor(words, Localizations.maybeLocaleOf(context))` rather than `toUpperCase()`: Turkish,
Azerbaijani and Greek capitals follow their language. Give a screen reader the words as written. Date and time controls use the
locale’s calendar order, digits, separators and first day of the week. The words of a range of dates are
`rangeWords(context, start, end)`: where they need a second line, it ends between the two dates.

Dates follow the app's locale as `MaterialLocalizations`' do. English writes the month first, as American English
does ("Nov 9, 2026", a date field's M/d/y), with or without the delegate. The English of a region Material speaks
(Australia, Canada, Britain, Ireland, India, New Zealand, Singapore, South Africa) writes its own: British English
"9 Nov 2026" and dd/MM/y, its week from Monday, its time on a 24-hour clock. Flutter resolves a device's locale to one
the app lists, so an app that serves a region lists it:
`[...RawWidgetsLocalizations.supportedLocales, Locale('en', 'GB')]`.

To write dates one way of your own, whatever the locale, extend `DefaultRawWidgetsLocalizations`, override
`formatMediumDate` and `dateFieldPattern` together (a shown day and a typed one in one order), and list your
delegate first in `localizationsDelegates`:

```dart
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

class AppWords extends DefaultRawWidgetsLocalizations {
  const AppWords();

  @override
  String formatMediumDate(DateTime date) =>
      '${date.day} ${formatShortMonth(date)} ${date.year}';

  @override
  String get dateFieldPattern => 'dd/MM/y';
}

/// Loads [AppWords] for English; other languages fall to the next delegate.
class AppWordsDelegate extends LocalizationsDelegate<RawWidgetsLocalizations> {
  const AppWordsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'en';

  @override
  Future<RawWidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture<RawWidgetsLocalizations>(const AppWords());

  @override
  bool shouldReload(AppWordsDelegate old) => false;
}

const appDelegates = [AppWordsDelegate(), RawWidgetsLocalizations.delegate];
```
