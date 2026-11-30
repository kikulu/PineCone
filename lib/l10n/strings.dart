// 由 tool/gen_l10n.py 產生，請勿手動修改；要改文字請編輯 tool/l10n_strings.py 後重新產生。
// ignore_for_file: lines_longer_than_80_chars
import 'package:flutter/widgets.dart' show Locale;

/// 所有介面字串。每種語言一個子類別。
abstract class S {
  const S();
  Locale get locale;
  String get appTagline;
  String get followSystem;
  String get save;
  String get cancel;
  String get delete;
  String get undo;
  String get ok;
  String get add;
  String get addShort;
  String get next;
  String get done;
  String get again;
  String get untitled;
  String get total;
  String get all;
  String get income;
  String get expense;
  String get balance;
  String get inflow;
  String get outflow;
  String get net;
  String get tags;
  String get time;
  String get photos;
  String get note;
  String get need;
  String get item;
  String get takePhoto;
  String get gallery;
  String get noTags;
  String get noTemplates;
  String countUnit(int n);
  String recordsCount(int n);
  String rowsCount(int n);
  String photosCount(int n);
  String timesCount(int n);
  String get listSep;
  String get deletedToast;
  String get copyright;
  String get today;
  String get yesterday;
  String get thisWeek;
  String get thisMonth;
  String get thisYear;
  String get weekdaysMonFirst;
  String get weekdaysSunFirstShort;
  String monthDay(int m, int d);
  String get monthsShort;
  String monthDayWeekday(int m, int d, String w);
  String yearMonth(int y, int m);
  String monthOnly(int m);
  String yearOnly(int y);
  String get weekShort;
  String get yearShort;
  String lastDays(int n);
  String get navHome;
  String get navFlow;
  String get navReport;
  String get navSettings;
  String get photosUnavailable;
  String get cameraDenied;
  String get galleryDenied;
  String get trendNeedsTwoDays;
  String logoLabel(String name);
  String get loading;
  String welcome(String name);
  String get readBelowFirst;
  String get mitNotice;
  String get disclaimer;
  String get agreeCheck;
  String get getStarted;
  String get license;
  String get mitSummaryTitle;
  String get mitSummary;
  String get thirdPartyLicenses;
  String get about;
  String aboutApp(String name);
  String get disclaimerTitle;
  String get disc1Title;
  String get disc1Body;
  String get disc2Title;
  String get disc2Body;
  String get disc3Title;
  String get disc3Body;
  String get disc4Title;
  String get disc4Body;
  String get disc5Title;
  String get disc5Body;
  String get theme;
  String get language;
  String get themeSystemHint;
  String get themePineconeLight;
  String get themePineconeLightHint;
  String get themePineconeDark;
  String get themePineconeDarkHint;
  String get themeMintLight;
  String get themeMintLightHint;
  String get themeMintDark;
  String get themeMintDarkHint;
  String get themeNote;
  String get languageNote;
  String recordedToast(String title, String summary);
  String get quickTitle;
  String get quickSubtitle;
  String get quickHint;
  String get quickExamples;
  String get quickSend;
  String get recModeBasic;
  String get quickEntryDesc;
  String get detailEntryDesc;
  String get plusOpens;
  String get plusOpensNote;
  String get entryLast;
  String get entryQuick;
  String get entryDetail;
  String get entryAsk;
  String get commonTags;
  String get allTags;
  String get manageTags;
  String get commonPlaces;
  String get savePlace;
  String get placeIsSaved;
  String placeSaved(String name);
  String get addPlace;
  String get editPlace;
  String get placesNote;
  String get noPlaces;
  String placeDeleted(String name);
  String get placesFromRecords;
  String timesUsed(int n);
  String get placeDefaultTags;
  String placeExists(String name);
  String get recModeQuick;
  String get quickPreview;
  String get quickPreviewNone;
  String quickPreviewEditor(String title);
  String get quickTryExamples;
  String get todayRecords;
  String get allRecords;
  String get todayEmpty;
  String get allSectionsHidden;
  String get editHomeSections;
  String monthExpenseTitle(String unit);
  String get monthIncome;
  String get budgetLeft;
  String get monthBalance;
  String reducibleHint(String amount, String unit);
  String monthBudget(String amount);
  String usedPercent(int p);
  String get lifeAccountsToday;
  String get tapRingForDetail;
  String kcalNetLine(String net, String inflow, String outflow, String base);
  String get periodOverview;
  String incomeAmount(String n);
  String expenseAmount(String n);
  String get bodyStatus;
  String get snapshotNoSum;
  String get enterNumber;
  String metricRecorded(String name, String value, String unit);
  String get update;
  String get record;
  String get secHero;
  String get secHeroHint;
  String get secRings;
  String get secRingsHint;
  String get secPeriod;
  String get secPeriodHint;
  String get secMetrics;
  String get secMetricsHint;
  String get secToday;
  String get secTodayHint;
  String get flowTitle;
  String flowMonthSummary(int n, String expense);
  String get noMatchThisMonth;
  String inShort(String n);
  String outShort(String n);
  String get timelineLeft;
  String get timelineRight;
  String get noRecordsThisDay;
  String get modeList;
  String get modeTimeline;
  String get modeCalendar;
  String get pickMonth;
  String get backToThisMonth;
  String get prevYear;
  String get nextYear;
  String get prevMonth;
  String get prevPeriod;
  String get nextPeriod;
  String get pickPeriod;
  String get rangeDay;
  String get rangeWeek;
  String get rangeMonth;
  String get rangeYear;
  String get noMatchInRange;
  String flowRangeSummary(int n, String expense);
  String todayValue(String v);
  String get nextMonth;
  String accountThisMonth(String name, String tag);
  String get recordTitle;
  String get templates;
  String get pickTemplateOrTab;
  String get enterAmountFirst;
  String get enterAmountBeforeTemplate;
  String savedAsTemplate(String name);
  String tagDeletedOldKept(String name);
  String get discardTitle;
  String get discardBody;
  String get keepEditing;
  String get discard;
  String get multiLines;
  String backfillDay(String day);
  String get pickTags;
  String get pickItem;
  String get needPlaceholder;
  String alsoRecord(String name);
  String get photoPlaceholderCamera;
  String get photoPlaceholderFile;
  String get noteHint;
  String get saveAsTemplate;
  String get noTemplatesYet;
  String get tapToRecord;
  String tapToRecordOn(String day);
  String get numberPad;
  String get doneManaging;
  String get manage;
  String get recordItems;
  String inputOf(String label, String unit);
  String get inputAmount;
  String get collapse;
  String get recentlyUsed;
  String get noTagsInTab;
  String get newTagHint;
  String get newTag;
  String get needEssentialDesc;
  String get needOptionalDesc;
  String get needReducibleDesc;
  String get saveCheck;
  String get needOneLine;
  String savedToast(String title);
  String get editRecord;
  String get multiLineRecord;
  String get event;
  String get eventHint;
  String get linesHint;
  String get moreFields;
  String get amountHint;
  String get categoryHint;
  String get addLine;
  String get saveAsTemplateLong;
  String get reportTitle;
  String totalAndDaily(String total, String daily, String unit);
  String dashedDailyGoal(String n);
  String dashedBudgetDaily(String n);
  String latestValue(String n, String unit);
  String get pieExpense;
  String get pieNeed;
  String get piePlace;
  String get monthByPlace;
  String get piePlaceNote;
  String get placeOut;
  String get placeIn;
  String get placeAny;
  String get placeHintOut;
  String get placeHintIn;
  String get placeUnset;
  String get pieKcal;
  String get pieExercise;
  String get monthByNeed;
  String get monthByTag;
  String get noDataThisMonth;
  String thisMonthOf(String name);
  String get pieNeedNote;
  String get pieTagNote;
  String get relationGraph;
  String get graphNote;
  String get graphEmpty;
  String nodeCount(String label, int n);
  String get noTagTogether;
  String mostWith(String list);
  String get exerciseVsNot;
  String get dailyAverage;
  String exerciseDays(int n);
  String noExerciseDays(int n);
  String get crossAccountNote;
  String get untagged;
  String get unset;
  String get other;
  String goalOver(String n);
  String goalLeft(String n);
  String get goalDone;
  String goalShort(String n);
  String get noGoal;
  String goalSummary(String period, String measure, String kind, String value, String unit);
  String get perMonth;
  String get perDay;
  String get goalMax;
  String get goalMin;
  String get settingsTitle;
  String get secOperation;
  String get secRecords;
  String get secData;
  String get secAbout;
  String get oneHand;
  String get onLeft;
  String get onRight;
  String get off;
  String get homeSectionsTitle;
  String shownOf(int a, int b);
  String get accountsAndGoals;
  String get bodyMetrics;
  String get commonTemplates;
  String get backupImportExport;
  String get oneHandSubtitle;
  String get dominantHand;
  String get leftHand;
  String get rightHand;
  String get swipeNote;
  String get resetDefault;
  String get homeSectionsNote;
  String get recordDefaults;
  String get recordDefaultsNote;
  String get startTab;
  String get firstTab;
  String get perTabDefaults;
  String get defaultItem;
  String get lastUsedItem;
  String get defaultTags;
  String get defaultTagsNote;
  String get defaultNeed;
  String get noneOption;
  String get extraFields;
  String get extraFieldsNote;
  String get clearTabDefaults;
  String tagsN(int n);
  String hiddenFieldsN(int n);
  String get grpFood;
  String get grpClothing;
  String get grpHousing;
  String get grpTransport;
  String get grpEducation;
  String get grpFun;
  String get grpMedical;
  String get grpOther;
  String get tagGroceries;
  String get tagDelivery;
  String get tagClothes;
  String get tagShoes;
  String get tagAccessories;
  String get tagBeauty;
  String get tagHaircut;
  String get tagLaundry;
  String get tagRent;
  String get tagUtilities;
  String get tagInternet;
  String get tagFurniture;
  String get tagMgmtFee;
  String get tagRepair;
  String get tagTransit;
  String get tagTaxi;
  String get tagFuel;
  String get tagParking;
  String get tagCarCare;
  String get tagTrain;
  String get tagFlight;
  String get tagTuition;
  String get tagBooks;
  String get tagCourses;
  String get tagStationery;
  String get tagMovies;
  String get tagGames;
  String get tagTravel;
  String get tagFitness;
  String get tagHobby;
  String get tagClinic;
  String get tagMedicine;
  String get tagDental;
  String get tagInsurance;
  String get tagPets;
  String get tagDonation;
  String get tagFees;
  String get tagMisc;
  String get selectedLabel;
  String get openSourceTitle;
  String get openSourceNote;
  String get searchOrAddTag;
  String addTagNamed(String name);
  String get addSuggestedTags;
  String addedSuggestedTags(int n);
  String get noNewSuggestedTags;
  String autoFilledFrom(String name);
  String get chooseIcon;
  String get noIcon;
  String get tapIconToChange;
  String get iconCatFood;
  String get iconCatDrink;
  String get iconCatSnack;
  String get iconCatTransport;
  String get iconCatShopping;
  String get iconCatHome;
  String get iconCatFun;
  String get iconCatHealth;
  String get iconCatSport;
  String get iconCatMoney;
  String get iconCatPeople;
  String get iconCatOther;
  String get reportLayout;
  String get reportLayoutNote;
  String get rsPie;
  String get rsPieHint;
  String get rsCross;
  String get rsCrossHint;
  String get rsGraph;
  String get rsGraphHint;
  String get rsAccounts;
  String get rsAccountsHint;
  String get rsMetrics;
  String get rsMetricsHint;
  String get chartType;
  String get chartDonut;
  String get chartRank;
  String get chartBar;
  String get chartLine;
  String get noReportSections;
  String get addAccount;
  String get accountsNote;
  String get basicInfo;
  String get icon;
  String get name;
  String get unit;
  String get inflowName;
  String get outflowName;
  String get quickDefaultDir;
  String get inPlus;
  String get outMinus;
  String get dailyBase;
  String get dailyBaseNote;
  String get goal;
  String get whichNumber;
  String get goalType;
  String get goalValue;
  String get period;
  String currentGoal(String s);
  String deleteAccountQ(String name);
  String get deleteAccountBody;
  String get deleteThisAccount;
  String get addMetric;
  String get metricsNote;
  String get scale;
  String get tagsNote;
  String tabTags(String name);
  String get newTagFieldHint;
  String tagDeleted(String name);
  String get templatesNote;
  String templateDeleted(String name);
  String get exportCsv;
  String exportedTo(String path);
  String exportSubject(String app, String name);
  String get exportFallbackClipboard;
  String get cannotOpenFile;
  String get pasteCsv;
  String get pasteCsvHint;
  String get pastedContent;
  String get notUtf8;
  String get noDataRows;
  String get dataNote;
  String get chooseSaveLocation;
  String get shareToSave;
  String get importCsvFile;
  String importCsvFileSub(String app);
  String get pasteCsvImport;
  String get excelNote;
  String get fullBackup;
  String get copyFullBackup;
  String get copyFullBackupSub;
  String copiedKb(String kb);
  String get restoreBackup;
  String get restoreBackupSub;
  String get restoreBackupHint;
  String get restoreDone;
  String get badFormat;
  String get clearAllQ;
  String get clearAllBody;
  String get cleared;
  String get clearAll;
  String importedSummary(int added);
  String get importKbfFile;
  String get importKbfFileSub;
  String get kbfReading;
  String get kbfTooLarge;
  String get kbfNotKbf;
  String get kbfUnreadable;
  String kbfFormat(String book, int n);
  String get kbfKeepZero;
  String get kbfKeepZeroSub;
  String get kbfMembers;
  String get kbfAccountMode;
  String get kbfAccountNone;
  String get kbfAccountTag;
  String get kbfAccountTitle;
  String get kbfRulesNote;
  String kbfForeignNote(String base, String list);
  String get kbfPhotos;
  String kbfPhotosSub(int n, String size, int cloud);
  String kbfPhotosNone(int cloud);
  String kbfPhotosProgress(int done, int total);
  String get kbfStop;
  String kbfDeletedNote(int n);
  String get kbfSkipTransfer;
  String get kbfSkipBalance;
  String get kbfSkipZero;
  String kbfSkipNoRate(String cur);
  String importedSnaps(int n);
  String importedPhotos(int n);
  String importedDup(int n);
  String importedFailed(int n);
  String get importCsv;
  String nativeFormat(String app, int n);
  String otherFormat(int n);
  String get columnMapping;
  String get redetect;
  String get notUsed;
  String exampleValue(String v);
  String get mappingNote;
  String get options;
  String get skipTransfers;
  String get categoriesAsTags;
  String get skipDuplicates;
  String get skipDuplicatesSub;
  String get preview;
  String canImport(int n);
  String get mapDateAmountFirst;
  String cannotImportList(String list);
  String reasonRows(String reason, int n);
  String willAddAccounts(String list);
  String get nothingToImport;
  String moreRecords(int n);
  String importN(int n);
  String get fieldDate;
  String get fieldTime;
  String get fieldType;
  String get fieldAmount;
  String get fieldCategory;
  String get fieldSubcategory;
  String get fieldNote;
  String get fieldProject;
  String get fieldMerchant;
  String get fieldAccount;
  String get skipReasonBadDateQty;
  String get skipReasonTransfer;
  String get skipReasonBadDateAmount;
  String get importedTitle;
  String get needEssential;
  String get needOptional;
  String get needReducible;
  String get tabOut;
  String get tabIn;
  String get tabFood;
  String get tabSport;
  String get tabHealth;
  String get xKcal;
  String get xProtein;
  String get xSpend;
  String get xWater;
  String get xBurned;
  String get dMoney;
  String get dMoneyUnit;
  String get dKcal;
  String get dProtein;
  String get dWater;
  String get dExercise;
  String get dSleep;
  String get dMinUnit;
  String get dHourUnit;
  String get dIntake;
  String get dBurn;
  String get dDrink;
  String get dWeight;
  String get dMood;
  String get dNewAccount;
  String get dNewMetric;
  String get dTimesUnit;
  String get tplBeefNoodles;
  String get tplBreakfast;
  String get tplWater;
  String get tplGym;
  String get tplJog;
  String get tplSleep;
  String get tplSalary;
  String get tagDining;
  String get tagTransport;
  String get tagShopping;
  String get tagDaily;
  String get tagHome;
  String get tagFun;
  String get tagMedical;
  String get tagLearning;
  String get tagSocial;
  String get tagSubscription;
  String get tagSalary;
  String get tagBonus;
  String get tagInvest;
  String get tagSideJob;
  String get tagRefund;
  String get tagGift;
  String get tagBreakfast;
  String get tagLunch;
  String get tagDinner;
  String get tagSnack;
  String get tagDrink;
  String get tagLateNight;
  String get tagEatOut;
  String get tagCook;
  String get tagRun;
  String get tagWeights;
  String get tagSwim;
  String get tagCycle;
  String get tagYoga;
  String get tagWalk;
  String get tagBall;
  String get tagWakeUp;
  String get tagBedtime;
  String get tagSupplement;
  String get tagBackfill;
}

