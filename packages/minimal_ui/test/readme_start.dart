// The README's first Dart block, word for word: readme_start_test.dart
// compiles it, runs it and holds the README to it.
import 'package:minimal_ui/minimal_ui.dart';

void main() => runApp(const MinimalApp(home: BooksPage()));

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) => MinimalScaffold(
    topBar: const MinimalAppBar(title: 'Books'),
    body: const MinimalListTile(title: Text('Middlemarch')),
    footer: MinimalButton(
      onPressed: () => showMinimalSnackBar(context, 'Added'),
      child: const Text('Add a book'),
    ),
  );
}
