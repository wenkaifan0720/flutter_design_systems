import 'package:flutter_test/flutter_test.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

// A read message's ticks take the look's line colour, as its links do: the
// information blue stood nowhere else in the palette.
void main() {
  for (final b in Brightness.values) {
    testWidgets('read ticks in the line colour (${b.name})', (t) async {
      await t.pumpWidget(
        CyberdeckApp(
          debugShowCheckedModeBanner: false,
          brightness: b,
          home: Center(
            child: SizedBox(
              width: 360,
              child: CyberdeckMessageBubble(
                side: RawChatSide.outgoing,
                text: 'See you at six',
                time: DateTime(2026, 11, 20, 15, 41),
                status: RawChatStatus.read,
              ),
            ),
          ),
        ),
      );
      await t.pump();
      final ticks = find.byWidgetPredicate(
        (w) => w is Icon && w.icon == LucideIcons.checkCheck,
      );
      final colors = CyberdeckTheme.of(t.element(ticks)).colors;
      expect(t.widget<Icon>(ticks).color, colors.lineText);
    });
  }
}
