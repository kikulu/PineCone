#!/usr/bin/env python3
"""把隨手記（Feidee MyMoney）的本機備份 .kbf 轉成 PineCone 原生 CSV。

用法：
    python tool/kbf2csv.py 備份.kbf                    # 輸出 備份_pinecone.csv
    python tool/kbf2csv.py 備份.kbf -o out.csv --account tag

只用 Python 標準函式庫（3.8 以上），資料只在本機處理。產生的 CSV 在 PineCone
「設定 → 資料 → CSV 匯入」選檔即可，系統會辨識為 PineCone 格式。

.kbf 的結構（2025 年 Android 版實測）：
- 一般 ZIP 檔，內含 mymoney.sqlite（帳本）、backup_info 與部分照片
- mymoney.sqlite 只有開頭 16 個位元組被換掉，換回「SQLite format 3\\0」即可讀取
- 刪除的紀錄在 t_deleted_transaction，不在 t_transaction 裡
- t_transaction.type：0 支出、1 收入、2/3 轉帳兩端、8 餘額變更
- 支出的分類在 sellerCategoryPOID、帳戶在 buyerAccountPOID；收入相反
- 商家：relationUnitPOID → t_tradingEntity；項目／成員：t_transaction_projectcategory_map → t_tag
  （t_tag.tagType 1 為項目、2 為成員）
- tradeTime 為毫秒；金額為帳戶幣別，外幣依 t_exchange 換成帳本本位幣

轉換規則：
- 支出 → 金錢流出、收入 → 金錢流入；分類依 CATEGORY_MAP 對應成 PineCone 標籤
- 項目「必要／非必要／可降低」→ 性質；其他項目 → 標籤；成員預設略過（--members 轉成標籤）
- 商家 → 地點；備註 → 標題（沒有備註時用分類名稱）
- 略過：轉帳、餘額變更、金額為 0（--keep-zero 可保留）；照片不轉（多數只存在雲端）
- 事件 ID 為 ssj-<交易編號>，重複匯入同一個檔案不會重複新增
"""

from __future__ import annotations

import argparse
import collections
import csv
import datetime as dt
import os
import sqlite3
import sys
import tempfile
import zipfile

