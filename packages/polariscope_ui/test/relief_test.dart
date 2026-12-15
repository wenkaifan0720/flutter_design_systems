// A word's halo follows its text, through a font that arrives late too.
// ignore_for_file: implementation_imports
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/src/material/relief.dart';

import 'support.dart';

void main() {
  // A language's font can load after the first frame (Arabic in an app that
  // loads it on choosing the language). The text lays out again; so must the
  // halo, or it keeps the missing glyphs' boxes, stroked in the ground over
  // whatever sits beside the words.
  testWidgets('a halo lays its words out again when the fonts change', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const Center(
          child: Relief(
            ground: Color(0xFF101418),
            child: ReliefText('صباح الخير'),
          ),
        ),
      ),
    );
    final halo = tester.allRenderObjects.firstWhere(
      (r) => r.runtimeType.toString() == '_RenderHalo',
    );
    // It drops its laid-out strokes when the fonts change, as the text
    // relays out: the text's own relayout would only reach it as a parent,
    // which keeps the strokes it laid out first.
    expect(halo, isA<RelayoutWhenSystemFontsChangeMixin>());
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.system.name,
      SystemChannels.system.codec.encodeMessage(<String, Object?>{
        'type': 'fontsChange',
      }),
      (_) {},
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
