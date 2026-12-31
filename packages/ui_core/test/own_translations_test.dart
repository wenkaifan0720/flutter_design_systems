// RawTranslations: a design system's own texts in the app's language, and a
// name in a sentence that runs the other way.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _languages = {
  'de': {'week': 'Woche {week}', 'sort': 'Sortieren'},
  'ar': {'by': 'بواسطة {name}.'},
  'fil': {'sort': 'I-sort'},
  'zh': {'sort': '排序'},
  'zh_TW': {'sort': '排序方式'},
};

Future<RawTranslations> _in(
  WidgetTester tester,
  Locale locale, {
  bool delegate = true,
}) async {
  late RawTranslations texts;
  await tester.pumpWidget(
    Localizations(
      key: UniqueKey(),
      locale: locale,
      delegates: [
        if (delegate) RawWidgetsLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      child: Builder(
        builder: (context) {
          texts = RawTranslations.of(context, _languages);
          return const SizedBox();
        },
      ),
    ),
  );
  return texts;
}

void main() {
  testWidgets('the app\'s language, or English for a text it lacks', (
    tester,
  ) async {
    final de = await _in(tester, const Locale('de', 'AT'));
    expect(de.text('week', 'Week 3', {'week': '3'}), 'Woche 3');
    expect(de.text('sort', 'Sort'), 'Sortieren');
    expect(de.text('more', 'More'), 'More');
    expect(de.isEnglish, isFalse);
    expect(
      (await _in(tester, const Locale('en', 'GB'))).text('sort', 'Sort'),
      'Sort',
    );
    expect(
      (await _in(tester, const Locale('sw'))).text('sort', 'Sort'),
      'Sort',
    );
  });

  testWidgets('the same codes as ui_core: Traditional Chinese by script or '
      'region, the older codes', (tester) async {
    Future<String> sort(Locale locale) async =>
        (await _in(tester, locale)).text('sort', 'Sort');
    expect(await sort(const Locale('zh')), '排序');
    expect(await sort(const Locale('zh', 'HK')), '排序方式');
    expect(
      await sort(
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      ),
      '排序方式',
    );
    expect(await sort(const Locale('tl')), 'I-sort');
  });

  test('for a language without a page', () {
    String sort(Locale locale) =>
        RawTranslations.forLocale(locale, _languages).text('sort', 'Sort');
    expect(sort(const Locale('de')), 'Sortieren');
    expect(sort(const Locale('zh', 'TW')), '排序方式');
    expect(sort(const Locale('en')), 'Sort');
    expect(
      RawTranslations.forLocale(const Locale('sw'), _languages).isEnglish,
      isTrue,
    );
  });

  testWidgets('English in an app that hasn\'t ui_core\'s texts', (
    tester,
  ) async {
    final texts = await _in(tester, const Locale('de'), delegate: false);
    expect(texts.text('sort', 'Sort'), 'Sort');
    expect(texts.isEnglish, isTrue);
    expect((await _in(tester, const Locale('sw'))).isEnglish, isTrue);
    expect((await _in(tester, const Locale('en', 'GB'))).isEnglish, isTrue);
    // ui_core has it, this design system doesn't.
    expect((await _in(tester, const Locale('ko'))).isEnglish, isFalse);
  });

  testWidgets('a name keeps its place in a sentence that runs the other way', (
    tester,
  ) async {
    final ar = await _in(tester, const Locale('ar'));
    expect(
      ar.text('by', 'By Ana.', {'name': 'Ana'}),
      'بواسطة \u{2068}Ana\u{2069}.',
    );
    expect(ar.text('by', 'By آنا.', {'name': 'آنا'}), 'بواسطة آنا.');
    expect(ar.text('by', 'By 12.', {'name': '12'}), 'بواسطة 12.');
    // Arabic's date pattern has marks of its own, and reads as in the field.
    const pattern = 'DD\u{200F}/MM\u{200F}/YYYY';
    expect(ar.text('by', 'By', {'name': pattern}), 'بواسطة $pattern.');
    RawWidgetsLocalizations words(String language) =>
        RawWidgetsLocalizations.forLocale(Locale(language));
    expect(
      words('ar').removeForLabel('plan (2).pdf'),
      'إزالة \u{2068}plan (2).pdf\u{2069}',
    );
    expect(words('de').removeForLabel('plan.pdf'), 'plan.pdf entfernen');
    expect(
      words('de').removeForLabel('تقرير.pdf'),
      '\u{2068}تقرير.pdf\u{2069} entfernen',
    );
  });
}
