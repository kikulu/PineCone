#!/usr/bin/env python3
"""產生 lib/l10n/strings.dart。

用法：python3 tool/gen_l10n.py
文字來源：tool/l10n_strings.py 的 STRINGS，每筆為
    (key, 參數, 繁中, 英文, 韓文, 日文)
參數為 Dart 參數宣告（例如 'int n, String name'），沒有參數時填 ''。
字串內用 $n、${name} 引用參數。
"""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from l10n_strings import STRINGS  # noqa: E402

LANGS = [
    ('SZhTw', "Locale('zh', 'TW')", 2),
    ('SEn', "Locale('en')", 3),
    ('SKo', "Locale('ko')", 4),
    ('SJa', "Locale('ja')", 5),
]


def dart_str(s: str) -> str:
    # 整段只有一個 ${運算式} 時直接回傳運算式，避免 unnecessary_string_interpolations
    whole = re.fullmatch(r'\$\{([^{}]+)\}', s)
    if whole:
        return whole.group(1)
    s = s.replace('\\', '\\\\').replace("'", "\\'").replace('\n', '\\n')
    # 不是參數的 $（例如貨幣符號）要跳脫
    s = re.sub(r'\$(?![A-Za-z_{])', r'\\$', s)
    return "'" + s + "'"


def check():
    seen = set()
    keys = {e[0] for e in STRINGS}
    errors = []
    for e in STRINGS:
        if len(e) != 6:
            errors.append(f'{e[0]}: 需要 6 個欄位')
            continue
        key, params = e[0], e[1]
        if key in seen:
            errors.append(f'{key}: 重複')
        seen.add(key)
        names = [p.split()[-1] for p in params.split(',') if p.strip()]
        for i, text in enumerate(e[2:]):
            if not text:
                errors.append(f'{key}: 第 {i + 1} 個語言是空的')
            used = set(re.findall(r'\$\{?([A-Za-z_][A-Za-z0-9_]*)', text))
            for u in used - set(names) - keys:
                errors.append(f'{key}: 用了未宣告的參數 ${u}')
    if errors:
        print('\n'.join(errors))
        sys.exit(1)


def main():
    check()
    out = [
        '// 由 tool/gen_l10n.py 產生，請勿手動修改；要改文字請編輯 tool/l10n_strings.py 後重新產生。',
        '// ignore_for_file: lines_longer_than_80_chars',
        "import 'package:flutter/widgets.dart' show Locale;",
        '',
        '/// 所有介面字串。每種語言一個子類別。',
        'abstract class S {',
        '  const S();',
        '  Locale get locale;',
    ]
    for key, params, *_ in STRINGS:
        out.append(f'  String {key}({params});' if params else f'  String get {key};')
    out.append('}')
    for cls, loc, idx in LANGS:
        out += ['', f'class {cls} extends S {{', f'  const {cls}();', '  @override', f'  Locale get locale => const {loc};']
        for e in STRINGS:
            key, params, text = e[0], e[1], e[idx]
            out.append('  @override')
            if params:
                out.append(f'  String {key}({params}) => {dart_str(text)};')
            else:
                out.append(f'  String get {key} => {dart_str(text)};')
        out.append('}')
    path = os.path.join(HERE, '..', 'lib', 'l10n', 'strings.dart')
    with open(path, 'w', encoding='utf-8') as f:
        f.write('\n'.join(out) + '\n')
    print(f'{len(STRINGS)} 個字串 → lib/l10n/strings.dart')


if __name__ == '__main__':
    main()
