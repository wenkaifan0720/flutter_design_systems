import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart'
    show BrowserContextMenu, CachingAssetBundle;

import 'package:flutter/semantics.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

import 'modal_focus.dart';
import 'preview_look.dart';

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
  runApp(Preview(lookLoaders: lookLoaders));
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
        .listen((_) {
          setState(_readLocation);
        });
  }

  void _readLocation() {
    final next = Uri.tryParse(Uri.base.fragment) ?? Uri();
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
          ? _libraries.putIfAbsent(look, load)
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
        Widget wrap(BuildContext context, Widget? navigator) {
          final media = MediaQuery.of(context);
          return MediaQuery(
            data: media.copyWith(
              textScaler: TextScaler.linear(scale),
              platformBrightness: brightness,
            ),
            child: Directionality(textDirection: direction, child: navigator!),
          );
        }

        final home = Padding(
          padding: const EdgeInsets.all(20),
          child: Align(
            alignment: params['align'] == 'top'
                ? Alignment.topCenter
                : Alignment.center,
            child: snapshot.hasError && !loading
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'The preview could not be loaded.',
                        style: TextStyle(
                          color: Color(0xff53565b),
                          fontSize: 16,
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() {
                          _libraries.remove(_lookId);
                          _lookId = null;
                          _readLocation();
                        }),
                        child: const Text('Retry'),
                      ),
                    ],
                  )
                : example != null
                ? Semantics(
                    container: true,
                    // The specimen's nodes stay its own: a text field's node
                    // keeps the field's bounds instead of taking the whole
                    // specimen's, so a click beside the field is a tap
                    // outside it, as in an app.
                    explicitChildNodes: true,
                    identifier: 'specimen-$_lookId-$path',
                    child: (path.startsWith('media/')
                        ? DefaultAssetBundle(
                            bundle: _missingCover,
                            child: Builder(builder: example),
                          )
                        : Builder(builder: example)),
                  )
                : Text(
                    loading ? 'Loading preview…' : 'Example not found.',
                    style: const TextStyle(
                      color: Color(0xff53565b),
                      fontSize: 16,
                      fontFamily: 'Roboto',
                    ),
                  ),
          ),
        );
        return _OneAppAtATime(
          app: (_lookId, look == null),
          child: look == null
              ? MaterialApp(debugShowCheckedModeBanner: false, home: home)
              : look.wrapTheme(
                  brightness,
                  params['preset'],
                  params['palette'],
                  _navigator,
                  wrap,
                  home,
                ),
        );
      },
    );
  }
}

/// [child], with a blank frame between one app and the next.
///
/// As a route appears, Flutter's web engine focuses its first text field
/// while the frame's semantics are sent, and the framework then looks for the
/// view's first focus. If the outgoing app went in the same frame, its
/// elements are deactivated but not yet unmounted: their focus nodes are still
/// in the tree with detached render objects, and the search throws. A blank
/// frame unmounts the outgoing app first.
class _OneAppAtATime extends StatefulWidget {
  const _OneAppAtATime({required this.app, required this.child});

  /// Which app [child] is; a change shows a blank frame first.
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
