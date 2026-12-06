// Every doc example of ui_core_inventory, compiled and run: each
// `/// Example:` in its file is written out below as the body of an entry, so
// an example that stops compiling fails analysis; the first test fails when it
// has an example this file lacks; the rest build each one in a bare app.
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:ui_core_inventory/ui_core_inventory.dart';

import 'behaviour_harness.dart';
import 'doc_examples.dart';

/// The inventory's file: ui_core_inventory's whole lib, and part of the source
/// tree it is made from, whose other files' examples are ui_core's and its
/// neighbours'.
const Set<String> _inventoryFiles = {'inventory.dart'};

final Map<String, DocExample> _examples = {
  'RawInventoryGallery': (context) => const RawInventoryGallery(
    inventory: RawInventory(
      look: 'Sample',
      entries: [
        RawInventoryEntry.absent(
          'FloatingActionButton',
          'A floating action button is Material vocabulary',
        ),
      ],
    ),
  ),
  'RawInventory': (context) => const RawInventory(
    look: 'Sample',
    entries: [
      RawInventoryEntry.absent(
        'FloatingActionButton',
        'A floating action button is Material vocabulary',
      ),
    ],
  ),
  'RawInventoryEntry': (context) =>
      RawInventoryEntry.present('Link', (context) => const Text('Terms')),
};

void main() {
  testDocExamples(
    self: 'test/inventory_doc_examples_test.dart',
    examples: _examples,
    wrap: harness,
    skip: {
      for (final file in Directory('lib').listSync(recursive: true))
        if (!_inventoryFiles.contains(file.uri.pathSegments.last))
          file.uri.pathSegments.last,
    },
  );
}
