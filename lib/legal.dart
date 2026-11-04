/// App 資訊、免責聲明與授權條款文字。
library;

/// 與 pubspec.yaml 的 version（+ 前的部分）保持一致。
const appVersion = '0.1.0';
const appName = 'PineCone';
const appTagline = '記一次，全部入帳';

/// 免責聲明版本：內容有重大修改時遞增，使用者需要重新同意。
const disclaimerVersion = 1;

const disclaimerTitle = '使用前請閱讀';

const disclaimerItems = <(String, String)>[
  (
    '僅供參考，不是專業建議',
    '本 App 提供個人紀錄與統計，內容僅供參考，不構成醫療、營養、健身、財務、投資或法律建議。',
  ),
  (
    '健康數值可能不準確',
    '熱量、蛋白質等數值多為你輸入或估計的數字，可能與實際不同。如有健康疑慮、特殊飲食或運動需求，請諮詢醫師、營養師或其他專業人員。',
  ),
  (
    '財務數字以你的輸入為準',
    '收支、預算與統計依你輸入的資料計算，不代表任何銀行或金融機構的帳務紀錄。',
  ),
  (
    '請自行備份資料',
    '資料儲存在你的裝置上。解除安裝、清除 App 資料、更換或遺失裝置都可能造成資料遺失，請定期使用「設定 › 備份、匯入與匯出」匯出備份。',
  ),
  (
    '不提供任何保證',
    '本軟體依 MIT 授權「按現狀」提供，不提供任何明示或默示的保證。在法律允許的範圍內，開發者不對使用或無法使用本 App 所造成的任何損失負責。',
  ),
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

/// MIT 授權的中文摘要（僅供理解，以英文全文為準）。
const mitSummaryZh = '你可以免費使用、複製、修改、合併、發佈、再授權及販售本軟體，'
    '唯一條件是在所有副本或主要部分保留上述著作權聲明與授權聲明。'
    '本軟體按現狀提供，不附任何保證，作者不對任何損害負責。'
    '此摘要僅供理解，法律效力以英文全文為準。';
