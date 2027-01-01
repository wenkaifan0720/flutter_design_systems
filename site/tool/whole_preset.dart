part of 'generate.dart';

// A preset's code alone and complete: a file that runs in an app of its own. A
// preset's sample (preset_samples.dart) takes what it needs from the look's
// recipe files (study/<package>/lib/design/). Here those pieces, and what they
// need in turn, stand in the file itself, and nothing else of the recipes does.

/// Every preset's whole code, by look and style.
final wholePresets = setSamples({
  for (final MapEntry(key: id, value: look) in looks.entries)
    if (look['reference'] == null)
      for (final style in (look['styles'] as Map).keys.cast<String>())
        '$id/$style': _wholePreset(id, look, style),
}, width: 80);

String _wholePreset(String id, Json look, String style) {
  final package = look['package'] as String;
  final folder = site.uri.resolve('study/$package/lib/design/');
  final sample = _Recipe(
    folder.resolve('sample.dart'),
    presetSamples['$id/$style/preset']!,
  );
  final taken = _Taken()
    ..take(sample, 'main')
    ..rest(sample);
  final credit = (look['styleCredits'] as Json?)?[style] as Json?;
  final note = (look['styleNotes'] as Json?)?[style] as String?;
  final name = look['styles'][style] as String;
  return [
    if (style == (look['styles'] as Map).keys.first)
      '// ${look['name']} as it ships.'
    else
      '// $name, a preset of ${look['name']}${credit == null ? '' : ' based on ${credit['after']} (${credit['licence']})'}.',
    if (note != null) '// $note',
    '// Add the package first: flutter pub add $package',
    for (final font in fontsOf(look, style))
      '// It sets ${fontUse(font)} in ${font['family']}: ${docsUrl}looks/$id/code/assets/fonts/${font['file']}',
    taken.imports(_coreNamesOf(package)),
    '',
    taken.code,
  ].join('\n');
}

final _coreNames = <String, Set<String>>{};

/// The names of ui_core that [package]'s library hands on to an app.
Set<String> _coreNamesOf(String package) =>
    _coreNames[package] ??= _readCoreNames(package);

Set<String> _readCoreNames(String package) {
  final names = <String>{}, seen = <Uri>{};
  void read(Uri library) {
    if (!seen.add(library)) return;
    final unit = parseString(content: File.fromUri(library).readAsStringSync())
        .unit;
    for (final export in unit.directives.whereType<ExportDirective>()) {
      final from = export.uri.stringValue!;
      if (from == 'package:ui_core/ui_core.dart') {
        for (final shown in export.combinators.whereType<ShowCombinator>()) {
          names.addAll([for (final name in shown.shownNames) name.name]);
        }
      } else if (!from.contains(':')) {
        read(library.resolve(from));
      }
    }
  }

  read(packageRoots[package]!.resolve('lib/$package.dart'));
  return names;
}

/// What one file declares at its top level and takes from others.
class _Recipe {
  _Recipe(this.uri, this.code) {
    for (final directive in unit.directives.whereType<ImportDirective>()) {
      final from = directive.uri.stringValue!;
      if (from.contains(':')) {
        packages.add(code.substring(directive.offset, directive.end));
        continue;
      }
      final file = _Recipe.at(uri.resolve(from));
      if (directive.prefix?.name case final prefix?) {
        prefixes[prefix] = file;
      } else {
        open.add(file);
      }
    }
    for (final directive in unit.directives.whereType<ExportDirective>()) {
      final from = directive.uri.stringValue!;
      if (!from.contains(':')) shown.add(_Recipe.at(uri.resolve(from)));
    }
    for (final part in unit.declarations) {
      for (final name in _namesOf(part)) {
        parts[name] = part;
      }
    }
  }

  static final _files = <Uri, _Recipe>{};
  static _Recipe at(Uri uri) =>
      _files[uri] ??= _Recipe(uri, File.fromUri(uri).readAsStringSync());

  final Uri uri;
  final String code;
  late final unit = parseString(content: code).unit;
  final packages = <String>{};
  final prefixes = <String, _Recipe>{};
  final open = <_Recipe>[], shown = <_Recipe>[];
  final parts = <String, CompilationUnitMember>{};

  /// The file that declares [name] for this one, by itself or by an import.
  _Recipe? home(String name) => parts.containsKey(name)
      ? this
      : [for (final file in open) ?file.offers(name)].firstOrNull;

