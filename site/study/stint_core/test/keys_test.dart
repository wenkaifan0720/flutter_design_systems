// The keys that work on every page: Command on a Mac, Control elsewhere. What a
// text field has a use for stays the field's.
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
}

/// Opens a page with a field that has the keyboard.
Future<_HostState> _open(WidgetTester tester) async {
  final model = StintController(StintRepository(clock: () => studyMorning));
  final host = GlobalKey<_HostState>();
  final text = TextEditingController(text: 'One two'), focus = FocusNode();
  addTearDown(model.dispose);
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
          autofocus: true,
          style: const TextStyle(fontSize: 14, color: Color(0xFF000000)),
          cursorColor: const Color(0xFF000000),
          backgroundCursorColor: const Color(0xFF000000),
        ),
      ),
    ),
  );
  await tester.pump();
  expect(focus.hasPrimaryFocus, isTrue);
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
  StudioKit get kit => throw UnimplementedError();

  @override
  bool get beside => false;

  @override
  Widget? get searchAct => null;

  @override
  Widget build(BuildContext context) => widget.child;
}
