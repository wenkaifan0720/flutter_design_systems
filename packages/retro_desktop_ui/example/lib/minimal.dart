import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() => runApp(const RetroDesktopApp(home: BooksPage()));

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) => RetroDesktopScaffold(
    appBar: const RetroDesktopAppBar(title: Text('Books')),
    body: const RetroDesktopListTile(title: Text('Middlemarch')),
    footer: RetroDesktopButton(
      const Text('Add a book'),
      isDefaultAction: true,
      onPressed: () => showRetroDesktopSnackBar(context, 'Added'),
    ),
  );
}
