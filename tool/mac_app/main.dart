// An app that runs ui_core's Mac part for real: AppKit's own elements, menus,
// panels and windows, and VoiceOver said to be there. A message that one of
// AppKit's objects doesn't know ends the app, which no test without an app sees.
//
// tool/mac_app/run.sh builds it and runs it. It never starts VoiceOver.
// MAC_APP_CRASH names a step at which the app crashes, to see that this is seen.
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

const _mac = MethodChannel('mac_app');
final _log = Platform.environment['MAC_APP_LOG'];
final _crash = Platform.environment['MAC_APP_CRASH'];
final _since = Stopwatch()..start();
final _navigator = GlobalKey<NavigatorState>();

final _name = FocusNode(), _city = FocusNode(), _note = FocusNode();
final _save = FocusNode(), _password = FocusNode(), _answer = FocusNode();
final _nameText = TextEditingController();
final _passwordText = TextEditingController();

void main(List<String> arguments) {
  runApp(_app(const _Page()));
  // Another window with an engine of its own, which runs all of this once more
  // in the same app: the same page with other texts.
  if (arguments.contains('second')) return unawaited(_besides());
  WidgetsBinding.instance.addPostFrameCallback((_) => _run());
}

Widget _app(Widget home) => WidgetsApp(
  color: const Color(0xFF000000),
  navigatorKey: _navigator,
  debugShowCheckedModeBanner: false,
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: ColoredBox(
    color: const Color(0xFFFFFFFF),
    child: DefaultTextStyle(
      style: const TextStyle(fontSize: 16, color: Color(0xFF000000)),
      child: Center(child: SizedBox(width: 360, child: home)),
    ),
  ),
);

class _Page extends StatelessWidget {
  const _Page();

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 24,
    children: [
      Semantics(
        label: 'Name',
        child: RawTextField(focusNode: _name, controller: _nameText),
      ),
      RawTextField(focusNode: _city, hintText: 'City'),
      Semantics(
        label: 'Note',
        child: RawTextField(focusNode: _note, minLines: 3, maxLines: 3),
      ),
      _Button('Save', _save),
      Semantics(
        label: 'Password',
        child: RawTextField(
          focusNode: _password,
          controller: _passwordText,
          obscureText: true,
        ),
      ),
    ],
  );
}

class _Button extends StatelessWidget {
  const _Button(this.label, this.node);

  final String label;
  final FocusNode node;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: FocusableActionDetector(
      focusNode: node,
      child: GestureDetector(onTap: () {}, child: Text(label)),
    ),
  );
}

// What is done, in order, and what AppKit has to answer then.

final _faults = <String>[];

void _say(String line) {
  if (_log case final log?) {
    File(log).writeAsStringSync('$line\n', mode: FileMode.append, flush: true);
  }
}

// How much longer than asked the waits of a step took: a Mac that is busy, or an
// app that is.
int _late = 0, _latest = 0;

Future<void> _wait([int milliseconds = 700]) async {
  final clock = Stopwatch()..start();
  await Future<void>.delayed(Duration(milliseconds: milliseconds));
  final late = clock.elapsedMilliseconds - milliseconds;
  _late += late;
  if (late > _latest) _latest = late;
}

Future<T?> _ask<T>(String what, [Object? about]) =>
    _mac.invokeMethod<T>(what, about);

Future<Map<Object?, Object?>> _focused() async =>
    await _ask<Map<Object?, Object?>>('focused') ?? const {};

Future<List<Map<Object?, Object?>>> _elements([String? of]) async => [
  for (final one
      in await _ask<List<Object?>>('elements', of) ?? const <Object?>[])
    one! as Map<Object?, Object?>,
];

void _expect(String what, bool isSo, Object? found) {
  _say('  ${isSo ? 'ok' : 'FAULT'}: $what; $found');
  if (!isSo) _faults.add(what);
}

// A field is called by its name, and words by what they say.
bool _isCalled(Map<Object?, Object?> one, String name) =>
    '${one['label'] ?? one['value'] ?? ''}'.startsWith(name);

// Until the app says [label] for what has the keyboard.
Future<void> _expectAt(String label) async {
  final clock = Stopwatch()..start();
  var found = await _focused();
  for (var i = 0; i < 15; i++) {
    if (_isCalled(found, label)) break;
    await _wait(200);
    found = await _focused();
  }
  _say('  after ${clock.elapsedMilliseconds} ms');
  _expect(
    'the app says the keyboard is at $label',
    _isCalled(found, label),
    found,
  );
  if (_isCalled(found, label)) return;
  _say('    of ${[for (final one in await _elements()) _brief(one)]}');
  final has = FocusManager.instance.primaryFocus;
  final fields = {
    _name: 'Name',
    _city: 'City',
    _note: 'Note',
    _save: 'Save',
    _password: 'Password',
    _answer: 'Delete',
  };
  _say('    Flutter has it at ${fields[has] ?? has}');
  _say('    the window: ${await _ask<Object>('state')}');
}

