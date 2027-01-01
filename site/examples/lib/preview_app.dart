import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart'
    show BrowserContextMenu, CachingAssetBundle;

import 'package:flutter/semantics.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stint_core/stint_core.dart' show LookAdjustments, StyleFonts;
import 'package:web/web.dart' as web;

import 'in_turn.dart';
import 'modal_focus.dart';
import 'page_ground_web.dart';
import 'preview_look.dart';
import 'preview_page.dart';
import 'preview_platform.dart';
import 'preview_status.dart';

class _MissingCoverBundle extends CachingAssetBundle {
  _MissingCoverBundle(this.parent);
  final AssetBundle parent;
  @override
  Future<ByteData> load(String key) async {
    if (key == 'assets/media/remote.json') {
      return ByteData.sublistView(
        Uint8List.fromList(utf8.encode('{"slots":{}}')),
      );
    }
    if (key == 'assets/media/route-guide.jpg') {
      throw FlutterError('The example has no cover image.');
    }
    return parent.load(key);
  }
}

void runPreview(Map<String, Future<PreviewLook> Function()> lookLoaders) {
  // The fragment addresses the specimen. Opening a modal uses an in-app
  // Navigator and must leave that public address intact.
  setUrlStrategy(null);
  WidgetsFlutterBinding.ensureInitialized();
  // A right click or a long press in a text field opens the design system's
  // own menu, as it does in an app, instead of the browser's.
  if (kIsWeb) BrowserContextMenu.disableContextMenu().ignore();
  answerModalFocus();
  runApp(onPage(Preview(lookLoaders: lookLoaders)));
}

class Preview extends StatefulWidget {
  const Preview({required this.lookLoaders, super.key});

  final Map<String, Future<PreviewLook> Function()> lookLoaders;

  @override
  State<Preview> createState() => _PreviewState();
}

class _PreviewState extends State<Preview> {
  // Semantics is off, as in any Flutter web app until a screen reader asks
  // for it with Flutter's own "Enable accessibility" button. The site's Screen
  // reader mode asks for it up front: ?a11y=1 in the preview's address.
  final SemanticsHandle? _semantics = Uri.base.queryParameters['a11y'] == '1'
      ? SemanticsBinding.instance.ensureSemantics()
      : null;
  final _libraries = <String, Future<PreviewLook>>{};
  // The typefaces of the styles of each look that is loaded.
  final _styleFonts = <String, StyleFonts?>{};
  late final StreamSubscription<web.Event> _locationChanges;
  Uri _route = Uri();
  var _navigator = GlobalKey<NavigatorState>();
  String? _lookId;
  late final _missingCover = _MissingCoverBundle(
    DefaultAssetBundle.of(context),
  );
  Future<PreviewLook>? _library;

  @override
  void initState() {
    super.initState();
    _readLocation();
    _locationChanges = web.EventStreamProviders.hashChangeEvent
        .forTarget(web.window)
        .listen((_) async {
          final look = _address.pathSegments.firstOrNull;
          if (!_hasFonts(look)) await _loadFonts(look);
          if (mounted) setState(_readLocation);
        });
  }

  Uri get _address => Uri.tryParse(Uri.base.fragment) ?? Uri();

  // Whether the typefaces of the preset in the address are there.
  bool _hasFonts(String? look) =>
      _styleFonts[look]?.has(_address.queryParameters['preset']) ?? true;

  // Loads them, and the next ones where the address names another preset by
  // then. Without them the preset is drawn in a typeface of the browser's.
  Future<void> _loadFonts(String? look) async {
    try {
      while (!_hasFonts(look)) {
        await _styleFonts[look]!.load(_address.queryParameters['preset']);
      }
    } catch (_) {}
  }

  Future<PreviewLook> _load(
    String id,
    Future<PreviewLook> Function() load,
  ) async {
    final look = await load();
    _styleFonts[id] = look.styleFonts;
    await _loadFonts(id);
    return look;
  }

