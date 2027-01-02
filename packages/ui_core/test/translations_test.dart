import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core/src/internal/localizations_data.dart';

// Each message's RawWidgetsLocalizations member, by its name in the tables, with
// the values a test fills its placeholders with.
final Map<String, String Function(RawWidgetsLocalizations l)> _words = {
  'cancelButtonLabel': (l) => l.cancelButtonLabel,
  'okButtonLabel': (l) => l.okButtonLabel,
  'closeButtonLabel': (l) => l.closeButtonLabel,
  'clearButtonTooltip': (l) => l.clearButtonTooltip,
  'backButtonTooltip': (l) => l.backButtonTooltip,
  'deleteButtonTooltip': (l) => l.deleteButtonTooltip,
  'moreButtonTooltip': (l) => l.moreButtonTooltip,
  'showMenuTooltip': (l) => l.showMenuTooltip,
  'showMenuForLabel': (l) => l.showMenuForLabel('Milk'),
  'searchFieldLabel': (l) => l.searchFieldLabel,
  'modalBarrierDismissLabel': (l) => l.modalBarrierDismissLabel,
  'currentDateLabel': (l) => l.currentDateLabel,
  'previousMonthTooltip': (l) => l.previousMonthTooltip,
  'nextMonthTooltip': (l) => l.nextMonthTooltip,
  'previousPageTooltip': (l) => l.previousPageTooltip,
  'nextPageTooltip': (l) => l.nextPageTooltip,
  'collapsedIconTapHint': (l) => l.collapsedIconTapHint,
  'expandedIconTapHint': (l) => l.expandedIconTapHint,
  'showMoreLabel': (l) => l.showMoreLabel,
  'showLessLabel': (l) => l.showLessLabel,
  'selectedLabel': (l) => l.selectedLabel,
  'loadingLabel': (l) => l.loadingLabel,
  'noResultsLabel': (l) => l.noResultsLabel,
  'retryButtonLabel': (l) => l.retryButtonLabel,
  'doneButtonLabel': (l) => l.doneButtonLabel,
  'confirmButtonLabel': (l) => l.confirmButtonLabel,
  'positionLabel': (l) => l.positionLabel(2, 5),
  'carouselLabel': (l) => l.carouselLabel,
  'carouselSlideLabel': (l) => l.carouselSlideLabel(1, 5),
  'colorAreaLabel': (l) => l.colorAreaLabel,
  'colorChannelHue': (l) => l.colorChannelLabel(RawColorChannel.hue),
  'colorChannelSaturation': (l) =>
      l.colorChannelLabel(RawColorChannel.saturation),
  'colorChannelBrightness': (l) =>
      l.colorChannelLabel(RawColorChannel.brightness),
  'colorChannelAlpha': (l) => l.colorChannelLabel(RawColorChannel.alpha),
  'commandPaletteLabel': (l) => l.commandPaletteLabel,
  'commandPaletteBarrierLabel': (l) => l.commandPaletteBarrierLabel,
  'sortedAscendingHint': (l) =>
      l.dataTableSortedHint(RawSortDirection.ascending),
  'sortedDescendingHint': (l) =>
      l.dataTableSortedHint(RawSortDirection.descending),
  'requiredHint': (l) => l.requiredHint,
  'showPasswordLabel': (l) => l.showPasswordLabel,
  'hidePasswordLabel': (l) => l.hidePasswordLabel,
  'menuBarLabel': (l) => l.menuBarLabel,
  'refreshLabel': (l) => l.refreshLabel,
  'refreshingMessage': (l) => l.refreshingMessage,
  'refreshedMessage': (l) => l.refreshedMessage,
  'rangeSliderStartLabel': (l) => l.rangeSliderStartLabel,
  'rangeSliderEndLabel': (l) => l.rangeSliderEndLabel,
  'reorderableListMovedMessage': (l) =>
      l.reorderableListMovedMessage('Milk', 2, 5),
  'sideSheetBarrierLabel': (l) => l.sideSheetBarrierLabel,
  'splitButtonMenuLabel': (l) => l.splitButtonMenuLabel,
  'splitViewHandleLabel': (l) => l.splitViewHandleLabel,
  'tagInputDeleteLabel': (l) => l.tagInputDeleteLabel,
  'toasterRegionLabel': (l) => l.toasterRegionLabel,
  'treeLevelHint': (l) => l.treeLevelHint(3, 2, 5),
  // Confirming, an image viewer, a board, suggested text.
  'keepHoldingLabel': (l) => l.keepHoldingLabel,
  'pressToConfirmLabel': (l) => l.pressToConfirmLabel('Enter'),
  'timeLeftLabel': (l) => l.timeLeftLabel(const Duration(seconds: 72)),
  'previousImageTooltip': (l) => l.previousImageTooltip,
  'nextImageTooltip': (l) => l.nextImageTooltip,
  'zoomInTooltip': (l) => l.zoomInTooltip,
  'zoomOutTooltip': (l) => l.zoomOutTooltip,
  'tableColumnWiderLabel': (l) => l.tableColumnWiderLabel,
  'tableColumnNarrowerLabel': (l) => l.tableColumnNarrowerLabel,
  'tableMenuHideLabel': (l) => l.tableMenuHideLabel('Done'),
  'tableMenuShowAllLabel': (l) => l.tableMenuShowAllLabel,
  'tableMenuLabel': (l) => l.tableMenuLabel,
  'tableColumnHideLabel': (l) => l.tableColumnHideLabel,
  'tableColumnsChooseLabel': (l) => l.tableColumnsChooseLabel,
  'tableColumnHiddenMessage': (l) => l.tableColumnHiddenMessage('Done'),
  'tableColumnShownMessage': (l) => l.tableColumnShownMessage('Done'),
  'imageErrorLabel': (l) => l.imageErrorLabel,
  'boardPickUpLabel': (l) => l.boardPickUpLabel,
  'dragStartLabel': (l) => l.dragStartLabel,
  'dragEndLabel': (l) => l.dragEndLabel,
  'dockLeftOfLabel': (l) => l.dockLeftOfLabel('Done'),
  'dockRightOfLabel': (l) => l.dockRightOfLabel('Done'),
  'dockAboveLabel': (l) => l.dockAboveLabel('Done'),
  'dockBelowLabel': (l) => l.dockBelowLabel('Done'),
  'boardPickedUpLabel': (l) => l.boardPickedUpLabel,
  'boardPutDownLabel': (l) => l.boardPutDownLabel,
  'boardPutBackLabel': (l) => l.boardPutBackLabel,
  'boardMoveToLabel': (l) => l.boardMoveToLabel('Done'),
  'boardItemHint': (l) => l.boardItemHint('Enter'),
  'suggestionLabel': (l) => l.suggestionLabel('for you'),
  'useSuggestionLabel': (l) => l.useSuggestionLabel,
  // A text field's menus (RawTextSelectionMenu, RawTextField).
  'cutButtonLabel': (l) => l.cutButtonLabel,
  'copyButtonLabel': (l) => l.copyButtonLabel,
  'pasteButtonLabel': (l) => l.pasteButtonLabel,
  'undoButtonLabel': (l) => l.undoButtonLabel,
  'redoButtonLabel': (l) => l.redoButtonLabel,
  'selectAllButtonLabel': (l) => l.selectAllButtonLabel,
  'lookUpButtonLabel': (l) => l.lookUpButtonLabel,
  'searchWebButtonLabel': (l) => l.searchWebButtonLabel,
  'shareButtonLabel': (l) => l.shareButtonLabel,
  'scanTextButtonLabel': (l) => l.scanTextButtonLabel,
  'noSpellCheckReplacementsLabel': (l) => l.noSpellCheckReplacementsLabel,
  // A shortcut's keys (rawShortcutKeys).
  'keyboardKeyAlt': (l) => l.keyboardKeyAlt,
  'keyboardKeyControl': (l) => l.keyboardKeyControl,
  'keyboardKeyShift': (l) => l.keyboardKeyShift,
  'keyboardKeyMeta': (l) => l.keyboardKeyMeta,
  'keyboardKeyMetaWindows': (l) => l.keyboardKeyMetaWindows,
  'keyboardKeyMetaMacOs': (l) => l.keyboardKeyMetaMacOs,
  'keyboardKeyBackspace': (l) => l.keyboardKeyBackspace,
  'keyboardKeyDelete': (l) => l.keyboardKeyDelete,
  'keyboardKeyEnd': (l) => l.keyboardKeyEnd,
  'keyboardKeyEscape': (l) => l.keyboardKeyEscape,
  'keyboardKeyHome': (l) => l.keyboardKeyHome,
  'keyboardKeyInsert': (l) => l.keyboardKeyInsert,
  'keyboardKeyPageDown': (l) => l.keyboardKeyPageDown,
  'keyboardKeyPageUp': (l) => l.keyboardKeyPageUp,
  'keyboardKeySpace': (l) => l.keyboardKeySpace,
  'keyboardKeyOption': (l) => l.keyboardKeyOption,
  'keyboardKeyEnter': (l) => l.keyboardKeyEnter,
  'keyboardKeyTab': (l) => l.keyboardKeyTab,
  // A search that failed (RawCombobox.errorBuilder).
  'searchFailedMessage': (l) => l.searchFailedMessage,
  'oneTimeCodeLabel': (l) => l.oneTimeCodeLabel,
  'chartValueHeader': (l) => l.chartValueHeader,
  'chartShareHeader': (l) => l.chartShareHeader,
  'alertDialogLabel': (l) => l.alertDialogLabel,
  'bottomSheetLabel': (l) => l.bottomSheetLabel,
  'dialogLabel': (l) => l.dialogLabel,
  'drawerLabel': (l) => l.drawerLabel,
  'dragHandleLabel': (l) => l.dragHandleLabel,
  'tabLabel': (l) => l.tabLabel(tabIndex: 2, tabCount: 5),
  // Material's words of date and time pickers, a popup menu, a scrim and a
  // close button (material_words_test.dart).
  'calendarModeButtonLabel': (l) => l.calendarModeButtonLabel,
  'closeButtonTooltip': (l) => l.closeButtonTooltip,
  'dateRangeEndLabel': (l) => l.dateRangeEndLabel,
  'dateRangePickerHelpText': (l) => l.dateRangePickerHelpText,
  'dateRangeStartLabel': (l) => l.dateRangeStartLabel,
  'dialModeButtonLabel': (l) => l.dialModeButtonLabel,
  'inputDateModeButtonLabel': (l) => l.inputDateModeButtonLabel,
  'inputTimeModeButtonLabel': (l) => l.inputTimeModeButtonLabel,
  'invalidDateRangeLabel': (l) => l.invalidDateRangeLabel,
  'popupMenuLabel': (l) => l.popupMenuLabel,
  'scrimLabel': (l) => l.scrimLabel,
  'selectYearSemanticsLabel': (l) => l.selectYearSemanticsLabel,
  'timePickerHourModeAnnouncement': (l) => l.timePickerHourModeAnnouncement,
  'timePickerInputHelpText': (l) => l.timePickerInputHelpText,
  'timePickerMinuteModeAnnouncement': (l) => l.timePickerMinuteModeAnnouncement,
  'unspecifiedDate': (l) => l.unspecifiedDate,
  ..._valueWords,
};