class SZhTw extends S {
  const SZhTw();
  @override
  Locale get locale => const Locale('zh', 'TW');
  @override
  String get appTagline => '記一次，全部入帳';
  @override
  String get followSystem => '跟隨系統';
  @override
  String get save => '儲存';
  @override
  String get cancel => '取消';
  @override
  String get delete => '刪除';
  @override
  String get undo => '復原';
  @override
  String get ok => '確定';
  @override
  String get add => '新增';
  @override
  String get addShort => '加入';
  @override
  String get next => '下一步';
  @override
  String get done => '完成';
  @override
  String get again => '再記';
  @override
  String get untitled => '未命名';
  @override
  String get total => '合計';
  @override
  String get all => '全部';
  @override
  String get income => '收入';
  @override
  String get expense => '支出';
  @override
  String get balance => '結餘';
  @override
  String get inflow => '流入';
  @override
  String get outflow => '流出';
  @override
  String get net => '淨額';
  @override
  String get tags => '標籤';
  @override
  String get time => '時間';
  @override
  String get photos => '圖片';
  @override
  String get note => '備註';
  @override
  String get need => '性質';
  @override
  String get item => '項目';
  @override
  String get takePhoto => '拍照';
  @override
  String get gallery => '相簿';
  @override
  String get noTags => '沒有標籤';
  @override
  String get noTemplates => '沒有範本';
  @override
  String countUnit(int n) => '$n 個';
  @override
  String recordsCount(int n) => '$n 筆';
  @override
  String rowsCount(int n) => '$n 列';
  @override
  String photosCount(int n) => '$n 張';
  @override
  String timesCount(int n) => '$n 次';
  @override
  String get listSep => '、';
  @override
  String get deletedToast => '已刪除';
  @override
  String get copyright => 'Copyright (c) 2026 kikulu';
  @override
  String get today => '今天';
  @override
  String get yesterday => '昨天';
  @override
  String get thisWeek => '本週';
  @override
  String get thisMonth => '本月';
  @override
  String get thisYear => '本年';
  @override
  String get weekdaysMonFirst => '一,二,三,四,五,六,日';
  @override
  String get weekdaysSunFirstShort => '日,一,二,三,四,五,六';
  @override
  String monthDay(int m, int d) => '$m月$d日';
  @override
  String get monthsShort => '1月,2月,3月,4月,5月,6月,7月,8月,9月,10月,11月,12月';
  @override
  String monthDayWeekday(int m, int d, String w) => '$m月$d日 週$w';
  @override
  String yearMonth(int y, int m) => '$y年$m月';
  @override
  String monthOnly(int m) => '$m月';
  @override
  String yearOnly(int y) => '$y年';
  @override
  String get weekShort => '週';
  @override
  String get yearShort => '年';
  @override
  String lastDays(int n) => '近 $n 天';
  @override
  String get navHome => '首頁';
  @override
  String get navFlow => '流水';
  @override
  String get navReport => '報表';
  @override
  String get navSettings => '設定';
  @override
  String get photosUnavailable => '這個裝置目前無法使用圖片功能';
  @override
  String get cameraDenied => '無法開啟相機，請確認權限';
  @override
  String get galleryDenied => '無法開啟相簿，請確認權限';
  @override
  String get trendNeedsTwoDays => '至少要兩天的紀錄才畫得出趨勢';
  @override
  String logoLabel(String name) => '$name 標誌';
  @override
  String get loading => '載入中…';
  @override
  String welcome(String name) => '歡迎使用 $name';
  @override
  String get readBelowFirst => '開始之前，請閱讀以下說明';
  @override
  String get mitNotice => '本軟體以 MIT 授權釋出，全文見「設定 › 關於 › 授權條款」。';
  @override
  String get disclaimer => '免責聲明';
  @override
  String get agreeCheck => '我已閱讀並同意以上說明';
  @override
  String get getStarted => '開始使用';
  @override
  String get license => '授權條款';
  @override
  String get mitSummaryTitle => 'MIT 授權（中文摘要）';
  @override
  String get mitSummary => '你可以免費使用、複製、修改、合併、發佈、再授權及販售本軟體，唯一條件是在所有副本或主要部分保留上述著作權聲明與授權聲明。本軟體按現狀提供，不附任何保證，作者不對任何損害負責。此摘要僅供理解，法律效力以英文全文為準。';
  @override
  String get thirdPartyLicenses => '第三方開放原始碼套件授權';
  @override
  String get about => '關於';
  @override
  String aboutApp(String name) => '關於 $name';
  @override
  String get disclaimerTitle => '使用前請閱讀';
  @override
  String get disc1Title => '僅供參考，不是專業建議';
  @override
  String get disc1Body => '本 App 提供個人紀錄與統計，內容僅供參考，不構成醫療、營養、健身、財務、投資或法律建議。';
  @override
  String get disc2Title => '健康數值可能不準確';
  @override
  String get disc2Body => '熱量、蛋白質等數值多為你輸入或估計的數字，可能與實際不同。如有健康疑慮、特殊飲食或運動需求，請諮詢醫師、營養師或其他專業人員。';
  @override
  String get disc3Title => '財務數字以你的輸入為準';
  @override
  String get disc3Body => '收支、預算與統計依你輸入的資料計算，不代表任何銀行或金融機構的帳務紀錄。';
  @override
  String get disc4Title => '請自行備份資料';
  @override
  String get disc4Body => '資料儲存在你的裝置上。解除安裝、清除 App 資料、更換或遺失裝置都可能造成資料遺失，請定期使用「設定 › 備份、匯入與匯出」匯出備份。';
  @override
  String get disc5Title => '不提供任何保證';
  @override
  String get disc5Body => '本軟體依 MIT 授權「按現狀」提供，不提供任何明示或默示的保證。在法律允許的範圍內，開發者不對使用或無法使用本 App 所造成的任何損失負責。';
  @override
  String get theme => '主題';
  @override
  String get language => '語言';
  @override
  String get themeSystemHint => '自動切換松果淺色／深色';
  @override
  String get themePineconeLight => '松果・淺色';
  @override
  String get themePineconeLightHint => '奶油底 · 蜂蜜橘 · 栗子棕';
  @override
  String get themePineconeDark => '松果・深色';
  @override
  String get themePineconeDarkHint => '夜巢底 · 暖蜂蜜 · 嫩芽綠';
  @override
  String get themeMintLight => '薄荷・淺色';
  @override
  String get themeMintLightHint => '原本的薄荷綠 + 天空藍';
  @override
  String get themeMintDark => '薄荷・深色';
  @override
  String get themeMintDarkHint => '原本色系的深色版';
  @override
  String get themeNote => '預設為「跟隨系統」：手機切到深色模式時自動換成松果深色。這個設定只存在這台裝置。';
  @override
  String get languageNote => '「跟隨系統」會使用手機的語言；不支援的語言會顯示英文。你已建立的帳戶、標籤與範本名稱不會自動翻譯。';
  @override
  String recordedToast(String title, String summary) => '已記「$title」：$summary';
  @override
  String get quickTitle => '一句話記帳';
  @override
  String get quickSubtitle => '打一句話，自動拆成多筆；#標籤、@地點';
  @override
  String get quickHint => '例如：牛肉麵150 #午餐';
  @override
  String get quickExamples => '牛肉麵150 #午餐|咖啡 85 @星巴克 #可降低|喝水500|跑步 40分鐘|薪水';
  @override
  String get quickSend => '記下來';
  @override
  String get recModeBasic => '詳細';
  @override
  String get quickEntryDesc => '打一句話就記好，例如「牛肉麵150 #午餐 @永康街」';
  @override
  String get detailEntryDesc => '用數字鍵盤，逐欄填寫標籤、地點、熱量、照片';
  @override
  String get plusOpens => '按 ＋ 開啟';
  @override
  String get plusOpensNote => '長按 ＋ 一律開啟快速；從流水的帳戶篩選進來時一律詳細。';
  @override
  String get entryLast => '上次用的模式';
  @override
  String get entryQuick => '快速（一句話）';
  @override
  String get entryDetail => '詳細';
  @override
  String get entryAsk => '每次詢問';
  @override
  String get commonTags => '常用';
  @override
  String get allTags => '全部標籤';
  @override
  String get manageTags => '管理標籤';
  @override
  String get commonPlaces => '常用地點';
  @override
  String get savePlace => '加入常用地點';
  @override
  String get placeIsSaved => '已在常用地點';
  @override
  String placeSaved(String name) => '已加入常用地點「$name」，之後選它會帶入目前的標籤';
  @override
  String get addPlace => '新增地點';
  @override
  String get editPlace => '編輯地點';
  @override
  String get placesNote => '記一筆的地點欄位會先列出常用地點（★），選了會一併加上它的預設標籤。拖曳左邊的把手調整順序。';
  @override
  String get noPlaces => '還沒有常用地點。可在記一筆的地點欄位按 ☆，或從下方紀錄裡常出現的地點加入。';
  @override
  String placeDeleted(String name) => '已移除常用地點「$name」（紀錄上的地點不變）';
  @override
  String get placesFromRecords => '紀錄裡常出現的地點';
  @override
  String timesUsed(int n) => '用過 $n 次';
  @override
  String get placeDefaultTags => '預設標籤（選這個地點時自動加上）';
  @override
  String placeExists(String name) => '「$name」已經在常用地點裡';
  @override
  String get recModeQuick => '快速';
  @override
  String get quickPreview => '將記下';
  @override
  String get quickPreviewNone => '還看不懂這句，試試「品名 金額 #標籤」';
  @override
  String quickPreviewEditor(String title) => '「$title」沒有數字，送出後打開進階編輯';
  @override
  String get quickTryExamples => '點一下範例試試';
  @override
  String get todayRecords => '今日流水';
  @override
  String get allRecords => '全部流水 ›';
  @override
  String get todayEmpty => '今天還沒記帳。\n點下方 ＋ 或在上方打「牛肉麵150」，\n會同時記到金錢、熱量和蛋白質。';
  @override
  String get allSectionsHidden => '所有區塊都已隱藏';
  @override
  String get editHomeSections => '調整首頁區塊';
  @override
  String monthExpenseTitle(String unit) => '本月支出（$unit）';
  @override
  String get monthIncome => '本月收入';
  @override
  String get budgetLeft => '預算餘額';
  @override
  String get monthBalance => '本月結餘';
  @override
  String reducibleHint(String amount, String unit) => '📉 其中「可降低」$amount $unit，是最容易省下來的部分';
  @override
  String monthBudget(String amount) => '月預算 $amount';
  @override
  String usedPercent(int p) => '已用 $p%';
  @override
  String get lifeAccountsToday => '今日生活帳戶';
  @override
  String get tapRingForDetail => '點圓環看明細';
  @override
  String kcalNetLine(String net, String inflow, String outflow, String base) => '熱量淨額 $net kcal（攝取 $inflow − 運動 $outflow − 基礎代謝 $base）';
  @override
  String get periodOverview => '收支概覽';
  @override
  String incomeAmount(String n) => '收入 $n';
  @override
  String expenseAmount(String n) => '支出 $n';
  @override
  String get bodyStatus => '身體狀態';
  @override
  String get snapshotNoSum => '快照，不累加';
  @override
  String get enterNumber => '請輸入數字';
  @override
  String metricRecorded(String name, String value, String unit) => '已記錄$name $value $unit';
  @override
  String get update => '更新';
  @override
  String get record => '記錄';
  @override
  String get secHero => '本月收支';
  @override
  String get secHeroHint => '本月支出、收入、預算餘額';
  @override
  String get secRings => '今日生活帳戶';
  @override
  String get secRingsHint => '熱量、喝水、運動等進度圓環';
  @override
  String get secPeriod => '收支概覽';
  @override
  String get secPeriodHint => '今天／本週／本月／本年';
  @override
  String get secMetrics => '身體狀態';
  @override
  String get secMetricsHint => '體重、心情等快照';
  @override
  String get secToday => '今日流水';
  @override
  String get secTodayHint => '今天的紀錄';
  @override
  String get flowTitle => '流水';
  @override
  String flowMonthSummary(int n, String expense) => '本月 $n 筆 · 支出 $expense';
  @override
  String get noMatchThisMonth => '這個月沒有符合的紀錄';
  @override
  String inShort(String n) => '收 $n';
  @override
  String outShort(String n) => '支 $n';
  @override
  String get timelineLeft => '← 收入・流入';
  @override
  String get timelineRight => '支出・流出 →';
  @override
  String get noRecordsThisDay => '這天沒有紀錄';
  @override
  String get modeList => '列表';
  @override
  String get modeTimeline => '河道';
  @override
  String get modeCalendar => '日曆';
  @override
  String get pickMonth => '選擇年月';
  @override
  String get backToThisMonth => '回到本月';
  @override
  String get prevYear => '上一年';
  @override
  String get nextYear => '下一年';
  @override
  String get prevMonth => '上個月';
  @override
  String get prevPeriod => '上一段';
  @override
  String get nextPeriod => '下一段';
  @override
  String get pickPeriod => '選擇日期';
  @override
  String get rangeDay => '日';
  @override
  String get rangeWeek => '週';
  @override
  String get rangeMonth => '月';
  @override
  String get rangeYear => '年';
  @override
  String get noMatchInRange => '這段期間沒有符合的紀錄';
  @override
  String flowRangeSummary(int n, String expense) => '$n 筆 · 支出 $expense';
  @override
  String todayValue(String v) => '今天 $v';
  @override
  String get nextMonth => '下個月';
  @override
  String accountThisMonth(String name, String tag) => '$name（本月$tag）';
  @override
  String get recordTitle => '記一筆';
  @override
  String get templates => '範本';
  @override
  String get pickTemplateOrTab => '請點選一個範本，或切換到支出、收入等分頁';
  @override
  String get enterAmountFirst => '請先輸入金額或數量';
  @override
  String get enterAmountBeforeTemplate => '先輸入數量，再存成範本';
  @override
  String savedAsTemplate(String name) => '已存成範本「$name」';
  @override
  String tagDeletedOldKept(String name) => '已刪除標籤「$name」（舊紀錄不受影響）';
  @override
  String get discardTitle => '放棄這筆紀錄？';
  @override
  String get discardBody => '已輸入的金額、標籤、圖片與備註不會保存。';
  @override
  String get keepEditing => '繼續編輯';
  @override
  String get discard => '放棄';
  @override
  String get multiLines => '多筆';
  @override
  String backfillDay(String day) => '📅 補記：$day';
  @override
  String get pickTags => '選擇標籤（可多選）';
  @override
  String get pickItem => '選擇記錄項目';
  @override
  String get needPlaceholder => '必要／非必要／可降低';
  @override
  String alsoRecord(String name) => '順便記$name';
  @override
  String get photoPlaceholderCamera => '拍照或從相簿選取';
  @override
  String get photoPlaceholderFile => '從檔案選取圖片';
  @override
  String get noteHint => '品名、說明（也會當作標題）';
  @override
  String get saveAsTemplate => '存成範本';
  @override
  String get noTemplatesYet => '還沒有範本。記一筆時按「存成範本」就會出現在這裡。';
  @override
  String get tapToRecord => '點一下直接記錄';
  @override
  String tapToRecordOn(String day) => '點一下記到 $day';
  @override
  String get numberPad => '數字鍵盤';
  @override
  String get doneManaging => '完成管理';
  @override
  String get manage => '管理';
  @override
  String get recordItems => '記錄項目';
  @override
  String inputOf(String label, String unit) => '輸入：$label（$unit）';
  @override
  String get inputAmount => '輸入：金額';
  @override
  String get collapse => '收起';
  @override
  String get recentlyUsed => '最近使用';
  @override
  String get noTagsInTab => '這個分頁還沒用過標籤';
  @override
  String get newTagHint => '如「🍣 壽司」';
  @override
  String get newTag => '＋ 新增標籤';
  @override
  String get needEssentialDesc => '生活必需，例如房租、三餐、交通';
  @override
  String get needOptionalDesc => '可有可無，例如娛樂、零食、衝動購物';
  @override
  String get needReducibleDesc => '必要但可以花少一點，例如外食改自煮';
  @override
  String get saveCheck => '✓ 保存';
  @override
  String get needOneLine => '至少要有一行分錄，數量大於 0';
  @override
  String savedToast(String title) => '已儲存「$title」';
  @override
  String get editRecord => '編輯紀錄';
  @override
  String get multiLineRecord => '多筆分錄';
  @override
  String get event => '事件';
  @override
  String get eventHint => '例如：午餐牛肉麵、去健身房';
  @override
  String get linesHint => '分錄（同一件事影響的每種資源各一行；+ 流入、− 流出）';
  @override
  String get moreFields => '更多欄位';
  @override
  String get amountHint => '數量';
  @override
  String get categoryHint => '分類';
  @override
  String get addLine => '加一行分錄';
  @override
  String get saveAsTemplateLong => '存成範本（下次一鍵記錄）';
  @override
  String get reportTitle => '報表';
  @override
  String totalAndDaily(String total, String daily, String unit) => '合計 $total · 日均 $daily $unit';
  @override
  String dashedDailyGoal(String n) => '虛線：每日目標 $n';
  @override
  String dashedBudgetDaily(String n) => '虛線：月預算換算日均 $n';
  @override
  String latestValue(String n, String unit) => '最新 $n $unit';
  @override
  String get pieExpense => '支出';
  @override
  String get pieNeed => '支出性質';
  @override
  String get piePlace => '支出地點';
  @override
  String get monthByPlace => '本月支出依地點';
  @override
  String get piePlaceNote => '依記錄時填的地點加總；在記一筆的「地點」欄位或一句話裡的 @地點 填寫。';
  @override
  String get placeOut => '地點';
  @override
  String get placeIn => '來源';
  @override
  String get placeAny => '地點／來源';
  @override
  String get placeHintOut => '店家、地點（選填）';
  @override
  String get placeHintIn => '公司、付款人（選填）';
  @override
  String get placeUnset => '未填地點';
  @override
  String get pieKcal => '熱量攝取';
  @override
  String get pieExercise => '運動時間';
  @override
  String get monthByNeed => '本月支出依性質';
  @override
  String get monthByTag => '本月依標籤';
  @override
  String get noDataThisMonth => '本月還沒有資料';
  @override
  String thisMonthOf(String name) => '本月$name';
  @override
  String get pieNeedNote => '點切片或圖例可凸顯；「可降低」就是最容易省下來的部分。';
  @override
  String get pieTagNote => '點切片或圖例可凸顯；一筆有多個標籤時會分別計入，所以比例加總可能超過 100%。';
  @override
  String get relationGraph => '生活關聯圖';
  @override
  String get graphNote => '內圈是帳戶、外圈是標籤；線越粗代表越常在同一筆紀錄裡出現。點節點看關聯。';
  @override
  String get graphEmpty => '紀錄加上標籤後，這裡會畫出關聯';
  @override
  String nodeCount(String label, int n) => '$label・$n 筆';
  @override
  String get noTagTogether => '還沒有和標籤一起出現';
  @override
  String mostWith(String list) => '最常一起出現：$list';
  @override
  String get exerciseVsNot => '運動日 vs 沒運動的日子';
  @override
  String get dailyAverage => '每日平均';
  @override
  String exerciseDays(int n) => '運動日（$n）';
  @override
  String noExerciseDays(int n) => '沒運動（$n）';
  @override
  String get crossAccountNote => '同一筆事件同時記了多種資源，才做得到這種跨帳戶比較。';
  @override
  String get untagged => '未加標籤';
  @override
  String get unset => '未設定';
  @override
  String get other => '其他';
  @override
  String goalOver(String n) => '超出 $n';
  @override
  String goalLeft(String n) => '剩 $n';
  @override
  String get goalDone => '已達標 ✓';
  @override
  String goalShort(String n) => '還差 $n';
  @override
  String get noGoal => '未設目標';
  @override
  String goalSummary(String period, String measure, String kind, String value, String unit) => '$period$measure$kind $value $unit';
  @override
  String get perMonth => '每月';
  @override
  String get perDay => '每日';
  @override
  String get goalMax => '上限';
  @override
  String get goalMin => '至少';
  @override
  String get settingsTitle => '設定';
  @override
  String get secOperation => '操作';
  @override
  String get secRecords => '記錄';
  @override
  String get secData => '資料';
  @override
  String get secAbout => '關於';
  @override
  String get oneHand => '單手模式';
  @override
  String get onLeft => '開啟・左手';
  @override
  String get onRight => '開啟・右手';
  @override
  String get off => '關閉';
  @override
  String get homeSectionsTitle => '首頁區塊';
  @override
  String shownOf(int a, int b) => '顯示 $a／$b';
  @override
  String get accountsAndGoals => '帳戶與目標';
  @override
  String get bodyMetrics => '身體狀態指標';
  @override
  String get commonTemplates => '常用範本';
  @override
  String get backupImportExport => '備份、匯入與匯出';
  @override
  String get oneHandSubtitle => '記一筆的分頁與欄位移到拇指附近，鍵盤靠向慣用手；＋ 按鈕移到角落';
  @override
  String get dominantHand => '慣用手';
  @override
  String get leftHand => '左手';
  @override
  String get rightHand => '右手';
  @override
  String get swipeNote => '👆 左右滑動：首頁／報表切換頁面、流水切換月份、記一筆切換分頁。這個設定只存在這台裝置。';
  @override
  String get resetDefault => '還原預設';
  @override
  String get homeSectionsNote => '按住右側把手拖曳調整順序，開關決定是否顯示。這個設定只存在這台裝置。';
  @override
  String get recordDefaults => '記一筆預設';
  @override
  String get recordDefaultsNote => '設定按 ＋ 記一筆時，各分頁一開始就帶入的欄位。從流水的帳戶篩選按 ＋，會直接切到記錄該帳戶的分頁。';
  @override
  String get startTab => '開啟時的分頁';
  @override
  String get firstTab => '第一個分頁';
  @override
  String get perTabDefaults => '各分頁預設';
  @override
  String get defaultItem => '預設記錄項目';
  @override
  String get lastUsedItem => '沿用上次記錄的項目';
  @override
  String get defaultTags => '預設標籤';
  @override
  String get defaultTagsNote => '開啟這個分頁時自動勾選，記錄前仍可修改。';
  @override
  String get defaultNeed => '預設性質';
  @override
  String get noneOption => '不指定';
  @override
  String get extraFields => '附加欄位';
  @override
  String get extraFieldsNote => '關閉的欄位不會出現在記一筆，例如支出不需要記蛋白質。';
  @override
  String get clearTabDefaults => '清除這個分頁的預設';
  @override
  String tagsN(int n) => '$n 個標籤';
  @override
  String hiddenFieldsN(int n) => '隱藏 $n 欄';
  @override
  String get grpFood => '食';
  @override
  String get grpClothing => '衣';
  @override
  String get grpHousing => '住';
  @override
  String get grpTransport => '行';
  @override
  String get grpEducation => '育';
  @override
  String get grpFun => '樂';
  @override
  String get grpMedical => '醫';
  @override
  String get grpOther => '其他';
  @override
  String get tagGroceries => '生鮮食材';
  @override
  String get tagDelivery => '外送';
  @override
  String get tagClothes => '服飾';
  @override
  String get tagShoes => '鞋子';
  @override
  String get tagAccessories => '配件';
  @override
  String get tagBeauty => '美妝保養';
  @override
  String get tagHaircut => '美髮';
  @override
  String get tagLaundry => '洗衣';
  @override
  String get tagRent => '房租';
  @override
  String get tagUtilities => '水電瓦斯';
  @override
  String get tagInternet => '網路電話';
  @override
  String get tagFurniture => '家具家電';
  @override
  String get tagMgmtFee => '管理費';
  @override
  String get tagRepair => '修繕';
  @override
  String get tagTransit => '大眾運輸';
  @override
  String get tagTaxi => '計程車';
  @override
  String get tagFuel => '加油';
  @override
  String get tagParking => '停車';
  @override
  String get tagCarCare => '車輛保養';
  @override
  String get tagTrain => '高鐵火車';
  @override
  String get tagFlight => '機票';
  @override
  String get tagTuition => '學費';
  @override
  String get tagBooks => '書籍';
  @override
  String get tagCourses => '課程';
  @override
  String get tagStationery => '文具';
  @override
  String get tagMovies => '電影';
  @override
  String get tagGames => '遊戲';
  @override
  String get tagTravel => '旅遊';
  @override
  String get tagFitness => '健身';
  @override
  String get tagHobby => '嗜好';
  @override
  String get tagClinic => '看診';
  @override
  String get tagMedicine => '藥品';
  @override
  String get tagDental => '牙醫';
  @override
  String get tagInsurance => '保險';
  @override
  String get tagPets => '寵物';
  @override
  String get tagDonation => '捐款';
  @override
  String get tagFees => '手續費';
  @override
  String get tagMisc => '雜項';
  @override
  String get selectedLabel => '已選';
  @override
  String get openSourceTitle => '使用的開源項目';
  @override
  String get openSourceNote => '各項目的完整授權條文（含間接相依的套件）請見下方「第三方開放原始碼套件授權」。';
  @override
  String get searchOrAddTag => '搜尋或新增標籤';
  @override
  String addTagNamed(String name) => '新增「$name」';
  @override
  String get addSuggestedTags => '加入建議標籤';
  @override
  String addedSuggestedTags(int n) => '已加入 $n 個標籤';
  @override
  String get noNewSuggestedTags => '建議標籤都已經有了';
  @override
  String autoFilledFrom(String name) => '已帶入「$name」的熱量與蛋白質';
  @override
  String get chooseIcon => '選擇圖示';
  @override
  String get noIcon => '不使用圖示';
  @override
  String get tapIconToChange => '點圖示可更換';
  @override
  String get iconCatFood => '餐點';
  @override
  String get iconCatDrink => '飲料';
  @override
  String get iconCatSnack => '點心水果';
  @override
  String get iconCatTransport => '交通';
  @override
  String get iconCatShopping => '購物';
  @override
  String get iconCatHome => '居家';
  @override
  String get iconCatFun => '娛樂';
  @override
  String get iconCatHealth => '健康';
  @override
  String get iconCatSport => '運動';
  @override
  String get iconCatMoney => '金錢';
  @override
  String get iconCatPeople => '人與社交';
  @override
  String get iconCatOther => '其他';
  @override
  String get reportLayout => '報表區塊';
  @override
  String get reportLayoutNote => '按住右側把手拖曳調整順序，開關決定是否顯示；有多種圖表的區塊可以選擇圖表類型。這個設定只存在這台裝置。';
  @override
  String get rsPie => '本月分類比例';
  @override
  String get rsPieHint => '支出、性質、熱量、運動依標籤分組';
  @override
  String get rsCross => '運動日比較';
  @override
  String get rsCrossHint => '運動日和沒運動的日子平均比較';
  @override
  String get rsGraph => '生活關聯圖';
  @override
  String get rsGraphHint => '帳戶與標籤的關聯';
  @override
  String get rsAccounts => '各帳戶每日';
  @override
  String get rsAccountsHint => '每個帳戶近 7／30 天的每日數字與目標';
  @override
  String get rsMetrics => '身體指標趨勢';
  @override
  String get rsMetricsHint => '體重、心情等快照的變化';
  @override
  String get chartType => '圖表';
  @override
  String get chartDonut => '環圈';
  @override
  String get chartRank => '排行條';
  @override
  String get chartBar => '長條';
  @override
  String get chartLine => '折線';
  @override
  String get noReportSections => '所有報表區塊都已隱藏';
  @override
  String get addAccount => '新增帳戶';
  @override
  String get accountsNote => '每種資源一個帳戶。新增的帳戶會出現在「記一筆 › 健康 › 項目」。';
  @override
  String get basicInfo => '基本資料';
  @override
  String get icon => '圖示';
  @override
  String get name => '名稱';
  @override
  String get unit => '單位';
  @override
  String get inflowName => '流入的稱呼';
  @override
  String get outflowName => '流出的稱呼';
  @override
  String get quickDefaultDir => '一句話記帳的預設方向';
  @override
  String get inPlus => '流入 +';
  @override
  String get outMinus => '流出 −';
  @override
  String get dailyBase => '每日基礎流出';
  @override
  String get dailyBaseNote => '每日基礎流出用於熱量的基礎代謝，會算進熱量淨額。';
  @override
  String get goal => '目標';
  @override
  String get whichNumber => '看哪個數字';
  @override
  String get goalType => '類型';
  @override
  String get goalValue => '數值（0 表示不設）';
  @override
  String get period => '週期';
  @override
  String currentGoal(String s) => '目前：$s';
  @override
  String deleteAccountQ(String name) => '刪除「$name」帳戶？';
  @override
  String get deleteAccountBody => '已記錄的分錄會保留，但不再顯示這個帳戶。';
  @override
  String get deleteThisAccount => '刪除這個帳戶';
  @override
  String get addMetric => '新增指標';
  @override
  String get metricsNote => '快照型資料，每天一筆、不累加，例如體重、血壓、心情。評分制填 5 會顯示表情按鈕。';
  @override
  String get scale => '評分制';
  @override
  String get tagsNote => '標籤依「記一筆」的分頁分組。刪除標籤不會影響已經記錄的資料。';
  @override
  String tabTags(String name) => '$name標籤';
  @override
  String get newTagFieldHint => '新標籤，如「🍣 壽司」';
  @override
  String tagDeleted(String name) => '已刪除標籤「$name」';
  @override
  String get templatesNote => '在「記一筆」按「存成範本」新增，之後在範本分頁點一下就能記錄。';
  @override
  String templateDeleted(String name) => '已刪除範本「$name」';
  @override
  String get exportCsv => '匯出 CSV';
  @override
  String exportedTo(String path) => '已匯出到 $path';
  @override
  String exportSubject(String app, String name) => '$app 匯出 $name';
  @override
  String get exportFallbackClipboard => '無法儲存檔案，已改為複製 CSV 到剪貼簿';
  @override
  String get cannotOpenFile => '無法開啟檔案';
  @override
  String get pasteCsv => '貼上 CSV';
  @override
  String get pasteCsvHint => '從 Excel 或其他 App 複製的 CSV 內容';
  @override
  String get pastedContent => '貼上的內容';
  @override
  String get notUtf8 => '檔案不是 UTF-8 編碼，請用 Excel 開啟後另存為「CSV UTF-8」再匯入';
  @override
  String get noDataRows => '沒有讀到資料列';
  @override
  String get dataNote => '📱 資料存在這台裝置。CSV 可以用 Excel、Google 試算表開啟；圖片不包含在 CSV 內。';
  @override
  String get chooseSaveLocation => '選擇存檔位置';
  @override
  String get shareToSave => '用分享選單存到檔案、雲端硬碟或寄出';
  @override
  String get importCsvFile => '匯入 CSV 檔案';
  @override
  String importCsvFileSub(String app) => '$app 匯出的檔案，或隨手記、CWMoney 等其他 App 的 CSV';
  @override
  String get pasteCsvImport => '貼上 CSV 文字匯入';
  @override
  String get excelNote => '其他 App 匯出的是 Excel（.xls／.xlsx）時，請先用 Excel 開啟，另存為「CSV UTF-8（逗號分隔）」再匯入。';
  @override
  String get fullBackup => '完整備份（JSON，含設定）';
  @override
  String get copyFullBackup => '複製完整備份';
  @override
  String get copyFullBackupSub => '包含帳戶、標籤、範本等設定，與網頁原型通用';
  @override
  String copiedKb(String kb) => '已複製到剪貼簿（$kb KB）';
  @override
  String get restoreBackup => '從完整備份還原';
  @override
  String get restoreBackupSub => '會覆蓋目前所有資料';
  @override
  String get restoreBackupHint => '貼上先前複製的 JSON（會覆蓋現有資料）';
  @override
  String get restoreDone => '還原完成';
  @override
  String get badFormat => '格式不正確';
  @override
  String get clearAllQ => '清除全部資料？';
  @override
  String get clearAllBody => '所有紀錄與設定都會回到預設，無法復原。建議先匯出備份。';
  @override
  String get cleared => '已清除';
  @override
  String get clearAll => '清除全部資料';
  @override
  String importedSummary(int added) => '已匯入 $added 筆';
  @override
  String get importKbfFile => '匯入隨手記備份（.kbf）';
  @override
  String get importKbfFileSub => '隨手記「本機備份」產生的 .kbf 檔，免 VIP，資料只在手機上處理';
  @override
  String get kbfReading => '讀取隨手記備份…（大型備份需要一點時間）';
  @override
  String get kbfTooLarge => '帳本資料超過 512 MB，無法在手機上匯入；請改用電腦版工具 tool/kbf2csv.py 轉成 CSV';
  @override
  String get kbfNotKbf => '這不是隨手記的本機備份（.kbf）';
  @override
  String get kbfUnreadable => '讀不懂這個備份，可能是新版格式；請回報';
  @override
  String kbfFormat(String book, int n) => '隨手記帳本「$book」，$n 筆交易';
  @override
  String get kbfKeepZero => '保留 0 元紀錄';
  @override
  String get kbfKeepZeroSub => '例如別人請客的餐點，可當飲食紀錄';
  @override
  String get kbfMembers => '成員轉成標籤';
  @override
  String get kbfAccountMode => '隨手記的帳戶（現金、悠遊卡…）';
  @override
  String get kbfAccountNone => '不保留';
  @override
  String get kbfAccountTag => '轉成標籤';
  @override
  String get kbfAccountTitle => '加在標題';
  @override
  String get kbfRulesNote => '支出、收入記到金錢；分類轉成標籤，項目「必要／非必要／可降低」轉成性質，商家轉成地點。轉帳與餘額變更不匯入。重複匯入同一個備份不會重複新增。';
  @override
  String kbfForeignNote(String base, String list) => '外幣已依備份裡的匯率換成 $base：$list 筆';
  @override
  String get kbfPhotos => '一併匯入照片';
  @override
  String kbfPhotosSub(int n, String size, int cloud) => '備份裡有 $n 張（約 $size），紀錄匯入後再分批存入；另有 $cloud 筆的照片只在隨手記雲端';
  @override
  String kbfPhotosNone(int cloud) => '這個備份沒有附照片；$cloud 筆的照片只在隨手記雲端';
  @override
  String kbfPhotosProgress(int done, int total) => '匯入照片 $done／$total';
  @override
  String get kbfStop => '停止（保留已匯入的）';
  @override
  String kbfDeletedNote(int n) => '已刪除的 $n 筆不匯入';
  @override
  String get kbfSkipTransfer => '轉帳';
  @override
  String get kbfSkipBalance => '餘額變更、期初餘額';
  @override
  String get kbfSkipZero => '金額為 0';
  @override
  String kbfSkipNoRate(String cur) => '$cur 沒有匯率';
  @override
  String importedSnaps(int n) => '、快照 $n 筆';
  @override
  String importedPhotos(int n) => '、照片 $n 張';
  @override
  String importedDup(int n) => '，略過重複 $n 筆';
  @override
  String importedFailed(int n) => '，無法匯入 $n 列';
  @override
  String get importCsv => '匯入 CSV';
  @override
  String nativeFormat(String app, int n) => '$app 格式，$n 列';
  @override
  String otherFormat(int n) => '其他 App 的格式，$n 列。請確認欄位對應，匯入的金額會記到「金錢」帳戶。';
  @override
  String get columnMapping => '欄位對應';
  @override
  String get redetect => '重新自動偵測';
  @override
  String get notUsed => '不使用';
  @override
  String exampleValue(String v) => '（例：$v）';
  @override
  String get mappingNote => '收支類型欄：含「收入」記為收入、含「支出」記為支出；沒有這一欄時，負數為支出、正數為收入。項目欄填「必要／非必要／可降低」會成為性質。';
  @override
  String get options => '選項';
  @override
  String get skipTransfers => '略過轉帳與餘額調整';
  @override
  String get categoriesAsTags => '分類、子分類轉成標籤';
  @override
  String get skipDuplicates => '略過重複的紀錄';
  @override
  String get skipDuplicatesSub => '同一分鐘、同標題、同金額視為重複';
  @override
  String get preview => '預覽';
  @override
  String canImport(int n) => '可匯入 $n 筆';
  @override
  String get mapDateAmountFirst => '請先對應「日期」與「金額」欄位';
  @override
  String cannotImportList(String list) => '無法匯入：$list';
  @override
  String reasonRows(String reason, int n) => '$reason $n 列';
  @override
  String willAddAccounts(String list) => '會新增帳戶：$list';
  @override
  String get nothingToImport => '沒有可以匯入的紀錄';
  @override
  String moreRecords(int n) => '…還有 $n 筆';
  @override
  String importN(int n) => '匯入 $n 筆';
  @override
  String get fieldDate => '日期';
  @override
  String get fieldTime => '時間';
  @override
  String get fieldType => '收支類型';
  @override
  String get fieldAmount => '金額';
  @override
  String get fieldCategory => '分類';
  @override
  String get fieldSubcategory => '子分類';
  @override
  String get fieldNote => '備註／名稱';
  @override
  String get fieldProject => '項目（必要／非必要／可降低）';
  @override
  String get fieldMerchant => '商家／地點';
  @override
  String get fieldAccount => '付款帳戶';
  @override
  String get skipReasonBadDateQty => '日期或數量無法辨識';
  @override
  String get skipReasonTransfer => '轉帳或餘額調整';
  @override
  String get skipReasonBadDateAmount => '日期或金額無法辨識';
  @override
  String get importedTitle => '匯入';
  @override
  String get needEssential => '必要';
  @override
  String get needOptional => '非必要';
  @override
  String get needReducible => '可降低';
  @override
  String get tabOut => '支出';
  @override
  String get tabIn => '收入';
  @override
  String get tabFood => '飲食';
  @override
  String get tabSport => '運動';
  @override
  String get tabHealth => '健康';
  @override
  String get xKcal => '熱量';
  @override
  String get xProtein => '蛋白質';
  @override
  String get xSpend => '花費';
  @override
  String get xWater => '水分';
  @override
  String get xBurned => '消耗';
  @override
  String get dMoney => '金錢';
  @override
  String get dMoneyUnit => '元';
  @override
  String get dKcal => '熱量';
  @override
  String get dProtein => '蛋白質';
  @override
  String get dWater => '喝水';
  @override
  String get dExercise => '運動';
  @override
  String get dSleep => '睡眠';
  @override
  String get dMinUnit => '分';
  @override
  String get dHourUnit => '小時';
  @override
  String get dIntake => '攝取';
  @override
  String get dBurn => '消耗';
  @override
  String get dDrink => '喝水';
  @override
  String get dWeight => '體重';
  @override
  String get dMood => '心情';
  @override
  String get dNewAccount => '新帳戶';
  @override
  String get dNewMetric => '新指標';
  @override
  String get dTimesUnit => '次';
  @override
  String get tplBeefNoodles => '牛肉麵';
  @override
  String get tplBreakfast => '超商早餐';
  @override
  String get tplWater => '喝水500';
  @override
  String get tplGym => '健身房1小時';
  @override
  String get tplJog => '慢跑30分';
  @override
  String get tplSleep => '睡覺7小時';
  @override
  String get tplSalary => '薪水';
  @override
  String get tagDining => '餐飲';
  @override
  String get tagTransport => '交通';
  @override
  String get tagShopping => '購物';
  @override
  String get tagDaily => '日用';
  @override
  String get tagHome => '居家';
  @override
  String get tagFun => '娛樂';
  @override
  String get tagMedical => '醫療';
  @override
  String get tagLearning => '學習';
  @override
  String get tagSocial => '社交';
  @override
  String get tagSubscription => '訂閱';
  @override
  String get tagSalary => '薪資';
  @override
  String get tagBonus => '獎金';
  @override
  String get tagInvest => '投資';
  @override
  String get tagSideJob => '兼職';
  @override
  String get tagRefund => '退款';
  @override
  String get tagGift => '紅包';
  @override
  String get tagBreakfast => '早餐';
  @override
  String get tagLunch => '午餐';
  @override
  String get tagDinner => '晚餐';
  @override
  String get tagSnack => '點心';
  @override
  String get tagDrink => '飲料';
  @override
  String get tagLateNight => '宵夜';
  @override
  String get tagEatOut => '外食';
  @override
  String get tagCook => '自煮';
  @override
  String get tagRun => '跑步';
  @override
  String get tagWeights => '重訓';
  @override
  String get tagSwim => '游泳';
  @override
  String get tagCycle => '單車';
  @override
  String get tagYoga => '瑜伽';
  @override
  String get tagWalk => '走路';
  @override
  String get tagBall => '球類';
  @override
  String get tagWakeUp => '起床';
  @override
  String get tagBedtime => '睡前';
  @override
  String get tagSupplement => '保健品';
  @override
  String get tagBackfill => '補記';
}

