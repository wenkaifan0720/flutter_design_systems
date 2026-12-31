import 'dart:async';

// Flutter 3.47's widgets don't pass it on yet.
// ignore: unnecessary_import
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// What moves without an end moves only while it is drawn. Out of sight it asks for no frames, so that a page can rest (on the web glass is
// compiled ahead only then), and it comes back where the clock has it.
void main() {
  Future<void> show(WidgetTester t, Widget child) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 800);
    addTearDown(t.view.reset);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(GlassApp(home: GlassScope(child: child)));
    await t.pump(const Duration(seconds: 1));
  }

  // The frames it asks for in a second, once two of the longest steps there are have gone by, a caret's of half a second.
  Future<int> frames(WidgetTester t) async {
    var asked = 0;
    for (var i = 0; i < 126; i++) {
      await t.binding.delayed(const Duration(microseconds: 16667));
      if (!t.binding.hasScheduledFrame) continue;
      if (i >= 66) asked++;
      await t.pump();
    }
    return asked;
  }

  // Whether it asks for frames still.
  Future<bool> moves(WidgetTester t) async => await frames(t) > 0;

  testWidgets('a spinner asks for a frame a step, 20 a second', (t) async {
    await show(t, const Center(child: GlassSpinner()));
    expect(await frames(t), inInclusiveRange(19, 21));
  });

  Widget list(ScrollController scroll, Widget first) => ListView(
    controller: scroll,
    // Laid out far down, as a page with an index lays out all of it.
    scrollCacheExtent: const ScrollCacheExtent.pixels(1e6),
    children: [first, const SizedBox(height: 4000)],
  );

  testWidgets(
    'a spinner scrolled away stands still, and turns again back in sight',
    (t) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await show(t, list(scroll, const GlassSpinner()));
      expect(await moves(t), isTrue, reason: 'it turns where it shows');
      scroll.jumpTo(3000);
      expect(
        await moves(t),
        isFalse,
        reason: 'out of sight it asks for no frame',
      );
      scroll.jumpTo(0);
      await t.pump();
      expect(await moves(t), isTrue, reason: 'back in sight it turns');
    },
  );

  testWidgets('one inside a repaint boundary comes back turning', (t) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await show(
      t,
      list(
        scroll,
        const RepaintBoundary(
          child: SizedBox(height: 100, child: Center(child: GlassSpinner())),
        ),
      ),
    );
    scroll.jumpTo(3000);
    expect(await moves(t), isFalse);
    scroll.jumpTo(0);
    await t.pump();
    expect(await moves(t), isTrue);
  });

  testWidgets('under Offstage it stands still, and turns once shown', (
    t,
  ) async {
    final off = ValueNotifier(true);
    addTearDown(off.dispose);
    await show(
      t,
      ValueListenableBuilder<bool>(
        valueListenable: off,
        builder: (context, offstage, _) =>
            Offstage(offstage: offstage, child: const GlassSpinner()),
      ),
    );
    expect(await moves(t), isFalse);
    off.value = false;
    await t.pump();
    expect(await moves(t), isTrue);
  });

  testWidgets('in a tab kept alive it stands still while another tab shows', (
    t,
  ) async {
    final pages = PageController();
    addTearDown(pages.dispose);
    await show(
      t,
      PageView(
        controller: pages,
        children: const [
          _Kept(child: Center(child: GlassSpinner())),
          Center(child: Text('Two')),
        ],
      ),
    );
    expect(await moves(t), isTrue);
    pages.jumpToPage(1);
    await t.pump();
    expect(find.byType(GlassSpinner, skipOffstage: false), findsOneWidget);
    expect(await moves(t), isFalse);
    pages.jumpToPage(0);
    await t.pump();
    expect(await moves(t), isTrue);
  });

  testWidgets('on a page under another it stands still until that page goes', (
    t,
  ) async {
    await show(t, const Center(child: GlassSpinner()));
    expect(await moves(t), isTrue);
    final navigator = t.state<NavigatorState>(find.byType(Navigator));
    unawaited(
      navigator.push(
        PageRouteBuilder<void>(
          pageBuilder: (context, _, _) =>
              const ColoredBox(color: Color(0xFFFFFFFF)),
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
        ),
      ),
    );
    await t.pump();
    await t.pump();
    expect(await moves(t), isFalse);
    navigator.pop();
    await t.pump();
    expect(await moves(t), isTrue);
  });

  testWidgets(
    'a code field\'s caret blinks while it shows and stands still scrolled away',
    (t) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await show(
        t,
        list(
          scroll,
          const SizedBox(width: 400, child: GlassOtpField(autofocus: true)),
        ),
      );
      expect(await moves(t), isTrue, reason: 'it blinks');
      scroll.jumpTo(3000);
      expect(await moves(t), isFalse);
    },
  );

  testWidgets(
    'with Reduce Motion a spinner turns as Apple\'s does, and a caret stays on',
    (t) async {
      await show(
        t,
        const RawMotionScope(
          mode: RawMotionMode.reduced,
          child: Center(child: GlassSpinner()),
        ),
      );
      expect(await moves(t), isTrue);
      await show(
        t,
        const RawMotionScope(
          mode: RawMotionMode.reduced,
          child: Center(
            child: SizedBox(width: 400, child: GlassOtpField(autofocus: true)),
          ),
        ),
      );
      expect(await moves(t), isFalse);
    },
  );
}

class _Kept extends StatefulWidget {
  const _Kept({required this.child});

  final Widget child;

  @override
  State<_Kept> createState() => _KeptState();
}

class _KeptState extends State<_Kept> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
