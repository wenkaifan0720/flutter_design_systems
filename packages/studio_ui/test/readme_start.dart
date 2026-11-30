// The README's first Dart block, word for word: readme_start_test.dart
// compiles it, runs it and holds the README to it.
import 'package:studio_ui/studio_ui.dart';

void main() => runApp(
  const StudioApp(
    home: StudioScreen(
      topBar: StudioAppBar(title: 'Episodes'),
      body: StudioListGroup(children: [StudioListTile(title: 'Room tone')]),
    ),
  ),
);
