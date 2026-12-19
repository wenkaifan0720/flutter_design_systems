import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

// Four round dots, the second the current page's.
class _Dots extends StatelessWidget {
  const _Dots(this.rest);

  final Color rest;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < 4; i++)
        Padding(
          padding: const EdgeInsets.all(4),
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == 1 ? const Color(0xFF1D1D1F) : rest,
              shape: BoxShape.circle,
            ),
          ),
        ),
    ],
  );
}

// The dots on [ground], drawn in a repaint boundary, as a route draws its
// page.
Future<void> _on(WidgetTester tester, Color ground, Color rest) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: RepaintBoundary(
        child: ColoredBox(
          color: ground,
          child: Center(child: _Dots(rest)),
        ),
      ),
    ),
  );
  await tester.pump();
}

// Three dots and the place in words beside them.
class _Told extends StatelessWidget {
  const _Told();

  @override
  Widget build(BuildContext context) => const Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _Dots(Color(0xFF767676)),
      SizedBox(width: 8),
      Text('2 of 4', style: TextStyle(fontSize: 14, color: Color(0xFF555555))),
    ],
  );
}

// Four dark lenses, each in a light ring printed round it.
class _Ringed extends StatelessWidget {
  const _Ringed();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < 4; i++)
        Padding(
          padding: const EdgeInsets.all(4),
          child: Container(
            width: 16,
            height: 16,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFA8A8A8)),
            ),
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Color(0xFF2A2A2A),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
    ],
  );
}

void main() {
  testWidgets('a faint dot is a problem, a dot that stands out is not', (
    tester,
  ) async {
    await _on(tester, const Color(0xFFFFFFFF), const Color(0xFFDDDDDD));
    final faint = await const DesignPageDotsCheck(
      label: 'Dots',
      dots: _Dots,
    ).checkOn(tester);
    expect(faint.advisories, hasLength(4));
    expect(faint.problems, hasLength(3));
    expect(
      faint.problems.first,
      startsWith('page dot 1 of 4: #dddddd on #ffffff reads 1.'),
    );
    expect(faint.problems.first, endsWith('under 3:1'));

    await _on(tester, const Color(0xFFFFFFFF), const Color(0xFF767676));
    final clear = await const DesignPageDotsCheck(
      label: 'Dots',
      dots: _Dots,
    ).checkOn(tester);
    expect(clear.advisories, hasLength(4));
    expect(clear.problems, isEmpty);
  });

  testWidgets('dots are read against the ground they stand on', (tester) async {
    // Light dots on a dark ground stand out as well as dark ones on a light.
    await _on(tester, const Color(0xFF1C1C1E), const Color(0xFF8E8E93));
    final report = await const DesignPageDotsCheck(
      label: 'Dots',
      dots: _Dots,
    ).checkOn(tester);
    expect(report.advisories, everyElement(contains('on #1c1c1e')));
    expect(report.problems, isEmpty);
  });

  testWidgets('a ring round a lens is one dot, read by its ring', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          child: ColoredBox(
            color: Color(0xFF3B3A36),
            child: Center(child: _Ringed()),
          ),
        ),
      ),
    );
    await tester.pump();
    final report = await const DesignPageDotsCheck(
      label: 'Dots',
      dots: _Ringed,
    ).checkOn(tester);
    expect(report.advisories, hasLength(4));
    expect(report.advisories.first, contains('#a8a8a8 on #3b3a36'));
    expect(report.problems, isEmpty);
  });

  testWidgets('the place in words beside the dots is no dot', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          child: ColoredBox(
            color: Color(0xFFFFFFFF),
            child: Center(child: _Told()),
          ),
        ),
      ),
    );
    await tester.pump();
    final report = await const DesignPageDotsCheck(
      label: 'Dots',
      dots: _Told,
    ).checkOn(tester);
    expect(report.advisories, hasLength(4));
    expect(report.advisories.last, startsWith('page dot 4 of 4'));
  });
}
