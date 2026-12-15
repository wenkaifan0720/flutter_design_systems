// expressiveLoadFonts: every file it names is in the package, and one that can't be fetched is reported by name while the rest
// load, so an app that waits for it before runApp always starts.
import 'dart:convert';

import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// The files expressiveLoadFonts asks for and what it reports, [blocked] never arriving.
Future<(Set<String>, List<FlutterErrorDetails>)> _load(
  WidgetTester tester, {
  String? blocked,
}) async {
  final asked = <String>{};
  final errors = <FlutterErrorDetails>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.allMessagesHandler = (channel, handler, message) {
    if (channel == 'flutter/assets') {
      final file = Uri.decodeFull(utf8.decode(Uint8List.sublistView(message!)));
      if (file.endsWith('.ttf')) asked.add(file);
      if (file == blocked) return Future.value();
    }
    return handler?.call(message) ?? messenger.delegate.send(channel, message);
  };
  final onError = FlutterError.onError;
  FlutterError.onError = errors.add;
  await tester.runAsync(expressiveLoadFonts);
  FlutterError.onError = onError;
  messenger.allMessagesHandler = null;
  return (asked, errors);
}

void main() {
  testWidgets('every font file it names loads', (tester) async {
    final (files, errors) = await _load(tester);
    expect(files, isNotEmpty);
    expect(errors, isEmpty);
  });

  testWidgets('one that fails is reported by name and stops no other', (
    tester,
  ) async {
    final (files, _) = await _load(tester);
    final (asked, errors) = await _load(tester, blocked: files.first);
    expect(asked, files);
    expect('${errors.single.context}', contains(files.first));
  });
}
