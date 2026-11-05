#!/usr/bin/env python3
"""把 integration_test 擷取的原始截圖加上標語，輸出 Google Play 用的 1080 × 1920 圖片。

用法：
    python tool/frame_screenshots.py                 # 處理 screenshots/raw/ 底下所有語言
    python tool/frame_screenshots.py --lang zh_TW    # 只處理一種語言
    python tool/frame_screenshots.py --font C:/Windows/Fonts/msjhbd.ttc

輸入：screenshots/raw/<語言>/<序號>_<名稱>.png
輸出：store/screenshots/<語言>/<序號>_<名稱>.png（1080 × 1920，9:16，Play 上限 2:1 以內）

需要 Pillow：pip install pillow
"""

from __future__ import annotations

import argparse
import os
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "screenshots" / "raw"
OUT = ROOT / "store" / "screenshots"

W, H = 1080, 1920
TOP = 150  # 標題第一行的位置
PHONE_W = 860  # 截圖寬度，下緣超出畫面裁掉
PHONE_Y = 470
RADIUS = 44

HONEY = (244, 163, 64)
HONEY_DEEP = (226, 128, 46)
CHESTNUT = (59, 36, 22)
CREAM = (255, 248, 236)

# 以檔名中的名稱對應標語：(標題, 副標)
CAPTIONS: dict[str, dict[str, tuple[str, str]]] = {
    "zh_TW": {
        "home": ("錢、飲食、運動 一本帳", "本月收支和生活帳戶，一眼看完"),
        "record": ("記一筆，三秒完成", "金額、標籤、必要與否一次選好"),
        "quick_entry": ("一句話就能記帳", "打「牛肉麵150 #午餐」自動拆好"),
        "flow_timeline": ("一天的流水，像河道", "時間軸看見每一筆進出"),
        "flow_calendar": ("日曆看出花費起伏", "哪天花多、哪天動得少，一目了然"),
        "report_need": ("哪些錢可以省？", "必要、非必要、可降低自動分好"),
        "report_graph": ("生活關聯圖", "看見花費、熱量與運動的關係"),
        "settings_theme": ("松果主題，淺色深色隨你", "支援繁中、English、한국어、日本語"),
    },
    "en": {
        "home": ("Money, food & workouts", "One ledger for your whole month"),
        "record": ("Log it in seconds", "Amount, tags and need in one go"),
        "quick_entry": ("Just type a sentence", "“Ramen 150 #Lunch” is split for you"),
        "flow_timeline": ("Your day as a timeline", "See every entry flow in and out"),
        "flow_calendar": ("Spot the busy days", "Spending and activity on a calendar"),
        "report_need": ("Where can you save?", "Essential, optional and reducible"),
        "report_graph": ("See how life connects", "Spending, calories and exercise linked"),
        "settings_theme": ("Cozy themes, light or dark", "繁中 · English · 한국어 · 日本語"),
    },
    "ko": {
        "home": ("돈·식단·운동을 한 장부에", "이번 달 수입과 지출을 한눈에"),
        "record": ("몇 초 만에 기록", "금액, 태그, 필요도를 한 번에"),
        "quick_entry": ("한 문장으로 기록", "「라면 8000 #점심」 자동 분류"),
        "flow_timeline": ("하루를 타임라인으로", "모든 입출을 시간순으로 확인"),
        "flow_calendar": ("달력으로 보는 지출 흐름", "많이 쓴 날, 덜 움직인 날이 보여요"),
        "report_need": ("어디서 아낄 수 있을까?", "필수·선택·절약 가능 자동 분류"),
        "report_graph": ("생활 관계도", "지출, 칼로리, 운동의 연결"),
        "settings_theme": ("솔방울 테마, 라이트·다크", "繁中 · English · 한국어 · 日本語"),
    },
    "ja": {
        "home": ("お金・食事・運動をひとつに", "今月の収支と生活アカウントを一目で"),
        "record": ("数秒で記録", "金額・タグ・必要度をまとめて選択"),
        "quick_entry": ("ひとことで記録", "「ラーメン 900 #昼食」を自動で分解"),
        "flow_timeline": ("一日をタイムラインで", "すべての出入りを時間順に"),
        "flow_calendar": ("カレンダーで出費の波", "使いすぎた日、動かなかった日が一目で"),
        "report_need": ("どこを節約できる？", "必要・任意・削減可能を自動で分類"),
        "report_graph": ("生活のつながり", "出費・カロリー・運動の関係が見える"),
        "settings_theme": ("松ぼっくりテーマ", "ライト／ダーク · 4 言語対応"),
    },
}

# Noto Sans CJK 的 .ttc 內字型順序：JP, KR, SC, TC, HK
TTC_INDEX = {"ja": 0, "ko": 1, "zh_TW": 3, "en": 3}

