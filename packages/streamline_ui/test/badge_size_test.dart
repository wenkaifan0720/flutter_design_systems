// A count badge keeps its own size wherever it stands: in a row taller
// than it, it does not stretch to the row's height.
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

void main() {
  testWidgets('a badge in loose room keeps its disc', (tester) async {
    await tester.pumpWidget(
      const StreamlineApp(
        home: Center(
          child: SizedBox(
            height: 60,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [StreamlineBadge(label: '2')],
            ),
          ),
        ),
      ),
    );
    final disc = tester.getSize(find.byType(StreamlineBadge));
    expect(disc.height, lessThanOrEqualTo(24));
    expect(disc.width, lessThanOrEqualTo(28));
  });
}
