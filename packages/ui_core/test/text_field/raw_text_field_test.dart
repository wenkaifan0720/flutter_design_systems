// RawTextField's own behaviour, beside the tests ported from Material: what
// its builder gets, its semantics inside RawInputDecorator, its words, and
// the defaults it picks per platform (handles, menu, magnifier, spell
// check).

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'clipboard_utils.dart';

Widget _app(Widget child, {Locale? locale, TextDirection? textDirection}) =>
    WidgetsApp(
      color: const Color(0xFF000000),
      locale: locale,
      builder: textDirection == null
          ? null
          : (context, app) =>
                Directionality(textDirection: textDirection, child: app!),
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
      home: DefaultTextStyle(
        style: const TextStyle(fontSize: 16, color: Color(0xFF000000)),
        child: Center(child: SizedBox(width: 300, child: child)),
      ),
    );

TextEditingController _controller(String text) {
  final controller = TextEditingController(text: text);
  addTearDown(controller.dispose);
  return controller;
}

// Marks the word at [at]. On iOS a hold in a field that hasn't the focus only
// puts the caret there.
Future<void> _markWord(WidgetTester tester, Offset at) async {
  if (defaultTargetPlatform != TargetPlatform.iOS) {
    return tester.longPressAt(at);
  }
  await tester.tapAt(at);
  await tester.pump(const Duration(milliseconds: 50));
  await tester.tapAt(at);
}

