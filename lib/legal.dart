/// App 資訊、免責聲明與授權條款文字。
library;

import 'l10n/l10n.dart';

/// 與 pubspec.yaml 的 version（+ 前的部分）保持一致。
const appVersion = '0.1.0';
const appName = 'PineCone';

/// 標語（依目前語言）。
String get appTagline => tr.appTagline;

/// 免責聲明版本：內容有重大修改時遞增，使用者需要重新同意。
const disclaimerVersion = 1;

String get disclaimerTitle => tr.disclaimerTitle;

/// 免責聲明各點（標題、內容），依目前語言。
List<(String, String)> get disclaimerItems => [
      (tr.disc1Title, tr.disc1Body),
      (tr.disc2Title, tr.disc2Body),
      (tr.disc3Title, tr.disc3Body),
      (tr.disc4Title, tr.disc4Body),
      (tr.disc5Title, tr.disc5Body),
    ];

/// MIT 授權全文（與專案根目錄 LICENSE 相同）。
const mitLicense = '''MIT License

Copyright (c) 2026 kikulu

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
''';

/// MIT 授權的摘要（依目前語言；僅供理解，以英文全文為準）。
String get mitSummary => tr.mitSummary;
