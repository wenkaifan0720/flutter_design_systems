# Example

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

// pubspec.yaml: pixel_art_ui and pixel_art_ui_ko under dependencies.
void main() => runApp(
  PixelApp(
    locale: const Locale('ko'),
    supportedLocales: const [Locale('ko')],
    home: const Center(child: Text('한국어 표시')),
  ),
);
```
