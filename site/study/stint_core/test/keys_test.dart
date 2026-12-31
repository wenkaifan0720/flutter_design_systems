// The keys that work on every page: Command on a Mac, Control elsewhere. What a
// text field has a use for stays the field's.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'support/screen.dart';

void main() {
  testWidgets(
    "Search opens by the platform's key alone",
    (tester) async {
      final host = await _open(tester);
      // On a Mac the system does what Control-K is there for, once the app
      // leaves it alone: it deletes to the end of the line.
      await tester.sendKeyDownEvent(
        stintCommandKey
            ? LogicalKeyboardKey.controlLeft
            : LogicalKeyboardKey.metaLeft,
      );
      expect(await tester.sendKeyDownEvent(LogicalKeyboardKey.keyK), isFalse);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(
        stintCommandKey
            ? LogicalKeyboardKey.controlLeft
            : LogicalKeyboardKey.metaLeft,
      );
      expect(host.searched, 0);
      await shortcut(tester, LogicalKeyboardKey.keyK);
      expect(host.searched, 1);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.windows,
    }),
  );

  testWidgets(
    'Undo takes back what the newest notice offers, while it is there',
    (tester) async {
      final host = await _open(tester, typing: false);
      final undone = <String>[];
      void say(String what, {Object? id, bool way = true}) {
        host.kit.id = id;
        host.say(host.context, what, undo: way ? () => undone.add(what) : null);
      }

      Future<void> undo() async {
        await shortcut(tester, LogicalKeyboardKey.keyZ);
        await tester.pump();
      }

      await undo();
      expect(undone, isEmpty);
      say('one');
      say('two');
      say('three', way: false);
      await undo();
      expect(undone, ['two']);
      expect(host.kit.shown, ['one', 'three']);
      await undo();
      await undo();
      expect(undone, ['two', 'one']);
      // By itself it goes with its way back, and one in its place has its own.
      undone.clear();
      say('four');
      host.kit.close('four');
      await tester.pump();
      say('five', id: #only);
      say('six', id: #only);
      await undo();
      await undo();
      expect(undone, ['six']);
      // Its button leaves nothing for the key.
      undone.clear();
      say('seven');
      host.kit.pressAct('seven');
      await undo();
      expect(undone, ['seven']);
    },
  );

  testWidgets('In a text field the key for Undo stays the field\'s', (
    tester,
  ) async {
    final host = await _open(tester);
    var undone = 0;
    host.say(host.context, 'one', undo: () => undone++);
    await shortcut(tester, LogicalKeyboardKey.keyZ);
    expect(undone, 0);
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pump();
    await shortcut(tester, LogicalKeyboardKey.keyZ);
    expect(undone, 1);
  });
}

/// Opens a page with a field that has the keyboard while [typing].
Future<_HostState> _open(WidgetTester tester, {bool typing = true}) async {
  final model = StintController(StintRepository(clock: () => studyMorning));
  final host = GlobalKey<_HostState>();
  final text = TextEditingController(text: 'One two'), focus = FocusNode();
  addTearDown(text.dispose);
  addTearDown(focus.dispose);
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFFFFFFFF),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      builder: (context, child) => StudioKeys(
        host: host,
        onSearch: () => host.currentState!.searched++,
        child: StudioScope(crew: model.crew, host: host, child: child!),
      ),
      home: _Host(
        key: host,
        model: model,
        child: EditableText(
          controller: text,
          focusNode: focus,
          autofocus: typing,
          style: const TextStyle(fontSize: 14, color: Color(0xFF000000)),
          cursorColor: const Color(0xFF000000),
          backgroundCursorColor: const Color(0xFF000000),
        ),
      ),
    ),
  );
  await tester.pump();
  expect(focus.hasPrimaryFocus, typing);
  return host.currentState!;
}

class _Host extends StatefulWidget {
  const _Host({super.key, required this.model, required this.child});

  final StintController model;
  final Widget child;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> with StudioHost<_Host> {
  var searched = 0;

  @override
  StintController get c => widget.model;

  @override
  final _Kit kit = _Kit();

  @override
  bool get beside => false;

  @override
  Widget? get searchAct => null;

  // The studio's clock runs until then: no timer may outlive the page.
  @override
  void dispose() {
    widget.model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Shows its notices nowhere, but keeps which there are.
class _Kit implements StudioKit {
  final _notices = <String, (Completer<void>, VoidCallback?)>{};

  /// What the next notice has in common with the one it takes the place of.
  Object? id;

  List<String> get shown => _notices.keys.toList();

  void close(String text) => _notices.remove(text)?.$1.complete();

  void pressAct(String text) {
    final act = _notices[text]!.$2!;
    close(text);
    act();
  }

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) {
    final gone = Completer<void>();
    _notices[text] = (gone, act?.$2);
    return StudioNotice(gone.future, () => close(text), id: id);
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
