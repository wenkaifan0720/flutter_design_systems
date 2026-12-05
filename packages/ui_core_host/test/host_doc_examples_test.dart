// Every doc example of ui_core_host, compiled and run: each `/// Example:` in
// its files is written out below as the body of an entry, so an example that
// stops compiling fails analysis; the first test fails when they have an
// example this file lacks; the rest build each one in a bare app.
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:ui_core_host/ui_core_host.dart';

import 'behaviour_harness.dart';
import 'doc_examples.dart';

/// The host's files: ui_core_host's whole lib, and part of the source tree it
/// is made from, whose other files' examples are ui_core's and its
/// neighbours'.
const Set<String> _hostFiles = {
  'chrome_data.dart',
  'media_slot.dart',
  'preview.dart',
};

final Map<String, DocExample> _examples = {
  'ChromeGroundScope': (context) =>
      const ChromeGroundScope(ground: ChromeGround.media, child: Text('Reel')),
  'MediaSlotImage': (context) => const MediaSlotImage(
    slotId: 'hero',
    fallback: ColoredBox(color: Color(0xFFDDDDDD)),
  ),
  'PreviewFrame': (context) => const PreviewFrame(
    platform: PreviewPlatform.ios,
    brightness: Brightness.dark,
    child: Text('App'),
  ),
  'PreviewStage': (context) => PreviewStage(
    route: (context, page) => PageRouteBuilder<void>(
      pageBuilder: (context, animation, secondary) => page,
    ),
    child: const Text('Details'),
  ),
};

void main() {
  testDocExamples(
    self: 'test/host_doc_examples_test.dart',
    examples: _examples,
    wrap: harness,
    skip: {
      for (final file in Directory('lib').listSync(recursive: true))
        if (!_hostFiles.contains(file.uri.pathSegments.last))
          file.uri.pathSegments.last,
    },
  );
}
