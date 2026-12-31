import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/no_english_left.dart';

const _library = r'''
import 'package:planner/Never shown.dart';

/// Shown in a comment: 'Commented'.
class Words {
  @Deprecated('Use other words (these are old).')
  String get send => 'Send'; // 'Also commented'
  String remove(String name) => 'Remove $name';
  String days(int n) => '${n == 1 ? 'one day' : '$n days'} kept';
  String get long => 'A text over '
      "two lines";
  final expression = RegExp(r'\d+');
  int count(List<String> parts) {
    for (final part in parts) {
      print('$part; and more');
    }
    return parts.length;
  }
}
''';

Widget _app(Widget child, {Locale locale = const Locale('es')}) =>
    Localizations(
      locale: locale,
      delegates: RawWidgetsLocalizations.delegates,
      child: Center(child: child),
    );

class _Opens extends StatefulWidget {
  const _Opens();

  @override
  State<_Opens> createState() => _OpensState();
}

class _OpensState extends State<_Opens> {
  var _open = false;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    onTap: () => setState(() => _open = true),
    child: Text(_open ? 'Remove Ana' : 'Ana'),
  );
}

void main() {
  test('the texts of Dart code, with their values', () {
    final texts = DesignTexts.from([_library]);
    for (final text in [
      'Send',
      'SEND',
      'Remove Ana',
      'one day',
      '3 days',
      '3 days kept',
      'A text over two lines',
      'Milk; and more',
    ]) {
      expect(texts.has(text), isTrue, reason: text);
    }
    for (final text in [
      'Commented',
      'Also commented',
      'Use other words (these are old).',
      'package:planner/Never shown.dart',
      'Enviar',
      'send',
      '3',
      'Remove',
    ]) {
      expect(texts.has(text), isFalse, reason: text);
    }
  });

  test('a text without what its caller gave', () {
    final given = DesignTexts.from(["f('Notes for \$week', 'Ana')"]);
    expect(given.outOf('Remove Ana'), 'Remove •');
    expect(given.outOf('Notes for 3, Anagram'), '• 3, Anagram');
    expect(given.outOf('NOTES FOR 3'), '• 3');
    final long = DesignTexts.from(["f('Pay by card or by transfer.')"]);
    expect(long.outOf('or by transfer.'), '•');
    expect(long.outOf('card'), 'card');
  });

  test('the texts of a class without a translation', () {
    const source = r'''
abstract class Words {
  /// 'Not a text'.
  String get send;
  String get again => 'Again';
  String get morning => 'AM';
  @Deprecated('Gone.')
  String get old => 'Old';
}

class WordsEn extends Words {
  const WordsEn([this.shared = 'none']);

  final String shared;
  @override
  String get send => 'Send';
  @override
  String get morning => shared;
  String day(int day, {bool short = false}) => switch (day) {
    0 => 'Today',
    _ => '',
  };
  String list(List<String> names) {
    return '${names.join(', ')} and others';
  }
  String next(int n) => '$n';
}

class _WordsOther extends WordsEn {
  @override
  String get send => shared;
}
''';
    expect(
      untranslatedTexts(
        source,
        english: {'Words', 'WordsEn'},
        translated: {'_WordsOther'},
      ),
      {'again', 'day', 'list'},
    );
  });

  test('the texts that an app gets in English', () {
    const source = r'''
class WordsEn {
  const WordsEn() : _translated = null;
  final Words? _translated;
  String get send => _translated?.send ?? 'Send';
  String get again => 'Again';
  String day(int day) {
    if (_translated case final words?) return words.day(day);
    return '$day days';
  }
  String get format => 'M/d/y';
}

class _WordsOther extends WordsEn {
  String get send => 'Senden';
  String get again => 'Noch einmal';
  String day(int day) => '$day Tage';
}
''';
    expect(
      textsKeptEnglish(
        source,
        english: {'WordsEn'},
        translated: {'_WordsOther'},
      ),
      {'again'},
    );
  });

  testOneTextChanged<RawWidgetsLocalizations>(
    app: _AppTexts.new,
    of: RawWidgetsLocalizations.of,
    texts: {
      'searchFieldLabel': (t) => t.searchFieldLabel,
      'cancelButtonLabel': (t) => t.cancelButtonLabel,
      'positionLabel': (t) => t.positionLabel(2, 5),
      'formatFullDate': (t) => t.formatFullDate(DateTime(2026, 11, 9)),
      'formatDecimal': (t) => t.formatDecimal(1234.5),
    },
  );

  testWidgets('names what is shown, read out, added to a label or opened', (
    tester,
  ) async {
    expect(
      await englishLeft(
        tester,
        english: DesignTexts.from([_library]),
        app: _app,
        parts: {
          'spanish': () => const Text('Enviar'),
          'shown': () => const Text('Send'),
          'read out': () => Semantics(
            label: 'Fecha, one day',
            child: const SizedBox.square(dimension: 20),
          ),
          'opened': () => const _Opens(),
          'given': () => const Text('Remove Bea'),
          'in part': () => const Text('Remove Cem'),
        },
        given: (part) => DesignTexts.from([
          part == 'given' ? "f('Remove Bea')" : "f('Cem')",
        ]),
      ),
      [
        '"Send" in shown',
        '"one day" in read out',
        '"Remove Ana" in opened',
        '"Remove Cem" in in part',
      ],
    );
  });
}

/// An app's own search text.
class _AppTexts extends DefaultRawWidgetsLocalizations {
  _AppTexts(super.locale) : super.forLocale();

  @override
  String get searchFieldLabel => 'Find it';
}