String _brief(Map<Object?, Object?> one) =>
    '${one['role']} "${one['label'] ?? one['value'] ?? ''}"';

Future<void> _expectNames(List<String> names) async {
  final elements = await _elements();
  final fields = [
    for (final one in elements)
      if ('${one['role']}'.contains('Text')) one,
  ];
  for (final name in names) {
    _expect(
      'a field called $name',
      fields.any((one) => _isCalled(one, name)),
      fields,
    );
  }
}

Future<void> _step(String what, Future<void> Function() run) async {
  _say('STEP $what, at ${_since.elapsed.inSeconds} s');
  if (what == _crash) await _ask<void>('crash');
  _late = _latest = 0;
  await run();
  _say('  its waits took $_late ms more than asked, $_latest at most');
  await _wait();
}

// Brings the app in front, which a slow Mac takes some seconds for. Behind another
// app it has no keyboard, and nothing can be said of that.
Future<void> _front() async {
  Map<Object?, Object?>? state;
  for (var i = 0; i < 10; i++) {
    await _ask<void>('front');
    await _wait(1000);
    state = await _ask<Map<Object?, Object?>>('state');
    if (state?['isActive'] == true && state?['key'] == 'mac_app') break;
  }
  await _wait(500);
  _expect(
    'its window has the keyboard',
    state?['isActive'] == true && state?['key'] == 'mac_app',
    state,
  );
}

Future<void> _besides() async {
  _nameText.text = 'elm';
  await _wait();
  _city.requestFocus();
  await _wait(5000);
  _passwordText.text = 'quince';
  _password.requestFocus();
}

