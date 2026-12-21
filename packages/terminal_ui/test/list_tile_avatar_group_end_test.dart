import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

void main() {
  // A narrow row whose subtitle and avatars don't both fit on its second
  // line stands the avatars on a line of their own, as it does words: the
  // subtitle stays whole.
  testWidgets('a narrow row moves avatars it cannot fit to their own line', (
    tester,
  ) async {
    await tester.runAsync(termLoadFonts);
    const hours = 'Planning, 22h of 120h';
    await tester.pumpWidget(
      const TermApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 330,
            child: TermListTile(
              title: Text('Workshop series'),
              subtitle: Text(hours),
              trailing: TermAvatarGroup(
                names: [
                  'Noor Haddad',
                  'Inez Park',
                  'Maya Reed',
                  'Leo Silva',
                  'Sam Okafor',
                ],
                max: 3,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final words = tester.renderObject<RenderParagraph>(find.text(hours));
    expect(
      words.size.width + 0.5,
      greaterThanOrEqualTo(words.getMaxIntrinsicWidth(double.infinity)),
      reason: 'the subtitle is cut',
    );
    final group = tester.getRect(find.byType(TermAvatarGroup));
    expect(
      group.top,
      greaterThanOrEqualTo(tester.getRect(find.text(hours)).bottom - 0.5),
    );
    expect(
      group.right,
      moreOrLessEquals(
        tester.getRect(find.byType(TermListTile)).right,
        epsilon: 20,
      ),
    );
  });

  testWidgets('a row keeps avatars that fit beside its subtitle', (
    tester,
  ) async {
    await tester.runAsync(termLoadFonts);
    await tester.pumpWidget(
      const TermApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 330,
            child: TermListTile(
              title: Text('Trail signs'),
              subtitle: Text('57h of 60h'),
              trailing: TermAvatarGroup(names: ['Leo Silva', 'Sam Okafor']),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final group = tester.getRect(find.byType(TermAvatarGroup));
    final words = tester.getRect(find.text('57h of 60h'));
    expect(group.center.dy, moreOrLessEquals(words.center.dy, epsilon: 1));
  });
}
