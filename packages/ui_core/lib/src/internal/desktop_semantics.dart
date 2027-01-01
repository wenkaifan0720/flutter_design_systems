/// Announces on a Mac, Windows and Linux what Flutter there keeps from a screen
/// reader. Not exported.
///
/// A live region is read as it comes and as it changes, once it rests. Of a
/// page, a sheet or a dialog that opens the name is read, and of an alert all
/// its text, as in these systems' own.
library;

// Read in Flutter 3.47.0 and 3.50.3: accessibility_bridge.cc, which a Mac and
// Windows share, passes on neither a live region nor the name of a route, and
// Linux's fl_accessible_node.cc doesn't either. On a phone and in a browser the
// engine reads them. Once it does here, this has to go for that system, or
// everything is said twice.

import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import 'mac_reader.dart';
import 'web_semantics.dart';

/// Reads the app's semantics as they change, while a screen reader is on.
abstract final class RawDesktopSemantics {
  static bool _asked = false;
  static final Map<SemanticsOwner, _Heard> _heard = {};

  /// Whether the app runs where Flutter's engine knows a control only by its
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
  // nodes, and isn't said again. A page that came without a name or a heading
  // is false.
  final Expando<String> _regions = Expando();
  final Expando<bool> _pages = Expando();

  // What is about to be said, by its node: the focus comes first, and words
  // that go on changing rest first.
  final Map<SemanticsNode, Timer> _next = {};

  late final MacReader _reader = MacReader(owner);
  MacReader? get _mac =>
      defaultTargetPlatform == TargetPlatform.macOS ? _reader : null;

  void dispose() {
    for (final timer in _next.values) {
      timer.cancel();
    }
    _reader.dispose();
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
    // The first heading of each page that came without a name, or null before
    // one: a page that is still empty isn't in it.
    final headings = <SemanticsNode, SemanticsNode?>{};
    final fields = <SemanticsNode>{};
    SemanticsNode? whole;
    void visit(SemanticsNode node, SemanticsNode page, String around) {
      final flags = node.flagsCollection;
      if (flags.scopesRoute) page = node;
      // What is merged is a part of the node that takes it in.
      if (!node.isMergedIntoParent) whole = node;
      if (flags.isTextField && !flags.isReadOnly) fields.add(whole!);
      if (page != root && node.label.isNotEmpty && _pages[page] == null) {
        headings[page] ??= flags.isHeader ? node : null;
      }
      if (flags.namesRoute && node.label.isNotEmpty && _pages[page] != true) {
        _pages[page] = true;
        // A page in a page of its name is the same one.
        if (node.label != around) _later(node, () => _wordsOf(page, node));
        around = node.label;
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
        visit(child, page, around);
        return true;
      });
    }

    visit(root, root, '');
    headings.forEach((page, heading) {
      if (_pages[page] != null) return;
      _pages[page] = heading != null;
      if (heading != null) _later(heading, () => _wordsOf(page, heading));
    });
    _mac?.fields(fields);
    _first = false;
  }

  // The [name] of [page], or all that an alert says: these systems read the
  // question after its title. Where the keyboard stands on the name, it has
  // been heard. Windows also reads the group of that name with what has the
  // keyboard in it. A Mac goes to the group by itself where nothing else is
  // left, but not if somebody types in it. (As NVDA and VoiceOver said it;
  // Linux's Orca wasn't asked.)
  String _wordsOf(SemanticsNode page, SemanticsNode name) {
    final heard =
        _hasFocus(name) ||
        _hasFocus(page) && page.label == name.label ||
        switch (defaultTargetPlatform) {
          TargetPlatform.windows => _holds(name, _hasFocus),
          TargetPlatform.macOS =>
            _isAlone(name) &&
                !_holds(
                  name,
                  (node) => _hasFocus(node) && node.flagsCollection.isTextField,
                ),
          _ => false,
        };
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

  static bool _hasFocus(SemanticsNode node) =>
      node.flagsCollection.isFocused == Tristate.isTrue;

  static bool _holds(SemanticsNode node, bool Function(SemanticsNode) test) {
    if (test(node)) return true;
    var holds = false;
    node.visitChildren((child) => !(holds = _holds(child, test)));
    return holds;
  }

  // Whether nothing is beside [node] but what closes it.
  static bool _isAlone(SemanticsNode node) {
    for (var on = node; on.parent != null; on = on.parent!) {
      var isAlone = true;
      on.parent!.visitChildren((other) {
        return isAlone = other == on || !_holds(other, _isSomething);
      });
      if (!isAlone) return false;
    }
    return true;
  }

  static bool _isSomething(SemanticsNode node) {
    final data = node.getSemanticsData();
    return !data.hasAction(SemanticsAction.dismiss) &&
        (data.actions != 0 || data.label.isNotEmpty || data.value.isNotEmpty);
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