class SEn extends S {
  const SEn();
  @override
  Locale get locale => const Locale('en');
  @override
  String get appTagline => 'Log once, track it all';
  @override
  String get followSystem => 'System default';
  @override
  String get save => 'Save';
  @override
  String get cancel => 'Cancel';
  @override
  String get delete => 'Delete';
  @override
  String get undo => 'Undo';
  @override
  String get ok => 'OK';
  @override
  String get add => 'Add';
  @override
  String get addShort => 'Add';
  @override
  String get next => 'Next';
  @override
  String get done => 'Done';
  @override
  String get again => 'Next';
  @override
  String get untitled => 'Untitled';
  @override
  String get total => 'Total';
  @override
  String get all => 'All';
  @override
  String get income => 'Income';
  @override
  String get expense => 'Expense';
  @override
  String get balance => 'Balance';
  @override
  String get inflow => 'In';
  @override
  String get outflow => 'Out';
  @override
  String get net => 'Net';
  @override
  String get tags => 'Tags';
  @override
  String get time => 'Time';
  @override
  String get photos => 'Photos';
  @override
  String get note => 'Note';
  @override
  String get need => 'Type';
  @override
  String get item => 'Item';
  @override
  String get takePhoto => 'Take photo';
  @override
  String get gallery => 'Gallery';
  @override
  String get noTags => 'No tags';
  @override
  String get noTemplates => 'No templates';
  @override
  String countUnit(int n) => '$n';
  @override
  String recordsCount(int n) => '$n records';
  @override
  String rowsCount(int n) => '$n rows';
  @override
  String photosCount(int n) => '$n photos';
  @override
  String timesCount(int n) => '${n}x';
  @override
  String get listSep => ', ';
  @override
  String get deletedToast => 'Deleted';
  @override
  String get copyright => 'Copyright (c) 2026 kikulu';
  @override
  String get today => 'Today';
  @override
  String get yesterday => 'Yesterday';
  @override
  String get thisWeek => 'This week';
  @override
  String get thisMonth => 'This month';
  @override
  String get thisYear => 'This year';
  @override
  String get weekdaysMonFirst => 'Mon,Tue,Wed,Thu,Fri,Sat,Sun';
  @override
  String get weekdaysSunFirstShort => 'S,M,T,W,T,F,S';
  @override
  String monthDay(int m, int d) => '${monthsShort.split(",")[m - 1]} $d';
  @override
  String get monthsShort => 'Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec';
  @override
  String monthDayWeekday(int m, int d, String w) => '$w, ${monthsShort.split(",")[m - 1]} $d';
  @override
  String yearMonth(int y, int m) => '${monthsShort.split(",")[m - 1]} $y';
  @override
  String monthOnly(int m) => monthsShort.split(",")[m - 1];
  @override
  String yearOnly(int y) => '$y';
  @override
  String get weekShort => 'Wk';
  @override
  String get yearShort => 'Yr';
  @override
  String lastDays(int n) => 'Last $n days';
  @override
  String get navHome => 'Home';
  @override
  String get navFlow => 'Records';
  @override
  String get navReport => 'Reports';
  @override
  String get navSettings => 'Settings';
  @override
  String get photosUnavailable => 'Photos aren\'t available on this device';
  @override
  String get cameraDenied => 'Can\'t open the camera. Please check permissions.';
  @override
  String get galleryDenied => 'Can\'t open the photo library. Please check permissions.';
  @override
  String get trendNeedsTwoDays => 'At least two days of records are needed to show a trend';
  @override
  String logoLabel(String name) => '$name logo';
  @override
  String get loading => 'Loading…';
  @override
  String welcome(String name) => 'Welcome to $name';
  @override
  String get readBelowFirst => 'Please read the following before you start';
  @override
  String get mitNotice => 'This software is released under the MIT License. See Settings › About › License for the full text.';
  @override
  String get disclaimer => 'Disclaimer';
  @override
  String get agreeCheck => 'I have read and agree to the above';
  @override
  String get getStarted => 'Get started';
  @override
  String get license => 'License';
  @override
  String get mitSummaryTitle => 'MIT License (summary)';
  @override
  String get mitSummary => 'You may use, copy, modify, merge, publish, sublicense and sell this software for free, as long as the copyright and permission notices above are kept in all copies or substantial portions. The software is provided as is, without warranty of any kind, and the authors are not liable for any damages. This summary is for convenience only; the full English text is legally binding.';
  @override
  String get thirdPartyLicenses => 'Open source licenses';
  @override
  String get about => 'About';
  @override
  String aboutApp(String name) => 'About $name';
  @override
  String get disclaimerTitle => 'Please read before use';
  @override
  String get disc1Title => 'For reference only, not professional advice';
  @override
  String get disc1Body => 'This app provides personal records and statistics for reference only. It is not medical, nutritional, fitness, financial, investment or legal advice.';
  @override
  String get disc2Title => 'Health figures may be inaccurate';
  @override
  String get disc2Body => 'Calories, protein and similar figures are mostly what you enter or estimate and may differ from reality. If you have health concerns or special dietary or exercise needs, consult a doctor, dietitian or other professional.';
  @override
  String get disc3Title => 'Financial figures are based on your input';
  @override
  String get disc3Body => 'Income, expenses, budgets and statistics are calculated from the data you enter and do not represent records of any bank or financial institution.';
  @override
  String get disc4Title => 'Back up your data';
  @override
  String get disc4Body => 'Your data is stored on your device. Uninstalling, clearing app data, or changing or losing your device may cause data loss. Export a backup regularly from Settings › Backup, import & export.';
  @override
  String get disc5Title => 'No warranty';
  @override
  String get disc5Body => 'This software is provided "as is" under the MIT License, without any express or implied warranty. To the extent permitted by law, the developer is not liable for any loss arising from the use of, or inability to use, this app.';
  @override
  String get theme => 'Theme';
  @override
  String get language => 'Language';
  @override
  String get themeSystemHint => 'Switches between PineCone light and dark';
  @override
  String get themePineconeLight => 'PineCone Light';
  @override
  String get themePineconeLightHint => 'Cream · honey · chestnut';
  @override
  String get themePineconeDark => 'PineCone Dark';
  @override
  String get themePineconeDarkHint => 'Night burrow · warm honey · sprout green';
  @override
  String get themeMintLight => 'Mint Light';
  @override
  String get themeMintLightHint => 'The original mint and sky blue';
  @override
  String get themeMintDark => 'Mint Dark';
  @override
  String get themeMintDarkHint => 'Dark version of the original colors';
  @override
  String get themeNote => 'By default the theme follows the system and switches to PineCone Dark in dark mode. This setting is saved on this device only.';
  @override
  String get languageNote => '"System default" uses your phone\'s language; unsupported languages fall back to English. Names of accounts, tags and templates you already have are not translated.';
  @override
  String recordedToast(String title, String summary) => 'Recorded "$title": $summary';
  @override
  String get quickTitle => 'Quick entry';
  @override
  String get quickSubtitle => 'Type one line, it splits into entries. #tag, @place';
  @override
  String get quickHint => 'e.g. Ramen 150 #Lunch';
  @override
  String get quickExamples => 'Ramen 150 #Lunch|Coffee 5 @Starbucks #reducible|Water 500ml|Running 40min|Salary';
  @override
  String get quickSend => 'Record';
  @override
  String get recModeBasic => 'Detailed';
  @override
  String get quickEntryDesc => 'One line and done, e.g. "Ramen 150 #Lunch @Main St"';
  @override
  String get detailEntryDesc => 'Number pad with fields for tags, place, calories and photos';
  @override
  String get plusOpens => 'Tapping + opens';
  @override
  String get plusOpensNote => 'Long-press + always opens Quick; from a filtered account in Flow it always opens Detailed.';
  @override
  String get entryLast => 'Last used mode';
  @override
  String get entryQuick => 'Quick (one line)';
  @override
  String get entryDetail => 'Detailed';
  @override
  String get entryAsk => 'Ask every time';
  @override
  String get commonTags => 'Frequent';
  @override
  String get allTags => 'All tags';
  @override
  String get manageTags => 'Manage tags';
  @override
  String get commonPlaces => 'Saved places';
  @override
  String get savePlace => 'Save place';
  @override
  String get placeIsSaved => 'Saved place';
  @override
  String placeSaved(String name) => 'Saved "$name"; picking it later adds the current tags';
  @override
  String get addPlace => 'Add place';
  @override
  String get editPlace => 'Edit place';
  @override
  String get placesNote => 'The place field lists saved places (★) first; picking one also adds its default tags. Drag the handle to reorder.';
  @override
  String get noPlaces => 'No saved places yet. Tap ☆ in the place field, or add one from the frequent places below.';
  @override
  String placeDeleted(String name) => 'Removed "$name" from saved places (records keep it)';
  @override
  String get placesFromRecords => 'Frequent in your records';
  @override
  String timesUsed(int n) => 'Used $n times';
  @override
  String get placeDefaultTags => 'Default tags (added when you pick this place)';
  @override
  String placeExists(String name) => '"$name" is already saved';
  @override
  String get recModeQuick => 'Quick';
  @override
  String get quickPreview => 'Will record';
  @override
  String get quickPreviewNone => 'Not sure what to record yet. Try "Item 150 #Tag"';
  @override
  String quickPreviewEditor(String title) => '"$title" has no number; sending opens the full editor';
  @override
  String get quickTryExamples => 'Tap an example to try';
  @override
  String get todayRecords => 'Today\'s records';
  @override
  String get allRecords => 'All records ›';
  @override
  String get todayEmpty => 'Nothing recorded today.\nTap ＋ below or type "Ramen 150" above\nto log money, calories and protein at once.';
  @override
  String get allSectionsHidden => 'All sections are hidden';
  @override
  String get editHomeSections => 'Edit home sections';
  @override
  String monthExpenseTitle(String unit) => 'Spent this month ($unit)';
  @override
  String get monthIncome => 'Income this month';
  @override
  String get budgetLeft => 'Budget left';
  @override
  String get monthBalance => 'Balance this month';
  @override
  String reducibleHint(String amount, String unit) => '📉 $amount $unit of it is reducible, the easiest part to save';
  @override
  String monthBudget(String amount) => 'Monthly budget $amount';
  @override
  String usedPercent(int p) => '$p% used';
  @override
  String get lifeAccountsToday => 'Today\'s life accounts';
  @override
  String get tapRingForDetail => 'Tap a ring for details';
  @override
  String kcalNetLine(String net, String inflow, String outflow, String base) => 'Net calories $net kcal (in $inflow − exercise $outflow − BMR $base)';
  @override
  String get periodOverview => 'Overview';
  @override
  String incomeAmount(String n) => 'Income $n';
  @override
  String expenseAmount(String n) => 'Expense $n';
  @override
  String get bodyStatus => 'Body';
  @override
  String get snapshotNoSum => 'Snapshots, not summed';
  @override
  String get enterNumber => 'Please enter a number';
  @override
  String metricRecorded(String name, String value, String unit) => 'Recorded $name $value $unit';
  @override
  String get update => 'Update';
  @override
  String get record => 'Record';
  @override
  String get secHero => 'This month';
  @override
  String get secHeroHint => 'Spending, income and budget left';
  @override
  String get secRings => 'Today\'s life accounts';
  @override
  String get secRingsHint => 'Progress rings for calories, water, exercise…';
  @override
  String get secPeriod => 'Overview';
  @override
  String get secPeriodHint => 'Today / week / month / year';
  @override
  String get secMetrics => 'Body';
  @override
  String get secMetricsHint => 'Snapshots such as weight and mood';
  @override
  String get secToday => 'Today\'s records';
  @override
  String get secTodayHint => 'Records from today';
  @override
  String get flowTitle => 'Records';
  @override
  String flowMonthSummary(int n, String expense) => '$n this month · spent $expense';
  @override
  String get noMatchThisMonth => 'No matching records this month';
  @override
  String inShort(String n) => 'In $n';
  @override
  String outShort(String n) => 'Out $n';
  @override
  String get timelineLeft => '← Income / in';
  @override
  String get timelineRight => 'Expense / out →';
  @override
  String get noRecordsThisDay => 'No records on this day';
  @override
  String get modeList => 'List';
  @override
  String get modeTimeline => 'Timeline';
  @override
  String get modeCalendar => 'Calendar';
  @override
  String get pickMonth => 'Choose month';
  @override
  String get backToThisMonth => 'This month';
  @override
  String get prevYear => 'Previous year';
  @override
  String get nextYear => 'Next year';
  @override
  String get prevMonth => 'Previous month';
  @override
  String get prevPeriod => 'Previous';
  @override
  String get nextPeriod => 'Next';
  @override
  String get pickPeriod => 'Pick a date';
  @override
  String get rangeDay => 'Day';
  @override
  String get rangeWeek => 'Week';
  @override
  String get rangeMonth => 'Month';
  @override
  String get rangeYear => 'Year';
  @override
  String get noMatchInRange => 'No matching records in this period';
  @override
  String flowRangeSummary(int n, String expense) => '$n records · spent $expense';
  @override
  String todayValue(String v) => 'today $v';
  @override
  String get nextMonth => 'Next month';
  @override
  String accountThisMonth(String name, String tag) => '$name (this month$tag)';
  @override
  String get recordTitle => 'New record';
  @override
  String get templates => 'Templates';
  @override
  String get pickTemplateOrTab => 'Pick a template, or switch to Expense, Income or another tab';
  @override
  String get enterAmountFirst => 'Enter an amount first';
  @override
  String get enterAmountBeforeTemplate => 'Enter an amount before saving as a template';
  @override
  String savedAsTemplate(String name) => 'Saved as template "$name"';
  @override
  String tagDeletedOldKept(String name) => 'Deleted tag "$name" (existing records are not affected)';
  @override
  String get discardTitle => 'Discard this record?';
  @override
  String get discardBody => 'The amount, tags, photos and note you entered will not be saved.';
  @override
  String get keepEditing => 'Keep editing';
  @override
  String get discard => 'Discard';
  @override
  String get multiLines => 'Multi';
  @override
  String backfillDay(String day) => '📅 Backdated: $day';
  @override
  String get pickTags => 'Choose tags (multiple allowed)';
  @override
  String get pickItem => 'Choose what to record';
  @override
  String get needPlaceholder => 'Essential / optional / reducible';
  @override
  String alsoRecord(String name) => 'Also record $name';
  @override
  String get photoPlaceholderCamera => 'Take a photo or choose from gallery';
  @override
  String get photoPlaceholderFile => 'Choose image files';
  @override
  String get noteHint => 'Item or description (also used as the title)';
  @override
  String get saveAsTemplate => 'Save as template';
  @override
  String get noTemplatesYet => 'No templates yet. Tap "Save as template" when recording and it will appear here.';
  @override
  String get tapToRecord => 'Tap to record';
  @override
  String tapToRecordOn(String day) => 'Tap to record on $day';
  @override
  String get numberPad => 'Keypad';
  @override
  String get doneManaging => 'Done';
  @override
  String get manage => 'Manage';
  @override
  String get recordItems => 'Items';
  @override
  String inputOf(String label, String unit) => 'Enter: $label ($unit)';
  @override
  String get inputAmount => 'Enter: amount';
  @override
  String get collapse => 'Collapse';
  @override
  String get recentlyUsed => 'Recent';
  @override
  String get noTagsInTab => 'No tags used in this tab yet';
  @override
  String get newTagHint => 'e.g. "🍣 Sushi"';
  @override
  String get newTag => '＋ New tag';
  @override
  String get needEssentialDesc => 'Necessities such as rent, meals and transport';
  @override
  String get needOptionalDesc => 'Nice to have, such as entertainment, snacks, impulse buys';
  @override
  String get needReducibleDesc => 'Needed but could cost less, like cooking instead of eating out';
  @override
  String get saveCheck => '✓ Save';
  @override
  String get needOneLine => 'Add at least one line with an amount above 0';
  @override
  String savedToast(String title) => 'Saved "$title"';
  @override
  String get editRecord => 'Edit record';
  @override
  String get multiLineRecord => 'Multi-line record';
  @override
  String get event => 'Event';
  @override
  String get eventHint => 'e.g. Ramen for lunch, gym';
  @override
  String get linesHint => 'Lines (one per resource this affects; + in, − out)';
  @override
  String get moreFields => 'More fields';
  @override
  String get amountHint => 'Amount';
  @override
  String get categoryHint => 'Category';
  @override
  String get addLine => 'Add line';
  @override
  String get saveAsTemplateLong => 'Save as template (one tap next time)';
  @override
  String get reportTitle => 'Reports';
  @override
  String totalAndDaily(String total, String daily, String unit) => 'Total $total · $daily $unit/day';
  @override
  String dashedDailyGoal(String n) => 'Dashed line: daily goal $n';
  @override
  String dashedBudgetDaily(String n) => 'Dashed line: monthly budget per day $n';
  @override
  String latestValue(String n, String unit) => 'Latest $n $unit';
  @override
  String get pieExpense => 'Expense';
  @override
  String get pieNeed => 'Expense type';
  @override
  String get piePlace => 'By place';
  @override
  String get monthByPlace => 'This month by place';
  @override
  String get piePlaceNote => 'Totals by the place you entered — use the Place field or @place in a quick entry.';
  @override
  String get placeOut => 'Place';
  @override
  String get placeIn => 'Source';
  @override
  String get placeAny => 'Place / source';
  @override
  String get placeHintOut => 'Shop or place (optional)';
  @override
  String get placeHintIn => 'Employer or payer (optional)';
  @override
  String get placeUnset => 'No place';
  @override
  String get pieKcal => 'Calories in';
  @override
  String get pieExercise => 'Exercise time';
  @override
  String get monthByNeed => 'This month by type';
  @override
  String get monthByTag => 'This month by tag';
  @override
  String get noDataThisMonth => 'No data this month yet';
  @override
  String thisMonthOf(String name) => '$name this month';
  @override
  String get pieNeedNote => 'Tap a slice or legend to highlight it. "Reducible" is the easiest part to save.';
  @override
  String get pieTagNote => 'Tap a slice or legend to highlight it. Records with several tags count toward each, so shares can add up to more than 100%.';
  @override
  String get relationGraph => 'Life connections';
  @override
  String get graphNote => 'Accounts are inside, tags outside. Thicker lines mean they appear together more often. Tap a node to see its links.';
  @override
  String get graphEmpty => 'Add tags to records to see connections here';
  @override
  String nodeCount(String label, int n) => '$label · $n records';
  @override
  String get noTagTogether => 'Not used with any tag yet';
  @override
  String mostWith(String list) => 'Most often with: $list';
  @override
  String get exerciseVsNot => 'Exercise days vs other days';
  @override
  String get dailyAverage => 'Daily avg';
  @override
  String exerciseDays(int n) => 'Exercise ($n)';
  @override
  String noExerciseDays(int n) => 'No exercise ($n)';
  @override
  String get crossAccountNote => 'This comparison works because one record can track several resources at once.';
  @override
  String get untagged => 'Untagged';
  @override
  String get unset => 'Not set';
  @override
  String get other => 'Other';
  @override
  String goalOver(String n) => '$n over';
  @override
  String goalLeft(String n) => '$n left';
  @override
  String get goalDone => 'Goal met ✓';
  @override
  String goalShort(String n) => '$n to go';
  @override
  String get noGoal => 'No goal';
  @override
  String goalSummary(String period, String measure, String kind, String value, String unit) => '$period $measure $kind $value $unit';
  @override
  String get perMonth => 'Monthly';
  @override
  String get perDay => 'Daily';
  @override
  String get goalMax => 'at most';
  @override
  String get goalMin => 'at least';
  @override
  String get settingsTitle => 'Settings';
  @override
  String get secOperation => 'Controls';
  @override
  String get secRecords => 'Records';
  @override
  String get secData => 'Data';
  @override
  String get secAbout => 'About';
  @override
  String get oneHand => 'One-handed mode';
  @override
  String get onLeft => 'On · left';
  @override
  String get onRight => 'On · right';
  @override
  String get off => 'Off';
  @override
  String get homeSectionsTitle => 'Home sections';
  @override
  String shownOf(int a, int b) => '$a of $b shown';
  @override
  String get accountsAndGoals => 'Accounts & goals';
  @override
  String get bodyMetrics => 'Body metrics';
  @override
  String get commonTemplates => 'Templates';
  @override
  String get backupImportExport => 'Backup, import & export';
  @override
  String get oneHandSubtitle => 'Moves record tabs and fields near your thumb, the keypad toward your hand, and the ＋ button to the corner';
  @override
  String get dominantHand => 'Dominant hand';
  @override
  String get leftHand => 'Left';
  @override
  String get rightHand => 'Right';
  @override
  String get swipeNote => '👆 Swipe left or right to switch pages on Home/Reports, months in Records, and tabs when recording. This setting is saved on this device only.';
  @override
  String get resetDefault => 'Reset';
  @override
  String get homeSectionsNote => 'Drag the handle on the right to reorder; use the switch to show or hide. This setting is saved on this device only.';
  @override
  String get recordDefaults => 'New record defaults';
  @override
  String get recordDefaultsNote => 'Fields that are filled in when you tap ＋ to record. Tapping ＋ while Records is filtered by an account opens the matching tab.';
  @override
  String get startTab => 'Opening tab';
  @override
  String get firstTab => 'First tab';
  @override
  String get perTabDefaults => 'Per-tab defaults';
  @override
  String get defaultItem => 'Default item';
  @override
  String get lastUsedItem => 'Same as last time';
  @override
  String get defaultTags => 'Default tags';
  @override
  String get defaultTagsNote => 'Selected automatically when this tab opens; you can still change them.';
  @override
  String get defaultNeed => 'Default type';
  @override
  String get noneOption => 'None';
  @override
  String get extraFields => 'Extra fields';
  @override
  String get extraFieldsNote => 'Turned-off fields are hidden when recording, e.g. protein for expenses.';
  @override
  String get clearTabDefaults => 'Clear defaults for this tab';
  @override
  String tagsN(int n) => '$n tags';
  @override
  String hiddenFieldsN(int n) => '$n hidden';
  @override
  String get grpFood => 'Food';
  @override
  String get grpClothing => 'Clothing';
  @override
  String get grpHousing => 'Housing';
  @override
  String get grpTransport => 'Transport';
  @override
  String get grpEducation => 'Education';
  @override
  String get grpFun => 'Leisure';
  @override
  String get grpMedical => 'Health';
  @override
  String get grpOther => 'Other';
  @override
  String get tagGroceries => 'Groceries';
  @override
  String get tagDelivery => 'Delivery';
  @override
  String get tagClothes => 'Clothes';
  @override
  String get tagShoes => 'Shoes';
  @override
  String get tagAccessories => 'Accessories';
  @override
  String get tagBeauty => 'Beauty';
  @override
  String get tagHaircut => 'Hair';
  @override
  String get tagLaundry => 'Laundry';
  @override
  String get tagRent => 'Rent';
  @override
  String get tagUtilities => 'Utilities';
  @override
  String get tagInternet => 'Phone & internet';
  @override
  String get tagFurniture => 'Furniture & appliances';
  @override
  String get tagMgmtFee => 'Building fees';
  @override
  String get tagRepair => 'Repairs';
  @override
  String get tagTransit => 'Public transit';
  @override
  String get tagTaxi => 'Taxi';
  @override
  String get tagFuel => 'Fuel';
  @override
  String get tagParking => 'Parking';
  @override
  String get tagCarCare => 'Vehicle care';
  @override
  String get tagTrain => 'Trains';
  @override
  String get tagFlight => 'Flights';
  @override
  String get tagTuition => 'Tuition';
  @override
  String get tagBooks => 'Books';
  @override
  String get tagCourses => 'Courses';
  @override
  String get tagStationery => 'Stationery';
  @override
  String get tagMovies => 'Movies';
  @override
  String get tagGames => 'Games';
  @override
  String get tagTravel => 'Travel';
  @override
  String get tagFitness => 'Fitness';
  @override
  String get tagHobby => 'Hobbies';
  @override
  String get tagClinic => 'Doctor visits';
  @override
  String get tagMedicine => 'Medicine';
  @override
  String get tagDental => 'Dentist';
  @override
  String get tagInsurance => 'Insurance';
  @override
  String get tagPets => 'Pets';
  @override
  String get tagDonation => 'Donations';
  @override
  String get tagFees => 'Fees';
  @override
  String get tagMisc => 'Misc';
  @override
  String get selectedLabel => 'Selected';
  @override
  String get openSourceTitle => 'Open source components';
  @override
  String get openSourceNote => 'Full license texts for each component, including indirect dependencies, are under "Open source licenses" below.';
  @override
  String get searchOrAddTag => 'Search or add a tag';
  @override
  String addTagNamed(String name) => 'Add "$name"';
  @override
  String get addSuggestedTags => 'Add suggested tags';
  @override
  String addedSuggestedTags(int n) => 'Added $n tags';
  @override
  String get noNewSuggestedTags => 'You already have all suggested tags';
  @override
  String autoFilledFrom(String name) => 'Filled in calories and protein from "$name"';
  @override
  String get chooseIcon => 'Choose icon';
  @override
  String get noIcon => 'No icon';
  @override
  String get tapIconToChange => 'Tap an icon to change it';
  @override
  String get iconCatFood => 'Meals';
  @override
  String get iconCatDrink => 'Drinks';
  @override
  String get iconCatSnack => 'Snacks & fruit';
  @override
  String get iconCatTransport => 'Transport';
  @override
  String get iconCatShopping => 'Shopping';
  @override
  String get iconCatHome => 'Home';
  @override
  String get iconCatFun => 'Fun';
  @override
  String get iconCatHealth => 'Health';
  @override
  String get iconCatSport => 'Sports';
  @override
  String get iconCatMoney => 'Money';
  @override
  String get iconCatPeople => 'People';
  @override
  String get iconCatOther => 'Other';
  @override
  String get reportLayout => 'Report sections';
  @override
  String get reportLayoutNote => 'Drag the handle to reorder and use the switch to show or hide. Sections with several chart styles let you choose one. Saved on this device only.';
  @override
  String get rsPie => 'This month by category';
  @override
  String get rsPieHint => 'Spending, type, calories and exercise by tag';
  @override
  String get rsCross => 'Exercise-day comparison';
  @override
  String get rsCrossHint => 'Averages on exercise days vs other days';
  @override
  String get rsGraph => 'Life connections';
  @override
  String get rsGraphHint => 'How accounts and tags connect';
  @override
  String get rsAccounts => 'Daily by account';
  @override
  String get rsAccountsHint => 'Each account per day with its goal';
  @override
  String get rsMetrics => 'Body metric trends';
  @override
  String get rsMetricsHint => 'Changes in weight, mood and other snapshots';
  @override
  String get chartType => 'Chart';
  @override
  String get chartDonut => 'Donut';
  @override
  String get chartRank => 'Ranking';
  @override
  String get chartBar => 'Bars';
  @override
  String get chartLine => 'Line';
  @override
  String get noReportSections => 'All report sections are hidden';
  @override
  String get addAccount => 'Add account';
  @override
  String get accountsNote => 'One account per resource. New accounts appear under New record › Health › Item.';
  @override
  String get basicInfo => 'Basics';
  @override
  String get icon => 'Icon';
  @override
  String get name => 'Name';
  @override
  String get unit => 'Unit';
  @override
  String get inflowName => 'Name for in';
  @override
  String get outflowName => 'Name for out';
  @override
  String get quickDefaultDir => 'Default direction for quick entry';
  @override
  String get inPlus => 'In +';
  @override
  String get outMinus => 'Out −';
  @override
  String get dailyBase => 'Daily base out';
  @override
  String get dailyBaseNote => 'Daily base out is used for basal metabolism and counts toward net calories.';
  @override
  String get goal => 'Goal';
  @override
  String get whichNumber => 'Measure';
  @override
  String get goalType => 'Type';
  @override
  String get goalValue => 'Value (0 = none)';
  @override
  String get period => 'Period';
  @override
  String currentGoal(String s) => 'Current: $s';
  @override
  String deleteAccountQ(String name) => 'Delete the "$name" account?';
  @override
  String get deleteAccountBody => 'Recorded lines are kept, but this account will no longer be shown.';
  @override
  String get deleteThisAccount => 'Delete this account';
  @override
  String get addMetric => 'Add metric';
  @override
  String get metricsNote => 'Snapshot data, one per day and not summed, such as weight, blood pressure or mood. Set the scale to 5 to show emoji buttons.';
  @override
  String get scale => 'Scale';
  @override
  String get tagsNote => 'Tags are grouped by record tab. Deleting a tag does not affect existing records.';
  @override
  String tabTags(String name) => '$name tags';
  @override
  String get newTagFieldHint => 'New tag, e.g. "🍣 Sushi"';
  @override
  String tagDeleted(String name) => 'Deleted tag "$name"';
  @override
  String get templatesNote => 'Add templates with "Save as template" when recording, then tap one in the Templates tab to record it.';
  @override
  String templateDeleted(String name) => 'Deleted template "$name"';
  @override
  String get exportCsv => 'Export CSV';
  @override
  String exportedTo(String path) => 'Exported to $path';
  @override
  String exportSubject(String app, String name) => '$app export $name';
  @override
  String get exportFallbackClipboard => 'Couldn\'t save the file, so the CSV was copied to the clipboard';
  @override
  String get cannotOpenFile => 'Couldn\'t open the file';
  @override
  String get pasteCsv => 'Paste CSV';
  @override
  String get pasteCsvHint => 'CSV copied from Excel or another app';
  @override
  String get pastedContent => 'Pasted content';
  @override
  String get notUtf8 => 'The file is not UTF-8. Open it in Excel, save as "CSV UTF-8", then import again.';
  @override
  String get noDataRows => 'No data rows found';
  @override
  String get dataNote => '📱 Data is stored on this device. CSV files open in Excel or Google Sheets; photos are not included.';
  @override
  String get chooseSaveLocation => 'Choose where to save';
  @override
  String get shareToSave => 'Use the share sheet to save to files or cloud, or send it';
  @override
  String get importCsvFile => 'Import CSV file';
  @override
  String importCsvFileSub(String app) => 'Files exported from $app, or CSV from other apps such as Money Manager or CWMoney';
  @override
  String get pasteCsvImport => 'Import pasted CSV text';
  @override
  String get excelNote => 'If another app exports Excel (.xls/.xlsx), open it in Excel and save as "CSV UTF-8 (comma delimited)" before importing.';
  @override
  String get fullBackup => 'Full backup (JSON, with settings)';
  @override
  String get copyFullBackup => 'Copy full backup';
  @override
  String get copyFullBackupSub => 'Includes accounts, tags, templates and other settings; compatible with the web prototype';
  @override
  String copiedKb(String kb) => 'Copied to clipboard ($kb KB)';
  @override
  String get restoreBackup => 'Restore from full backup';
  @override
  String get restoreBackupSub => 'Replaces all current data';
  @override
  String get restoreBackupHint => 'Paste the JSON you copied earlier (replaces current data)';
  @override
  String get restoreDone => 'Restored';
  @override
  String get badFormat => 'Invalid format';
  @override
  String get clearAllQ => 'Erase all data?';
  @override
  String get clearAllBody => 'All records and settings will be reset and cannot be recovered. Export a backup first.';
  @override
  String get cleared => 'Erased';
  @override
  String get clearAll => 'Erase all data';
  @override
  String importedSummary(int added) => 'Imported $added records';
  @override
  String get importKbfFile => 'Import Feidee MyMoney backup (.kbf)';
  @override
  String get importKbfFileSub => 'The .kbf file from MyMoney local backup — no VIP needed, processed on this device only';
  @override
  String get kbfReading => 'Reading the backup… (large backups take a moment)';
  @override
  String get kbfTooLarge => 'The ledger data exceeds 512 MB and cannot be imported on the phone; convert it on a computer with tool/kbf2csv.py';
  @override
  String get kbfNotKbf => 'This is not a MyMoney local backup (.kbf)';
  @override
  String get kbfUnreadable => 'Could not read this backup; it may be a newer format. Please report it';
  @override
  String kbfFormat(String book, int n) => 'MyMoney book "$book", $n transactions';
  @override
  String get kbfKeepZero => 'Keep zero-amount records';
  @override
  String get kbfKeepZeroSub => 'e.g. meals someone treated you to, kept as food records';
  @override
  String get kbfMembers => 'Turn members into tags';
  @override
  String get kbfAccountMode => 'MyMoney accounts (cash, cards…)';
  @override
  String get kbfAccountNone => 'Drop';
  @override
  String get kbfAccountTag => 'As tag';
  @override
  String get kbfAccountTitle => 'In title';
  @override
  String get kbfRulesNote => 'Expenses and income go to Money; categories become tags, the projects Essential / Optional / Reducible become the need type, and merchants become places. Transfers and balance changes are skipped. Importing the same backup again adds nothing twice.';
  @override
  String kbfForeignNote(String base, String list) => 'Foreign currency converted to $base using the backup rates: $list';
  @override
  String get kbfPhotos => 'Import photos too';
  @override
  String kbfPhotosSub(int n, String size, int cloud) => '$n photos in the backup (about $size), saved in batches after the records; $cloud more records have photos only in MyMoney cloud';
  @override
  String kbfPhotosNone(int cloud) => 'This backup has no photos attached; $cloud records have photos only in MyMoney cloud';
  @override
  String kbfPhotosProgress(int done, int total) => 'Importing photos $done / $total';
  @override
  String get kbfStop => 'Stop (keep what is done)';
  @override
  String kbfDeletedNote(int n) => '$n deleted records are not imported';
  @override
  String get kbfSkipTransfer => 'Transfers';
  @override
  String get kbfSkipBalance => 'Balance changes';
  @override
  String get kbfSkipZero => 'Zero amount';
  @override
  String kbfSkipNoRate(String cur) => 'No rate for $cur';
  @override
  String importedSnaps(int n) => ', $n snapshots';
  @override
  String importedPhotos(int n) => ', $n photos';
  @override
  String importedDup(int n) => ', skipped $n duplicates';
  @override
  String importedFailed(int n) => ', $n rows could not be imported';
  @override
  String get importCsv => 'Import CSV';
  @override
  String nativeFormat(String app, int n) => '$app format, $n rows';
  @override
  String otherFormat(int n) => 'Another app\'s format, $n rows. Check the column mapping; amounts go to the Money account.';
  @override
  String get columnMapping => 'Column mapping';
  @override
  String get redetect => 'Detect again';
  @override
  String get notUsed => 'Not used';
  @override
  String exampleValue(String v) => '(e.g. $v)';
  @override
  String get mappingNote => 'Type column: values containing "income" are income, "expense" are expenses. Without it, negative amounts are expenses and positive are income. "essential / optional / reducible" in the project column becomes the expense type.';
  @override
  String get options => 'Options';
  @override
  String get skipTransfers => 'Skip transfers and balance adjustments';
  @override
  String get categoriesAsTags => 'Turn categories into tags';
  @override
  String get skipDuplicates => 'Skip duplicates';
  @override
  String get skipDuplicatesSub => 'Same minute, title and amount count as duplicates';
  @override
  String get preview => 'Preview';
  @override
  String canImport(int n) => '$n can be imported';
  @override
  String get mapDateAmountFirst => 'Map the Date and Amount columns first';
  @override
  String cannotImportList(String list) => 'Can\'t import: $list';
  @override
  String reasonRows(String reason, int n) => '$reason: $n rows';
  @override
  String willAddAccounts(String list) => 'Will add accounts: $list';
  @override
  String get nothingToImport => 'Nothing to import';
  @override
  String moreRecords(int n) => '…$n more';
  @override
  String importN(int n) => 'Import $n';
  @override
  String get fieldDate => 'Date';
  @override
  String get fieldTime => 'Time';
  @override
  String get fieldType => 'Income/expense type';
  @override
  String get fieldAmount => 'Amount';
  @override
  String get fieldCategory => 'Category';
  @override
  String get fieldSubcategory => 'Subcategory';
  @override
  String get fieldNote => 'Note / name';
  @override
  String get fieldProject => 'Project (essential / optional / reducible)';
  @override
  String get fieldMerchant => 'Merchant / place';
  @override
  String get fieldAccount => 'Payment account';
  @override
  String get skipReasonBadDateQty => 'Unreadable date or amount';
  @override
  String get skipReasonTransfer => 'Transfer or balance adjustment';
  @override
  String get skipReasonBadDateAmount => 'Unreadable date or amount';
  @override
  String get importedTitle => 'Imported';
  @override
  String get needEssential => 'Essential';
  @override
  String get needOptional => 'Optional';
  @override
  String get needReducible => 'Reducible';
  @override
  String get tabOut => 'Expense';
  @override
  String get tabIn => 'Income';
  @override
  String get tabFood => 'Food';
  @override
  String get tabSport => 'Exercise';
  @override
  String get tabHealth => 'Health';
  @override
  String get xKcal => 'Calories';
  @override
  String get xProtein => 'Protein';
  @override
  String get xSpend => 'Cost';
  @override
  String get xWater => 'Water';
  @override
  String get xBurned => 'Burned';
  @override
  String get dMoney => 'Money';
  @override
  String get dMoneyUnit => '\$';
  @override
  String get dKcal => 'Calories';
  @override
  String get dProtein => 'Protein';
  @override
  String get dWater => 'Water';
  @override
  String get dExercise => 'Exercise';
  @override
  String get dSleep => 'Sleep';
  @override
  String get dMinUnit => 'min';
  @override
  String get dHourUnit => 'h';
  @override
  String get dIntake => 'Intake';
  @override
  String get dBurn => 'Burned';
  @override
  String get dDrink => 'Drink';
  @override
  String get dWeight => 'Weight';
  @override
  String get dMood => 'Mood';
  @override
  String get dNewAccount => 'New account';
  @override
  String get dNewMetric => 'New metric';
  @override
  String get dTimesUnit => 'times';
  @override
  String get tplBeefNoodles => 'Beef noodles';
  @override
  String get tplBreakfast => 'Store breakfast';
  @override
  String get tplWater => 'Water 500';
  @override
  String get tplGym => 'Gym 1 hour';
  @override
  String get tplJog => 'Jog 30 min';
  @override
  String get tplSleep => 'Sleep 7 hours';
  @override
  String get tplSalary => 'Salary';
  @override
  String get tagDining => 'Dining';
  @override
  String get tagTransport => 'Transport';
  @override
  String get tagShopping => 'Shopping';
  @override
  String get tagDaily => 'Household';
  @override
  String get tagHome => 'Home';
  @override
  String get tagFun => 'Fun';
  @override
  String get tagMedical => 'Medical';
  @override
  String get tagLearning => 'Learning';
  @override
  String get tagSocial => 'Social';
  @override
  String get tagSubscription => 'Subscriptions';
  @override
  String get tagSalary => 'Salary';
  @override
  String get tagBonus => 'Bonus';
  @override
  String get tagInvest => 'Investing';
  @override
  String get tagSideJob => 'Side job';
  @override
  String get tagRefund => 'Refund';
  @override
  String get tagGift => 'Gift money';
  @override
  String get tagBreakfast => 'Breakfast';
  @override
  String get tagLunch => 'Lunch';
  @override
  String get tagDinner => 'Dinner';
  @override
  String get tagSnack => 'Snack';
  @override
  String get tagDrink => 'Drinks';
  @override
  String get tagLateNight => 'Late-night';
  @override
  String get tagEatOut => 'Eating out';
  @override
  String get tagCook => 'Home cooking';
  @override
  String get tagRun => 'Running';
  @override
  String get tagWeights => 'Weights';
  @override
  String get tagSwim => 'Swimming';
  @override
  String get tagCycle => 'Cycling';
  @override
  String get tagYoga => 'Yoga';
  @override
  String get tagWalk => 'Walking';
  @override
  String get tagBall => 'Ball sports';
  @override
  String get tagWakeUp => 'Wake-up';
  @override
  String get tagBedtime => 'Bedtime';
  @override
  String get tagSupplement => 'Supplements';
  @override
  String get tagBackfill => 'Backdated';
}

