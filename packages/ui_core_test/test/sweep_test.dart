// DesignSweep: any check over named variants of a screen, each line headed
// with its variant.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  test(
    'shows each variant in order, then checks it; lines are headed',
    () async {
      final log = <String>[];
      String? on;
      final report =
          await DesignSweep<int>(
            variants: const {'compact': -1, 'standard': 0, 'comfortable': 1},
            show: (density) async {
              log.add('show $density');
              on = '$density';
            },
          ).run(() {
            log.add('check $on');
            return DesignReport(
              'Mine',
              [if (on == '-1') 'the row is 30 px'],
              advisories: ['read at $on'],
            );
          });
      expect(log, [
        'show -1',
        'check -1',
        'show 0',
        'check 0',
        'show 1',
        'check 1',
      ]);
      expect(report.look, 'Mine');
      expect(report.problems, ['compact: the row is 30 px']);
      expect(report.advisories, [
        'compact: read at -1',
        'standard: read at 0',
        'comfortable: read at 1',
      ]);
      expect(
        report.verify,
        throwsA(
          isA<DesignCheckError>().having(
            (e) => e.toString(),
            'message',
            'Mine: 1 problem(s)\ncompact: the row is 30 px',
          ),
        ),
      );
    },
  );

  test('takes a check that reads pixels (a future)', () async {
    final report = await DesignSweep<String>(
      variants: const {'day': 'light', 'night': 'dark'},
      show: (_) async {},
    ).run(() async => const DesignReport('Mine', []));
    expect(report.isAligned, isTrue);
    report.verify();
  });

  test('a sweep needs a variant', () {
    expect(
      () => DesignSweep<int>(
        variants: const {},
        show: (_) async {},
      ).run(() => const DesignReport('Mine', [])),
      throwsAssertionError,
    );
  });

  testWidgets('runs a real check per variant: overflow at text scale 2 only', (
    tester,
  ) async {
    final report =
        await DesignSweep<double>(
          variants: const {'text scale 1': 1, 'text scale 2': 2},
          show: (scale) async {
            await tester.pumpWidget(
              MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                child: const Directionality(
                  textDirection: TextDirection.ltr,
                  child: Center(
                    child: SizedBox(
                      width: 160,
                      child: Row(
                        children: [
                          Text('Due', style: TextStyle(fontSize: 14)),
                          Text('Friday', style: TextStyle(fontSize: 14)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ).run(
          () =>
              const DesignOverflowCheck(label: 'Mine')
                  .check(tester.element(find.byType(Row))),
        );
    expect(tester.takeException(), isNotNull);
    expect(report.problems, isNotEmpty);
    expect(report.problems, everyElement(startsWith('text scale 2: ')));
  });
}
