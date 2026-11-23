import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

/// 紀錄圖片的存放：複製到 App 文件資料夾的 photos/，事件只記檔名。
class PhotoStore {
  PhotoStore._();

  static Directory? _dir;

  /// 啟動時呼叫；失敗（例如測試環境）時圖片功能停用，其他功能不受影響。
  static Future<void> init() async {
    try {
      final docs = await getApplicationDocumentsDirectory();
      final dir = Directory('${docs.path}${Platform.pathSeparator}photos');
      await dir.create(recursive: true);
      _dir = dir;
    } catch (_) {
      _dir = null;
    }
  }

  static bool get ready => _dir != null;

  /// 照片資料夾的路徑（背景 isolate 寫檔用；未就緒時為 null）。
  static String? get dirPath => _dir?.path;

  /// 只有手機能直接拍照；桌面版改用選取檔案。
  static bool get cameraSupported =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  static File? file(String name) => _dir == null ? null : File('${_dir!.path}${Platform.pathSeparator}$name');

  /// 拍照（[camera] 為 true）或從相簿多選，存檔後回傳檔名。使用者取消時回傳空清單。
  static Future<List<String>> pick({required bool camera}) async {
    if (_dir == null) return [];
    final picker = ImagePicker();
    final picked = <XFile>[];
    if (camera) {
      final f = await picker.pickImage(source: ImageSource.camera, maxWidth: 2048, imageQuality: 85);
      if (f != null) picked.add(f);
    } else {
      picked.addAll(await picker.pickMultiImage(maxWidth: 2048, imageQuality: 85));
    }
    final names = <String>[];
    for (var i = 0; i < picked.length; i++) {
      final src = picked[i];
      final dot = src.name.lastIndexOf('.');
      final ext = dot >= 0 ? src.name.substring(dot).toLowerCase() : '.jpg';
      final name = 'p${DateTime.now().microsecondsSinceEpoch}_$i$ext';
      await src.saveTo(file(name)!.path);
      names.add(name);
    }
    return names;
  }

  static Future<void> delete(Iterable<String> names) async {
    for (final n in names) {
      try {
        final f = file(n);
        if (f != null && await f.exists()) await f.delete();
      } catch (_) {}
    }
  }

  /// 刪除沒有任何紀錄使用的圖片（例如刪除紀錄、放棄新增時留下的檔案），回傳刪除數。
  static Future<int> cleanupOrphans(Set<String> used) async {
    if (_dir == null) return 0;
    var n = 0;
    try {
      await for (final f in _dir!.list()) {
        if (f is! File) continue;
        final name = f.uri.pathSegments.last;
        if (!used.contains(name)) {
          await f.delete();
          n++;
        }
      }
    } catch (_) {}
    return n;
  }
}
