// The README's and doc/recipes.md's samples are the files in doc_samples/,
// shown as written: each fenced dart block's code is one sample's, and its
// imports are the sample's (the package's own library for the design kit's,
// material_ui for Material's). The analyzer compiles the samples; the tests
// below run the new app and each recipe.
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'doc_samples/new_app/first_screen.dart';
import 'doc_samples/new_app/main.dart';
import 'doc_samples/recipes/app_shell.dart';
import 'doc_samples/recipes/date_field.dart';
import 'doc_samples/recipes/dialog.dart';
import 'doc_samples/recipes/list_row.dart';
import 'doc_samples/recipes/segmented_choice.dart';
import 'doc_samples/recipes/slider.dart';
import 'doc_samples/recipes/switch_row.dart';
import 'doc_samples/recipes/text_field.dart';

// The docs as the package ships them, or as the design kit keeps them.
String _doc(List<String> paths) {
  for (final path in paths) {
    final file = File(path);
    if (file.existsSync()) return file.readAsStringSync();
  }
  throw StateError('none of $paths is here');
}

final _blockPattern = RegExp(r'```dart\n([\s\S]*?)```');
final _importPattern = RegExp(r"^import '([^']+)';$", multiLine: true);

typedef _Code = ({Set<String> imports, String body});

// An import as both sides name it: the package's own library (the design
// kit's files, its package name, or the docs' placeholder), Material, or a
// sample beside it by its file name.
String _importKey(String uri) {
  if (uri.startsWith('package:initial_gen_app/design_kit/') ||
      uri.startsWith('package:ui_core/') ||
      uri.startsWith('package:{{name}}/')) {
    return 'the package';
  }
  if (uri == 'package:flutter/material.dart' ||
      uri == 'package:material_ui/material_ui.dart') {
    return 'material';
  }
  if (!uri.contains(':')) return uri.split('/').last;
  return uri;
}

_Code _split(String code) {
  final imports = {
    for (final m in _importPattern.allMatches(code)) _importKey(m.group(1)!),
  };
  final body = code
      .split('\n')
      .where((line) => !line.startsWith('import ') && !line.startsWith('//'))
      .join('\n')
      .trim();
  return (imports: imports, body: body);
}

// The sample files, each with its imports and code (its header comment
// dropped).
Map<String, _Code> _samples() {
  final dir = Directory('test/doc_samples');
  return {
    for (final file in dir.listSync(recursive: true).whereType<File>())
      if (file.path.endsWith('.dart'))
        file.path.substring(dir.path.length + 1): _split(
          file.readAsStringSync(),
        ),
  };
}

Widget _host(Widget home) => WidgetsApp(
  color: const Color(0xFF2563EB),
  textStyle: const TextStyle(fontSize: 16, color: Color(0xFF0F172A)),
  localizationsDelegates: const [
    RawWidgetsLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ],
  pageRouteBuilder: <T>(settings, builder) => RawPageRoute<T>(
    settings: settings,
    transitionsBuilder: const FadeUpwardsPageTransitionsBuilder(),
    builder: builder,
  ),
  home: home,
);

