import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Every shader compiles without a warning for every kind of graphics Flutter has, and stays small. Compilers write out every call and every
// round of a loop they unroll, and a phone compiles the whole when it first shows the glass: a shader of 270 KB held a Pixel 10 for a second.
//
// And none has a loop that isn't in our own text. Flutter's compiler writes every function out where it is called, and an early return in one
// becomes a loop of one round about all that follows it there. On Windows Direct3D's compiler tries to unroll those, one in the other: it took
// 6 seconds over one pane of glass and ended the app over a group of them. So a function in our shaders returns at its end alone, and a loop
// that leaves something out does so with an if.
void main() {
  // Flutter's own shader compiler lies beside the program that runs its tests.
  final engine = File(Platform.resolvedExecutable).parent.path;
  const targets = {
    'Metal': '--runtime-stage-metal',
    'Vulkan': '--runtime-stage-vulkan',
    'OpenGL ES 2': '--runtime-stage-gles',
    'OpenGL ES 3': '--runtime-stage-gles3',
    'Skia and the web': '--sksl',
  };
  // The largest are 56 KB now.
  const most = 80;

  late Directory out;
  setUpAll(() => out = Directory.systemTemp.createTempSync('shaders'));
  tearDownAll(() => out.deleteSync(recursive: true));

  final shaders = [
    for (final f in Directory('shaders').listSync())
      if (f.path.endsWith('.frag')) f.uri.pathSegments.last,
  ]..sort();

  test('the package lists every shader', () {
    final listed = RegExp(r'- shaders/(\S+)')
        .allMatches(File('pubspec.yaml').readAsStringSync())
        .map((m) => m[1]);
    expect(listed, unorderedEquals(shaders));
  });

  for (final shader in shaders) {
    test('$shader compiles everywhere and stays small', () {
      final sizes = <String, int>{};
      for (final MapEntry(key: name, value: target) in targets.entries) {
        final to = '${out.path}/$shader$target';
        final run = Process.runSync('$engine/impellerc', [
          target,
          '--iplr',
          '--input=shaders/$shader',
          '--input-type=frag',
          '--include=shaders',
          '--include=$engine/shader_lib',
          '--sl=$to.iplr',
          '--spirv=$to.spirv',
        ]);
        final said = '${run.stdout}${run.stderr}';
        expect(run.exitCode, 0, reason: '$name: $said');
        expect(
          said.toLowerCase(),
          isNot(contains('warning')),
          reason: '$name: $said',
        );
        sizes[name] = (File('$to.iplr').lengthSync() / 1024).round();
      }
      // ignore: avoid_print
      print('$shader in KB: $sizes');
      expect(sizes.values, everyElement(lessThanOrEqualTo(most)));
    });

    test('$shader has no loops of the compiler\'s own for Windows', () {
      final to = '${out.path}/$shader.windows';
      final run = Process.runSync('$engine/impellerc', [
        '--runtime-stage-gles',
        '--input=shaders/$shader',
        '--input-type=frag',
        '--include=shaders',
        '--include=$engine/shader_lib',
        '--sl=$to',
        '--spirv=$to.spirv',
      ]);
      expect(run.exitCode, 0, reason: '${run.stdout}${run.stderr}');
      final text = File(to).readAsStringSync();
      expect(text, contains('void main()'));
      expect(
        RegExp(r'spvDummy\d+ = 0|for \(;;\)|\bdo\b|\bwhile\b').allMatches(text),
        isEmpty,
        reason: 'a return before the end of a function, or a break',
      );
    });
  }
}
