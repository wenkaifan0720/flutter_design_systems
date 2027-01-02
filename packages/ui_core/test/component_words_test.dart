// The names, buttons, fields and states that the components of several packages
// have in common, in the reader's language.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// Texts that extend RawWidgetsLocalizations itself, not the English class.
class _Bare extends RawWidgetsLocalizations {
  const _Bare();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Counting extends _Bare {
  const _Counting();

  @override
  String formatDecimal(num value, {int? fractionDigits}) => '$value';
}

Map<String, String> _said(RawWidgetsLocalizations words) => {
  'breadcrumbLabel': words.breadcrumbLabel,
  'paginationLabel': words.paginationLabel,
  'mainNavigationLabel': words.mainNavigationLabel,
  'tabBarLabel': words.tabBarLabel,
  'currentPageLabel': words.currentPageLabel,
  'currentStepLabel': words.currentStepLabel,
  'upcomingStepLabel': words.upcomingStepLabel,
  'playButtonLabel': words.playButtonLabel,
  'pauseButtonLabel': words.pauseButtonLabel,
  'sendButtonLabel': words.sendButtonLabel,
  'stopButtonLabel': words.stopButtonLabel,
  'attachFileButtonLabel': words.attachFileButtonLabel,
  'createButtonLabel': words.createButtonLabel,
  'filtersButtonLabel': words.filtersButtonLabel,
  'chooseButtonLabel': words.chooseButtonLabel,
  'gotItButtonLabel': words.gotItButtonLabel,
  'chooseFileButtonLabel': words.chooseFileButtonLabel,
  'chooseFilesButtonLabel': words.chooseFilesButtonLabel,
  'increaseButtonLabel': words.increaseButtonLabel,
  'decreaseButtonLabel': words.decreaseButtonLabel,
  'amountTooLowLabel': words.amountTooLowLabel('10'),
  'amountTooHighLabel': words.amountTooHighLabel('10'),
  'amountUnreadableLabel': words.amountUnreadableLabel,
  'numberUnreadableLabel': words.numberUnreadableLabel,
  'dateUnreadableLabel': words.dateUnreadableLabel,
  'editButtonLabel': words.editButtonLabel,
  'phoneTooShortLabel': words.phoneTooShortLabel,
  'phoneTooLongLabel': words.phoneTooLongLabel,
  'phoneUnknownLabel': words.phoneUnknownLabel,
  'phoneUnreadableLabel': words.phoneUnreadableLabel,
  'phoneWrongCountryLabel': words.phoneWrongCountryLabel,
  'countryLabel': words.countryLabel,
  'currencyLabel': words.currencyLabel,
  'increaseForLabel': words.increaseForLabel('Milk'),
  'decreaseForLabel': words.decreaseForLabel('Milk'),
  'removeForLabel': words.removeForLabel('Milk'),
  'backToLabel': words.backToLabel('Milk'),
  'selectRowLabel': words.selectRowLabel,
  'selectForLabel': words.selectForLabel('Milk'),
  'messageFieldLabel': words.messageFieldLabel,
  'messageFieldHint': words.messageFieldHint,
  'chooseOptionHint': words.chooseOptionHint,
  'commandPaletteHint': words.commandPaletteHint,
  'dropFilesLabel': words.dropFilesLabel,
  'hexColorLabel': words.hexColorLabel,
  'newLabel': words.newLabel,
  'unreadLabel': words.unreadLabel,
  'informationLabel': words.informationLabel,
  'successLabel': words.successLabel,
  'warningLabel': words.warningLabel,
  'canceledLabel': words.canceledLabel,
  'noDataLabel': words.noDataLabel,
  'noRowsLabel': words.noRowsLabel,
  'totalLabel': words.totalLabel,
  'iconLabel': words.iconLabel,
  'profileAndSettingsLabel': words.profileAndSettingsLabel,
  'sectionIndexLabel': words.sectionIndexLabel,
  'contentsLabel': words.contentsLabel,
  'pullToRefreshLabel': words.pullToRefreshLabel,
  'releaseToRefreshLabel': words.releaseToRefreshLabel,
  'dictateButtonLabel': words.dictateButtonLabel,
  'sortButtonLabel': words.sortButtonLabel,
  'notStartedLabel': words.notStartedLabel,
  'missedLabel': words.missedLabel,
  'mixedLabel': words.mixedLabel,
  'videoLabel': words.videoLabel,
  'audioLabel': words.audioLabel,
  'playbackLineLabel': words.playbackLineLabel,
  'skipBackLabel': words.skipBackLabel,
  'skipForwardLabel': words.skipForwardLabel,
  'speedLabel': words.speedLabel,
  'normalSpeedLabel': words.normalSpeedLabel,
  'muteButtonLabel': words.muteButtonLabel,
  'unmuteButtonLabel': words.unmuteButtonLabel,
  'volumeLabel': words.volumeLabel,
  'mutedLabel': words.mutedLabel,
  'subtitlesLabel': words.subtitlesLabel,
  'subtitlesOffLabel': words.subtitlesOffLabel,
  'fullScreenButtonLabel': words.fullScreenButtonLabel,
  'exitFullScreenButtonLabel': words.exitFullScreenButtonLabel,
  'liveLabel': words.liveLabel,
  'playAgainButtonLabel': words.playAgainButtonLabel,
  'chaptersLabel': words.chaptersLabel,
  'previousButtonLabel': words.previousButtonLabel,
  'nextButtonLabel': words.nextButtonLabel,
  'agendaLabel': words.agendaLabel,
  'scheduleViewLabel': words.scheduleViewLabel,
  'weekLabel': words.weekLabel,
  'freeTimeLabel': words.freeTimeLabel,
  'allDayLabel': words.allDayLabel,
  'actionFailedMessage': words.actionFailedMessage,
  'skippedLabel': words.skippedLabel,
  'cropImageLabel': words.cropImageLabel,
  'turnLeftTooltip': words.turnLeftTooltip,
  'turnRightTooltip': words.turnRightTooltip,
  'mirrorTooltip': words.mirrorTooltip,
  'straightenLabel': words.straightenLabel,
  'freeShapeLabel': words.freeShapeLabel,
  'squareShapeLabel': words.squareShapeLabel,
  'circleShapeLabel': words.circleShapeLabel,
  'leftEdgeLabel': words.leftEdgeLabel,
  'topEdgeLabel': words.topEdgeLabel,
  'rightEdgeLabel': words.rightEdgeLabel,
  'bottomEdgeLabel': words.bottomEdgeLabel,
  'horizontalPositionLabel': words.horizontalPositionLabel,
  'verticalPositionLabel': words.verticalPositionLabel,
  'zoomLabel': words.zoomLabel,
  'resetButtonLabel': words.resetButtonLabel,
  'priorityLabel': words.priorityLabel('1'),
};

const _english = {
  'breadcrumbLabel': 'Breadcrumb',
  'paginationLabel': 'Pages',
  'mainNavigationLabel': 'Main',
  'tabBarLabel': 'Tabs',
  'currentPageLabel': 'Current page',
  'currentStepLabel': 'Current',
  'upcomingStepLabel': 'To come',
  'playButtonLabel': 'Play',
  'pauseButtonLabel': 'Pause',
  'sendButtonLabel': 'Send',
  'stopButtonLabel': 'Stop',
  'attachFileButtonLabel': 'Attach a file',
  'createButtonLabel': 'New',
  'filtersButtonLabel': 'Filters',
  'chooseButtonLabel': 'Choose',
  'gotItButtonLabel': 'Got it',
  'chooseFileButtonLabel': 'Choose a file',
  'chooseFilesButtonLabel': 'Choose files',
  'increaseButtonLabel': 'Increase',
  'decreaseButtonLabel': 'Decrease',
  'amountTooLowLabel': 'Must be 10 or more',
  'amountTooHighLabel': 'Must be 10 or less',
  'amountUnreadableLabel': "Can't read this amount",
  'numberUnreadableLabel': "Can't read this number",
  'dateUnreadableLabel': "Can't read this date",
  'editButtonLabel': 'Edit',
  'phoneTooShortLabel': 'This phone number is too short',
  'phoneTooLongLabel': 'This phone number is too long',
  'phoneUnknownLabel': 'Check this phone number',
  'phoneUnreadableLabel': "Can't read the pasted phone number",
  'phoneWrongCountryLabel': "Numbers from this country can't be used here",
  'countryLabel': 'Country',
  'currencyLabel': 'Currency',
  'increaseForLabel': 'Increase Milk',
  'decreaseForLabel': 'Decrease Milk',
  'removeForLabel': 'Remove Milk',
  'backToLabel': 'Back to Milk',
  'selectRowLabel': 'Select row',
  'selectForLabel': 'Select Milk',
  'messageFieldLabel': 'Message',
  'messageFieldHint': 'Write a message',
  'chooseOptionHint': 'Choose an option',
  'commandPaletteHint': 'Type a command or search',
  'dropFilesLabel': 'Drop files here',
  'hexColorLabel': 'Hex',
  'newLabel': 'New',
  'unreadLabel': 'Unread',
  'informationLabel': 'Information',
  'successLabel': 'Success',
  'warningLabel': 'Warning',
  'canceledLabel': 'Canceled',
  'noDataLabel': 'No data',
  'noRowsLabel': 'No rows',
  'iconLabel': 'Icon',
  'totalLabel': 'Total',
  'profileAndSettingsLabel': 'Profile and settings',
  'sectionIndexLabel': 'Section index',
  'contentsLabel': 'On this page',
  'pullToRefreshLabel': 'Pull to refresh',
  'releaseToRefreshLabel': 'Release to refresh',
  'dictateButtonLabel': 'Dictate',
  'sortButtonLabel': 'Sort',
  'notStartedLabel': 'Not started',
  'missedLabel': 'Missed',
  'mixedLabel': 'mixed',
  'videoLabel': 'Video',
  'audioLabel': 'Audio',
  'playbackLineLabel': 'Position',
  'skipBackLabel': 'Skip back',
  'skipForwardLabel': 'Skip forward',
  'speedLabel': 'Speed',
  'normalSpeedLabel': 'Normal',
  'muteButtonLabel': 'Mute',
  'unmuteButtonLabel': 'Unmute',
  'volumeLabel': 'Volume',
  'mutedLabel': 'Muted',
  'subtitlesLabel': 'Subtitles',
  'subtitlesOffLabel': 'Off',
  'fullScreenButtonLabel': 'Full screen',
  'exitFullScreenButtonLabel': 'Exit full screen',
  'liveLabel': 'Live',
  'playAgainButtonLabel': 'Play again',
  'chaptersLabel': 'Chapters',
  'previousButtonLabel': 'Previous',
  'nextButtonLabel': 'Next',
  'agendaLabel': 'Agenda',
  'scheduleViewLabel': 'View',
  'weekLabel': 'Week',
  'freeTimeLabel': 'Free',
  'allDayLabel': 'All day',
  'actionFailedMessage': "That didn't work. Try again.",
  'skippedLabel': 'Skipped',
  'cropImageLabel': 'Crop image',
  'turnLeftTooltip': 'Rotate left',
  'turnRightTooltip': 'Rotate right',
  'mirrorTooltip': 'Mirror',
  'straightenLabel': 'Straighten',
  'freeShapeLabel': 'Free',
  'squareShapeLabel': 'Square',
  'circleShapeLabel': 'Circle',
  'leftEdgeLabel': 'Left edge',
  'topEdgeLabel': 'Top edge',
  'rightEdgeLabel': 'Right edge',
  'bottomEdgeLabel': 'Bottom edge',
  'horizontalPositionLabel': 'Horizontal position',
  'verticalPositionLabel': 'Vertical position',
  'zoomLabel': 'Zoom',
  'resetButtonLabel': 'Reset',
  'priorityLabel': 'Priority: 1',
};

// The English word is the language's own word too.
const _alike = {
  'cs': {'agendaLabel', 'videoLabel'},
  'de': {
    'tabBarLabel',
    'informationLabel',
    'zoomLabel',
    'videoLabel',
    'audioLabel',
    'playbackLineLabel',
    'normalSpeedLabel',
    'liveLabel',
  },
  'es': {
    'totalLabel',
    'agendaLabel',
    'zoomLabel',
    'audioLabel',
    'normalSpeedLabel',
  },
  'fil': {
    'breadcrumbLabel',
    'currencyLabel',
    'iconLabel',
    'agendaLabel',
    'scheduleViewLabel',
    'zoomLabel',
    'videoLabel',
    'audioLabel',
    'normalSpeedLabel',
    'volumeLabel',
    'fullScreenButtonLabel',
    'liveLabel',
  },
  'fr': {
    'paginationLabel',
    'pauseButtonLabel',
    'messageFieldLabel',
    'informationLabel',
    'totalLabel',
    'zoomLabel',
    'audioLabel',
    'playbackLineLabel',
    'volumeLabel',
  },
  'id': {
    'editButtonLabel',
    'totalLabel',
    'agendaLabel',
    'zoomLabel',
    'videoLabel',
    'audioLabel',
    'normalSpeedLabel',
    'volumeLabel',
  },
  'it': {'agendaLabel', 'zoomLabel', 'videoLabel', 'audioLabel', 'volumeLabel'},
  'ms': {'editButtonLabel', 'agendaLabel', 'videoLabel', 'audioLabel'},
  'nl': {
    'filtersButtonLabel',
    'weekLabel',
    'zoomLabel',
    'videoLabel',
    'audioLabel',
    'volumeLabel',
    'liveLabel',
  },
  'pt': {
    'totalLabel',
    'agendaLabel',
    'zoomLabel',
    'normalSpeedLabel',
    'volumeLabel',
  },
  'ro': {'totalLabel', 'zoomLabel', 'videoLabel', 'audioLabel'},
  'sv': {
    'informationLabel',
    'agendaLabel',
    'zoomLabel',
    'videoLabel',
    'playbackLineLabel',
    'normalSpeedLabel',
    'liveLabel',
  },
  'tr': {'videoLabel', 'normalSpeedLabel'},
  'vi': {'videoLabel'},
};

void main() {
  RawWidgetsLocalizations words(String language, [String? country]) =>
      RawWidgetsLocalizations.forLocale(Locale(language, country));

  test('English, also for a class with no texts of its own', () {
    expect(_said(const DefaultRawWidgetsLocalizations()), _english);
    expect(_said(const _Bare()), _english);
    expect(words('en', 'GB').canceledLabel, 'Cancelled');
  });

  test('every other language has its own', () {
    for (final locale in RawWidgetsLocalizations.supportedLocales) {
      if (locale.languageCode == 'en') continue;
      final alike = {
        for (final MapEntry(:key, :value) in _said(
          RawWidgetsLocalizations.forLocale(locale),
        ).entries)
          if (value == _english[key]) key,
      };
      expect(
        alike,
        _alike[locale.languageCode] ?? <String>{},
        reason: '$locale',
      );
    }
  });

  test('one English word with two meanings is two words elsewhere', () {
    expect(words('de').createButtonLabel, 'Erstellen');
    expect(words('de').newLabel, 'Neu');
    expect(words('es').chooseButtonLabel, 'Elegir');
    expect(words('es').chooseOptionHint, 'Elige una opción');
  });

  test('a name stands where the language puts it', () {
    expect(words('de').removeForLabel('Milch'), 'Milch entfernen');
    expect(words('fr').removeForLabel('Lait'), 'Supprimer Lait');
    expect(words('ru').selectForLabel('Молоко'), 'Выбрать: Молоко');
    expect(words('de').backToLabel('Milch'), 'Zurück zu Milch');
    expect(words('ar').pageNumberLabel(4), 'الصفحة ٤');
    expect(words('de').rateLabel(3, 5), 'Mit 3 von 5 bewerten');
    expect(words('en').pageNumberLabel(4), 'Page 4');
    expect(words('en').rateLabel(3, 5), 'Rate 3 of 5');
    expect(words('ja').increaseForLabel('音量'), '音量を増やす');
    expect(words('ar').decreaseForLabel('السعر'), 'تقليل السعر');
  });

  test('nights and days take the form of their count', () {
    Iterable<String> nights(String language, List<int> counts) =>
        counts.map(words(language).nightCountLabel);
    Iterable<String> days(String language, List<int> counts) =>
        counts.map(words(language).relativeDayLabel);
    expect(nights('en', [1, 2]), ['1 night', '2 nights']);
    expect(nights('ru', [1, 3, 5, 21]), [
      '1 ночь',
      '3 ночи',
      '5 ночей',
      '21 ночь',
    ]);
    expect(nights('ar', [1, 2, 3, 11]), [
      'ليلة واحدة',
      'ليلتان',
      '٣ ليالٍ',
      '١١ ليلة',
    ]);
    expect(nights('ro', [1, 3, 20]), ['O noapte', '3 nopți', '20 de nopți']);
    expect(days('en', [-3, -1, 0, 1, 3]), [
      '3 days ago',
      'Yesterday',
      'Today',
      'Tomorrow',
      'In 3 days',
    ]);
    expect(days('de', [-3, -1, 0, 1, 3]), [
      'Vor 3 Tagen',
      'Gestern',
      'Heute',
      'Morgen',
      'In 3 Tagen',
    ]);
    expect(days('uk', [-5, -2, 2, 5]), [
      '5 днів тому',
      '2 дні тому',
      'Через 2 дні',
      'Через 5 днів',
    ]);
    expect(days('ar', [-2, 0, 2, 4]), [
      'قبل يومين',
      'اليوم',
      'خلال يومين',
      'خلال ٤ أيام',
    ]);
    expect([0, 1, 4].map(words('ru').eventCountLabel), [
      'Нет событий',
      '1 событие',
      '4 события',
    ]);
    expect([1, 3].map(words('he').moreCountLabel), ['עוד אחד', 'עוד 3']);
    expect([1, 3].map(words('de').dayCountLabel), ['1 Tag', '3 Tage']);
    expect(const _Counting().eventCountLabel(0), 'No events');
    expect(const _Counting().nightCountLabel(1), '1 night');
    expect(const _Counting().relativeDayLabel(-4), '4 days ago');
  });

  test('the texts around a refresh say it with one word', () {
    // The stem that all of a language's texts for it have in common.
    const stems = {
      'de': 'ktualisier',
      'es': 'ctualiza',
      'fr': 'ctualis',
      'ja': '更新',
      'pl': 'śwież',
      'tr': 'enile',
      'zh': '刷新',
    };
    for (final MapEntry(key: language, value: stem) in stems.entries) {
      final it = words(language);
      for (final text in [
        it.refreshLabel,
        it.pullToRefreshLabel,
        it.releaseToRefreshLabel,
      ]) {
        expect(text, contains(stem), reason: language);
      }
    }
  });
}
