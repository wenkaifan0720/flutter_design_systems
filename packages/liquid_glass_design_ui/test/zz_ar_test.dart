import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'roboto.dart';

void main() {
  setUpAll(() async {
    await loadRoboto();
    final loader = FontLoader('Arabic for tests')..addFont(File('../civic_ui/assets/fonts/NotoSansArabic-400.ttf').readAsBytes().then(ByteData.sublistView));
    await loader.load();
  });
  for (final desk in [true, false]) {
    for (final scale in [1.0, 2.0]) {
    testWidgets('pic ${desk ? 'mac' : 'phone'} $scale', (t) async {
      t.view..physicalSize = const Size(700, 900)..devicePixelRatio = 1; addTearDown(t.view.reset);
      Widget parts(String a, String b, String c) => Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
        GlassSegmentedControl<int>(value: 0, onChanged: (_) {}, children: {0: Text(a), 1: Text(b), 2: Text(c)}),
        GlassSegmentedControl<int>(value: 0, tabs: true, onChanged: (_) {}, children: {0: Text(a), 1: Text(b)}),
        GlassButton(onPressed: () {}, child: Text(a)),
        GlassTabBar.strip(tabs: [GlassTab(label: a), GlassTab(label: b)], index: 0, onChanged: (_) {}), SizedBox(width: 300, child: GlassSlideToConfirm(label: a, onConfirm: () async {})),
        GlassButton.plain(onPressed: () {}, child: Text(c)),
        GlassChip(label: Text(a), selected: true, onSelected: (_) {}),
        GlassTag(label: Text(b)),
        GlassMenuPicker<String>(value: b, options: [b, c], onChanged: (_) {}),
        SizedBox(width: 200, child: GlassTextField(hintText: a)),
        GlassBreadcrumb(items: [a, b], onSelected: (_) {}),
        GlassToggleGroup<int>(values: const {0}, onChanged: (_) {}, children: {0: Text(a), 1: Text(b)}),
      ]);
      final key = GlobalKey();
      final page = Directionality(textDirection: TextDirection.rtl, child: Row(children: [Expanded(child: parts('التفاصيل', 'التعليقات', 'عالية')), Expanded(child: parts('Details', 'Comments', 'High'))]));
      await t.pumpWidget(RepaintBoundary(key: key, child: GlassApp(debugShowCheckedModeBanner: false,
        builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: DefaultTextStyle.merge(style: const TextStyle(fontFamily: roboto, fontFamilyFallback: ['Arabic for tests']), child: child!)),
        home: desk ? GlassSizes.desktop(child: page) : page)));
      await t.pumpAndSettle();
      for (final e in find.byType(RichText).evaluate()) { final r = e.renderObject! as RenderParagraph; final up = r.parent; RenderObject? line = up; while (line != null && line.runtimeType.toString() != '_RenderSystemLine') { line = line.parent; if (line is RenderStack) { line = null; } } final box = line as RenderBox?; if (!r.text.toPlainText().startsWith('ا') && !r.text.toPlainText().startsWith('ع')) continue;
        debugPrint('W ${r.text.toPlainText()} size ${r.size} at ${r.localToGlobal(Offset.zero).dy} base ${r.getDryBaseline(r.constraints, TextBaseline.alphabetic)} line ${box?.size} at ${box?.localToGlobal(Offset.zero).dy}'); }
      await t.runAsync(() async { final image = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 2); final data = await image.toByteData(format: ui.ImageByteFormat.png); File('/Volumes/Extreme Pro/web_scrape/w2f_local/scratch/looks/clean_lg/interactions/probe_pointer/tmp/ar_${desk ? 'mac' : 'phone'}_${scale.toInt()}.png').writeAsBytesSync(data!.buffer.asUint8List()); });
    });
    }
  }
}
