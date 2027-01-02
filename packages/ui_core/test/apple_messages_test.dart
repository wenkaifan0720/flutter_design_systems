// What a Mac's objects do with a message that they don't know. It makes no window
// and needs no app.
@TestOn('mac-os')
library;

import 'dart:ffi';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/apple_messages.dart';

AppleObject _new(String type) {
  final made = ask(appleClass(type), 'new');
  expect(made, isNot(nullptr), reason: type);
  return made;
}

void main() {
  setUpAll(() {
    DynamicLibrary.open('/System/Library/Frameworks/AppKit.framework/AppKit');
  });
  setUp(forgetAppleMessages);

  // A menu knows nothing of where the keyboard is, unlike a window: asked for it,
  // it ended the app.
  for (final type in const [
    'NSObject',
    'NSMenu',
    'NSMenuItem',
    'NSView',
    'NSTextField',
    'NSMutableDictionary',
  ]) {
    test('an object of $type is silent to what it does not know', () {
      final object = _new(type), other = write('fig');
      const unknown = 'uiCoreAsksForNothing';
      for (var turn = 0; turn < 2; turn++) {
        expect(ask(object, unknown), nullptr);
        expect(askOf(object, '$unknown:', other), nullptr);
        expect(says(object, unknown), isFalse);
        expect(says(object, unknown, otherwise: true), isTrue);
        expect(saysOf(object, '$unknown:', other), isFalse);
        give(object, '$unknown:', other);
        giveBool(object, '$unknown:', value: true);
      }
      expect(isKind(object, appleClass(type)), isTrue);
      expect(isKind(object, appleClass('NSWindow')), isFalse);
      expect(isKind(object, appleClass('UiCoreHasNoSuchClass')), isFalse);
      expect(read(object), '');
      // None of them is a list, or a dictionary but for the last.
      if (type == 'NSMutableDictionary') return;
      expect(
        all(object),
        type == 'NSMenu' ? isA<List<AppleObject>>() : isEmpty,
      );
      put(object, other, other);
    });
  }

  test('a menu is asked for the keyboard, and has no answer', () {
    final menu = _new('NSMenu');
    expect(knowsAppleMessage(menu, 'accessibilityFocusedUIElement'), isFalse);
    expect(ask(menu, 'accessibilityFocusedUIElement'), nullptr);
    expect(knowsAppleMessage(menu, 'title'), isTrue);
  });

  test('a class that is not there, and nothing, have no answer', () {
    for (final none in [nullptr, appleClass('UiCoreHasNoSuchClass')]) {
      expect(none, nullptr);
      expect(ask(none, 'new'), nullptr);
      expect(says(none, 'isMainThread'), isFalse);
      expect(all(none), isEmpty);
      expect(read(none), '');
      give(none, 'setTitle:', write('fig'));
    }
    expect(appleConstant('UiCoreHasNoSuchConstant'), nullptr);
  });

  test('a class answers for itself, not for its objects', () {
    expect(knowsAppleMessage(appleClass('NSThread'), 'isMainThread'), isTrue);
    expect(knowsAppleMessage(appleClass('NSMenu'), 'title'), isFalse);
    expect(ask(appleClass('NSMenu'), 'title'), nullptr);
  });

  test('what an object knows, it is told', () {
    final menu = _new('NSMenu');
    give(menu, 'setTitle:', write('Früchte'));
    expect(read(ask(menu, 'title')), 'Früchte');
    final notes = _new('NSMutableDictionary'), name = write('fig');
    expect(askOf(notes, 'objectForKey:', name), nullptr);
    put(notes, name, write('purple'));
    expect(read(askOf(notes, 'objectForKey:', name)), 'purple');
    expect(all(ask(notes, 'allKeys')).map(read), ['fig']);
  });

  test('nothing in ui_core sends a message but by the one way', () {
    final senders = [
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File && file.path.endsWith('.dart'))
          if (RegExp('objc_msgSend|NSInvocation')
              .hasMatch(file.readAsStringSync()))
            file.uri.pathSegments.last,
    ];
    expect(senders, ['apple_messages.dart']);
    final way = File('lib/src/internal/apple_messages.dart').readAsStringSync();
    // Each kind of call stands once where it is made, and once in a _tell.
    for (final send in const [
      '_send',
      '_sendOf',
      '_sendAt',
      '_count',
      '_isTrue',
      '_give',
      '_giveBool',
      '_giveTo',
      '_observe',
      '_make',
    ]) {
      final calls = RegExp('(?<!\\w)$send\\(').allMatches(way);
      expect(calls.length, 1, reason: send);
    }
  });
}
