// Writes ui_core's copy of Flutter's WidgetsLocalizations translations,
// packages/ui_core/lib/src/internal/flutter_widgets_words.dart, from
// flutter_localizations' generated file, for the languages ui_core speaks
// (the keys of packages/ui_core/lib/src/internal/localizations_data.dart).
// Run from the repository's root after a Flutter upgrade:
//
//   dart tool/ui_core_widgets_words.dart [generated_widgets_localizations.dart]
//
// With no path it reads the Flutter that runs it (FLUTTER_ROOT, else the SDK
// round the dart executable). test/widgets_words_test.dart in ui_core checks
// the copy against flutter_localizations, word for word.
import 'dart:io';

const _out = 'packages/ui_core/lib/src/internal/flutter_widgets_words.dart';
const _data = 'packages/ui_core/lib/src/internal/localizations_data.dart';

void main(List<String> args) {
  final root =
      Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.path;
  final path = args.isNotEmpty
      ? args.first
      : '$root/packages/flutter_localizations/lib/src/l10n/'
            'generated_widgets_localizations.dart';
  final source = File(path).readAsStringSync();
  final version = _flutterVersion(root);

  // ui_core's languages: each key's language (zh_TW is zh's).
  final languages = {
    for (final m in RegExp(
      r"^  '([a-z]+)(?:_[A-Za-z]+)?': RawLocaleData\(",
      multiLine: true,
    ).allMatches(File(_data).readAsStringSync()))
      m[1]!,
  };

  final classes = RegExp(
    r'^class WidgetsLocalization(\w+) extends (\w+) \{\n([\s\S]*?)^\}',
    multiLine: true,
  );
  // A word in single quotes, or in double quotes where it holds an apostrophe.
  final getter = RegExp(
    r"""String get (\w+) => ('(?:[^'\\]|\\.)*'|"(?:[^"\\]|\\.)*");""",
  );
  final parents = <String, String>{};
  final words = <String, Map<String, String>>{};
  final rtl = <String>{};
  for (final m in classes.allMatches(source)) {
    final tag = _tag(m[1]!);
    if (!languages.contains(tag.split('_').first)) continue;
    final parent = m[2]!;
    if (parent != 'GlobalWidgetsLocalizations') {
      parents[tag] = _tag(parent.substring('WidgetsLocalization'.length));
    }
    if (m[3]!.contains('super(TextDirection.rtl)')) rtl.add(tag);
    words[tag] = {for (final g in getter.allMatches(m[3]!)) g[1]!: g[2]!};
  }
  final missing = languages.where((l) => !words.containsKey(l)).toList();
  if (missing.isNotEmpty) {
    stderr.writeln('flutter_localizations has no words for: $missing');
    exit(1);
  }

  final out = StringBuffer()
    ..writeln('// Copyright 2014 The Flutter Authors. All rights reserved.')
    ..writeln(
      '// Use of this source code is governed by a BSD-style license '
      'that can be',
    )
    ..writeln('// found in the LICENSE file.')
    ..writeln()
    ..writeln(
      "// Flutter's WidgetsLocalizations in ui_core's languages: "
      'flutter_localizations',
    )
    ..writeln(
      "// $version's translations "
      '(lib/src/l10n/generated_widgets_localizations.dart),',
    )
    ..writeln(
      '// written by tool/ui_core_widgets_words.dart. Do not edit by '
      'hand: run the tool.',
    )
    ..writeln()
    ..writeln(
      '/// The locales Flutter words apart from their language, each '
      'with the locale',
    )
    ..writeln('/// whose words it takes where it lists none of its own.')
    ..writeln(
      'const Map<String, String> flutterWidgetsParents = '
      '<String, String>{',
    );
  for (final tag in parents.keys.toList()..sort()) {
    out.writeln("  '$tag': '${parents[tag]}',");
  }
  out
    ..writeln('};')
    ..writeln()
    ..writeln('/// The languages Flutter writes right to left.')
    ..writeln('const Set<String> flutterWidgetsRtl = <String>{')
    ..writeAll([for (final tag in rtl.toList()..sort()) "  '$tag',\n"])
    ..writeln('};')
    ..writeln()
    ..writeln(
      "/// Each locale's words, by WidgetsLocalizations' member names; "
      'a locale in',
    )
    ..writeln('/// [flutterWidgetsParents] lists only the words it changes.')
    ..writeln('const Map<String, Map<String, String>> flutterWidgetsWords =')
    ..writeln('    <String, Map<String, String>>{');
  for (final tag in words.keys.toList()..sort()) {
    out.writeln("  '$tag': <String, String>{");
    final own = words[tag]!;
    for (final key in own.keys.toList()..sort()) {
      out.writeln("    '$key': ${own[key]},");
    }
    out.writeln('  },');
  }
  out.writeln('};');
  File(_out).writeAsStringSync(out.toString());
  final format = Process.runSync('dart', ['format', _out]);
  if (format.exitCode != 0) {
    stderr.write(format.stderr);
    exit(1);
  }
  stdout.writeln(
    'Wrote $_out: ${words.length} locales, ${languages.length} languages, '
    'from flutter_localizations $version.',
  );
}

// WidgetsLocalizationZhHantHk -> zh_Hant_HK, Es419 -> es_419, Fil -> fil.
String _tag(String name) {
  final parts = RegExp(r'[A-Z][a-z]*|[0-9]+')
      .allMatches(name)
      .map((m) => m[0]!);
  return [
    for (final (i, part) in parts.indexed)
      if (i == 0)
        part.toLowerCase()
      else if (part.length == 4)
        part
      else
        part.toUpperCase(),
  ].join('_');
}

String _flutterVersion(String root) {
  final file = File('$root/bin/cache/flutter.version.json');
  if (!file.existsSync()) return 'unknown';
  final m = RegExp(r'"frameworkVersion"\s*:\s*"([^"]+)"')
      .firstMatch(file.readAsStringSync());
  return m?[1] ?? 'unknown';
}