final Map<String, String Function(RawWidgetsLocalizations l)> _valueWords = {
  'anteMeridiemAbbreviation': (l) => l.anteMeridiemAbbreviation,
  'postMeridiemAbbreviation': (l) => l.postMeridiemAbbreviation,
  'timePickerHourLabel': (l) => l.timePickerHourLabel,
  'timePickerMinuteLabel': (l) => l.timePickerMinuteLabel,
  'datePickerHelpText': (l) => l.datePickerHelpText,
  'timePickerDialHelpText': (l) => l.timePickerDialHelpText,
  'dateFieldYearLabel': (l) => l.dateFieldYearLabel,
  'dateFieldMonthLabel': (l) => l.dateFieldMonthLabel,
  'dateFieldDayLabel': (l) => l.dateFieldDayLabel,
  'timeFieldSecondLabel': (l) => l.timeFieldSecondLabel,
  'timeFieldDayPeriodLabel': (l) => l.timeFieldDayPeriodLabel,
  'dateFieldYearPlaceholder': (l) => l.dateFieldYearPlaceholder,
  'dateFieldMonthPlaceholder': (l) => l.dateFieldMonthPlaceholder,
  'dateFieldDayPlaceholder': (l) => l.dateFieldDayPlaceholder,
  'dateOutOfRangeLabel': (l) => l.dateOutOfRangeLabel,
  'emptyValueLabel': (l) => l.emptyValueLabel,
  'errorLabel': (l) => l.errorLabel,
  // The small parts for change (parts_words_test.dart).
  for (final state in RawWorkState.values)
    'work${state.name[0].toUpperCase()}${state.name.substring(1)}Label': (l) =>
        l.workStateLabel(state),
  'followEndLabel': (l) => l.followEndLabel,
  'showSidebarTooltip': (l) => l.showSidebarTooltip,
  'hideSidebarTooltip': (l) => l.hideSidebarTooltip,
  // The names, buttons, fields and states of components
  // (component_words_test.dart).
  'breadcrumbLabel': (l) => l.breadcrumbLabel,
  'paginationLabel': (l) => l.paginationLabel,
  'mainNavigationLabel': (l) => l.mainNavigationLabel,
  'tabBarLabel': (l) => l.tabBarLabel,
  'currentPageLabel': (l) => l.currentPageLabel,
  'currentStepLabel': (l) => l.currentStepLabel,
  'upcomingStepLabel': (l) => l.upcomingStepLabel,
  'playButtonLabel': (l) => l.playButtonLabel,
  'pauseButtonLabel': (l) => l.pauseButtonLabel,
  'sendButtonLabel': (l) => l.sendButtonLabel,
  'stopButtonLabel': (l) => l.stopButtonLabel,
  'attachFileButtonLabel': (l) => l.attachFileButtonLabel,
  'createButtonLabel': (l) => l.createButtonLabel,
  'filtersButtonLabel': (l) => l.filtersButtonLabel,
  'chooseButtonLabel': (l) => l.chooseButtonLabel,
  'gotItButtonLabel': (l) => l.gotItButtonLabel,
  'chooseFileButtonLabel': (l) => l.chooseFileButtonLabel,
  'chooseFilesButtonLabel': (l) => l.chooseFilesButtonLabel,
  'increaseButtonLabel': (l) => l.increaseButtonLabel,
  'decreaseButtonLabel': (l) => l.decreaseButtonLabel,
  'amountTooLowLabel': (l) => l.amountTooLowLabel('10'),
  'amountTooHighLabel': (l) => l.amountTooHighLabel('10'),
  'amountUnreadableLabel': (l) => l.amountUnreadableLabel,
  'numberUnreadableLabel': (l) => l.numberUnreadableLabel,
  'dateUnreadableLabel': (l) => l.dateUnreadableLabel,
  'editButtonLabel': (l) => l.editButtonLabel,
  'expandedLabel': (l) => l.expandedLabel,
  'collapsedLabel': (l) => l.collapsedLabel,
  'phoneTooShortLabel': (l) => l.phoneTooShortLabel,
  'phoneTooLongLabel': (l) => l.phoneTooLongLabel,
  'phoneUnknownLabel': (l) => l.phoneUnknownLabel,
  'phoneUnreadableLabel': (l) => l.phoneUnreadableLabel,
  'phoneWrongCountryLabel': (l) => l.phoneWrongCountryLabel,
  'countryLabel': (l) => l.countryLabel,
  'currencyLabel': (l) => l.currencyLabel,
  'increaseForLabel': (l) => l.increaseForLabel('Milk'),
  'decreaseForLabel': (l) => l.decreaseForLabel('Milk'),
  'removeForLabel': (l) => l.removeForLabel('Milk'),
  'backToLabel': (l) => l.backToLabel('Milk'),
  'rowLimitLabel': (l) => l.rowLimitLabel(10000),
  'saveFailedMessage': (l) => l.saveFailedMessage,
  'pageNumberLabel': (l) => l.pageNumberLabel(4),
  'rateLabel': (l) => l.rateLabel(3, 5),
  'selectRowLabel': (l) => l.selectRowLabel,
  'selectForLabel': (l) => l.selectForLabel('Milk'),
  'messageFieldLabel': (l) => l.messageFieldLabel,
  'messageFieldHint': (l) => l.messageFieldHint,
  'chooseOptionHint': (l) => l.chooseOptionHint,
  'commandPaletteHint': (l) => l.commandPaletteHint,
  'dropFilesLabel': (l) => l.dropFilesLabel,
  'hexColorLabel': (l) => l.hexColorLabel,
  'newLabel': (l) => l.newLabel,
  'unreadLabel': (l) => l.unreadLabel,
  'informationLabel': (l) => l.informationLabel,
  'successLabel': (l) => l.successLabel,
  'warningLabel': (l) => l.warningLabel,
  'canceledLabel': (l) => l.canceledLabel,
  'noDataLabel': (l) => l.noDataLabel,
  'noRowsLabel': (l) => l.noRowsLabel,
  'iconLabel': (l) => l.iconLabel,
  'totalLabel': (l) => l.totalLabel,
  'profileAndSettingsLabel': (l) => l.profileAndSettingsLabel,
  'sectionIndexLabel': (l) => l.sectionIndexLabel,
  'contentsLabel': (l) => l.contentsLabel,
  'pullToRefreshLabel': (l) => l.pullToRefreshLabel,
  'releaseToRefreshLabel': (l) => l.releaseToRefreshLabel,
  'dictateButtonLabel': (l) => l.dictateButtonLabel,
  'sortButtonLabel': (l) => l.sortButtonLabel,
  'notStartedLabel': (l) => l.notStartedLabel,
  'missedLabel': (l) => l.missedLabel,
  'mixedLabel': (l) => l.mixedLabel,
  'videoLabel': (l) => l.videoLabel,
  'audioLabel': (l) => l.audioLabel,
  'playbackLineLabel': (l) => l.playbackLineLabel,
  'skipBackLabel': (l) => l.skipBackLabel,
  'skipForwardLabel': (l) => l.skipForwardLabel,
  'speedLabel': (l) => l.speedLabel,
  'normalSpeedLabel': (l) => l.normalSpeedLabel,
  'muteButtonLabel': (l) => l.muteButtonLabel,
  'unmuteButtonLabel': (l) => l.unmuteButtonLabel,
  'volumeLabel': (l) => l.volumeLabel,
  'mutedLabel': (l) => l.mutedLabel,
  'subtitlesLabel': (l) => l.subtitlesLabel,
  'subtitlesOffLabel': (l) => l.subtitlesOffLabel,
  'fullScreenButtonLabel': (l) => l.fullScreenButtonLabel,
  'exitFullScreenButtonLabel': (l) => l.exitFullScreenButtonLabel,
  'liveLabel': (l) => l.liveLabel,
  'playAgainButtonLabel': (l) => l.playAgainButtonLabel,
  'chaptersLabel': (l) => l.chaptersLabel,
  'previousButtonLabel': (l) => l.previousButtonLabel,
  'nextButtonLabel': (l) => l.nextButtonLabel,
  'agendaLabel': (l) => l.agendaLabel,
  'scheduleViewLabel': (l) => l.scheduleViewLabel,
  'weekLabel': (l) => l.weekLabel,
  'freeTimeLabel': (l) => l.freeTimeLabel,
  'allDayLabel': (l) => l.allDayLabel,
  'actionFailedMessage': (l) => l.actionFailedMessage,
  'skippedLabel': (l) => l.skippedLabel,
  'cropImageLabel': (l) => l.cropImageLabel,
  'turnLeftTooltip': (l) => l.turnLeftTooltip,
  'turnRightTooltip': (l) => l.turnRightTooltip,
  'mirrorTooltip': (l) => l.mirrorTooltip,
  'straightenLabel': (l) => l.straightenLabel,
  'freeShapeLabel': (l) => l.freeShapeLabel,
  'squareShapeLabel': (l) => l.squareShapeLabel,
  'circleShapeLabel': (l) => l.circleShapeLabel,
  'leftEdgeLabel': (l) => l.leftEdgeLabel,
  'topEdgeLabel': (l) => l.topEdgeLabel,
  'rightEdgeLabel': (l) => l.rightEdgeLabel,
  'bottomEdgeLabel': (l) => l.bottomEdgeLabel,
  'horizontalPositionLabel': (l) => l.horizontalPositionLabel,
  'verticalPositionLabel': (l) => l.verticalPositionLabel,
  'zoomLabel': (l) => l.zoomLabel,
  'resetButtonLabel': (l) => l.resetButtonLabel,
  'priorityLabel': (l) => l.priorityLabel('3'),
  'copiedLabel': (l) => l.copiedLabel,
  'codeLineAddedLabel': (l) => l.codeLineAddedLabel,
  'codeLineRemovedLabel': (l) => l.codeLineRemovedLabel,
  'voiceMessageLabel': (l) => l.voiceMessageLabel,
  'recordingLabel': (l) => l.recordingLabel,
  'playbackPositionLabel': (l) => l.playbackPositionLabel(
    const Duration(seconds: 12),
    const Duration(seconds: 48),
  ),
  'ratingLabel': (l) => l.ratingLabel,
  'ratingValueLabel': (l) => l.ratingValueLabel(3, 5),
  'chartRangeLabel': (l) => l.chartRangeLabel('1', '9'),
  'chartExtremesLabel': (l) => l.chartExtremesLabel('2', '8'),
  'chartPointLabel': (l) => l.chartPointLabel('3', 'Milk', '4'),
  'chartShowTableLabel': (l) => l.chartShowTableLabel,
  'chatMessageSendingLabel': (l) => l.chatMessageSendingLabel,
  'chatMessageSentLabel': (l) => l.chatMessageSentLabel,
  'chatMessageDeliveredLabel': (l) => l.chatMessageDeliveredLabel,
  'chatMessageReadLabel': (l) => l.chatMessageReadLabel,
  'chatMessageFailedLabel': (l) => l.chatMessageFailedLabel,
  'chatMessageFromYouLabel': (l) => l.chatMessageFromYouLabel,
  'statIncreaseLabel': (l) => l.statIncreaseLabel('12%'),
  'statDecreaseLabel': (l) => l.statDecreaseLabel('12%'),
  'statNoChangeLabel': (l) => l.statNoChangeLabel,
  'tourStepLabel': (l) => l.tourStepLabel(2, 5),
  'tourNextButtonLabel': (l) => l.tourNextButtonLabel,
  'tourSkipButtonLabel': (l) => l.tourSkipButtonLabel,
  'fileSizeBytes': (l) => l.formatFileSize(2),
  'fileSizeKilobytes': (l) => l.formatFileSize(2000),
  'fileSizeMegabytes': (l) => l.formatFileSize(2000000),
  'fileSizeGigabytes': (l) => l.formatFileSize(2000000000),
  'fileSizeTerabytes': (l) => l.formatFileSize(2000000000000),
  'listSeparator': (l) => l.listSeparator,
};

