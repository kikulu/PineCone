import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import 'defaults.dart';

/// 資料儲存介面。日後可換成 SQLite 或雲端實作，UI 不需修改。
abstract class LedgerRepository {
  Future<LedgerData?> load();
  Future<void> save(LedgerData data);
}

/// 以 SharedPreferences 存整份 JSON（與網頁原型同格式）。
class LocalLedgerRepository implements LedgerRepository {
  static const key = 'lifeledger_v1';

  @override
  Future<LedgerData?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null) return null;
    try {
      final j = jsonDecode(raw);
      if (j is! Map) return null;
      return LedgerData.fromJson(j.cast<String, dynamic>(), defaultSettings());
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(LedgerData data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(data.toJson()));
  }
}

/// 測試用：存在記憶體。
class MemoryLedgerRepository implements LedgerRepository {
  LedgerData? stored;
  int saves = 0;

  @override
  Future<LedgerData?> load() async => stored;

  @override
  Future<void> save(LedgerData data) async {
    saves++;
    stored = LedgerData.fromJson(data.toJson(), defaultSettings());
  }
}
