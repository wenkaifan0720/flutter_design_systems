import 'package:terminal_ui/terminal_ui.dart';

void main() => runApp(const TermApp(home: BooksPage()));

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) => TermScreen(
    title: const Text('Books'),
    body: const TermListTile(title: Text('Middlemarch')),
    actions: [
      TermButton.filled(
        label: const Text('Add a book'),
        onPressed: () => showTermToast(context, message: 'Added'),
      ),
    ],
  );
}
