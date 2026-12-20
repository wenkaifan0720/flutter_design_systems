// RawPlatformScope: the platform ui_core's parts follow below it, as Material's
// widgets follow ThemeData.platform. The scope itself (of, maybeOf, the
// device's by default, a dependent rebuilt, carried into an overlay), then
// each part that follows it on a device of another platform: a text field's
// caret, handles, taps and lens, length rule, screen-reader focus and
// drag-hidden menu; the
// menu's layout and words; a page's swipe back; tap targets; the long-press
// haptic.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/text_selection_gestures.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';
import 'text_field/clipboard_utils.dart';

const _android = TargetPlatformVariant({TargetPlatform.android});
const _iOS = TargetPlatformVariant({TargetPlatform.iOS});
const _macOS = TargetPlatformVariant({TargetPlatform.macOS});

/// [child] under a scope of [platform], with a context to read it from.
Widget _scoped(TargetPlatform? platform, Widget child) => platform == null
    ? child
    : RawPlatformScope(platform: platform, child: child);

/// A field in a bare app whose navigator stands under a scope of [platform].
Widget _fieldApp(
  TargetPlatform? platform,
  Widget field, {
  Locale locale = const Locale('en'),
}) => WidgetsApp(
  color: const Color(0xFF000000),
  locale: locale,
  supportedLocales: RawWidgetsLocalizations.supportedLocales,
  localizationsDelegates: const [
    RawWidgetsLocalizations.delegate,
    DefaultWidgetsLocalizations.delegate,
  ],
  pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
      PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
  builder: (context, navigator) => _scoped(platform, navigator!),
  home: DefaultTextStyle(
    style: const TextStyle(fontSize: 16, color: Color(0xFF000000)),
    child: Center(child: SizedBox(width: 300, child: field)),
  ),
);

TextEditingController _controller(String text) {
  final controller = TextEditingController(text: text);
  addTearDown(controller.dispose);
  return controller;
}

EditableText _editable(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText));

/// Whether the field's node takes a screen reader's focus to its own.
bool _followsScreenReader(WidgetTester tester) => tester
    .widgetList<Semantics>(
      find.ancestor(
        of: find.byType(EditableText),
        matching: find.byType(Semantics),
      ),
    )
    .any((node) => node.properties.onDidGainAccessibilityFocus != null);

