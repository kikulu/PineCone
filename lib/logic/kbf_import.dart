import 'dart:io' show File, FileSystemException, Platform;
import 'dart:typed_data';

import '../l10n/l10n.dart';
import '../models/models.dart';
import 'csv_io.dart' show ImportResult;
import 'sqlite_reader.dart';
import 'zip_reader.dart';

/// 隨手記（Feidee MyMoney）本機備份 .kbf 的匯入。規則與 tool/kbf2csv.py 相同（docs/02「隨手記備份」）。
///
/// 分兩段：[parseKbf] 只做位元組解析（不碰語言、可在背景 isolate 執行），
/// [importKbf] 依目前語言與選項轉成 [ImportResult]。

enum KbfError { notZip, noDatabase, unreadable, tooLarge }

class KbfException implements Exception {
  KbfException(this.error, [this.detail = '']);
  final KbfError error;
  final String detail;
  @override
  String toString() => 'KbfException(${error.name}) $detail';
}

class KbfTransaction {
  const KbfTransaction({
    required this.id,
    required this.tradeTime,
    required this.memo,
    required this.type,
    required this.buyerAccount,
    required this.buyerCategory,
    required this.money,
    required this.sellerAccount,
    required this.sellerCategory,
    required this.merchant,
    this.photos = const [],
  });
  final int id, tradeTime, type, buyerAccount, buyerCategory, sellerAccount, sellerCategory, merchant;
  final String memo;
  final double money;

  /// 照片檔名（photos 欄以逗號分隔，沒有時用 photoName）。多數只存在隨手記雲端。
  final List<String> photos;
  bool get hasPhoto => photos.isNotEmpty;
}

/// 從 .kbf 讀出的原始資料（只有基本型別，可在 isolate 之間傳遞）。
class KbfBook {
  KbfBook({
    required this.bookName,
    required this.baseCurrency,
    required this.rates,
    required this.categories,
    required this.accounts,
    required this.merchants,
    required this.tags,
    required this.transactionTags,
    required this.transactions,
    required this.deletedCount,
    required this.bundledPhotos,
    this.photoEntries = const {},
  });

  final String bookName, baseCurrency;

  /// 幣別 → 換成本位幣的匯率。
  final Map<String, double> rates;

  /// 分類 id → (名稱, 父分類名稱)。
  final Map<int, (String, String)> categories;

  /// 帳戶 id → (名稱, 幣別)。
  final Map<int, (String, String)> accounts;

  /// 商家 id → 名稱。
  final Map<int, String> merchants;

  /// 標籤 id → (名稱, 種類：1 項目、2 成員)。
  final Map<int, (String, int)> tags;

  /// 交易 id → 標籤 id。
  final Map<int, List<int>> transactionTags;
  final List<KbfTransaction> transactions;
  final int deletedCount, bundledPhotos;

  /// 備份裡的照片：檔名 → (ZIP 內完整路徑, 解壓後大小)。只記位置，匯入照片時才讀。
  final Map<String, (String, int)> photoEntries;
}

const _sqliteMagic = 'SQLite format 3\u0000';

