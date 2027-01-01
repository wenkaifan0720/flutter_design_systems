/// Says in an app on a Mac, Windows or Linux what Flutter there keeps from a
/// screen reader. Not exported.
///
/// On a phone and in a browser the engine reads these out by itself. Here they
/// are announced:
///
/// - A live region: its words as it comes, and as they change. What changes
///   many times a second, such as a count, is said when it rests.
/// - A page, a sheet or a dialog that opens: its name. Of an alert all its
///   words, as in these systems' own.
///
/// Read in Flutter 3.47.0 and 3.50.3: accessibility_bridge.cc, which a Mac and
/// Windows share, passes on neither a live region nor the name of a route, and
/// Linux's fl_accessible_node.cc doesn't either. Once one does, this has to go
/// there: everything would be said twice.
library;

import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import 'web_semantics.dart';

/// Reads the app's semantics as they change, while a screen reader is on.
abstract final class RawDesktopSemantics {
  static bool _asked = false;
  static final Map<SemanticsOwner, _Heard> _heard = {};

  /// Whether the app runs where Flutter's engine knows a part only by its
  /// flags, such as a button's, and not by its [SemanticsRole].
  static bool get isHere =>
      !RawWebSemantics.inBrowser &&
      switch (defaultTargetPlatform) {
        TargetPlatform.macOS ||
        TargetPlatform.windows ||
        TargetPlatform.linux => true,
        _ => false,
      };

  /// Begins with it, if it hasn't yet. What is on the screen by then isn't
  /// said. Does nothing on other systems.
  static void ensure() {
    if (!isHere) return;
    if (!_asked) {
      _asked = true;
      SemanticsBinding.instance.addSemanticsEnabledListener(_find);
    }
    _find();
  }

  // What a part with a live region of its own has just announced, and when.
  static final Map<String, DateTime> _announced = {};

  static bool _isRecent(DateTime then) =>
      DateTime.now().difference(then) < const Duration(seconds: 1);

  /// Takes note of [message], which was announced: the live region that shows
  /// it isn't read as well.
  static void announced(String message) {
    if (!isHere || _heard.isEmpty) return;
    _announced
      ..removeWhere((_, then) => !_isRecent(then))
      ..[message] = DateTime.now();
  }

  static bool _wasAnnounced(String words) => _announced.entries.any(
    (one) => _isRecent(one.value) && words.contains(one.key),
  );

  // Listens to every window's semantics.
  static void _find() {
    if (!SemanticsBinding.instance.semanticsEnabled) {
      for (final heard in _heard.values) {
        heard.dispose();
      }
      return _heard.clear();
    }
    final views = {
      for (final view in RendererBinding.instance.renderViews)
        ?view.owner?.semanticsOwner: view,
    };
    _heard.removeWhere((owner, heard) {
      if (views.containsKey(owner)) return false;
      heard.dispose();
      return true;
    });
    views.forEach((owner, view) {
      if (_heard.containsKey(owner)) return;
      final heard = _heard[owner] = _Heard(owner, view);
      heard.read();
      owner.addListener(heard.read);
    });
  }
}

class _Heard {
  _Heard(this.owner, this.view);

  final SemanticsOwner owner;
  final RenderView view;

  bool _first = true;

  // What was said. What a dialog covers leaves the tree and comes back with its
  // nodes, and isn't said again.
  final Expando<String> _regions = Expando();
  final Expando<bool> _pages = Expando();

  // What is about to be said, by its node: the focus comes first, and words
  // that go on changing rest first.
  final Map<SemanticsNode, Timer> _next = {};

  void dispose() {
    for (final timer in _next.values) {
      timer.cancel();
    }
  }

  void _later(SemanticsNode node, String Function() words) {
    _next.remove(node)?.cancel();
    if (_first) return;
    _next[node] = Timer(const Duration(milliseconds: 300), () {
      _next.remove(node);
      _say(node, words());
    });
  }

  void read() {
    final root = owner.rootSemanticsNode;
    final isHere = root != null && RawDesktopSemantics.isHere;
    _next.removeWhere((node, timer) {
      if (isHere && owner.getSemanticsNode(node.id) == node) return false;
      timer.cancel();
      return true;
    });
    if (!isHere) return;
    void visit(SemanticsNode node, SemanticsNode page) {
      final flags = node.flagsCollection;
      if (flags.scopesRoute) page = node;
      if (flags.namesRoute && node.label.isNotEmpty && _pages[page] == null) {
        _pages[page] = true;
        _later(node, () => _wordsOf(page, node));
      }
      final words = flags.isLiveRegion ? node.getSemanticsData().label : null;
      if (_regions[node] != words) {
        _regions[node] = words;
        _later(
          node,
          () => words == null || RawDesktopSemantics._wasAnnounced(words)
              ? ''
              : words,
        );
      }
      node.visitChildren((child) {
        visit(child, page);
        return true;
      });
    }

    visit(root, root);
    _first = false;
  }

  // The [name] of [page], or all that an alert says: these systems read the
  // question after its title. Where the keyboard stands on the name, it has
  // been heard.
  String _wordsOf(SemanticsNode page, SemanticsNode name) {
    final heard = name.flagsCollection.isFocused == Tristate.isTrue;
    if (page.role != SemanticsRole.alertDialog) return heard ? '' : name.label;
    final words = {name.label};
    void visit(SemanticsNode node) {
      final data = node.getSemanticsData();
      // Words, and not a button or a field.
      if (data.actions == 0 && data.label.isNotEmpty) words.add(data.label);
      if (node.mergeAllDescendantsIntoThisNode) return;
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(page);
    if (heard) words.remove(name.label);
    return words.join('\n');
  }

  void _say(SemanticsNode node, String words) {
    final window = view.flutterView;
    if (words.isEmpty ||
        !window.platformDispatcher.accessibilityFeatures.supportsAnnounce) {
      return;
    }
    unawaited(
      SemanticsService.sendAnnouncement(
        window,
        words,
        node.textDirection ?? TextDirection.ltr,
      ),
    );
  }
}