class SKo extends S {
  const SKo();
  @override
  Locale get locale => const Locale('ko');
  @override
  String get appTagline => '한 번 기록으로 모두 정리';
  @override
  String get followSystem => '시스템 설정';
  @override
  String get save => '저장';
  @override
  String get cancel => '취소';
  @override
  String get delete => '삭제';
  @override
  String get undo => '실행 취소';
  @override
  String get ok => '확인';
  @override
  String get add => '추가';
  @override
  String get addShort => '추가';
  @override
  String get next => '다음';
  @override
  String get done => '완료';
  @override
  String get again => '계속';
  @override
  String get untitled => '제목 없음';
  @override
  String get total => '합계';
  @override
  String get all => '전체';
  @override
  String get income => '수입';
  @override
  String get expense => '지출';
  @override
  String get balance => '잔액';
  @override
  String get inflow => '유입';
  @override
  String get outflow => '유출';
  @override
  String get net => '순액';
  @override
  String get tags => '태그';
  @override
  String get time => '시간';
  @override
  String get photos => '사진';
  @override
  String get note => '메모';
  @override
  String get need => '성격';
  @override
  String get item => '항목';
  @override
  String get takePhoto => '사진 찍기';
  @override
  String get gallery => '앨범';
  @override
  String get noTags => '태그 없음';
  @override
  String get noTemplates => '템플릿 없음';
  @override
  String countUnit(int n) => '$n개';
  @override
  String recordsCount(int n) => '$n건';
  @override
  String rowsCount(int n) => '$n행';
  @override
  String photosCount(int n) => '$n장';
  @override
  String timesCount(int n) => '$n회';
  @override
  String get listSep => ', ';
  @override
  String get deletedToast => '삭제했습니다';
  @override
  String get copyright => 'Copyright (c) 2026 kikulu';
  @override
  String get today => '오늘';
  @override
  String get yesterday => '어제';
  @override
  String get thisWeek => '이번 주';
  @override
  String get thisMonth => '이번 달';
  @override
  String get thisYear => '올해';
  @override
  String get weekdaysMonFirst => '월,화,수,목,금,토,일';
  @override
  String get weekdaysSunFirstShort => '일,월,화,수,목,금,토';
  @override
  String monthDay(int m, int d) => '$m월 $d일';
  @override
  String get monthsShort => '1월,2월,3월,4월,5월,6월,7월,8월,9월,10월,11월,12월';
  @override
  String monthDayWeekday(int m, int d, String w) => '$m월 $d일 ($w)';
  @override
  String yearMonth(int y, int m) => '$y년 $m월';
  @override
  String monthOnly(int m) => '$m월';
  @override
  String yearOnly(int y) => '$y년';
  @override
  String get weekShort => '주';
  @override
  String get yearShort => '년';
  @override
  String lastDays(int n) => '최근 $n일';
  @override
  String get navHome => '홈';
  @override
  String get navFlow => '내역';
  @override
  String get navReport => '리포트';
  @override
  String get navSettings => '설정';
  @override
  String get photosUnavailable => '이 기기에서는 사진 기능을 사용할 수 없습니다';
  @override
  String get cameraDenied => '카메라를 열 수 없습니다. 권한을 확인해 주세요.';
  @override
  String get galleryDenied => '앨범을 열 수 없습니다. 권한을 확인해 주세요.';
  @override
  String get trendNeedsTwoDays => '추세를 보려면 이틀 이상의 기록이 필요합니다';
  @override
  String logoLabel(String name) => '$name 로고';
  @override
  String get loading => '불러오는 중…';
  @override
  String welcome(String name) => '$name에 오신 것을 환영합니다';
  @override
  String get readBelowFirst => '시작하기 전에 아래 내용을 읽어 주세요';
  @override
  String get mitNotice => '이 소프트웨어는 MIT 라이선스로 배포됩니다. 전문은 「설정 › 정보 › 라이선스」에서 볼 수 있습니다.';
  @override
  String get disclaimer => '면책 조항';
  @override
  String get agreeCheck => '위 내용을 읽었으며 동의합니다';
  @override
  String get getStarted => '시작하기';
  @override
  String get license => '라이선스';
  @override
  String get mitSummaryTitle => 'MIT 라이선스 (요약)';
  @override
  String get mitSummary => '이 소프트웨어는 무료로 사용, 복사, 수정, 병합, 배포, 재라이선스 및 판매할 수 있으며, 모든 사본 또는 주요 부분에 위의 저작권 고지와 허가 고지를 포함하기만 하면 됩니다. 소프트웨어는 있는 그대로 제공되며 어떠한 보증도 하지 않고, 작성자는 어떠한 손해에도 책임지지 않습니다. 이 요약은 이해를 돕기 위한 것이며 법적 효력은 영문 전문에 따릅니다.';
  @override
  String get thirdPartyLicenses => '오픈소스 라이선스';
  @override
  String get about => '정보';
  @override
  String aboutApp(String name) => '$name 정보';
  @override
  String get disclaimerTitle => '사용 전에 읽어 주세요';
  @override
  String get disc1Title => '참고용이며 전문적인 조언이 아닙니다';
  @override
  String get disc1Body => '이 앱은 개인 기록과 통계를 참고용으로 제공하며, 의료·영양·운동·재무·투자·법률 조언이 아닙니다.';
  @override
  String get disc2Title => '건강 수치는 정확하지 않을 수 있습니다';
  @override
  String get disc2Body => '칼로리, 단백질 등의 수치는 대부분 직접 입력하거나 추정한 값으로 실제와 다를 수 있습니다. 건강 문제나 특별한 식단·운동이 필요하다면 의사, 영양사 등 전문가와 상담하세요.';
  @override
  String get disc3Title => '재무 수치는 입력한 내용을 기준으로 합니다';
  @override
  String get disc3Body => '수입·지출·예산·통계는 입력한 데이터로 계산되며, 은행이나 금융기관의 거래 기록을 나타내지 않습니다.';
  @override
  String get disc4Title => '데이터를 직접 백업하세요';
  @override
  String get disc4Body => '데이터는 기기에 저장됩니다. 앱 삭제, 앱 데이터 삭제, 기기 변경이나 분실 시 데이터가 사라질 수 있으니 「설정 › 백업, 가져오기 및 내보내기」에서 정기적으로 백업하세요.';
  @override
  String get disc5Title => '어떠한 보증도 하지 않습니다';
  @override
  String get disc5Body => '이 소프트웨어는 MIT 라이선스에 따라 「있는 그대로」 제공되며 명시적이거나 묵시적인 어떠한 보증도 하지 않습니다. 법이 허용하는 범위에서 개발자는 이 앱의 사용 또는 사용 불가로 인한 어떠한 손실에도 책임지지 않습니다.';
  @override
  String get theme => '테마';
  @override
  String get language => '언어';
  @override
  String get themeSystemHint => 'PineCone 라이트/다크 자동 전환';
  @override
  String get themePineconeLight => 'PineCone 라이트';
  @override
  String get themePineconeLightHint => '크림 · 허니 · 밤색';
  @override
  String get themePineconeDark => 'PineCone 다크';
  @override
  String get themePineconeDarkHint => '밤 둥지 · 따뜻한 허니 · 새싹 초록';
  @override
  String get themeMintLight => '민트 라이트';
  @override
  String get themeMintLightHint => '기존 민트 + 하늘색';
  @override
  String get themeMintDark => '민트 다크';
  @override
  String get themeMintDarkHint => '기존 색상의 다크 버전';
  @override
  String get themeNote => '기본값은 「시스템 설정」으로, 다크 모드에서는 PineCone 다크로 바뀝니다. 이 설정은 이 기기에만 저장됩니다.';
  @override
  String get languageNote => '「시스템 설정」은 휴대폰 언어를 사용하며, 지원하지 않는 언어는 영어로 표시됩니다. 이미 만든 계정·태그·템플릿 이름은 번역되지 않습니다.';
  @override
  String recordedToast(String title, String summary) => '「$title」 기록됨: $summary';
  @override
  String get quickTitle => '한 줄 기록';
  @override
  String get quickSubtitle => '한 줄로 입력하면 자동으로 나눠 기록 · #태그 @장소';
  @override
  String get quickHint => '예: 라면 8000 #점심';
  @override
  String get quickExamples => '라면 8000 #점심|커피 4500 @스타벅스 #reducible|물 500ml|러닝 40분|월급';
  @override
  String get quickSend => '기록';
  @override
  String get recModeBasic => '상세';
  @override
  String get quickEntryDesc => '한 줄이면 끝, 예: 「라면 8000 #점심 @역 앞」';
  @override
  String get detailEntryDesc => '숫자 키패드로 태그, 장소, 칼로리, 사진을 입력';
  @override
  String get plusOpens => '＋를 누르면';
  @override
  String get plusOpensNote => '＋를 길게 누르면 항상 빠른 입력, 흐름의 계정 필터에서 열면 항상 상세입니다.';
  @override
  String get entryLast => '마지막으로 쓴 모드';
  @override
  String get entryQuick => '빠른 입력 (한 줄)';
  @override
  String get entryDetail => '상세';
  @override
  String get entryAsk => '매번 묻기';
  @override
  String get commonTags => '자주 사용';
  @override
  String get allTags => '모든 태그';
  @override
  String get manageTags => '태그 관리';
  @override
  String get commonPlaces => '자주 가는 장소';
  @override
  String get savePlace => '장소 저장';
  @override
  String get placeIsSaved => '저장된 장소';
  @override
  String placeSaved(String name) => '「$name」을 저장했습니다. 다음에 고르면 지금 태그가 함께 들어갑니다';
  @override
  String get addPlace => '장소 추가';
  @override
  String get editPlace => '장소 편집';
  @override
  String get placesNote => '장소 칸에 저장된 장소(★)가 먼저 나오고, 고르면 기본 태그도 함께 들어갑니다. 손잡이를 끌어 순서를 바꿉니다.';
  @override
  String get noPlaces => '저장된 장소가 없습니다. 장소 칸의 ☆를 누르거나 아래 자주 나온 장소에서 추가하세요.';
  @override
  String placeDeleted(String name) => '「$name」을 저장 목록에서 뺐습니다 (기록은 그대로)';
  @override
  String get placesFromRecords => '기록에 자주 나온 장소';
  @override
  String timesUsed(int n) => '$n번 사용';
  @override
  String get placeDefaultTags => '기본 태그 (이 장소를 고르면 자동 추가)';
  @override
  String placeExists(String name) => '「$name」은 이미 저장되어 있습니다';
  @override
  String get recModeQuick => '빠른 입력';
  @override
  String get quickPreview => '기록될 내용';
  @override
  String get quickPreviewNone => '아직 이해하지 못했어요. 「항목 금액 #태그」로 입력해 보세요';
  @override
  String quickPreviewEditor(String title) => '「$title」에 숫자가 없어 보내면 상세 편집이 열립니다';
  @override
  String get quickTryExamples => '예시를 눌러 보세요';
  @override
  String get todayRecords => '오늘 내역';
  @override
  String get allRecords => '전체 내역 ›';
  @override
  String get todayEmpty => '오늘은 아직 기록이 없습니다.\n아래 ＋를 누르거나 위에 「라면 8000」을 입력하면\n돈·칼로리·단백질이 한 번에 기록됩니다.';
  @override
  String get allSectionsHidden => '모든 섹션이 숨겨져 있습니다';
  @override
  String get editHomeSections => '홈 섹션 편집';
  @override
  String monthExpenseTitle(String unit) => '이번 달 지출 ($unit)';
  @override
  String get monthIncome => '이번 달 수입';
  @override
  String get budgetLeft => '남은 예산';
  @override
  String get monthBalance => '이번 달 잔액';
  @override
  String reducibleHint(String amount, String unit) => '📉 그중 「줄일 수 있음」 $amount $unit, 가장 아끼기 쉬운 부분입니다';
  @override
  String monthBudget(String amount) => '월 예산 $amount';
  @override
  String usedPercent(int p) => '$p% 사용';
  @override
  String get lifeAccountsToday => '오늘의 생활 계정';
  @override
  String get tapRingForDetail => '원을 눌러 상세 보기';
  @override
  String kcalNetLine(String net, String inflow, String outflow, String base) => '칼로리 순액 $net kcal (섭취 $inflow − 운동 $outflow − 기초대사 $base)';
  @override
  String get periodOverview => '수입·지출 개요';
  @override
  String incomeAmount(String n) => '수입 $n';
  @override
  String expenseAmount(String n) => '지출 $n';
  @override
  String get bodyStatus => '몸 상태';
  @override
  String get snapshotNoSum => '스냅숏, 누적 안 함';
  @override
  String get enterNumber => '숫자를 입력하세요';
  @override
  String metricRecorded(String name, String value, String unit) => '$name $value $unit 기록됨';
  @override
  String get update => '업데이트';
  @override
  String get record => '기록';
  @override
  String get secHero => '이번 달 수입·지출';
  @override
  String get secHeroHint => '이번 달 지출·수입·남은 예산';
  @override
  String get secRings => '오늘의 생활 계정';
  @override
  String get secRingsHint => '칼로리·물·운동 등 진행 링';
  @override
  String get secPeriod => '수입·지출 개요';
  @override
  String get secPeriodHint => '오늘 / 이번 주 / 이번 달 / 올해';
  @override
  String get secMetrics => '몸 상태';
  @override
  String get secMetricsHint => '체중·기분 등 스냅숏';
  @override
  String get secToday => '오늘 내역';
  @override
  String get secTodayHint => '오늘의 기록';
  @override
  String get flowTitle => '내역';
  @override
  String flowMonthSummary(int n, String expense) => '이번 달 $n건 · 지출 $expense';
  @override
  String get noMatchThisMonth => '이번 달에 해당하는 기록이 없습니다';
  @override
  String inShort(String n) => '수입 $n';
  @override
  String outShort(String n) => '지출 $n';
  @override
  String get timelineLeft => '← 수입·유입';
  @override
  String get timelineRight => '지출·유출 →';
  @override
  String get noRecordsThisDay => '이날은 기록이 없습니다';
  @override
  String get modeList => '목록';
  @override
  String get modeTimeline => '타임라인';
  @override
  String get modeCalendar => '달력';
  @override
  String get pickMonth => '연월 선택';
  @override
  String get backToThisMonth => '이번 달로';
  @override
  String get prevYear => '이전 연도';
  @override
  String get nextYear => '다음 연도';
  @override
  String get prevMonth => '이전 달';
  @override
  String get prevPeriod => '이전';
  @override
  String get nextPeriod => '다음';
  @override
  String get pickPeriod => '날짜 선택';
  @override
  String get rangeDay => '일';
  @override
  String get rangeWeek => '주';
  @override
  String get rangeMonth => '월';
  @override
  String get rangeYear => '년';
  @override
  String get noMatchInRange => '이 기간에 해당하는 기록이 없습니다';
  @override
  String flowRangeSummary(int n, String expense) => '$n건 · 지출 $expense';
  @override
  String todayValue(String v) => '오늘 $v';
  @override
  String get nextMonth => '다음 달';
  @override
  String accountThisMonth(String name, String tag) => '$name (이번 달$tag)';
  @override
  String get recordTitle => '새 기록';
  @override
  String get templates => '템플릿';
  @override
  String get pickTemplateOrTab => '템플릿을 고르거나 지출·수입 등 탭으로 바꾸세요';
  @override
  String get enterAmountFirst => '먼저 금액이나 수량을 입력하세요';
  @override
  String get enterAmountBeforeTemplate => '수량을 입력한 뒤 템플릿으로 저장하세요';
  @override
  String savedAsTemplate(String name) => '「$name」 템플릿으로 저장됨';
  @override
  String tagDeletedOldKept(String name) => '「$name」 태그 삭제됨 (기존 기록은 그대로)';
  @override
  String get discardTitle => '이 기록을 버릴까요?';
  @override
  String get discardBody => '입력한 금액·태그·사진·메모는 저장되지 않습니다.';
  @override
  String get keepEditing => '계속 편집';
  @override
  String get discard => '버리기';
  @override
  String get multiLines => '여러 줄';
  @override
  String backfillDay(String day) => '📅 지난 기록: $day';
  @override
  String get pickTags => '태그 선택 (여러 개 가능)';
  @override
  String get pickItem => '기록할 항목 선택';
  @override
  String get needPlaceholder => '필수 / 선택 / 줄일 수 있음';
  @override
  String alsoRecord(String name) => '$name도 기록';
  @override
  String get photoPlaceholderCamera => '사진을 찍거나 앨범에서 선택';
  @override
  String get photoPlaceholderFile => '파일에서 사진 선택';
  @override
  String get noteHint => '품명·설명 (제목으로도 사용)';
  @override
  String get saveAsTemplate => '템플릿으로 저장';
  @override
  String get noTemplatesYet => '아직 템플릿이 없습니다. 기록할 때 「템플릿으로 저장」을 누르면 여기에 표시됩니다.';
  @override
  String get tapToRecord => '눌러서 바로 기록';
  @override
  String tapToRecordOn(String day) => '눌러서 $day에 기록';
  @override
  String get numberPad => '숫자 키패드';
  @override
  String get doneManaging => '관리 완료';
  @override
  String get manage => '관리';
  @override
  String get recordItems => '기록 항목';
  @override
  String inputOf(String label, String unit) => '입력: $label ($unit)';
  @override
  String get inputAmount => '입력: 금액';
  @override
  String get collapse => '접기';
  @override
  String get recentlyUsed => '최근 사용';
  @override
  String get noTagsInTab => '이 탭에서 사용한 태그가 없습니다';
  @override
  String get newTagHint => '예: 「🍣 초밥」';
  @override
  String get newTag => '＋ 새 태그';
  @override
  String get needEssentialDesc => '월세·식사·교통 등 생활 필수';
  @override
  String get needOptionalDesc => '오락·간식·충동구매 등 없어도 되는 것';
  @override
  String get needReducibleDesc => '필요하지만 줄일 수 있는 것, 예: 외식 대신 집밥';
  @override
  String get saveCheck => '✓ 저장';
  @override
  String get needOneLine => '수량이 0보다 큰 줄이 하나 이상 필요합니다';
  @override
  String savedToast(String title) => '「$title」 저장됨';
  @override
  String get editRecord => '기록 편집';
  @override
  String get multiLineRecord => '여러 줄 기록';
  @override
  String get event => '이벤트';
  @override
  String get eventHint => '예: 점심 라면, 헬스장';
  @override
  String get linesHint => '줄 (영향을 받는 자원마다 한 줄; + 유입, − 유출)';
  @override
  String get moreFields => '항목 추가';
  @override
  String get amountHint => '수량';
  @override
  String get categoryHint => '분류';
  @override
  String get addLine => '줄 추가';
  @override
  String get saveAsTemplateLong => '템플릿으로 저장 (다음엔 한 번에)';
  @override
  String get reportTitle => '리포트';
  @override
  String totalAndDaily(String total, String daily, String unit) => '합계 $total · 일평균 $daily $unit';
  @override
  String dashedDailyGoal(String n) => '점선: 일일 목표 $n';
  @override
  String dashedBudgetDaily(String n) => '점선: 월 예산 일평균 $n';
  @override
  String latestValue(String n, String unit) => '최근 $n $unit';
  @override
  String get pieExpense => '지출';
  @override
  String get pieNeed => '지출 성격';
  @override
  String get piePlace => '지출 장소';
  @override
  String get monthByPlace => '이번 달 지출 장소별';
  @override
  String get piePlaceNote => '기록할 때 입력한 장소별 합계입니다. 「장소」 칸이나 빠른 입력의 @장소로 입력하세요.';
  @override
  String get placeOut => '장소';
  @override
  String get placeIn => '수입처';
  @override
  String get placeAny => '장소·수입처';
  @override
  String get placeHintOut => '가게, 장소 (선택)';
  @override
  String get placeHintIn => '회사, 지급인 (선택)';
  @override
  String get placeUnset => '장소 없음';
  @override
  String get pieKcal => '칼로리 섭취';
  @override
  String get pieExercise => '운동 시간';
  @override
  String get monthByNeed => '이번 달 지출 성격별';
  @override
  String get monthByTag => '이번 달 태그별';
  @override
  String get noDataThisMonth => '이번 달 데이터가 아직 없습니다';
  @override
  String thisMonthOf(String name) => '이번 달 $name';
  @override
  String get pieNeedNote => '조각이나 범례를 눌러 강조할 수 있습니다. 「줄일 수 있음」이 가장 아끼기 쉬운 부분입니다.';
  @override
  String get pieTagNote => '조각이나 범례를 눌러 강조할 수 있습니다. 태그가 여러 개인 기록은 각각 계산되어 비율 합계가 100%를 넘을 수 있습니다.';
  @override
  String get relationGraph => '생활 연결 그래프';
  @override
  String get graphNote => '안쪽은 계정, 바깥쪽은 태그입니다. 선이 굵을수록 같은 기록에 자주 함께 나옵니다. 노드를 눌러 연결을 확인하세요.';
  @override
  String get graphEmpty => '기록에 태그를 붙이면 여기에 연결이 표시됩니다';
  @override
  String nodeCount(String label, int n) => '$label · $n건';
  @override
  String get noTagTogether => '아직 태그와 함께 나온 적이 없습니다';
  @override
  String mostWith(String list) => '자주 함께 나옴: $list';
  @override
  String get exerciseVsNot => '운동한 날 vs 안 한 날';
  @override
  String get dailyAverage => '일평균';
  @override
  String exerciseDays(int n) => '운동한 날 ($n)';
  @override
  String noExerciseDays(int n) => '운동 안 함 ($n)';
  @override
  String get crossAccountNote => '하나의 기록에 여러 자원을 함께 기록하기 때문에 가능한 비교입니다.';
  @override
  String get untagged => '태그 없음';
  @override
  String get unset => '미설정';
  @override
  String get other => '기타';
  @override
  String goalOver(String n) => '$n 초과';
  @override
  String goalLeft(String n) => '$n 남음';
  @override
  String get goalDone => '목표 달성 ✓';
  @override
  String goalShort(String n) => '$n 남음';
  @override
  String get noGoal => '목표 없음';
  @override
  String goalSummary(String period, String measure, String kind, String value, String unit) => '$period $measure $kind $value $unit';
  @override
  String get perMonth => '매월';
  @override
  String get perDay => '매일';
  @override
  String get goalMax => '최대';
  @override
  String get goalMin => '최소';
  @override
  String get settingsTitle => '설정';
  @override
  String get secOperation => '조작';
  @override
  String get secRecords => '기록';
  @override
  String get secData => '데이터';
  @override
  String get secAbout => '정보';
  @override
  String get oneHand => '한 손 모드';
  @override
  String get onLeft => '켜짐 · 왼손';
  @override
  String get onRight => '켜짐 · 오른손';
  @override
  String get off => '꺼짐';
  @override
  String get homeSectionsTitle => '홈 섹션';
  @override
  String shownOf(int a, int b) => '$a/$b 표시';
  @override
  String get accountsAndGoals => '계정과 목표';
  @override
  String get bodyMetrics => '몸 상태 지표';
  @override
  String get commonTemplates => '자주 쓰는 템플릿';
  @override
  String get backupImportExport => '백업, 가져오기 및 내보내기';
  @override
  String get oneHandSubtitle => '기록 탭과 입력란을 엄지 근처로, 키패드를 주로 쓰는 손 쪽으로, ＋ 버튼을 모서리로 옮깁니다';
  @override
  String get dominantHand => '주로 쓰는 손';
  @override
  String get leftHand => '왼손';
  @override
  String get rightHand => '오른손';
  @override
  String get swipeNote => '👆 좌우로 밀어서 홈/리포트 페이지, 내역의 월, 기록 탭을 바꿀 수 있습니다. 이 설정은 이 기기에만 저장됩니다.';
  @override
  String get resetDefault => '기본값 복원';
  @override
  String get homeSectionsNote => '오른쪽 손잡이를 끌어 순서를 바꾸고, 스위치로 표시 여부를 정합니다. 이 설정은 이 기기에만 저장됩니다.';
  @override
  String get recordDefaults => '새 기록 기본값';
  @override
  String get recordDefaultsNote => '＋를 눌러 기록할 때 각 탭에 미리 채워지는 항목입니다. 내역을 계정으로 필터링한 상태에서 ＋를 누르면 해당 탭이 열립니다.';
  @override
  String get startTab => '처음 열리는 탭';
  @override
  String get firstTab => '첫 번째 탭';
  @override
  String get perTabDefaults => '탭별 기본값';
  @override
  String get defaultItem => '기본 기록 항목';
  @override
  String get lastUsedItem => '지난번 항목 그대로';
  @override
  String get defaultTags => '기본 태그';
  @override
  String get defaultTagsNote => '이 탭을 열면 자동으로 선택되며, 기록 전에 바꿀 수 있습니다.';
  @override
  String get defaultNeed => '기본 성격';
  @override
  String get noneOption => '지정 안 함';
  @override
  String get extraFields => '추가 항목';
  @override
  String get extraFieldsNote => '끈 항목은 기록 화면에 표시되지 않습니다 (예: 지출의 단백질).';
  @override
  String get clearTabDefaults => '이 탭의 기본값 지우기';
  @override
  String tagsN(int n) => '태그 $n개';
  @override
  String hiddenFieldsN(int n) => '$n개 숨김';
  @override
  String get grpFood => '식비';
  @override
  String get grpClothing => '의류';
  @override
  String get grpHousing => '주거';
  @override
  String get grpTransport => '교통';
  @override
  String get grpEducation => '교육';
  @override
  String get grpFun => '여가';
  @override
  String get grpMedical => '의료';
  @override
  String get grpOther => '기타';
  @override
  String get tagGroceries => '장보기';
  @override
  String get tagDelivery => '배달';
  @override
  String get tagClothes => '옷';
  @override
  String get tagShoes => '신발';
  @override
  String get tagAccessories => '액세서리';
  @override
  String get tagBeauty => '뷰티';
  @override
  String get tagHaircut => '미용실';
  @override
  String get tagLaundry => '세탁';
  @override
  String get tagRent => '월세';
  @override
  String get tagUtilities => '공과금';
  @override
  String get tagInternet => '통신비';
  @override
  String get tagFurniture => '가구·가전';
  @override
  String get tagMgmtFee => '관리비';
  @override
  String get tagRepair => '수리';
  @override
  String get tagTransit => '대중교통';
  @override
  String get tagTaxi => '택시';
  @override
  String get tagFuel => '주유';
  @override
  String get tagParking => '주차';
  @override
  String get tagCarCare => '차량 정비';
  @override
  String get tagTrain => '기차';
  @override
  String get tagFlight => '항공권';
  @override
  String get tagTuition => '학비';
  @override
  String get tagBooks => '도서';
  @override
  String get tagCourses => '강의';
  @override
  String get tagStationery => '문구';
  @override
  String get tagMovies => '영화';
  @override
  String get tagGames => '게임';
  @override
  String get tagTravel => '여행';
  @override
  String get tagFitness => '헬스';
  @override
  String get tagHobby => '취미';
  @override
  String get tagClinic => '진료';
  @override
  String get tagMedicine => '약';
  @override
  String get tagDental => '치과';
  @override
  String get tagInsurance => '보험';
  @override
  String get tagPets => '반려동물';
  @override
  String get tagDonation => '기부';
  @override
  String get tagFees => '수수료';
  @override
  String get tagMisc => '잡비';
  @override
  String get selectedLabel => '선택됨';
  @override
  String get openSourceTitle => '사용한 오픈소스';
  @override
  String get openSourceNote => '간접 의존 패키지를 포함한 전체 라이선스 문구는 아래 「오픈소스 라이선스」에서 볼 수 있습니다.';
  @override
  String get searchOrAddTag => '태그 검색 또는 추가';
  @override
  String addTagNamed(String name) => '「$name」 추가';
  @override
  String get addSuggestedTags => '추천 태그 추가';
  @override
  String addedSuggestedTags(int n) => '태그 $n개 추가';
  @override
  String get noNewSuggestedTags => '추천 태그가 이미 모두 있습니다';
  @override
  String autoFilledFrom(String name) => '「$name」의 칼로리와 단백질을 채웠습니다';
  @override
  String get chooseIcon => '아이콘 선택';
  @override
  String get noIcon => '아이콘 없음';
  @override
  String get tapIconToChange => '아이콘을 눌러 변경';
  @override
  String get iconCatFood => '식사';
  @override
  String get iconCatDrink => '음료';
  @override
  String get iconCatSnack => '간식·과일';
  @override
  String get iconCatTransport => '교통';
  @override
  String get iconCatShopping => '쇼핑';
  @override
  String get iconCatHome => '주거';
  @override
  String get iconCatFun => '오락';
  @override
  String get iconCatHealth => '건강';
  @override
  String get iconCatSport => '운동';
  @override
  String get iconCatMoney => '돈';
  @override
  String get iconCatPeople => '사람·모임';
  @override
  String get iconCatOther => '기타';
  @override
  String get reportLayout => '리포트 섹션';
  @override
  String get reportLayoutNote => '오른쪽 손잡이를 끌어 순서를 바꾸고 스위치로 표시 여부를 정합니다. 차트 종류를 고를 수 있는 섹션도 있습니다. 이 기기에만 저장됩니다.';
  @override
  String get rsPie => '이번 달 분류 비율';
  @override
  String get rsPieHint => '지출·성격·칼로리·운동을 태그별로';
  @override
  String get rsCross => '운동한 날 비교';
  @override
  String get rsCrossHint => '운동한 날과 안 한 날의 평균 비교';
  @override
  String get rsGraph => '생활 연결 그래프';
  @override
  String get rsGraphHint => '계정과 태그의 연결';
  @override
  String get rsAccounts => '계정별 일간';
  @override
  String get rsAccountsHint => '계정마다 일별 수치와 목표';
  @override
  String get rsMetrics => '몸 상태 추이';
  @override
  String get rsMetricsHint => '체중·기분 등 스냅숏 변화';
  @override
  String get chartType => '차트';
  @override
  String get chartDonut => '도넛';
  @override
  String get chartRank => '순위 막대';
  @override
  String get chartBar => '막대';
  @override
  String get chartLine => '꺾은선';
  @override
  String get noReportSections => '모든 리포트 섹션이 숨겨져 있습니다';
  @override
  String get addAccount => '계정 추가';
  @override
  String get accountsNote => '자원마다 계정 하나입니다. 새 계정은 「새 기록 › 건강 › 항목」에 표시됩니다.';
  @override
  String get basicInfo => '기본 정보';
  @override
  String get icon => '아이콘';
  @override
  String get name => '이름';
  @override
  String get unit => '단위';
  @override
  String get inflowName => '유입 명칭';
  @override
  String get outflowName => '유출 명칭';
  @override
  String get quickDefaultDir => '한 줄 기록 기본 방향';
  @override
  String get inPlus => '유입 +';
  @override
  String get outMinus => '유출 −';
  @override
  String get dailyBase => '일일 기본 유출';
  @override
  String get dailyBaseNote => '일일 기본 유출은 기초대사량에 쓰이며 칼로리 순액에 포함됩니다.';
  @override
  String get goal => '목표';
  @override
  String get whichNumber => '기준 수치';
  @override
  String get goalType => '유형';
  @override
  String get goalValue => '값 (0은 없음)';
  @override
  String get period => '주기';
  @override
  String currentGoal(String s) => '현재: $s';
  @override
  String deleteAccountQ(String name) => '「$name」 계정을 삭제할까요?';
  @override
  String get deleteAccountBody => '기록된 줄은 유지되지만 이 계정은 더 이상 표시되지 않습니다.';
  @override
  String get deleteThisAccount => '이 계정 삭제';
  @override
  String get addMetric => '지표 추가';
  @override
  String get metricsNote => '하루 한 번 기록하고 누적하지 않는 스냅숏 데이터입니다 (체중, 혈압, 기분 등). 평가 척도를 5로 하면 이모지 버튼이 표시됩니다.';
  @override
  String get scale => '평가 척도';
  @override
  String get tagsNote => '태그는 기록 탭별로 묶입니다. 태그를 삭제해도 기존 기록에는 영향이 없습니다.';
  @override
  String tabTags(String name) => '$name 태그';
  @override
  String get newTagFieldHint => '새 태그, 예: 「🍣 초밥」';
  @override
  String tagDeleted(String name) => '「$name」 태그 삭제됨';
  @override
  String get templatesNote => '기록할 때 「템플릿으로 저장」으로 추가하고, 템플릿 탭에서 눌러 바로 기록하세요.';
  @override
  String templateDeleted(String name) => '「$name」 템플릿 삭제됨';
  @override
  String get exportCsv => 'CSV 내보내기';
  @override
  String exportedTo(String path) => '$path에 내보냄';
  @override
  String exportSubject(String app, String name) => '$app 내보내기 $name';
  @override
  String get exportFallbackClipboard => '파일을 저장할 수 없어 CSV를 클립보드에 복사했습니다';
  @override
  String get cannotOpenFile => '파일을 열 수 없습니다';
  @override
  String get pasteCsv => 'CSV 붙여넣기';
  @override
  String get pasteCsvHint => 'Excel이나 다른 앱에서 복사한 CSV';
  @override
  String get pastedContent => '붙여넣은 내용';
  @override
  String get notUtf8 => '파일이 UTF-8이 아닙니다. Excel에서 열어 「CSV UTF-8」로 저장한 뒤 다시 가져오세요.';
  @override
  String get noDataRows => '데이터 행을 찾지 못했습니다';
  @override
  String get dataNote => '📱 데이터는 이 기기에 저장됩니다. CSV는 Excel·Google 스프레드시트에서 열 수 있으며 사진은 포함되지 않습니다.';
  @override
  String get chooseSaveLocation => '저장 위치 선택';
  @override
  String get shareToSave => '공유 메뉴로 파일·클라우드에 저장하거나 보내기';
  @override
  String get importCsvFile => 'CSV 파일 가져오기';
  @override
  String importCsvFileSub(String app) => '$app에서 내보낸 파일 또는 다른 가계부 앱의 CSV';
  @override
  String get pasteCsvImport => 'CSV 텍스트 붙여넣어 가져오기';
  @override
  String get excelNote => '다른 앱에서 Excel(.xls/.xlsx)로 내보냈다면 Excel에서 열어 「CSV UTF-8(쉼표로 분리)」로 저장한 뒤 가져오세요.';
  @override
  String get fullBackup => '전체 백업 (JSON, 설정 포함)';
  @override
  String get copyFullBackup => '전체 백업 복사';
  @override
  String get copyFullBackupSub => '계정·태그·템플릿 등 설정 포함, 웹 프로토타입과 호환';
  @override
  String copiedKb(String kb) => '클립보드에 복사됨 ($kb KB)';
  @override
  String get restoreBackup => '전체 백업에서 복원';
  @override
  String get restoreBackupSub => '현재 데이터를 모두 덮어씁니다';
  @override
  String get restoreBackupHint => '이전에 복사한 JSON을 붙여넣으세요 (현재 데이터를 덮어씀)';
  @override
  String get restoreDone => '복원 완료';
  @override
  String get badFormat => '형식이 올바르지 않습니다';
  @override
  String get clearAllQ => '모든 데이터를 지울까요?';
  @override
  String get clearAllBody => '모든 기록과 설정이 기본값으로 돌아가며 복구할 수 없습니다. 먼저 백업하세요.';
  @override
  String get cleared => '삭제했습니다';
  @override
  String get clearAll => '모든 데이터 지우기';
  @override
  String importedSummary(int added) => '$added건 가져옴';
  @override
  String get importKbfFile => '수이서우지 백업 가져오기 (.kbf)';
  @override
  String get importKbfFileSub => '수이서우지 로컬 백업의 .kbf 파일 · VIP 불필요, 이 기기에서만 처리';
  @override
  String get kbfReading => '백업을 읽는 중… (큰 백업은 시간이 걸립니다)';
  @override
  String get kbfTooLarge => '장부 데이터가 512MB를 넘어 휴대폰에서 가져올 수 없습니다. 컴퓨터에서 tool/kbf2csv.py로 CSV로 변환하세요';
  @override
  String get kbfNotKbf => '수이서우지 로컬 백업(.kbf)이 아닙니다';
  @override
  String get kbfUnreadable => '이 백업을 읽을 수 없습니다. 새 형식일 수 있으니 알려 주세요';
  @override
  String kbfFormat(String book, int n) => '수이서우지 장부 「$book」, 거래 $n건';
  @override
  String get kbfKeepZero => '0원 기록 유지';
  @override
  String get kbfKeepZeroSub => '예: 대접받은 식사를 식단 기록으로';
  @override
  String get kbfMembers => '구성원을 태그로';
  @override
  String get kbfAccountMode => '수이서우지 계좌 (현금, 카드…)';
  @override
  String get kbfAccountNone => '버리기';
  @override
  String get kbfAccountTag => '태그로';
  @override
  String get kbfAccountTitle => '제목에';
  @override
  String get kbfRulesNote => '지출·수입은 돈으로, 분류는 태그로, 항목 「필수/선택/절약 가능」은 성격으로, 가맹점은 장소로 옮깁니다. 이체와 잔액 변경은 제외됩니다. 같은 백업을 다시 가져와도 중복되지 않습니다.';
  @override
  String kbfForeignNote(String base, String list) => '외화는 백업의 환율로 $base로 환산: $list건';
  @override
  String get kbfPhotos => '사진도 가져오기';
  @override
  String kbfPhotosSub(int n, String size, int cloud) => '백업에 사진 $n장(약 $size), 기록을 가져온 뒤 나눠서 저장 · $cloud건은 클라우드에만 있음';
  @override
  String kbfPhotosNone(int cloud) => '이 백업에는 사진이 없습니다. $cloud건은 클라우드에만 있음';
  @override
  String kbfPhotosProgress(int done, int total) => '사진 가져오는 중 $done / $total';
  @override
  String get kbfStop => '중지 (가져온 것은 유지)';
  @override
  String kbfDeletedNote(int n) => '삭제된 $n건은 가져오지 않습니다';
  @override
  String get kbfSkipTransfer => '이체';
  @override
  String get kbfSkipBalance => '잔액 변경';
  @override
  String get kbfSkipZero => '금액 0';
  @override
  String kbfSkipNoRate(String cur) => '$cur 환율 없음';
  @override
  String importedSnaps(int n) => ', 스냅숏 $n건';
  @override
  String importedPhotos(int n) => ', 사진 $n장';
  @override
  String importedDup(int n) => ', 중복 $n건 건너뜀';
  @override
  String importedFailed(int n) => ', $n행 가져오기 실패';
  @override
  String get importCsv => 'CSV 가져오기';
  @override
  String nativeFormat(String app, int n) => '$app 형식, $n행';
  @override
  String otherFormat(int n) => '다른 앱 형식, $n행. 열 매핑을 확인하세요. 금액은 「돈」 계정에 기록됩니다.';
  @override
  String get columnMapping => '열 매핑';
  @override
  String get redetect => '다시 자동 감지';
  @override
  String get notUsed => '사용 안 함';
  @override
  String exampleValue(String v) => '(예: $v)';
  @override
  String get mappingNote => '유형 열: 「수입」이 있으면 수입, 「지출」이 있으면 지출입니다. 이 열이 없으면 음수는 지출, 양수는 수입입니다. 항목 열의 「essential / optional / reducible」은 지출 성격이 됩니다.';
  @override
  String get options => '옵션';
  @override
  String get skipTransfers => '이체와 잔액 조정 건너뛰기';
  @override
  String get categoriesAsTags => '분류·하위 분류를 태그로';
  @override
  String get skipDuplicates => '중복 기록 건너뛰기';
  @override
  String get skipDuplicatesSub => '같은 분·제목·금액이면 중복으로 봅니다';
  @override
  String get preview => '미리 보기';
  @override
  String canImport(int n) => '$n건 가져올 수 있음';
  @override
  String get mapDateAmountFirst => '먼저 「날짜」와 「금액」 열을 매핑하세요';
  @override
  String cannotImportList(String list) => '가져올 수 없음: $list';
  @override
  String reasonRows(String reason, int n) => '$reason $n행';
  @override
  String willAddAccounts(String list) => '추가될 계정: $list';
  @override
  String get nothingToImport => '가져올 기록이 없습니다';
  @override
  String moreRecords(int n) => '…$n건 더';
  @override
  String importN(int n) => '$n건 가져오기';
  @override
  String get fieldDate => '날짜';
  @override
  String get fieldTime => '시간';
  @override
  String get fieldType => '수입·지출 유형';
  @override
  String get fieldAmount => '금액';
  @override
  String get fieldCategory => '분류';
  @override
  String get fieldSubcategory => '하위 분류';
  @override
  String get fieldNote => '메모 / 이름';
  @override
  String get fieldProject => '항목 (필수 / 선택 / 줄일 수 있음)';
  @override
  String get fieldMerchant => '가맹점·장소';
  @override
  String get fieldAccount => '결제 계정';
  @override
  String get skipReasonBadDateQty => '날짜나 수량을 인식할 수 없음';
  @override
  String get skipReasonTransfer => '이체 또는 잔액 조정';
  @override
  String get skipReasonBadDateAmount => '날짜나 금액을 인식할 수 없음';
  @override
  String get importedTitle => '가져옴';
  @override
  String get needEssential => '필수';
  @override
  String get needOptional => '선택';
  @override
  String get needReducible => '줄일 수 있음';
  @override
  String get tabOut => '지출';
  @override
  String get tabIn => '수입';
  @override
  String get tabFood => '식사';
  @override
  String get tabSport => '운동';
  @override
  String get tabHealth => '건강';
  @override
  String get xKcal => '칼로리';
  @override
  String get xProtein => '단백질';
  @override
  String get xSpend => '비용';
  @override
  String get xWater => '수분';
  @override
  String get xBurned => '소모';
  @override
  String get dMoney => '돈';
  @override
  String get dMoneyUnit => '원';
  @override
  String get dKcal => '칼로리';
  @override
  String get dProtein => '단백질';
  @override
  String get dWater => '물';
  @override
  String get dExercise => '운동';
  @override
  String get dSleep => '수면';
  @override
  String get dMinUnit => '분';
  @override
  String get dHourUnit => '시간';
  @override
  String get dIntake => '섭취';
  @override
  String get dBurn => '소모';
  @override
  String get dDrink => '마심';
  @override
  String get dWeight => '체중';
  @override
  String get dMood => '기분';
  @override
  String get dNewAccount => '새 계정';
  @override
  String get dNewMetric => '새 지표';
  @override
  String get dTimesUnit => '회';
  @override
  String get tplBeefNoodles => '우육면';
  @override
  String get tplBreakfast => '편의점 아침';
  @override
  String get tplWater => '물 500';
  @override
  String get tplGym => '헬스장 1시간';
  @override
  String get tplJog => '조깅 30분';
  @override
  String get tplSleep => '수면 7시간';
  @override
  String get tplSalary => '월급';
  @override
  String get tagDining => '식비';
  @override
  String get tagTransport => '교통';
  @override
  String get tagShopping => '쇼핑';
  @override
  String get tagDaily => '생활용품';
  @override
  String get tagHome => '주거';
  @override
  String get tagFun => '오락';
  @override
  String get tagMedical => '의료';
  @override
  String get tagLearning => '학습';
  @override
  String get tagSocial => '모임';
  @override
  String get tagSubscription => '구독';
  @override
  String get tagSalary => '급여';
  @override
  String get tagBonus => '보너스';
  @override
  String get tagInvest => '투자';
  @override
  String get tagSideJob => '부업';
  @override
  String get tagRefund => '환불';
  @override
  String get tagGift => '용돈';
  @override
  String get tagBreakfast => '아침';
  @override
  String get tagLunch => '점심';
  @override
  String get tagDinner => '저녁';
  @override
  String get tagSnack => '간식';
  @override
  String get tagDrink => '음료';
  @override
  String get tagLateNight => '야식';
  @override
  String get tagEatOut => '외식';
  @override
  String get tagCook => '집밥';
  @override
  String get tagRun => '러닝';
  @override
  String get tagWeights => '근력 운동';
  @override
  String get tagSwim => '수영';
  @override
  String get tagCycle => '자전거';
  @override
  String get tagYoga => '요가';
  @override
  String get tagWalk => '걷기';
  @override
  String get tagBall => '구기';
  @override
  String get tagWakeUp => '기상';
  @override
  String get tagBedtime => '취침 전';
  @override
  String get tagSupplement => '영양제';
  @override
  String get tagBackfill => '나중 기록';
}

