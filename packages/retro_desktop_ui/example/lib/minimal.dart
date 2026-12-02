import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() => runApp(
  const RetroDesktopApp(
    home: RetroDesktopScaffold(
      appBar: RetroDesktopAppBar(title: Text('Books')),
      body: RetroDesktopListTile(title: Text('Stoner')),
    ),
  ),
);