# ── 分類對應：隨手記子分類 → PineCone 標籤（第一個是主標籤）─────────────
# 清單裡多放一個原名稱，可保留比 PineCone 預設標籤更細的分類（例如捷運、公車）。
# 沒列到的子分類直接用原名稱當標籤。
CATEGORY_MAP: dict[str, list[str]] = {
    # 食品酒水
    "早午晚餐": ["餐飲"], "早餐": ["早餐"], "午餐": ["午餐"], "晚餐": ["晚餐"], "宵夜": ["宵夜"],
    "下午茶": ["點心", "下午茶"], "零食": ["點心"], "水果零食": ["點心", "水果"],
    "飲料": ["飲料"], "水": ["飲料", "水"], "烟酒茶": ["飲料", "菸酒茶"], "食材": ["生鮮食材"],
    # 行车交通
    "公共交通": ["大眾運輸"], "捷運": ["大眾運輸", "捷運"], "公車": ["大眾運輸", "公車"],
    "長途客運": ["大眾運輸", "客運"], "回數票": ["大眾運輸", "回數票"], "youbike": ["交通", "YouBike"],
    "火車": ["高鐵火車"], "打车租车": ["計程車"], "私家车费用": ["交通", "汽機車"],
    # 交流通讯
    "座机费": ["網路電話"], "上网费": ["網路電話"], "手机费": ["網路電話"], "邮寄费": ["雜項", "郵寄"],
    # 休闲娱乐
    "运动健身": ["健身"], "休闲玩乐": ["娛樂"], "旅游度假": ["旅遊"], "旅館": ["旅遊", "住宿"],
    "腐败聚会": ["社交", "聚餐"], "宠物宝贝": ["寵物"], "3C產品": ["購物", "3C"], "書報雜誌": ["書籍"],
    # 人情往来
    "孝敬家长": ["紅包", "孝親"], "送礼请客": ["社交", "送禮請客"], "慈善捐助": ["捐款"], "还人钱物": ["雜項"],
    # 其他杂项
    "其他支出": ["雜項"], "卡片儲值": ["雜項", "儲值"], "烂账损失": ["雜項"], "意外丢失": ["雜項"],
    # 医疗保健
    "药品费": ["藥品"], "美容费": ["美妝保養"], "保健费": ["保健品"], "治疗费": ["看診"],
    # 学习进修
    "文具用品": ["文具"], "培训进修": ["課程"], "书报杂志": ["書籍"], "書籍": ["書籍"], "雜誌": ["書籍", "雜誌"],
    "数码装备": ["購物", "3C"],
    # 居家物业
    "日常用品": ["日用"], "房租": ["房租"], "水电煤气": ["水電瓦斯"], "维修保养": ["修繕"], "物业管理": ["管理費"],
    # 衣服饰品
    "化妆饰品": ["美妝保養"], "鞋帽包包": ["配件"], "個人理容": ["美髮"], "衣服裤子": ["服飾"],
    # 金融保险
    "银行手续": ["手續費"], "利息支出": ["手續費", "利息"], "保險費": ["保險"], "消费税收": ["雜項", "稅"],
    "投资亏损": ["雜項", "投資虧損"], "按揭还款": ["居家", "房貸"], "赔偿罚款": ["雜項", "罰款"],
    "信用卡": ["雜項", "信用卡"],
    # 收入
    "工资收入": ["薪資"], "加班收入": ["薪資", "加班"], "奖金收入": ["獎金"], "投资收入": ["投資"],
    "利息收入": ["投資", "利息"], "兼职收入": ["兼職"], "经营所得": ["兼職"], "中奖收入": ["獎金", "中獎"],
    "礼金收入": ["紅包"], "意外来钱": ["紅包"], "悠遊卡儲值": ["退款", "悠遊卡"], "回數票轉換": ["退款", "回數票"],
}

NEEDS = {"必要": "必要", "非必要": "非必要", "可降低": "可降低", "可降低的": "可降低"}

HEADER = ["類型", "事件ID", "日期", "時間", "標題", "分頁", "標籤", "性質", "圖片",
          "帳戶ID", "帳戶", "方向", "數量", "單位", "分類", "地點"]
SQLITE_MAGIC = b"SQLite format 3\x00"


def open_db(kbf: str) -> tuple[sqlite3.Connection, str, int]:
    """解開 .kbf，修正檔頭後以唯讀開啟。回傳 (連線, 暫存檔路徑, 附帶照片數)。"""
    with zipfile.ZipFile(kbf) as z:
        names = z.namelist()
        entry = next((n for n in names if n.rsplit("/", 1)[-1] == "mymoney.sqlite"), None)
        if entry is None:
            sys.exit("找不到 mymoney.sqlite，這可能不是隨手記的本機備份（.kbf）")
        data = bytearray(z.read(entry))
        photos = sum(1 for n in names if n.lower().endswith((".jpg", ".jpeg", ".png")))
    if data[:16] != SQLITE_MAGIC:
        data[:16] = SQLITE_MAGIC
    fd, path = tempfile.mkstemp(suffix=".sqlite")
    with os.fdopen(fd, "wb") as f:
        f.write(data)
    con = sqlite3.connect(f"file:{path}?mode=ro", uri=True)
    try:
        if con.execute("pragma quick_check").fetchone()[0] != "ok":
            raise sqlite3.DatabaseError("quick_check failed")
        con.execute("select count(*) from t_transaction").fetchone()
    except sqlite3.DatabaseError as e:
        con.close()
        os.remove(path)
        sys.exit(f"無法讀取帳本資料庫（{e}）。這個版本的備份格式可能不同，請回報。")
    return con, path, photos


def columns(con, table: str) -> set[str]:
    return {r[1] for r in con.execute(f"pragma table_info({table})")}