FONT_CANDIDATES = {
    "bold": [
        "/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc",
        "/System/Library/Fonts/PingFang.ttc",
    ],
    "regular": [
        "/usr/share/fonts/opentype/noto/NotoSansCJK-Medium.ttc",
        "/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc",
        "/System/Library/Fonts/PingFang.ttc",
    ],
}
# Windows 內建字型（依語言）
WIN_FONTS = {
    "zh_TW": ("msjhbd.ttc", "msjh.ttc"),
    "en": ("segoeuib.ttf", "segoeui.ttf"),
    "ko": ("malgunbd.ttf", "malgun.ttf"),
    "ja": ("YuGothB.ttc", "YuGothM.ttc"),
}


def load_font(lang: str, weight: str, size: int, override: str | None) -> ImageFont.FreeTypeFont:
    paths: list[tuple[str, int]] = []
    if override:
        paths.append((override, 0))
    windir = os.environ.get("WINDIR")
    if windir:
        name = WIN_FONTS.get(lang, WIN_FONTS["en"])[0 if weight == "bold" else 1]
        paths.append((str(Path(windir) / "Fonts" / name), 0))
    for p in FONT_CANDIDATES[weight]:
        paths.append((p, TTC_INDEX.get(lang, 0) if p.endswith(".ttc") and "Noto" in p else 0))
    for p, idx in paths:
        if Path(p).exists():
            try:
                return ImageFont.truetype(p, size, index=idx)
            except OSError:
                continue
    sys.exit(f"找不到可用的 {lang} 字型，請用 --font 指定")


def fit_font(draw, text, lang, weight, size, max_w, override):
    while size > 24:
        f = load_font(lang, weight, size, override)
        if draw.textlength(text, font=f) <= max_w:
            return f
        size -= 4
    return load_font(lang, weight, size, override)


def background() -> Image.Image:
    bg = Image.new("RGB", (W, H), HONEY)
    d = ImageDraw.Draw(bg)
    for y in range(H):
        t = y / H
        c = tuple(round(HONEY[i] + (HONEY_DEEP[i] - HONEY[i]) * t) for i in range(3))
        d.line([(0, y), (W, y)], fill=c)
    # 幾顆淡淡的圓點，呼應松果紋路
    dots = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    dd = ImageDraw.Draw(dots)
    for x, y, r in [(90, 110, 70), (1000, 300, 110), (60, 900, 50), (1030, 1300, 80)]:
        dd.ellipse([x - r, y - r, x + r, y + r], fill=(255, 248, 236, 40))
    bg.paste(dots, (0, 0), dots)
    return bg


def frame(src: Path, dst: Path, lang: str, font_override: str | None) -> None:
    key = src.stem.split("_", 1)[1] if "_" in src.stem else src.stem
    title, sub = CAPTIONS.get(lang, CAPTIONS["en"]).get(key, ("", ""))

    img = background()
    d = ImageDraw.Draw(img)
    if title:
        f1 = fit_font(d, title, lang, "bold", 76, W - 160, font_override)
        d.text((W / 2, TOP), title, font=f1, fill=CHESTNUT, anchor="mt")
    if sub:
        f2 = fit_font(d, sub, lang, "regular", 44, W - 140, font_override)
        d.text((W / 2, TOP + 120), sub, font=f2, fill=CREAM, anchor="mt")

    shot = Image.open(src).convert("RGB")
    h = round(shot.height * PHONE_W / shot.width)
    shot = shot.resize((PHONE_W, h), Image.LANCZOS)
    x = (W - PHONE_W) // 2

    # 陰影
    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        [x, PHONE_Y + 16, x + PHONE_W, PHONE_Y + 16 + h], RADIUS, fill=(80, 40, 10, 90)
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(24))
    img.paste(shadow, (0, 0), shadow)

    # 外框（像手機邊框）+ 圓角截圖
    border = 12
    ImageDraw.Draw(img).rounded_rectangle(
        [x - border, PHONE_Y - border, x + PHONE_W + border, PHONE_Y + h + border],
        RADIUS + border,
        fill=CHESTNUT,
    )
    mask = Image.new("L", (PHONE_W, h), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, PHONE_W - 1, h - 1], RADIUS, fill=255)
    img.paste(shot, (x, PHONE_Y), mask)

    dst.parent.mkdir(parents=True, exist_ok=True)
    img.save(dst, optimize=True)
    print(f"  {dst.relative_to(ROOT)}")


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--lang", help="只處理這個語言（zh_TW、en、ko、ja）")
    ap.add_argument("--font", help="指定字型檔（找不到內建字型時用）")
    ap.add_argument("--raw", default=str(RAW), help="原始截圖資料夾")
    ap.add_argument("--out", default=str(OUT), help="輸出資料夾")
    a = ap.parse_args()

    raw, out = Path(a.raw), Path(a.out)
    langs = [a.lang] if a.lang else sorted(p.name for p in raw.iterdir() if p.is_dir()) if raw.exists() else []
    if not langs:
        sys.exit(f"{raw} 底下沒有截圖，先執行 flutter drive（見 docs/10-上架審核資料.md）")
    for lang in langs:
        files = sorted((raw / lang).glob("*.png"))
        print(f"{lang}: {len(files)} 張")
        for f in files:
            frame(f, out / lang / f.name, lang, a.font)


if __name__ == "__main__":
    main()