void main() {
  group('the scope', () {
    testWidgets('of is the device\'s where none stands above; maybeOf null', (
      tester,
    ) async {
      late BuildContext context;
      await tester.pumpWidget(
        Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      );
      expect(RawPlatformScope.maybeOf(context), isNull);
      expect(RawPlatformScope.of(context), defaultTargetPlatform);
    }, variant: TargetPlatformVariant.all());

    testWidgets('of and maybeOf read the nearest scope; one inside another '
        'replaces it', (tester) async {
      late BuildContext outer;
      late BuildContext inner;
      await tester.pumpWidget(
        RawPlatformScope(
          platform: TargetPlatform.iOS,
          child: Column(
            children: [
              Builder(
                builder: (c) {
                  outer = c;
                  return const SizedBox();
                },
              ),
              RawPlatformScope(
                platform: TargetPlatform.windows,
                child: Builder(
                  builder: (c) {
                    inner = c;
                    return const SizedBox();
                  },
                ),
              ),
            ],
          ),
        ),
      );
      expect(RawPlatformScope.of(outer), TargetPlatform.iOS);
      expect(RawPlatformScope.maybeOf(outer), TargetPlatform.iOS);
      expect(RawPlatformScope.of(inner), TargetPlatform.windows);
    }, variant: _android);

    testWidgets('a dependent builds again when the platform changes, not '
        'when the scope is rebuilt with the same', (tester) async {
      final seen = <TargetPlatform>[];
      final reader = Builder(
        builder: (context) {
          seen.add(RawPlatformScope.of(context));
          return const SizedBox();
        },
      );
      await tester.pumpWidget(
        RawPlatformScope(platform: TargetPlatform.iOS, child: reader),
      );
      await tester.pumpWidget(
        RawPlatformScope(platform: TargetPlatform.iOS, child: reader),
      );
      await tester.pumpWidget(
        RawPlatformScope(platform: TargetPlatform.linux, child: reader),
      );
      expect(seen, [TargetPlatform.iOS, TargetPlatform.linux]);
    });

    testWidgets('an overlay built from a context below it follows it '
        '(InheritedTheme.capture)', (tester) async {
      late BuildContext inside;
      late BuildContext outside;
      await tester.pumpWidget(
        Builder(
          builder: (c) {
            outside = c;
            return RawPlatformScope(
              platform: TargetPlatform.macOS,
              child: Builder(
                builder: (c) {
                  inside = c;
                  return const SizedBox();
                },
              ),
            );
          },
        ),
      );
      final captured = InheritedTheme.capture(from: inside, to: outside);
      late TargetPlatform read;
      await tester.pumpWidget(
        captured.wrap(
          Builder(
            builder: (context) {
              read = RawPlatformScope.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(read, TargetPlatform.macOS);
    }, variant: _android);

    test('says its platform', () {
      final properties = DiagnosticPropertiesBuilder();
      const RawPlatformScope(
        platform: TargetPlatform.fuchsia,
        child: SizedBox(),
      ).debugFillProperties(properties);
      expect(
        properties.properties
            .firstWhere((p) => p.name == 'platform')
            .toDescription(),
        'fuchsia',
      );
    });
  });

  group('a text field follows it', () {
    final clipboard = MockClipboard();
    setUp(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            SystemChannels.platform,
            clipboard.handleMethodCall,
          );
      await Clipboard.setData(const ClipboardData(text: 'clip'));
    });
    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    testWidgets("its caret, force press and handles are iOS's on an Android "
        'device under an iOS scope', (tester) async {
      await tester.pumpWidget(
        _fieldApp(
          TargetPlatform.iOS,
          RawTextField(controller: _controller('text')),
        ),
      );
      final field = _editable(tester);
      expect(field.cursorRadius, const Radius.circular(2));
      expect(field.paintCursorAboveText, isTrue);
      expect(field.cursorOpacityAnimates, isTrue);
      expect(field.cursorOffset, isNotNull);
      expect(
        field.selectionControls,
        same(RawTextSelectionControls.platform(TargetPlatform.iOS)),
      );
      final detector = tester.widget<SelectionGestureDetector>(
        find.byType(SelectionGestureDetector),
      );
      expect(detector.onForcePressStart, isNotNull);
      expect(detector.platform, TargetPlatform.iOS);
    }, variant: _android);

    // "hello world" in the test font, 16 px a letter, the field 300 wide in
    // the middle of an 800 by 600 screen: "world" runs from 96 to 176.
    Offset inWorld(WidgetTester tester) =>
        tester.getTopLeft(find.byType(EditableText)) + const Offset(130, 8);

    testWidgets('an iPhone drawn on a Mac: a tap in a word puts the caret at '
        "its edge, as iOS's does, not at the tap", (tester) async {
      final controller = _controller('hello world');
      await tester.pumpWidget(
        _fieldApp(TargetPlatform.iOS, RawTextField(controller: controller)),
      );
      await tester.tapAt(inWorld(tester));
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        controller.selection,
        const TextSelection.collapsed(
          offset: 11,
          affinity: TextAffinity.upstream,
        ),
      );
    }, variant: _macOS);

    testWidgets('a Mac drawn on an iPhone: a tap puts the caret at the tap', (
      tester,
    ) async {
      final controller = _controller('hello world');
      await tester.pumpWidget(
        _fieldApp(TargetPlatform.macOS, RawTextField(controller: controller)),
      );
      await tester.tapAt(inWorld(tester));
      await tester.pump(const Duration(milliseconds: 500));
      expect(controller.selection.isCollapsed, isTrue);
      expect(controller.selection.baseOffset, 8);
    }, variant: _iOS);

    testWidgets("an iPhone drawn on a Mac: a finger's long press and drag "
        "moves the caret under iOS's lens, the handles drawn in it", (
      tester,
    ) async {
      await tester.pumpWidget(
        _fieldApp(
          TargetPlatform.iOS,
          RawTextField(controller: _controller('hello world')),
        ),
      );
      expect(
        _editable(tester)
            .magnifierConfiguration
            .shouldDisplayHandlesInMagnifier,
        isTrue,
      );
      final drag = await tester.startGesture(inWorld(tester));
      await tester.pump(const Duration(milliseconds: 600));
      await drag.moveBy(const Offset(-40, 0));
      await tester.pump();
      expect(find.byType(RawTextMagnifier), findsOneWidget);
      await drag.up();
      await tester.pumpAndSettle();
      expect(find.byType(RawTextMagnifier), findsNothing);
    }, variant: _macOS);

    testWidgets("its caret and handles are Android's on an iOS device under "
        'an Android scope', (tester) async {
      await tester.pumpWidget(
        _fieldApp(
          TargetPlatform.android,
          RawTextField(controller: _controller('text')),
        ),
      );
      final field = _editable(tester);
      expect(field.cursorRadius, isNull);
      expect(field.paintCursorAboveText, isFalse);
      expect(field.cursorOpacityAnimates, isFalse);
      expect(field.cursorOffset, isNull);
      expect(
        field.selectionControls,
        same(RawTextSelectionControls.platform(TargetPlatform.android)),
      );
    }, variant: _iOS);

    testWidgets("its length rule is the scope's platform's", (tester) async {
      MaxLengthEnforcement? enforcement(EditableText field) => field
          .inputFormatters!
          .whereType<LengthLimitingTextInputFormatter>()
          .single
          .maxLengthEnforcement;
      // Android enforces at once; iOS lets a composition finish first.
      await tester.pumpWidget(
        _fieldApp(
          TargetPlatform.iOS,
          RawTextField(controller: _controller('text'), maxLength: 5),
        ),
      );
      expect(
        enforcement(_editable(tester)),
        MaxLengthEnforcement.truncateAfterCompositionEnds,
      );
      await tester.pumpWidget(
        _fieldApp(
          TargetPlatform.android,
          RawTextField(controller: _controller('text'), maxLength: 5),
        ),
      );
      expect(enforcement(_editable(tester)), MaxLengthEnforcement.enforced);
    }, variant: _iOS);

    testWidgets("a screen reader's focus moves it on a desktop scope, not on "
        'a phone scope', (tester) async {
      await tester.pumpWidget(
        _fieldApp(
          TargetPlatform.windows,
          RawTextField(controller: _controller('text')),
        ),
      );
      expect(_followsScreenReader(tester), isTrue);
      await tester.pumpWidget(
        _fieldApp(
          TargetPlatform.android,
          RawTextField(controller: _controller('text')),
        ),
      );
      expect(_followsScreenReader(tester), isFalse);
    }, variant: _macOS);

    testWidgets('a drag that selects hides its menu on a desktop scope', (
      tester,
    ) async {
      final controller = _controller('one two three');
      await tester.pumpWidget(
        _fieldApp(TargetPlatform.macOS, RawTextField(controller: controller)),
      );
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      final state = tester.state<EditableTextState>(find.byType(EditableText));
      state.showToolbar();
      await tester.pump();
      expect(state.selectionOverlay!.toolbarIsVisible, isTrue);
      state.userUpdateTextEditingValue(
        controller.value.copyWith(
          selection: const TextSelection(baseOffset: 0, extentOffset: 3),
        ),
        SelectionChangedCause.drag,
      );
      await tester.pump();
      expect(state.selectionOverlay!.toolbarIsVisible, isFalse);
    }, variant: _android);

    testWidgets("its menu is a list in the desktop's words on a phone under a "
        'macOS scope', (tester) async {
      RawTextSelectionMenuLayout? layout;
      final controller = _controller('one two');
      await tester.pumpWidget(
        _fieldApp(
          TargetPlatform.macOS,
          RawTextField(
            controller: controller,
            contextMenuBuilder: (context, editable) => RawTextSelectionMenu(
              anchors: editable.contextMenuAnchors,
              buttonItems: editable.contextMenuButtonItems,
              builder: (context, menu) {
                layout = menu.layout;
                return RawTextSelectionMenu.defaultBuilder(context, menu);
              },
            ),
          ),
        ),
      );
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      controller.selection = const TextSelection.collapsed(offset: 7);
      tester.state<EditableTextState>(find.byType(EditableText)).showToolbar();
      await tester.pumpAndSettle();
      expect(layout, RawTextSelectionMenuLayout.list);
      expect(find.text('Select All'), findsOneWidget);
    }, variant: _android);

    testWidgets(
      "its default menu says Apple's words under an iOS scope on "
      "Android, and Material's under an Android scope on iOS",
      (tester) async {
        Future<void> menu(TargetPlatform platform) async {
          final controller = _controller('one two');
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(
            _fieldApp(platform, RawTextField(controller: controller)),
          );
          await tester.tap(find.byType(EditableText));
          await tester.pump();
          controller.selection = const TextSelection.collapsed(offset: 7);
          tester
              .state<EditableTextState>(find.byType(EditableText))
              .showToolbar();
          await tester.pumpAndSettle();
        }

        if (defaultTargetPlatform == TargetPlatform.android) {
          await menu(TargetPlatform.iOS);
          expect(find.text('Select All'), findsOneWidget);
          expect(find.text('Select all'), findsNothing);
        } else {
          await menu(TargetPlatform.android);
          expect(find.text('Select all'), findsOneWidget);
          expect(find.text('Select All'), findsNothing);
        }
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
      }),
    );
  });

  group('the menu follows it', () {
    testWidgets('its layout: a bar on a phone scope, a list on a desktop '
        'scope', (tester) async {
      final layouts = <RawTextSelectionMenuLayout>[];
      for (final platform in [TargetPlatform.iOS, TargetPlatform.windows]) {
        await tester.pumpWidget(
          harness(
            _scoped(
              platform,
              RawTextSelectionMenu(
                anchors: const TextSelectionToolbarAnchors(
                  primaryAnchor: Offset(100, 100),
                ),
                buttonItems: [ContextMenuButtonItem(onPressed: () {})],
                builder: (context, menu) {
                  layouts.add(menu.layout);
                  return const SizedBox();
                },
              ),
            ),
          ),
        );
      }
      expect(layouts, [
        RawTextSelectionMenuLayout.bar,
        RawTextSelectionMenuLayout.list,
      ]);
    }, variant: _macOS);

    testWidgets("RawWidgetsLocalizations.of gives the scope's platform's "
        'words, in every language', (tester) async {
      final words = <String>[];
      Future<void> read(TargetPlatform? platform, Locale locale) async {
        await tester.pumpWidget(
          Localizations(
            locale: locale,
            delegates: const [
              RawWidgetsLocalizations.delegate,
              DefaultWidgetsLocalizations.delegate,
            ],
            child: _scoped(
              platform,
              Builder(
                builder: (context) {
                  final w = RawWidgetsLocalizations.of(context);
                  words.add('${w.selectAllButtonLabel}|${w.shareButtonLabel}');
                  return const SizedBox();
                },
              ),
            ),
          ),
        );
      }

      await read(null, const Locale('en'));
      await read(TargetPlatform.iOS, const Locale('en'));
      await read(TargetPlatform.macOS, const Locale('de'));
      await read(TargetPlatform.android, const Locale('de'));
      await read(TargetPlatform.windows, const Locale('en'));
      expect(words, [
        'Select all|Share',
        'Select All|Share...',
        'Alle auswählen|Teilen…',
        'Alle auswählen|Teilen',
        'Select all|Share',
      ]);
    }, variant: _android);

    testWidgets("an app's own words are its own, whatever the scope", (
      tester,
    ) async {
      late RawWidgetsLocalizations words;
      await tester.pumpWidget(
        Localizations(
          locale: const Locale('en'),
          delegates: const [
            _AppWordsDelegate(),
            DefaultWidgetsLocalizations.delegate,
          ],
          child: RawPlatformScope(
            platform: TargetPlatform.iOS,
            child: Builder(
              builder: (context) {
                words = RawWidgetsLocalizations.of(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      expect(words, isA<_AppWords>());
      expect(words.copyButtonLabel, 'Copy it');
    }, variant: _android);
  });

  testWidgets(
    'a page takes the swipe back under an iOS scope on Android, '
    'and none under an Android scope on iOS',
    (tester) async {
      final ios = defaultTargetPlatform == TargetPlatform.iOS;
      final removed = <Page<Object?>>[];
      const recipe = RawPage<void>(
        key: ValueKey('recipe'),
        transitionsBuilder: _Slide(),
        child: SizedBox.expand(child: Text('Recipe')),
      );
      await tester.pumpWidget(
        harness(
          RawPlatformScope(
            platform: ios ? TargetPlatform.android : TargetPlatform.iOS,
            child: Navigator(
              pages: const [
                RawPage<void>(
                  transitionsBuilder: _Slide(),
                  child: Text('Recipes'),
                ),
                recipe,
              ],
              onDidRemovePage: removed.add,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.dragFrom(const Offset(4, 300), const Offset(600, 0));
      await tester.pumpAndSettle();
      expect(removed, ios ? isEmpty : [recipe]);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  group('tap targets follow it', () {
    testWidgets('a finger on a phone scope, a pointer on a desktop scope, '
        'where the targets set no input', (tester) async {
      final sizes = <Size>[];
      for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
        await tester.pumpWidget(
          _scoped(
            platform,
            Builder(
              builder: (context) {
                final targets = RawTapTargets.of(context);
                sizes
                  ..add(targets.sizeOn())
                  ..add(targets.copyWith(touch: const Size.square(44)).sizeOn())
                  ..add(targets.sizeOn(TargetPlatform.android));
                return const SizedBox();
              },
            ),
          ),
        );
      }
      expect(sizes, const [
        Size.square(24),
        Size.square(24),
        Size.square(40),
        Size.square(40),
        Size.square(44),
        Size.square(40),
      ]);
    }, variant: _android);

    testWidgets('an input the targets set wins over the scope', (tester) async {
      late RawTapTargets targets;
      await tester.pumpWidget(
        RawTapTargetScope(
          targets: const RawTapTargets(input: RawInput.touch),
          child: RawPlatformScope(
            platform: TargetPlatform.windows,
            child: Builder(
              builder: (context) {
                targets = RawTapTargets.of(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      expect(targets.inputOn(), RawInput.touch);
      expect(targets, const RawTapTargets(input: RawInput.touch));
    }, variant: _android);

    testWidgets('targets read under two scopes are equal only on the same '
        'platform, both ways', (tester) async {
      final read = <RawTapTargets>[];
      for (final platform in [
        TargetPlatform.windows,
        TargetPlatform.linux,
        TargetPlatform.iOS,
      ]) {
        await tester.pumpWidget(
          _scoped(
            platform,
            Builder(
              builder: (context) {
                read.add(RawTapTargets.of(context));
                return const SizedBox();
              },
            ),
          ),
        );
      }
      expect(read[0] == read[1], isFalse);
      expect(read[0] == read[0], isTrue);
      expect(read[0] == RawTapTargets.fallback, isFalse);
      expect(RawTapTargets.fallback == read[0], isFalse);
      expect(read[2] == RawTapTargets.fallback, isFalse);
    }, variant: _android);
  });

  testWidgets("the default long press plays the scope's platform's haptic", (
    tester,
  ) async {
    final sent = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method.startsWith('HapticFeedback')) {
          sent.add('${call.method}(${call.arguments ?? ''})');
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    for (final platform in [
      TargetPlatform.iOS,
      TargetPlatform.android,
      TargetPlatform.macOS,
    ]) {
      await tester.pumpWidget(
        _scoped(
          platform,
          Builder(
            builder: (context) {
              RawHaptics.of(context).longPress!();
              return const SizedBox();
            },
          ),
        ),
      );
    }
    // A table of the app's own is its own.
    final own = <String>[];
    await tester.pumpWidget(
      RawHapticsScope(
        haptics: RawHaptics(longPress: () => own.add('own')),
        child: RawPlatformScope(
          platform: TargetPlatform.iOS,
          child: Builder(
            builder: (context) {
              RawHaptics.of(context).longPress!();
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    await tester.pump();
    expect(sent, [
      'HapticFeedback.vibrate(HapticFeedbackType.mediumImpact)',
      'HapticFeedback.vibrate()',
    ]);
    expect(own, ['own']);
  }, variant: _iOS);
}

// A look's push: the page slides in from the end.
class _Slide extends PageTransitionsBuilder {
  const _Slide();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 250);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => SlideTransition(
    position: Tween(
      begin: const Offset(1, 0),
      end: Offset.zero,
    ).animate(animation),
    child: child,
  );
}

class _AppWords extends DefaultRawWidgetsLocalizations {
  const _AppWords();

  @override
  String get copyButtonLabel => 'Copy it';
}

class _AppWordsDelegate extends LocalizationsDelegate<RawWidgetsLocalizations> {
  const _AppWordsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<RawWidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture(const _AppWords());

  @override
  bool shouldReload(_AppWordsDelegate old) => false;
}
