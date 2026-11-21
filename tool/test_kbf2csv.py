#!/usr/bin/env python3
"""tool/kbf2csv.py 的測試：自己做一個迷你 .kbf（不含任何真實資料）再轉換。

執行：python tool/test_kbf2csv.py
"""

import csv
import os
import sqlite3
import subprocess
import sys
import tempfile
import unittest
import zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
TOOL = os.path.join(HERE, "kbf2csv.py")

SCHEMA = """
create table t_profile (defaultCurrencyCode varchar(10), accountBookName varchar(100));
create table t_account (accountPOID long, name varchar(100), currencyType varchar(10));
create table t_category (categoryPOID long, name varchar(100), parentCategoryPOID long);
create table t_tag (tagPOID long, name varchar(100), tagType integer);
create table t_tradingEntity (tradingEntityPOID long, name varchar(100));
create table t_exchange (sell varchar(10), buy varchar(10), rate decimal(12,6));
create table t_transaction_projectcategory_map (transactionPOID long, projectCategoryPOID long, type integer);
create table t_deleted_transaction (transactionPOID long);
create table t_transaction (transactionPOID long, tradeTime long, memo varchar(100), type integer,
  buyerAccountPOID long, buyerCategoryPOID long, buyerMoney decimal(12,2),
  sellerAccountPOID long, sellerCategoryPOID long, sellerMoney decimal(12,2),
  relationUnitPOID long, photos text, photoName varchar(100));
"""

# 2024-01-02 12:30 UTC+8 = 04:30 UTC
T = 1704169800000


def make_kbf(path):
    db = path + ".sqlite"
    con = sqlite3.connect(db)
    con.executescript(SCHEMA)
    con.executemany("insert into t_account values (?,?,?)", [(1, "現金", "TWD"), (2, "現金cny", "CNY"), (3, "銀行", "TWD")])
    con.executemany("insert into t_category values (?,?,?)", [
        (10, "食品酒水", 0), (11, "午餐", 10), (12, "捷運", 10), (13, "自訂分類", 10),
        (20, "职业收入", 0), (21, "工资收入", 20)])
    con.executemany("insert into t_tag values (?,?,?)", [(100, "可降低", 1), (101, "非常態", 1), (102, "老婆", 2)])
    con.execute("insert into t_tradingEntity values (500, '全家超商')")
    con.execute("insert into t_exchange values ('CNY', 'TWD', 4.5)")
    con.executemany("insert into t_transaction values (?,?,?,?,?,?,?,?,?,?,?,?,?)", [
        # 支出：午餐、可降低、非常態、成員、商家
        (1, T, "", 0, 1, 0, 120, 0, 11, 120, 500, "a.jpg", "a.jpg"),
        # 同一分鐘的兩趟捷運
        (2, T, "", 0, 1, 0, 25, 0, 12, 25, 0, None, ""),
        (3, T, "", 0, 1, 0, 25, 0, 12, 25, 0, None, ""),
        # 外幣
        (4, T + 60000, "火鍋", 0, 2, 0, 100, 0, 13, 100, 0, None, ""),
        # 收入
        (5, T + 120000, "", 1, 0, 21, 40000, 3, 0, 40000, 0, None, ""),
        # 轉帳兩端、餘額變更、0 元
        (6, T, "", 2, 1, 0, 50, 3, 0, 50, 0, None, ""),
        (7, T, "", 3, 1, 0, 50, 3, 0, 50, 0, None, ""),
        (8, T, "余额变更", 8, 0, 0, 10, 1, 0, 10, 0, None, ""),
        (9, T, "請客", 0, 1, 0, 0, 0, 11, 0, 0, None, ""),
    ])
    con.executemany("insert into t_transaction_projectcategory_map values (?,?,1)", [(1, 100), (1, 101), (1, 102)])
    con.execute("insert into t_profile values ('TWD', '測試帳本')")
    con.commit()
    con.close()
    with open(db, "rb") as f:
        data = bytearray(f.read())
    os.remove(db)
    data[:16] = bytes(13) + b"\x46\xff\x00"  # 隨手記改過的檔頭
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("mymoney.sqlite", bytes(data))
        z.writestr("backup_info", b"x")
        z.writestr("123/a.jpg", b"jpg")


class Kbf2CsvTest(unittest.TestCase):
    def run_tool(self, *args):
        with tempfile.TemporaryDirectory() as d:
            kbf = os.path.join(d, "t.kbf")
            out = os.path.join(d, "t.csv")
            make_kbf(kbf)
            p = subprocess.run([sys.executable, "-I", TOOL, kbf, "-o", out, "--utc-offset", "8", *args],
                               capture_output=True, text=True, encoding="utf-8")
            self.assertEqual(p.returncode, 0, p.stderr)
            with open(out, encoding="utf-8-sig") as f:
                rows = list(csv.DictReader(f))
            return rows, p.stdout

    def test_basic_conversion(self):
        rows, report = self.run_tool()
        self.assertEqual(len(rows), 5)
        lunch = next(r for r in rows if r["事件ID"] == "ssj-1")
        self.assertEqual((lunch["日期"], lunch["時間"]), ("2024-01-02", "12:30"))
        self.assertEqual(lunch["標題"], "午餐")
        self.assertEqual(lunch["標籤"], "午餐|非常態")
        self.assertEqual(lunch["性質"], "可降低")
        self.assertEqual(lunch["地點"], "全家超商")
        self.assertEqual((lunch["分頁"], lunch["方向"], lunch["數量"], lunch["帳戶ID"]), ("out", "流出", "120", "money"))
        self.assertEqual(lunch["圖片"], "")

        mrt = [r for r in rows if r["標題"] == "大眾運輸"]
        self.assertEqual(len(mrt), 2)
        self.assertEqual(mrt[0]["標籤"], "大眾運輸|捷運")

        hotpot = next(r for r in rows if r["事件ID"] == "ssj-4")
        self.assertEqual((hotpot["標題"], hotpot["數量"], hotpot["標籤"]), ("火鍋", "450", "自訂分類"))

        salary = next(r for r in rows if r["事件ID"] == "ssj-5")
        self.assertEqual((salary["分頁"], salary["方向"], salary["標籤"]), ("in", "流入", "薪資"))

        self.assertIn("轉帳 2 筆", report)
        self.assertIn("金額為 0", report)
        self.assertIn("CNY 1 筆", report)
        self.assertIn("1 筆和另一筆同一分鐘", report)
        self.assertIn("食品酒水／自訂分類", report)

    def test_options(self):
        rows, _ = self.run_tool("--keep-zero", "--account", "tag", "--members")
        self.assertEqual(len(rows), 6)
        lunch = next(r for r in rows if r["事件ID"] == "ssj-1")
        self.assertEqual(lunch["標籤"], "午餐|非常態|老婆|現金")
        rows, _ = self.run_tool("--keep-names", "--account", "title")
        mrt = next(r for r in rows if r["事件ID"] == "ssj-2")
        self.assertEqual((mrt["標籤"], mrt["標題"]), ("捷運", "捷運（現金）"))

    def test_rejects_non_kbf(self):
        with tempfile.TemporaryDirectory() as d:
            bad = os.path.join(d, "bad.kbf")
            with zipfile.ZipFile(bad, "w") as z:
                z.writestr("hello.txt", "hi")
            p = subprocess.run([sys.executable, "-I", TOOL, bad], capture_output=True, text=True, encoding="utf-8")
            self.assertNotEqual(p.returncode, 0)
            self.assertIn("mymoney.sqlite", p.stderr)


if __name__ == "__main__":
    unittest.main()
