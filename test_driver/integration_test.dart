// 上架截圖用的 driver：把 integration_test 擷取的畫面存成 PNG。
// 存到 screenshots/raw/<SHOT_LANG>/xx_name.png。
import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() => integrationDriver(
      onScreenshot: (name, bytes, [args]) async {
        final file = File('screenshots/raw/$name.png');
        await file.parent.create(recursive: true);
        await file.writeAsBytes(bytes);
        return true;
      },
    );
