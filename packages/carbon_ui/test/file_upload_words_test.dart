// CarbonFileUpload's words are the app's: its key says what the app's
// chooser does (required), and the line over it shows only when given.
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

import 'support/host.dart';

void main() {
  testWidgets('the key shows the words given and no line stands over it '
      'unless given', (t) async {
    await pumpCarbon(
      t,
      CarbonFileUpload(
        buttonLabel: const Text('Datei wählen'),
        onPressed: () {},
      ),
    );
    expect(find.text('Datei wählen'), findsOneWidget);
    expect(find.text('Choose a file'), findsNothing);
    expect(find.text('Attach a file to this entry'), findsNothing);
    expect(find.byType(Text), findsOneWidget);
    await pumpCarbon(
      t,
      CarbonFileUpload(
        buttonLabel: const Text('Choose a file'),
        message: const Text('A JPEG, up to 5 MB'),
        onPressed: () {},
      ),
    );
    expect(find.text('A JPEG, up to 5 MB'), findsOneWidget);
  });
}
