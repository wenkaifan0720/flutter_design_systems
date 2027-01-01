// The words the large parts say by themselves: a slide and a hold, the image
// viewer, the board and suggested text, in the reader's language.
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// Words that extend RawWidgetsLocalizations itself, not the English.
class _Bare extends RawWidgetsLocalizations {
  const _Bare();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Map<String, String> _said(RawWidgetsLocalizations words) => {
  'hold': words.keepHoldingLabel,
  'press': words.pressToConfirmLabel('Space'),
  'previous': words.previousImageTooltip,
  'next': words.nextImageTooltip,
  'zoomIn': words.zoomInTooltip,
  'zoomOut': words.zoomOutTooltip,
  'image': words.imageErrorLabel,
  'pickUp': words.boardPickUpLabel,
  'start': words.dragStartLabel,
  'end': words.dragEndLabel,
  'left': words.dockLeftOfLabel('§'),
  'right': words.dockRightOfLabel('§'),
  'above': words.dockAboveLabel('§'),
  'below': words.dockBelowLabel('§'),
  'leftEdge': words.dockLeftEdgeLabel,
  'rightEdge': words.dockRightEdgeLabel,
  'bottomEdge': words.dockBottomEdgeLabel,
  'up': words.boardPickedUpLabel,
  'down': words.boardPutDownLabel,
  'back': words.boardPutBackLabel,
  'to': words.boardMoveToLabel('§'),
  'hint': words.boardItemHint('Space'),
  'suggestion': words.suggestionLabel('§'),
  'use': words.useSuggestionLabel,
};

void main() {
  final english = _said(const DefaultRawWidgetsLocalizations());

  test('words that have none of their own are English', () {
    expect(_said(const _Bare()), english);
  });

  test('every other language has its own', () {
    for (final locale in RawWidgetsLocalizations.supportedLocales) {
      if (locale.languageCode == 'en') continue;
      final said = _said(RawWidgetsLocalizations.forLocale(locale));
      for (final MapEntry(:key, :value) in said.entries) {
        expect(value, isNot(english[key]), reason: '$locale $key');
        expect(value.trim(), isNotEmpty, reason: '$locale $key');
      }
      for (final key in [
        'to',
        'suggestion',
        'left',
        'right',
        'above',
        'below',
      ]) {
        expect(said[key], contains('§'), reason: '$locale $key');
      }
      for (final key in ['press', 'hint']) {
        expect(said[key], contains('Space'), reason: '$locale $key');
      }
    }
  });
}
