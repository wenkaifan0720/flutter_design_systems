/// A test for a design system in another language: no English text of its own
/// may be left on a page.
///
/// ```dart
/// testNoEnglishLeft(
///   library: 'lib',
///   app: (locale, child) => PlannerApp(locale: locale, home: child),
///   parts: {
///     'text field': () => const PlannerTextField(),
///     'select': () => PlannerSelect(
///       options: const ['Rom', 'Oslo'],
///       onChanged: (_) {},
///     ),
///   },
/// );
/// ```
library;

import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

/// Spanish, Arabic, Chinese and German: one language from right to left, one
/// without spaces and one with long words.
const _languages = [Locale('es'), Locale('ar'), Locale('zh'), Locale('de')];

/// Tests that [parts] show and read out no text from the design system's own
/// code, the Dart files in the directory [library], in each of [locales].
///
/// [app] puts a component in the design system's app in a language. Each part is
/// checked as it is and after a press on each of its first [presses] buttons, so
/// that a dialog that opens is checked too. Give the parts texts of your own.
/// [allowed] takes words that are the same in two languages, such as
/// "Information".
void testNoEnglishLeft({
  required String library,
  required Widget Function(Locale locale, Widget child) app,
  required Map<String, Widget Function()> parts,
  Set<String> allowed = const {},
  List<Locale> locales = _languages,
  int presses = 3,
}) {
  final english = DesignTexts.read(library);
  for (final locale in locales) {
    testWidgets('$locale: no English of the design system is left', (
      tester,
    ) async {
      expect(
        await englishLeft(
          tester,
          english: english,
          app: (child) => app(locale, child),
          parts: parts,
          allowed: allowed,
          presses: presses,
        ),
        isEmpty,
      );
    });
  }
}

/// Tests that a design system's texts have a translation in each language.
///
/// [source] is the Dart file with the classes for them. Each text in the classes
/// [english], a subclass after its superclass, must be overridden in a class of
/// [translated], which have the texts for the other languages; a deprecated one
/// needn't. [stayEnglish] names those that may stay as they are, such as a
/// sample.
///
/// [texts] is the design system's own table for `RawTranslations`: every
/// language of ui_core has to have every text in it, with the same placeholders.
///
/// ```dart
/// testTextsTranslated(
///   source: 'lib/src/localizations.dart',
///   english: {'PlannerLocalizationsEn'},
///   translated: {'_PlannerLocalizationsTranslated'},
///   texts: plannerTexts,
/// );
/// ```
void testTextsTranslated({
  required String source,
  required Set<String> english,
  required Set<String> translated,
  Map<String, Map<String, String>> texts = const {},
  Set<String> stayEnglish = const {},
}) {
  test('every text has a translation', () {
    expect(
      untranslatedTexts(
        File(source).readAsStringSync(),
        english: english,
        translated: translated,
      ).difference(stayEnglish),
      isEmpty,
    );
  });
  if (texts.isEmpty) return;
  test('every language has every text of the design system', () {
    expect(texts.keys.toSet(), {
      for (final locale in RawWidgetsLocalizations.supportedLocales)
        if (locale.languageCode != 'en')
          [locale.languageCode, ?locale.countryCode].join('_'),
    }, reason: 'the languages');
    Map<String, String> shape(Map<String, String> language) => {
      for (final MapEntry(key: name, value: text) in language.entries)
        name: (_value.allMatches(text).map((m) => m[0]!).toList()..sort()).join(
          ' ',
        ),
    };
    final first = shape(texts.values.first);
    for (final MapEntry(key: language, value: own) in texts.entries) {
      expect(shape(own), first, reason: language);
      expect(
        [
          for (final MapEntry(key: name, value: text) in own.entries)
            if (text.trim().isEmpty) name,
        ],
        isEmpty,
        reason: language,
      );
    }
  });
}

final _value = RegExp(r'\{\w+\}');

/// Returns the names of the texts that the classes [english] have in the Dart
/// code [source] and no class of [translated] overrides. Deprecated ones
/// are left out.
Set<String> untranslatedTexts(
  String source, {
  required Set<String> english,
  required Set<String> translated,
}) {
  final gone = <String>{};
  Iterable<(String, String)> members(String type) sync* {
    for (final (name, member) in _textMembers(source, type)) {
      if (member.contains('@Deprecated(')) gone.add(name);
      yield (name, member);
    }
  }

  final said = {
    for (final type in translated)
      for (final (name, _) in members(type)) name,
  };
  // A class later in the list has the last word.
  final own = {
    for (final type in english)
      for (final (name, member) in members(type)) name: member,
  };
  return {
    for (final MapEntry(key: name, value: member) in own.entries)
      if (!said.contains(name) && !gone.contains(name))
        if (_DartTexts(member)
            .read()
            .any((text) => DesignTexts._word.hasMatch(text.join(' '))))
          name,
  };
}

