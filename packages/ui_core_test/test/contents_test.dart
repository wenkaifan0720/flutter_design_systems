// The check of a page's contents passes a list and a menu drawn by hand on
// ui_core's RawContents.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/contents.dart';

import 'behaviour_harness.dart';

Widget _list(RawContentsDetails contents, {ValueChanged<Object>? onShown}) =>
    RawContentsList(
      contents: contents,
      onShown: onShown,
      entryBuilder: (context, entry, states) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(entry.label),
      ),
    );

Widget _contents(Widget page) => RawContents(
  sideBuilder: (context, contents) =>
      SizedBox(width: 200, child: _list(contents)),
  topBuilder: (context, contents) => RawContentsMenu(
    contents: contents,
    pagePadding: 20,
    buttonBuilder: (context, anchor, margin) => RawButton(
      onPressed: anchor.toggle,
      expanded: anchor.isOpen,
      builder: (context, states, _) => Padding(
        padding: EdgeInsets.symmetric(horizontal: margin, vertical: 12),
        child: RawContentsTitle(contents: contents),
      ),
    ),
    overlayBuilder: (context, info) => ColoredBox(
      color: const Color(0xFFFFFFFF),
      child: SingleChildScrollView(
        child: _list(contents, onShown: (_) => info.close()),
      ),
    ),
  ),
  child: page,
);

void main() {
  testContents(
    app: harness,
    contents: _contents,
    heading: (title) => RawContentsHeading(label: title, child: Text(title)),
    pagePadding: 20,
  );
}