def base_currency(con) -> str:
    if "defaultCurrencyCode" in columns(con, "t_profile"):
        row = con.execute("select defaultCurrencyCode from t_profile limit 1").fetchone()
        if row and row[0]:
            return row[0]
    # 舊版沒有欄位名稱時：取 t_exchange 最常出現的 buy
    row = con.execute("select buy, count(*) from t_exchange group by buy order by 2 desc limit 1").fetchone()
    return row[0] if row else "TWD"


def rates(con, base: str) -> dict[str, float]:
    out = {base: 1.0}
    for sell, buy, rate in con.execute("select sell, buy, rate from t_exchange"):
        if not rate:
            continue
        if buy == base:
            out.setdefault(sell, float(rate))
        elif sell == base:
            out.setdefault(buy, 1 / float(rate))
    return out


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("kbf", help="隨手記本機備份 .kbf")
    ap.add_argument("-o", "--out", help="輸出的 CSV（預設與 .kbf 同名加 _pinecone.csv）")
    ap.add_argument("--account", choices=["none", "tag", "title"], default="none",
                    help="隨手記的帳戶（現金、悠遊卡…）怎麼保留：none 不保留（預設）、tag 轉成標籤、title 加在標題後")
    ap.add_argument("--members", action="store_true", help="成員（本人、家庭公用…）也轉成標籤")
    ap.add_argument("--keep-names", action="store_true", help="不套用分類對應，直接用隨手記的子分類名稱當標籤")
    ap.add_argument("--keep-zero", action="store_true",
                    help="保留金額為 0 的紀錄（例如別人請客的餐點，可當飲食紀錄）")
    ap.add_argument("--utc-offset", type=float, help="時區（小時，例如 8）。預設用這台電腦的時區")
    a = ap.parse_args()

    out_path = a.out or os.path.splitext(a.kbf)[0] + "_pinecone.csv"
    con, tmp, zip_photos = open_db(a.kbf)
    try:
        base = base_currency(con)
        rate = rates(con, base)
        tz = dt.timezone(dt.timedelta(hours=a.utc_offset)) if a.utc_offset is not None else None

        cats = {pid: (name, parent) for pid, name, parent in
                con.execute("select c.categoryPOID, c.name, p.name from t_category c "
                            "left join t_category p on p.categoryPOID = c.parentCategoryPOID")}
        accounts = {pid: (name, cur) for pid, name, cur in con.execute("select accountPOID, name, currencyType from t_account")}
        merchants = {pid: name for pid, name in con.execute("select tradingEntityPOID, name from t_tradingEntity")}
        tag_rows = {pid: (name, typ) for pid, name, typ in con.execute("select tagPOID, name, tagType from t_tag")}
        tx_tags: dict[int, list[tuple[str, int]]] = collections.defaultdict(list)
        for tid, pid in con.execute("select transactionPOID, projectCategoryPOID from t_transaction_projectcategory_map"):
            if pid in tag_rows:
                tx_tags[tid].append(tag_rows[pid])
        deleted = con.execute("select count(*) from t_deleted_transaction").fetchone()[0] \
            if "transactionPOID" in columns(con, "t_deleted_transaction") else 0
        book = con.execute("select accountBookName from t_profile limit 1").fetchone() \
            if "accountBookName" in columns(con, "t_profile") else None

        skipped = collections.Counter()
        unmapped = collections.Counter()
        foreign = collections.Counter()
        photo_refs = 0
        rows = []
        seen_keys = collections.Counter()

        q = ("select transactionPOID, tradeTime, memo, type, buyerAccountPOID, buyerCategoryPOID, buyerMoney, "
             "sellerAccountPOID, sellerCategoryPOID, relationUnitPOID, photos, photoName "
             "from t_transaction order by tradeTime, transactionPOID")
        for (tid, ms, memo, typ, b_acc, b_cat, money, s_acc, s_cat, merchant, photos, photo_name) in con.execute(q):
            if typ in (2, 3):
                skipped["轉帳"] += 1
                continue
            if typ not in (0, 1):
                skipped["餘額變更、期初餘額等"] += 1
                continue
            amount = float(money or 0)
            if amount == 0 and not a.keep_zero:
                skipped["金額為 0（--keep-zero 可保留）"] += 1
                continue
            if photos or photo_name:
                photo_refs += 1
            expense = typ == 0
            acc_id, cat_id = (b_acc, s_cat) if expense else (s_acc, b_cat)
            acc_name, cur = accounts.get(acc_id, ("", base))
            cur = cur or base
            if cur != base:
                if cur not in rate:
                    skipped[f"{cur} 沒有匯率"] += 1
                    continue
                foreign[cur] += 1
                amount = round(amount * rate[cur], 2)
            amount = abs(amount)

            child, parent = cats.get(cat_id, ("", ""))
            if a.keep_names or not child:
                tags = [child] if child else []
            elif child in CATEGORY_MAP:
                tags = list(CATEGORY_MAP[child])
            else:
                tags = [child]
                unmapped[f"{parent}／{child}" if parent else child] += 1

            need = ""
            for name, ttype in tx_tags.get(tid, []):
                if ttype == 1 and name in NEEDS:
                    need = NEEDS[name]
                elif ttype == 1 or (ttype == 2 and a.members):
                    tags.append(name)
            if a.account == "tag" and acc_name:
                tags.append(acc_name)
            tags = list(dict.fromkeys(t.strip() for t in tags if t and t.strip()))

            title = (memo or "").strip() or (tags[0] if tags else ("支出" if expense else "收入"))
            if a.account == "title" and acc_name:
                title = f"{title}（{acc_name}）"
            when = dt.datetime.fromtimestamp(ms / 1000, tz)
            place = merchants.get(merchant, "") if merchant else ""

            key = (when.strftime("%Y-%m-%d %H:%M"), title, amount)
            seen_keys[key] += 1
            rows.append(["紀錄", f"ssj-{tid}", when.strftime("%Y-%m-%d"), when.strftime("%H:%M"), title,
                         "out" if expense else "in", "|".join(tags), need, "", "money", "金錢",
                         "流出" if expense else "流入", f"{amount:g}", "", tags[0] if tags else "", place])

        with open(out_path, "w", encoding="utf-8-sig", newline="") as f:
            w = csv.writer(f)
            w.writerow(HEADER)
            w.writerows(rows)
    finally:
        con.close()
        os.remove(tmp)

    # ── 報告 ──
    exp = sum(1 for r in rows if r[5] == "out")
    inc = len(rows) - exp
    print(f"帳本：{book[0] if book else '（未知）'}　本位幣：{base}")
    if rows:
        print(f"期間：{rows[0][2]} ～ {rows[-1][2]}")
    print(f"已轉換 {len(rows)} 筆：支出 {exp}、收入 {inc}　→ {out_path}")
    with_need = sum(1 for r in rows if r[7])
    with_place = sum(1 for r in rows if r[15])
    print(f"  有性質 {with_need} 筆、有地點（商家）{with_place} 筆")
    if foreign:
        print("  外幣已換算：" + "、".join(f"{c} {n} 筆" for c, n in foreign.items()))
    if skipped:
        print("略過：" + "、".join(f"{k} {v} 筆" for k, v in skipped.items()))
    if deleted:
        print(f"已刪除的紀錄 {deleted} 筆不轉換")
    if photo_refs:
        print(f"照片：{photo_refs} 筆紀錄有照片，CSV 不含照片（備份裡附了 {zip_photos} 張，"
              "可用 App 的「匯入隨手記備份」一併匯入；其餘只在隨手記雲端）")
    dup = sum(n - 1 for n in seen_keys.values() if n > 1)
    if dup:
        print(f"提醒：有 {dup} 筆和另一筆同一分鐘、同標題、同金額（例如連續搭車）。PineCone v0.3.1 起會各自保留；"
              "較舊版本匯入時會被當成重複略過")
    if unmapped:
        print("沒有對應、直接用原名稱的分類：" + "、".join(f"{k}（{v}）" for k, v in unmapped.most_common()))


if __name__ == "__main__":
    main()
