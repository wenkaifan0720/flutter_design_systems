// RawFileSizeFormatting: a file's size in the app's language, with its units,
// digits, decimal sign and space.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// An app's own words: Default's, with sizes in bytes only.
class _Words extends DefaultRawWidgetsLocalizations {
  const _Words();

  @override
  String formatFileSize(int bytes, {bool binary = false}) => '$bytes bytes';
}

// Words that implement RawWidgetsLocalizations without extending the English.
class _Bare implements RawWidgetsLocalizations {
  const _Bare();

  @override
  String formatDecimal(num value, {int? fractionDigits}) =>
      '<${value.toString()}>';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

String _size(String locale, int bytes, {bool binary = false}) {
  final [language, ...country] = locale.split('_');
  return RawWidgetsLocalizations.forLocale(
    Locale(language, country.firstOrNull),
  ).formatFileSize(bytes, binary: binary);
}

void main() {
  test('English: bytes, then one decimal below 10, whole from 10', () {
    const RawWidgetsLocalizations en = DefaultRawWidgetsLocalizations();
    expect(en.formatFileSize(0), '0 B');
    expect(en.formatFileSize(999), '999 B');
    expect(en.formatFileSize(1000), '1 kB');
    expect(en.formatFileSize(1500), '1.5 kB');
    expect(en.formatFileSize(9960), '10 kB');
    expect(en.formatFileSize(240400), '240 kB');
    expect(en.formatFileSize(999600), '1 MB');
    expect(en.formatFileSize(1572864), '1.6 MB');
    expect(en.formatFileSize(48200000), '48 MB');
    expect(en.formatFileSize(2500000000), '2.5 GB');
    expect(en.formatFileSize(3000000000000), '3 TB');
    expect(en.formatFileSize(4000000000000000), '4,000 TB');
  });

  test('binary: a kilobyte of 1024 bytes', () {
    const RawWidgetsLocalizations en = DefaultRawWidgetsLocalizations();
    expect(en.formatFileSize(1023, binary: true), '1,023 B');
    expect(en.formatFileSize(1024, binary: true), '1 kB');
    expect(en.formatFileSize(1572864, binary: true), '1.5 MB');
    expect(en.formatFileSize(1048000, binary: true), '1,023 kB');
    expect(en.formatFileSize(1048500, binary: true), '1 MB');
  });

  test('each language: its units, digits, decimal sign and space', () {
    expect(_size('de', 1572864), '1,6 MB');
    expect(_size('de', 512), '512 Byte');
    expect(_size('fr', 1572864), '1,6 Mo');
    expect(_size('fr', 240400), '240 ko');
    expect(_size('ar', 1572864), '١٫٦ م.ب');
    expect(_size('ru', 2500000000), '2,5 ГБ');
    expect(_size('ko', 1500), '1.5kB');
    expect(_size('hi', 512), '512 बाइट');
    expect(_size('ja', 1500), '1.5 KB');
    expect(_size('zh_TW', 512), '512 byte');
    expect(_size('en_GB', 1500), '1.5 kB');
    expect(_size('de', 1572864, binary: true), '1,5 MB');
  });

  test('an app\'s subclass writes sizes its own way, read through '
      'RawWidgetsLocalizations', () {
    const RawWidgetsLocalizations words = _Words();
    expect(words.formatFileSize(1500), '1500 bytes');
  });

  test('words that are not DefaultRawWidgetsLocalizations: their own digits, '
      'English units', () {
    const RawWidgetsLocalizations words = _Bare();
    expect(words.formatFileSize(1500), '<1.5> kB');
    expect(words.formatFileSize(512), '<512> B');
  });

  testWidgets('read from the app\'s localizations', (tester) async {
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('fr'),
        delegates: const [
          DefaultWidgetsLocalizations.delegate,
          RawWidgetsLocalizations.delegate,
        ],
        child: Builder(
          builder: (context) => Text(
            RawWidgetsLocalizations.of(context).formatFileSize(2400000),
            textDirection: TextDirection.ltr,
          ),
        ),
      ),
    );
    expect(find.text('2,4 Mo'), findsOneWidget);
  });
}
