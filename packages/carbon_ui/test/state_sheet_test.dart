// The state sheet: each M1 control in each state it has (rest, hover, the
// keyboard's focus, press, selected, selected with focus, off, wrong), put
// there by real input and saved cell by cell as PNGs at a ratio of 2, by
// day and by night, with Signal's error beside its primary key. Runs only
// when CARBON_STATE_SHEET names the folder to write to.
@Tags(['review'])
library;

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_parts.dart';

// ignore: avoid_relative_lib_imports
import '../example/lib/presets/carbon_presets.dart';

final String? _out = Platform.environment['CARBON_STATE_SHEET'];

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/') ? family : carbonRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

enum _S { rest, hover, focus, press, selected, selectedFocus, off, wrong }

void _none() {}

// A control for a state: null where the control has no such state.
typedef _Make = Widget? Function(_S s);

final Map<String, _Make> _rows = {
  'Button': (s) => switch (s) {
    _S.selected || _S.selectedFocus || _S.wrong => null,
    _ => CarbonButton(
      onPressed: s == _S.off ? null : _none,
      child: const Text('Cancel'),
    ),
  },
  'Primary': (s) => switch (s) {
    _S.selected || _S.selectedFocus || _S.wrong => null,
    _ => CarbonButton.primary(
      onPressed: s == _S.off ? null : _none,
      child: const Text('Save book'),
    ),
  },
  'Danger': (s) => switch (s) {
    _S.selected || _S.selectedFocus || _S.wrong => null,
    _ => CarbonButton.primary(
      isDestructiveAction: true,
      onPressed: s == _S.off ? null : _none,
      icon: const CarbonIcon(CarbonIcons.trashCan),
      child: const Text('Remove'),
    ),
  },
  'Icon button': (s) => switch (s) {
    _S.wrong => null,
    _ => CarbonIconButton(
      icon: const CarbonIcon(CarbonIcons.star),
      semanticLabel: 'Star',
      selected: s == _S.selected || s == _S.selectedFocus ? true : null,
      onPressed: s == _S.off ? null : _none,
    ),
  },
  'Text field': (s) => switch (s) {
    _S.selected || _S.selectedFocus => null,
    _ => SizedBox(
      width: 220,
      child: CarbonTextField(
        labelText: 'Title',
        hintText: 'e.g. Middlemarch',
        enabled: s != _S.off,
        errorText: s == _S.wrong ? 'Give the book a title' : null,
      ),
    ),
  },
  'Select': (s) => switch (s) {
    _S.selected || _S.selectedFocus => null,
    _ => SizedBox(
      width: 220,
      child: CarbonSelect<String>(
        labelText: 'Shelf',
        items: const [
          CarbonSelectItem(value: 'k', label: 'Kitchen'),
          CarbonSelectItem(value: 'b', label: 'Bedroom'),
        ],
        value: 'k',
        errorText: s == _S.wrong ? 'Pick a shelf' : null,
        onChanged: s == _S.off ? null : (_) {},
      ),
    ),
  },
  'Checkbox': (s) => CarbonCheckbox(
    value: s == _S.selected || s == _S.selectedFocus,
    isError: s == _S.wrong,
    semanticLabel: 'Read',
    onChanged: s == _S.off ? null : (_) {},
  ),
  'Radio': (s) => switch (s) {
    _S.wrong => null,
    _ => CarbonRadioGroup<String>(
      options: const ['Paper'],
      groupValue: s == _S.selected || s == _S.selectedFocus ? 'Paper' : null,
      labelOf: (v) => v,
      semanticLabel: 'Format',
      onChanged: s == _S.off ? null : (_) {},
    ),
  },
  'Switch': (s) => switch (s) {
    _S.wrong => null,
    _ => CarbonSwitch(
      value: s == _S.selected || s == _S.selectedFocus,
      semanticLabel: 'Reminder',
      onChanged: s == _S.off ? null : (_) {},
    ),
  },
  'Chip': (s) => switch (s) {
    _S.wrong => null,
    _ => CarbonChip(
      label: const Text('Reading'),
      selected: s == _S.selected || s == _S.selectedFocus,
      onSelected: s == _S.off ? null : (_) {},
    ),
  },
  'Segments': (s) => switch (s) {
    _S.wrong || _S.off => null,
    _ => SizedBox(
      width: 220,
      child: CarbonSegmentedButton<String>(
        semanticLabel: 'Theme',
        segments: const [
          CarbonSegment(value: 'day', label: 'Day'),
          CarbonSegment(value: 'night', label: 'Night'),
        ],
        selected: {s == _S.selected || s == _S.selectedFocus ? 'day' : 'night'},
        onSelectionChanged: (_) {},
      ),
    ),
  },
  'List row': (s) => switch (s) {
    _S.wrong => null,
    _ => SizedBox(
      width: 260,
      child: CarbonListTile(
        leading: const CarbonIcon(CarbonIcons.book),
        title: const Text('The Salt Orchard'),
        subtitle: const Text('Mira Okafor'),
        selected: s == _S.selected || s == _S.selectedFocus,
        onTap: s == _S.off ? null : _none,
      ),
    ),
  },
  'Card': (s) => switch (s) {
    _S.wrong || _S.selected || _S.selectedFocus || _S.off => null,
    _ => const SizedBox(
      width: 220,
      child: CarbonCard(
        onTap: _none,
        semanticLabel: 'Book',
        child: Text('Winter Kitchen'),
      ),
    ),
  },
};

