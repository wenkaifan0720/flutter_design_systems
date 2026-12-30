// The README's first Dart block, word for word: readme_start_test.dart
// compiles it, runs it and holds the README to it.
import 'package:studio_ui/studio_ui.dart';

void main() => runApp(const StudioApp(home: BooksPage()));

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) => StudioScreen(
    topBar: const StudioAppBar(title: Text('Books')),
    body: const StudioListGroup(
      children: [StudioListTile(title: Text('Middlemarch'))],
    ),
    footer: StudioButton.lit(
      const Text('Add a book'),
      onPressed: () => showStudioToast(context, 'Added'),
    ),
  );
}