// Words a right-to-left locale writes in Latin letters, as Flutter's
// Material translations do (its AM and PM, its date hint's letters) or as
// the language punctuates.
const Map<String, Set<String>> _latinInRtl = {
  'ar': {
    'dateFieldYearPlaceholder',
    'dateFieldMonthPlaceholder',
    'dateFieldDayPlaceholder',
  },
  'he': {
    'anteMeridiemAbbreviation',
    'postMeridiemAbbreviation',
    'dateFieldYearPlaceholder',
    'dateFieldMonthPlaceholder',
    'dateFieldDayPlaceholder',
    'chartPointLabel',
    'listSeparator',
  },
  'ur': {
    'anteMeridiemAbbreviation',
    'postMeridiemAbbreviation',
    'dateFieldYearPlaceholder',
    'dateFieldMonthPlaceholder',
    'dateFieldDayPlaceholder',
  },
};
const _filled = {
  'column': 'Done',
  'panel': 'Done',
  'text': 'for you',
  'amount': '10',
  'key': 'Enter',
  'position': 2,
  'count': 5,
  'page': 4,
  'slide': 2,
  'label': 'Milk',
  'level': 3,
  'tabIndex': 2,
  'tabCount': 5,
  'value': 3,
  'from': '1',
  'to': '9',
  'lowest': '2',
  'highest': '8',
  'x': '3',
  'series': 'Milk',
  'y': '4',
  'change': '12%',
  'step': 2,
  'size': 2,
  'name': 'Milk',
  'elapsed': '0:12',
  'time': '1:12',
  'duration': '0:48',
};
final Map<String, String Function(RawWidgetsLocalizations l, int n)> _counted =
    {
      'selectedRowCountTitle': (l, n) => l.selectedRowCountTitle(n),
      'commandPaletteResultsMessage': (l, n) =>
          l.commandPaletteResultsMessage(n),
      'formProblemsMessage': (l, n) => l.formProblemsMessage(n),
      'chartSeriesCountLabel': (l, n) => l.chartSeriesCountLabel(n),
      'chartPointCountLabel': (l, n) => l.chartPointCountLabel(n),
      'chartSliceCountLabel': (l, n) => l.chartSliceCountLabel(n),
      'newCountLabel': (l, n) => l.newCountLabel(n),
      'nightCountLabel': (l, n) => l.nightCountLabel(n),
      'rowCountLabel': (l, n) => l.rowCountLabel(n),
      'valuesLeftOutLabel': (l, n) => l.valuesLeftOutLabel(n),
      'eventCountLabel': (l, n) => l.eventCountLabel(n),
      'moreCountLabel': (l, n) => l.moreCountLabel(n),
      'dayCountLabel': (l, n) => l.dayCountLabel(n),
      'secondCountLabel': (l, n) => l.secondCountLabel(n),
      'relativeDaysAhead': (l, n) => l.relativeDayLabel(n),
      'relativeDaysAgo': (l, n) => l.relativeDayLabel(-n),
      'remainingTextFieldCharacterCount': (l, n) =>
          l.remainingTextFieldCharacterCount(n),
    };