Future<void> _shoot(
  WidgetTester tester,
  Widget control,
  _S s,
  CarbonThemeData theme,
  Brightness b,
  String file, {
  Size cell = const Size(300, 120),
}) async {
  tester.view.physicalSize = cell * 2;
  tester.view.devicePixelRatio = 2;
  final key = GlobalKey();
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: CarbonHost(
        brightness: b,
        theme: b == Brightness.light ? theme : null,
        darkTheme: b == Brightness.dark ? theme : null,
        child: Builder(
          builder: (context) => RepaintBoundary(
            key: key,
            child: ColoredBox(
              color: CarbonTheme.of(context).colors.background,
              child: Center(child: control),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final at = tester.getCenter(find.byWidget(control));
  TestGesture? mouse;
  if (s == _S.hover) {
    mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: at);
    await tester.pumpAndSettle();
  }
  if (s == _S.focus || s == _S.selectedFocus) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
  }
  TestGesture? finger;
  if (s == _S.press) {
    finger = await tester.startGesture(at, kind: PointerDeviceKind.mouse);
    // One frame to start the face's move to its pressed tone, one to end it.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }
  final box = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = (await tester.runAsync(() => box.toImage(pixelRatio: 2)))!;
  final png = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.png),
  ))!;
  image.dispose();
  File(file)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(png.buffer.asUint8List());
  if (finger != null) {
    await finger.cancel();
  }
  if (mouse != null) await mouse.removePointer();
  await tester.pumpWidget(const SizedBox());
  await tester.pumpAndSettle();
}

void main() {
  final out = _out;
  if (out == null || out.isEmpty) return;
  setUpAll(_loadFonts);
  for (final b in Brightness.values) {
    final night = b == Brightness.dark;
    for (final MapEntry(key: name, value: make) in _rows.entries) {
      testWidgets('${night ? 'night' : 'day'}: $name in every state', (
        tester,
      ) async {
        addTearDown(tester.view.reset);
        final theme = night ? CarbonThemeData.dark() : CarbonThemeData.light();
        for (final s in _S.values) {
          final control = make(s);
          if (control == null) continue;
          await _shoot(
            tester,
            control,
            s,
            theme,
            b,
            '$out/${night ? 'night' : 'day'}/${name.replaceAll(' ', '_')}__${s.name}.png',
          );
        }
      });
    }
    // Each theme pair: its error beside its primary key.
    for (final preset in ['white', 'g10']) {
      testWidgets('${night ? 'night' : 'day'}: $preset error beside primary', (
        tester,
      ) async {
        addTearDown(tester.view.reset);
        final theme = carbonPresets.firstWhere((p) => p.id == preset).theme(b);
        await _shoot(
          tester,
          const SizedBox(
            width: 280,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CarbonTextField(
                  labelText: 'Pages',
                  errorText: 'A number above 0',
                ),
                SizedBox(height: 8),
                CarbonButton.primary(
                  onPressed: _none,
                  child: Text('Save book'),
                ),
              ],
            ),
          ),
          _S.rest,
          theme,
          b,
          '$out/${night ? 'night' : 'day'}/preset_${preset}__errorPrimary.png',
          cell: const Size(320, 220),
        );
      });
    }
  }
}
