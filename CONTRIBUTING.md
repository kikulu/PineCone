# 參與開發

1. 從 `develop` 建立分支：`feature/<名稱>` 或 `fix/<名稱>`
2. 依 [開發指南](docs/05-開發指南.md) 設定環境（Flutter 3.41+，Windows 路徑不可含中文）
3. Commit 訊息採 Conventional Commits，例如 `feat(record): 標籤支援多選`
4. 送 PR 前執行 `flutter analyze` 與 `flutter test`
5. PR 合併到 `develop`；發佈時由 `release/<版本>` 合併到 `main` 並打標籤

純邏輯（`lib/logic/`）必須附單元測試；畫面變動請附截圖。

介面文字不要直接寫在程式裡：在 `tool/l10n_strings.py` 新增一列（繁中、English、한국어、日本語四種都要填），執行 `python3 tool/gen_l10n.py`，程式裡用 `tr.key` 取用。
