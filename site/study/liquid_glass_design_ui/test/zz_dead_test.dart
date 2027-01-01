import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart' show GlassSettings;
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'support/stint.dart';

void main() {
  setUpAll(loadFaces);
  final pages = ['today', 'tasks', 'detail', 'time', 'project', 'chat&id=quill', 'settings'];
  for (final (name, size, pad, platform) in [
    ('phone', const Size(402, 874), const EdgeInsets.only(top: 62, bottom: 34), TargetPlatform.iOS),
    ('pad', const Size(1180, 820), const EdgeInsets.only(top: 24, bottom: 20), TargetPlatform.iOS),
    ('mac', const Size(1280, 900), EdgeInsets.zero, TargetPlatform.macOS),
  ]) {
    for (final page in pages) {
      testWidgets('${name} ${page}', (t) async {
        t.view..physicalSize = size..devicePixelRatio = 1..padding = FakeViewPadding(top: pad.top, bottom: pad.bottom)..viewPadding = FakeViewPadding(top: pad.top, bottom: pad.bottom);
        addTearDown(t.view.reset);
        final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?page=${page}&theme=light'));
        final repository = launch.createRepository()..latency = Duration.zero;
        await t.pumpWidget(GlassSettings(glass: true, child: RawPlatformScope(platform: platform, child: StintLiquidGlassDesign(launch: launch, repository: repository))));
        for (var i = 0; i < 40; i++) { await t.pump(const Duration(milliseconds: 50)); }
        // What takes a click there: the innermost region that shows the hand or the beam.
        final ids = <RenderObject, int>{}, list = <Map<String, Object?>>[];
        final rows = <String>[];
        const step = 2;
        for (var y = 1.0; y < size.height; y += step) {
          final row = StringBuffer();
          for (var x = 1.0; x < size.width; x += step) {
            final hit = HitTestResult(); WidgetsBinding.instance.hitTestInView(hit, Offset(x, y), t.view.viewId);
            RenderObject? found; for (final e in hit.path) { final o = e.target; if (o is RenderMouseRegion && o.cursor != MouseCursor.defer && o.cursor != SystemMouseCursors.basic) { found = o; break; } }
            if (found == null) { row.write(' .'); continue; }
            final id = ids.putIfAbsent(found, () {
              final box = found! as RenderBox, r = MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size); final words = <String>[];
              void walk(RenderObject o) { if (o is RenderParagraph) { words.add(o.text.toPlainText()); } o.visitChildren(walk); }
              walk(found); String said = ''; RenderObject? up = found; for (var i = 0; i < 14 && up != null && said.isEmpty; i++) { final s = up.debugSemantics; if (s != null && s.label.isNotEmpty) said = s.label; up = up.parent; }
              list.add({'id': list.length, 'box': [r.left, r.top, r.right, r.bottom].map((v) => (v * 10).round() / 10).toList(), 'words': words.join(' ').replaceAll('\n', ' '), 'said': said.replaceAll('\n', ' '), 'cursor': (found as RenderMouseRegion).cursor.toString()});
              return list.length - 1; });
            row.write(id.toRadixString(36).padLeft(2)); }
          rows.add(row.toString()); }
        File('/Volumes/Extreme Pro/web_scrape/w2f_local/scratch/looks/clean_lg/interactions/probe_pointer/dead/${name}_${page.replaceAll(RegExp('[^a-z]'), '_')}.json').writeAsStringSync(jsonEncode({'step': step, 'things': list, 'rows': rows}));
        await t.runAsync(() async { final image = await captureImage(find.byType(StintLiquidGlassDesign).evaluate().single); final data = await image.toByteData(format: ui.ImageByteFormat.png); File('/Volumes/Extreme Pro/web_scrape/w2f_local/scratch/looks/clean_lg/interactions/probe_pointer/dead/${name}_${page.replaceAll(RegExp('[^a-z]'), '_')}.png').writeAsBytesSync(data!.buffer.asUint8List()); });
        debugPrint('${name} ${page} ${list.length}');
        await t.pumpWidget(const SizedBox()); await t.pump(const Duration(seconds: 2));
      });
    }
  }
}