Future<void> _run() async {
  final system = await _ask<String>('system');
  _say('macOS $system, ${Platform.version}');
  await _wait(1500);

  // Started from a script, it isn't in front by itself.
  await _step('in front', _front);
  await _step('a menu, before anybody asks for the elements', () async {
    await _ask<void>('menu', 1500);
    await _wait(2500);
  });
  await _ask<void>('voice', true);
  await _step('semantics on', () async {
    await _ask<void>('semantics', true);
    await _wait(1200);
    await _expectNames(['Name', 'City', 'Note', 'Password']);
  });
  await _step('the keyboard goes from one to the next', _walk);
  await _step('a text changes', () async {
    _name.requestFocus();
    await _wait();
    _nameText.text = 'fig';
    await _wait();
    _city.requestFocus();
    await _wait();
    var elements = await _elements();
    bool holds() =>
        elements.any((one) => one['label'] == 'Name' && one['value'] == 'fig');
    for (var i = 0; i < 15 && !holds(); i++) {
      await _wait(200);
      elements = await _elements();
    }
    _expect('Name holds fig', holds(), elements);
  });
  await _step('a password', () async {
    _password.requestFocus();
    await _wait();
    _passwordText.text = 'plum';
    await _expectAt('Password');
    final found = [await _focused(), ...await _elements()];
    _expect(
      'nothing holds the password',
      !found.any((one) => '${one['value']}'.contains('plum')),
      found.where((one) => _isCalled(one, 'Password')).toList(),
    );
    _name.requestFocus();
    await _expectAt('Name');
  });
  await _step('a dialog', () async {
    unawaited(
      _navigator.currentState!.push(
        PageRouteBuilder<void>(
          pageBuilder: (context, _, _) => Center(
            child: Semantics(
              scopesRoute: true,
              namesRoute: true,
              explicitChildNodes: true,
              label: 'Delete the list?',
              child: _Button('Delete', _answer),
            ),
          ),
        ),
      ),
    );
    await _wait();
    _answer.requestFocus();
    await _expectAt('Delete');
    _navigator.currentState!.pop();
    await _wait();
    _save.requestFocus();
    await _expectAt('Save');
  });
  await _step('a menu', () async {
    await _ask<void>('menu', 2500);
    await _wait(1000);
    await _expectAt('Save');
    await _wait(3000);
    _name.requestFocus();
    await _expectAt('Name');
  });
  await _step('the menu bar', () async {
    await _ask<void>('watch', 6500);
    _say('WANTS the menu bar');
    await _wait(2500);
    await _expectAt('Name');
    await _wait(4500);
    _say('  ${await _ask<Object>('state')}');
    await _front();
    await _expectAt('Name');
  });
  await _step('a panel of the system', () async {
    await _ask<void>('watch', 3000);
    await _ask<void>('panel', 2500);
    await _wait(1500);
    _say('  ${await _ask<Object>('state')} ${await _focused()}');
    await _wait(2000);
    await _expectAt('Name');
  });
  await _step("a window of AppKit's", () async {
    await _ask<void>('window', 2500);
    await _wait(1500);
    final found = await _focused();
    _expect(
      'the app says the keyboard is there',
      found['class'] == 'NSTextFieldCell',
      found,
    );
    await _wait(2000);
    await _expectAt('Name');
  });
  await _step("a second window of Flutter's", () async {
    await _ask<void>('second', 5000);
    await _wait(3000);
    _say('  ${await _ask<Object>('state')} ${await _focused()}');
    await _wait(3000);
    _save.requestFocus();
    await _expectAt('Save');
  });
  await _step('behind another app', () async {
    await _ask<void>('behind');
    await _wait(4000);
    _say('  ${await _ask<Object>('state')} ${await _focused()}');
    _city.requestFocus();
    await _wait(1500);
    _say('  ${await _focused()}');
    await _front();
    _say('  ${await _ask<Object>('state')} ${await _focused()}');
  });
  await _step('its window closed, and open again', () async {
    await _ask<void>('close');
    await _wait(2500);
    _say('  ${await _ask<Object>('state')} ${await _focused()}');
    await _ask<void>('open');
    await _front();
    _name.requestFocus();
    await _expectAt('Name');
  });
  await _step('semantics off and on', () async {
    await _ask<void>('semantics', false);
    await _wait(1000);
    await _ask<void>('semantics', true);
    await _wait(1500);
    await _walk();
  });
  await _step('semantics off and on, many times', () async {
    for (var i = 0; i < 12; i++) {
      await _ask<void>('semantics', i.isOdd);
      await _wait(i < 6 ? 30 : 250);
      (i.isOdd ? _name : _password).requestFocus();
    }
    await _wait(1500);
    await _expectNames(['Name', 'City', 'Note', 'Password']);
    await _walk();
  });
  await _step('two windows that look the same', () async {
    await _ask<void>('second', 14000);
    await _wait(1500);
    await _ask<void>('semantics', false);
    await _wait(300);
    await _ask<void>('semantics', true);
    await _wait(2500);
    _say('  ${await _ask<Object>('state')}');
    await _expectAt('City');
    for (final (which, text) in [(null, 'fig'), ('second', 'elm')]) {
      final elements = await _elements(which);
      _expect(
        'Name holds $text in ${which ?? 'the first'}',
        elements.any((one) => one['label'] == 'Name' && one['value'] == text),
        [for (final one in elements) '${_brief(one)}: ${one['value']}'],
      );
    }
    await _wait(3000);
    await _expectAt('Password');
    final found = [await _focused(), ...await _elements('second')];
    _expect(
      'nothing holds its password',
      !found.any((one) => '$one'.contains('quince')),
      [for (final one in found) '${_brief(one)}: ${one['value']}'],
    );
    _say('  ${await _ask<Object>('state')}');
    await _wait(7500);
    await _walk();
  });
  await _step('VoiceOver ends', () async {
    await _ask<void>('voice', false);
    await _wait(1500);
    _say('  ${await _ask<Object>('state')} ${await _focused()}');
    for (final (node, label) in [
      (_city, 'City'),
      (_name, 'Name'),
      (_password, 'Password'),
      (_note, 'Note'),
    ]) {
      node.requestFocus();
      await _wait(1200);
      _say('  to $label: ${await _ask<Object>('state')} ${await _focused()}');
    }
    await _ask<void>('menu', 1500);
    await _wait(2500);
    await _ask<void>('voice', true);
    await _wait();
    _name.requestFocus();
    await _expectAt('Name');
  });
  await _step('semantics off', () => _ask<void>('semantics', false));

  _say(_faults.isEmpty ? 'ALL RIGHT' : 'FAULTS ${_faults.length}: $_faults');
  exit(_faults.isEmpty ? 0 : 1);
}

Future<void> _walk() async {
  for (final (node, label) in [
    (_name, 'Name'),
    (_city, 'City'),
    (_note, 'Note'),
    (_save, 'Save'),
    (_password, 'Password'),
  ]) {
    node.requestFocus();
    await _expectAt(label);
  }
}
