// The small parts as Polariscope draws them, and how they move.
@Tags(['alone'])
library;

import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/src/material/program.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/small_parts.dart';

const _style = TextStyle(fontSize: 16, height: 1.5);

Widget _app(Widget child, {double scale = 1}) => PolariscopeApp(
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: Align(alignment: Alignment.topLeft, child: child),
    ),
  ),
);

void main() {
  // The colours are a shader's: without it nothing is lit and nothing turns.
  setUpAll(() async {
    programAsset = 'shaders/polariscope.frag';
    await warmUpPolariscope();
    expect(PolariscopeMaterial.isLoaded, isTrue);
  });
  testSmallParts(
    SmallParts(
      app: (child, {required brightness, required locale}) => PolariscopeApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) => PolariscopeSwap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          PolariscopeAnimatedRows(items: items, itemBuilder: builder),
      counter: (value) => PolariscopeCounter(value: value),
      arrivingText: (text, done) => PolariscopeArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => PolariscopeFollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => PolariscopeFollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      followEndInset: (controller, alignment, inset, child) =>
          PolariscopeFollowEnd(
            controller: controller,
            alignment: alignment,
            style: PolariscopeStyle.from(padding: inset),
            child: child,
          ),
      workMark: (state, size) => PolariscopeWorkMark(state: state, size: size),
      codeBlock: (lines, label) =>
          PolariscopeCodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => PolariscopeSoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: PolariscopeSoundBars.recording,
      timeline: (entries) => PolariscopeTimeline(
        entries: [
          for (final (title, mark) in entries)
            PolariscopeTimelineEntry(title: title, mark: mark),
        ],
      ),
      surfaces: {
        'card': (child) => PolariscopeCard(child: child),
        'panel': (child) => PolariscopeListGroup(children: [child]),
        'list row': (child) => PolariscopeListTile(title: child),
      },
      textField: () => PolariscopeTextField(onChanged: (_) {}),
    ),
    loadFonts: polariscopeLoadFonts,
  );

  testWidgets('a line as wide as the page keeps its start', (tester) async {
    Widget swap(String word) => _app(
      SizedBox(
        width: 600,
        child: PolariscopeSwap<String>(
          value: word,
          builder: (context, word) =>
              SizedBox(width: 600, child: Text(word, style: _style)),
        ),
      ),
    );
    await tester.pumpWidget(swap('Keep'));
    await tester.pumpAndSettle();
    final start = tester.getTopLeft(find.text('Keep')).dx;
    await tester.pumpWidget(swap('Kept'));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      for (final word in ['Keep', 'Kept']) {
        for (final e in find.text(word).evaluate()) {
          final box = e.renderObject! as RenderBox;
          expect(
            box.localToGlobal(Offset.zero).dx,
            moreOrLessEquals(start, epsilon: .5),
          );
        }
      }
    }
    await tester.pumpAndSettle();
  });

  testWidgets("the theme's slots reach the small parts", (tester) async {
    const pace = RawMotion.spring(dampingRatio: 1, stiffness: 77);
    const mine = RawMotion.spring(dampingRatio: 1, stiffness: 88);
    const ink = Color(0xFF12AB34), pale = Color(0xFFAB1234);
    const moved = PolariscopeStyle(motion: pace);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget app(PolariscopeStyle? own) => PolariscopeApp(
      theme: PolariscopeThemeData.light().copyWith(
        animatedRowsStyle: moved,
        arrivingTextStyle: moved,
        followEndStyle: moved,
        swapStyle: moved,
        workMarkStyle: moved,
        counterStyle: moved,
        codeBlockStyle: const PolariscopeStyle(
          textStyle: WidgetStatePropertyAll(TextStyle(color: pale)),
        ),
        soundBarsStyle: const PolariscopeStyle(
          backgroundColor: WidgetStatePropertyAll(ink),
          sideColor: WidgetStatePropertyAll(pale),
        ),
      ),
      home: SingleChildScrollView(
        child: Column(
          children: [
            PolariscopeSwap<int>(
              value: 1,
              style: own,
              builder: (context, value) => const SizedBox(),
            ),
            PolariscopeAnimatedRows<int>(
              items: const [1],
              style: own,
              itemBuilder: (context, item) => const SizedBox(),
            ),
            PolariscopeArrivingText('a', done: true, style: own),
            PolariscopeCounter(value: 1, style: own),
            SizedBox(
              height: 40,
              child: PolariscopeFollowEnd(
                controller: scroll,
                style: own,
                child: ListView(controller: scroll),
              ),
            ),
            PolariscopeWorkMark(state: RawWorkState.working, style: own),
            PolariscopeCodeBlock('let a = 1;'),
            const PolariscopeSoundBars(
              levels: [.4, .8],
              position: Duration(seconds: 1),
              duration: Duration(seconds: 2),
            ),
          ],
        ),
      ),
    );
    for (final (own, want) in [
      (null, pace),
      (const PolariscopeStyle(motion: mine), mine),
    ]) {
      await tester.pumpWidget(app(own));
      await tester.pump();
      T part<T extends Widget>() =>
          tester.widget<T>(find.byWidgetPredicate((w) => w is T).first);
      expect(part<RawSwap<int>>().motion, want);
      expect(part<RawAnimatedRows<int>>().motion, want);
      expect(part<RawArrivingText>().motion, want);
      expect(part<RawFollowEnd>().motion, want);
      expect(part<RawWorkMark>().motion, want);
      expect(part<RawCounter>().motion, want);
    }
    expect(
      tester.widget<RawCodeBlock>(find.byType(RawCodeBlock)).textStyle.color,
      pale,
    );
    final painted = <int>{};
    expect(
      find.byType(PolariscopeSoundBars),
      paints..everything((method, args) {
        painted.addAll(
          // A look may draw them clearer or paler than given.
          args.whereType<Paint>().map(
            (paint) => paint.color.toARGB32() & 0xFFFFFF,
          ),
        );
        return true;
      }),
    );
    expect(
      painted,
      containsAll([ink.toARGB32() & 0xFFFFFF, pale.toARGB32() & 0xFFFFFF]),
    );
    await tester.pumpWidget(const SizedBox());
  });
}
