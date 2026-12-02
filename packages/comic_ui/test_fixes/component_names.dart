import 'package:comic_ui/comic_ui.dart';

void main() {
  const themes = ComicComponentThemes(
    actButton: ComicStyle(),
    lineButton: ComicStyle(),
    quietButton: ComicStyle(),
    card: ComicStyle(),
  );
  themes.copyWith(menu: const ComicStyle(), switchTheme: const ComicStyle());
  print(themes.actButton);
  print(themes.timePicker);
}
