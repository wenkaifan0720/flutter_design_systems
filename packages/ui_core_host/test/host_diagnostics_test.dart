// The description every public part of ui_core_host gives of itself in the
// inspector and in a failing test's tree: each field it is built with, a field
// at its default hidden.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_host/ui_core_host.dart';

/// The host's files (ui_core_host's lib).
const Set<String> _hostFiles = {
  'chrome_data.dart',
  'media_slot.dart',
  'preview.dart',
};

// What each part, built with what it requires alone, says of itself.
final Map<String, List<Object>> _expected = {
  'ChromeGroundScope': ['ground: surface'],
  'MediaSlotImage': ['slotId: "hero"'],
  'PreviewFrame': [],
  'PreviewStage': ['has route'],
};

const Widget _box = SizedBox();

final _widgetSupers = RegExp(
  r'\b(StatelessWidget|StatefulWidget|RenderObjectWidget|'
  r'SingleChildRenderObjectWidget|LeafRenderObjectWidget|'
  r'MultiChildRenderObjectWidget|InheritedWidget|InheritedTheme|'
  r'InheritedNotifier|ProxyWidget)\b',
);

/// Every public widget of [_hostFiles] (by file name: the source tree lays
/// them under design_kit/, the package under src/) describes every public
/// field it is built with.
void _describesEveryField() {
  final missing = <String>[];
  var widgets = 0;
  final lib = Directory('lib');
  for (final file in lib.listSync(recursive: true).whereType<File>()) {
    if (!_hostFiles.contains(file.uri.pathSegments.last)) continue;
    final source = file.readAsStringSync();
    for (final m in RegExp(
      r'^(?:abstract |final |base )*class ([A-Z]\w*)[^{]*?'
      r'\b(?:extends|with|implements)\b([^{]*)\{',
      multiLine: true,
    ).allMatches(source)) {
      if (!_widgetSupers.hasMatch(m.group(2)!)) continue;
      final end = source.indexOf('\n}\n', m.end);
      final body = source.substring(m.end, end < 0 ? source.length : end);
      final lines = body.split('\n');
      final fields = <String>[];
      for (var i = 0; i < lines.length; i++) {
        final f = RegExp(r'^  final (.+) (\w+);$').firstMatch(lines[i]);
        if (f == null || f.group(2)!.startsWith('_')) continue;
        if (i > 0 && lines[i - 1].trim().startsWith('@Deprecated')) continue;
        final type = f.group(1)!;
        if (RegExp(r'^(Widget\??|List<Widget>)$').hasMatch(type)) continue;
        fields.add(f.group(2)!);
      }
      if (fields.isEmpty) continue;
      widgets++;
      for (final field in fields) {
        if (!body.contains("'$field'")) missing.add('${m.group(1)}.$field');
      }
    }
  }
  expect(widgets, greaterThan(0));
  expect(missing, isEmpty, reason: 'fields left out of debugFillProperties');
}

void main() {
  test(
    'every public widget describes every public field it is built with',
    _describesEveryField,
  );

  testWidgets('each part, built with what it requires, says so and hides its '
      'defaults', (tester) async {
    final parts = _parts();
    expect(parts.keys, unorderedEquals(_expected.keys));
    for (final MapEntry(key: name, value: part) in parts.entries) {
      expect(_description(part), _expected[name], reason: name);
    }
  });
}

Map<String, Widget> _parts() => {
  'ChromeGroundScope': const ChromeGroundScope(
    ground: ChromeGround.surface,
    child: _box,
  ),
  'MediaSlotImage': const MediaSlotImage(slotId: 'hero', fallback: _box),
  'PreviewFrame': const PreviewFrame(child: _box),
  'PreviewStage': PreviewStage(
    route: (context, page) =>
        PageRouteBuilder<void>(pageBuilder: (_, _, _) => page),
    child: _box,
  ),
};

List<String> _description(Widget part) {
  final builder = DiagnosticPropertiesBuilder();
  part.debugFillProperties(builder);
  return [
    for (final p in builder.properties)
      if (!p.isFiltered(DiagnosticLevel.info)) p.toString(),
  ];
}
