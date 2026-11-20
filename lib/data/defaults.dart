import '../l10n/l10n.dart';
import '../models/models.dart';

/// 預設設定（依目前語言命名，或指定 [strings]）。每次呼叫都回傳新物件，避免共用可變狀態。
/// 各語言產生的標籤、範本順序相同，localize_builtins.dart 依位置對照。
LedgerSettings defaultSettings([S? strings]) {
  final t = strings ?? tr;
  List<TagDef> tags(List<List<String>> l) => l.map((e) => TagDef(e[0], e[1])).toList();
  List<TagDef> group(String g, List<List<String>> l) => l.map((e) => TagDef(e[0], e[1], g)).toList();
  LedgerLine ln(String acc, int dir, double amt, [String cat = '']) =>
      LedgerLine(acc: acc, dir: dir, amt: amt, cat: cat);

  return LedgerSettings(
    accounts: [
      Account(
          id: 'money', name: t.dMoney, unit: t.dMoneyUnit, icon: '💰', inLabel: t.income, outLabel: t.expense, defaultDir: -1,
          goal: Goal(measure: Measure.outflow, kind: GoalKind.max, value: 20000, period: Period.month)),
      Account(
          id: 'kcal', name: t.dKcal, unit: 'kcal', icon: '🔥', inLabel: t.dIntake, outLabel: t.dBurn, base: 1500,
          goal: Goal(measure: Measure.inflow, kind: GoalKind.max, value: 2000)),
      Account(
          id: 'protein', name: t.dProtein, unit: 'g', icon: '🥚', inLabel: t.dIntake, outLabel: '—',
          goal: Goal(measure: Measure.inflow, kind: GoalKind.min, value: 100)),
      Account(
          id: 'water', name: t.dWater, unit: 'ml', icon: '💧', inLabel: t.dDrink, outLabel: '—',
          goal: Goal(measure: Measure.inflow, kind: GoalKind.min, value: 2000)),
      Account(
          id: 'exercise', name: t.dExercise, unit: t.dMinUnit, icon: '🏃', inLabel: t.dExercise, outLabel: '—',
          goal: Goal(measure: Measure.inflow, kind: GoalKind.min, value: 30)),
      Account(
          id: 'sleep', name: t.dSleep, unit: t.dHourUnit, icon: '😴', inLabel: t.dSleep, outLabel: '—',
          goal: Goal(measure: Measure.inflow, kind: GoalKind.min, value: 7)),
    ],
    metrics: [
      Metric(id: 'weight', name: t.dWeight, unit: 'kg'),
      Metric(id: 'mood', name: t.dMood, scale: 5),
    ],
    templates: [
      Template(id: 't1', name: t.tplBeefNoodles, icon: '🍜', tab: 'out', tags: [t.tagDining, t.tagLunch], lines: [
        ln('money', -1, 150, t.tagDining), ln('kcal', 1, 650, t.tagDining), ln('protein', 1, 30, t.tagDining)]),
      Template(id: 't2', name: t.tplBreakfast, icon: '🥐', tab: 'out', tags: [t.tagDining, t.tagBreakfast], lines: [
        ln('money', -1, 79, t.tagDining), ln('kcal', 1, 450, t.tagDining), ln('protein', 1, 15, t.tagDining)]),
      Template(id: 't3', name: t.tplWater, icon: '💧', tab: 'health', lines: [ln('water', 1, 500)]),
      Template(id: 't4', name: t.tplGym, icon: '🏋️', tab: 'sport', tags: [t.tagWeights], lines: [
        ln('exercise', 1, 60, t.tagWeights), ln('kcal', -1, 400, t.tagWeights), ln('money', -1, 100, t.tagWeights)]),
      Template(id: 't5', name: t.tplJog, icon: '🏃', tab: 'sport', tags: [t.tagRun], lines: [
        ln('exercise', 1, 30, t.tagRun), ln('kcal', -1, 300, t.tagRun)]),
      Template(id: 't6', name: t.tplSleep, icon: '😴', tab: 'health', lines: [ln('sleep', 1, 7)]),
      Template(id: 't7', name: t.tplSalary, icon: '💼', tab: 'in', tags: [t.tagSalary], lines: [ln('money', 1, 40000, t.tagSalary)]),
    ],
    tags: {
      // 支出依食、衣、住、行、育、樂、醫、其他八大類分組；每組第一個是大類本身的標籤
      'out': [
        ...group('food', [
          [t.tagDining, '🍜'], [t.tagBreakfast, '🥐'], [t.tagLunch, '🍱'], [t.tagDinner, '🍲'], [t.tagDrink, '🧋'],
          [t.tagSnack, '🍰'], [t.tagLateNight, '🌙'], [t.tagGroceries, '🥬'], [t.tagDelivery, '🛵'],
        ]),
        ...group('clothing', [
          [t.tagShopping, '🛍️'], [t.tagClothes, '👕'], [t.tagShoes, '👟'], [t.tagAccessories, '👜'],
          [t.tagBeauty, '💄'], [t.tagHaircut, '💇'], [t.tagLaundry, '🧺'],
        ]),
        ...group('housing', [
          [t.tagHome, '🏠'], [t.tagRent, '🔑'], [t.tagUtilities, '💡'], [t.tagInternet, '📶'], [t.tagDaily, '🧻'],
          [t.tagFurniture, '🛋️'], [t.tagMgmtFee, '🏢'], [t.tagRepair, '🔧'],
        ]),
        ...group('transport', [
          [t.tagTransport, '🚇'], [t.tagTransit, '🚌'], [t.tagTaxi, '🚕'], [t.tagFuel, '⛽'], [t.tagParking, '🅿️'],
          [t.tagCarCare, '🛠️'], [t.tagTrain, '🚄'], [t.tagFlight, '✈️'],
        ]),
        ...group('education', [
          [t.tagLearning, '📚'], [t.tagTuition, '🎓'], [t.tagBooks, '📖'], [t.tagCourses, '🧑‍🏫'],
          [t.tagStationery, '✏️'], [t.tagSubscription, '📱'],
        ]),
        ...group('fun', [
          [t.tagFun, '🎮'], [t.tagMovies, '🎬'], [t.tagGames, '🕹️'], [t.tagTravel, '🏖️'], [t.tagFitness, '🏋️'],
          [t.tagHobby, '🎨'],
        ]),
        ...group('medical', [
          [t.tagMedical, '🏥'], [t.tagClinic, '🩺'], [t.tagMedicine, '💊'], [t.tagDental, '🦷'], [t.tagInsurance, '🛡️'],
          [t.tagSupplement, '🧴'],
        ]),
        ...group('other', [
          [t.tagSocial, '🎉'], [t.tagGift, '🧧'], [t.tagPets, '🐶'], [t.tagDonation, '🙏'], [t.tagFees, '🏦'],
          [t.tagMisc, '📌'],
        ]),
      ],
      'in': tags([[t.tagSalary, '💼'], [t.tagBonus, '🎁'], [t.tagInvest, '📈'], [t.tagSideJob, '🧑‍💻'], [t.tagRefund, '↩️'], [t.tagGift, '🧧']]),
      'food': tags([
        [t.tagBreakfast, '🥐'], [t.tagLunch, '🍱'], [t.tagDinner, '🍲'], [t.tagSnack, '🍰'],
        [t.tagDrink, '🧋'], [t.tagLateNight, '🌙'], [t.tagEatOut, '🍽️'], [t.tagCook, '🍳'],
      ]),
      'sport': tags([
        [t.tagRun, '🏃'], [t.tagWeights, '🏋️'], [t.tagSwim, '🏊'], [t.tagCycle, '🚴'],
        [t.tagYoga, '🧘'], [t.tagWalk, '🚶'], [t.tagBall, '⚽'],
      ]),
      'health': tags([[t.tagWakeUp, '🌅'], [t.tagBedtime, '🌙'], [t.tagSupplement, '💊'], [t.tagBackfill, '📝']]),
    },
  );
}