class SJa extends S {
  const SJa();
  @override
  Locale get locale => const Locale('ja');
  @override
  String get appTagline => '一度の記録で、すべてを記帳';
  @override
  String get followSystem => 'システム設定';
  @override
  String get save => '保存';
  @override
  String get cancel => 'キャンセル';
  @override
  String get delete => '削除';
  @override
  String get undo => '元に戻す';
  @override
  String get ok => 'OK';
  @override
  String get add => '追加';
  @override
  String get addShort => '追加';
  @override
  String get next => '次へ';
  @override
  String get done => '完了';
  @override
  String get again => '続けて';
  @override
  String get untitled => '無題';
  @override
  String get total => '合計';
  @override
  String get all => 'すべて';
  @override
  String get income => '収入';
  @override
  String get expense => '支出';
  @override
  String get balance => '残高';
  @override
  String get inflow => '流入';
  @override
  String get outflow => '流出';
  @override
  String get net => '純額';
  @override
  String get tags => 'タグ';
  @override
  String get time => '時間';
  @override
  String get photos => '画像';
  @override
  String get note => 'メモ';
  @override
  String get need => '性質';
  @override
  String get item => '項目';
  @override
  String get takePhoto => '撮影';
  @override
  String get gallery => 'アルバム';
  @override
  String get noTags => 'タグがありません';
  @override
  String get noTemplates => 'テンプレートがありません';
  @override
  String countUnit(int n) => '$n 件';
  @override
  String recordsCount(int n) => '$n 件';
  @override
  String rowsCount(int n) => '$n 行';
  @override
  String photosCount(int n) => '$n 枚';
  @override
  String timesCount(int n) => '$n 回';
  @override
  String get listSep => '、';
  @override
  String get deletedToast => '削除しました';
  @override
  String get copyright => 'Copyright (c) 2026 kikulu';
  @override
  String get today => '今日';
  @override
  String get yesterday => '昨日';
  @override
  String get thisWeek => '今週';
  @override
  String get thisMonth => '今月';
  @override
  String get thisYear => '今年';
  @override
  String get weekdaysMonFirst => '月,火,水,木,金,土,日';
  @override
  String get weekdaysSunFirstShort => '日,月,火,水,木,金,土';
  @override
  String monthDay(int m, int d) => '$m月$d日';
  @override
  String get monthsShort => '1月,2月,3月,4月,5月,6月,7月,8月,9月,10月,11月,12月';
  @override
  String monthDayWeekday(int m, int d, String w) => '$m月$d日($w)';
  @override
  String yearMonth(int y, int m) => '$y年$m月';
  @override
  String monthOnly(int m) => '$m月';
  @override
  String yearOnly(int y) => '$y年';
  @override
  String get weekShort => '週';
  @override
  String get yearShort => '年';
  @override
  String lastDays(int n) => '直近 $n 日';
  @override
  String get navHome => 'ホーム';
  @override
  String get navFlow => '明細';
  @override
  String get navReport => 'レポート';
  @override
  String get navSettings => '設定';
  @override
  String get photosUnavailable => 'この端末では画像機能を使用できません';
  @override
  String get cameraDenied => 'カメラを開けません。権限を確認してください。';
  @override
  String get galleryDenied => 'アルバムを開けません。権限を確認してください。';
  @override
  String get trendNeedsTwoDays => '推移を表示するには2日以上の記録が必要です';
  @override
  String logoLabel(String name) => '$name ロゴ';
  @override
  String get loading => '読み込み中…';
  @override
  String welcome(String name) => '$name へようこそ';
  @override
  String get readBelowFirst => 'はじめる前に以下をお読みください';
  @override
  String get mitNotice => '本ソフトウェアは MIT ライセンスで公開されています。全文は「設定 › アプリについて › ライセンス」をご覧ください。';
  @override
  String get disclaimer => '免責事項';
  @override
  String get agreeCheck => '上記の内容を読み、同意します';
  @override
  String get getStarted => 'はじめる';
  @override
  String get license => 'ライセンス';
  @override
  String get mitSummaryTitle => 'MIT ライセンス（要約）';
  @override
  String get mitSummary => '本ソフトウェアは無料で使用、複製、改変、結合、公開、再許諾、販売できます。条件は、すべての複製または重要な部分に上記の著作権表示と許諾表示を含めることだけです。本ソフトウェアは現状のまま提供され、いかなる保証もなく、作者はいかなる損害にも責任を負いません。この要約は理解のためのもので、法的効力は英語の全文に従います。';
  @override
  String get thirdPartyLicenses => 'オープンソースライセンス';
  @override
  String get about => 'アプリについて';
  @override
  String aboutApp(String name) => '$name について';
  @override
  String get disclaimerTitle => 'ご利用前にお読みください';
  @override
  String get disc1Title => '参考情報であり、専門的な助言ではありません';
  @override
  String get disc1Body => '本アプリは個人の記録と統計を参考として提供するもので、医療・栄養・フィットネス・財務・投資・法律に関する助言ではありません。';
  @override
  String get disc2Title => '健康に関する数値は正確でない場合があります';
  @override
  String get disc2Body => 'カロリーやたんぱく質などの数値は、主にご自身で入力・推定したもので、実際とは異なる場合があります。健康上の不安や特別な食事・運動の必要がある場合は、医師や栄養士などの専門家にご相談ください。';
  @override
  String get disc3Title => '金額はあなたの入力に基づきます';
  @override
  String get disc3Body => '収支・予算・統計は入力したデータから計算され、銀行や金融機関の取引記録を表すものではありません。';
  @override
  String get disc4Title => 'データはご自身でバックアップしてください';
  @override
  String get disc4Body => 'データは端末に保存されます。アンインストール、アプリデータの消去、機種変更や紛失によりデータが失われることがあります。「設定 › バックアップ・インポート・エクスポート」から定期的にバックアップしてください。';
  @override
  String get disc5Title => '一切の保証はありません';
  @override
  String get disc5Body => '本ソフトウェアは MIT ライセンスに基づき「現状のまま」提供され、明示・黙示を問わず一切の保証はありません。法律で認められる範囲で、開発者は本アプリの使用または使用不能により生じたいかなる損失にも責任を負いません。';
  @override
  String get theme => 'テーマ';
  @override
  String get language => '言語';
  @override
  String get themeSystemHint => 'PineCone ライト／ダークを自動で切り替え';
  @override
  String get themePineconeLight => 'PineCone ライト';
  @override
  String get themePineconeLightHint => 'クリーム · ハニー · 栗色';
  @override
  String get themePineconeDark => 'PineCone ダーク';
  @override
  String get themePineconeDarkHint => '夜の巣 · ハニー · 若葉色';
  @override
  String get themeMintLight => 'ミント ライト';
  @override
  String get themeMintLightHint => '従来のミント＋スカイブルー';
  @override
  String get themeMintDark => 'ミント ダーク';
  @override
  String get themeMintDarkHint => '従来の配色のダーク版';
  @override
  String get themeNote => '既定は「システム設定」で、ダークモードでは PineCone ダークに切り替わります。この設定はこの端末にのみ保存されます。';
  @override
  String get languageNote => '「システム設定」は端末の言語を使い、未対応の言語は英語で表示されます。作成済みのアカウント・タグ・テンプレート名は翻訳されません。';
  @override
  String recordedToast(String title, String summary) => '「$title」を記録：$summary';
  @override
  String get quickTitle => 'ひとこと記録';
  @override
  String get quickSubtitle => 'ひとこと入力で自動的に記録 · #タグ @場所';
  @override
  String get quickHint => '例：ラーメン 900 #昼食';
  @override
  String get quickExamples => 'ラーメン 900 #昼食|コーヒー 400 @スタバ #reducible|水 500ml|ランニング 40分|給料';
  @override
  String get quickSend => '記録する';
  @override
  String get recModeBasic => '詳細';
  @override
  String get quickEntryDesc => 'ひとことで記録、例：「ラーメン 900 #昼食 @駅前」';
  @override
  String get detailEntryDesc => 'テンキーでタグ・場所・カロリー・写真を入力';
  @override
  String get plusOpens => '＋を押したとき';
  @override
  String get plusOpensNote => '＋の長押しは常にクイック、フローの口座フィルターから開くと常に詳細です。';
  @override
  String get entryLast => '前回のモード';
  @override
  String get entryQuick => 'クイック（ひとこと）';
  @override
  String get entryDetail => '詳細';
  @override
  String get entryAsk => '毎回選ぶ';
  @override
  String get commonTags => 'よく使う';
  @override
  String get allTags => 'すべてのタグ';
  @override
  String get manageTags => 'タグを管理';
  @override
  String get commonPlaces => 'よく行く場所';
  @override
  String get savePlace => '場所を保存';
  @override
  String get placeIsSaved => '保存済みの場所';
  @override
  String placeSaved(String name) => '「$name」を保存しました。次に選ぶと今のタグも入ります';
  @override
  String get addPlace => '場所を追加';
  @override
  String get editPlace => '場所を編集';
  @override
  String get placesNote => '場所欄には保存した場所（★）が先に出て、選ぶと既定のタグも入ります。ハンドルをドラッグして並べ替えます。';
  @override
  String get noPlaces => '保存した場所はまだありません。場所欄の ☆ か、下のよく出てくる場所から追加できます。';
  @override
  String placeDeleted(String name) => '「$name」を保存から外しました（記録はそのまま）';
  @override
  String get placesFromRecords => '記録によく出てくる場所';
  @override
  String timesUsed(int n) => '$n 回使用';
  @override
  String get placeDefaultTags => '既定のタグ（この場所を選ぶと自動で追加）';
  @override
  String placeExists(String name) => '「$name」はすでに保存されています';
  @override
  String get recModeQuick => 'クイック';
  @override
  String get quickPreview => '記録される内容';
  @override
  String get quickPreviewNone => 'まだ読み取れません。「品名 金額 #タグ」の形で入力してください';
  @override
  String quickPreviewEditor(String title) => '「$title」に数字がないため、送信すると詳細編集を開きます';
  @override
  String get quickTryExamples => '例をタップして試す';
  @override
  String get todayRecords => '今日の明細';
  @override
  String get allRecords => 'すべての明細 ›';
  @override
  String get todayEmpty => '今日はまだ記録がありません。\n下の ＋ を押すか、上に「ラーメン 900」と入力すると\nお金・カロリー・たんぱく質をまとめて記録します。';
  @override
  String get allSectionsHidden => 'すべてのセクションが非表示です';
  @override
  String get editHomeSections => 'ホームのセクションを編集';
  @override
  String monthExpenseTitle(String unit) => '今月の支出（$unit）';
  @override
  String get monthIncome => '今月の収入';
  @override
  String get budgetLeft => '予算残り';
  @override
  String get monthBalance => '今月の残高';
  @override
  String reducibleHint(String amount, String unit) => '📉 うち「減らせる」$amount $unit が最も節約しやすい部分です';
  @override
  String monthBudget(String amount) => '月予算 $amount';
  @override
  String usedPercent(int p) => '$p% 使用';
  @override
  String get lifeAccountsToday => '今日の生活アカウント';
  @override
  String get tapRingForDetail => 'リングをタップして詳細';
  @override
  String kcalNetLine(String net, String inflow, String outflow, String base) => '純カロリー $net kcal（摂取 $inflow − 運動 $outflow − 基礎代謝 $base）';
  @override
  String get periodOverview => '収支の概要';
  @override
  String incomeAmount(String n) => '収入 $n';
  @override
  String expenseAmount(String n) => '支出 $n';
  @override
  String get bodyStatus => '体の状態';
  @override
  String get snapshotNoSum => 'スナップショット（累計なし）';
  @override
  String get enterNumber => '数値を入力してください';
  @override
  String metricRecorded(String name, String value, String unit) => '$name $value $unit を記録しました';
  @override
  String get update => '更新';
  @override
  String get record => '記録';
  @override
  String get secHero => '今月の収支';
  @override
  String get secHeroHint => '今月の支出・収入・予算残り';
  @override
  String get secRings => '今日の生活アカウント';
  @override
  String get secRingsHint => 'カロリー・水分・運動などの進捗リング';
  @override
  String get secPeriod => '収支の概要';
  @override
  String get secPeriodHint => '今日／今週／今月／今年';
  @override
  String get secMetrics => '体の状態';
  @override
  String get secMetricsHint => '体重や気分などのスナップショット';
  @override
  String get secToday => '今日の明細';
  @override
  String get secTodayHint => '今日の記録';
  @override
  String get flowTitle => '明細';
  @override
  String flowMonthSummary(int n, String expense) => '今月 $n 件 · 支出 $expense';
  @override
  String get noMatchThisMonth => '今月は該当する記録がありません';
  @override
  String inShort(String n) => '収 $n';
  @override
  String outShort(String n) => '支 $n';
  @override
  String get timelineLeft => '← 収入・流入';
  @override
  String get timelineRight => '支出・流出 →';
  @override
  String get noRecordsThisDay => 'この日の記録はありません';
  @override
  String get modeList => 'リスト';
  @override
  String get modeTimeline => 'タイムライン';
  @override
  String get modeCalendar => 'カレンダー';
  @override
  String get pickMonth => '年月を選択';
  @override
  String get backToThisMonth => '今月に戻る';
  @override
  String get prevYear => '前の年';
  @override
  String get nextYear => '次の年';
  @override
  String get prevMonth => '前の月';
  @override
  String get prevPeriod => '前へ';
  @override
  String get nextPeriod => '次へ';
  @override
  String get pickPeriod => '日付を選ぶ';
  @override
  String get rangeDay => '日';
  @override
  String get rangeWeek => '週';
  @override
  String get rangeMonth => '月';
  @override
  String get rangeYear => '年';
  @override
  String get noMatchInRange => 'この期間に該当する記録はありません';
  @override
  String flowRangeSummary(int n, String expense) => '$n 件 · 支出 $expense';
  @override
  String todayValue(String v) => '今日 $v';
  @override
  String get nextMonth => '次の月';
  @override
  String accountThisMonth(String name, String tag) => '$name（今月$tag）';
  @override
  String get recordTitle => '記録する';
  @override
  String get templates => 'テンプレート';
  @override
  String get pickTemplateOrTab => 'テンプレートを選ぶか、支出・収入などのタブに切り替えてください';
  @override
  String get enterAmountFirst => '先に金額または数量を入力してください';
  @override
  String get enterAmountBeforeTemplate => '数量を入力してからテンプレートとして保存してください';
  @override
  String savedAsTemplate(String name) => 'テンプレート「$name」として保存しました';
  @override
  String tagDeletedOldKept(String name) => 'タグ「$name」を削除しました（既存の記録には影響しません）';
  @override
  String get discardTitle => 'この記録を破棄しますか？';
  @override
  String get discardBody => '入力した金額・タグ・画像・メモは保存されません。';
  @override
  String get keepEditing => '編集を続ける';
  @override
  String get discard => '破棄';
  @override
  String get multiLines => '複数';
  @override
  String backfillDay(String day) => '📅 さかのぼり記録：$day';
  @override
  String get pickTags => 'タグを選択（複数可）';
  @override
  String get pickItem => '記録する項目を選択';
  @override
  String get needPlaceholder => '必要／不要／減らせる';
  @override
  String alsoRecord(String name) => '$nameも記録';
  @override
  String get photoPlaceholderCamera => '撮影またはアルバムから選択';
  @override
  String get photoPlaceholderFile => 'ファイルから画像を選択';
  @override
  String get noteHint => '品名・説明（タイトルにもなります）';
  @override
  String get saveAsTemplate => 'テンプレートとして保存';
  @override
  String get noTemplatesYet => 'テンプレートはまだありません。記録時に「テンプレートとして保存」を押すとここに表示されます。';
  @override
  String get tapToRecord => 'タップしてすぐ記録';
  @override
  String tapToRecordOn(String day) => 'タップして $day に記録';
  @override
  String get numberPad => 'テンキー';
  @override
  String get doneManaging => '管理を終了';
  @override
  String get manage => '管理';
  @override
  String get recordItems => '記録項目';
  @override
  String inputOf(String label, String unit) => '入力：$label（$unit）';
  @override
  String get inputAmount => '入力：金額';
  @override
  String get collapse => '閉じる';
  @override
  String get recentlyUsed => '最近使用';
  @override
  String get noTagsInTab => 'このタブで使ったタグはまだありません';
  @override
  String get newTagHint => '例：「🍣 寿司」';
  @override
  String get newTag => '＋ 新しいタグ';
  @override
  String get needEssentialDesc => '家賃・食事・交通などの生活必需';
  @override
  String get needOptionalDesc => '娯楽・おやつ・衝動買いなど、なくても困らないもの';
  @override
  String get needReducibleDesc => '必要だが減らせるもの（外食を自炊にするなど）';
  @override
  String get saveCheck => '✓ 保存';
  @override
  String get needOneLine => '数量が 0 より大きい行が 1 つ以上必要です';
  @override
  String savedToast(String title) => '「$title」を保存しました';
  @override
  String get editRecord => '記録を編集';
  @override
  String get multiLineRecord => '複数行の記録';
  @override
  String get event => '出来事';
  @override
  String get eventHint => '例：昼食のラーメン、ジム';
  @override
  String get linesHint => '明細行（影響する資源ごとに1行；＋流入、−流出）';
  @override
  String get moreFields => 'その他の項目';
  @override
  String get amountHint => '数量';
  @override
  String get categoryHint => '分類';
  @override
  String get addLine => '行を追加';
  @override
  String get saveAsTemplateLong => 'テンプレートとして保存（次回はワンタップ）';
  @override
  String get reportTitle => 'レポート';
  @override
  String totalAndDaily(String total, String daily, String unit) => '合計 $total · 1日平均 $daily $unit';
  @override
  String dashedDailyGoal(String n) => '点線：1日の目標 $n';
  @override
  String dashedBudgetDaily(String n) => '点線：月予算の1日平均 $n';
  @override
  String latestValue(String n, String unit) => '最新 $n $unit';
  @override
  String get pieExpense => '支出';
  @override
  String get pieNeed => '支出の性質';
  @override
  String get piePlace => '支出の場所';
  @override
  String get monthByPlace => '今月の支出（場所別）';
  @override
  String get piePlaceNote => '記録時に入力した場所ごとの合計です。「場所」欄かクイック入力の @場所 で入力します。';
  @override
  String get placeOut => '場所';
  @override
  String get placeIn => '入金元';
  @override
  String get placeAny => '場所・入金元';
  @override
  String get placeHintOut => '店名・場所（任意）';
  @override
  String get placeHintIn => '会社・支払元（任意）';
  @override
  String get placeUnset => '場所なし';
  @override
  String get pieKcal => 'カロリー摂取';
  @override
  String get pieExercise => '運動時間';
  @override
  String get monthByNeed => '今月の支出（性質別）';
  @override
  String get monthByTag => '今月（タグ別）';
  @override
  String get noDataThisMonth => '今月のデータはまだありません';
  @override
  String thisMonthOf(String name) => '今月の$name';
  @override
  String get pieNeedNote => 'スライスや凡例をタップすると強調表示されます。「減らせる」が最も節約しやすい部分です。';
  @override
  String get pieTagNote => 'スライスや凡例をタップすると強調表示されます。複数のタグがある記録はそれぞれに計上されるため、合計が 100% を超えることがあります。';
  @override
  String get relationGraph => '生活の関連図';
  @override
  String get graphNote => '内側がアカウント、外側がタグです。線が太いほど同じ記録によく一緒に出てきます。ノードをタップすると関連を表示します。';
  @override
  String get graphEmpty => '記録にタグを付けると、ここに関連が表示されます';
  @override
  String nodeCount(String label, int n) => '$label・$n 件';
  @override
  String get noTagTogether => 'まだタグと一緒に使われていません';
  @override
  String mostWith(String list) => 'よく一緒に出てくる：$list';
  @override
  String get exerciseVsNot => '運動した日 vs しなかった日';
  @override
  String get dailyAverage => '1日平均';
  @override
  String exerciseDays(int n) => '運動した日（$n）';
  @override
  String noExerciseDays(int n) => '運動なし（$n）';
  @override
  String get crossAccountNote => '1つの記録で複数の資源を記録しているからこそできる比較です。';
  @override
  String get untagged => 'タグなし';
  @override
  String get unset => '未設定';
  @override
  String get other => 'その他';
  @override
  String goalOver(String n) => '$n 超過';
  @override
  String goalLeft(String n) => '残り $n';
  @override
  String get goalDone => '達成 ✓';
  @override
  String goalShort(String n) => 'あと $n';
  @override
  String get noGoal => '目標なし';
  @override
  String goalSummary(String period, String measure, String kind, String value, String unit) => '$period$measure$kind $value $unit';
  @override
  String get perMonth => '毎月';
  @override
  String get perDay => '毎日';
  @override
  String get goalMax => '上限';
  @override
  String get goalMin => '最低';
  @override
  String get settingsTitle => '設定';
  @override
  String get secOperation => '操作';
  @override
  String get secRecords => '記録';
  @override
  String get secData => 'データ';
  @override
  String get secAbout => 'アプリについて';
  @override
  String get oneHand => '片手モード';
  @override
  String get onLeft => 'オン・左手';
  @override
  String get onRight => 'オン・右手';
  @override
  String get off => 'オフ';
  @override
  String get homeSectionsTitle => 'ホームのセクション';
  @override
  String shownOf(int a, int b) => '$a／$b 表示';
  @override
  String get accountsAndGoals => 'アカウントと目標';
  @override
  String get bodyMetrics => '体の指標';
  @override
  String get commonTemplates => 'よく使うテンプレート';
  @override
  String get backupImportExport => 'バックアップ・インポート・エクスポート';
  @override
  String get oneHandSubtitle => '記録のタブと入力欄を親指の近くに、テンキーを利き手側に、＋ ボタンを隅に移動します';
  @override
  String get dominantHand => '利き手';
  @override
  String get leftHand => '左手';
  @override
  String get rightHand => '右手';
  @override
  String get swipeNote => '👆 左右にスワイプして、ホーム／レポートのページ、明細の月、記録のタブを切り替えます。この設定はこの端末にのみ保存されます。';
  @override
  String get resetDefault => 'リセット';
  @override
  String get homeSectionsNote => '右のハンドルをドラッグして並べ替え、スイッチで表示を切り替えます。この設定はこの端末にのみ保存されます。';
  @override
  String get recordDefaults => '記録の初期値';
  @override
  String get recordDefaultsNote => '＋ で記録するときに各タブへ最初から入る項目です。明細をアカウントで絞り込んだ状態で ＋ を押すと、そのアカウントのタブが開きます。';
  @override
  String get startTab => '開いたときのタブ';
  @override
  String get firstTab => '最初のタブ';
  @override
  String get perTabDefaults => 'タブごとの初期値';
  @override
  String get defaultItem => '既定の記録項目';
  @override
  String get lastUsedItem => '前回と同じ項目';
  @override
  String get defaultTags => '既定のタグ';
  @override
  String get defaultTagsNote => 'このタブを開くと自動で選択され、記録前に変更できます。';
  @override
  String get defaultNeed => '既定の性質';
  @override
  String get noneOption => '指定なし';
  @override
  String get extraFields => '追加の項目';
  @override
  String get extraFieldsNote => 'オフにした項目は記録画面に表示されません（例：支出のたんぱく質）。';
  @override
  String get clearTabDefaults => 'このタブの初期値をクリア';
  @override
  String tagsN(int n) => 'タグ $n 件';
  @override
  String hiddenFieldsN(int n) => '$n 項目を非表示';
  @override
  String get grpFood => '食';
  @override
  String get grpClothing => '衣';
  @override
  String get grpHousing => '住';
  @override
  String get grpTransport => '交通';
  @override
  String get grpEducation => '教育';
  @override
  String get grpFun => '娯楽';
  @override
  String get grpMedical => '医療';
  @override
  String get grpOther => 'その他';
  @override
  String get tagGroceries => '食材';
  @override
  String get tagDelivery => 'デリバリー';
  @override
  String get tagClothes => '衣類';
  @override
  String get tagShoes => '靴';
  @override
  String get tagAccessories => '小物';
  @override
  String get tagBeauty => 'コスメ';
  @override
  String get tagHaircut => '美容院';
  @override
  String get tagLaundry => 'クリーニング';
  @override
  String get tagRent => '家賃';
  @override
  String get tagUtilities => '光熱費';
  @override
  String get tagInternet => '通信費';
  @override
  String get tagFurniture => '家具・家電';
  @override
  String get tagMgmtFee => '管理費';
  @override
  String get tagRepair => '修繕';
  @override
  String get tagTransit => '公共交通';
  @override
  String get tagTaxi => 'タクシー';
  @override
  String get tagFuel => 'ガソリン';
  @override
  String get tagParking => '駐車場';
  @override
  String get tagCarCare => '車の整備';
  @override
  String get tagTrain => '電車・新幹線';
  @override
  String get tagFlight => '航空券';
  @override
  String get tagTuition => '学費';
  @override
  String get tagBooks => '書籍';
  @override
  String get tagCourses => '講座';
  @override
  String get tagStationery => '文房具';
  @override
  String get tagMovies => '映画';
  @override
  String get tagGames => 'ゲーム';
  @override
  String get tagTravel => '旅行';
  @override
  String get tagFitness => 'フィットネス';
  @override
  String get tagHobby => '趣味';
  @override
  String get tagClinic => '診察';
  @override
  String get tagMedicine => '薬';
  @override
  String get tagDental => '歯科';
  @override
  String get tagInsurance => '保険';
  @override
  String get tagPets => 'ペット';
  @override
  String get tagDonation => '寄付';
  @override
  String get tagFees => '手数料';
  @override
  String get tagMisc => '雑費';
  @override
  String get selectedLabel => '選択中';
  @override
  String get openSourceTitle => '使用しているオープンソース';
  @override
  String get openSourceNote => '間接的な依存パッケージを含む各ライセンスの全文は、下の「オープンソースライセンス」をご覧ください。';
  @override
  String get searchOrAddTag => 'タグを検索または追加';
  @override
  String addTagNamed(String name) => '「$name」を追加';
  @override
  String get addSuggestedTags => 'おすすめのタグを追加';
  @override
  String addedSuggestedTags(int n) => 'タグを $n 件追加しました';
  @override
  String get noNewSuggestedTags => 'おすすめのタグはすべて追加済みです';
  @override
  String autoFilledFrom(String name) => '「$name」のカロリーとたんぱく質を入力しました';
  @override
  String get chooseIcon => 'アイコンを選択';
  @override
  String get noIcon => 'アイコンなし';
  @override
  String get tapIconToChange => 'アイコンをタップして変更';
  @override
  String get iconCatFood => '食事';
  @override
  String get iconCatDrink => '飲み物';
  @override
  String get iconCatSnack => 'おやつ・果物';
  @override
  String get iconCatTransport => '交通';
  @override
  String get iconCatShopping => '買い物';
  @override
  String get iconCatHome => '住まい';
  @override
  String get iconCatFun => '娯楽';
  @override
  String get iconCatHealth => '健康';
  @override
  String get iconCatSport => 'スポーツ';
  @override
  String get iconCatMoney => 'お金';
  @override
  String get iconCatPeople => '人・交際';
  @override
  String get iconCatOther => 'その他';
  @override
  String get reportLayout => 'レポートのセクション';
  @override
  String get reportLayoutNote => '右のハンドルで並べ替え、スイッチで表示を切り替えます。グラフの種類を選べるセクションもあります。この端末にのみ保存されます。';
  @override
  String get rsPie => '今月の内訳';
  @override
  String get rsPieHint => '支出・性質・カロリー・運動をタグ別に';
  @override
  String get rsCross => '運動日の比較';
  @override
  String get rsCrossHint => '運動した日としなかった日の平均';
  @override
  String get rsGraph => '生活の関連図';
  @override
  String get rsGraphHint => 'アカウントとタグの関連';
  @override
  String get rsAccounts => 'アカウント別の日次';
  @override
  String get rsAccountsHint => 'アカウントごとの日別の値と目標';
  @override
  String get rsMetrics => '体の指標の推移';
  @override
  String get rsMetricsHint => '体重や気分などの変化';
  @override
  String get chartType => 'グラフ';
  @override
  String get chartDonut => 'ドーナツ';
  @override
  String get chartRank => 'ランキング';
  @override
  String get chartBar => '棒';
  @override
  String get chartLine => '折れ線';
  @override
  String get noReportSections => 'すべてのセクションが非表示です';
  @override
  String get addAccount => 'アカウントを追加';
  @override
  String get accountsNote => '資源ごとに1つのアカウントです。追加したアカウントは「記録する › 健康 › 項目」に表示されます。';
  @override
  String get basicInfo => '基本情報';
  @override
  String get icon => 'アイコン';
  @override
  String get name => '名前';
  @override
  String get unit => '単位';
  @override
  String get inflowName => '流入の呼び方';
  @override
  String get outflowName => '流出の呼び方';
  @override
  String get quickDefaultDir => 'ひとこと記録の既定の方向';
  @override
  String get inPlus => '流入 +';
  @override
  String get outMinus => '流出 −';
  @override
  String get dailyBase => '1日の基礎流出';
  @override
  String get dailyBaseNote => '1日の基礎流出は基礎代謝に使われ、純カロリーに含まれます。';
  @override
  String get goal => '目標';
  @override
  String get whichNumber => '対象の数値';
  @override
  String get goalType => '種類';
  @override
  String get goalValue => '値（0 は設定なし）';
  @override
  String get period => '期間';
  @override
  String currentGoal(String s) => '現在：$s';
  @override
  String deleteAccountQ(String name) => 'アカウント「$name」を削除しますか？';
  @override
  String get deleteAccountBody => '記録済みの行は残りますが、このアカウントは表示されなくなります。';
  @override
  String get deleteThisAccount => 'このアカウントを削除';
  @override
  String get addMetric => '指標を追加';
  @override
  String get metricsNote => '1日1件で累計しないスナップショット型のデータです（体重、血圧、気分など）。評価を 5 にすると絵文字ボタンが表示されます。';
  @override
  String get scale => '評価';
  @override
  String get tagsNote => 'タグは記録のタブごとにまとめられます。タグを削除しても既存の記録には影響しません。';
  @override
  String tabTags(String name) => '$nameのタグ';
  @override
  String get newTagFieldHint => '新しいタグ（例：「🍣 寿司」）';
  @override
  String tagDeleted(String name) => 'タグ「$name」を削除しました';
  @override
  String get templatesNote => '記録時に「テンプレートとして保存」で追加し、テンプレートタブでタップすると記録できます。';
  @override
  String templateDeleted(String name) => 'テンプレート「$name」を削除しました';
  @override
  String get exportCsv => 'CSV をエクスポート';
  @override
  String exportedTo(String path) => '$path にエクスポートしました';
  @override
  String exportSubject(String app, String name) => '$app エクスポート $name';
  @override
  String get exportFallbackClipboard => 'ファイルを保存できなかったため、CSV をクリップボードにコピーしました';
  @override
  String get cannotOpenFile => 'ファイルを開けません';
  @override
  String get pasteCsv => 'CSV を貼り付け';
  @override
  String get pasteCsvHint => 'Excel や他のアプリからコピーした CSV';
  @override
  String get pastedContent => '貼り付けた内容';
  @override
  String get notUtf8 => 'ファイルが UTF-8 ではありません。Excel で開いて「CSV UTF-8」で保存してからインポートしてください。';
  @override
  String get noDataRows => 'データ行が見つかりません';
  @override
  String get dataNote => '📱 データはこの端末に保存されます。CSV は Excel や Google スプレッドシートで開けます。画像は含まれません。';
  @override
  String get chooseSaveLocation => '保存先を選択';
  @override
  String get shareToSave => '共有メニューでファイルやクラウドに保存、または送信';
  @override
  String get importCsvFile => 'CSV ファイルをインポート';
  @override
  String importCsvFileSub(String app) => '$app でエクスポートしたファイル、または他の家計簿アプリの CSV';
  @override
  String get pasteCsvImport => 'CSV テキストを貼り付けてインポート';
  @override
  String get excelNote => '他のアプリが Excel（.xls／.xlsx）で書き出す場合は、Excel で開いて「CSV UTF-8（コンマ区切り）」で保存してからインポートしてください。';
  @override
  String get fullBackup => '完全バックアップ（JSON、設定を含む）';
  @override
  String get copyFullBackup => '完全バックアップをコピー';
  @override
  String get copyFullBackupSub => 'アカウント・タグ・テンプレートなどの設定を含み、Web 版と互換';
  @override
  String copiedKb(String kb) => 'クリップボードにコピーしました（$kb KB）';
  @override
  String get restoreBackup => '完全バックアップから復元';
  @override
  String get restoreBackupSub => '現在のデータをすべて上書きします';
  @override
  String get restoreBackupHint => '以前コピーした JSON を貼り付けてください（現在のデータを上書きします）';
  @override
  String get restoreDone => '復元しました';
  @override
  String get badFormat => '形式が正しくありません';
  @override
  String get clearAllQ => 'すべてのデータを消去しますか？';
  @override
  String get clearAllBody => 'すべての記録と設定が初期状態に戻り、元に戻せません。先にバックアップしてください。';
  @override
  String get cleared => '消去しました';
  @override
  String get clearAll => 'すべてのデータを消去';
  @override
  String importedSummary(int added) => '$added 件をインポートしました';
  @override
  String get importKbfFile => '随手記バックアップを読み込む (.kbf)';
  @override
  String get importKbfFileSub => '随手記のローカルバックアップ .kbf。VIP 不要、この端末内だけで処理';
  @override
  String get kbfReading => 'バックアップを読み込み中…（大きいバックアップは少し時間がかかります）';
  @override
  String get kbfTooLarge => '帳簿データが 512 MB を超えるため端末では読み込めません。パソコンで tool/kbf2csv.py を使って CSV に変換してください';
  @override
  String get kbfNotKbf => '随手記のローカルバックアップ（.kbf）ではありません';
  @override
  String get kbfUnreadable => 'このバックアップを読み込めません。新しい形式の可能性があります。ご報告ください';
  @override
  String kbfFormat(String book, int n) => '随手記の帳簿「$book」、$n 件の取引';
  @override
  String get kbfKeepZero => '0 円の記録を残す';
  @override
  String get kbfKeepZeroSub => '例：ごちそうになった食事を食事記録として';
  @override
  String get kbfMembers => 'メンバーをタグに';
  @override
  String get kbfAccountMode => '随手記の口座（現金、カード…）';
  @override
  String get kbfAccountNone => '残さない';
  @override
  String get kbfAccountTag => 'タグに';
  @override
  String get kbfAccountTitle => 'タイトルに';
  @override
  String get kbfRulesNote => '支出・収入はお金に、分類はタグに、項目「必要／任意／削減可能」は性質に、店舗は場所になります。振替と残高変更は読み込みません。同じバックアップを再度読み込んでも重複しません。';
  @override
  String kbfForeignNote(String base, String list) => '外貨はバックアップの為替レートで $base に換算：$list 件';
  @override
  String get kbfPhotos => '写真も読み込む';
  @override
  String kbfPhotosSub(int n, String size, int cloud) => 'バックアップ内の写真 $n 枚（約 $size）。記録の後に分けて保存します。ほかに $cloud 件は随手記のクラウドのみ';
  @override
  String kbfPhotosNone(int cloud) => 'このバックアップに写真はありません。$cloud 件は随手記のクラウドのみ';
  @override
  String kbfPhotosProgress(int done, int total) => '写真を読み込み中 $done / $total';
  @override
  String get kbfStop => '中止（読み込み済みは残す）';
  @override
  String kbfDeletedNote(int n) => '削除済みの $n 件は読み込みません';
  @override
  String get kbfSkipTransfer => '振替';
  @override
  String get kbfSkipBalance => '残高変更';
  @override
  String get kbfSkipZero => '金額 0';
  @override
  String kbfSkipNoRate(String cur) => '$cur のレートなし';
  @override
  String importedSnaps(int n) => '、スナップショット $n 件';
  @override
  String importedPhotos(int n) => '、写真 $n 枚';
  @override
  String importedDup(int n) => '、重複 $n 件をスキップ';
  @override
  String importedFailed(int n) => '、$n 行はインポートできませんでした';
  @override
  String get importCsv => 'CSV をインポート';
  @override
  String nativeFormat(String app, int n) => '$app 形式、$n 行';
  @override
  String otherFormat(int n) => '他のアプリの形式、$n 行。列の対応を確認してください。金額は「お金」アカウントに記録されます。';
  @override
  String get columnMapping => '列の対応';
  @override
  String get redetect => '再検出';
  @override
  String get notUsed => '使用しない';
  @override
  String exampleValue(String v) => '（例：$v）';
  @override
  String get mappingNote => '種類の列：「収入」を含むと収入、「支出」を含むと支出になります。この列がない場合、負の数は支出、正の数は収入です。項目の列の「essential / optional / reducible」は性質になります。';
  @override
  String get options => 'オプション';
  @override
  String get skipTransfers => '振替と残高調整をスキップ';
  @override
  String get categoriesAsTags => '分類・サブ分類をタグにする';
  @override
  String get skipDuplicates => '重複した記録をスキップ';
  @override
  String get skipDuplicatesSub => '同じ分・タイトル・金額は重複とみなします';
  @override
  String get preview => 'プレビュー';
  @override
  String canImport(int n) => '$n 件インポート可能';
  @override
  String get mapDateAmountFirst => '先に「日付」と「金額」の列を対応させてください';
  @override
  String cannotImportList(String list) => 'インポートできません：$list';
  @override
  String reasonRows(String reason, int n) => '$reason $n 行';
  @override
  String willAddAccounts(String list) => '追加されるアカウント：$list';
  @override
  String get nothingToImport => 'インポートできる記録はありません';
  @override
  String moreRecords(int n) => '…ほか $n 件';
  @override
  String importN(int n) => '$n 件をインポート';
  @override
  String get fieldDate => '日付';
  @override
  String get fieldTime => '時刻';
  @override
  String get fieldType => '収支の種類';
  @override
  String get fieldAmount => '金額';
  @override
  String get fieldCategory => '分類';
  @override
  String get fieldSubcategory => 'サブ分類';
  @override
  String get fieldNote => 'メモ／名前';
  @override
  String get fieldProject => '項目（必要／不要／減らせる）';
  @override
  String get fieldMerchant => '店舗・場所';
  @override
  String get fieldAccount => '支払いアカウント';
  @override
  String get skipReasonBadDateQty => '日付または数量を読み取れません';
  @override
  String get skipReasonTransfer => '振替または残高調整';
  @override
  String get skipReasonBadDateAmount => '日付または金額を読み取れません';
  @override
  String get importedTitle => 'インポート';
  @override
  String get needEssential => '必要';
  @override
  String get needOptional => '不要';
  @override
  String get needReducible => '減らせる';
  @override
  String get tabOut => '支出';
  @override
  String get tabIn => '収入';
  @override
  String get tabFood => '食事';
  @override
  String get tabSport => '運動';
  @override
  String get tabHealth => '健康';
  @override
  String get xKcal => 'カロリー';
  @override
  String get xProtein => 'たんぱく質';
  @override
  String get xSpend => '費用';
  @override
  String get xWater => '水分';
  @override
  String get xBurned => '消費';
  @override
  String get dMoney => 'お金';
  @override
  String get dMoneyUnit => '円';
  @override
  String get dKcal => 'カロリー';
  @override
  String get dProtein => 'たんぱく質';
  @override
  String get dWater => '水分';
  @override
  String get dExercise => '運動';
  @override
  String get dSleep => '睡眠';
  @override
  String get dMinUnit => '分';
  @override
  String get dHourUnit => '時間';
  @override
  String get dIntake => '摂取';
  @override
  String get dBurn => '消費';
  @override
  String get dDrink => '飲む';
  @override
  String get dWeight => '体重';
  @override
  String get dMood => '気分';
  @override
  String get dNewAccount => '新しいアカウント';
  @override
  String get dNewMetric => '新しい指標';
  @override
  String get dTimesUnit => '回';
  @override
  String get tplBeefNoodles => '牛肉麺';
  @override
  String get tplBreakfast => 'コンビニ朝食';
  @override
  String get tplWater => '水 500';
  @override
  String get tplGym => 'ジム1時間';
  @override
  String get tplJog => 'ジョギング30分';
  @override
  String get tplSleep => '睡眠7時間';
  @override
  String get tplSalary => '給料';
  @override
  String get tagDining => '食費';
  @override
  String get tagTransport => '交通';
  @override
  String get tagShopping => '買い物';
  @override
  String get tagDaily => '日用品';
  @override
  String get tagHome => '住まい';
  @override
  String get tagFun => '娯楽';
  @override
  String get tagMedical => '医療';
  @override
  String get tagLearning => '学習';
  @override
  String get tagSocial => '交際';
  @override
  String get tagSubscription => 'サブスク';
  @override
  String get tagSalary => '給与';
  @override
  String get tagBonus => 'ボーナス';
  @override
  String get tagInvest => '投資';
  @override
  String get tagSideJob => '副業';
  @override
  String get tagRefund => '返金';
  @override
  String get tagGift => 'お祝い';
  @override
  String get tagBreakfast => '朝食';
  @override
  String get tagLunch => '昼食';
  @override
  String get tagDinner => '夕食';
  @override
  String get tagSnack => 'おやつ';
  @override
  String get tagDrink => '飲み物';
  @override
  String get tagLateNight => '夜食';
  @override
  String get tagEatOut => '外食';
  @override
  String get tagCook => '自炊';
  @override
  String get tagRun => 'ランニング';
  @override
  String get tagWeights => '筋トレ';
  @override
  String get tagSwim => '水泳';
  @override
  String get tagCycle => 'サイクリング';
  @override
  String get tagYoga => 'ヨガ';
  @override
  String get tagWalk => 'ウォーキング';
  @override
  String get tagBall => '球技';
  @override
  String get tagWakeUp => '起床';
  @override
  String get tagBedtime => '就寝前';
  @override
  String get tagSupplement => 'サプリ';
  @override
  String get tagBackfill => '後から記録';
}
