#!/usr/bin/env python3
"""產生 test/fixtures/sample.kbf：合成的迷你隨手記備份（不含任何真實資料），給 Dart 測試用。

刻意涵蓋 SQLite 解析器的各種情況：
- 頁大小 1024、600 多筆交易 → B-tree 有內部頁
- 一筆 3000 字的備註 → payload 溢位頁
- t_category 建表後才 ALTER TABLE ADD COLUMN hidden DEFAULT 0 → 舊紀錄沒存這欄
- t_tradingEntity 用 INTEGER PRIMARY KEY → 值就是 rowid
- 負整數（root 分類 -1）、小數金額、中文字

執行：python tool/make_kbf_fixture.py（會覆寫 test/fixtures/sample.kbf）
"""

import os
import sqlite3
import tempfile
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "test", "fixtures", "sample.kbf")
# 同一個資料庫，但 ZIP 每個檔案都強制帶 ZIP64 額外欄位（大型備份會用到的格式）
OUT64 = os.path.join(ROOT, "test", "fixtures", "sample_zip64.kbf")

# 2024-01-02 04:30:00 UTC
T = 1704169800000


def build(db_path):
    con = sqlite3.connect(db_path)
    con.execute("pragma page_size = 1024")
    con.executescript("""
    create table t_profile (tradingEntityPOID long, defaultCurrencyCode varchar(10), accountBookName varchar(100));
    create table t_account (accountPOID long primary key, name varchar(100), currencyType varchar(10));
    create table t_category (categoryPOID long, name varchar(100), parentCategoryPOID long, depth integer);
    create table t_tag (tagPOID long, name varchar(100), tagType integer);
    create table t_tradingEntity (tradingEntityPOID INTEGER PRIMARY KEY, name varchar(100));
    create table t_exchange (sell varchar(10), buy varchar(10), rate decimal(12,6));
    create table t_transaction_projectcategory_map (transactionPOID long, projectCategoryPOID long, type integer);
    create table t_deleted_transaction (transactionPOID long, tradeTime long);
    create table t_transaction (transactionPOID long, tradeTime long, memo varchar(100), type integer,
      buyerAccountPOID long, buyerCategoryPOID long, buyerMoney decimal(12,2),
      sellerAccountPOID long, sellerCategoryPOID long, sellerMoney decimal(12,2),
      relationUnitPOID long, photos text, photoName varchar(100));
    """)
    con.execute("insert into t_profile values (-3, 'TWD', '測試帳本')")
    con.executemany("insert into t_account values (?,?,?)",
                    [(1, "現金", "TWD"), (2, "現金cny", "CNY"), (3, "銀行", "TWD"), (4, "日幣", "JPY")])
    con.executemany("insert into t_category values (?,?,?,?)", [
        (-1, "root", 0, 0), (10, "食品酒水", -1, 1), (11, "午餐", 10, 2), (12, "捷運", 10, 2),
        (13, "自訂分類", 10, 2), (20, "职业收入", -1, 1), (21, "工资收入", 20, 2)])
    con.execute("alter table t_category add column hidden integer default 0")
    con.executemany("insert into t_tag values (?,?,?)", [(100, "可降低", 1), (101, "非常態", 1), (102, "老婆", 2)])
    con.execute("insert into t_tradingEntity (tradingEntityPOID, name) values (500, '全家超商')")
    con.execute("insert into t_exchange values ('CNY', 'TWD', 4.5)")
    con.execute("insert into t_deleted_transaction values (9999, ?)", (T,))

    tx = []
    for i in range(1, 601):
        cat = 11 if i % 2 else 12
        money = (i % 7) * 10 + 5
        memo = "長備註" * 1000 if i == 7 else ""
        merchant = 500 if i == 1 else 0
        # 1：一張照片在備份裡；2：兩張，一張在備份裡、一張只在雲端（photos 以逗號分隔）
        photos = {1: "a.jpg", 2: "b.jpg,group4_M00_cloud.jpg"}.get(i)
        photo_name = photos.split(",")[0] if photos else ""
        tx.append((i, T + i * 60000, memo, 0, 1, 0, money, 0, cat, money, merchant, photos, photo_name))
    tx += [
        (1000, T + 700 * 60000, "火鍋", 0, 2, 0, 100, 0, 13, 100, 0, None, ""),          # CNY → 450
        (1001, T + 701 * 60000, "", 1, 0, 21, 40000, 3, 0, 40000, 0, None, ""),           # 收入
        (1002, T, "", 2, 1, 0, 50, 3, 0, 50, 0, None, ""),                                # 轉帳
        (1003, T, "", 3, 1, 0, 50, 3, 0, 50, 0, None, ""),                                # 轉帳
        (1004, T, "余额变更", 8, 0, 0, -30, 1, 0, -30, 0, None, ""),                     # 餘額變更
        (1005, T + 702 * 60000, "請客", 0, 1, 0, 0, 0, 11, 0, 0, None, ""),             # 0 元
        (1006, T + 703 * 60000, "", 0, 1, 0, 12.5, 0, 12, 12.5, 0, None, ""),           # 同一分鐘兩趟車
        (1007, T + 703 * 60000 + 5000, "", 0, 1, 0, 12.5, 0, 12, 12.5, 0, None, ""),
        (1008, T + 704 * 60000, "壽司", 0, 4, 0, 1000, 0, 13, 1000, 0, None, ""),       # 沒有匯率的 JPY
    ]
    con.executemany("insert into t_transaction values (?,?,?,?,?,?,?,?,?,?,?,?,?)", tx)
    con.executemany("insert into t_transaction_projectcategory_map values (?,?,1)", [(1, 100), (1, 101), (1, 102)])
    con.commit()
    con.close()


def main():
    with tempfile.TemporaryDirectory() as d:
        db = os.path.join(d, "mymoney.sqlite")
        build(db)
        with open(db, "rb") as f:
            data = bytearray(f.read())
    data[:16] = bytes(13) + b"\x46\xff\x00"  # 隨手記改過的檔頭
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with zipfile.ZipFile(OUT, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr(zipfile.ZipInfo("mymoney.sqlite", (2024, 1, 2, 0, 0, 0)), bytes(data), zipfile.ZIP_DEFLATED)
        z.writestr(zipfile.ZipInfo("backup_info", (2024, 1, 2, 0, 0, 0)), b"{}")
        z.writestr(zipfile.ZipInfo("123/a.jpg", (2024, 1, 2, 0, 0, 0)), b"jpg", zipfile.ZIP_STORED)
        z.writestr(zipfile.ZipInfo("123/b.jpg", (2024, 1, 2, 0, 0, 0)), b"bjpg", zipfile.ZIP_DEFLATED)
    with zipfile.ZipFile(OUT64, "w", zipfile.ZIP_DEFLATED) as z:
        for name, payload in [("mymoney.sqlite", bytes(data)), ("backup_info", b"{}"), ("123/a.jpg", b"jpg"),
                              ("123/b.jpg", b"bjpg")]:
            info = zipfile.ZipInfo(name, (2024, 1, 2, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            with z.open(info, "w", force_zip64=True) as f:
                f.write(payload)
    print(f"{OUT}: {os.path.getsize(OUT)} bytes, sqlite {len(data)} bytes")
    print(f"{OUT64}: {os.path.getsize(OUT64)} bytes")


if __name__ == "__main__":
    main()