  void _readLocation() {
    final next = _address;
    final paletteChanged = [
      'theme',
      'palette',
      'preset',
    ].any((key) => next.queryParameters[key] != _route.queryParameters[key]);
    // Modal helpers capture a look's palette when pushing the route.
    if (next.path != _route.path ||
        (paletteChanged && (_navigator.currentState?.canPop() ?? false))) {
      _navigator = GlobalKey<NavigatorState>();
    }
    _route = next;
    final look = _route.pathSegments.firstOrNull;
    if (look != _lookId) {
      _lookId = look;
      final load = widget.lookLoaders[look];
      _library = look != null && load != null
          ? _libraries.putIfAbsent(look, () => inTurn(() => _load(look, load)))
          : null;
    }
  }

  @override
  void dispose() {
    _locationChanges.cancel();
    _semantics?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final params = _route.queryParameters;
    final night = (params['brightness'] ?? params['theme']) == 'night';
    final brightness = night ? Brightness.dark : Brightness.light;
    final scale = params['scale'] == '2' ? 2.0 : 1.0;
    final direction = params['dir'] == 'rtl'
        ? TextDirection.rtl
        : TextDirection.ltr;
    final path = _route.pathSegments.skip(1).join('/');

    return FutureBuilder<PreviewLook>(
      future: _library,
      builder: (context, snapshot) {
        final loading = snapshot.connectionState == ConnectionState.waiting;
        final look = loading ? null : snapshot.data;
        final example = look?.examples[path];
        final alignment = params['align'] == 'top'
            ? Alignment.topCenter
            : Alignment.center;
        final app = _OneAppAtATime(
          app: (_lookId, _navigator, example == null),
          child: example == null
              ? MaterialApp(
                  debugShowCheckedModeBanner: false,
                  home: PreviewStatus(
                    loading
                        ? 'Loading preview…'
                        : snapshot.hasError
                        ? 'The preview could not be loaded.'
                        : 'Example not found.',
                    night: night,
                    alignment: alignment,
                    onRetry: snapshot.hasError && !loading
                        ? () => setState(() {
                            _libraries.remove(_lookId);
                            _lookId = null;
                            _readLocation();
                          })
                        : null,
                  ),
                )
              : PreviewPage(
                  look: look!,
                  component: path.split('/').first,
                  example: path.startsWith('media/')
                      ? (_) => DefaultAssetBundle(
                          bundle: _missingCover,
                          child: Builder(builder: example),
                        )
                      : example,
                  navigator: _navigator,
                  brightness: brightness,
                  preset: params['preset'],
                  palette: params['palette'],
                  scale: scale,
                  direction: direction,
                  alignment: alignment,
                  identifier: 'specimen-$_lookId-$path',
                ),
        );
        return previewOn(
          previewPlatform(params, android: look?.android ?? false),
          adjusted: LookAdjustments.parse(params['adjust']),
          child: app,
        );
      },
    );
  }
}

/// [child], with a blank frame between one app or example and the next.
///
/// As a route appears, Flutter's web engine focuses its first control while the
/// frame's semantics are sent, and the framework then looks for the view's
/// first focus. What went in the same frame is deactivated but not yet
/// unmounted: its focus nodes are still in the tree with detached render
/// objects, and the search throws (flutter/flutter#194056). A blank frame
/// unmounts it first.
class _OneAppAtATime extends StatefulWidget {
  const _OneAppAtATime({required this.app, required this.child});

  /// Which app and example [child] is; a change shows a blank frame first.
  final Object app;

  final Widget child;

  @override
  State<_OneAppAtATime> createState() => _OneAppAtATimeState();
}

class _OneAppAtATimeState extends State<_OneAppAtATime> {
  late Object _shown = widget.app;

  @override
  Widget build(BuildContext context) {
    if (widget.app == _shown) return widget.child;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _shown = widget.app);
    });
    return const SizedBox.shrink();
  }
}