int _int(Object? v) => v is int ? v : (v is double ? v.toInt() : int.tryParse('$v') ?? 0);
double _num(Object? v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
String _str(Object? v) => v == null ? '' : '$v';

/// 帳本資料庫解壓後的上限；超過時不解析，避免手機記憶體不足而閃退。
const kbfMaxDatabaseBytes = 512 * 1024 * 1024;

/// 解析記憶體中的 .kbf（小檔案、測試用）。格式不對時丟出 [KbfException]。
KbfBook parseKbf(Uint8List bytes) {
  if (!ZipReader.looksLikeZip(bytes)) throw KbfException(KbfError.notZip);
  final ZipReader zip;
  try {
    zip = ZipReader(bytes);
  } on ZipFormatException catch (e) {
    throw KbfException(KbfError.notZip, e.message);
  }
  return _parseZip(zip);
}

/// 直接從檔案解析 .kbf：只讀 ZIP 的中央目錄與 mymoney.sqlite，照片不會讀進記憶體，
/// 幾百 MB 的備份也只用到帳本資料庫大小的記憶體。給背景 isolate 用（只傳路徑，不傳位元組）。
KbfBook parseKbfFile(String path) {
  final f = File(path);
  final raf = f.openSync();
  try {
    final head = raf.readSync(4);
    if (!ZipReader.looksLikeZip(head)) throw KbfException(KbfError.notZip);
    final ZipReader zip;
    try {
      zip = ZipReader.file(raf);
    } on ZipFormatException catch (e) {
      throw KbfException(KbfError.notZip, e.message);
    }
    return _parseZip(zip);
  } on FileSystemException catch (e) {
    throw KbfException(KbfError.unreadable, e.message);
  } finally {
    raf.closeSync();
  }
}

KbfBook _parseZip(ZipReader zip) {
  final entry = zip.find((n) => n.split('/').last == 'mymoney.sqlite');
  if (entry == null) throw KbfException(KbfError.noDatabase);
  final imageRe = RegExp(r'\.(jpe?g|png|webp|heic)$', caseSensitive: false);
  final photoEntries = <String, (String, int)>{
    for (final e in zip.entries)
      if (imageRe.hasMatch(e.name)) e.name.split('/').last: (e.name, e.size),
  };
  final bundledPhotos = photoEntries.length;

  if (entry.size > kbfMaxDatabaseBytes) throw KbfException(KbfError.tooLarge, '${entry.size}');

  try {
    var db = zip.read(entry);
    if (db.length < 100) throw KbfException(KbfError.unreadable, 'database too small');
    // 隨手記只換掉了前 16 個位元組，換回 SQLite 的檔頭即可
    try {
      db[0] = db[0];
    } on UnsupportedError {
      db = Uint8List.fromList(db);
    }
    for (var i = 0; i < 16; i++) {
      db[i] = _sqliteMagic.codeUnitAt(i);
    }
    final s = SqliteReader(db);
    if (!s.hasTable('t_transaction')) throw KbfException(KbfError.unreadable, 'no t_transaction');
    Iterable<Map<String, Object?>> rows(String t) => s.hasTable(t) ? s.rows(t) : const [];

    final profile = rows('t_profile').firstOrNull ?? const {};
    var base = _str(profile['defaultCurrencyCode']);
    final exchange = rows('t_exchange').toList();
    if (base.isEmpty) {
      final count = <String, int>{};
      for (final r in exchange) {
        count.update(_str(r['buy']), (v) => v + 1, ifAbsent: () => 1);
      }
      base = count.isEmpty ? 'TWD' : (count.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;
    }
    final rates = <String, double>{base: 1};
    for (final r in exchange) {
      final rate = _num(r['rate']);
      if (rate == 0) continue;
      final sell = _str(r['sell']), buy = _str(r['buy']);
      if (buy == base) {
        rates.putIfAbsent(sell, () => rate);
      } else if (sell == base) {
        rates.putIfAbsent(buy, () => 1 / rate);
      }
    }

    final catRows = rows('t_category').toList();
    final catName = {for (final r in catRows) _int(r['categoryPOID']): _str(r['name'])};
    final categories = {
      for (final r in catRows) _int(r['categoryPOID']): (_str(r['name']), catName[_int(r['parentCategoryPOID'])] ?? ''),
    };
    final accounts = {
      for (final r in rows('t_account')) _int(r['accountPOID']): (_str(r['name']), _str(r['currencyType'])),
    };
    final merchants = {for (final r in rows('t_tradingEntity')) _int(r['tradingEntityPOID']): _str(r['name'])};
    final tags = {for (final r in rows('t_tag')) _int(r['tagPOID']): (_str(r['name']), _int(r['tagType']))};
    final txTags = <int, List<int>>{};
    for (final r in rows('t_transaction_projectcategory_map')) {
      txTags.putIfAbsent(_int(r['transactionPOID']), () => []).add(_int(r['projectCategoryPOID']));
    }
    final txs = [
      for (final r in s.rows('t_transaction'))
        KbfTransaction(
          id: _int(r['transactionPOID']),
          tradeTime: _int(r['tradeTime']),
          memo: _str(r['memo']).trim(),
          type: _int(r['type']),
          buyerAccount: _int(r['buyerAccountPOID']),
          buyerCategory: _int(r['buyerCategoryPOID']),
          money: _num(r['buyerMoney']),
          sellerAccount: _int(r['sellerAccountPOID']),
          sellerCategory: _int(r['sellerCategoryPOID']),
          merchant: _int(r['relationUnitPOID']),
          photos: _photoNames(_str(r['photos']), _str(r['photoName'])),
        ),
    ]..sort((a, b) => a.tradeTime != b.tradeTime ? a.tradeTime.compareTo(b.tradeTime) : a.id.compareTo(b.id));

    return KbfBook(
      bookName: _str(profile['accountBookName']),
      baseCurrency: base,
      rates: rates,
      categories: categories,
      accounts: accounts,
      merchants: merchants,
      tags: tags,
      transactionTags: txTags,
      transactions: txs,
      deletedCount: rows('t_deleted_transaction').length,
      bundledPhotos: bundledPhotos,
      photoEntries: photoEntries,
    );
  } on KbfException {
    rethrow;
  } on SqliteFormatException catch (e) {
    throw KbfException(KbfError.unreadable, e.message);
  } on ZipFormatException catch (e) {
    throw KbfException(KbfError.unreadable, e.message);
  } on RangeError catch (e) {
    throw KbfException(KbfError.unreadable, '$e');
  }
}

List<String> _photoNames(String photos, String photoName) {
  final names = <String>[
    for (final p in (photos.isNotEmpty ? photos : photoName).split(','))
      if (p.trim().isNotEmpty) p.trim().split('/').last,
  ];
  return names.toSet().toList();
}

/// 隨手記的帳戶（現金、悠遊卡…）怎麼保留。
enum KbfAccountMode { none, tag, title }

class KbfOptions {
  const KbfOptions({this.keepZero = false, this.account = KbfAccountMode.none, this.members = false});

  /// 保留金額為 0 的紀錄（例如別人請客的餐點）。
  final bool keepZero;
  final KbfAccountMode account;

  /// 成員（本人、家庭公用…）轉成標籤。
  final bool members;
}

/// 匯入結果之外，給畫面顯示的補充資訊。
class KbfStats {
  KbfStats({
    this.photoRecords = 0,
    this.photoRecordsAvailable = 0,
    this.photoFiles = 0,
    this.photoBytes = 0,
    this.foreign = const {},
    this.sameMinute = 0,
  });

  /// 有照片的紀錄數。
  final int photoRecords;

  /// 其中照片確實附在備份裡、可以匯入的紀錄數（其餘只在隨手記雲端）。
  final int photoRecordsAvailable;

  /// 可匯入的照片張數與解壓後的總大小。
  final int photoFiles, photoBytes;
  int get photoRecordsCloudOnly => photoRecords - photoRecordsAvailable;

  /// 幣別 → 換算的筆數。
  final Map<String, int> foreign;

  /// 和另一筆同一分鐘、同標題、同金額的筆數（ID 不同，會各自保留）。
  final int sameMinute;
}

/// 依語言產生標籤清單。
typedef KbfTagsBuilder = List<String> Function(S t);

/// 隨手記子分類 → PineCone 標籤（第一個是主標籤；後面的原名稱保留較細的分類）。
/// 沒列到的子分類直接用原名稱。和 tool/kbf2csv.py 的 CATEGORY_MAP 一致。
final Map<String, KbfTagsBuilder> kbfCategoryMap = {
  // 食品酒水
  '早午晚餐': (t) => [t.tagDining], '早餐': (t) => [t.tagBreakfast], '午餐': (t) => [t.tagLunch],
  '晚餐': (t) => [t.tagDinner], '宵夜': (t) => [t.tagLateNight], '下午茶': (t) => [t.tagSnack, '下午茶'],
  '零食': (t) => [t.tagSnack], '水果零食': (t) => [t.tagSnack, '水果'], '飲料': (t) => [t.tagDrink],
  '水': (t) => [t.tagDrink, '水'], '烟酒茶': (t) => [t.tagDrink, '菸酒茶'], '食材': (t) => [t.tagGroceries],
  // 行车交通
  '公共交通': (t) => [t.tagTransit], '捷運': (t) => [t.tagTransit, '捷運'], '公車': (t) => [t.tagTransit, '公車'],
  '長途客運': (t) => [t.tagTransit, '客運'], '回數票': (t) => [t.tagTransit, '回數票'],
  'youbike': (t) => [t.tagTransport, 'YouBike'], '火車': (t) => [t.tagTrain], '打车租车': (t) => [t.tagTaxi],
  '私家车费用': (t) => [t.tagTransport, '汽機車'],
  // 交流通讯
  '座机费': (t) => [t.tagInternet], '上网费': (t) => [t.tagInternet], '手机费': (t) => [t.tagInternet],
  '邮寄费': (t) => [t.tagMisc, '郵寄'],
  // 休闲娱乐
  '运动健身': (t) => [t.tagFitness], '休闲玩乐': (t) => [t.tagFun], '旅游度假': (t) => [t.tagTravel],
  '旅館': (t) => [t.tagTravel, '住宿'], '腐败聚会': (t) => [t.tagSocial, '聚餐'], '宠物宝贝': (t) => [t.tagPets],
  '3C產品': (t) => [t.tagShopping, '3C'], '書報雜誌': (t) => [t.tagBooks],
  // 人情往来
  '孝敬家长': (t) => [t.tagGift, '孝親'], '送礼请客': (t) => [t.tagSocial, '送禮請客'],
  '慈善捐助': (t) => [t.tagDonation], '还人钱物': (t) => [t.tagMisc],
  // 其他杂项
  '其他支出': (t) => [t.tagMisc], '卡片儲值': (t) => [t.tagMisc, '儲值'], '烂账损失': (t) => [t.tagMisc],
  '意外丢失': (t) => [t.tagMisc],
  // 医疗保健
  '药品费': (t) => [t.tagMedicine], '美容费': (t) => [t.tagBeauty], '保健费': (t) => [t.tagSupplement],
  '治疗费': (t) => [t.tagClinic],
  // 学习进修
  '文具用品': (t) => [t.tagStationery], '培训进修': (t) => [t.tagCourses], '书报杂志': (t) => [t.tagBooks],
  '書籍': (t) => [t.tagBooks], '雜誌': (t) => [t.tagBooks, '雜誌'], '数码装备': (t) => [t.tagShopping, '3C'],
  // 居家物业
  '日常用品': (t) => [t.tagDaily], '房租': (t) => [t.tagRent], '水电煤气': (t) => [t.tagUtilities],
  '维修保养': (t) => [t.tagRepair], '物业管理': (t) => [t.tagMgmtFee],
  // 衣服饰品
  '化妆饰品': (t) => [t.tagBeauty], '鞋帽包包': (t) => [t.tagAccessories], '個人理容': (t) => [t.tagHaircut],
  '衣服裤子': (t) => [t.tagClothes],
  // 金融保险
  '银行手续': (t) => [t.tagFees], '利息支出': (t) => [t.tagFees, '利息'], '保險費': (t) => [t.tagInsurance],
  '消费税收': (t) => [t.tagMisc, '稅'], '投资亏损': (t) => [t.tagMisc, '投資虧損'],
  '按揭还款': (t) => [t.tagHome, '房貸'], '赔偿罚款': (t) => [t.tagMisc, '罰款'], '信用卡': (t) => [t.tagMisc, '信用卡'],
  // 收入
  '工资收入': (t) => [t.tagSalary], '加班收入': (t) => [t.tagSalary, '加班'], '奖金收入': (t) => [t.tagBonus],
  '投资收入': (t) => [t.tagInvest], '利息收入': (t) => [t.tagInvest, '利息'], '兼职收入': (t) => [t.tagSideJob],
  '经营所得': (t) => [t.tagSideJob], '中奖收入': (t) => [t.tagBonus, '中獎'], '礼金收入': (t) => [t.tagGift],
  '意外来钱': (t) => [t.tagGift], '悠遊卡儲值': (t) => [t.tagRefund, '悠遊卡'],
  '回數票轉換': (t) => [t.tagRefund, '回數票'],
};

/// 依選項把 [book] 轉成可匯入的事件。略過原因依 [t] 的語言。
(ImportResult, KbfStats) importKbf(KbfBook book, KbfOptions o, [S? strings]) {
  final t = strings ?? tr;
  final skipped = <String, int>{};
  void skip(String reason) => skipped.update(reason, (v) => v + 1, ifAbsent: () => 1);
  final foreign = <String, int>{};
  final seen = <String, int>{};
  var photos = 0, photosAvailable = 0, photoFiles = 0, photoBytes = 0;
  final events = <LedgerEvent>[];

  for (final x in book.transactions) {
    if (x.type == 2 || x.type == 3) {
      skip(t.kbfSkipTransfer);
      continue;
    }
    if (x.type != 0 && x.type != 1) {
      skip(t.kbfSkipBalance);
      continue;
    }
    var amount = x.money;
    if (amount == 0 && !o.keepZero) {
      skip(t.kbfSkipZero);
      continue;
    }
    final expense = x.type == 0;
    final (accName, accCur) = book.accounts[expense ? x.buyerAccount : x.sellerAccount] ?? ('', '');
    final cur = accCur.isEmpty ? book.baseCurrency : accCur;
    if (cur != book.baseCurrency) {
      final rate = book.rates[cur];
      if (rate == null) {
        skip(t.kbfSkipNoRate(cur));
        continue;
      }
      foreign.update(cur, (v) => v + 1, ifAbsent: () => 1);
      amount = (amount * rate * 100).roundToDouble() / 100;
    }
    amount = amount.abs();
    if (x.hasPhoto) {
      photos++;
      final inZip = [for (final n in x.photos) book.photoEntries[n]].whereType<(String, int)>().toList();
      if (inZip.isNotEmpty) {
        photosAvailable++;
        photoFiles += inZip.length;
        photoBytes += inZip.fold(0, (a, e) => a + e.$2);
      }
    }

    final (child, _) = book.categories[expense ? x.sellerCategory : x.buyerCategory] ?? ('', '');
    final tags = <String>[
      if (child.isNotEmpty) ...(kbfCategoryMap[child]?.call(t) ?? [child]),
    ];
    Need? need;
    for (final id in book.transactionTags[x.id] ?? const <int>[]) {
      final tag = book.tags[id];
      if (tag == null) continue;
      final (name, kind) = tag;
      final n = kind == 1 ? Need.fromId(name) : null;
      if (n != null) {
        need = n;
      } else if (kind == 1 || (kind == 2 && o.members)) {
        tags.add(name);
      }
    }
    if (o.account == KbfAccountMode.tag && accName.isNotEmpty) tags.add(accName);
    final unique = <String>[
      for (final s in tags)
        if (s.trim().isNotEmpty) s.trim(),
    ].toSet().toList();

    var title = x.memo.isNotEmpty ? x.memo : (unique.isNotEmpty ? unique.first : (expense ? t.expense : t.income));
    if (o.account == KbfAccountMode.title && accName.isNotEmpty) title = '$title（$accName）';
    final time = DateTime.fromMillisecondsSinceEpoch(x.tradeTime);
    final place = book.merchants[x.merchant];

    final key = '${time.year}-${time.month}-${time.day} ${time.hour}:${time.minute}|$title|$amount';
    seen.update(key, (v) => v + 1, ifAbsent: () => 1);

    events.add(LedgerEvent(
      id: 'ssj-${x.id}',
      time: time,
      title: title,
      tab: expense ? 'out' : 'in',
      tags: unique.isEmpty ? null : unique,
      need: need,
      place: place,
      lines: [LedgerLine(acc: 'money', dir: expense ? -1 : 1, amt: amount, cat: unique.isEmpty ? '' : unique.first)],
    ));
  }
  return (
    ImportResult(events: events, snaps: const [], skipped: skipped),
    KbfStats(
      photoRecords: photos,
      photoRecordsAvailable: photosAvailable,
      photoFiles: photoFiles,
      photoBytes: photoBytes,
      foreign: foreign,
      sameMinute: seen.values.where((n) => n > 1).fold(0, (a, n) => a + n - 1),
    ),
  );
}

// ── 照片 ───────────────────────────────────────────────

/// 一筆紀錄要匯入的照片：ZIP 內路徑 → 存到 PineCone 照片資料夾的檔名。
class KbfPhotoJob {
  const KbfPhotoJob(this.eventId, this.files);
  final String eventId;

  /// (ZIP 內完整路徑, 目的檔名)。
  final List<(String, String)> files;
}

/// 目的檔名：固定加 ssj_ 前綴，重複匯入時同一張照片不會存兩份。
String kbfPhotoFileName(String original) => 'ssj_${original.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_')}';

