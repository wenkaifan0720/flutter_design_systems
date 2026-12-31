import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

/// Every design system of the documentation, by the name of its page.
final allLooks = (jsonDecode(File('../looks.json').readAsStringSync()) as Map)
    .keys
    .cast<String>()
    .toList();

/// The design systems whose Stint is asked about: all of them, or those named with
/// `--dart-define=LOOKS=ant,civic`.
final looks = switch (const String.fromEnvironment('LOOKS')) {
  '' => allLooks,
  final named => [
    for (final look in named.split(','))
      if (allLooks.contains(look))
        look
      else
        throw ArgumentError.value(look, 'LOOKS'),
  ],
};

/// Whether what is no design system's own is asked too: once, with the first of them.
final withShared = looks.contains(allLooks.first);

Future<void>? _roboto;

/// Roboto for the faces an app draws in where a design system brings none of its own.
Future<void> loadRoboto() => _roboto ??= () async {
  final root = Platform.environment['FLUTTER_ROOT'];
  for (final family in const [
    'Roboto',
    '.AppleSystemUIFont',
    'CupertinoSystemText',
    'CupertinoSystemDisplay',
  ]) {
    final loader = FontLoader(family);
    for (final face in const ['Regular', 'Medium', 'Bold']) {
      final bytes = File(
        '$root/bin/cache/artifacts/material_fonts/Roboto-$face.ttf',
      ).readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
}();
