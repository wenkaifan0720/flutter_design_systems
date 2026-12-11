# Example

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

// pubspec.yaml: pixel_art_ui and pixel_art_ui_zh_hant under dependencies.
void main() => runApp(
  PixelApp(
    locale: const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
    supportedLocales: const [Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')],
    home: const Center(child: Text('繁體中文顯示')),
  ),
);
```