/// 列出 [events]（importKbf 產生的）之中、照片附在備份裡的那些，要匯入哪些照片。
List<KbfPhotoJob> kbfPhotoJobs(KbfBook book, Iterable<LedgerEvent> events) {
  final byId = {for (final x in book.transactions) 'ssj-${x.id}': x};
  final jobs = <KbfPhotoJob>[];
  for (final e in events) {
    final x = byId[e.id];
    if (x == null || !x.hasPhoto) continue;
    final files = <(String, String)>[
      for (final n in x.photos)
        if (book.photoEntries[n] != null) (book.photoEntries[n]!.$1, kbfPhotoFileName(n)),
    ];
    if (files.isNotEmpty) jobs.add(KbfPhotoJob(e.id, files));
  }
  return jobs;
}

/// 在背景 isolate 執行：從 [kbfPath] 取出 [jobs] 的照片，逐張寫到 [destDir]（一次只有一張在記憶體）。
/// 目的檔已存在就略過（視為成功）。回傳 事件 ID → 成功存好的檔名。
Map<String, List<String>> extractKbfPhotos(String kbfPath, String destDir, List<KbfPhotoJob> jobs) {
  final raf = File(kbfPath).openSync();
  final out = <String, List<String>>{};
  try {
    final zip = ZipReader.file(raf);
    final byName = {for (final e in zip.entries) e.name: e};
    for (final job in jobs) {
      for (final (entryName, dest) in job.files) {
        final target = File('$destDir${Platform.pathSeparator}$dest');
        try {
          if (!target.existsSync()) {
            final entry = byName[entryName];
            if (entry == null) continue;
            final tmp = File('${target.path}.part');
            tmp.writeAsBytesSync(zip.read(entry), flush: true);
            tmp.renameSync(target.path);
          }
          out.putIfAbsent(job.eventId, () => []).add(dest);
        } on FileSystemException {
          // 空間不足等：略過這張，其他照片照常匯入
        } on ZipFormatException {
          // 這張照片損毀：略過
        }
      }
    }
  } finally {
    raf.closeSync();
  }
  return out;
}
