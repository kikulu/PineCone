// 這個檔名是 flutter create 產生範例測試（MyApp）的位置。專案裡放一個真的測試，
// 之後重跑 flutter create 就不會再產生那個找不到 MyApp 的範例檔。
import 'package:flutter_test/flutter_test.dart';
import 'package:pinecone/app.dart';
import 'package:pinecone/data/ledger_repository.dart';
import 'package:pinecone/legal.dart';
import 'package:pinecone/state/ledger_store.dart';
import 'package:pinecone/state/ui_prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App 啟動後進到主畫面', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = LedgerStore(MemoryLedgerRepository(), saveDelay: Duration.zero);
    final prefs = UiPrefs()..disclaimerAccepted = disclaimerVersion;
    await tester.pumpWidget(PineConeApp(store: store, prefs: prefs));
    await tester.pumpAndSettle();
    expect(find.text(appName), findsWidgets);
  });
}
