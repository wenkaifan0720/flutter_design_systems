// Every page of Liquid Glass and what opens over it, asked what the other design
// systems' own tests ask of theirs: it fits, no word is broken or in English, every
// control is reached.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:stint_liquid_glass_design/design/theme.dart' show siteStyles;

import '../../study/liquid_glass_design_ui/test/support/stint.dart';
import '../../study/stint_core/test/support/walk.dart';
import 'looks.dart';

void main() {
  if (!looks.contains('liquid_glass')) return;
  checkWalk(
    app: stintPlain,
    loadFonts: () => _faces ??= _loadFaces(),
    design: 'liquid_glass_design_ui',
    styles: siteStyles.keys.toList(),
    anew: true,
  );
}

Future<void>? _faces;

// The faces of its app, from its folder.
Future<void> _loadFaces() async {
  for (final (family, faces) in const [
    ('Roboto', ['Light', 'Regular', 'Medium', 'SemiBold', 'Bold']),
    ('NotoSansArabic', ['400', '700']),
  ]) {
    final loader = FontLoader(family);
    for (final face in faces) {
      final file = File(
        '../study/liquid_glass_design_ui/assets/fonts/$family-$face.ttf',
      );
      loader.addFont(
        Future.value(ByteData.sublistView(file.readAsBytesSync())),
      );
    }
    await loader.load();
  }
}