void main() {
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

  group('builder', () {
    testWidgets('gets the field\'s states, lengths and texts', (tester) async {
      late RawTextFieldDetails details;
      Widget field({
        String? errorText,
        bool isError = false,
        bool enabled = true,
      }) => _app(
        RawTextField(
          hintText: 'Name',
          maxLength: 5,
          errorText: errorText,
          isError: isError,
          enabled: enabled,
          builder: (context, field) {
            details = field;
            return field.editableText;
          },
        ),
      );

      await tester.pumpWidget(field());
      expect(details.isEmpty, isTrue);
      expect(details.focused, isFalse);
      expect(details.hovered, isFalse);
      expect(details.enabled, isTrue);
      expect(details.isError, isFalse);
      expect(details.hintText, 'Name');
      expect(details.currentLength, 0);
      expect(details.maxLength, 5);
      expect(details.semanticCounterText, '5 characters remaining');

      await tester.tap(find.byType(EditableText));
      await tester.pump();
      expect(details.focused, isTrue);
      expect(details.states, contains(WidgetState.focused));

      await tester.enterText(find.byType(EditableText), 'ab');
      await tester.pump();
      expect(details.isEmpty, isFalse);
      expect(details.currentLength, 2);
      expect(details.semanticCounterText, '3 characters remaining');

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(
        location: tester.getCenter(find.byType(EditableText)),
      );
      await tester.pump();
      expect(details.hovered, isTrue);

      await tester.pumpWidget(field(errorText: 'Too short'));
      expect(details.isError, isTrue);
      expect(details.errorText, 'Too short');

      await tester.pumpWidget(field(isError: true));
      expect(details.isError, isTrue);
      expect(details.errorText, isNull);

      await tester.pumpWidget(field(enabled: false));
      expect(details.enabled, isFalse);
      expect(details.states, contains(WidgetState.disabled));
    });

    testWidgets('a tap on the frame focuses the field', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _app(
          RawTextField(
            focusNode: focusNode,
            builder: (context, field) => Padding(
              key: const Key('frame'),
              padding: const EdgeInsets.all(20),
              child: field.editableText,
            ),
          ),
        ),
      );
      await tester.tapAt(
        tester.getTopLeft(find.byKey(const Key('frame'))) + const Offset(5, 5),
      );
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);
    });
  });

  group('semantics', () {
    testWidgets('the hint is the name while the field is empty', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(const RawTextField(hintText: 'Search')));
      expect(tester.getSemantics(find.byType(EditableText)).label, 'Search');

      await tester.enterText(find.byType(EditableText), 'cats');
      await tester.pump();
      final node = tester.getSemantics(find.byType(EditableText));
      expect(node.label, isEmpty);
      expect(node.value, 'cats');
      handle.dispose();
    });

    testWidgets(
      'in RawInputDecorator: the label names it, the error is its hint',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _app(
            RawInputDecorator(
              labelText: 'Email',
              errorText: 'Email is required',
              builder: (context, parts) =>
                  Column(children: [?parts.label, parts.control]),
              child: const RawTextField(hintText: 'Enter your email'),
            ),
          ),
        );
        await tester.tap(find.byType(EditableText));
        await tester.pump();
        final node = tester.getSemantics(find.byType(EditableText));
        // As TextField's: the label and the visible hint name it, the error is
        // its hint, and it is invalid.
        expect(node.label, contains('Email'));
        expect(node.label, contains('Enter your email'));
        expect(node.hint, 'Email is required');
        expect(
          node.getSemanticsData().validationResult,
          SemanticsValidationResult.invalid,
        );
        expect(node.getSemanticsData().flagsCollection.isTextField, isTrue);
        handle.dispose();
      },
    );

    testWidgets(
      'maxLength gives the node its lengths; obscured text is hidden',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _app(const RawTextField(maxLength: 8, obscureText: true)),
        );
        await tester.enterText(find.byType(EditableText), 'secret');
        await tester.pump();
        final data = tester
            .getSemantics(find.byType(EditableText))
            .getSemanticsData();
        expect(data.maxValueLength, 8);
        expect(data.currentValueLength, 6);
        expect(data.flagsCollection.isObscured, isTrue);
        expect(data.value, isNot(contains('secret')));
        handle.dispose();
      },
    );
  });

  group('colours', () {
    testWidgets(
      'caret and selection come from DefaultSelectionStyle, the error caret from cursorErrorColor',
      (tester) async {
        Widget field({String? errorText}) => _app(
          DefaultSelectionStyle(
            cursorColor: const Color(0xFF0000FF),
            selectionColor: const Color(0x330000FF),
            child: RawTextField(
              autofocus: true,
              errorText: errorText,
              cursorErrorColor: const Color(0xFFFF0000),
            ),
          ),
        );
        await tester.pumpWidget(field());
        await tester.pump();
        EditableText editable = tester.widget(find.byType(EditableText));
        expect(editable.cursorColor, const Color(0xFF0000FF));
        expect(editable.selectionColor, const Color(0x330000FF));

        await tester.pumpWidget(field(errorText: 'No'));
        editable = tester.widget(find.byType(EditableText));
        expect(editable.cursorColor, const Color(0xFFFF0000));
      },
    );

    testWidgets('with no selection style the caret takes the text colour', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const RawTextField(
            autofocus: true,
            style: TextStyle(color: Color(0xFF00AA00)),
          ),
        ),
      );
      await tester.pump();
      final EditableText editable = tester.widget(find.byType(EditableText));
      expect(editable.cursorColor, const Color(0xFF00AA00));
      expect(
        editable.selectionColor,
        const Color(0xFF00AA00).withValues(alpha: 0.4),
      );
    });
  });

  group('platform defaults', () {
    testWidgets('handles: a drop on Android, a bar on iOS, none on desktop', (
      tester,
    ) async {
      final android = RawTextSelectionControls.platform(TargetPlatform.android);
      final ios = RawTextSelectionControls.platform(TargetPlatform.iOS);
      final mac = RawTextSelectionControls.platform(TargetPlatform.macOS);
      expect(android.getHandleSize(20), const Size.square(22));
      expect(
        android.getHandleAnchor(TextSelectionHandleType.collapsed, 20),
        const Offset(11, -4),
      );
      expect(ios.getHandleSize(20).height, greaterThan(20));
      expect(mac.getHandleSize(20), Size.zero);
      expect(
        RawTextSelectionControls.platform(TargetPlatform.windows),
        same(mac),
      );
      expect(
        RawTextSelectionControls.platform(TargetPlatform.fuchsia),
        same(android),
      );
    });

    testWidgets('the magnifier shows on Android and iOS only', (tester) async {
      await tester.pumpWidget(_app(const RawTextField()));
      final context = tester.element(find.byType(EditableText));
      final controller = MagnifierController();
      final info = ValueNotifier<MagnifierInfo>(MagnifierInfo.empty);
      addTearDown(info.dispose);
      final Widget? lens = RawTextField.defaultMagnifierConfiguration
          .magnifierBuilder(context, controller, info);
      switch (defaultTargetPlatform) {
        case TargetPlatform.android || TargetPlatform.iOS:
          expect(lens, isA<RawTextMagnifier>());
        case _:
          expect(lens, isNull);
      }
      expect(
        RawTextField
            .defaultMagnifierConfiguration
            .shouldDisplayHandlesInMagnifier,
        defaultTargetPlatform == TargetPlatform.iOS,
      );
    }, variant: TargetPlatformVariant.all());

    testWidgets(
      'spell check: Apple styles on iOS and macOS, Material elsewhere',
      (tester) async {
        const asked = SpellCheckConfiguration();
        final inferred = RawTextField.inferSpellCheckConfiguration(asked);
        final apple =
            defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS;
        expect(
          inferred.misspelledTextStyle,
          apple
              ? RawTextField.cupertinoMisspelledTextStyle
              : RawTextField.materialMisspelledTextStyle,
        );
        expect(
          inferred.misspelledSelectionColor,
          apple ? RawTextField.misspelledSelectionColor : null,
        );
        expect(inferred.spellCheckSuggestionsToolbarBuilder, isNotNull);
        expect(
          RawTextField.inferSpellCheckConfiguration(null),
          const SpellCheckConfiguration.disabled(),
        );
      },
      variant: TargetPlatformVariant.all(),
    );

    testWidgets('the menu stands as a bar on phones and a list on desktops', (
      tester,
    ) async {
      RawTextSelectionMenuLayout? layout;
      await tester.pumpWidget(
        _app(
          RawTextField(
            controller: _controller('hello world'),
            contextMenuBuilder: (context, editable) =>
                RawTextSelectionMenu.editable(
                  context,
                  editable,
                  builder: (context, menu) {
                    layout = menu.layout;
                    return RawTextSelectionMenu.defaultBuilder(context, menu);
                  },
                ),
          ),
        ),
      );
      final isDesktop = switch (defaultTargetPlatform) {
        TargetPlatform.macOS ||
        TargetPlatform.windows ||
        TargetPlatform.linux => true,
        _ => false,
      };
      final at = tester.getCenter(find.byType(EditableText));
      if (isDesktop) {
        final mouse = await tester.startGesture(
          at,
          kind: PointerDeviceKind.mouse,
          buttons: kSecondaryMouseButton,
        );
        await mouse.up();
      } else {
        await tester.longPressAt(at);
        // An iPhone's menu comes at a tap on the caret that the hold put there.
        await tester.pump(const Duration(seconds: 1));
        if (layout == null) await tester.tapAt(at);
      }
      await tester.pumpAndSettle();
      expect(
        layout,
        isDesktop
            ? RawTextSelectionMenuLayout.list
            : RawTextSelectionMenuLayout.bar,
      );
    }, variant: TargetPlatformVariant.all());
  });

  group('the plain bar', () {
    const labels = [
      'Cut',
      'Copy',
      'Paste',
      'Look Up',
      'Search Web',
      'Share...',
    ];

    Future<Finder> open(WidgetTester tester) async {
      await tester.pumpWidget(
        _app(RawTextField(controller: _controller('hello world'))),
      );
      final field = find.byType(EditableText);
      final at = tester.getTopLeft(field) + const Offset(10, 5);
      await tester.tapAt(at);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(at);
      await tester.pumpAndSettle();
      return field;
    }

    List<String> shown() => [
      for (final label in labels)
        if (find.text(label).hitTestable().evaluate().isNotEmpty) label,
    ];

    testWidgets(
      'pages its entries on a narrow phone, a row high above the selection',
      (tester) async {
        final semantics = tester.ensureSemantics();
        tester.view.physicalSize = const Size(320, 220);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final field = await open(tester);
        final next = find.semantics.byLabel('Next page');
        final back = find.semantics.byLabel('Previous page');

        final pages = <List<String>>[];
        while (true) {
          final page = shown();
          expect(page, isNotEmpty);
          pages.add(page);
          final top = tester.getTopLeft(find.text(page.first)).dy;
          for (final label in page) {
            final rect = tester.getRect(find.text(label));
            expect(rect.top, top, reason: label);
            expect(rect.bottom, lessThan(tester.getTopLeft(field).dy));
            expect(rect.right, lessThanOrEqualTo(320));
          }
          expect(back, pages.length == 1 ? findsNothing : findsOne);
          if (next.evaluate().isEmpty) break;
          tester.semantics.tap(next);
          await tester.pumpAndSettle();
        }
        // Every entry on one page, in order, over more than one page.
        expect(pages.length, greaterThan(1));
        expect([for (final page in pages) ...page], labels);

        tester.semantics.tap(back);
        await tester.pumpAndSettle();
        expect(shown(), pages[pages.length - 2]);
        semantics.dispose();
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );

    // A phone's width, iOS's and Android's, and a tablet's: the entries page
    // to fit each, every entry once and in order, a row each page.
    // EditableText's order on Android: Share before Select all.
    const android = ['Cut', 'Copy', 'Paste', 'Share', 'Select all'];
    for (final (platform, width) in const [
      (TargetPlatform.iOS, 320.0),
      (TargetPlatform.iOS, 375.0),
      (TargetPlatform.iOS, 390.0),
      (TargetPlatform.iOS, 430.0),
      (TargetPlatform.iOS, 768.0),
      (TargetPlatform.android, 360.0),
      (TargetPlatform.android, 412.0),
      (TargetPlatform.android, 768.0),
    ]) {
      testWidgets('pages to fit a ${width.round()} wide screen', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        tester.view.physicalSize = Size(width, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final field = await open(tester);
        final words = platform == TargetPlatform.iOS ? labels : android;
        final next = find.semantics.byLabel('Next page');
        final pages = <List<String>>[];
        while (true) {
          // The page's entries as they stand, start to end.
          final page =
              [
                for (final label in words)
                  if (find.text(label).hitTestable().evaluate().isNotEmpty)
                    label,
              ]..sort(
                (a, b) => tester
                    .getTopLeft(find.text(a))
                    .dx
                    .compareTo(tester.getTopLeft(find.text(b)).dx),
              );
          expect(page, isNotEmpty);
          pages.add(page);
          final top = tester.getTopLeft(find.text(page.first)).dy;
          for (final label in page) {
            final rect = tester.getRect(find.text(label));
            expect(rect.top, top, reason: label);
            expect(rect.left, greaterThanOrEqualTo(0), reason: label);
            expect(rect.right, lessThanOrEqualTo(width), reason: label);
            expect(rect.bottom, lessThan(tester.getTopLeft(field).dy));
          }
          if (next.evaluate().isEmpty) break;
          tester.semantics.tap(next);
          await tester.pumpAndSettle();
        }
        expect([for (final page in pages) ...page], words);
        if (width >= 768) expect(pages, hasLength(1));
        semantics.dispose();
      }, variant: TargetPlatformVariant.only(platform));
    }

    testWidgets('shows every entry, and no page buttons, where they fit', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(tester);
      expect(shown(), labels);
      expect(find.semantics.byLabel('Next page'), findsNothing);
      expect(find.semantics.byLabel('Previous page'), findsNothing);
      semantics.dispose();
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('lays its row from the right in a right-to-left language', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          RawTextField(controller: _controller('שלום עולם')),
          locale: const Locale('he'),
          textDirection: TextDirection.rtl,
        ),
      );
      final field = find.byType(EditableText);
      await _markWord(tester, tester.getTopRight(field) + const Offset(-30, 5));
      await tester.pumpAndSettle();
      final words = RawWidgetsLocalizations.forLocale(const Locale('he'));
      // Cut comes first, at the start of the line: the right.
      expect(
        tester.getCenter(find.text(words.cutButtonLabel)).dx,
        greaterThan(tester.getCenter(find.text(words.copyButtonLabel)).dx),
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  });

  testWidgets(
    'the menu speaks the app\'s language',
    (tester) async {
      await tester.pumpWidget(
        _app(
          RawTextField(controller: _controller('Hallo Welt')),
          locale: const Locale('de'),
        ),
      );
      await _markWord(
        tester,
        tester.getTopLeft(find.byType(EditableText)) + const Offset(10, 5),
      );
      await tester.pumpAndSettle();
      expect(find.text('Ausschneiden'), findsOneWidget);
      expect(find.text('Einsetzen'), findsOneWidget);
      // Cupertino's word on iOS, Material's on Android, as TextField says it.
      final ios = defaultTargetPlatform == TargetPlatform.iOS;
      // On any page of the bar.
      expect(
        find.text('Teilen…', skipOffstage: false),
        ios ? findsOneWidget : findsNothing,
      );
      expect(
        find.text('Teilen', skipOffstage: false),
        ios ? findsNothing : findsOneWidget,
      );
    },
    variant: const TargetPlatformVariant(<TargetPlatform>{
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets(
    'the menu\'s words follow the platform: Cupertino\'s on iOS and macOS, '
    'Material\'s elsewhere',
    (tester) async {
      late BuildContext context;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      );
      String label(ContextMenuButtonType type) => RawTextSelectionMenu.labelOf(
        context,
        ContextMenuButtonItem(type: type, onPressed: () {}),
      );
      final apple = switch (defaultTargetPlatform) {
        TargetPlatform.iOS || TargetPlatform.macOS => true,
        _ => false,
      };
      // AdaptiveTextSelectionToolbar.getButtonLabel: CupertinoLocalizations'
      // words on iOS and macOS, MaterialLocalizations' elsewhere.
      expect(label(ContextMenuButtonType.cut), 'Cut');
      expect(label(ContextMenuButtonType.copy), 'Copy');
      expect(label(ContextMenuButtonType.paste), 'Paste');
      expect(
        label(ContextMenuButtonType.selectAll),
        apple ? 'Select All' : 'Select all',
      );
      expect(label(ContextMenuButtonType.lookUp), 'Look Up');
      expect(label(ContextMenuButtonType.searchWeb), 'Search Web');
      expect(label(ContextMenuButtonType.share), apple ? 'Share...' : 'Share');
    },
    variant: TargetPlatformVariant.all(),
  );

  group('RawTextFormField', () {
    testWidgets('the validator\'s error reaches the builder and resets', (
      tester,
    ) async {
      final formKey = GlobalKey<FormState>();
      late RawTextFieldDetails details;
      await tester.pumpWidget(
        _app(
          Form(
            key: formKey,
            child: RawTextFormField(
              initialValue: 'x',
              validator: (value) =>
                  (value ?? '').length < 3 ? 'Too short' : null,
              builder: (context, field) {
                details = field;
                return field.editableText;
              },
            ),
          ),
        ),
      );
      expect(details.errorText, isNull);
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(details.errorText, 'Too short');
      expect(details.isError, isTrue);

      await tester.enterText(find.byType(EditableText), 'long enough');
      expect(formKey.currentState!.validate(), isTrue);
      await tester.pump();
      expect(details.errorText, isNull);

      formKey.currentState!.reset();
      await tester.pump();
      expect(find.text('x'), findsOneWidget);
    });

    testWidgets('forceErrorText shows without validating', (tester) async {
      late RawTextFieldDetails details;
      await tester.pumpWidget(
        _app(
          RawTextFormField(
            forceErrorText: 'Taken',
            builder: (context, field) {
              details = field;
              return field.editableText;
            },
          ),
        ),
      );
      expect(details.errorText, 'Taken');
    });
  });

  group('RawTextFieldHint', () {
    // The distance from the screen's top to a box's alphabetic baseline.
    double baselineOf(WidgetTester tester, RenderBox box) =>
        box.localToGlobal(Offset.zero).dy +
        box.getDryBaseline(box.constraints, TextBaseline.alphabetic)!;

    Widget hinted({
      TextEditingController? controller,
      TextStyle hintStyle = const TextStyle(fontSize: 10, height: 1),
      TextDirection direction = TextDirection.ltr,
    }) => _app(
      Directionality(
        textDirection: direction,
        child: RawTextField(
          controller: controller,
          hintText: 'Hi',
          style: const TextStyle(fontSize: 20, height: 1),
          builder: (context, field) => RawTextFieldHint(
            field: field,
            hint: Text('Hi', style: hintStyle),
          ),
        ),
      ),
    );

    testWidgets(
      'stands the hint on the text\'s baseline, as InputDecorator does',
      (tester) async {
        for (final size in [10.0, 40.0]) {
          await tester.pumpWidget(
            hinted(hintStyle: TextStyle(fontSize: size, height: 1)),
          );
          final hint = tester.renderObject<RenderParagraph>(find.text('Hi'));
          final text = tester.renderObject<RenderEditable>(
            find.byWidgetPredicate(
              (w) => w.runtimeType.toString() == '_Editable',
            ),
          );
          expect(
            baselineOf(tester, hint),
            moreOrLessEquals(baselineOf(tester, text)),
          );
          // The box holds the taller of the two.
          final box = tester.getSize(find.byType(RawTextFieldHint));
          expect(box.height, moreOrLessEquals(size > 20 ? 40 : 20));
        }
      },
    );

    testWidgets('is as high with an empty hint as with words', (tester) async {
      const style = TextStyle(
        fontSize: 15,
        height: 1.6,
        leadingDistribution: TextLeadingDistribution.even,
      );
      for (final lines in [1, 3]) {
        Future<Size> field(String hint) async {
          await tester.pumpWidget(
            _app(
              RawTextField(
                hintText: hint,
                style: style,
                minLines: lines,
                maxLines: lines,
                builder: (context, field) => RawTextFieldHint(
                  field: field,
                  hint: Text(hint, style: style),
                ),
              ),
            ),
          );
          final box = tester.renderObject<RenderBox>(
            find.byType(RawTextFieldHint),
          );
          expect(box.getMaxIntrinsicHeight(300), box.size.height);
          return box.size;
        }

        final named = await field('Hi');
        expect(await field(''), named, reason: '$lines');
      }
    });

    testWidgets('keeps the text its own height at the top of a taller box', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          RawTextField(
            hintText: 'Hi',
            style: const TextStyle(fontSize: 20, height: 1),
            builder: (context, field) => ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 100),
              child: RawTextFieldHint(field: field, hint: const Text('Hi')),
            ),
          ),
        ),
      );
      final box = tester.getRect(find.byType(RawTextFieldHint));
      final text = tester.getRect(find.byType(EditableText));
      expect(box.height, 100);
      expect(text.height, 20);
      expect(text.top, box.top);
    });

    testWidgets('shows the hint while empty, fading it as the text comes', (
      tester,
    ) async {
      final controller = _controller('');
      await tester.pumpWidget(hinted(controller: controller));
      double opacity() => tester
          .widget<AnimatedOpacity>(
            find.ancestor(
              of: find.text('Hi'),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .opacity;
      expect(opacity(), 1);
      controller.text = 'typed';
      await tester.pump();
      expect(opacity(), 0);
      expect(
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).duration,
        const Duration(milliseconds: 20),
      );
    });

    testWidgets('leaves the hint\'s words to the field\'s node', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(hinted());
      expect(find.bySemanticsLabel('Hi'), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(EditableText)),
        matchesSemantics(
          label: 'Hi',
          isTextField: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('stands the hint at the start, and takes no tap on it', (
      tester,
    ) async {
      await tester.pumpWidget(hinted(direction: TextDirection.rtl));
      final box = tester.getRect(find.byType(RawTextFieldHint));
      final hint = tester.getRect(find.text('Hi'));
      expect(hint.right, moreOrLessEquals(box.right));
      final result = HitTestResult();
      tester.binding.hitTestInView(result, hint.center, tester.view.viewId);
      expect(
        result.path.any((entry) => entry.target is RenderParagraph),
        isFalse,
      );
    });
  });

  testWidgets('a tap outside unfocuses on desktop, not on phones', (
    tester,
  ) async {
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RawTextField(focusNode: focusNode, autofocus: true),
            const SizedBox(key: Key('outside'), height: 100, width: 100),
          ],
        ),
      ),
    );
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);
    await tester.tapAt(tester.getCenter(find.byKey(const Key('outside'))));
    await tester.pump();
    final isDesktop = switch (defaultTargetPlatform) {
      TargetPlatform.macOS ||
      TargetPlatform.windows ||
      TargetPlatform.linux => true,
      _ => false,
    };
    expect(focusNode.hasFocus, !isDesktop);
  }, variant: TargetPlatformVariant.all());
}
