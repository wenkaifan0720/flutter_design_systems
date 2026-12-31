// Loading the look's faces never stops an app: a face that cannot load is
// reported and the rest load.
@Tags(['alone'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Serves the package's own font files from disk, except [missing].
  void serveFonts({required Set<String> missing}) {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMessageHandler('flutter/assets', (message) async {
      final key = Uri.decodeFull(utf8.decode(message!.buffer.asUint8List()));
      if (missing.any(key.endsWith)) return null;
      final bytes = await File(
        key.replaceFirst('packages/$streamlineFontPackage/', ''),
      ).readAsBytes();
      return ByteData.sublistView(bytes);
    });
    addTearDown(() => messenger.setMockMessageHandler('flutter/assets', null));
  }

  List<FlutterErrorDetails> reports() {
    final reported = <FlutterErrorDetails>[];
    final saved = FlutterError.onError;
    FlutterError.onError = reported.add;
    addTearDown(() => FlutterError.onError = saved);
    return reported;
  }

  test(
    'a face that cannot load is reported, and the future completes',
    () async {
      final reported = reports();
      serveFonts(missing: {'Jost-500.ttf', 'NotoKufiArabic-600.ttf'});
      await expectLater(
        streamlineLoadFonts().timeout(const Duration(seconds: 10)),
        completes,
      );
      expect(reported, hasLength(2));
      for (final details in reported) {
        expect(details.library, 'ui_core');
      }
      expect(
        reported.map((d) => d.context.toString()),
        unorderedEquals([
          contains('Jost-500.ttf'),
          contains('NotoKufiArabic-600.ttf'),
        ]),
      );
    },
  );

  test('with every face there, nothing is reported', () async {
    final reported = reports();
    serveFonts(missing: {});
    await streamlineLoadFonts();
    expect(reported, isEmpty);
  });
}
