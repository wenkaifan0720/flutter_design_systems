# pixel_art_ui

Flutter controls drawn as pixel art: one chunky grid snapped to the device's pixels, stepped corners, hard bevels,
dithered light, pixel fonts and icons, in Pixel's palette or yours. Every art pixel lands on whole device pixels at
any density, text included, so nothing blurs: not on a 2.625× phone, not at 200% text, not while it scrolls.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/pixel_art_ui/screenshots/desktop_light.webp" width="72.7%" alt="Pixel on a 1024 × 768 desktop in light mode: Stint's Today beside a sidebar of places, a running timer with a blue Stop key, the week's hours as bars, today's plan and the team's activity in stepped-corner panels.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/pixel_art_ui/screenshots/phone_light.webp" width="25.2%" alt="Pixel on a 375 × 812 phone in light mode: the running timer and the week's bars above today's plan, with a bar of places at the foot.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/pixel_art_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Pixel on a 1024 × 768 desktop in dark mode: the same Today on night blue, the timer's figures, the Stop key and the current day in amber.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/pixel_art_ui/screenshots/phone_dark.webp" width="25.2%" alt="Pixel on a 375 × 812 phone in dark mode: the timer and the week's bars on night blue, the Stop key and the current day in amber.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=pixel_art) · [API
reference](https://pub.dev/documentation/pixel_art_ui/latest/)

## Install

```sh
flutter pub add pixel_art_ui
```

The pixel faces and icons come with the package.

## A first app

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

void main() => runApp(
  PixelApp(
    title: 'Hello',
    theme: PixelThemeData.day(),
    darkTheme: PixelThemeData.night(),
    home: Builder(
      builder: (context) => Center(
        child: PixelButton(
          onPressed: () => showPixelToast(context, const Text('Saved')),
          child: const Text('Save'),
        ),
      ),
    ),
  ),
);
```

The pictures are Stint's Today screen in the example, `example/lib/stint/today.dart`.

## Scripts

Latin, Greek, Cyrillic and Vietnamese are set in Pixel Art 10 and 12 (from Fusion Pixel); combining marks, Hebrew,
Arabic and Thai in Pixel Art Unifont (from GNU Unifont), on the same grid. Chinese, Japanese and Korean need many
thousands of glyphs and come as companion packages, one a locale, so an app pays only for the ones it ships:
[pixel_art_ui_ja](https://pub.dev/packages/pixel_art_ui_ja), [pixel_art_ui_zh_hans](https://pub.dev/packages/pixel_art_ui_zh_hans),
[pixel_art_ui_zh_hant](https://pub.dev/packages/pixel_art_ui_zh_hant) and [pixel_art_ui_ko](https://pub.dev/packages/pixel_art_ui_ko).
Add one as a dependency and Pixel's faces fall back to it, the app's locale first; there is nothing to call. Other
scripts (Devanagari and the other Indic scripts among them) fall back to the platform's smooth faces.

## Licence

BSD 3-Clause. The fonts (SIL Open Font License 1.1) and the icons (MIT) carry their own licences; see
[THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).
