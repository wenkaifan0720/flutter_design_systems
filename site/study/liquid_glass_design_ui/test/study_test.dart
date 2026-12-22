import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// The two shared checks that find a part by ui_core's type (parts_test.dart leaves them out), run against the look's own parts: the
// target's GlassGauge and an entry's start on a GlassDatePicker.
void main() {
  final w = StintWords(StintLanguage.en);

  Future<StintSettings> open(WidgetTester tester, String query, {StintRepository? repository}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 900);
    addTearDown(tester.view.reset);
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?$query'));
    final settings = StintSettings(launch);
    addTearDown(settings.dispose);
    await tester.pumpWidget(
      KeyedSubtree(
        key: UniqueKey(),
        child: StintLiquidGlassDesign(
          launch: launch.sharing(settings),
          repository: repository ?? StintRepository(clock: () => studyMorning),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return settings;
  }

  String words(WidgetTester tester) {
    final all = <String>[];
    void visit(SemanticsNode node) {
      if (!node.isMergedIntoParent) {
        final data = node.getSemanticsData();
        final said = '${data.label} ${data.value} ${data.hint}'.trim();
        if (said.isNotEmpty) all.add(said);
      }
      node.debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder).forEach(visit);
    }

    visit(tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
    return all.join('\n');
  }

  Future<void> tap(WidgetTester tester, Pattern label) async {
    final found = find.semantics.byPredicate((node) {
      if (node.isMergedIntoParent) return false;
      final data = node.getSemanticsData();
      final said = data.label.trim();
      return data.hasAction(SemanticsAction.tap) && (label is String ? said == label : said.contains(label));
    });
    expect(found, findsAtLeast(1));
    tester.semantics.tap(found.last);
    await tester.pumpAndSettle();
  }

  testWidgets('a week past its target fills the gauge', (tester) async {
    final settings = await open(tester, 'page=time');
    settings.update(() => settings.weekTarget = 15 * 60);
    await tester.pumpAndSettle();
    expect(words(tester), contains('45m over your target'));
    final gauge = tester.widget<GlassGauge>(find.byType(GlassGauge));
    expect(gauge.value, gauge.max, reason: 'a week past its target is full');
    settings.update(() => settings.weekTarget = 20 * 60);
    await tester.pumpAndSettle();
    final part = tester.widget<GlassGauge>(find.byType(GlassGauge));
    expect(part.value / part.max, closeTo(15.75 / 20, .001));
  });

  testWidgets('an entry starts at one day and time, and its day unfolds', (tester) async {
    final repository = StintRepository(clock: () => studyMorning);
    await open(tester, 'page=time', repository: repository);
    await tap(tester, w.addEntry);
    final starts = find.byWidgetPredicate((widget) => widget is GlassDatePicker && widget.semanticLabel == w.starts);
    expect(starts, findsOne);
    // A wheel always holds a day and time, so the shared check's empty start has no counterpart here.
    tester.widget<GlassDatePicker>(starts).onChanged!(DateTime(2026, 11, 17, 16));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).last, 'Sort the plates');
    await tester.pumpAndSettle();
    await tap(tester, w.addEntry);
    final entry = repository.snapshot.entries.last;
    expect(entry.date, DateTime(2026, 11, 17));
    expect((entry.start, entry.end), (16 * 60, 17 * 60));
    expect(words(tester), contains('Sort the plates'));
  });

  testWidgets('a save says Changes saved under the bar\'s title until the next change', (tester) async {
    await open(tester, 'page=detail');
    final title = find.byType(EditableText).first;
    await tester.enterText(title, 'Proof the studio map again');
    await tester.pumpAndSettle();
    expect(find.text(w.saved), findsNothing, reason: 'nothing before a save');
    await tap(tester, w.save);
    final status = find.text(w.saved);
    expect(find.descendant(of: find.byType(GlassNavigationBar), matching: status), findsOneWidget, reason: 'under the bar\'s title');
    expect(words(tester), contains(w.saved), reason: 'a screen reader hears it');
    await tester.enterText(title, 'Proof the studio map once more');
    await tester.pumpAndSettle();
    expect(find.text(w.saved), findsNothing, reason: 'gone with the next change');
  });

  testWidgets('a tap on a picture puts the system\'s bars away with the viewer\'s, as Quick Look hides the status bar', (tester) async {
    final modes = <Object?>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemChrome.setEnabledSystemUIMode') modes.add(call.arguments);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await open(tester, 'page=detail');
    await tap(tester, RegExp(RegExp.escape(w.text(seedAttachments()[1].name))));
    for (var i = 0; i < 3; i++) {
      await tester.tapAt(const Offset(195, 450));
      await tester.pumpAndSettle();
    }
    // Closed while bare, the bars come back with the page.
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(modes, ['SystemUiMode.immersiveSticky', 'SystemUiMode.edgeToEdge', 'SystemUiMode.immersiveSticky', 'SystemUiMode.edgeToEdge']);
  });

  testWidgets('the phone edition in a Mac\'s browser scrolls with iOS\'s indicator, not the desktop\'s bar', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    await open(tester, 'page=settings');
    final gesture = await tester.startGesture(const Offset(195, 600));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(const Offset(0, -20));
      await tester.pump(const Duration(milliseconds: 16));
    }
    final bars = tester.widgetList<RawScrollbar>(find.byType(RawScrollbar)).toList();
    expect(bars, isNotEmpty);
    for (final bar in bars) {
      expect((bar.thickness, bar.interactive), (3, false), reason: 'no desktop bar');
    }
    await gesture.up();
    await tester.pumpAndSettle();
    debugDefaultTargetPlatformOverride = null;
  });
}
