// The typefaces of a style are loaded as it is chosen, once.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  // The files asked for, and what is there of them: one of no letters will do.
  late List<String> asked;
  late Set<String> missing;
  final letters = ByteData(0);
  late StyleFonts fonts;

  setUp(() {
    asked = [];
    missing = {};
    fonts = StyleFonts('assets', const {
      'page': {'Serif': 'Serif.ttf'},
      'poster': {'Serif': 'Serif.ttf', 'Sans': 'Sans.ttf'},
    });
    binding.defaultBinaryMessenger.setMockMessageHandler('flutter/assets', (
      message,
    ) async {
      final name = String.fromCharCodes(message!.buffer.asUint8List());
      asked.add(name);
      return missing.contains(name) ? null : letters;
    });
  });
  tearDown(
    () => binding.defaultBinaryMessenger.setMockMessageHandler(
      'flutter/assets',
      null,
    ),
  );

  test('a style is loaded with its own typefaces alone, each once', () async {
    expect(fonts.has(null), isTrue);
    expect(fonts.has('default'), isTrue);
    expect(fonts.has('page'), isFalse);
    await fonts.load('default');
    expect(asked, isEmpty);
    await Future.wait([fonts.load('page'), fonts.load('page')]);
    expect(asked, ['assets/Serif.ttf']);
    expect(fonts.has('page'), isTrue);
    expect(fonts.has('poster'), isFalse);
    await fonts.loadAll();
    expect(asked, ['assets/Serif.ttf', 'assets/Sans.ttf']);
    expect(fonts.has('poster'), isTrue);
  });

  test('a typeface that did not come is asked for again', () async {
    missing.add('assets/Serif.ttf');
    await expectLater(fonts.load('page'), throwsA(isA<FlutterError>()));
    expect(fonts.has('page'), isFalse);
    // An app opens without it.
    await fonts.loadFor(const StintLaunch(preset: 'page'));
    expect(fonts.has('page'), isFalse);
    missing.clear();
    await fonts.load('page');
    expect(fonts.has('page'), isTrue);
  });

  test(
    'an app opens with the typefaces of the style its host chose by then',
    () async {
      const launch = StintLaunch(preset: 'page');
      final settings = StintSettings(launch);
      addTearDown(settings.dispose);
      final opening = fonts.loadFor(launch.sharing(settings));
      expect(settings.styleFonts, fonts);
      settings.preset = 'poster';
      await opening;
      expect(fonts.has('poster'), isTrue);

      final own = StyleFonts('assets', fonts.files);
      await own.loadFor(launch);
      expect(own.has('page'), isTrue);
      expect(own.has('poster'), isFalse);
    },
  );
}
