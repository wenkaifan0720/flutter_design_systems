import 'package:terminal_ui/terminal_ui.dart';

void main() => runApp(
  const TermApp(
    home: TermScreen(
      title: Text('books'),
      body: TermListTile(title: Text('stoner')),
    ),
  ),
);
