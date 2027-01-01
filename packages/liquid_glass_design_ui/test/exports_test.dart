import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Every type that a public name of the package takes or gives has to be public too, or an app can't write it down.
void main() {
  final sources = {
    for (final f in Directory('lib/src').listSync().whereType<File>())
      if (f.path.endsWith('.dart')) f.uri.pathSegments.last: _code(f),
  };
  final library = _code(File('lib/liquid_glass_design_ui.dart')),
      declared = {
        for (final code in sources.values)
          for (final m in _declaration.allMatches(code)) m[1]!,
      },
      public = <String>{};
  for (final m in RegExp(
    r"export '([^']+)'(?:\s+show\s+([^;]+))?;",
  ).allMatches(library)) {
    public.addAll(
      m[2] == null
          ? _declaration
                .allMatches(sources[m[1]!.split('/').last]!)
                .map((m) => m[1]!)
          : m[2]!.split(',').map((name) => name.trim()),
    );
  }

  // A type that has a name of ours too is written down by that.
  for (final code in sources.values) {
    for (final m in RegExp(
      r'^typedef (Glass\w+) = (Raw\w+);',
      multiLine: true,
    ).allMatches(code)) {
      if (public.contains(m[1])) public.add(m[2]!);
    }
  }

  test('every type in a public signature is exported', () {
    final hidden = <String>{};
    for (final code in sources.values) {
      for (final m in _declaration.allMatches(code)) {
        if (!public.contains(m[1])) continue;
        for (final head in _heads(code, m.start)) {
          for (final type in RegExp(r'\b_?[A-Z]\w*').allMatches(head)) {
            final name = type[0]!;
            if (public.contains(name)) continue;
            if (name.startsWith('Raw') || declared.contains(name)) {
              hidden.add('${m[1]}: $name');
            }
          }
        }
      }
    }
    expect(hidden, isEmpty);
  });
}

final _declaration = RegExp(
  r'^(?:(?:abstract|base|final|sealed|interface|mixin|immutable) )*(?:class|enum|mixin|typedef|extension type)\s+([A-Z]\w*)',
  multiLine: true,
);

// A file without its comments and with its strings empty, which keeps the import and export paths.
String _code(File f) => f.readAsStringSync().replaceAllMapped(
  RegExp(
    r"//[^\n]*|/\*.*?\*/|^((?:im|ex)port [^;]*;)|'(?:\\.|[^'\\\n])*'|"
    r'"(?:\\.|[^"\\\n])*"',
    multiLine: true,
    dotAll: true,
  ),
  (m) => m[1] ?? (m[0]!.startsWith('/') ? '' : "''"),
);

// The heads of what is declared at [at]: its own, and those of its members with a public name, up to their bodies.
Iterable<String> _heads(String code, int at) sync* {
  final open = code.indexOf('{', at), end = code.indexOf(';', at);
  if (open < 0 || end >= 0 && end < open) {
    yield code.substring(at, end);
    return;
  }
  // What it extends and mixes in may be the package's own business.
  var depth = 1, round = 0, start = open + 1, body = false;
  for (var i = open + 1; i < code.length && depth > 0; i++) {
    final c = code[i];
    if (c == '(' || c == '[') round++;
    if (c == ')' || c == ']') round--;
    if (c == '{') {
      if (depth == 1 && round == 0 && !body) {
        final head = code.substring(start, i);
        if (_isPublic(head)) yield head;
        body = true;
      }
      depth++;
    }
    if (c == '}') {
      depth--;
      if (depth == 1 && round == 0) {
        start = i + 1;
        body = false;
      }
    }
    if (depth != 1 || round != 0) continue;
    if (c == '=' && !body) {
      final head = code.substring(start, i);
      if (_isPublic(head)) yield head;
      body = true;
    }
    if (c == ';') {
      final head = code.substring(start, i);
      if (!body && _isPublic(head)) yield head;
      start = i + 1;
      body = false;
    }
  }
}

bool _isPublic(String head) {
  if (head.contains('@override') || head.contains('@internal')) return false;
  // A constructor's list of initial values is its body.
  final name = RegExp(r'(\w+)\s*(?:<[^()]*>)?\s*(?:\(|$)')
      .firstMatch(head.trim())?[1];
  return name != null && !name.startsWith('_');
}
