// For the proof alone: what each text field holds, by the app and by the system.
import 'dart:convert';
import 'dart:ffi';

import 'package:flutter/rendering.dart' hide Size;
import 'package:ui_core/src/internal/mac_reader.dart';

/// What each text field on the screen is called, and its text.
List<List<String>> ownTexts() {
  final texts = <List<String>>[];
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    if (!node.isMergedIntoParent && data.flagsCollection.isTextField) {
      texts.add([data.label, data.value]);
    }
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  for (final view in RendererBinding.instance.renderViews) {
    if (view.owner?.semanticsOwner?.rootSemanticsNode case final root?) {
      visit(root);
    }
  }
  return texts;
}

typedef _Id = Pointer<Void>;
final _app = DynamicLibrary.process();
final _claim = _app
    .lookupFunction<
      Pointer<Uint8> Function(Size),
      Pointer<Uint8> Function(int)
    >('malloc');
final _send = _app
    .lookupFunction<_Id Function(_Id, _Id), _Id Function(_Id, _Id)>(
      'objc_msgSend',
    );
_Id _selector(String name) {
  final units = utf8.encode(name), at = _claim(units.length + 1);
  at.asTypedList(units.length + 1)
    ..setAll(0, units)
    ..[units.length] = 0;
  return _app.lookupFunction<
    _Id Function(Pointer<Uint8>),
    _Id Function(Pointer<Uint8>)
  >('sel_registerName')(at);
}

final _stringValue = _selector('stringValue');
final _utf8 = _selector('UTF8String');

/// The same as the system has it, by the name it has.
Map<String, String> systemTexts() {
  final texts = <String, String>{};
  final mac = MacReader.system;
  if (mac == null) return texts;
  void visit(Object element, int depth) {
    if (mac.isField(element)) {
      final text = _send(
        _send(element as _Id, _stringValue),
        _utf8,
      ).cast<Uint8>();
      var length = 0;
      while (text[length] != 0) {
        length++;
      }
      texts[mac.nameOf(element)] = utf8.decode(text.asTypedList(length));
    }
    if (depth < 10) {
      for (final part in mac.childrenOf(element)) {
        visit(part, depth + 1);
      }
    }
  }

  for (final page in mac.pages) {
    visit(page, 0);
  }
  return texts;
}
