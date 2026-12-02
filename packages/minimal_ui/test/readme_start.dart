// The README's first Dart block, word for word: readme_start_test.dart
// compiles it, runs it and holds the README to it.
import 'package:minimal_ui/minimal_ui.dart';

void main() => runApp(
  const MinimalApp(
    title: 'Books',
    home: MinimalScaffold(
      topBar: MinimalAppBar(title: 'Books'),
      body: MinimalListTile(title: Text('Middlemarch')),
    ),
  ),
);
