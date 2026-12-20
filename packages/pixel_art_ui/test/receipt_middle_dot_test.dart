// A sent message's receipt reads as every look's does: its time, a middle dot,
// then what became of it ("15:41 · Read"), not a list joined by commas.
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

import 'support.dart';

void main() {
  setUpAll(pixelLoadFonts);

  testWidgets('a receipt is its time, a middle dot and its state', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 360,
          child: PixelChatBubble(
            side: PixelChatSide.outgoing,
            text: 'See you there',
            time: DateTime(2026, 12, 10, 15, 41),
            status: PixelChatStatus.read,
            alwaysUse24HourFormat: true,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('15:41 · Read'), findsOneWidget);
    expect(find.text('15:41, Read'), findsNothing);
  });
}
