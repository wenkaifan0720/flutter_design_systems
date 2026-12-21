part of '../stint_terminal.dart';

/// Terminal speaks English, Arabic and German; its controls' Japanese is
/// Stint's.
class _JapaneseControls extends LocalizationsDelegate<TermLocalizations> {
  const _JapaneseControls();
  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ja';
  @override
  Future<TermLocalizations> load(Locale locale) =>
      SynchronousFuture(const _JapaneseTerminal());
  @override
  bool shouldReload(_JapaneseControls old) => false;
}

class _JapaneseTerminal extends DefaultTermLocalizations {
  const _JapaneseTerminal();
  @override
  String removeLabel(String label) => '$labelを外す';
  @override
  String get confirmPrompt => '続けますか？';
  @override
  String get confirmPromptLabel => '続けますか？はい、またはいいえ。初期値はいいえです';
  @override
  String get cancelLabel => 'キャンセル';
  @override
  String get noLabel => 'いいえ';
  @override
  String get cancelKeyHint => 'esc キャンセル';
  @override
  String get closeKeyHint => 'esc 閉じる';
  @override
  String get pullToRefreshLabel => '引いて更新';
  @override
  String get releaseToRefreshLabel => '離すと更新';
  @override
  String get refreshingLabel => '更新中';
  @override
  String get refreshedLabel => '更新しました';
  @override
  String get loadingLabel => '読み込み中';
  @override
  String get retryLabel => '再試行';
  @override
  String get searchingLabel => '検索中';
  @override
  String get searchFailedLabel => '検索できませんでした';
  @override
  String get noMatchLabel => '一致なし';
  @override
  String get commandsLabel => 'コマンド';
  @override
  String get paginationLabel => 'ページ';
  @override
  String get previousPageLabel => '前のページ';
  @override
  String get nextPageLabel => '次のページ';
  @override
  String pageLabel(int page) => '$pageページ';
  @override
  String pagePositionLabel(int page, int count) => '$countページ中$pageページ';
  @override
  String get selectPageLabel => 'ページを選択';
  @override
  String get browseLabel => '参照';
  @override
  String get breadcrumbLabel => 'パス';
  @override
  String stepLabel(int step, int count, String label, String state) =>
      '${RawWidgetsLocalizations.forLocale(const Locale('ja')).tourStepLabel(step, count)}、$label、$state';
  @override
  String get stepUpcomingLabel => 'これから';
  @override
  String get stepCurrentLabel => '進行中';
  @override
  String get stepDoneLabel => '完了';
  @override
  String get stepFailedLabel => '失敗';
}
