# Example

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

// pubspec.yaml: pixel_art_ui and pixel_art_ui_zh_hans under dependencies.
void main() => runApp(
  PixelApp(
    locale: const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
    supportedLocales: const [Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans')],
    home: const Center(child: Text('简体中文显示')),
  ),
);
```
