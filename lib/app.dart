import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'state/ledger_store.dart';
import 'state/ui_prefs.dart';
import 'legal.dart';
import 'ui/shell.dart';
import 'ui/startup/startup_pages.dart';
import 'l10n/l10n.dart';

class PineConeApp extends StatefulWidget {
  const PineConeApp({super.key, required this.store, required this.prefs, this.loading});
  final LedgerStore store;
  final UiPrefs prefs;

  /// 啟動時的載入工作；為 null 表示已載入（測試用），直接進入。
  final Future<void>? loading;

  @override
  State<PineConeApp> createState() => _PineConeAppState();
}

class _PineConeAppState extends State<PineConeApp> with WidgetsBindingObserver {
  /// 目前介面語言；改變時把內建標籤等名稱換成新語言。
  Type _lang = L10n.current.runtimeType;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.prefs.addListener(_onPrefs);
  }

  @override
  void dispose() {
    widget.prefs.removeListener(_onPrefs);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _onPrefs() {
    final lang = L10n.current.runtimeType;
    if (lang == _lang) return;
    _lang = lang;
    // 資料還沒讀進來時由 store.load() 處理
    if (widget.store.loaded) widget.store.localizeBuiltins();
  }

  /// 進入背景時立即存檔，避免延遲存檔的資料遺失。
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.detached) {
      widget.store.flush();
    }
  }

  @override
  void didChangeLocales(List<Locale>? locales) => widget.prefs.systemLocaleChanged();

  @override
  Widget build(BuildContext context) {
    return LedgerScope(
      store: widget.store,
      child: UiPrefsScope(
        prefs: widget.prefs,
        child: ListenableBuilder(
          listenable: widget.prefs,
          builder: (context, _) => MaterialApp(
          title: appName,
          debugShowCheckedModeBanner: false,
          theme: widget.prefs.theme.light,
          darkTheme: widget.prefs.theme.dark,
          themeMode: widget.prefs.theme.mode,
          locale: L10n.locale,
          supportedLocales: supportedAppLocales,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: _Root(loading: widget.loading),
          ),
        ),
      ),
    );
  }
}

/// 啟動流程：載入頁 → （首次）免責聲明 → 主畫面。
class _Root extends StatelessWidget {
  const _Root({this.loading});
  final Future<void>? loading;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: loading,
      builder: (context, snap) {
        // 讀取失敗也繼續進入（store 會使用預設資料），不卡在載入頁
        final ready = loading == null || snap.connectionState == ConnectionState.done;
        final prefs = UiPrefsScope.of(context);
        final Widget page;
        if (!ready) {
          page = const SplashPage(key: ValueKey('splash'));
        } else if (prefs.disclaimerAccepted < disclaimerVersion) {
          page = DisclaimerPage(
            key: const ValueKey('disclaimer'),
            onAccept: () => prefs.acceptDisclaimer(disclaimerVersion),
          );
        } else {
          page = const Shell(key: ValueKey('shell'));
        }
        return AnimatedSwitcher(duration: const Duration(milliseconds: 350), child: page);
      },
    );
  }
}