/// The name and the code of each text that the class [type] in the Dart code
/// [source] has.
Iterable<(String, String)> _textMembers(String source, String type) sync* {
  final head = RegExp('\\bclass $type\\b[^{]*\\{').firstMatch(source);
  if (head == null) {
    throw ArgumentError.value(type, 'type', 'no class of this name');
  }
  for (final member in (_DartTexts(source).._at = head.end)._members()) {
    final code = member.replaceAll(_DartTexts._space, ' ');
    if (_textMember.firstMatch(code)?[1] case final name?) {
      yield (name, member);
    }
  }
}

/// Tests that an app can change one text of a design system and keep all others
/// in the user's language.
///
/// [app] gives the app's texts for a locale: a class that extends the design
/// system's with its `forLocale` constructor and overrides the first of
/// [texts]. Those read some texts by their names. [of] is the design system's.
///
/// [source], [english] and [translated] are those of [testTextsTranslated]. With
/// them it tests that every translation reaches the app's class.
///
/// ```dart
/// testOneTextChanged<PlannerLocalizations>(
///   source: 'lib/src/localizations.dart',
///   english: {'PlannerLocalizationsEn'},
///   translated: {'_PlannerLocalizationsTranslated'},
///   app: AppTexts.new,
///   of: PlannerLocalizations.of,
///   texts: {'send': (t) => t.send, 'dismiss': (t) => t.dismiss},
/// );
/// ```
void testOneTextChanged<T extends Object>({
  required T Function(Locale locale) app,
  required T Function(BuildContext context) of,
  required Map<String, String Function(T texts)> texts,
  String? source,
  Set<String> english = const {},
  Set<String> translated = const {},
}) {
  if (source != null) {
    test("every translation reaches an app's own class", () {
      expect(
        textsKeptEnglish(
          File(source).readAsStringSync(),
          english: english,
          translated: translated,
        ),
        isEmpty,
      );
    });
  }
  testWidgets("an app changes one text and keeps the user's language", (
    tester,
  ) async {
    Future<Map<String, String>> read(
      String language, {
      bool own = false,
    }) async {
      late T found;
      await tester.pumpWidget(
        Localizations(
          key: UniqueKey(),
          locale: Locale(language),
          delegates: [
            if (own) _AppTextsDelegate<T>(app),
            ...RawWidgetsLocalizations.delegates,
          ],
          child: Builder(
            builder: (context) {
              found = of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      return {
        for (final MapEntry(key: name, value: text) in texts.entries)
          name: text(found),
      };
    }

    final changed = texts.keys.first;
    final others = <Map<String, String>>[];
    for (final language in ['de', 'en']) {
      final builtIn = await read(language);
      final mixed = await read(language, own: true);
      expect(
        mixed.remove(changed),
        isNot(builtIn.remove(changed)),
        reason: '$changed in $language',
      );
      expect(mixed, builtIn, reason: 'the others in $language');
      others.add(mixed);
    }
    if (others.first.isNotEmpty) {
      expect(others.first, isNot(others.last), reason: 'German and English');
    }
  });
}

class _AppTextsDelegate<T extends Object> extends LocalizationsDelegate<T> {
  const _AppTextsDelegate(this.texts);

  final T Function(Locale locale) texts;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<T> load(Locale locale) => SynchronousFuture<T>(texts(locale));

  @override
  bool shouldReload(_AppTextsDelegate<T> old) => false;
}

/// Returns the names of the texts that a class of [translated] overrides in the
/// Dart code [source], and that the classes [english] don't take from a
/// translation. A subclass that starts from another language has them in English.
Set<String> textsKeptEnglish(
  String source, {
  required Set<String> english,
  required Set<String> translated,
}) {
  final own = {
    for (final type in english)
      for (final (name, member) in _textMembers(source, type)) name: member,
  };
  return {
    for (final type in translated)
      for (final (name, _) in _textMembers(source, type))
        if (own[name] case final member?)
          if (!RegExp('\\.$name\\b').hasMatch(member)) name,
  };
}

final _textMember = RegExp(
  r'\b(?:String|List<String>)\??\s+(?:get\s+)?(\w+)\s*(?:\(|=>|\{|;)',
);

/// Returns the texts of [english] that [parts] show or read out in [app], each
/// once, with the part it was found in first.
///
/// [given] says which texts a part has from its caller. [onShown] is called for
/// each part as it is and after each press, for a check of your own on the same
/// pages. The other arguments are those of [testNoEnglishLeft].
Future<List<String>> englishLeft(
  WidgetTester tester, {
  required DesignTexts english,
  required Widget Function(Widget child) app,
  required Map<String, Widget Function()> parts,
  DesignTexts Function(String part)? given,
  void Function(String part)? onShown,
  Set<String> allowed = const {},
  int presses = 3,
}) async {
  final semantics = tester.ensureSemantics();
  final left = <String, String>{};
  for (final MapEntry(key: name, value: part) in parts.entries) {
    final own = given?.call(name);
    void look() {
      for (final text in _onScreen(tester)) {
        final others = own?.outOf(text) ?? text;
        for (final piece in {text, ...text.split(_separator)}) {
          final said = piece.trim();
          if (said.isEmpty || allowed.contains(said)) continue;
          if (left.containsKey(said)) continue;
          final rest = own?.outOf(said) ?? said;
          if (others.contains(rest) && english.has(rest)) {
            left[said] = name;
          }
        }
      }
    }

    for (var press = -1; press < presses; press++) {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(_settled);
      await tester.pumpWidget(app(part()));
      await tester.pump(_settled);
      if (press >= 0) {
        final buttons = _nodes(tester)
            .where((data) => data.$2.hasAction(SemanticsAction.tap));
        if (buttons.length <= press) break;
        tester.binding.renderViews.single.owner!.semanticsOwner!.performAction(
          buttons.elementAt(press).$1,
          SemanticsAction.tap,
        );
        await tester.pump();
        await tester.pump(_settled);
        await tester.pump(_settled);
      }
      look();
      onShown?.call(name);
    }
  }
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 10));
  semantics.dispose();
  return [
    for (final MapEntry(key: text, value: part) in left.entries)
      '"$text" in $part',
  ];
}

const _settled = Duration(milliseconds: 600);

/// What stands between a label and what is added to it.
final _separator = RegExp(r'\n|[,;:،、：] ?');

/// Every node a screen reader reaches, in its order.
List<(int, SemanticsData)> _nodes(WidgetTester tester) {
  final found = <(int, SemanticsData)>[];
  void visit(SemanticsNode node) {
    found.add((node.id, node.getSemanticsData()));
    if (node.mergeAllDescendantsIntoThisNode) return;
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  final root = tester
      .binding
      .renderViews
      .single
      .owner!
      .semanticsOwner!
      .rootSemanticsNode;
  if (root != null) visit(root);
  return found;
}

/// Every text on the screen, and every text a screen reader says.
Iterable<String> _onScreen(WidgetTester tester) sync* {
  for (final text in tester.widgetList<RichText>(find.byType(RichText))) {
    yield text.text.toPlainText(includePlaceholders: false);
  }
  for (final (_, data) in _nodes(tester)) {
    yield data.label;
    yield data.value;
    yield data.hint;
    yield data.tooltip;
  }
}

/// The texts written in Dart code, with any value in the place of a `$value`.
class DesignTexts {
  DesignTexts._(this._texts, this._patterns, this._pieces);

  /// The texts in the Dart files under the directory [path], or in the one file
  /// there. A file with a table of languages, one with `'zh_TW'` in it, is left
  /// out.
  factory DesignTexts.read(String path) {
    final files = FileSystemEntity.isDirectorySync(path)
        ? Directory(path).listSync(recursive: true).whereType<File>()
        : [File(path)];
    return DesignTexts.from([
      for (final file in files)
        if (file.path.endsWith('.dart'))
          if (file.readAsStringSync() case final code
              when !code.contains("'zh_TW'"))
            code,
    ]);
  }

  /// The texts in [sources], each the code of a Dart file.
  factory DesignTexts.from(Iterable<String> sources) {
    final texts = <String>{}, patterns = <String>{}, pieces = <String>{};
    for (final source in sources) {
      for (final text in _DartTexts(source).read()) {
        if (!_word.hasMatch(text.join(' '))) continue;
        if (text.length == 1) {
          texts.add(text.single);
        } else {
          patterns.add(text.map(RegExp.escape).join('.+'));
        }
        pieces.addAll(text.map((piece) => piece.trim()).where(_word.hasMatch));
      }
    }
    return DesignTexts._(
      texts,
      [for (final pattern in patterns) RegExp('^(?:$pattern)\$')],
      [
        for (final piece
            in pieces.toList()..sort((a, b) => b.length - a.length))
          (piece, _whole(piece)),
      ],
    );
  }

  // Those without a value, and those with one.
  final Set<String> _texts;
  final List<RegExp> _patterns;
  final List<(String, RegExp)> _pieces;

  late final _capitals = {for (final text in _texts) text.toUpperCase()};
  late final _anyCase = [
    for (final pattern in _patterns)
      RegExp(pattern.pattern, caseSensitive: false),
  ];

  // [piece], written the same or all in capitals, and not in a longer word.
  static RegExp _whole(String piece) {
    final as = {piece, piece.toUpperCase()}.map(RegExp.escape).join('|');
    return RegExp('(?<![A-Za-z])(?:$as)(?![A-Za-z])');
  }

  static final _word = RegExp('[A-Za-z]{2}');

  /// [text] with a dot in the place of everything that comes from these texts.
  /// A part of a longer text counts too, as when a text is split.
  String outOf(String text) {
    if (text.split(' ').length > 2 &&
        _pieces.any((piece) => piece.$1.contains(text))) {
      return '•';
    }
    return _pieces.fold(text, (rest, piece) => rest.replaceAll(piece.$2, '•'));
  }

  /// Whether [text] is one of them, written the same or all in capitals.
  bool has(String text) {
    if (!_word.hasMatch(text)) return false;
    if (_texts.contains(text)) return true;
    return text == text.toUpperCase()
        ? _capitals.contains(text) ||
              _anyCase.any((pattern) => pattern.hasMatch(text))
        : _patterns.any((pattern) => pattern.hasMatch(text));
  }
}

/// Reads the texts in Dart code, each in the pieces around its values.
class _DartTexts {
  _DartTexts(this.code);

  final String code;
  final _found = <List<String>>[];
  var _at = 0;

  List<List<String>> read() {
    _code(null);
    return _found;
  }

  static final _directive = RegExp(
    r'^(?:import|export|part|library)\b[^;]*;|@Deprecated\((?:[^()]|\([^()]*\))*\)',
    multiLine: true,
  );
  static final _name = RegExp(r'[A-Za-z_]\w*');
  static final _afterValue = RegExp(r'\s*[;.,)]');
  static final _space = RegExp(r'(?:\s|//[^\n]*(?:\n|$)|/\*[\s\S]*?\*/)+');

  bool get _onText {
    if (_at >= code.length) return false;
    if (code[_at] == "'" || code[_at] == '"') return true;
    return code[_at] == 'r' &&
        _at + 1 < code.length &&
        (code[_at + 1] == "'" || code[_at + 1] == '"');
  }

  /// The members of the class whose body starts here.
  List<String> _members() {
    final members = <String>[];
    var start = _at, depth = 0;
    void end() {
      members.add(code.substring(start, _at));
      start = _at;
    }

    while (_at < code.length) {
      if (_space.matchAsPrefix(code, _at) case final space?) {
        _at = space.end;
      } else if (_onText) {
        _text();
      } else if (_name.matchAsPrefix(code, _at) case final name?) {
        _at = name.end;
      } else {
        final char = code[_at++];
        if ('{(['.contains(char)) depth++;
        if ('})]'.contains(char) && depth-- == 0) break;
        if (depth > 0) continue;
        if (char == ';') end();
        // A method with a body, not a value that ends in a brace.
        if (char == '}' && _afterValue.matchAsPrefix(code, _at) == null) end();
      }
    }
    return members;
  }

  /// Reads code up to [end], a brace that closes a value inside a text.
  void _code(String? end) {
    var depth = 0;
    while (_at < code.length) {
      final skipped =
          _space.matchAsPrefix(code, _at) ??
          _directive.matchAsPrefix(code, _at);
      if (skipped != null && skipped.end > _at) {
        _at = skipped.end;
      } else if (_onText) {
        _text();
      } else if (_name.matchAsPrefix(code, _at) case final name?) {
        _at = name.end;
      } else {
        final char = code[_at++];
        if (char == '{') depth++;
        if (char == '}' && end != null && depth-- == 0) return;
      }
    }
  }

  /// Reads a text and those joined to it by standing next to it.
  void _text() {
    final pieces = [''];
    void add(String text) => pieces.last += text;
    while (_onText) {
      final raw = code[_at] == 'r';
      if (raw) _at++;
      final quote = code.startsWith(code[_at] * 3, _at)
          ? code[_at] * 3
          : code[_at];
      _at += quote.length;
      while (_at < code.length && !code.startsWith(quote, _at)) {
        final char = code[_at++];
        if (raw || char != r'\' && char != r'$') {
          add(char);
        } else if (char == r'\') {
          final escaped = code[_at++];
          add(escaped == 'n' ? '\n' : escaped);
        } else {
          if (code[_at] == '{') {
            _at++;
            _code('}');
          } else {
            _at = _name.matchAsPrefix(code, _at)?.end ?? _at;
          }
          pieces.add('');
        }
      }
      _at = min(_at + quote.length, code.length);
      _at = _space.matchAsPrefix(code, _at)?.end ?? _at;
    }
    _found.add(pieces);
  }
}