void main() {
  final docs = {
    'README.md': _doc(['README.md', '../package/README.md']),
    'doc/recipes.md': _doc(['doc/recipes.md', '../package/doc/recipes.md']),
  };
  final samples = _samples();

  test('every dart block in the docs is a sample, with its imports', () {
    final shown = <String>{};
    final faults = <String>[];
    for (final MapEntry(key: doc, value: text) in docs.entries) {
      for (final block in _blockPattern.allMatches(text)) {
        final code = _split(block.group(1)!);
        // The import line alone, as the README shows it at the top.
        if (code.body.isEmpty) continue;
        final match = samples.entries
            .where((s) => s.value.body == code.body)
            .firstOrNull;
        final head = code.body.split('\n').first;
        if (match == null) {
          faults.add('$doc: no sample in test/doc_samples is "$head ..."');
          continue;
        }
        shown.add(match.key);
        final missing = match.value.imports.difference(code.imports);
        final extra = code.imports.difference(match.value.imports);
        if (missing.isNotEmpty || extra.isNotEmpty) {
          faults.add(
            '$doc: "$head ..." (${match.key}) imports '
            '${code.imports}, the sample ${match.value.imports}',
          );
        }
      }
    }
    for (final name in samples.keys) {
      if (!shown.contains(name)) faults.add('$name is in no doc');
    }
    expect(faults, isEmpty, reason: faults.join('\n'));
  });

  testWidgets('the new app opens a note and comes back', (tester) async {
    await tester.pumpWidget(const NotesApp());
    expect(find.text('Open note'), findsOneWidget);
    await tester.tap(find.text('Open note'));
    await tester.pumpAndSettle();
    expect(find.text('A note'), findsOneWidget);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('A note'), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('the text field takes a tap on its label and typing', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _host(
        Padding(
          padding: const EdgeInsets.all(16),
          child: Align(
            alignment: Alignment.topCenter,
            child: NotesTextField(
              label: 'Title',
              helper: 'Shown on the card',
              controller: controller,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Title'));
    await tester.pump();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isTrue,
    );
    await tester.enterText(find.byType(EditableText), 'Groceries');
    expect(controller.text, 'Groceries');
  });

  testWidgets('the date field picks a day from its month', (tester) async {
    DateTime? picked;
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, setState) => Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 320,
              child: NotesDateField(
                label: 'Due',
                value: picked,
                firstDate: DateTime(2026),
                lastDate: DateTime(2027),
                onChanged: (day) => setState(() => picked = day),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('▾'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15').first);
    await tester.pumpAndSettle();
    expect(picked?.day, 15);
    expect(find.byType(NotesMonth), findsNothing);
  });

  testWidgets('the switch row flips from anywhere on it', (tester) async {
    var on = false;
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, setState) => Align(
            alignment: Alignment.topCenter,
            child: NotesSwitchRow(
              label: 'Sync',
              value: on,
              onChanged: (next) => setState(() => on = next),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Sync'));
    await tester.pumpAndSettle();
    expect(on, isTrue);
  });

  testWidgets('the slider follows a drag along its track', (tester) async {
    var value = 0.0;
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, setState) => Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 220,
              child: NotesSlider(
                label: 'Volume',
                value: value,
                onChanged: (next) => setState(() => value = next),
              ),
            ),
          ),
        ),
      ),
    );
    final track = tester.getRect(find.byType(NotesSlider));
    await tester.dragFrom(
      track.centerLeft + const Offset(10, 0),
      const Offset(100, 0),
    );
    await tester.pumpAndSettle();
    expect(value, closeTo(0.5, 0.01));
  });

  testWidgets('the slider grabs at its thumb, takes a click on its track and '
      'holds grabbing for the whole drag, as RawRangeSlider', (tester) async {
    var value = 0.0;
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, setState) => Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 220,
              child: NotesSlider(
                label: 'Volume',
                value: value,
                onChanged: (next) => setState(() => value = next),
              ),
            ),
          ),
        ),
      ),
    );
    MouseCursor? cursor() =>
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
    final track = tester.getRect(find.byType(NotesSlider));
    final thumb = track.centerLeft + const Offset(10, 0);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: track.center);
    addTearDown(mouse.removePointer);
    await tester.pump();
    expect(cursor(), SystemMouseCursors.click);
    await mouse.moveTo(thumb);
    await tester.pump();
    expect(cursor(), SystemMouseCursors.grab);
    await mouse.down(thumb);
    await tester.pump();
    // The drag starts; then a quick hand: each move takes the pointer past
    // the thumb before the frame brings the thumb under it.
    await mouse.moveBy(const Offset(4, 0));
    await tester.pump();
    final read = <MouseCursor?>[];
    for (var i = 0; i < 6; i++) {
      await mouse.moveBy(const Offset(30, 0));
      read.add(cursor());
      await tester.pump(const Duration(milliseconds: 16));
      read.add(cursor());
    }
    await mouse.up();
    await tester.pumpAndSettle();
    expect(read, everyElement(SystemMouseCursors.grabbing));
    expect(value, greaterThan(0.5));
  });

  testWidgets('the segmented choice takes a press on another segment', (
    tester,
  ) async {
    var view = 'Day';
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, setState) => Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 300,
              child: NotesViewChoice(
                value: view,
                onChanged: (next) => setState(() => view = next),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Week'));
    await tester.pumpAndSettle();
    expect(view, 'Week');
    // Even shares of the row.
    expect(
      tester.getSize(find.text('Day')).width,
      lessThan(tester.getSize(find.byType(NotesViewChoice)).width / 3),
    );
  });

  testWidgets('the list row is one press', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        Align(
          alignment: Alignment.topCenter,
          child: NotesListRow(
            title: 'Groceries',
            subtitle: 'Milk, eggs',
            onTap: () => taps++,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Milk, eggs'));
    expect(taps, 1);
  });

  testWidgets('the dialog answers with the action pressed', (tester) async {
    bool? answer;
    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) => Center(
            child: GestureDetector(
              onTap: () async => answer = await confirmDiscard(context),
              child: const Text('Close note'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Close note'));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(answer, isTrue);
    expect(find.text('Discard changes?'), findsNothing);
  });

  testWidgets('the app shell moves between its destinations', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _host(
        NotesShell(
          branches: [
            (context) => const Center(child: Text('All notes')),
            (context) => const Center(child: Text('Find a note')),
          ],
        ),
      ),
    );
    expect(find.text('All notes'), findsOneWidget);
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    expect(find.text('Find a note'), findsOneWidget);
  });
}