String _key(Locale l) => l.countryCode == null
    ? l.languageCode
    : '${l.languageCode}_${l.countryCode}';

// A table's template with its placeholders filled and its digits ASCII.
String _fill(String template, Map<String, Object> values) =>
    template.replaceAllMapped(RegExp(r'\{(\w+)\}'), (m) => '${values[m[1]]}');

// The marks around a name that runs the other way than its sentence.
final _marks = RegExp('[\u{2068}\u{2069}]');

String _ascii(String s, String? zero) => zero == null
    ? s
    : String.fromCharCodes(
        s.runes.map((c) {
          final d = c - zero.runes.single;
          return d >= 0 && d <= 9 ? 0x30 + d : c;
        }),
      );

// The code points of the scripts written right to left.
bool _rtl(int c) =>
    (c >= 0x0590 && c <= 0x08FF) || (c >= 0xFB1D && c <= 0xFEFC);

void main() {
  test('supportedLocales are the 30 the tables hold, beside English '
      'regions', () {
    expect(RawWidgetsLocalizations.supportedLocales, hasLength(30));
    expect(
      RawWidgetsLocalizations.supportedLocales.map(_key).toSet(),
      rawLocaleData.keys.where((k) => !k.startsWith('en_')).toSet(),
    );
    // The English regions Material speaks: English's words (British
    // English's spelling of seven outside Canada, as Material's), their own
    // dates.
    expect(rawLocaleData.keys.where((k) => k.startsWith('en_')), [
      'en_AU',
      'en_CA',
      'en_GB',
      'en_IE',
      'en_IN',
      'en_NZ',
      'en_SG',
      'en_ZA',
    ]);
    final english = rawLocaleData['en']!.words;
    final british = rawLocaleData['en_GB']!.words;
    expect(british.keys, english.keys);
    expect(
      [
        for (final key in english.keys)
          if (english[key] != british[key]) key,
      ],
      [
        'bottomSheetLabel',
        'canceledLabel',
        'dateRangeEndLabel',
        'dateRangeStartLabel',
        'dialogLabel',
        'lookUpButtonLabel',
        'popupMenuLabel',
      ],
    );
    for (final region in rawLocaleData.keys.where((k) => k.startsWith('en_'))) {
      expect(
        rawLocaleData[region]!.words,
        same(region == 'en_CA' ? english : british),
        reason: region,
      );
      expect(
        rawLocaleData[region]!.plurals,
        same(rawLocaleData['en']!.plurals),
      );
    }
  });

  test('every locale says every message from its table, filled, in its '
      'digits', () {
    for (final locale in RawWidgetsLocalizations.supportedLocales) {
      if (locale.languageCode == 'en') continue;
      final data = rawLocaleData[_key(locale)]!;
      final l = RawWidgetsLocalizations.forLocale(locale);
      expect(
        l.runtimeType,
        isNot(DefaultRawWidgetsLocalizations),
        reason: '$locale',
      );
      expect(
        data.words.keys.toSet(),
        _words.keys.toSet(),
        reason: '$locale: a table word no member says, or the reverse',
      );
      final rows = _ascii(
        l.rowCountLabel(10000),
        data.zeroDigit,
      ).replaceAll(_marks, '');
      for (final MapEntry(:key, :value) in _words.entries) {
        expect(
          _ascii(value(l), data.zeroDigit).replaceAll(_marks, ''),
          _fill(data.words[key]!, {..._filled, 'rows': rows}),
          reason: '$locale $key',
        );
      }
      expect(data.plurals.keys.toSet(), _counted.keys.toSet());
    }
  });

  test('the menu\'s words: Cupertino\'s on iOS and macOS, Material\'s '
      'elsewhere, in every locale', () {
    final menu = <String, String Function(RawWidgetsLocalizations l)>{
      'cutButtonLabel': (l) => l.cutButtonLabel,
      'copyButtonLabel': (l) => l.copyButtonLabel,
      'pasteButtonLabel': (l) => l.pasteButtonLabel,
      'selectAllButtonLabel': (l) => l.selectAllButtonLabel,
      'lookUpButtonLabel': (l) => l.lookUpButtonLabel,
      'searchWebButtonLabel': (l) => l.searchWebButtonLabel,
      'shareButtonLabel': (l) => l.shareButtonLabel,
      'noSpellCheckReplacementsLabel': (l) => l.noSpellCheckReplacementsLabel,
      'tableMenuShowAllLabel': (l) => l.tableMenuShowAllLabel,
    };
    try {
      for (final platform in TargetPlatform.values) {
        debugDefaultTargetPlatformOverride = platform;
        final apple =
            platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
        for (final MapEntry(key: name, value: data) in rawLocaleData.entries) {
          expect(
            menu.keys.toSet().containsAll(data.appleWords.keys),
            isTrue,
            reason: '$name: an Apple word outside the menu',
          );
          final [language, ...region] = name.split('_');
          final l = RawWidgetsLocalizations.forLocale(
            Locale(language, region.firstOrNull),
          );
          for (final MapEntry(:key, :value) in menu.entries) {
            expect(
              value(l),
              (apple ? data.appleWords[key] : null) ?? data.words[key],
              reason: '$platform $name $key',
            );
          }
        }
      }
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  test('the menu\'s words, by platform: English, British English, German', () {
    String share(TargetPlatform platform, Locale locale) {
      debugDefaultTargetPlatformOverride = platform;
      try {
        return RawWidgetsLocalizations.forLocale(locale).shareButtonLabel;
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    }

    const en = Locale('en'), gb = Locale('en', 'GB'), de = Locale('de');
    expect(share(TargetPlatform.iOS, en), 'Share...');
    expect(share(TargetPlatform.android, en), 'Share');
    expect(share(TargetPlatform.iOS, gb), 'Share...');
    expect(share(TargetPlatform.iOS, de), 'Teilen…');
    expect(share(TargetPlatform.android, de), 'Teilen');
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    try {
      expect(
        const DefaultRawWidgetsLocalizations().selectAllButtonLabel,
        'Select All',
      );
      expect(
        RawWidgetsLocalizations.forLocale(gb).selectAllButtonLabel,
        'Select all',
      );
      expect(
        RawWidgetsLocalizations.forLocale(gb).lookUpButtonLabel,
        'Look up',
      );
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
    expect(
      const DefaultRawWidgetsLocalizations().selectAllButtonLabel,
      'Select all',
    );
  });

  test('English: the template ARB says what DefaultRawWidgetsLocalizations '
      'says', () {
    const en = DefaultRawWidgetsLocalizations();
    final data = rawLocaleData['en']!;
    for (final MapEntry(:key, :value) in _words.entries) {
      expect(
        value(en),
        _fill(data.words[key]!, {..._filled, 'rows': '10,000 rows'}),
        reason: key,
      );
    }
    for (final MapEntry(:key, :value) in _counted.entries) {
      final forms = data.plurals[key]!;
      for (final n in [0, 1, 2, 7]) {
        // Today is no day ago.
        if (key == 'relativeDaysAgo' && n == 0) continue;
        final form = forms['=$n'] ?? forms[n == 1 ? 'one' : 'other']!;
        expect(value(en, n), _fill(form, {'count': n}), reason: '$key $n');
      }
    }
    expect(
      RawWidgetsLocalizations.forLocale(const Locale('en', 'GB')),
      isA<DefaultRawWidgetsLocalizations>(),
    );
  });

  test('counted messages take the form for the exact count, else the '
      'count\'s plural category', () {
    String results(String locale, int n) =>
        RawWidgetsLocalizations.forLocale(Locale(locale))
            .commandPaletteResultsMessage(n);
    String problems(String locale, int n) =>
        RawWidgetsLocalizations.forLocale(Locale(locale))
            .formProblemsMessage(n);

    expect([1, 2, 5, 11, 21, 22, 112].map((n) => results('ru', n)), [
      '1 результат',
      '2 результата',
      '5 результатов',
      '11 результатов',
      '21 результат',
      '22 результата',
      '112 результатов',
    ]);
    expect([1, 2, 5, 12, 22].map((n) => problems('pl', n)), [
      '1 pole wymaga uwagi',
      '2 pola wymagają uwagi',
      '5 pól wymaga uwagi',
      '12 pól wymaga uwagi',
      '22 pola wymagają uwagi',
    ]);
    expect([1, 3, 5].map((n) => problems('cs', n)), [
      '1 pole vyžaduje pozornost',
      '3 pole vyžadují pozornost',
      '5 polí vyžaduje pozornost',
    ]);
    // Arabic's six forms, in Arabic-Indic digits.
    expect([0, 1, 2, 3, 11, 100].map((n) => results('ar', n)), [
      'لا توجد نتائج',
      'نتيجة واحدة',
      'نتيجتان',
      '٣ نتائج',
      '١١ نتيجة',
      '١٠٠ نتيجة',
    ]);
    expect([1, 2, 3].map((n) => problems('he', n)), [
      'שדה אחד דורש תשומת לב',
      'שני שדות דורשים תשומת לב',
      '3 שדות דורשים תשומת לב',
    ]);
    // French counts 0 and 1 alike, after an exact 0.
    expect([0, 1, 2].map((n) => results('fr', n)), [
      'Aucun résultat',
      '1 résultat',
      '2 résultats',
    ]);
    expect([1, 2, 20].map((n) => problems('ro', n)), [
      'Un câmp necesită atenție',
      '2 câmpuri necesită atenție',
      '20 de câmpuri necesită atenție',
    ]);
    expect(results('ja', 3), '3 件の結果');
    // Flutter's Material words, with its Zero and One as exact counts.
    final de = RawWidgetsLocalizations.forLocale(const Locale('de'));
    expect([0, 1, 3].map(de.selectedRowCountTitle), [
      'Keine Objekte ausgewählt',
      // Flutter's German keeps a count on its noun's line.
      '1\u00A0Element ausgewählt',
      '3\u00A0Elemente ausgewählt',
    ]);
  });

  test('placeholders take their values, a slide counted from 1, numbers in '
      'the locale\'s digits', () {
    RawWidgetsLocalizations l(String language) =>
        RawWidgetsLocalizations.forLocale(Locale(language));
    expect(l('de').carouselSlideLabel(0, 3), 'Folie 1 von 3');
    expect(
      l('ja').reorderableListMovedMessage('牛乳', 2, 5),
      '牛乳 を 5 件中 2 番目に移動しました',
    );
    expect(l('fa').treeLevelHint(2, 1, 4), 'سطح ۲، ۱ از ۴');
    expect(l('bn').positionLabel(2, 5), '৫-এর মধ্যে ২');
    expect(l('ar').positionLabel(12, 30), '١٢ من ٣٠');
    expect(l('hi').positionLabel(2, 5), '5 में से 2');
  });

  test('dates: each locale\'s names, patterns, digits and first day', () {
    RawWidgetsLocalizations l(Locale locale) =>
        RawWidgetsLocalizations.forLocale(locale);
    final monday = DateTime(2025, 3, 3);
    final december = DateTime(2025, 12);
    expect(
      l(const Locale('de')).formatFullDate(monday),
      'Montag, 3. März 2025',
    );
    expect(l(const Locale('de')).formatMonthYear(december), 'Dezember 2025');
    expect(
      l(const Locale('es')).formatFullDate(monday),
      'lunes, 3 de marzo de 2025',
    );
    expect(l(const Locale('ja')).formatFullDate(monday), '2025年3月3日月曜日');
    expect(l(const Locale('ja')).formatMonthYear(december), '2025年12月');
    // Russian's month in a date takes the genitive, on its own the nominative;
    // CLDR keeps its year and its “г.” together (a narrow no-break space).
    expect(
      l(const Locale('ru')).formatFullDate(monday),
      'понедельник, 3 марта 2025\u202Fг.',
    );
    expect(
      l(const Locale('ru')).formatMonthYear(december),
      'декабрь 2025\u202Fг.',
    );
    expect(
      l(const Locale('ar')).formatFullDate(monday),
      'الاثنين، ٣ مارس ٢٠٢٥',
    );
    expect(l(const Locale('fa')).formatMonthYear(december), 'دسامبر ۲۰۲۵');

    String months(String language, DateTime start, DateTime end) =>
        l(Locale(language)).formatMonthRange(start, end);
    final january = DateTime(2026), february = DateTime(2026, 2);
    expect(months('en', january, DateTime(2026, 1, 31)), 'January 2026');
    expect(months('en', january, february), 'Jan – Feb 2026');
    expect(months('en', december, january), 'Dec 2025 – Jan 2026');
    expect(months('de', december, january), 'Dez. 2025 – Jan. 2026');
    expect(months('es', january, february), 'ene – feb de 2026');
    expect(months('ja', january, february), '2026年1月 – 2月');
    expect(months('ko', january, february), '2026년 1월 – 2월');
    expect(months('ru', january, february), 'янв. – февр. 2026\u202Fг.');

    // A medium date with its year, as a field or a list shows a chosen day:
    // English's month first, as Material's and its date field's are;
    // British English's day first (english_dates_test.dart).
    expect(l(const Locale('en')).formatMediumDate(monday), 'Mar 3, 2025');
    expect(l(const Locale('en', 'GB')).formatMediumDate(monday), '3 Mar 2025');
    expect(l(const Locale('de')).formatMediumDate(monday), '3. März 2025');
    expect(l(const Locale('fr')).formatMediumDate(monday), '3 mars 2025');
    expect(l(const Locale('ja')).formatMediumDate(monday), '2025年3月3日');
    expect(l(const Locale('ar')).formatMediumDate(monday), '٣ مارس ٢٠٢٥');
    for (final locale in RawWidgetsLocalizations.supportedLocales) {
      expect(
        l(locale).formatMediumDate(monday),
        isNot(l(locale).formatMediumDate(DateTime(2026, 3, 3))),
        reason: '$locale: the year is in a medium date',
      );
    }

    expect(l(const Locale('de')).firstDayOfWeek, DateTime.monday);
    expect(l(const Locale('ar')).firstDayOfWeek, DateTime.saturday);
    expect(l(const Locale('he')).firstDayOfWeek, DateTime.sunday);
    expect(
      [
        for (var d = 1; d <= 7; d++)
          l(const Locale('de')).formatShortWeekday(d),
      ],
      ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'],
    );
    expect(
      [
        for (var d = 1; d <= 7; d++)
          l(const Locale('fr')).formatShortWeekday(d),
      ],
      ['lun', 'mar', 'mer', 'jeu', 'ven', 'sam', 'dim'],
    );
    // Arabic's short names are whole words; a month's columns take one letter.
    expect(l(const Locale('ar')).formatShortWeekday(DateTime.saturday), 'س');
    expect(
      l(const Locale('ar')).formatMediumWeekday(DateTime.saturday),
      'السبت',
    );
    expect(
      [
        for (final locale in const [
          Locale('en'),
          Locale('de'),
          Locale('fr'),
          Locale('ja'),
        ])
          l(locale).formatMediumWeekday(DateTime.tuesday),
      ],
      ['Tue', 'Di', 'mar.', '火'],
    );
    // Every locale names all seven days, distinctly where its names allow.
    for (final locale in RawWidgetsLocalizations.supportedLocales) {
      final days = [
        for (var d = 1; d <= 7; d++) l(locale).formatShortWeekday(d),
      ];
      expect(days.every((d) => d.isNotEmpty), isTrue, reason: '$locale');
      expect(days.toSet().length, greaterThanOrEqualTo(5), reason: '$locale');
    }
  });

  test('a locale finds its language: Traditional Chinese by script or '
      'region, the older codes, English for the rest', () {
    String handle(Locale l) =>
        RawWidgetsLocalizations.forLocale(l).splitViewHandleLabel;
    expect(handle(const Locale('zh')), '调整大小');
    expect(handle(const Locale('zh', 'CN')), '调整大小');
    expect(handle(const Locale('zh', 'TW')), '調整大小');
    expect(handle(const Locale('zh', 'HK')), '調整大小');
    expect(
      handle(const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')),
      '調整大小',
    );
    expect(handle(const Locale('iw')), handle(const Locale('he')));
    expect(handle(const Locale('in')), handle(const Locale('id')));
    expect(handle(const Locale('tl')), handle(const Locale('fil')));
    expect(handle(const Locale('pt', 'BR')), 'Redimensionar');
    expect(
      RawWidgetsLocalizations.forLocale(const Locale('sw')),
      isA<DefaultRawWidgetsLocalizations>(),
    );
    expect(handle(const Locale('sw')), 'Resize');
  });

  test('the delegate takes every locale, loads its words at once and never '
      'reloads', () async {
    const delegate = RawWidgetsLocalizations.delegate;
    expect(delegate.isSupported(const Locale('sw')), isTrue);
    expect(delegate.isSupported(const Locale('ko')), isTrue);
    expect((await delegate.load(const Locale('ko'))).cancelButtonLabel, '취소');
    expect(
      await delegate.load(const Locale('sw')),
      isA<DefaultRawWidgetsLocalizations>(),
    );
    expect(delegate.shouldReload(delegate), isFalse);
    expect(delegate.toString(), 'RawWidgetsLocalizations.delegate(30 locales)');
  });

  for (final language in ['ar', 'fa', 'ur', 'he']) {
    testWidgets('$language: written right to left, and a behaviour says it '
        'in a right-to-left app', (tester) async {
      final l = RawWidgetsLocalizations.forLocale(Locale(language));
      for (final MapEntry(:key, :value) in _words.entries) {
        if (_latinInRtl[language]?.contains(key) ?? false) continue;
        // Every message is in its script (Milk, a label, aside).
        // Key caps' names stay in Latin letters, as Material's own
        // translations keep them (Alt, Ctrl, Shift).
        if (key.startsWith('keyboardKey')) continue;
        // Hebrew, Persian and Urdu write kB, MB, GB and TB in Latin letters,
        // as Unicode CLDR has them; Urdu its byte too.
        if (key.startsWith('fileSize') &&
            !(key == 'fileSizeBytes' && language != 'ur')) {
          continue;
        }
        final text = value(l).replaceAll('Milk', '');
        expect(text.runes.any(_rtl), isTrue, reason: '$language $key: $text');
      }
      final semantics = tester.ensureSemantics();
      late TextDirection direction;
      await tester.pumpWidget(
        Localizations(
          locale: Locale(language),
          delegates: const [
            RawWidgetsLocalizations.delegate,
            DefaultWidgetsLocalizations.delegate,
          ],
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Builder(
              builder: (context) {
                direction = Directionality.of(context);
                return SizedBox(
                  width: 400,
                  height: 200,
                  child: RawSplitView(
                    first: const SizedBox.expand(),
                    second: const SizedBox.expand(),
                    dividerBuilder: (context, states, axis) =>
                        const SizedBox.expand(),
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.pump();
      expect(direction, TextDirection.rtl);
      expect(find.bySemanticsLabel(l.splitViewHandleLabel), findsOneWidget);
      expect(find.bySemanticsLabel('Resize'), findsNothing);
      semantics.dispose();
    });
  }
}
