import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'data/ledger_repository.dart';
import 'data/photo_store.dart';
import 'legal.dart';
import 'state/ledger_store.dart';
import 'state/ui_prefs.dart';
import 'l10n/l10n.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // 把本專案的 MIT 授權加到「第三方開放原始碼套件授權」頁
  LicenseRegistry.addLicense(() => Stream.value(const LicenseEntryWithLineBreaks(['pinecone'], mitLicense)));

  final store = LedgerStore(LocalLedgerRepository());
  final prefs = UiPrefs();

  // 先用裝置語言；讀到使用者設定後再換。預設資料（帳戶、標籤）依語言建立，所以先讀設定再讀資料。
  L10n.current = AppLanguage.system.strings;

  // 載入頁至少顯示 0.8 秒，避免一閃而過
  final loading = Future.wait([
    prefs.load().then((_) => store.load()),
    PhotoStore.init(),
    Future<void>.delayed(const Duration(milliseconds: 800)),
  ]).then((_) async {
    // 清掉沒有紀錄使用的圖片（刪除紀錄、放棄新增留下的檔案）。
    // 沒有任何圖片引用時不清，避免資料讀取失敗時誤刪。
    final used = store.usedPhotos;
    if (used.isNotEmpty) await PhotoStore.cleanupOrphans(used);
  });

  runApp(PineConeApp(store: store, prefs: prefs, loading: loading));
}
