import 'package:flutter_test/flutter_test.dart';
import 'package:pinecone/state/ui_prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('報表區塊：預設圖表、切換、隱藏、存檔後讀回', () async {
    SharedPreferences.setMockInitialValues({});
    final p = UiPrefs();
    expect(p.reportChart('pie'), 'donut');
    expect(p.reportChart('accounts'), 'bar');
    expect(p.reportChart('graph'), '');
    expect(p.visibleReport, ['pie', 'cross', 'graph', 'accounts', 'metrics']);

    p.setReportChart('pie', 'rank');
    p.setReportVisible('cross', false);
    p.reorderReport(4, 0); // metrics 移到最前
    await pumpEventQueue();
    expect(p.reportChart('pie'), 'rank');
    expect(p.visibleReport.first, 'metrics');
    expect(p.visibleReport, isNot(contains('cross')));

    final q = UiPrefs();
    await q.load();
    expect(q.reportChart('pie'), 'rank');
    expect(q.reportHidden, contains('cross'));
    expect(q.reportOrder.first, 'metrics');

    q.reportCharts['pie'] = '不存在的類型';
    expect(q.reportChart('pie'), 'donut', reason: '不支援的類型退回預設');
  });
}
