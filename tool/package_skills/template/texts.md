## A text in other words

The parts speak 30 languages. To say one of their texts in other words and keep all others in the reader's language,
extend `{{textsExtended}}` and give `AppTextsDelegate()` to `localizationsDelegates:` of `{{app}}`:

```dart
import 'package:flutter/foundation.dart' show SynchronousFuture;

class AppTexts extends {{textsExtended}} {
  AppTexts(super.locale) : super.forLocale();

  @override
  String get {{textsChange}} => '{{textsTo}}';
}

class AppTextsDelegate extends LocalizationsDelegate<{{textsClass}}> {
  const AppTextsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<{{textsClass}}> load(Locale locale) =>
      SynchronousFuture(AppTexts(locale));

  @override
  bool shouldReload(AppTextsDelegate old) => false;
}
```
