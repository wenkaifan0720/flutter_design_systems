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
  ]) {
    for (final page in pages) {
      testWidgets('${name} ${page}', (t) async {
        t.view..physicalSize = size..devicePixelRatio = 1..padding = FakeViewPadding(top: pad.top, bottom: pad.bottom)..viewPadding = FakeViewPadding(top: pad.top, bottom: pad.bottom);
        addTearDown(t.view.reset);
        final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?page=${page}&theme=light'));
        final repository = launch.createRepository()..latency = Duration.zero;
        await t.pumpWidget(GlassSettings(glass: true, child: RawPlatformScope(platform: platform, child: StintLiquidGlassDesign(launch: launch, repository: repository))));
        for (var i = 0; i < 40; i++) { await t.pump(const Duration(milliseconds: 50)); }
        final rows = <String>[]; var near = 0, over = 0; final had = <String, int>{};
        const step = 2;
        for (var y = 1.0; y < size.height; y += step) {
          final row = StringBuffer();
          for (var x = 1.0; x < size.width; x += step) {
            final hit = HitTestResult(); WidgetsBinding.instance.hitTestInView(hit, Offset(x, y), t.view.viewId);
            final beside = hit.path.any((e) => e.runtimeType.toString() == '_Beside');
            RenderObject? found; for (final e in hit.path) { final o = e.target; if (o is RenderMouseRegion && o.cursor != MouseCursor.defer && o.cursor != SystemMouseCursors.basic) { found = o; break; } }
            if (!beside) { row.write('.'); continue; }
            near++; row.write(found == null ? 'n' : 'r');
            if (found != null) { over++; final words = <String>[]; void walk(RenderObject o) { if (o is RenderParagraph) words.add(o.text.toPlainText()); o.visitChildren(walk); } walk(found); had.update(words.join(' ').replaceAll('\n', ' '), (n) => n + 1, ifAbsent: () => 1); }
          }
          rows.add(row.toString()); }
        File('/Volumes/Extreme Pro/web_scrape/w2f_local/scratch/looks/clean_lg/interactions/probe_pointer/dead/near_${name}_${page.replaceAll(RegExp('[^a-z]'), '_')}.txt').writeAsStringSync(rows.join('\n'));
        debugPrint('NEAR ${name} ${page} near $near over $over $had');
        await t.runAsync(() async { final image = await captureImage(find.byType(StintLiquidGlassDesign).evaluate().single); final data = await image.toByteData(format: ui.ImageByteFormat.png); File('/Volumes/Extreme Pro/web_scrape/w2f_local/scratch/looks/clean_lg/interactions/probe_pointer/dead/near_${name}_${page.replaceAll(RegExp('[^a-z]'), '_')}.png').writeAsBytesSync(data!.buffer.asUint8List()); });
        await t.pumpWidget(const SizedBox()); await t.pump(const Duration(seconds: 2));
      });
    }
  }
}
