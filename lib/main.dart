import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'data/ledger_repository.dart';
import 'legal.dart';
import 'state/ledger_store.dart';
import 'state/ui_prefs.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // 把本專案的 MIT 授權加到「第三方開放原始碼套件授權」頁
  LicenseRegistry.addLicense(() => Stream.value(const LicenseEntryWithLineBreaks(['life_ledger'], mitLicense)));

  final store = LedgerStore(LocalLedgerRepository());
  final prefs = UiPrefs();

  // 載入頁至少顯示 0.8 秒，避免一閃而過
  final loading = Future.wait([
    store.load(),
    prefs.load(),
    Future<void>.delayed(const Duration(milliseconds: 800)),
  ]);

  runApp(LifeLedgerApp(store: store, prefs: prefs, loading: loading));
}
