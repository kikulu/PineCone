import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'state/ledger_store.dart';
import 'state/ui_prefs.dart';
import 'theme/app_theme.dart';
import 'legal.dart';
import 'ui/shell.dart';
import 'ui/startup/startup_pages.dart';

class LifeLedgerApp extends StatefulWidget {
  const LifeLedgerApp({super.key, required this.store, required this.prefs, this.loading});
  final LedgerStore store;
  final UiPrefs prefs;

  /// 啟動時的載入工作；為 null 表示已載入（測試用），直接進入。
  final Future<void>? loading;

  @override
  State<LifeLedgerApp> createState() => _LifeLedgerAppState();
}

class _LifeLedgerAppState extends State<LifeLedgerApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// 進入背景時立即存檔，避免延遲存檔的資料遺失。
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.detached) {
      widget.store.flush();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LedgerScope(
      store: widget.store,
      child: UiPrefsScope(
        prefs: widget.prefs,
        child: ListenableBuilder(
          listenable: widget.prefs,
          builder: (context, _) => MaterialApp(
          title: '生活總帳',
          debugShowCheckedModeBanner: false,
          theme: widget.prefs.theme.light,
          darkTheme: widget.prefs.theme.dark,
          themeMode: widget.prefs.theme.mode,
          locale: const Locale('zh', 'TW'),
          supportedLocales: const [Locale('zh', 'TW'), Locale('en')],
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
