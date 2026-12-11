# Example

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

// pubspec.yaml: pixel_art_ui and pixel_art_ui_ja under dependencies.
void main() => runApp(
  PixelApp(
    locale: const Locale('ja'),
    supportedLocales: const [Locale('ja')],
    home: const Center(child: Text('日本語の表示')),
  ),
);
```