  /// The file that declares [name] for one that imports this.
  _Recipe? offers(String name) => parts.containsKey(name)
      ? this
      : [for (final file in shown) ?file.offers(name)].firstOrNull;
}

/// The names [part] declares; none for an extension, which is not called by
/// its name.
List<String> _namesOf(CompilationUnitMember part) {
  if (part is TopLevelVariableDeclaration) {
    return [for (final v in part.variables.variables) v.name.lexeme];
  }
  if (part is ExtensionDeclaration) return const [];
  // The declared name: the first of the part's own words that is no keyword
  // of a declaration, so of a class the word after it, of a function the one
  // before its parameters.
  if (part is FunctionDeclaration) return [part.name.lexeme];
  final code = part.toSource();
  final name = RegExp(r'(?:class|enum|mixin|typedef|type)\s+(?:const\s+)?(\w+)')
      .firstMatch(code);
  return [?name?[1]];
}

/// The pieces taken so far.
class _Taken {
  final _parts = <_Recipe, Set<CompilationUnitMember>>{};
  final _homes = <String, _Recipe>{};

  void take(_Recipe file, String name) {
    final part = file.parts[name]!;
    if (!(_parts[file] ??= {}).add(part)) return;
    for (final own in _namesOf(part)) {
      final other = _homes[own] ??= file;
      if (other != file) {
        throw StateError('$own is in ${other.uri} and in ${file.uri}');
      }
    }
    _each(file, part, (home, name, _) => take(home, name));
  }

  /// The parts of [file] not taken yet.
  void rest(_Recipe file) {
    for (final name in file.parts.keys) {
      take(file, name);
    }
  }

  /// Calls [found] with each name in [part] that a recipe file declares, that
  /// file, and the prefix before the name.
  static void _each(
    _Recipe file,
    CompilationUnitMember part,
    void Function(_Recipe home, String name, Token? prefix) found,
  ) {
    for (
      // A comment's words are not among the tokens.
      var token = part.firstTokenAfterCommentAndMetadata;
      token.offset < part.end && !token.isEof;
      token = token.next!
    ) {
      // A name may be a word Dart keeps for some places only: 'operator'.
      if (token.type != TokenType.IDENTIFIER &&
          !(token.keyword?.isBuiltInOrPseudo ?? false)) {
        continue;
      }
      final name = token.lexeme, before = token.previous?.lexeme;
      if (before == '.') {
        final prefix = token.previous!.previous!;
        final from = prefix.previous?.lexeme == '.'
            ? null
            : file.prefixes[prefix.lexeme];
        final home = from?.offers(name);
        if (home != null) found(home, name, prefix);
        continue;
      }
      // An argument's name.
      if (token.next?.lexeme == ':' && (before == '(' || before == ',')) {
        continue;
      }
      final home = file.home(name);
      if (home != null) found(home, name, null);
    }
  }

  static String _text(_Recipe file, CompilationUnitMember part) {
    final cuts = <(int, int)>[];
    _each(file, part, (_, _, prefix) {
      if (prefix != null) cuts.add((prefix.offset, prefix.next!.end));
    });
    var text = file.code.substring(part.offset, part.end);
    for (final (from, to) in cuts.reversed) {
      text = text.replaceRange(from - part.offset, to - part.offset, '');
    }
    return text;
  }

  String get code => [
    for (final MapEntry(key: file, value: parts) in _parts.entries)
      for (final part
          in parts.toList()..sort((a, b) => a.offset.compareTo(b.offset)))
        _text(file, part),
  ].join('\n\n');

  /// The packages the pieces' files take, without those no piece names and
  /// without ui_core where the look's library hands on all they name of it,
  /// [given].
  String imports(Set<String> given) {
    final text = code;
    // What tells that a piece uses a package: a name only it gives.
    bool used(String line) => switch (line) {
      _ when line.contains('package:ui_core/') => RegExp(
        r'\bRaw[A-Z]\w*',
      ).allMatches(text).any((name) => !given.contains(name[0])),
      _ when line.contains('package:flutter/services.dart') => RegExp(
        r'\b(FontLoader|rootBundle|SystemChrome)\b',
      ).hasMatch(text),
      _ => switch (RegExp(r' as (\w+);').firstMatch(line)) {
        final prefix? => text.contains('${prefix[1]}.'),
        null => true,
      },
    };
    final all = {for (final file in _parts.keys) ...file.packages}.toList()
      ..sort();
    return all.where(used).join('\n');
  }
}
