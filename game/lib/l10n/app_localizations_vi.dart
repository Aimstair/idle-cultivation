// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class L10nVi extends L10n {
  L10nVi([String locale = 'vi']) : super(locale);

  @override
  String get lcTitle => 'Nhàn Tu Tiên';

  @override
  String get lcTagline => 'TRỞ LẠI ĐỈNH CAO';

  @override
  String get lcBanner => '聚气 · Tụ linh khí';

  @override
  String get lcStatusSave => 'Hồi tưởng đạo đồ…';

  @override
  String get lcStatusScene => 'Khai thông kinh mạch…';

  @override
  String get lcStatusScreen => 'Vận chuyển linh khí…';

  @override
  String get lcStatusSound => 'Lên dây cổ cầm…';

  @override
  String get lcStatusDone => 'Linh khí đã tụ';

  @override
  String get lcStatusSlow => 'Vẫn đang tụ khí… mạng chậm';

  @override
  String get lcStatusFailed => 'Không liên lạc được tông môn';

  @override
  String get lcRetry => 'Thử lại';

  @override
  String lcLoadingLabel(String pct) {
    return 'Đang tải, $pct phần trăm';
  }

  @override
  String get lcTipSeal => '诀';

  @override
  String get lcTip1 =>
      'Mỗi lần chạm là một giây đả tọa. Chạm nhiều, tu luyện nhanh hơn.';

  @override
  String get lcTip2 =>
      'Thắng 20 trận để quét sạch một khu. Quét sạch Khu 3 sẽ dụ thủ lĩnh xuất hiện.';

  @override
  String get lcTip3 =>
      'Thua trận đưa khu về 0/20. Rút lui thì giữ nguyên tiến độ.';

  @override
  String lcTip4(String h, String cave) {
    return 'Khi rời game, ngươi vẫn tu luyện thêm tối đa $h giờ ($cave giờ nếu có Tiên Phủ).';
  }

  @override
  String get lcTip5 =>
      'Đột phá thất bại cho Cảm ngộ, lần sau dễ thành công hơn.';

  @override
  String get lcTip6 =>
      'Nơi tu luyện tốt hơn nhân bội Linh khí. Hãy chọn trên bản đồ.';

  @override
  String get lcTip7 => 'Luyện thể rèn thân: mỗi trọng mới tăng Khí huyết.';

  @override
  String get lcTip8 =>
      'Đặt Lịch trình, tu sĩ của ngươi sẽ tự chiến đấu, luyện thể và nghỉ ngơi.';

  @override
  String get lcEnterGlyph => '入定';

  @override
  String get lcEnter => 'Chạm để vào';

  @override
  String get lcEnterLabel => 'Chạm để vào game';

  @override
  String lcVersion(String version) {
    return 'v$version';
  }

  @override
  String get lfBack => 'Quay lại';

  @override
  String get lfAdviceCeiling =>
      'Thời cơ tốt · ngươi đã ở đỉnh của phiên bản này';

  @override
  String get lfBackWorkers => 'Về Tạp dịch';

  @override
  String lfMinutes(String n) {
    return '$n phút';
  }

  @override
  String lfHoursMinutes(String h, String m) {
    return '${h}g ${m}p';
  }

  @override
  String lfHours(String n) {
    return '$n giờ';
  }

  @override
  String lfLv(String n) {
    return 'Lv $n';
  }

  @override
  String get lfWorkersTitle => 'Tạp dịch';

  @override
  String lfBusyCount(String busy, String total) {
    return '$busy / $total';
  }

  @override
  String get lfBusy => 'bận';

  @override
  String get lfOffline => 'Ngoại tuyến';

  @override
  String get lfCap => 'tối đa';

  @override
  String get lfLifeSkills => 'Kỹ năng sống';

  @override
  String get lfWorkersFooter =>
      'Tạp dịch làm việc dù ngươi đang làm gì. Chạm một kỹ năng để chọn điểm khai thác hoặc công thức.';

  @override
  String get lfImmortalCave => 'Tiên Phủ';

  @override
  String lfReachRealm(String realm) {
    return 'Đạt $realm';
  }

  @override
  String lfWorkerLockedLabel(String n, String realm) {
    return 'Tạp dịch $n: chưa mở, mở ở $realm';
  }

  @override
  String lfWorkerLockedCaveLabel(String n, String realm) {
    return 'Tạp dịch $n: chưa mở, mở ở $realm, hoặc sớm hơn với Tiên Phủ';
  }

  @override
  String lfWorkerN(String n) {
    return 'Tạp dịch $n';
  }

  @override
  String get lfWorker2Desc =>
      'Thêm một đôi tay cho điểm khai thác hoặc công thức';

  @override
  String get lfWorker3Desc =>
      'Thêm đôi tay thứ ba cho điểm khai thác hoặc công thức';

  @override
  String get lfWorker4Desc => 'Tiên Phủ thêm một tạp dịch ở mọi cảnh giới';

  @override
  String get lfOrImmortalCave => 'hoặc Tiên Phủ ›';

  @override
  String get lfWorkerIdleDesc => 'Rảnh · chọn điểm khai thác hoặc công thức';

  @override
  String get lfWorkerIdleOut => 'Chạm để giao việc cho tạp dịch này';

  @override
  String lfQueueOf(String n, String max) {
    return 'hàng đợi $n/$max';
  }

  @override
  String get lfRareYield => 'sản vật hiếm';

  @override
  String get lfMainYield => 'sản vật chính';

  @override
  String lfPerHourOut(String n, String item, String xp) {
    return '≈$n $item/g · $xp EXP/g';
  }

  @override
  String lfFurnaceTime(String mult) {
    return 'Đan lô $mult';
  }

  @override
  String lfNextJob(String name) {
    return 'tiếp: $name';
  }

  @override
  String lfPillsOut(String n, String xp, String pct) {
    return '≈$n đan/g · $xp EXP/g · $pct% thành công';
  }

  @override
  String lfCraftsOut(String n, String xp) {
    return '≈$n/g · $xp EXP/g';
  }

  @override
  String lfWorkerBusyLabel(String n, String job, String out) {
    return 'Tạp dịch $n: $job, $out. Chạm để đổi việc';
  }

  @override
  String lfWorkerIdleLabel(String n) {
    return 'Tạp dịch $n: rảnh. Chạm để giao việc';
  }

  @override
  String get lfFarming => 'Trồng trọt';

  @override
  String lfFieldsReady(String n) {
    return 'Linh điền · $n sẵn sàng';
  }

  @override
  String get lfIdle => 'Rảnh';

  @override
  String lfOpensLater(String name) {
    return '$name mở ở v1.0';
  }

  @override
  String lfSkillRowLabel(String name, String level, String status) {
    return '$name, cấp $level, $status';
  }

  @override
  String get lfMiningTitle => 'Khai khoáng';

  @override
  String lfXpOf(String into, String next) {
    return '$into / $next EXP';
  }

  @override
  String lfXpPerSwing(String xp) {
    return '+$xp / nhát';
  }

  @override
  String get lfMastery => 'Thuần thục';

  @override
  String lfPerksAt(String a, String b, String c, String d) {
    return 'đặc tính ở $a · $b · $c · $d';
  }

  @override
  String get lfFocus => 'Trọng tâm';

  @override
  String get lfFocusMainLabel => 'Chuyển trọng tâm sang sản vật chính';

  @override
  String get lfFocusRareLabel => 'Chuyển trọng tâm sang sản vật hiếm';

  @override
  String get lfFocusNeedsJob => 'Hãy giao việc cho tạp dịch trước';

  @override
  String get lfMiningNow => 'Đang khai khoáng…';

  @override
  String get lfMine => 'Khai khoáng';

  @override
  String lfMiningBigLabel(String node, String n) {
    return 'Tạp dịch $n đang khai thác $node. Chạm để dừng';
  }

  @override
  String lfMineBigLabel(String node) {
    return 'Bắt đầu khai thác $node';
  }

  @override
  String get lfQueue => 'Hàng đợi';

  @override
  String lfQueueLabel(String n, String max) {
    return 'Hàng đợi việc, $n trên $max';
  }

  @override
  String get lfQueueEmpty => 'Hàng đợi trống';

  @override
  String lfQueueList(String n, String max, String jobs) {
    return 'Hàng đợi $n/$max: $jobs';
  }

  @override
  String lfStonesN(String n) {
    return '$n Linh thạch';
  }

  @override
  String lfActiveNodeLabel(String node, String n) {
    return 'Mỏ đang khai thác: $node, Tạp dịch $n';
  }

  @override
  String lfActiveNodeIdleLabel(String node) {
    return 'Mỏ tốt nhất: $node, chưa có tạp dịch';
  }

  @override
  String lfNodeLevel(String n) {
    return 'Mỏ Lv $n';
  }

  @override
  String lfSwingLine(String base, String now, String tool) {
    return 'Nhát cuốc $base → <b>$now</b> với $tool';
  }

  @override
  String lfOrePerHour(String n, String ore) {
    return '≈$n $ore / giờ';
  }

  @override
  String lfRareChance(String item, String pct) {
    return '$item $pct';
  }

  @override
  String lfXpPerHour(String n) {
    return '$n EXP / giờ';
  }

  @override
  String get lfRareSwitchLabel =>
      'Sản vật hiếm: ×2 vật hiếm, −40% khoáng thạch';

  @override
  String get lfRareYieldCap => 'Sản vật hiếm';

  @override
  String get lfMainYieldCap => 'Sản vật chính';

  @override
  String lfFocusRule(String mult, String cut) {
    return 'hiếm ×$mult · khoáng −$cut%';
  }

  @override
  String lfNextTool(String n) {
    return 'Tiếp: Rèn $n';
  }

  @override
  String get lfMiningNowChip => 'Đang khai thác';

  @override
  String get lfQueuedChip => 'Đã xếp hàng';

  @override
  String lfQueuedN(String n) {
    return 'Xếp hàng ×$n';
  }

  @override
  String lfNodeMetaOpen(
    String lv,
    String secs,
    String xp,
    String rare,
    String pct,
  ) {
    return 'Lv $lv · $secs · $xp EXP · hiếm: $rare $pct';
  }

  @override
  String lfNodeMetaLocked(String ore, String secs, String xp) {
    return '$ore · $secs · $xp EXP';
  }

  @override
  String lfPerHourShort(String n) {
    return '≈$n / giờ';
  }

  @override
  String lfMiningLevel(String n) {
    return 'Khai khoáng $n';
  }

  @override
  String lfNodeLabel(
    String node,
    String lv,
    String secs,
    String n,
    String ore,
  ) {
    return '$node, cấp $lv, $secs, khoảng $n $ore mỗi giờ';
  }

  @override
  String lfNodeLockedLabel(String node, String lv) {
    return '$node, chưa mở, cần Khai khoáng $lv';
  }

  @override
  String lfQueuedToast(String node) {
    return 'Đã xếp $node ×200';
  }

  @override
  String lfQueueFull(String max) {
    return 'Hàng đợi đầy ($max)';
  }

  @override
  String lfPerkDouble(String pct) {
    return 'Gấp đôi khoáng $pct%';
  }

  @override
  String lfPerkBonus(String pct) {
    return 'Thêm linh thạch $pct%';
  }

  @override
  String lfPerkFast(String pct) {
    return '−$pct% thời gian nhát cuốc';
  }

  @override
  String lfPerkReached(String lv, String perk) {
    return '$lv · $perk';
  }

  @override
  String get lfMealChip => 'Món ăn';

  @override
  String get lfWoodcuttingTitle => 'Đốn gỗ';

  @override
  String get lfFishingTitle => 'Câu cá';

  @override
  String get lfCookingTitle => 'Nấu ăn';

  @override
  String lfXpPerChop(String xp) {
    return '+$xp / nhát';
  }

  @override
  String lfXpPerCast(String xp) {
    return '+$xp / lần quăng';
  }

  @override
  String lfXpPerDish(String xp) {
    return '+$xp / món';
  }

  @override
  String get lfChop => 'Đốn';

  @override
  String get lfChopping => 'Đang đốn…';

  @override
  String get lfFish => 'Câu';

  @override
  String get lfFishingNow => 'Đang câu…';

  @override
  String lfGatherOnLabel(String node, String n) {
    return '$node với Tạp dịch $n. Chạm để dừng';
  }

  @override
  String lfGatherStartLabel(String node) {
    return 'Bắt đầu ở $node';
  }

  @override
  String lfTreeLevel(String n) {
    return 'Cây Lv $n';
  }

  @override
  String lfSpotLevel(String n) {
    return 'Điểm câu Lv $n';
  }

  @override
  String lfChopLine(String base, String now, String tool) {
    return 'Nhát rìu $base → <b>$now</b> với $tool';
  }

  @override
  String lfCastLine(String base, String now, String tool) {
    return 'Quăng câu $base → <b>$now</b> với $tool';
  }

  @override
  String get lfRareSwitchLabelAny =>
      'Sản vật hiếm: ×2 vật hiếm, −40% sản vật chính';

  @override
  String lfFocusRuleWood(String mult, String cut) {
    return 'hiếm ×$mult · gỗ −$cut%';
  }

  @override
  String lfFocusRuleFish(String mult, String cut) {
    return 'hiếm ×$mult · cá −$cut%';
  }

  @override
  String get lfChoppingNowChip => 'Đang đốn';

  @override
  String get lfFishingNowChip => 'Đang câu';

  @override
  String lfWoodcuttingLevel(String n) {
    return 'Đốn gỗ $n';
  }

  @override
  String lfFishingLevel(String n) {
    return 'Câu cá $n';
  }

  @override
  String lfCookingLevel(String n) {
    return 'Nấu ăn $n';
  }

  @override
  String lfNodeLockedSkillLabel(String node, String skill, String lv) {
    return '$node, chưa mở, cần $skill $lv';
  }

  @override
  String lfPerkDoubleLogs(String pct) {
    return 'Gấp đôi gỗ $pct%';
  }

  @override
  String lfPerkSeasoned(String pct) {
    return 'Gỗ khô +$pct% nhiên liệu';
  }

  @override
  String lfPerkFastAction(String pct) {
    return '−$pct% thời gian thao tác';
  }

  @override
  String lfPerkPearls(String pct) {
    return '+$pct% linh châu';
  }

  @override
  String lfPerkDoubleCatch(String pct) {
    return 'Gấp đôi mẻ câu $pct%';
  }

  @override
  String lfPerkCookTwo(String pct) {
    return 'Nấu 2 · $pct%';
  }

  @override
  String lfPerkMealTime(String pct) {
    return 'Món ăn +$pct% thời gian';
  }

  @override
  String lfPerkCookFast(String pct) {
    return '−$pct% thời gian nấu';
  }

  @override
  String get lfAxe => 'Rìu';

  @override
  String get lfRod => 'Cần câu';

  @override
  String lfToolTraitChop(String pct) {
    return '−$pct% thời gian đốn';
  }

  @override
  String lfToolTraitCast(String pct) {
    return '−$pct% thời gian quăng câu';
  }

  @override
  String lfBurnShort(String pct) {
    return 'cháy $pct';
  }

  @override
  String lfSkillOpensAt(String name, String when) {
    return '$name · $when';
  }

  @override
  String get lfMeals => 'Món ăn';

  @override
  String get lfPetFood => 'Thức ăn linh sủng';

  @override
  String get lfNoMeal => 'Chưa ăn';

  @override
  String get lfNoMealLabel => 'Không có món ăn đang hiệu lực';

  @override
  String lfMealNowLabel(String name, String left) {
    return 'Món ăn đang hiệu lực: $name, còn $left';
  }

  @override
  String get lfEat => 'Ăn';

  @override
  String lfEatLabel(String name) {
    return 'Ăn $name';
  }

  @override
  String get lfNoMealToEat => 'Túi không có món ăn · hãy nấu một món';

  @override
  String get lfCook => 'Nấu';

  @override
  String get lfCookingNow => 'Đang nấu…';

  @override
  String lfCookOnLabel(String name, String n) {
    return 'Tạp dịch $n đang nấu $name. Chạm để dừng';
  }

  @override
  String lfCookStartLabel(String name) {
    return 'Nấu $name đến khi hết nguyên liệu';
  }

  @override
  String lfCookMissing(String n, String item) {
    return 'Thiếu $n $item';
  }

  @override
  String lfPetXp(String n) {
    return '+$n EXP linh sủng';
  }

  @override
  String lfRecipeLevel(String n) {
    return 'Công thức Lv $n';
  }

  @override
  String lfCookLine(String base, String now, String burn) {
    return 'Nấu $base → <b>$now</b> · cháy $burn';
  }

  @override
  String lfCookMeta(String lv, String secs, String gives) {
    return 'Lv $lv · $secs · $gives';
  }

  @override
  String get lfOpensLaterShort => 'Mở sau';

  @override
  String lfOwnedN(String n) {
    return '×$n';
  }

  @override
  String get lfCookingNowChip => 'Đang nấu';

  @override
  String lfCookRowLabel(String name, String lv, String gives, String n) {
    return '$name, cấp $lv, $gives, có $n';
  }

  @override
  String lfCookRowLockedLabel(String name, String lv) {
    return '$name, chưa mở, cần Nấu ăn $lv';
  }

  @override
  String get lfAlchemyTitle => 'Luyện đan';

  @override
  String lfFurnaceLabel(
    String name,
    String success,
    String shift,
    String time,
  ) {
    return '$name: +$success% thành công, +$shift% phẩm chất, thời gian $time';
  }

  @override
  String lfFurnaceUpgradeLabel(String name, String stones) {
    return 'Nâng lên $name với $stones Linh thạch';
  }

  @override
  String get lfFurnaceIdle => 'Đan lô đang rảnh';

  @override
  String lfBrewingLabel(String name, String done, String target, String left) {
    return 'Đang luyện: $name, $done trên $target, còn $left';
  }

  @override
  String get lfFuel => 'Nhiên liệu';

  @override
  String lfFuelBonus(String success, String shift) {
    return '+$success% / +$shift%';
  }

  @override
  String lfFuelLabel(String state, String wood, String n) {
    return 'Tự thêm củi $state: $wood ×$n mỗi lò';
  }

  @override
  String get lfOn => 'bật';

  @override
  String get lfOff => 'tắt';

  @override
  String get lfNoFuel => 'Túi không có gỗ làm củi';

  @override
  String lfFuelLine(String wood, String n, String left) {
    return '$wood ×$n mỗi lò · còn $left';
  }

  @override
  String lfRecipeLabel(String name, String n) {
    return '$name, có $n';
  }

  @override
  String lfRecipeLockedLabel(String name, String level) {
    return '$name, cần Luyện đan $level';
  }

  @override
  String get lfBrewingTag => 'Đang luyện';

  @override
  String lfSelectedRecipeLabel(String name) {
    return 'Đan phương đã chọn: $name';
  }

  @override
  String lfGateTag(String from, String to) {
    return 'Quan ải · $from 9 → $to';
  }

  @override
  String lfXpPlus(String n) {
    return '+$n EXP';
  }

  @override
  String get lfSuccess => 'thành công';

  @override
  String lfSrcBase(String n) {
    return '$n cơ bản';
  }

  @override
  String lfSrcLevel(String n) {
    return '$n cấp';
  }

  @override
  String lfSrcFurnace(String n) {
    return '+$n đan lô';
  }

  @override
  String lfSrcFuel(String n) {
    return '+$n củi';
  }

  @override
  String get lfQuality => 'Phẩm chất';

  @override
  String lfQualityLabel(String low, String mid, String high, String perfect) {
    return 'Tỷ lệ phẩm chất: Hạ phẩm $low%, Trung phẩm $mid%, Thượng phẩm $high%, Cực phẩm $perfect%';
  }

  @override
  String lfLow(String n) {
    return 'Hạ $n';
  }

  @override
  String lfMid(String n) {
    return 'Trung $n';
  }

  @override
  String lfHigh(String n) {
    return 'Thượng $n';
  }

  @override
  String lfPerfect(String n) {
    return 'Cực $n';
  }

  @override
  String get lfKindGate => 'Đan quan ải';

  @override
  String get lfKindChance => 'Đan đột phá';

  @override
  String get lfKindBuff => 'Đan linh khí';

  @override
  String get lfKindCombat => 'Đan chiến đấu';

  @override
  String get lfKindRestore => 'Đan hồi phục';

  @override
  String get lfKindBody => 'Đan luyện thể';

  @override
  String lfSourceBoss(String boss, String map, String region) {
    return '<b>$boss</b>, $map V$region';
  }

  @override
  String lfSourceMap(String map, String region) {
    return '$map V$region';
  }

  @override
  String lfSourceNode(String node, String level) {
    return '$node · Khai khoáng $level';
  }

  @override
  String lfSourceRecipe(String level) {
    return 'Luyện đan $level';
  }

  @override
  String lfNeedLine(String n, String item, String where) {
    return 'Cần <r>$n $item</r> · $where';
  }

  @override
  String lfMissingLabel(String n, String item, String where) {
    return 'Cần $n $item: $where. Chạm để đến đó';
  }

  @override
  String lfQueueStripLabel(String n, String max) {
    return 'Hàng đợi, $n trên $max việc';
  }

  @override
  String lfQueueOfMax(String n, String max) {
    return 'Hàng đợi $n/$max';
  }

  @override
  String lfEndsIn(String time) {
    return 'xong sau $time';
  }

  @override
  String get lfFewer => 'Bớt';

  @override
  String get lfMore => 'Thêm';

  @override
  String lfBatchOf(String n, String max) {
    return 'mẻ $n trên $max';
  }

  @override
  String lfBatchMax(String furnace, String n) {
    return '$furnace: $n mỗi lò';
  }

  @override
  String get lfBrew => 'Luyện';

  @override
  String lfBrewLabel(String name) {
    return 'Luyện $name';
  }

  @override
  String lfBrewLockedLabel(String level) {
    return 'Luyện: cần Luyện đan $level';
  }

  @override
  String lfBrewMissingLabel(String n) {
    return 'Luyện: không thể, thiếu $n nguyên liệu';
  }

  @override
  String lfNeedsAlchemy(String level) {
    return 'cần Luyện đan $level';
  }

  @override
  String get lfMissingOne => 'thiếu 1 nguyên liệu';

  @override
  String lfMissingMany(String n) {
    return 'thiếu $n nguyên liệu';
  }

  @override
  String get lfRepeat => 'Lặp lại';

  @override
  String get lfRepeatLabel => 'Lặp lại đến khi hết nguyên liệu';

  @override
  String get lfAllBusy => 'Mọi tạp dịch đều bận';

  @override
  String lfAlreadyBrewing(String name) {
    return 'Đang luyện $name rồi';
  }

  @override
  String lfQueuedToastShort(String name) {
    return 'Đã xếp $name';
  }

  @override
  String get lfForgeTitle => 'Rèn';

  @override
  String lfForgingLv(String n) {
    return 'Rèn $n';
  }

  @override
  String get lfTabCraft => 'Chế tác';

  @override
  String get lfTabEnhance => 'Cường hóa';

  @override
  String get lfTabReforge => 'Đúc lại';

  @override
  String get lfTabSalvage => 'Phân giải';

  @override
  String lfGearPickLabel(String name, String enh) {
    return '$name +$enh';
  }

  @override
  String lfXpAStrike(String xp) {
    return '+$xp EXP mỗi nhát';
  }

  @override
  String get lfNothingEquipped => 'Hãy trang bị một món để cường hóa.';

  @override
  String get lfDamage => 'Sát thương';

  @override
  String lfEnhanceFromTo(String from, String to) {
    return 'Cường hóa từ +$from lên +$to';
  }

  @override
  String lfPipsLabel(String lvl, String next, String cap) {
    return 'Cường hóa +$lvl trên 15, kế tiếp +$next, giới hạn +$cap';
  }

  @override
  String lfCapAtPrev(String n, String realm) {
    return 'Giới hạn +$n ở $realm';
  }

  @override
  String lfCapAt(String n, String realm) {
    return 'giới hạn +$n ở $realm';
  }

  @override
  String lfSelectedLabel(String name) {
    return 'Đã chọn: $name';
  }

  @override
  String lfRarityTier(String rarity, String tier) {
    return '$rarity · T$tier';
  }

  @override
  String lfEnhanceInfo(String pct, String share) {
    return 'Mỗi + cộng $pct% vào thưởng × Sát thương của kiếm. Nhát hỏng vẫn giữ cấp: Tinh luyện thạch bị dùng và hoàn lại một nửa Linh thạch. Chuyển dời đưa + sang món mới với $share% chi phí.';
  }

  @override
  String get lfEnhanceInfoLabel => 'Cách cường hóa';

  @override
  String lfPerMiss(String pct) {
    return '+$pct% mỗi lần hỏng';
  }

  @override
  String lfFailKeeps(String n) {
    return 'Hỏng giữ +$n · hoàn ½ linh thạch';
  }

  @override
  String get lfEquippedEnhance => 'Đang trang bị · chạm để cường hóa';

  @override
  String get lfNext => 'Tiếp';

  @override
  String lfMilestoneCap(String n, String value) {
    return '+$n $value · giới hạn';
  }

  @override
  String lfMilestoneGlow(String n, String value) {
    return '+$n $value · phát sáng';
  }

  @override
  String lfEnhanceRule(String pct, String n) {
    return 'Mỗi + cộng <b>$pct%</b> vào Sát thương ×. Hỏng vẫn giữ +$n, tốn Tinh luyện thạch và hoàn nửa Linh thạch.';
  }

  @override
  String lfToPlus(String n) {
    return 'Lên +$n';
  }

  @override
  String lfToPlusLabel(String n) {
    return 'Rèn liên tục đến +$n hoặc hết Tinh luyện thạch';
  }

  @override
  String get lfStrike => 'Rèn';

  @override
  String lfStrikeLabel(
    String name,
    String to,
    String stones,
    String ref,
    String pct,
  ) {
    return 'Rèn: cường hóa $name lên +$to với $stones Linh thạch và $ref Tinh luyện thạch, $pct% thành công';
  }

  @override
  String get lfTransfer => 'Chuyển';

  @override
  String lfTransferLabel(String n, String pct) {
    return 'Chuyển +$n này sang món khác với $pct% chi phí';
  }

  @override
  String get lfStrikeShort => 'Không đủ đá';

  @override
  String lfStrikeOk(String name) {
    return 'Thành công! $name';
  }

  @override
  String lfStrikeFail(String n) {
    return 'Rèn hỏng · +$n';
  }

  @override
  String lfStrikesMade(String n, String lvl) {
    return '$n nhát · giờ +$lvl';
  }

  @override
  String get lfTransferTitle => 'Chuyển cường hóa';

  @override
  String lfTransferBody(String n, String pct) {
    return 'Chuyển +$n này sang món khác cùng ô với $pct% chi phí. Món cũ về +0.';
  }

  @override
  String lfTransferNone(String slot) {
    return 'Túi không có $slot nào khác dưới cấp này.';
  }

  @override
  String lfTransferTo(String name, String stones) {
    return 'Chuyển sang $name với $stones Linh thạch';
  }

  @override
  String lfTransferDone(String name, String n) {
    return '$name giờ là +$n';
  }

  @override
  String get lfCatSwords => 'Kiếm';

  @override
  String get lfCatArmor => 'Giáp';

  @override
  String get lfCatAccessories => 'Trang sức';

  @override
  String get lfCatTools => 'Dụng cụ';

  @override
  String get lfPickaxe => 'Cuốc chim';

  @override
  String lfToolTrait(String pct) {
    return '−$pct% thời gian nhát cuốc';
  }

  @override
  String get lfArmorTrait => 'Ngẫu nhiên thuộc tính chính và dòng';

  @override
  String lfRecipeHeadLabel(
    String name,
    String tier,
    String type,
    String time,
    String xp,
  ) {
    return 'Công thức đã chọn: $name, $type bậc $tier, rèn trong $time, được $xp EXP Rèn';
  }

  @override
  String lfTierType(String tier, String type) {
    return 'T$tier · $type';
  }

  @override
  String lfCraftLockedLabel(String name, String tier, String level) {
    return '$name, bậc $tier, khóa đến Rèn $level';
  }

  @override
  String lfCraftRecipeLabel(String name, String tier) {
    return '$name, bậc $tier';
  }

  @override
  String get lfOwned => 'Đã có';

  @override
  String lfCraftCardLabel(String name) {
    return 'Công thức: $name';
  }

  @override
  String lfTierForging(String tier, String level) {
    return 'T$tier · Rèn $level';
  }

  @override
  String get lfNeeds => 'Cần';

  @override
  String lfNeedsLabel(String list) {
    return 'Nguyên liệu, cần / có: $list';
  }

  @override
  String get lfRarityOdds => 'Tỷ lệ phẩm chất';

  @override
  String lfRarityOddsLabel(String lvl, String m, String s, String e, String h) {
    return 'Tỷ lệ phẩm chất ở Rèn $lvl: Phàm phẩm $m%, Linh phẩm $s%, Địa phẩm $e%, Thiên phẩm $h%';
  }

  @override
  String get lfForgeIdle => 'Không có gì đang rèn';

  @override
  String lfTierLocked(String tier, String level) {
    return 'T$tier · Rèn $level';
  }

  @override
  String get lfCraftRule =>
      'Sát thương × ngẫu nhiên trong khoảng của phẩm chất; cấp Rèn cao nghiêng tỷ lệ. Không rèn ra Tiên phẩm.';

  @override
  String lfCraftQueueLabel(String n, String max) {
    return 'Hàng đợi chế tác: $n trên $max ô bận. Thêm món này vào hàng đợi';
  }

  @override
  String get lfForge => 'Rèn';

  @override
  String lfForgeLabel(String name, String stones) {
    return 'Rèn một $name với $stones Linh thạch';
  }

  @override
  String get lfForgeRepeatLabel =>
      'Lặp lại: rèn công thức này đến khi hết nguyên liệu';

  @override
  String lfForgeMissing(String n, String item) {
    return 'Thiếu $n $item';
  }

  @override
  String get lfSpiritStones => 'Linh thạch';

  @override
  String lfForgingStarted(String name) {
    return 'Đang rèn $name…';
  }

  @override
  String get lfNoAffixes => 'Không có dòng để đúc lại';

  @override
  String lfRerollHeadLabel(String stat, String value, String range) {
    return 'Tẩy luyện $stat: hiện $value, khoảng $range';
  }

  @override
  String get lfNewAffix => 'dòng mới';

  @override
  String get lfRerollValue => 'Tẩy giá trị';

  @override
  String get lfRerollType => 'Tẩy loại';

  @override
  String get lfReforgeInfo =>
      'Chọn một dòng. Tẩy giá trị giữ loại và ngẫu nhiên giá trị mới trong khoảng của bậc; Tẩy loại rút một dòng mới từ ô đó. Phẩm chất, bộ, thuộc tính chính, cấp cường hóa và số dòng không bao giờ đổi.';

  @override
  String get lfReforgeInfoLabel => 'Cách đúc lại';

  @override
  String lfReforgeCardLabel(String name, String n) {
    return 'Đã chọn: $name, $n dòng';
  }

  @override
  String lfStatsN(String n) {
    return '$n thuộc tính';
  }

  @override
  String lfEnhAffixes(String enh, String n) {
    return '+$enh · $n dòng';
  }

  @override
  String get lfEquippedReforge => 'Đang trang bị · chạm để đúc lại';

  @override
  String lfReforge2At(String realm) {
    return 'Đúc lại II · $realm 1';
  }

  @override
  String get lfLastRolls => 'Lần tẩy gần đây';

  @override
  String get lfNoRolls => 'Chưa tẩy lần nào';

  @override
  String lfRollNow(String value) {
    return '$value · hiện tại';
  }

  @override
  String get lfReforgeRule =>
      'Không đổi phẩm chất, bộ, thuộc tính chính hay số dòng. Tẩy loại sẽ rút dòng mới.';

  @override
  String get lfHistory => 'Lịch sử';

  @override
  String get lfHistoryLabel => 'Lịch sử đúc lại của món này';

  @override
  String lfHistoryToast(String rolls) {
    return 'Lần tẩy gần đây: $rolls';
  }

  @override
  String get lfReforge => 'Đúc lại';

  @override
  String lfReforgeLabel(String stat, String dao, String stones) {
    return 'Đúc lại: tẩy $stat với $dao Đạo văn thạch và $stones Linh thạch';
  }

  @override
  String get lfLock => 'Khóa';

  @override
  String lfLockLabel(String realm) {
    return 'Khóa dòng: thuộc Đúc lại II, cần đạt $realm 1';
  }

  @override
  String lfAffixLabel(String stat, String value, String range) {
    return '$stat, $value, khoảng $range';
  }

  @override
  String lfReforged(String stat, String value) {
    return '$stat → $value';
  }

  @override
  String lfHeapLabel(String n, String stones, String ref) {
    return 'Đã chọn $n món: hoàn $stones Linh thạch và $ref Tinh luyện thạch';
  }

  @override
  String get lfPickToSalvage => 'Chạm trang bị để chọn';

  @override
  String get lfBagPick => 'Túi · trang bị · chạm để chọn';

  @override
  String lfBagSlots(String n, String used, String cap) {
    return '$n trong $used / $cap ô';
  }

  @override
  String lfReturnsLabel(String n) {
    return 'Thu về cho $n món đã chọn';
  }

  @override
  String get lfYouGetBack => 'Ngươi nhận lại';

  @override
  String lfItemsN(String n) {
    return '$n món';
  }

  @override
  String get lfSalvageInfo =>
      'Phân giải hoàn Linh thạch theo phẩm chất và bậc; Địa phẩm thêm 1 khoáng thạch cùng bậc; món đã cường hóa hoàn nửa Tinh luyện thạch; Thiên phẩm có 10% ra Đạo văn thạch, Tiên phẩm luôn cho 1. Món đã khóa và đang trang bị không chọn được.';

  @override
  String get lfSalvageInfoLabel => 'Phân giải được gì';

  @override
  String lfTierOre(String n) {
    return 'Khoáng T$n';
  }

  @override
  String get lfConfirmEarth => 'Xác nhận Địa+';

  @override
  String lfConfirmEarthLabel(String state) {
    return 'Xác nhận trước khi phân giải từ Địa phẩm trở lên: $state';
  }

  @override
  String get lfAutoSalvage => 'Tự phân giải';

  @override
  String lfAutoSalvageLabel(String state) {
    return 'Tự động phân giải: $state';
  }

  @override
  String lfAutoSalvageCount(String n, String max) {
    return 'Tự phân giải $n/$max';
  }

  @override
  String lfAutoSalvageLockedLabel(String max, String n) {
    return 'Tự động phân giải, chưa mở: tự tay phân giải $max món để đạt Hối Hận Tích Trữ ($n trên $max)';
  }

  @override
  String get lfPerItem => 'Mỗi món';

  @override
  String lfSalvageRule(String pct) {
    return 'Trang bị đã cường hóa hoàn nửa Tinh luyện thạch. Thiên phẩm: $pct% Đạo văn thạch, Tiên phẩm: 1.';
  }

  @override
  String get lfSelectAll => 'Chọn hết';

  @override
  String get lfSelectAllLabel =>
      'Chọn mọi món chưa khóa từ Linh phẩm trở xuống';

  @override
  String lfSalvageN(String n) {
    return 'Phân giải ×$n';
  }

  @override
  String lfSalvageLabel(String n, String stones, String ref) {
    return 'Phân giải $n món đã chọn lấy $stones Linh thạch và $ref Tinh luyện thạch';
  }

  @override
  String get lfFilters => 'Bộ lọc';

  @override
  String get lfFiltersLabel => 'Bộ lọc: các phẩm chất Chọn hết sẽ chọn';

  @override
  String lfSalvageLockedLabel(String name) {
    return '$name, đã khóa: không bao giờ phân giải';
  }

  @override
  String lfSalvagePickLabel(String name, String rarity, String tier) {
    return '$name, $rarity, bậc $tier';
  }

  @override
  String get lfConfirmEarthToast => 'Trang bị Địa phẩm · chạm lần nữa';

  @override
  String lfSalvaged(String n) {
    return 'Đã phân giải $n';
  }

  @override
  String get lfRebirthTitle => 'Luân hồi';

  @override
  String get lfMortalBody => 'Phàm Thể';

  @override
  String lfReincarnateQ(String realm, String body) {
    return 'Chuyển thế? · $realm · $body';
  }

  @override
  String lfLifeLabel(String n, String days) {
    return 'Kiếp $n, $days ngày';
  }

  @override
  String lfLifeN(String n) {
    return 'Kiếp $n';
  }

  @override
  String lfDaysShort(String n) {
    return '$n ngày';
  }

  @override
  String lfDays(String n) {
    return '$n ngày';
  }

  @override
  String lfAdviceGreat(String time) {
    return 'Thời cơ tốt · tầng sau mất $time';
  }

  @override
  String lfAdviceGood(String time) {
    return 'Thời cơ ổn · tầng sau mất $time';
  }

  @override
  String lfAdviceEarly(String pct) {
    return 'Còn sớm · chỉ thêm +$pct% tốc độ linh khí';
  }

  @override
  String get lfYouWillGain => 'Ngươi sẽ nhận';

  @override
  String get lfQiRateX => 'Tốc độ linh khí ×';

  @override
  String get lfBodyX => 'Luyện thể ×';

  @override
  String get lfKarma => 'Nhân quả';

  @override
  String lfKarmaBalance(String n) {
    return 'số dư → $n';
  }

  @override
  String lfProjectionLabel(String realm, String next, String now) {
    return 'Trở lại $realm trong khoảng $next; kiếp này mất $now';
  }

  @override
  String get lfThisLife => 'Kiếp này';

  @override
  String get lfNextLife => 'Kiếp sau';

  @override
  String lfBackIn(String realm, String time) {
    return 'Trở lại <g>$realm</g> trong ~$time';
  }

  @override
  String lfBackInTease(String realm, String time, String next, String gain) {
    return 'Trở lại <g>$realm</g> trong ~$time · <l>$next</l> sẽ cho +$gain×';
  }

  @override
  String get lfSoulKeeps => 'Linh hồn giữ lại';

  @override
  String get lfKeep1 => 'Trang bị, kiếm, túi đồ';

  @override
  String get lfKeep2 => 'Công pháp, linh sủng, linh điền';

  @override
  String get lfKeep3 => 'Kỹ năng sống, thuần thục';

  @override
  String get lfKeep4 => 'Tiên ngọc, thành tựu, danh hiệu';

  @override
  String get lfKeep5 => 'Lịch trình, ngưỡng rút lui';

  @override
  String lfKeepStones(String pct) {
    return '<g>$pct%</g> Linh thạch';
  }

  @override
  String get lfLeftBehind => 'Bỏ lại';

  @override
  String get lfLose1 => 'Cảnh giới, tầng, cả hai bể';

  @override
  String get lfLose2 => 'Giai đoạn luyện thể, các trọng';

  @override
  String lfLoseStones(String pct) {
    return '$pct% Linh thạch';
  }

  @override
  String get lfLose4 => 'Bản đồ, nơi tu luyện, bí cảnh';

  @override
  String get lfLose5 => 'Hiệu ứng, tầng tháp';

  @override
  String get lfInjuriesCleared => 'Xóa mọi thương thế';

  @override
  String get lfNotYet => 'Chưa';

  @override
  String get lfClaim => 'Nhận ›';

  @override
  String get lfHoldFooter =>
      'Giữ 2 giây · thanh đầy cho thấy tiến độ · kiếp mới bắt đầu với bể đầy';

  @override
  String get lfHoldLabel => 'Giữ 2 giây để chuyển thế và bắt đầu kiếp sau';

  @override
  String get lfHoldToReincarnate => 'Giữ để Chuyển thế';

  @override
  String lfBeginNextLife(String n) {
    return 'Bắt đầu kiếp sau · Kiếp $n';
  }

  @override
  String lfLifeBegins(String n) {
    return 'Kiếp $n bắt đầu.';
  }

  @override
  String lfLifeBeginsToast(String n) {
    return 'Kiếp $n bắt đầu';
  }

  @override
  String get lfSkip => 'Chạm để bỏ qua';

  @override
  String lfQuestWarning(String n) {
    return '$n phần thưởng nhiệm vụ chưa nhận';
  }

  @override
  String get lfRoutineTitle => 'Lịch trình';

  @override
  String get lfRoutineName => 'Tên lịch trình';

  @override
  String lfRenameLabel(String name) {
    return 'Tên lịch trình: $name, chạm để đổi tên';
  }

  @override
  String get lfSteps => 'Các bước';

  @override
  String lfOfUnlocked(String n) {
    return 'trên $n đã mở';
  }

  @override
  String get lfStartFromPreset => 'Bắt đầu từ mẫu';

  @override
  String lfStepN(String n) {
    return 'Bước $n';
  }

  @override
  String get lfStep4Label =>
      'Bước 4 chưa mở: mở bằng đặc ân Nhân quả Lịch Trình Tự Giác';

  @override
  String get lfKarmaPerk => 'Đặc ân Nhân quả';

  @override
  String get lfDisciplinedRoutine => 'Lịch Trình Tự Giác';

  @override
  String lfLoopLabel(String state) {
    return 'Lặp lại từ bước 1: $state';
  }

  @override
  String get lfRepeatFrom1 => 'Lặp lại từ bước 1';

  @override
  String get lfLoopOn => 'Lặp · bật';

  @override
  String get lfLoopOff => 'Lặp · tắt';

  @override
  String get lfUpkeepPerLoop => 'Phí mỗi vòng';

  @override
  String get lfFree => 'Miễn phí';

  @override
  String lfStonesPerHour(String n) {
    return '$n linh thạch / giờ';
  }

  @override
  String get lfReadsAs => 'Nghĩa là';

  @override
  String get lfSafety1 =>
      'Lịch trình không bao giờ đột phá hay khởi thiên kiếp.';

  @override
  String lfSafety2(String pct) {
    return 'Sau đột phá, Chiến đấu chờ đến khi Khí huyết đạt ngưỡng tiếp tục ($pct%).';
  }

  @override
  String get lfNoLoopYet => 'Chưa xong vòng nào';

  @override
  String lfLastLoop(String time) {
    return 'Vòng trước · $time';
  }

  @override
  String lfMaxQiPlus(String n) {
    return '+$n Linh khí tối đa';
  }

  @override
  String lfMaxHpPlus(String n) {
    return '+$n Khí huyết tối đa';
  }

  @override
  String lfKillsN(String n) {
    return '$n lần hạ';
  }

  @override
  String get lfPause => 'Tạm dừng';

  @override
  String get lfStartRoutine => 'Bắt đầu Lịch trình';

  @override
  String lfRoutinesLocked(String realm) {
    return 'Lịch trình mở ở $realm';
  }

  @override
  String lfRunningLoop(String n) {
    return 'Đang chạy · vòng $n';
  }

  @override
  String get lfNotSaved => 'Chưa bắt đầu';

  @override
  String get lfPaused => 'Đã dừng';

  @override
  String get lfPresetGrind => 'Lịch Luyện Trưởng Thành';

  @override
  String get lfPresetBody => 'Chuyên Tâm Luyện Thể';

  @override
  String get lfPresetPure => 'Tiềm Tâm Tu Luyện';

  @override
  String lfPresetLabel(String name) {
    return 'Bắt đầu từ mẫu $name';
  }

  @override
  String get lfActBattle => 'Chiến đấu';

  @override
  String get lfActTrain => 'Luyện thể';

  @override
  String get lfActMeditate => 'Đả tọa';

  @override
  String lfStepActLabel(String n, String act) {
    return 'Bước $n: $act. Chạm để đổi hoạt động';
  }

  @override
  String get lfFor => 'trong';

  @override
  String get lfUntil => 'đến khi';

  @override
  String lfReorderLabel(String n) {
    return 'Sắp xếp lại bước $n (nhấn giữ để xóa)';
  }

  @override
  String get lfOneStepMin => 'Tối thiểu một bước';

  @override
  String get lfAddStep => 'Thêm bước';

  @override
  String lfLocationLabel(String place) {
    return 'Địa điểm: $place. Chạm để đổi';
  }

  @override
  String lfHpBelow(String pct) {
    return 'Khí huyết dưới $pct%';
  }

  @override
  String get lfHpFull => 'Khí huyết đầy';

  @override
  String get lfQiFull => 'Linh khí đầy';

  @override
  String get lfOneHour => '1 giờ';

  @override
  String get lfRetreatPoint => '= ngưỡng rút lui';

  @override
  String get lfResumePoint => '= ngưỡng tiếp tục';

  @override
  String get lfOrQiMax => 'hoặc: đến khi Linh khí tối đa';

  @override
  String lfUntilLabel(String cond) {
    return 'Đến khi: $cond. Chạm để đổi';
  }

  @override
  String lfReadsHpBelow(String pct) {
    return 'đến khi Khí huyết < $pct%';
  }

  @override
  String get lfReadsHpFull => 'đến khi Khí huyết đầy';

  @override
  String get lfReadsQiFull => 'đến khi Linh khí đầy';

  @override
  String lfReadsFor(String time) {
    return 'trong $time';
  }

  @override
  String lfReadsFight(String place, String until) {
    return 'chiến đấu ở <b>$place</b> $until';
  }

  @override
  String lfReadsTrain(String place, String until) {
    return 'luyện thể ở <b>$place</b> $until';
  }

  @override
  String lfReadsMeditate(String place, String until) {
    return 'đả tọa ở <b>$place</b> $until';
  }

  @override
  String get lfReadsThen => ', sau đó';

  @override
  String get lfReadsRepeat => 'Lặp lại.';

  @override
  String get lfWelcomeBack => 'Xuất quan trở về';

  @override
  String lfAwayFor(String time) {
    return 'Ngươi đã vắng <g>$time</g>';
  }

  @override
  String lfAwayRoutine(String time, String routine) {
    return 'Ngươi đã vắng <g>$time</g> · Lịch trình: <j>$routine</j>';
  }

  @override
  String get lfHowTimeBurned => 'Thời gian đã trôi thế nào';

  @override
  String get lfMaxQiGrew => 'Tăng linh khí';

  @override
  String get lfMaxHpGrew => 'Tăng khí huyết';

  @override
  String lfSpoilsKills(String n, String map) {
    return 'CHIẾN LỢI PHẨM · <b>$n LẦN HẠ</b> Ở $map';
  }

  @override
  String get lfSpoils => 'CHIẾN LỢI PHẨM';

  @override
  String get lfNoSpoils => 'Lần này không rơi gì.';

  @override
  String get lfQiPoolFull => 'Bể linh khí đã đầy';

  @override
  String get lfQiPool => 'Bể linh khí';

  @override
  String get lfInternalInjury => 'Nội thương';

  @override
  String get lfQiDeviation => 'Tẩu hỏa nhập ma';

  @override
  String lfInjuriesHealed(String n, String type, String ago) {
    return '<j>Đã lành $n thương thế</j> ($type, hết $ago trước)';
  }

  @override
  String lfCapReached(String cap, String away) {
    return 'Dừng ở giới hạn ngoại tuyến <b>$cap</b> · vắng $away';
  }

  @override
  String lfCapWithin(String cap, String unused) {
    return 'Trong giới hạn ngoại tuyến <b>$cap</b> · còn $unused · không tốn phí';
  }

  @override
  String get lfCollect => 'Nhận';

  @override
  String get lfCollect2 => 'Nhận ×2';

  @override
  String get lfCollect2Label => 'Xem quảng cáo để nhận gấp đôi chiến lợi phẩm';

  @override
  String get lfAd => 'QC';

  @override
  String get lfAdCapped => 'Hôm nay hết lượt ×2';

  @override
  String get lfAdLocked => 'Hiện chưa có ×2';

  @override
  String get lfOfflineFooter =>
      'Chiến lợi phẩm vào Túi đồ · không bao giờ tự mua tầng khi ngươi vắng mặt';

  @override
  String lfRetreatedLine(String n, String pct) {
    return 'rút lui ×$n ở Khí huyết $pct% · tiếp tục sau Luyện thể';
  }

  @override
  String get shTitle => 'Cửa hàng';

  @override
  String get shTabFeatured => 'Nổi bật';

  @override
  String get shTabJade => 'Tiên ngọc';

  @override
  String get shTabNoAds => 'Bỏ QC';

  @override
  String get shTabCosmetics => 'Ngoại hình';

  @override
  String get shTabJadeShop => 'Cửa hàng Tiên ngọc';

  @override
  String get shTabEvents => 'Sự kiện';

  @override
  String get shPromise =>
      'Tiên ngọc chỉ mua ngoại hình và tiện ích. Tiền không bao giờ mua được cảnh giới hay sức mạnh vĩnh viễn.';

  @override
  String get shRestore => 'Khôi phục giao dịch';

  @override
  String shBilled(String currency, String store) {
    return 'Giá bằng $currency · thanh toán qua $store';
  }

  @override
  String get shPerDay => ' / ngày';

  @override
  String get shForDays => 'mỗi tháng';

  @override
  String get shMostPopular => 'PHỔ BIẾN NHẤT';

  @override
  String get shMonthlyTitle => 'Thẻ Tiên Ngọc Tháng';

  @override
  String shMonthlyDesc(String n, String total, String pct) {
    return '$n Tiên ngọc mỗi ngày đăng nhập, gia hạn hằng tháng.\n$total Tiên ngọc một tháng · <c>+$pct% Linh khí</c> khi còn hiệu lực.';
  }

  @override
  String shJadeTotal(String n) {
    return 'Tổng $n Tiên ngọc';
  }

  @override
  String get shPerMonth => ' / tháng';

  @override
  String shDaysLeft(int n) {
    return 'Hiệu lực · còn $n ngày';
  }

  @override
  String get shActive => 'Hiệu lực';

  @override
  String get shOneTime => 'MỘT LẦN';

  @override
  String get shPermanent => 'VĨNH VIỄN';

  @override
  String get shFreeToday => 'MIỄN PHÍ HÔM NAY';

  @override
  String get shStarterName => 'Gói Tân Thủ';

  @override
  String shStarterDesc(String pills, String jade) {
    return 'Bộ trang bị Linh phẩm · $pills đan linh khí · $jade Tiên ngọc';
  }

  @override
  String get shCaveName => 'Tiên Phủ';

  @override
  String shCaveDesc(String base, String h) {
    return 'Ngoại tuyến $base → <j>$h</j> · +1 tạp dịch · vĩnh viễn';
  }

  @override
  String shHours(int n) {
    return '$n giờ';
  }

  @override
  String get shNoAdsName => 'Bỏ Quảng Cáo';

  @override
  String get shNoAdsDesc =>
      'Nhận ngay mọi thưởng quảng cáo. Không bao giờ có quảng cáo.';

  @override
  String get shChestName => 'Rương Hằng Ngày';

  @override
  String get shChestDesc => 'Thêm linh thạch và nguyên liệu, mỗi ngày một lần.';

  @override
  String get shFreeAd => 'Miễn phí · QC';

  @override
  String get shChestLabel => 'Mở Rương Hằng Ngày, xem quảng cáo';

  @override
  String get shChestTomorrow => 'Ngày mai';

  @override
  String get shChestSoon => 'Từ ngày 2';

  @override
  String get shOwnedBtn => 'Đã có';

  @override
  String get shNoAdsLine => 'Mọi thưởng quảng cáo, nhận ngay và mãi mãi.';

  @override
  String get shFirstBuyRibbon => 'Lần mua đầu mỗi gói ×2';

  @override
  String get shFirstBuyTag => '×2 LẦN ĐẦU';

  @override
  String get shJadeWord => 'Tiên ngọc';

  @override
  String shBonus(String n) {
    return '+$n thưởng';
  }

  @override
  String shPackLabel(String n, String price) {
    return '$n Tiên ngọc giá $price';
  }

  @override
  String get shAdRewards => 'Thưởng quảng cáo';

  @override
  String get shAdRewardsHint => 'những gì Bỏ QC giúp nhanh hơn';

  @override
  String get shPerAttempt => '1 mỗi lần thử';

  @override
  String shPerDay2(int n) {
    return '$n mỗi ngày';
  }

  @override
  String get shAdsNote =>
      'Với Bỏ Quảng Cáo, mọi phần thưởng trên đến ngay, không cần video. Giới hạn hằng ngày giữ nguyên.';

  @override
  String get shAdsOwnedNote =>
      'Ngươi đã có Bỏ Quảng Cáo: mọi phần thưởng trên đến ngay, không cần video. Giới hạn hằng ngày giữ nguyên.';

  @override
  String get shAutoBtTitle => 'Tự Động Đột Phá';

  @override
  String get shAutoBtDesc =>
      'Tự đột phá tầng 1–8 khi linh khí đã đủ chi phí. Không bao giờ qua quan ải, không rẻ hơn hay dễ hơn.';

  @override
  String get shAutoBtDesc2 =>
      'Tự đột phá tầng 1–8 khi linh khí đã đủ chi phí. Không bao giờ qua quan ải. Không rẻ hơn hay dễ hơn.';

  @override
  String shAutoBtLabel(int n) {
    return 'Tự Động Đột Phá, vĩnh viễn, $n Tiên ngọc';
  }

  @override
  String get shOnOffSettings => 'Bật / tắt trong Cài đặt';

  @override
  String shJadePrice(int n) {
    return '$n Tiên ngọc';
  }

  @override
  String get shSecPermanent => 'Vĩnh viễn';

  @override
  String get shHintPermanent => 'mua một lần · giữ qua mọi kiếp luân hồi';

  @override
  String shBagTitle(int n) {
    return 'Túi đồ +$n ô';
  }

  @override
  String shBagDesc(String a, String b) {
    return '$a → <j>$b</j> ô · mọi kiếp';
  }

  @override
  String shBagStep(int k, int n) {
    return 'Bước $k trên $n';
  }

  @override
  String shThen(String price) {
    return 'sau đó $price';
  }

  @override
  String get shLastStep => 'lần cuối';

  @override
  String shBagDone(int n) {
    return 'Đã mua đủ $n';
  }

  @override
  String get shMaxed => 'Tối đa';

  @override
  String get shKarmaTitle => 'Tẩy điểm Nhân quả';

  @override
  String get shKarmaDesc => 'Đặt lại mọi đặc ân Nhân quả';

  @override
  String shKarmaLim(String n) {
    return 'Lần đầu miễn phí · sau đó $n Tiên ngọc';
  }

  @override
  String get shComing => 'Sắp có';

  @override
  String get shSecDaily => 'Hằng ngày';

  @override
  String shHintDaily(String time) {
    return 'làm mới lúc $time · chung giới hạn với quảng cáo';
  }

  @override
  String get shEntryTitle => 'Thêm lượt bí cảnh';

  @override
  String get shEntryDesc => 'Thêm một lượt bí cảnh hôm nay';

  @override
  String shToday(int a, int b) {
    return '$a / $b hôm nay';
  }

  @override
  String shByAd(int n) {
    return '+$n nhờ QC';
  }

  @override
  String get shPavTitle => 'Làm mới Kiếm Các';

  @override
  String get shPavDesc => 'Ba thanh kiếm mới, ngay bây giờ';

  @override
  String get shAdSkipTitle => 'Tiên ngọc thay quảng cáo';

  @override
  String shAdSkipDesc(String n) {
    return 'Bỏ qua mọi quảng cáo có thưởng (tăng tốc: $n)';
  }

  @override
  String get shSameCap => 'chung giới hạn với QC';

  @override
  String get shSecBoosts => 'Tăng cường';

  @override
  String shHintBoosts(String h, String max, String n) {
    return 'mỗi cái $h, cộng dồn đến $max · $n lần mỗi ngày, chung với QC';
  }

  @override
  String get shQiSurge => 'Linh Khí Dâng Trào';

  @override
  String get shQiSurgeDesc => '×2 Linh khí';

  @override
  String get shTemperSurge => 'Tôi Thể Dâng Trào';

  @override
  String get shTemperSurgeDesc => '×2 Tôi thể';

  @override
  String get shFortune => 'Bùa Phúc Vận';

  @override
  String get shFortuneDesc => '×2 Linh thạch chiến đấu';

  @override
  String get shArtisan => 'Thợ Khéo Chuyên Tâm';

  @override
  String get shArtisanDesc => '×2 tốc độ kỹ năng sống';

  @override
  String get shSecInstant => 'Tức thì';

  @override
  String get shHintInstant => 'không giới hạn · chọn bộ đếm sau';

  @override
  String shSpeedTitle(String min) {
    return 'Tăng tốc −$min phút';
  }

  @override
  String get shSpeedDesc => 'việc tạp dịch';

  @override
  String get shNoJob => 'Không có việc';

  @override
  String get shFinishTitle => 'Hoàn thành ngay';

  @override
  String shFinishDesc(String n, String min) {
    return '$n mỗi $min phút còn lại';
  }

  @override
  String get shCureTitle => 'Chữa thương';

  @override
  String shCureDesc(String min) {
    return 'hoặc chờ $min phút';
  }

  @override
  String get shJadeFooter =>
      'Trả bằng Tiên ngọc · người chơi miễn phí kiếm khoảng 1,300 Tiên ngọc mỗi tháng';

  @override
  String shJadeGained(String n) {
    return '+$n Tiên ngọc';
  }

  @override
  String shStonesGained(String n) {
    return '+$n Linh thạch';
  }

  @override
  String get shThanks => 'Mua thành công';

  @override
  String get shPending => 'Đang xử lý giao dịch…';

  @override
  String get shFailed => 'Giao dịch thất bại';

  @override
  String get shOwned => 'Đã sở hữu';

  @override
  String get shRestored => 'Đã khôi phục giao dịch';

  @override
  String get shAdCapped => 'Hôm nay đã hết';

  @override
  String get shAdLater => 'Chưa sẵn sàng';

  @override
  String get shShortJade => 'Không đủ Tiên ngọc';

  @override
  String get shCantBuy => 'Hiện không mua được';

  @override
  String get soDialog => 'Ưu đãi Gói Tân Thủ';

  @override
  String get soOneTime => 'ƯU ĐÃI MỘT LẦN';

  @override
  String get soLine => 'Mọi thứ một tu sĩ trẻ cần để rời thung lũng.';

  @override
  String get soRobe => 'Linh Pháp Bào';

  @override
  String get soBracers => 'Hộ uyển';

  @override
  String get soBoots => 'Giày';

  @override
  String get soPills => 'Đan Linh Khí';

  @override
  String soDetail(String tier, String n) {
    return 'Trang bị Linh phẩm theo bậc của ngươi (T$tier) · $n Tụ Khí Đan';
  }

  @override
  String get soIncludes => 'BAO GỒM';

  @override
  String soIncludesLine(String jade, String n) {
    return '$jade Tiên ngọc · $n vật phẩm';
  }

  @override
  String get soNotNow => 'Để sau';

  @override
  String get soFoot =>
      'Hiện tối đa một lần mỗi ngày. Mua một lần, giữ qua mọi kiếp luân hồi.';

  @override
  String get muSub => 'Cài đặt, trợ giúp và hơn nữa';

  @override
  String get muAccount => 'Tài khoản';

  @override
  String get muLocalSave => 'Lưu trên thiết bị này';

  @override
  String get muSettings => 'Cài đặt';

  @override
  String get muSettingsSub => 'Âm thanh · thông báo · tài khoản';

  @override
  String get muHelp => 'Trợ giúp';

  @override
  String get muHelpSub => 'Hỏi đáp · hướng dẫn';

  @override
  String get muSupport => 'Hỗ trợ';

  @override
  String get muSupportSub => 'Viết thư cho Trưởng lão';

  @override
  String get muJournal => 'Nhật ký';

  @override
  String get muJournalSub => 'Nhật ký ký ức';

  @override
  String get muCosmetics => 'Ngoại hình';

  @override
  String get muCosmeticsSub => 'Pháp bào & màu nhuộm';

  @override
  String get muPavilion => 'Kiếm Các';

  @override
  String muPavilionSub(String t) {
    return 'Làm mới sau $t';
  }

  @override
  String muOpensAt(String at) {
    return 'Mở ở $at';
  }

  @override
  String get muSect => 'Tông môn';

  @override
  String get muSectSub => 'Chưa mở · sắp ra mắt';

  @override
  String get muEvents => 'Sự kiện';

  @override
  String get muEventsSub => 'Hiện không có sự kiện';

  @override
  String get muId => 'ID';

  @override
  String get muIdCopied => 'Đã sao chép ID';

  @override
  String muIdLabel(String id) {
    return 'ID người chơi $id, chạm để sao chép';
  }

  @override
  String muVersion(String v, String b) {
    return 'v$v ($b)';
  }

  @override
  String get muDebug => 'Gỡ lỗi';

  @override
  String get muLegal => 'Quyền riêng tư · Điều khoản · Ghi công';

  @override
  String get muFooter =>
      'Quyền riêng tư · Điều khoản · Ghi công · Nhàn Tu Tiên © 2026';

  @override
  String get seTitle => 'Cài đặt';

  @override
  String get seSound => 'Âm thanh';

  @override
  String get seMusic => 'Nhạc';

  @override
  String get seEffects => 'Hiệu ứng';

  @override
  String get seAmbience => 'Âm nền';

  @override
  String get seNotifications => 'Thông báo';

  @override
  String get seMax2 => 'tối đa 2 lần/ngày';

  @override
  String seNotifyCap(int h) {
    return 'Thu hoạch ngoại tuyến đã đầy ($h giờ)';
  }

  @override
  String get seNotifyCapLabel => 'Đã chạm giới hạn ngoại tuyến';

  @override
  String get seNotifyRoutine => 'Lịch trình đã dừng';

  @override
  String get seQuiet => 'Giờ yên tĩnh';

  @override
  String get seOff => 'Tắt';

  @override
  String get seCultivation => 'Tu luyện';

  @override
  String get seAutoBt => 'Tự Động Đột Phá';

  @override
  String get seOwned => 'Đã có';

  @override
  String seAutoBtGet(int n) {
    return '$n Tiên ngọc';
  }

  @override
  String get seDisplay => 'Hiển thị & tiện nghi';

  @override
  String get seLanguage => 'Ngôn ngữ';

  @override
  String get seEnglish => 'Tiếng Việt';

  @override
  String get seReduceMotion => 'Giảm chuyển động';

  @override
  String get seHoldTap => 'Giữ để tự chạm · 5/giây';

  @override
  String get seAccount => 'Tài khoản';

  @override
  String get seCloud => 'Lưu đám mây';

  @override
  String get seCloudSoon => 'sắp có';

  @override
  String get seLink => 'Liên kết';

  @override
  String get seExport => 'Xuất mã lưu';

  @override
  String get seExportBody =>
      'Toàn bộ dữ liệu lưu thành một mã. Hãy cất giữ cẩn thận hoặc gửi cho bộ phận hỗ trợ.';

  @override
  String seExportSize(String size) {
    return '$size · base64 của bản lưu đã nén gzip';
  }

  @override
  String get seCopy => 'Sao chép mã';

  @override
  String get seCopied => 'Đã sao chép mã lưu';

  @override
  String get seRestore => 'Khôi phục giao dịch';

  @override
  String get seCheck => 'Kiểm tra';

  @override
  String get sePrivacy => 'Quyền riêng tư';

  @override
  String get seTerms => 'Điều khoản';

  @override
  String get seCredits => 'Ghi công';

  @override
  String get crTitle => 'Thân xác mới';

  @override
  String get crSub => 'Tái sinh thành phàm nhân · ngươi nhớ hết mọi thứ';

  @override
  String get crChoose => 'Chọn thân xác';

  @override
  String get crMale => 'Nam';

  @override
  String get crFemale => 'Nữ';

  @override
  String crSelected(String name) {
    return '$name, đã chọn';
  }

  @override
  String get crRobeDye => 'Màu pháp bào';

  @override
  String get crRobeHint => 'Pháp bào cảnh giới thay đổi khi ngươi tiến lên';

  @override
  String get crDyeHint => 'Đổi màu pháp bào · thêm màu ở Ngoại hình';

  @override
  String get crDyeMoon => 'Nguyệt Bạch & Lam';

  @override
  String get crDyeVermilion => 'Chu Hồng';

  @override
  String get crDyeJade => 'Ngọc Bích';

  @override
  String get crDyeInk => 'Mực Đen';

  @override
  String get crDyeGold => 'Hoàng Hôn Vàng';

  @override
  String get crDyeViolet => 'Tím';

  @override
  String get crDyePlum => 'Mận';

  @override
  String get crName => 'Tên';

  @override
  String get crBrushName => 'Bút danh';

  @override
  String get crNameLabel => 'Tên, chạm để sửa';

  @override
  String get crRandom => 'Tên ngẫu nhiên';

  @override
  String get crBegin => 'Bắt đầu';

  @override
  String crFoot(String place, String realm) {
    return 'Hành trình bắt đầu ở $place, $realm';
  }

  @override
  String get tuSkip => 'Bỏ qua hướng dẫn';

  @override
  String tuCounter(int n, int total) {
    return 'Hướng dẫn · $n trên $total';
  }

  @override
  String get tuGotIt => 'Đã hiểu';

  @override
  String get tu1Label => 'Hơi thở đầu';

  @override
  String get tu1Title => 'Chạm để khai mở kinh mạch';

  @override
  String get tu1Body =>
      'Chạm vào tu sĩ để tụ Linh khí nhanh hơn. Đan điền chỉ mở rộng khi <b>đầy</b>, và chỉ khi ngươi <b>Đả tọa</b>.';

  @override
  String get tu1Foot =>
      '1 giây linh khí mỗi lần chạm · lên tầng đầu chỉ vài giây';

  @override
  String get tu2Label => 'Đột phá';

  @override
  String get tu2Title => 'Dùng linh khí để tiến lên';

  @override
  String get tu2Body =>
      'Linh khí đủ trả chi phí đầu tiên. Chạm <b>Đột phá</b>: nó tiêu Linh khí hiện có, Linh khí tối đa giữ nguyên.';

  @override
  String get tu2Foot => 'Đột phá tiêu Linh khí. Nạp lại, rồi lại lớn mạnh.';

  @override
  String get tu3Label => 'Không giới hạn';

  @override
  String get tu3Title => 'Linh khí tối đa không ngừng tăng';

  @override
  String get tu3Body =>
      'Bể linh khí lớn có thể trả nhiều lần đột phá liên tiếp, nhưng ngươi chỉ thấy chi phí khi thử.';

  @override
  String get tu4Label => 'Chiến đấu';

  @override
  String get tu4Title => 'Đã mở Chiến đấu';

  @override
  String tu4Body(String place) {
    return 'Chạm <b>Chiến đấu</b>. Tu sĩ sẽ tự chiến đấu ở $place.';
  }

  @override
  String tu4Foot(String at) {
    return 'Mở ở $at';
  }

  @override
  String get tu5Label => 'Chiến đấu';

  @override
  String get tu5Title => 'Để ý Khí huyết và Linh khí';

  @override
  String tu5Body(String pct) {
    return 'Khi chiến đấu, Khí huyết và Linh khí hao nhanh hơn nhiều so với hồi phục, và không gì tăng trưởng. Ở <b>ngưỡng rút lui</b> ($pct% Khí huyết) tu sĩ ngừng đánh để tránh tử vong.';
  }

  @override
  String get tu5Foot => 'Chỉnh trong Cài đặt chiến đấu';

  @override
  String get tu6Label => 'Thân thể';

  @override
  String get tu6Title => 'Đã mở Luyện thể';

  @override
  String get tu6Body =>
      'Luyện thể hồi Khí huyết nhanh gấp 10 lần bình thường. Chỉ thân thể đầy mới mạnh lên, và chỉ khi ngươi <b>Luyện thể</b>.';

  @override
  String tu6Foot(String at) {
    return 'Mở ở $at · chạm để luyện nhanh hơn';
  }

  @override
  String get tuMemory1 => 'Mảnh Ký Ức I';

  @override
  String tuMonthlyLogin(int n) {
    return 'Thẻ Tiên Ngọc Tháng · +$n Tiên ngọc';
  }

  @override
  String get tuOk => 'OK';

  @override
  String get tuVisit => 'Đến xem';

  @override
  String get tuBag => 'Túi đồ';

  @override
  String get tuTipWorkers => 'Tạp dịch không bao giờ nghỉ';

  @override
  String get tuTipPavilion => 'Mua kiếm bằng Linh thạch';

  @override
  String get tuTipBag => 'Túi gần đầy';

  @override
  String get tuTipLosses => 'Thử khu dễ hơn';

  @override
  String get tuTipTribHp => 'Hồi đầy Khí huyết trước';

  @override
  String get tuTipAccessory => 'Xem trang sức mới';

  @override
  String get mClose => 'Đóng';

  @override
  String get mBack => 'Quay lại';

  @override
  String get mLater => 'Để sau';

  @override
  String get mHp => 'Khí huyết';

  @override
  String get mQi => 'Linh khí';

  @override
  String mAlchemyN(String lvl) {
    return 'Luyện đan $lvl';
  }

  @override
  String mDungeonN(String n) {
    return 'Bí cảnh $n';
  }

  @override
  String mRegionN(String n) {
    return 'Vùng $n';
  }

  @override
  String get mWardPill => 'Tị Lôi Đan';

  @override
  String mWaitMin(String m) {
    return '~$m phút';
  }

  @override
  String mWaitMinShort(String m) {
    return '~${m}p';
  }

  @override
  String mWaitHm(String h, String m) {
    return '~${h}g ${m}p';
  }

  @override
  String get mWaitNever => '—';

  @override
  String get mRatingLow => 'Thấp';

  @override
  String get mRatingFair => 'Tạm';

  @override
  String get mRatingGood => 'Tốt';

  @override
  String get mRatingCertain => 'Chắc chắn';

  @override
  String mOrdinal(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'thứ nhất',
      '2': 'thứ hai',
      '3': 'thứ ba',
      '4': 'thứ tư',
      '5': 'thứ năm',
      '6': 'thứ sáu',
      '7': 'thứ bảy',
      '8': 'thứ tám',
      '9': 'thứ chín',
      'other': 'cuối cùng',
    });
    return '$_temp0';
  }

  @override
  String get btRealmBreakthrough => 'Đột phá cảnh giới';

  @override
  String btFromTo(String from, String to) {
    return '$from → $to';
  }

  @override
  String get btStep1Vessel => 'Bước 1 · Đan quan ải';

  @override
  String btQiCovers(String cost) {
    return '<b>Linh khí đủ chi phí</b> <s>· chi phí $cost</s>';
  }

  @override
  String btQiShort(String cost) {
    return '<b>Linh khí còn thiếu</b> <s>· chi phí $cost</s>';
  }

  @override
  String btQiHaveOk(String qi) {
    return 'Linh khí $qi ✓';
  }

  @override
  String btQiHave(String qi) {
    return 'Linh khí $qi';
  }

  @override
  String btGatePill(String name, String grade) {
    return '<b>Đan quan ải · $name</b> <s>$grade</s>';
  }

  @override
  String btGrade(String grade) {
    return '$grade';
  }

  @override
  String get btPillMissing => 'chưa có';

  @override
  String btOwned(String n) {
    return 'có ×$n';
  }

  @override
  String get btStep2Roll => 'Bước 2 · Thiên ý định đoạt';

  @override
  String get btSuccess => 'thành công';

  @override
  String get btNoRoll => 'Quan ải này không cần tung: đủ Linh khí là luôn mở.';

  @override
  String get btAdWatched => 'Đã xem QC';

  @override
  String get btWatchAd => 'Xem quảng cáo';

  @override
  String get btIfFails =>
      '<b>Nếu thất bại:</b> mất một nửa Linh khí đã bỏ vào, <j>+1 Cảm ngộ</j> cho lần sau. Giữ lại đan. Không bị thương.';

  @override
  String btIfSucceedsRealm(String target) {
    return '<b>Nếu thành công:</b> ngươi bước vào $target.';
  }

  @override
  String btIfSucceedsTrib(String trib, String last) {
    return '<r>Nếu thành công: Thiên kiếp $trib</r> sẽ đến$last. Chống đỡ bằng <b>Khí huyết hiện có</b>.';
  }

  @override
  String btLastStrike(String n, String mult) {
    return ' (đạo $n đánh $mult)';
  }

  @override
  String btHpLine(String hp, String max, String pct) {
    return 'Khí huyết $hp / $max · $pct';
  }

  @override
  String get btMayPostpone => 'Ngươi có thể hoãn lại và Luyện thể trước.';

  @override
  String get btAttempt => 'Thử Đột Phá';

  @override
  String get btAdLabel => 'Xem quảng cáo để +10% tỷ lệ thành công';

  @override
  String get btAdDone => '✓ +10%';

  @override
  String get btChanceFooter =>
      '2 đan tỷ lệ mỗi lần thử · đan quan ải không tính';

  @override
  String get btBaseChance => 'Tỷ lệ cơ bản';

  @override
  String btInsightN(String n) {
    return 'Cảm ngộ ×$n';
  }

  @override
  String btBodyPart(String stage) {
    return 'Luyện thể · $stage';
  }

  @override
  String get btAffix => 'Dòng trang sức';

  @override
  String btPillInUseLabel(String name, String bonus, String n) {
    return 'Đang dùng $name, $bonus, có $n. Chạm để đổi đan';
  }

  @override
  String get btInUse => 'Đang dùng';

  @override
  String get btPillAddLabel => 'Ô đan tỷ lệ trống. Chạm để thêm đan';

  @override
  String get btAddPill => 'Thêm đan';

  @override
  String btPillLockedLabel(String name, String bonus, String lvl) {
    return '$name, $bonus, chưa có. Luyện đan cấp $lvl';
  }

  @override
  String get neTitleQi => 'Không đủ Linh khí';

  @override
  String get neTitleHp => 'Không đủ Khí huyết';

  @override
  String get neSeal => '危险';

  @override
  String get neWillFail => 'Lần thử này sẽ thất bại.';

  @override
  String neCostsQi(String action, String dest, String cost, String have) {
    return '$action → $dest tốn <b>$cost Linh khí</b>. Ngươi có $have.';
  }

  @override
  String neCostsHp(String action, String dest, String cost, String have) {
    return '$action → $dest tốn <b>$cost Khí huyết</b>. Ngươi có $have.';
  }

  @override
  String get neCurrentVsRequired => 'Hiện có so với cần';

  @override
  String neMax(String max) {
    return 'Tối đa $max';
  }

  @override
  String neHave(String v) {
    return 'có $v';
  }

  @override
  String neCost(String v) {
    return 'tốn $v';
  }

  @override
  String get neWhatYouLose => 'Ngươi sẽ mất gì';

  @override
  String neDrainedQi(String have) {
    return '<b>Linh khí cạn về 0.</b> <m>$have hiện có sẽ mất; Linh khí tối đa và tầng giữ nguyên.</m>';
  }

  @override
  String neDrainedHp(String have) {
    return '<b>Khí huyết còn 1.</b> <m>$have hiện có sẽ mất; Khí huyết tối đa và trọng giữ nguyên.</m>';
  }

  @override
  String neStackQi(String rate, String atk, String time) {
    return '<c>+1 tầng Tẩu hỏa nhập ma</c> <m>·</m> <b>Tốc độ linh khí $rate · Công $atk</b> <m>· $time</m>';
  }

  @override
  String neStackHp(String rate, String def, String time) {
    return '<r>+1 tầng Nội thương</r> <m>·</m> <b>Tôi thể $rate · Thủ $def</b> <m>· $time</m>';
  }

  @override
  String neCarryQi(
    String n,
    String left,
    String total,
    String rate,
    String atk,
  ) {
    return 'Ngươi đang mang <b>×$n</b> (còn $left) → cộng lại <r>×$total: Tốc độ linh khí $rate · Công $atk</r>';
  }

  @override
  String neCarryHp(
    String n,
    String left,
    String total,
    String rate,
    String def,
  ) {
    return 'Ngươi đang mang <b>×$n</b> (còn $left) → cộng lại <r>×$total: Tôi thể $rate · Thủ $def</r>';
  }

  @override
  String get neRefillFirst => 'Nạp lại trước';

  @override
  String neMeditateLabel(String wait) {
    return 'Đả tọa để nạp lại, khoảng $wait';
  }

  @override
  String neTrainLabel(String wait) {
    return 'Luyện thể để nạp lại, khoảng $wait';
  }

  @override
  String get neMeditateRefill => 'Đả tọa nạp lại';

  @override
  String get neTrainRefill => 'Luyện thể nạp lại';

  @override
  String neQiPillLabel(String gain, String n) {
    return 'Dùng Hồi Khí Đan, hồi 50% Linh khí tối đa ($gain), có $n';
  }

  @override
  String neHealPillLabel(String gain, String n) {
    return 'Dùng Liệu Thương Đan, hồi 30% Khí huyết tối đa ($gain), có $n';
  }

  @override
  String get neUseQiPill => 'Dùng Hồi Khí Đan';

  @override
  String get neUseHealPill => 'Dùng Liệu Thương Đan';

  @override
  String nePlusQi(String v) {
    return '+$v Linh khí';
  }

  @override
  String nePlusHp(String v) {
    return '+$v Khí huyết';
  }

  @override
  String get neTryLabelQi =>
      'Vẫn thử: sẽ thất bại và nhận một tầng Tẩu hỏa nhập ma';

  @override
  String get neTryLabelHp => 'Vẫn thử: sẽ thất bại và nhận một tầng Nội thương';

  @override
  String get neTryAnyway => 'Vẫn thử';

  @override
  String get neTryNoteQi =>
      'Thất bại, cạn Linh khí, thêm tầng.\nKhông khuyến khích.';

  @override
  String get neTryNoteHp =>
      'Thất bại, Khí huyết còn 1, thêm tầng.\nKhông khuyến khích.';

  @override
  String get bsTitle => 'Đột phá luyện thể';

  @override
  String bsStep1(String cost) {
    return 'Bước 1 · Kiểm tra Khí huyết · tốn $cost';
  }

  @override
  String bsHpCovers(String cost) {
    return '<b>Khí huyết đủ chi phí</b> <s>· tốn $cost</s>';
  }

  @override
  String bsHpShort(String cost) {
    return '<b>Khí huyết còn thiếu</b> <s>· tốn $cost</s>';
  }

  @override
  String bsHave(String v) {
    return 'có $v';
  }

  @override
  String bsHpPct(String p) {
    return 'Khí huyết $p';
  }

  @override
  String get bsBlood => 'Máu';

  @override
  String get bsPill => 'Đan';

  @override
  String get bsStep2 => 'Bước 1 · Nguyên liệu đột phá';

  @override
  String get bsStep3 => 'Bước 2 · Những gì thay đổi';

  @override
  String bsDefMult(String m) {
    return 'Thủ ×$m';
  }

  @override
  String get bsMaxHp => 'Khí huyết tối đa';

  @override
  String get bsVisualSilver => 'Mạch bạc phát sáng khi luyện thể.';

  @override
  String get bsLeftStays => 'Khí huyết còn lại sau chi phí vẫn giữ trong bể.';

  @override
  String bsNoRoll(String rate, String def, String min) {
    return '<b>Không cần tung.</b> Có đủ nguyên liệu là luôn thành công, nếu Khí huyết trụ được suốt lần đột phá. Cạn kiệt: <r>Khí huyết còn 1 và +1 Nội thương</r> ($rate Tôi thể, $def Thủ, $min phút). Giữ lại nguyên liệu.';
  }

  @override
  String get bsTemper => 'Đột phá';

  @override
  String bsTemperNotReady(String reasons) {
    return 'Đột phá: chưa sẵn sàng. $reasons';
  }

  @override
  String bsHealLabel(String n) {
    return 'Dùng Liệu Thương Đan: hồi 30% Khí huyết tối đa, có $n';
  }

  @override
  String bsHealTag(String p) {
    return '+$p Khí huyết tối đa';
  }

  @override
  String bsTrainLabel(String wait) {
    return 'Luyện thể để nạp lại, khoảng $wait';
  }

  @override
  String bsTrainTag(String wait) {
    return 'Luyện thể $wait';
  }

  @override
  String bsGoBossLabel(String map, String boss) {
    return 'Đến $map và hạ $boss';
  }

  @override
  String get bsAllReady => 'Mọi thứ đã sẵn sàng · tôi luyện vượt qua';

  @override
  String bsFixFooter(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Sửa các mục đỏ để tấm biển sáng lên',
      two: 'Sửa cả hai mục đỏ để tấm biển sáng lên',
      one: 'Sửa mục đỏ để tấm biển sáng lên',
    );
    return '$_temp0';
  }

  @override
  String bsSourceMining(String lvl, String map) {
    return 'Khai khoáng $lvl · $map';
  }

  @override
  String bsSourceBoss(String boss, String map) {
    return '$boss, thủ lĩnh $map';
  }

  @override
  String bsSourceMarrow(String lvl) {
    return 'Luyện đan $lvl · loại đan luyện thể duy nhất';
  }

  @override
  String bsNeedMore(String n, String source) {
    return 'Cần thêm $n: $source';
  }

  @override
  String bsGoLabel(String map) {
    return 'Đến $map';
  }

  @override
  String get ruRealmReached => 'Đạt cảnh giới';

  @override
  String get ruBodyReached => 'Đạt giai đoạn luyện thể';

  @override
  String ruFromToTrib(String from, String to, String n) {
    return '$from → $to · Vượt Thiên kiếp $n';
  }

  @override
  String get ruQiRate => 'Tốc độ linh khí';

  @override
  String get ruMaxQi => 'Linh khí tối đa';

  @override
  String get ruMaxHp => 'Khí huyết tối đa';

  @override
  String get ruTempering => 'Tôi thể';

  @override
  String get ruExercise => 'Bài luyện';

  @override
  String get ruBath => 'Tắm thuốc';

  @override
  String get ruTribRewards => 'Thưởng thiên kiếp:';

  @override
  String ruEssence(String n) {
    return 'Lôi Tinh Hoa ×$n';
  }

  @override
  String ruJade(String n) {
    return 'Tiên ngọc ×$n';
  }

  @override
  String get ruNewPaths => 'Mở ra con đường mới';

  @override
  String ruMemory(String n) {
    return 'Mảnh Ký Ức $n';
  }

  @override
  String ruMemoryLabel(String n) {
    return 'Mảnh Ký Ức $n, mở nhật ký Tiền kiếp';
  }

  @override
  String get ruConsolidating => 'Đang củng cố…';

  @override
  String ruNewPoolQi(String a, String b) {
    return 'Bể mới $a / $b · Linh khí nạp đầy rồi mới tăng tiếp';
  }

  @override
  String ruNewPoolHp(String a, String b) {
    return 'Bể mới $a / $b · Khí huyết nạp đầy rồi mới tăng tiếp';
  }

  @override
  String get ruContinue => 'Tiếp tục';

  @override
  String get qdSeal => '走火';

  @override
  String get iiSeal => '内伤';

  @override
  String get qdTitle => 'Tẩu hỏa nhập ma';

  @override
  String get iiTitle => 'Nội thương';

  @override
  String get qdSub => 'Linh khí cuồng loạn trước khi kịp đột phá.';

  @override
  String get iiSub => 'Thân thể gục ngã trước khi kịp đột phá.';

  @override
  String get qdHadVsNeeded => 'Đã có so với cần';

  @override
  String qdHad(String v) {
    return 'có $v';
  }

  @override
  String qdNow(String v) {
    return '· giờ $v';
  }

  @override
  String qdNeeded(String v) {
    return 'cần $v';
  }

  @override
  String qdStack(String n) {
    return 'Tẩu hỏa nhập ma · tầng $n';
  }

  @override
  String iiStack(String n) {
    return 'Nội thương · tầng $n';
  }

  @override
  String qdRate(String r) {
    return 'Tốc độ linh khí $r';
  }

  @override
  String qdAtk(String a) {
    return ' · Công $a';
  }

  @override
  String iiRate(String r) {
    return 'Tôi thể $r';
  }

  @override
  String iiDef(String d) {
    return ' · Thủ $d';
  }

  @override
  String qdHeals(String time) {
    return 'Tự lành sau $time · không giới hạn số tầng';
  }

  @override
  String qdLeftLabel(String time) {
    return 'còn $time';
  }

  @override
  String qdSafe(String max) {
    return '<j>Tầng và Linh khí tối đa vẫn an toàn.</j> <m>Chỉ mất phần Linh khí đang có. Linh khí tối đa $max vẫn giữ mức tăng.</m>';
  }

  @override
  String iiSafe(String max) {
    return '<j>Trọng và Khí huyết tối đa vẫn an toàn.</j> <m>Chỉ mất phần Khí huyết đang có. Khí huyết tối đa $max vẫn giữ mức tăng.</m>';
  }

  @override
  String qdNextTime(String pct, String action) {
    return 'Lần sau: nạp đến <b>vạch $pct</b> trước khi chạm $action. Cảnh báo sẽ nhắc ngươi.';
  }

  @override
  String get qdWaysOut => 'Ba lối thoát';

  @override
  String qdCureLabel(String n) {
    return 'Chữa bằng Tục Mạch Đan, xóa mọi tầng, có $n';
  }

  @override
  String get qdCure => 'Chữa ngay';

  @override
  String qdMeditateLabel(String wait) {
    return 'Đả tọa để nạp lại, khoảng $wait với tốc độ bị giảm';
  }

  @override
  String iiTrainLabel(String wait) {
    return 'Luyện thể để nạp lại, khoảng $wait với tốc độ bị giảm';
  }

  @override
  String qdMeditateTag(String wait) {
    return 'Đả tọa $wait';
  }

  @override
  String iiTrainTag(String wait) {
    return 'Luyện thể $wait';
  }

  @override
  String qdQiPillTag(String p) {
    return '+$p Linh khí';
  }

  @override
  String get rfSeal => '未成';

  @override
  String get rfTitle => 'Thiên Đạo Từ Chối';

  @override
  String get rfSub => 'Lần này chưa được. Căn cơ của ngươi không tổn hại.';

  @override
  String get rfHalfLost => 'Mất một nửa chi phí';

  @override
  String rfLostQi(String v) {
    return '−$v Linh khí';
  }

  @override
  String rfQiCost(String qi, String cost) {
    return 'Linh khí $qi · chi phí $cost';
  }

  @override
  String rfNeeds(String v) {
    return 'cần $v để thử lại';
  }

  @override
  String rfInsight(String n) {
    return '+1 Cảm ngộ → ×$n';
  }

  @override
  String rfInsightNext(String p) {
    return '<b>$p</b> ở lần tung sau · dùng hết khi thành công';
  }

  @override
  String rfKept(String pill) {
    return 'Không bị thương · giữ $pill';
  }

  @override
  String get rfKeptNote => 'Giữ lại đan quan ải.';

  @override
  String get rfKeptSpentNote =>
      'Giữ đan quan ải; đan tỷ lệ đã dùng cho lần tung.';

  @override
  String rfNextRoll(String a, String b) {
    return 'Lần tung sau <j>$a</j> <m>· $b với đan tỷ lệ mới</m>';
  }

  @override
  String get rfTryAgain => 'Thử lại';

  @override
  String rfTryLabel(String need) {
    return 'Thử lại: chưa được, cần $need Linh khí';
  }

  @override
  String rfQiChip(String qi) {
    return 'Linh khí $qi';
  }

  @override
  String rfQiPillTag(String p) {
    return '+$p Linh khí tối đa';
  }

  @override
  String get tribSeal => '天劫';

  @override
  String get tribTitle => 'Thiên Kiếp';

  @override
  String tribSub(String num, String name, String from, String into) {
    return '$num · $name · $from → $into';
  }

  @override
  String tribStrikesLabel(String n) {
    return '$n đạo sét';
  }

  @override
  String get tribStrikes => 'đạo sét';

  @override
  String tribHeroLabel(String name) {
    return '$name chờ trên đỉnh núi';
  }

  @override
  String tribRealmBody(String realm, String body) {
    return '$realm · $body';
  }

  @override
  String get tribPending => 'Đột phá đang chờ';

  @override
  String get tribAsksLabel => 'Đề xuất so với chỉ số của ngươi';

  @override
  String get tribAsks => 'Trời đòi hỏi';

  @override
  String get tribNeeded => 'Cần';

  @override
  String get tribYours => 'Của ngươi';

  @override
  String get tribMaxHp => 'Khí huyết tối đa';

  @override
  String get tribResist => 'Kháng Lôi';

  @override
  String tribDamageOnly(String dmg) {
    return 'ước tính tổng $dmg sát thương';
  }

  @override
  String tribResistLine(String parts, String dmg) {
    return 'Kháng: $parts · ước tính tổng $dmg sát thương';
  }

  @override
  String get tribPoolsLabel => 'Trận này dùng bể hiện có của ngươi';

  @override
  String get tribNotFull => 'chưa đầy';

  @override
  String get tribSpentGate => 'đã dùng cho quan ải';

  @override
  String tribSurvival(String rating, String pct) {
    return 'Khả năng sống sót từ Khí huyết <r>hiện có</r>. Luyện thể đầy trước thì thành <j>$rating · $pct</j>.';
  }

  @override
  String get tribSurvivalFull => 'Khả năng sống sót từ Khí huyết <j>đầy</j>.';

  @override
  String get tribReward => 'Phần thưởng';

  @override
  String tribRewardLine(String e, String j) {
    return 'Tinh hoa ×$e · $j Tiên ngọc';
  }

  @override
  String get tribFace => 'Đối Mặt Thiên Đạo';

  @override
  String tribFaceSub(String hp, String rating) {
    return 'với $hp Khí huyết · $rating';
  }

  @override
  String tribRetryIn(String time) {
    return 'Thử lại sau $time · hoặc xem quảng cáo';
  }

  @override
  String get tribFaceLabel => 'Đối mặt Thiên đạo: bắt đầu thiên kiếp ngay';

  @override
  String get tribPostponeLabel =>
      'Hoãn và nạp lại: Lịch trình một chạm, Luyện thể đến đầy rồi Đả tọa đến đầy';

  @override
  String get tribPostpone => 'Hoãn & nạp lại';

  @override
  String get tribPostponeSub =>
      'Lịch trình: Luyện thể đến đầy → Đả tọa đến đầy';

  @override
  String tribHealLabel(String n) {
    return 'Dùng Liệu Thương Đan ngay, có $n';
  }

  @override
  String tribLossRule(String min, String retry) {
    return 'Thua: chỉ Nội thương ($min phút) · cảnh giới vẫn chờ · thử lại sau $retry phút / QC';
  }

  @override
  String f22HeroLabel(String name, String n) {
    return '$name gồng mình chịu đạo sét $n';
  }

  @override
  String f22StrikeOf(String a, String n) {
    return 'Đạo sét $a trên $n';
  }

  @override
  String get f22Strike => 'Đạo sét';

  @override
  String f22Of(String n) {
    return 'trên $n';
  }

  @override
  String f22HudLabel(String name, String hp, String max, String qi) {
    return '$name, Khí huyết $hp trên $max, Linh khí $qi';
  }

  @override
  String f22Qi(String p) {
    return 'Linh khí $p';
  }

  @override
  String f22HealAuto(String p) {
    return 'Tự dùng Liệu Thương Đan ở $p';
  }

  @override
  String f22Won(String realm) {
    return 'Thiên đạo khuất phục · $realm mở ra';
  }

  @override
  String get f22Survival => 'Sống sót';

  @override
  String get f22AtRisk => 'Nguy hiểm';

  @override
  String get f22OnTrack => 'Ổn định';

  @override
  String f22Rest(String range, String dmg, String last) {
    return 'đạo $range ước tính <v>$dmg</v>$last';
  }

  @override
  String f22LastX(String m) {
    return ' (cuối $m)';
  }

  @override
  String get f22Falls => 'Khí huyết về 0 · hồi ngay';

  @override
  String f22Ends(String hp) {
    return 'Kết thúc với ~$hp Khí huyết';
  }

  @override
  String f22HealFires(String p, String v) {
    return 'dưới $p sẽ tự dùng Liệu Thương Đan (+$v)';
  }

  @override
  String f22HealLabel(String n, String p) {
    return 'Dùng Liệu Thương Đan ngay, có $n, tự dùng ở $p Khí huyết';
  }

  @override
  String f22Footer(String ord, String realm) {
    return 'Vượt qua đạo sét $ord là $realm mở ra · trời chỉ phán xét mình ngươi, linh sủng chờ bên dưới';
  }

  @override
  String get f22Lost => 'Bị đánh gục';

  @override
  String f22LostSub(String time) {
    return 'Nội thương · cảnh giới vẫn chờ · thử lại sau $time';
  }

  @override
  String unDialogLabel(String name) {
    return 'Đã mở $name';
  }

  @override
  String get unSeal => '解锁';

  @override
  String unNew(String name) {
    return 'Mới: $name';
  }

  @override
  String unAt(String realm, String level) {
    return 'MỞ Ở $realm $level';
  }

  @override
  String get unGoThere => 'Đến đó';

  @override
  String unAlso(String at) {
    return 'Cũng mở ở $at';
  }

  @override
  String get unDescRoutines =>
      'Nối Chiến đấu, Luyện thể và Đả tọa thành vòng lặp chạy cả khi ngươi vắng mặt.';

  @override
  String get unDescCombat =>
      'Đánh yêu thú trên bản đồ lấy Linh thạch, trang bị và nguyên liệu. Hai mươi trận thắng quét sạch một khu.';

  @override
  String get unDescPavilion =>
      'Tiệm kiếm thay hàng mỗi 6 giờ. Dùng Linh thạch mua kiếm và bí tịch.';

  @override
  String get unDescBody =>
      'Luyện thể: Khí huyết tăng khi luyện, mỗi giai đoạn làm Thủ cứng hơn.';

  @override
  String get unDescAlchemy =>
      'Luyện đan từ linh thảo: đan trị thương, hồi linh khí và đan trợ đột phá.';

  @override
  String get unDescForging =>
      'Cường hóa, chế tác và phân giải trang bị ở lò rèn.';

  @override
  String get unDescDungeon =>
      'Quét sạch các đợt và thủ lĩnh Linh Mạch Động lấy khoáng, tinh thạch và trang bị.';

  @override
  String get unDescRebirth =>
      'Chưa vội. Luân hồi khi tiến độ chậm lại: bắt đầu lại với Nhân quả cho đặc ân vĩnh viễn.';

  @override
  String get unDescTribulations =>
      'Từ Kim Đan trở đi, Thiên đạo thử thách mỗi lần đột phá bằng sấm sét. Khí huyết, Thủ và kháng quyết định.';

  @override
  String get unFindRoutines =>
      'Sau này tìm ở ô ⟳ cạnh Chiến đấu · Tu luyện · Luyện thể.';

  @override
  String get unFindCombat => 'Sau này tìm ở ô Chiến đấu và Bản đồ.';

  @override
  String get unFindShop => 'Sau này tìm trong Cửa hàng.';

  @override
  String get unFindBody => 'Sau này tìm ở ô Luyện thể cạnh Tu luyện.';

  @override
  String get unFindAlchemy => 'Sau này tìm ở biểu tượng Luyện đan bên trái.';

  @override
  String get unFindForge => 'Sau này tìm ở màn Trang bị.';

  @override
  String get unFindMap => 'Sau này tìm trên Bản đồ.';

  @override
  String get unFindRebirth => 'Sau này tìm ở biểu tượng Luân hồi bên phải.';

  @override
  String get unFindTribulations =>
      'Đến sau một lần tung thành công ở quan ải cảnh giới.';

  @override
  String get unDescWoodcutting =>
      'Đốn linh mộc lấy gỗ: củi luyện đan, công thức Rèn và linh thảo hiếm.';

  @override
  String get unDescFishing =>
      'Câu cá ở linh thủy để nấu ăn và lấy ngọc trai hiếm làm trang sức.';

  @override
  String get unDescCooking =>
      'Nấu cá và ngũ cốc thành món ăn tăng sức mạnh, và thức ăn cho linh sủng.';

  @override
  String get unFindWorkers => 'Sau này tìm ở biểu tượng Luyện đan → Tạp dịch.';

  @override
  String get unPreset => 'Mẫu · Lịch Luyện Trưởng Thành';

  @override
  String unUntilHp(String p) {
    return 'đến khi Khí huyết < $p';
  }

  @override
  String get unUntilFull => 'đến khi Khí huyết đầy';

  @override
  String get unFor1h => 'trong 1 giờ';

  @override
  String get unMeditate => 'Đả tọa';

  @override
  String get unRepeats => 'Lặp lại · không bao giờ đột phá hay khởi thiên kiếp';

  @override
  String get grToast => 'Đã mở nơi tu luyện';

  @override
  String grToastSub(String name, String verb, String mult) {
    return '$name · $verb $mult';
  }

  @override
  String get grMeditate => 'Đả tọa';

  @override
  String get grTrain => 'Luyện thể';

  @override
  String grDialogLabel(String name) {
    return 'Đã mở $name';
  }

  @override
  String get grMeditationSite => 'Nơi tĩnh tu';

  @override
  String get grTrainingGround => 'Diễn võ trường';

  @override
  String grKindElement(String kind, String el) {
    return '$kind · $el';
  }

  @override
  String grKindFocus(String kind, String ex) {
    return '$kind · $ex';
  }

  @override
  String get grMinRealm => 'Cảnh giới tối thiểu';

  @override
  String get grUpkeep => 'Phí duy trì';

  @override
  String get grFree => 'Miễn phí';

  @override
  String grPerHour(String v) {
    return '$v/giờ';
  }

  @override
  String get grAffinity => 'Tương hợp';

  @override
  String grAffinityValue(String el, String p) {
    return '$el $p';
  }

  @override
  String get grFocus => 'Trọng tâm';

  @override
  String grFocusValue(String p) {
    return '$p EXP';
  }

  @override
  String get grCompared => 'So với nơi hiện tại';

  @override
  String grRate(String v) {
    return '$v/giây';
  }

  @override
  String grQiWhile(String a, String b) {
    return 'Linh khí khi đả tọa · $a → $b';
  }

  @override
  String grHpWhile(String a, String b) {
    return 'Tôi thể khi luyện · $a → $b';
  }

  @override
  String grHintNone(String method, String el, String p) {
    return 'Tâm pháp <b>$method</b> không có nguyên tố. Học tâm pháp hệ $el để thêm $p ở đây.';
  }

  @override
  String grHintMatch(String method, String p) {
    return 'Tâm pháp <b>$method</b> hợp với nơi này: đã tính $p.';
  }

  @override
  String grHintOther(String method, String mel, String el, String p) {
    return 'Tâm pháp <b>$method</b> ($mel) không hợp. Tâm pháp hệ $el thêm $p ở đây.';
  }

  @override
  String grHintFocus(String ex, String p) {
    return 'Luyện <b>$ex</b> ở đây được $p EXP thuần thục.';
  }

  @override
  String get grUseNow => 'Dùng ngay';

  @override
  String get grUseNowNote => 'Dùng ngay mở bản đồ với bộ lọc Đả tọa.';

  @override
  String get grUseNowNoteTrain => 'Dùng ngay mở bản đồ với bộ lọc Luyện thể.';

  @override
  String toastBtDetail(String m) {
    return 'Đột phá · Công $m';
  }

  @override
  String toastTemperDetail(String m) {
    return 'Đột phá · Thủ $m';
  }

  @override
  String get toastAuto => 'Tự động';

  @override
  String get tipBetterSite => 'Mở nơi tĩnh tu tốt hơn';

  @override
  String get tipBetterGround => 'Mở nơi tu luyện tốt hơn';

  @override
  String get tipSwitch => 'Đổi';

  @override
  String get tipBodyWeak => 'Thân thể yếu · luyện thể trước';

  @override
  String get toastQuestDone => 'Xong nhiệm vụ';

  @override
  String get toastClaim => 'Nhận';

  @override
  String toastUnlocked(String name) {
    return 'Đã mở $name';
  }

  @override
  String get toastHonourDone => 'Đạt vinh dự';

  @override
  String toastQuestLabel(String quest) {
    return 'Đã xong $quest, chạm để nhận';
  }

  @override
  String lfFurnaceToast(String name, String success) {
    return '$name · +$success% thành công';
  }

  @override
  String lfLockToast(String realm) {
    return 'Mở ở $realm 1';
  }

  @override
  String lfAutoSalvageToast(String n, String max) {
    return 'Tự phân giải $n/$max';
  }

  @override
  String get lfLockedToast => 'Đã khóa · không phân giải';

  @override
  String get lfStep4Toast => 'Cần Lịch Trình Tự Giác';

  @override
  String get qsTitle => 'Nhiệm vụ';

  @override
  String qsResetsIn(String t) {
    return 'Làm mới sau $t';
  }

  @override
  String get qsTabDaily => 'Hằng ngày';

  @override
  String get qsTabWeekly => 'Hằng tuần';

  @override
  String get qsTabPath => 'Tu Tiên Lộ';

  @override
  String get qsTabHonours => 'Vinh dự';

  @override
  String get qsDailyMerit => 'Công huân ngày';

  @override
  String qsMeritDone(String n, String of) {
    return 'Xong $n / $of';
  }

  @override
  String qsRerollFree(String n) {
    return 'Đổi · $n miễn phí';
  }

  @override
  String get qsRerollAd => 'Đổi · QC';

  @override
  String get qsRerollNone => 'Hết lượt đổi';

  @override
  String get qsRerollPick => 'Chạm › để đổi';

  @override
  String get qsRerollCancel => 'Tắt đổi nhiệm vụ';

  @override
  String get qsOpen => 'Mở!';

  @override
  String qsMerit5(String jade) {
    return '5/5 · +$jade Tiên ngọc · +1 điểm';
  }

  @override
  String get qsMerit3 => '3/5';

  @override
  String get qsOpenChest3 => 'Mở rương 3 nhiệm vụ';

  @override
  String get qsOpenChest5 => 'Mở rương 5 nhiệm vụ';

  @override
  String get qsWeeklyChest => 'Rương Tuần';

  @override
  String qsWeeklyNext(String pts, String reward) {
    return 'Mốc $pts điểm: $reward · 1 điểm mỗi ngày trọn';
  }

  @override
  String get qsWeeklyAll => 'Đã đạt mọi rương · 1 điểm mỗi ngày trọn';

  @override
  String qsWeeklyReady(String pts) {
    return 'Rương $pts điểm sẵn sàng · chạm để mở';
  }

  @override
  String qsChestTier(String pts) {
    return '$pts điểm';
  }

  @override
  String qsPathLabel(String c, String i, String n) {
    return 'Tu Tiên Lộ · Chương $c · $i/$n';
  }

  @override
  String get qsPathDone => 'Tu Tiên Lộ · đã xong mọi chương';

  @override
  String get qsPathDoneLine => 'Con đường còn tiếp nối sau Hư Không';

  @override
  String qsChapter(String n, String name) {
    return 'Chương $n · $name';
  }

  @override
  String get qsChapterReward => 'Thưởng chương';

  @override
  String qsStepReward(String n) {
    return 'Mỗi bước: Tiên ngọc ×$n';
  }

  @override
  String get qsClaimAll => 'Nhận hết';

  @override
  String get qsClaim => 'Nhận thưởng';

  @override
  String qsGoTo(String where) {
    return 'Đến $where';
  }

  @override
  String qsLockedDaily(String at) {
    return 'Nhiệm vụ hằng ngày mở ở $at';
  }

  @override
  String qsLockedHonours(String at) {
    return 'Vinh dự mở ở $at';
  }

  @override
  String get qsLockedNote => 'Những gì ngươi đạt được trước đó vẫn được giữ.';

  @override
  String get qsClaimed => 'Đã nhận';

  @override
  String qsGot(String what) {
    return 'Đã nhận: $what';
  }

  @override
  String qsDqQi3(String n) {
    return 'Đột phá $n tầng linh khí';
  }

  @override
  String qsDqTap(String n) {
    return 'Chạm tu sĩ $n lần';
  }

  @override
  String qsDqKill(String n) {
    return 'Hạ $n yêu thú';
  }

  @override
  String qsDqBoss(String n) {
    return 'Hạ thủ lĩnh bản đồ $n lần';
  }

  @override
  String get qsDqOffline => 'Nhận thu hoạch ngoại tuyến một lần';

  @override
  String qsDqMine(String n) {
    return 'Đào $n khoáng thạch';
  }

  @override
  String qsDqPills(String n) {
    return 'Luyện $n viên đan';
  }

  @override
  String qsDqBody(String n) {
    return 'Lên một trọng hoặc $n thuần thục';
  }

  @override
  String get qsDqBath => 'Dùng một lần Tắm Thuốc';

  @override
  String qsDqEnhance(String n) {
    return 'Cường hóa trang bị $n lần';
  }

  @override
  String qsDqSalvage(String n) {
    return 'Phân giải $n món';
  }

  @override
  String qsDqWood(String n) {
    return 'Đốn $n gỗ';
  }

  @override
  String qsDqDungeon(String n) {
    return 'Vào bí cảnh $n lượt';
  }

  @override
  String qsDqFish(String n) {
    return 'Câu $n con cá';
  }

  @override
  String qsDqCook(String n) {
    return 'Nấu $n món';
  }

  @override
  String qsDqTower(String n) {
    return 'Leo $n tầng Tháp Thử Luyện';
  }

  @override
  String qsDqPet(String n) {
    return 'Cho linh sủng ăn $n lần';
  }

  @override
  String qsDqField(String n) {
    return 'Thu hoạch $n ô Linh điền';
  }

  @override
  String get qsDqAttempt => 'Thử một quan ải hoặc Thiên kiếp';

  @override
  String get qsDqSect => 'Cống hiến cho tông môn một lần';

  @override
  String qsDqRestore(String n) {
    return 'Dùng $n đan hồi phục';
  }

  @override
  String qpReach(String realm) {
    return 'Đạt $realm';
  }

  @override
  String qpKillsOn(String n, String map) {
    return 'Hạ $n yêu thú ở $map';
  }

  @override
  String get qpEquipSword => 'Mua hoặc trang bị một thanh kiếm';

  @override
  String qpExercise(String exercise) {
    return 'Bắt đầu $exercise';
  }

  @override
  String qpMine(String n, String ore) {
    return 'Đào $n $ore';
  }

  @override
  String qpBoss(String boss) {
    return 'Hạ $boss';
  }

  @override
  String qpCraftFirst(String pill) {
    return 'Luyện viên $pill đầu tiên';
  }

  @override
  String qpCraft(String pill) {
    return 'Luyện một $pill';
  }

  @override
  String get qpForge => 'Rèn một món';

  @override
  String qpDungeon(String dungeon) {
    return 'Vượt $dungeon một lần';
  }

  @override
  String qpBody(String stage) {
    return 'Luyện thành $stage';
  }

  @override
  String qpTrib(String n) {
    return 'Vượt Thiên kiếp $n';
  }

  @override
  String qpSkill(String skill, String n) {
    return 'Đạt $skill $n';
  }

  @override
  String qpTower(String n) {
    return 'Vượt Tháp Thử Luyện tầng $n';
  }

  @override
  String get qpViewRebirth => 'Xem màn Luân hồi';

  @override
  String get hnFromAch => 'TỪ THÀNH TỰU';

  @override
  String hnQiTotal(String pct) {
    return '+$pct% Linh khí';
  }

  @override
  String hnAll(String n, String of) {
    return 'Tất cả · $n/$of';
  }

  @override
  String hnCatCount(String name, String n, String of) {
    return '$name $n/$of';
  }

  @override
  String get hnCatCultivation => 'Tu luyện';

  @override
  String get hnCatBody => 'Thân thể';

  @override
  String get hnCatRebirth => 'Luân hồi';

  @override
  String get hnCatCombat => 'Chiến đấu';

  @override
  String get hnCatGear => 'Trang bị';

  @override
  String get hnCatSkills => 'Kỹ năng';

  @override
  String get hnCatCollection => 'Sưu tầm';

  @override
  String get hnCatSocial => 'Xã hội';

  @override
  String get hnDone => 'Xong!';

  @override
  String hnActive(String bonus) {
    return '$bonus đang hiệu lực';
  }

  @override
  String get hnFooter =>
      'Thưởng thành tựu là vĩnh viễn và giữ qua Luân hồi. Tất cả cộng lại đạt +300% Linh khí.';

  @override
  String hnClaimLabel(String bonus) {
    return 'Nhận: $bonus';
  }

  @override
  String get hnKindPermanent => 'VĨNH VIỄN';

  @override
  String get hnKindBreakthrough => 'ĐỘT PHÁ';

  @override
  String get hnKindOnce => 'MỘT LẦN';

  @override
  String get hnKindUnlock => 'MỞ KHÓA';

  @override
  String get hnTitles => 'Danh hiệu';

  @override
  String get hnTitleNone => 'Không danh hiệu';

  @override
  String get hnTitleOn => 'Đang dùng';

  @override
  String hnTitleEarned(String title) {
    return 'Danh hiệu mới: $title';
  }

  @override
  String hnAchDone(String name) {
    return 'Thành tựu: $name';
  }

  @override
  String get rkTitle => 'Xếp hạng';

  @override
  String get rkGlobal => 'Toàn cầu';

  @override
  String get rkTabRealm => 'Cảnh giới';

  @override
  String get rkTabPower => 'Lực chiến';

  @override
  String get rkTabTower => 'Tháp Thử Luyện';

  @override
  String rkSeason(String n) {
    return 'Mùa $n';
  }

  @override
  String rkEndsIn(String time) {
    return '· hết sau $time';
  }

  @override
  String get rkThisWeek => 'Tuần này';

  @override
  String rkResetsIn(String time) {
    return '· làm mới sau $time';
  }

  @override
  String get rkAllTime => 'Mọi thời';

  @override
  String get rkAllTimeSub => '· cảnh giới cao nhất từng đạt';

  @override
  String get rkOfflineTag => '· ngoại tuyến';

  @override
  String rkRewards(String a, String b) {
    return 'Top 100: khung danh hiệu + <j>Tiên ngọc ×$a</j> · Top 1,000: <j>Tiên ngọc ×$b</j>';
  }

  @override
  String get rkRewardsRealm => 'Top 100: khung danh hiệu';

  @override
  String get rkRewardsTower =>
      'Top 10: <j>Khung Tháp Chủ</j> · Top 100: danh hiệu Tháp Chủ';

  @override
  String get rkYou => 'NGƯƠI';

  @override
  String rkToday(String n) {
    return '▲$n hôm nay';
  }

  @override
  String get rkNoTitle => 'Không danh hiệu';

  @override
  String get rkFooter =>
      'Xếp hạng chỉ lấy từ bản lưu đám mây đã xác thực. Lọc bạn bè sẽ có cùng Tông môn.';

  @override
  String get rkLoading => 'Đang đọc Thiên Bảng…';

  @override
  String get rkLoadingSub => 'Điểm của ngươi ở bên dưới.';

  @override
  String get rkOffline => 'Xếp hạng cần kết nối mạng';

  @override
  String get rkOfflineSub =>
      'Điểm của ngươi ở bên dưới. Bảng sẽ tải khi ngươi trực tuyến.';

  @override
  String get rkEmpty => 'Chưa có ai trên bảng';

  @override
  String get rkEmptySub => 'Lần lưu đám mây kế tiếp sẽ đưa ngươi lên bảng này.';

  @override
  String get rkEmptyTowerSub =>
      'Vượt một tầng tuần này; lần lưu đám mây tới sẽ xếp hạng ngươi.';

  @override
  String get rkPending => 'Đang kiểm tra tiến độ mới nhất';

  @override
  String get rkNameHidden => 'Tên bị ẩn · chạm để đổi';

  @override
  String rkYouLabel(String rank, String score) {
    return 'Hạng của ngươi: $rank, $score. Chạm để đổi tên trên bảng xếp hạng.';
  }

  @override
  String get rkNameTitle => 'Tên ngươi trên bảng xếp hạng';

  @override
  String get rkNameSub =>
      'Tên tu sĩ, hiện trên mọi bảng: 2 đến 16 chữ cái (được dùng dấu cách, \' và -).';

  @override
  String get rkNameField => 'Tên';

  @override
  String get rkNameSave => 'Lưu';

  @override
  String get rkNameCancel => 'Hủy';

  @override
  String get rkNameErrLength => 'Từ 2 đến 16 chữ cái';

  @override
  String get rkNameErrChars => 'Chỉ chữ cái, dấu cách, \' và -';

  @override
  String get rkNameErrBlocked => 'Tên này không thể hiện trên bảng xếp hạng';

  @override
  String get rkNameErrOffline =>
      'Không liên lạc được Thiên Đình. Hãy thử lại sau.';

  @override
  String rkFloor(String n) {
    return 'T$n';
  }

  @override
  String rkRowLabel(String rank, String name, String score) {
    return 'Hạng $rank: $name, $score';
  }

  @override
  String get mlTitle => 'Thư';

  @override
  String mlStatus(String u, String c) {
    return '$u chưa đọc · $c chưa nhận';
  }

  @override
  String mlFrom(String who, String when) {
    return 'Từ $who · $when';
  }

  @override
  String mlAttachments(String n) {
    return 'Đính kèm · $n';
  }

  @override
  String mlExpiresIn(String t) {
    return 'Hết hạn sau $t';
  }

  @override
  String get mlVanish => 'Thư chưa nhận sẽ biến mất cùng quà.';

  @override
  String get mlClaim => 'Nhận';

  @override
  String mlClaimedAgo(String t) {
    return 'đã nhận $t';
  }

  @override
  String mlPage(String i, String n) {
    return '— $i trên $n —';
  }

  @override
  String get mlEmpty => 'Không có thư';

  @override
  String get mlEmptySub =>
      'Quà của Trưởng lão, thưởng nhiệm vụ sót và quà sự kiện sẽ đến đây.';

  @override
  String mlDaysAgo(String n) {
    return '$n ngày trước';
  }

  @override
  String get mlDayAgo => '1 ngày trước';

  @override
  String mlHoursAgo(String n) {
    return '$n giờ trước';
  }

  @override
  String get mlJustNow => 'vừa xong';

  @override
  String get mlUnread => 'Chưa đọc';

  @override
  String mlOpenLetter(String title) {
    return 'Mở thư: $title';
  }

  @override
  String get mlStones => 'Linh thạch';

  @override
  String mlJade(String n) {
    return 'Tiên ngọc ×$n';
  }

  @override
  String mlInsight(String n) {
    return 'Cảm ngộ ×$n';
  }

  @override
  String get mlTemper => 'Tôi thể bộc phát';

  @override
  String get mlEarthGear => 'Trang bị Địa phẩm';

  @override
  String get mlHeavenGear => 'Trang bị Thiên phẩm';

  @override
  String get mlSpiritSword => 'Kiếm Linh phẩm';

  @override
  String get mlEarthTalisman => 'Phù lục Địa phẩm';

  @override
  String mlKarma(String n) {
    return 'Nhân quả ×$n';
  }

  @override
  String qsRebirthUnclaimed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n phần thưởng nhiệm vụ chưa nhận',
      one: '1 phần thưởng nhiệm vụ chưa nhận',
    );
    return '$_temp0';
  }

  @override
  String get tapToGatherQi => 'Chạm để tụ Linh khí';

  @override
  String get tapToTrainFaster => 'Chạm để luyện nhanh hơn';

  @override
  String get breakthrough => 'Đột phá';

  @override
  String get temperThrough => 'Đột phá';

  @override
  String toDestination(String target) {
    return '→ $target';
  }

  @override
  String zoneReset(String zone, int wins) {
    return 'Thất bại · $zone về 0/$wins';
  }

  @override
  String get menu => 'Menu';

  @override
  String get buyJade => 'Mua Tiên ngọc';

  @override
  String profileOpen(String name, String realm) {
    return '$name, $realm. Mở tổng quan nhân vật';
  }

  @override
  String get railMap => 'Bản đồ';

  @override
  String get railAlchemy => 'Luyện đan';

  @override
  String get railGear => 'Trang bị';

  @override
  String get railPets => 'Linh sủng';

  @override
  String get railMail => 'Thư';

  @override
  String get railStarter => 'Tân thủ';

  @override
  String get railQuests => 'Nhiệm vụ';

  @override
  String get railShop => 'Cửa hàng';

  @override
  String get railEvent => 'Sự kiện';

  @override
  String get railRebirth => 'Luân hồi';

  @override
  String get railRanks => 'Xếp hạng';

  @override
  String get tagBestValue => 'Đáng giá nhất!';

  @override
  String get tagFree => 'MIỄN PHÍ';

  @override
  String realmShort(String realm, String level) {
    return '$realm $level';
  }

  @override
  String lockedUntil(String system, String when) {
    return '$system, khóa đến $when';
  }

  @override
  String get comingSoonBody => 'Tính năng này sẽ mở trong bản cập nhật tới.';

  @override
  String get nextGoal => 'Mục tiêu kế';

  @override
  String get goalGo => 'Đi!';

  @override
  String goalDefeatBoss(String boss) {
    return 'Hạ\n$boss';
  }

  @override
  String goalClearZone(String zone, String map) {
    return 'Quét sạch $zone\nở $map';
  }

  @override
  String goalReachBattle(String target) {
    return 'Đạt $target\nđể chiến đấu';
  }

  @override
  String goalReachRealm(String realm) {
    return 'Đạt\n$realm';
  }

  @override
  String goalReward(String n) {
    return '×$n';
  }

  @override
  String goalLabel(String goal, String progress) {
    return 'Mục tiêu kế: $goal, $progress. Đi';
  }

  @override
  String qiPerSecond(String rate) {
    return '+$rate Linh khí/giây';
  }

  @override
  String poolOfMax(String max) {
    return '/ $max';
  }

  @override
  String qiGaugeLabel(String current, String max) {
    return 'Linh khí $current trên tối đa $max';
  }

  @override
  String hpGaugeLabel(String current, String max) {
    return 'Khí huyết $current trên tối đa $max';
  }

  @override
  String meditateGroundLabel(String ground, String rate, String mult) {
    return 'Nơi tĩnh tu: $ground, $rate Linh khí mỗi giây, $mult. Mở bản đồ với bộ lọc Đả tọa';
  }

  @override
  String get breakthroughGlyph => '突破';

  @override
  String breakthroughLabel(String target) {
    return 'Đột phá lên $target';
  }

  @override
  String get auto => 'Tự động';

  @override
  String get autoOff => 'Tắt tự động';

  @override
  String autoLabel(String state) {
    return 'Lịch trình: $state';
  }

  @override
  String get routineOn => 'đang chạy';

  @override
  String get routineOff => 'tắt';

  @override
  String get heroTapLabel => 'Tu sĩ của ngươi. Chạm để tụ Linh khí';

  @override
  String get tileBattle => 'Chiến đấu';

  @override
  String get tileCultivate => 'Tu luyện';

  @override
  String get tileTrain => 'Luyện thể';

  @override
  String zoneChip(String map, String zone) {
    return '$map K$zone';
  }

  @override
  String bossChip(String map) {
    return 'Thủ lĩnh $map';
  }

  @override
  String tileBattleLabel(String where) {
    return 'Chiến đấu: $where';
  }

  @override
  String tileCultivateLabel(String ground, String mult) {
    return 'Tu luyện: $ground $mult';
  }

  @override
  String tileTrainLabel(String ground, String mult) {
    return 'Luyện thể: $ground $mult';
  }

  @override
  String get temperGlyph => '炼体';

  @override
  String temperLabel(String target) {
    return 'Đột phá lên $target';
  }

  @override
  String layerOfNine(String n) {
    return 'Trọng $n / 9';
  }

  @override
  String layerOfNineLabel(String n) {
    return 'Trọng $n trên 9';
  }

  @override
  String temperRate(String rate) {
    return '+$rate/giây';
  }

  @override
  String temperRateLabel(String rate) {
    return 'Tôi thể mỗi giây, $rate. Chạm để xem nguồn';
  }

  @override
  String stageTempered(String stage) {
    return '$stage, đã luyện thành';
  }

  @override
  String stageCurrent(String stage) {
    return '$stage, giai đoạn hiện tại';
  }

  @override
  String stageNextLocked(String stage) {
    return '$stage, giai đoạn kế, chưa mở';
  }

  @override
  String get mortalBody => 'Phàm Thể';

  @override
  String masteryChip(String level) {
    return 'M$level';
  }

  @override
  String exerciseLabel(String name, String level) {
    return '$name, thuần thục $level';
  }

  @override
  String exerciseActiveLabel(String name, String level) {
    return '$name, đang luyện, thuần thục $level';
  }

  @override
  String get exerciseFocusSuffix => 'bài trọng tâm ở đây: +50% EXP thuần thục';

  @override
  String exerciseLocked(String name, String stage) {
    return '$name, mở ở $stage';
  }

  @override
  String bathActiveChip(String mult, String min) {
    return '×$mult · ${min}p';
  }

  @override
  String bathActiveLabel(String name, String mult, String min) {
    return '$name đang hiệu lực: ×$mult Tôi thể, còn $min phút';
  }

  @override
  String ownedChip(String n) {
    return '×$n';
  }

  @override
  String ownedLabel(String name, String n) {
    return '$name, có $n';
  }

  @override
  String bloodGateWarning(String name) {
    return 'Cần $name cho lần đột phá giai đoạn tới. Hãy giữ lại cho quan ải.';
  }

  @override
  String trainGroundLabel(String ground, String mult) {
    return 'Diễn võ trường: $ground, $mult Tôi thể. Mở bản đồ với bộ lọc Luyện thể';
  }

  @override
  String get trainHeroTapLabel => 'Tu sĩ của ngươi. Chạm để luyện nhanh hơn';

  @override
  String injuriesLabel(String n) {
    return 'Thương thế ×$n. Chạm để xem từng tầng và thời gian';
  }

  @override
  String get chBack => 'Quay lại';

  @override
  String get chClose => 'Đóng';

  @override
  String get chNavOverview => 'Tổng quan';

  @override
  String get chNavEquipment => 'Trang bị';

  @override
  String get chNavTechniques => 'Công pháp';

  @override
  String get chNavBag => 'Túi đồ';

  @override
  String get chNavPets => 'Linh sủng';

  @override
  String get chNavCosmetics => 'Ngoại hình';

  @override
  String chComingLater(String system) {
    return '$system: sắp có';
  }

  @override
  String get chEquipmentTitle => 'Trang bị';

  @override
  String get chCharacterTitle => 'Nhân vật';

  @override
  String get chTechniquesTitle => 'Công pháp';

  @override
  String get chBagTitle => 'Túi đồ';

  @override
  String get chPavilionTitle => 'Kiếm Các';

  @override
  String get chPowerWord => 'lực chiến';

  @override
  String chPowerLabel(String power) {
    return 'Lực chiến $power';
  }

  @override
  String get chLoadoutMeditate => 'Đả tọa';

  @override
  String get chLoadoutBattle => 'Chiến đấu';

  @override
  String get chLoadoutTribulation => 'Thiên kiếp';

  @override
  String chLoadoutActive(String name) {
    return 'Bộ $name, đang dùng';
  }

  @override
  String chLoadoutLocked(String name, String at) {
    return 'Bộ $name, khóa đến $at';
  }

  @override
  String chLoadoutLabel(String name) {
    return 'Bộ $name, chạm để mặc, nhấn giữ để đổi tên hoặc ghi đè';
  }

  @override
  String chLoadoutWorn(String name) {
    return 'Bộ $name';
  }

  @override
  String chLoadoutNew(String name) {
    return 'Bộ $name · Tự trang bị sẽ điền vào';
  }

  @override
  String chLoadoutSheetTitle(String name) {
    return 'Bộ $name';
  }

  @override
  String get chLoadoutName => 'Tên';

  @override
  String chLoadoutNameHint(String name) {
    return '$name';
  }

  @override
  String get chLoadoutWornNote =>
      'Đang mặc: bộ này giữ mọi thứ ngươi trang bị.';

  @override
  String chLoadoutHolds(String n, String prio) {
    return 'Giữ $n trên 7 món · Ưu tiên $prio';
  }

  @override
  String get chLoadoutEmpty =>
      'Chưa dùng: lần chạm đầu sẽ sao chép đồ đang mặc.';

  @override
  String get chLoadoutOverwrite => 'Lưu đồ đang mặc vào đây';

  @override
  String get chLoadoutSaved => 'Đã lưu bộ trang bị';

  @override
  String get chLoadoutWear => 'Mặc bộ này';

  @override
  String get chLoadoutAuto => 'Hữu Bị Vô Hoạn · mặc khi';

  @override
  String get chLoadoutAutoOff =>
      'Đặc ân Nhân quả Hữu Bị Vô Hoạn đổi bộ theo hoạt động.';

  @override
  String get chLoadoutDone => 'Xong';

  @override
  String chLoadoutsLater(String at) {
    return 'Bộ trang bị mở ở $at';
  }

  @override
  String get chDamageCaps => 'SÁT THƯƠNG';

  @override
  String get chSlotEmpty => 'Trống';

  @override
  String chSlotEmptyLabel(String slot) {
    return '$slot: trống';
  }

  @override
  String chSwordSlotLabel(String name, String rarity, String enh, String mult) {
    return 'Kiếm: $name, $rarity $enh, Sát thương $mult';
  }

  @override
  String chArmorSlotLabel(String slot, String name, String enh, String stats) {
    return '$slot: $name $enh, $stats';
  }

  @override
  String chArmorRobeLine(String hp, String def) {
    return '+$hp Khí huyết · +$def Thủ';
  }

  @override
  String chArmorBracersLine(String atk, String crit) {
    return '+$atk Công · +$crit Bạo kích';
  }

  @override
  String chArmorBootsLine(String spd, String dodge) {
    return '+$spd Tốc độ · +$dodge Né tránh';
  }

  @override
  String get chAccessories => 'Trang sức';

  @override
  String chAccessoryLabel(String slot, String meta, String stats) {
    return '$slot: $meta, $stats';
  }

  @override
  String get chAccessoryEmpty => 'Trống · trang sức rơi khi chiến đấu';

  @override
  String chPendantSlotOpens(String realm) {
    return 'Ô ngọc bội: $realm 1';
  }

  @override
  String chStatsOf(String n, String max) {
    return '$n trên $max thuộc tính';
  }

  @override
  String chTierShort(String tier) {
    return 'T$tier';
  }

  @override
  String chItemLevel(String level) {
    return 'Lv $level';
  }

  @override
  String chStatsCount(String n) {
    return '$n thuộc tính';
  }

  @override
  String get chPrioritise => 'Ưu tiên';

  @override
  String get chPrioQi => 'Linh khí';

  @override
  String get chPrioBody => 'Thân thể';

  @override
  String get chPrioDamage => 'Sát thương';

  @override
  String get chPrioStones => 'Linh thạch';

  @override
  String chPrioritiseLabel(String name) {
    return 'Ưu tiên $name khi tự trang bị';
  }

  @override
  String get chAutoEquipBest => 'Tự trang bị tốt nhất';

  @override
  String chAutoEquipLabel(String name) {
    return 'Tự trang bị đồ tốt nhất cho $name';
  }

  @override
  String chCompareLabel(String name) {
    return '$name: thẻ vật phẩm và so sánh';
  }

  @override
  String get chNewTag => 'MỚI';

  @override
  String chDroppedJustNow(String src) {
    return '$src · vừa xong';
  }

  @override
  String chReqOk(String realm) {
    return 'Cần $realm · ngươi mặc được';
  }

  @override
  String chReqBlocked(String realm) {
    return 'Cần $realm · chưa đủ';
  }

  @override
  String chRolledStats(String rarity) {
    return 'Thuộc tính ngẫu nhiên · vị trí trong khoảng $rarity';
  }

  @override
  String get chNoRolledStats => 'Chỉ có thuộc tính cố định';

  @override
  String get chComparedWithEquipped => 'So với đồ đang mặc';

  @override
  String get chThisIsEquipped => 'Món này đang được trang bị';

  @override
  String get chNothingEquipped => 'Chưa trang bị gì';

  @override
  String chDeltaNew(String v) {
    return '$v mới';
  }

  @override
  String chDeltaLost(String v) {
    return 'mất $v';
  }

  @override
  String chVerdictLoadout(String group) {
    return 'Bộ $group:';
  }

  @override
  String chVerdictHp(String hp) {
    return '$hp Khí huyết tối đa';
  }

  @override
  String chVerdictQiUp(String pct) {
    return 'linh khí nhanh hơn $pct';
  }

  @override
  String chVerdictQiDown(String pct) {
    return 'linh khí chậm hơn $pct';
  }

  @override
  String chVerdictTemperUp(String pct) {
    return 'tôi thể nhanh hơn $pct';
  }

  @override
  String chVerdictTemperDown(String pct) {
    return 'tôi thể chậm hơn $pct';
  }

  @override
  String chVerdictPower(String power) {
    return '$power lực chiến';
  }

  @override
  String get chVerdictSame => 'không đổi';

  @override
  String chVerdictBetterFor(String acts) {
    return 'Tốt hơn cho $acts.';
  }

  @override
  String chVerdictWorseFor(String acts) {
    return 'Kém hơn cho $acts.';
  }

  @override
  String chVerdictMixed(String better, String worse) {
    return 'Tốt hơn cho $better, không cho $worse.';
  }

  @override
  String get chActBattle => 'Chiến đấu';

  @override
  String get chActTrain => 'Luyện thể';

  @override
  String get chActMeditate => 'Đả tọa';

  @override
  String get chListAnd => ' và';

  @override
  String get chListOr => ' hoặc';

  @override
  String get chEquip => 'Trang bị';

  @override
  String get chUnequip => 'Tháo';

  @override
  String get chEnhanceOne => 'Cường hóa +1';

  @override
  String chEnhanceLabel(String stones) {
    return 'Cường hóa +1 với $stones Linh thạch';
  }

  @override
  String chEnhanceSuccess(String level) {
    return 'Đã cường hóa lên +$level';
  }

  @override
  String chEnhanceFail(String level) {
    return 'Rèn hỏng · +$level';
  }

  @override
  String get chEnhanceShort => 'Không đủ đá';

  @override
  String get chSalvage => 'Phân giải';

  @override
  String chSalvageLabel(String stones) {
    return 'Phân giải lấy $stones Linh thạch';
  }

  @override
  String chSalvageRefining(String n) {
    return '· $n Tinh luyện';
  }

  @override
  String get chSalvageEquipped => 'Hãy tháo ra trước';

  @override
  String get chSalvageLocked => 'Món đã khóa không bao giờ bị phân giải';

  @override
  String get chLockItemLabel => 'Khóa món này (món đã khóa không bị phân giải)';

  @override
  String get chReforgeLabel => 'Đúc lại một thuộc tính (Đúc lại I)';

  @override
  String get chReforgeAtForge => 'Đúc lại ở Lò Rèn';

  @override
  String get chCombatPower => 'Lực chiến';

  @override
  String get chTitleCaps => 'Danh hiệu';

  @override
  String get chNoTitle => 'Chưa có danh hiệu';

  @override
  String chTitleRowLabel(String title) {
    return 'Danh hiệu: $title. Đổi danh hiệu';
  }

  @override
  String get chTitlesLater => 'Danh hiệu có được từ thiên kiếp và thành tựu';

  @override
  String get chStatsTitle => 'Chỉ số';

  @override
  String get chMultipliersTitle => 'Hệ số';

  @override
  String get chStatHp => 'Khí huyết';

  @override
  String get chStatQi => 'Linh khí';

  @override
  String get chStatAtk => 'Công';

  @override
  String get chStatDef => 'Thủ';

  @override
  String get chStatSpd => 'Tốc độ';

  @override
  String get chStatCrit => 'Bạo kích';

  @override
  String get chStatDodge => 'Né tránh';

  @override
  String get chStatCritDmg => 'ST bạo kích';

  @override
  String get chElementWord => 'Nguyên tố';

  @override
  String chBeatsElement(String element) {
    return 'Khắc $element';
  }

  @override
  String get chMultQi => 'Tốc độ linh khí';

  @override
  String get chMultTemper => 'Tôi thể';

  @override
  String get chMultDamage => 'Sát thương';

  @override
  String get chMultStones => 'Linh thạch';

  @override
  String get chMultLife => 'Kỹ năng sống';

  @override
  String chSrcMethod(String pct) {
    return 'Tâm pháp +$pct';
  }

  @override
  String chSrcSchool(String pct) {
    return 'Hệ phái +$pct';
  }

  @override
  String chSrcSchoolPartial(String n, String of, String element) {
    return 'Hệ phái: $n trên $of $element';
  }

  @override
  String chSrcTitle(String pct) {
    return 'Danh hiệu +$pct';
  }

  @override
  String chSrcInjury(String mult) {
    return 'Thương thế $mult';
  }

  @override
  String chSrcRebirth(String mult) {
    return 'Luân hồi $mult';
  }

  @override
  String get chSrcNone => 'Không thưởng';

  @override
  String get chSrcNoPendantStones => 'Ngọc bội không có Linh thạch';

  @override
  String get chSrcNoPendantLife => 'Ngọc bội không có kỹ năng sống';

  @override
  String get chNoInjuries => 'Không thương thế · mọi hệ số ở mức tối đa';

  @override
  String chInjuriesLine(String n) {
    return 'Thương thế ×$n · các dòng bị giảm hiện màu đỏ';
  }

  @override
  String chComprehensionLabel(String n) {
    return 'Lĩnh ngộ $n';
  }

  @override
  String chFragmentsLabel(String n, String per) {
    return 'Mảnh bí tịch $n trên $per: $per mảnh thành một bí tịch';
  }

  @override
  String chFragmentsNeed(String per) {
    return 'Cần $per Mảnh bí tịch';
  }

  @override
  String chManualCombined(String name) {
    return 'Bí tịch mới: $name';
  }

  @override
  String get chMethodCaps => 'Tâm pháp';

  @override
  String chMethodCardLabel(
    String name,
    String element,
    String tier,
    String level,
  ) {
    return 'Tâm pháp: $name, $element, bậc $tier, Lĩnh ngộ cấp $level. Đổi tâm pháp';
  }

  @override
  String chQiBonusChip(String pct) {
    return '+$pct Linh khí';
  }

  @override
  String chLevelShort(String level) {
    return 'Lv $level';
  }

  @override
  String chToNextLevel(String have, String need, String next) {
    return '$have/$need đến Lv $next';
  }

  @override
  String get chMaxLevel => 'Cấp tối đa';

  @override
  String chMethodSlot2(String at) {
    return 'Ô 2 · $at';
  }

  @override
  String get chArtSlotsLabel => 'Ô võ kỹ, thi triển theo thứ tự này';

  @override
  String chArtSlotLabel(
    String n,
    String name,
    String element,
    String level,
    String cost,
    String cd,
  ) {
    return 'Ô $n: $name, $element, cấp $level, $cost Linh khí, hồi chiêu $cd giây. Nhấn giữ để đổi chế độ';
  }

  @override
  String chArtSlotEmpty(String n) {
    return 'Ô $n: trống. Chọn một võ kỹ rồi chạm vào đây';
  }

  @override
  String chArtSlotLocked(String n, String at) {
    return 'Ô $n mở ở $at';
  }

  @override
  String chSlotN(String n) {
    return 'Ô $n';
  }

  @override
  String get chSlotEmptyHint => 'Chạm để điền';

  @override
  String chReachAt(String at) {
    return 'Đạt $at';
  }

  @override
  String chSecondsShort(String s) {
    return '$s giây';
  }

  @override
  String get chModeBoss => 'Giữ cho Thủ lĩnh';

  @override
  String get chModeOff => 'Tắt';

  @override
  String chSchoolOf(String element) {
    return 'Hệ $element';
  }

  @override
  String chNOfM(String n, String m) {
    return '$n trên $m';
  }

  @override
  String chSchoolEquipOnly(String element) {
    return ': chỉ trang bị võ kỹ hệ $element để được';
  }

  @override
  String chSchoolBonusText(String pct) {
    return '+$pct sát thương và Linh khí';
  }

  @override
  String get chSchoolNone => 'Trang bị tâm pháp có nguyên tố để lập hệ phái';

  @override
  String chShowElement(String element) {
    return 'Hiện hệ $element';
  }

  @override
  String get chShowAll => 'Hiện tất cả';

  @override
  String get chTabArts => 'Võ kỹ';

  @override
  String get chTabMethods => 'Tâm pháp';

  @override
  String chLearnedOf(String n, String total) {
    return 'Đã học $n trên $total';
  }

  @override
  String get chLibraryLabel => 'Tàng thư bí tịch';

  @override
  String get chEquippedShort => 'E';

  @override
  String chTileLabel(String name, String level) {
    return '$name, Lv $level';
  }

  @override
  String chTileLocked(String name, String source) {
    return '$name, chưa mở: $source';
  }

  @override
  String chSelectedLabel(String name) {
    return 'Đã chọn: $name';
  }

  @override
  String chLevelCd(String level, String pct) {
    return 'Lv $level · −$pct hồi chiêu';
  }

  @override
  String chQiCostChip(String pct, String qi) {
    return '$pct · $qi Linh khí';
  }

  @override
  String chCooldownChip(String s) {
    return 'Hồi $s giây';
  }

  @override
  String chLevelCost(String level, String comp) {
    return 'Lv $level · $comp';
  }

  @override
  String chLevelUpLabel(String level, String comp, String stones) {
    return 'Lên cấp $level với $comp Lĩnh ngộ và $stones Linh thạch';
  }

  @override
  String chNeedComprehension(String n) {
    return 'Cần thêm $n Lĩnh ngộ';
  }

  @override
  String chNeedStones(String n) {
    return 'Cần thêm $n Linh thạch';
  }

  @override
  String chNeedJade(String n) {
    return 'Cần thêm $n Tiên ngọc';
  }

  @override
  String get chMethodEquipped => 'Đang dùng';

  @override
  String get chEquipMethod => 'Trang bị';

  @override
  String chBagSlotsLabel(String used, String cap) {
    return 'Túi đồ $used trên $cap ô. Chạm để mua thêm ô';
  }

  @override
  String chSlotsOf(String cap) {
    return '$cap ô';
  }

  @override
  String chSortLabel(String by) {
    return 'Sắp xếp: $by';
  }

  @override
  String chSortedBy(String by) {
    return 'Xếp theo $by';
  }

  @override
  String get chSortNewest => 'mới nhất';

  @override
  String get chSortRarity => 'phẩm chất';

  @override
  String get chSortSlot => 'ô';

  @override
  String get chTabGear => 'Trang bị';

  @override
  String get chTabMaterials => 'Nguyên liệu';

  @override
  String get chTabPills => 'Đan dược';

  @override
  String get chTabEggs => 'Trứng';

  @override
  String chGridLabel(String n) {
    return '$n món';
  }

  @override
  String chEggsEmpty(String at) {
    return 'Chưa có trứng. Trứng linh thú nở cùng Linh sủng từ $at.';
  }

  @override
  String get chBagEmpty => 'Trống. Trang bị và nguyên liệu rơi khi Chiến đấu.';

  @override
  String get chEmptySlot => 'Ô trống';

  @override
  String chCellLabel(String name, String enh, String equipped, String locked) {
    return '$name$enh$equipped$locked';
  }

  @override
  String get chEquippedWord => ', đang trang bị';

  @override
  String get chLockedWord => 'Đã khóa';

  @override
  String get chAutoSalvage => 'Tự phân giải';

  @override
  String chAutoSalvageLabel(String state) {
    return 'Quy tắc tự phân giải, $state. Chạm để chuyển';
  }

  @override
  String chAutoSalvageRule(String rarity, String tiers) {
    return '$rarity trở xuống · $tiers · giữ đồ trong bộ và đồ đã khóa';
  }

  @override
  String chAutoSalvageLockedLine(String left, String done, String need) {
    return 'Tự tay phân giải thêm $left để mở ($done/$need)';
  }

  @override
  String get chTiersAll => 'mọi bậc';

  @override
  String get chTiersNone => 'dưới bậc của ngươi';

  @override
  String get chOn => 'Bật';

  @override
  String get chOff => 'Tắt';

  @override
  String get chVsEquipped => 'so với đồ đang mặc';

  @override
  String get chEquippedNote => 'đang mặc';

  @override
  String get chDetails => 'Chi tiết';

  @override
  String get chMaterialHint => 'Dùng để chế tác, cường hóa và đột phá.';

  @override
  String get chUseItem => 'Dùng';

  @override
  String get chCannotUseNow => 'Không có gì để hồi';

  @override
  String get chBagExpandTitle => 'Mở rộng túi';

  @override
  String chBagExpandBody(String n, String cap) {
    return '+$n ô trang bị (tổng $cap).';
  }

  @override
  String get chBagFullyExpanded =>
      'Túi đã mở rộng tối đa. Mỗi đại cảnh giới túi tăng thêm 10.';

  @override
  String chBagExpandAction(String n) {
    return '+$n ô';
  }

  @override
  String chBagExpandBuy(String price) {
    return 'Mua 10 ô túi với $price Tiên ngọc';
  }

  @override
  String chPavilionLocked(String at) {
    return 'Kiếm Các mở ở $at.';
  }

  @override
  String get chPavilionInfo =>
      'Song kiếm, Phi kiếm và kiếm truyền thuyết không thể mua: hãy hạ thủ lĩnh và vượt bí cảnh để tìm. Hàng đổi mỗi 6 giờ.';

  @override
  String get chNoSwordEquipped => 'Chưa trang bị kiếm';

  @override
  String get chPricesOnly => 'Chênh lệch so với tay không';

  @override
  String chEquippedSword(String name) {
    return 'Đang dùng · $name';
  }

  @override
  String chBaselineLine(String rarity, String mult) {
    return '$rarity · $mult Sát thương · chênh lệch bên dưới so với nó';
  }

  @override
  String get chAlwaysInStock => 'Luôn có hàng';

  @override
  String get chRotatingStock => 'Hàng luân phiên';

  @override
  String chRotatingLocked(String at) {
    return 'Hàng luân phiên mở ở $at.';
  }

  @override
  String get chNewStockIn => 'Hàng mới sau';

  @override
  String chHoursMinutes(String h, String m) {
    return '${h}g ${m}p';
  }

  @override
  String chRefreshPrice(String jade) {
    return 'Làm mới · $jade';
  }

  @override
  String chRefreshesLeft(String left, String per) {
    return '$left/$per hôm nay';
  }

  @override
  String chRefreshLabel(String jade, String left, String per) {
    return 'Làm mới ngay với $jade Tiên ngọc, còn $left trên $per hôm nay';
  }

  @override
  String get chRefreshNoneLeft => 'Hôm nay hết lượt làm mới';

  @override
  String chDamageMult(String mult) {
    return '$mult Sát thương';
  }

  @override
  String chTraitLine(String type, String trait) {
    return '$type: $trait';
  }

  @override
  String chShortLine(String short, String where) {
    return 'thiếu $short · $where ›';
  }

  @override
  String chFarmAt(String where) {
    return 'Cày ở $where';
  }

  @override
  String get chBossWord => 'Thủ lĩnh';

  @override
  String get chCompare => 'So sánh';

  @override
  String chCompareWith(String name) {
    return 'So sánh $name với kiếm của ngươi';
  }

  @override
  String get chSoldOut => 'Đã bán';

  @override
  String chBuyFor(String price) {
    return 'Mua với $price Linh thạch';
  }

  @override
  String chStonesShort(String short) {
    return 'Thiếu $short Linh thạch';
  }

  @override
  String get chBagFullBuy => 'Túi đồ đã đầy';

  @override
  String chBoughtItem(String name) {
    return 'Đã mua $name';
  }

  @override
  String get chSwitchSwordType => 'Đổi loại kiếm';

  @override
  String chStatShort(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'hp': 'Huyết',
      'hpPct': 'Huyết',
      'temperMult': 'Tôi thể',
      'temperPct': 'Tôi thể',
      'qiMult': 'Linh khí',
      'maxQiPct': 'LK tối đa',
      'def': 'Thủ',
      'defPct': 'Thủ',
      'atk': 'Công',
      'atkPct': 'Công',
      'spd': 'Tốc',
      'crit': 'Bạo',
      'critPct': 'Bạo',
      'critDmg': 'ST bạo',
      'critDmgPct': 'ST bạo',
      'dodge': 'Né',
      'dodgePct': 'Né',
      'dmg': 'ST',
      'dmgMult': 'ST',
      'stonesMult': 'Linh thạch',
      'healPct': 'Hồi',
      'btChance': 'Đột phá',
      'lifeMult': 'Kỹ năng',
      'dropRarity': 'Rơi đồ',
      'artCostPct': 'LK võ kỹ',
      'injuryPct': 'Thương',
      'piercePct': 'Xuyên',
      'elemPct': 'Nguyên tố',
      'other': 'Chỉ số',
    });
    return '$_temp0';
  }

  @override
  String get chLockedSuffix => ', đã khóa';

  @override
  String get bvLoot => 'Chiến lợi phẩm';

  @override
  String bvKills(String n, String zone) {
    return '$n lần hạ · Khu $zone';
  }

  @override
  String bvKillsDungeon(String n) {
    return '$n lần hạ';
  }

  @override
  String get bvPerMin => '/phút';

  @override
  String get bvPerHour => '/giờ';

  @override
  String get bvRetreat => 'Rút lui';

  @override
  String bvKpmLabel(String v) {
    return '$v lần hạ mỗi phút ở khu này';
  }

  @override
  String bvSphLabel(String v) {
    return '$v Linh thạch mỗi giờ';
  }

  @override
  String bvDphLabel(String v) {
    return '$v vật phẩm rơi mỗi giờ';
  }

  @override
  String bvRetreatLabel(String eta) {
    return 'Rút lui sau $eta: ước tính thời gian đến ngưỡng rút lui';
  }

  @override
  String bvTimeLeftLabel(String t) {
    return 'Lượt này còn $t';
  }

  @override
  String get bvSettingsLabel =>
      'Cài đặt chiến đấu: ngưỡng rút lui, ngưỡng tiếp tục, mức Linh khí sàn';

  @override
  String bvMapPillLabel(String map) {
    return '$map: mở bản đồ màn';
  }

  @override
  String bvRailZone(String zone, String name, String wins, String max) {
    return 'Khu $zone $name, $wins trên $max trận thắng';
  }

  @override
  String bvRailCleared(String list) {
    return 'Đã quét sạch Khu $list';
  }

  @override
  String get bvBossLocked => 'thủ lĩnh chưa mở';

  @override
  String get bvBossOpen => 'thủ lĩnh đã mở';

  @override
  String get bvBossBeaten => 'đã hạ thủ lĩnh';

  @override
  String get bvBossAwaits => 'Thủ lĩnh đang chờ';

  @override
  String bvMapCleared(String map) {
    return 'Đã quét sạch $map';
  }

  @override
  String bvWaveOf(String wave, String max) {
    return 'Đợt $wave/$max';
  }

  @override
  String get bvWaveBoss => 'Đợt thủ lĩnh';

  @override
  String get bvBossTag => 'THỦ LĨNH';

  @override
  String get bvChallenge => 'Khiêu chiến';

  @override
  String get bvFighting => 'Đang đánh';

  @override
  String bvBossBtnLocked(String boss) {
    return '$boss: hãy quét sạch Khu 3 trước';
  }

  @override
  String bvBossBtnReady(String boss) {
    return 'Khiêu chiến $boss';
  }

  @override
  String bvBossBtnFighting(String boss) {
    return 'Đang đánh $boss';
  }

  @override
  String bvBossBtnCooling(String boss, String time) {
    return '$boss trở lại sau $time';
  }

  @override
  String bvArtReady(String name, String cost) {
    return '$name, sẵn sàng, tốn $cost Linh khí tối đa';
  }

  @override
  String bvArtCooling(String name, String secs, String cost) {
    return '$name, đang hồi chiêu, $secs giây, tốn $cost Linh khí tối đa';
  }

  @override
  String bvArtNoQi(String name, String cost) {
    return '$name, không đủ Linh khí, tốn $cost Linh khí tối đa';
  }

  @override
  String bvArtSlotLocked(String slot, String realm) {
    return 'Ô võ kỹ $slot, mở ở $realm';
  }

  @override
  String get bvArtEmpty => 'Trống';

  @override
  String bvArtEmptyLabel(String slot) {
    return 'Ô võ kỹ $slot, trống';
  }

  @override
  String get bvMiss => 'Trượt';

  @override
  String get bvDodge => 'Né';

  @override
  String get bvSubmerges => 'Lặn xuống…';

  @override
  String get bvEmerges => 'Trồi lên · Đóng băng!';

  @override
  String get bvPhase2 => 'Giai đoạn 2';

  @override
  String get bvShieldBroken => 'Phá khiên!';

  @override
  String get bvInterrupted => 'Bị ngắt!';

  @override
  String get bvEnraged => 'Cuồng nộ!';

  @override
  String bvBossSkill(String skill, String status) {
    return '$skill · $status';
  }

  @override
  String bvChannel(String skill) {
    return '$skill…';
  }

  @override
  String get bvAbsoluteZero => 'Độ Không Tuyệt Đối';

  @override
  String bvChannelLeft(String skill, String secs) {
    return '$skill ${secs}s';
  }

  @override
  String get bvAdds => 'Quân thêm';

  @override
  String bvWave(String wave) {
    return 'Đợt $wave';
  }

  @override
  String get bvElite => 'Tinh nhuệ!';

  @override
  String get bvMiniBoss => 'Tinh anh!';

  @override
  String get bvDungeonBoss => 'Thủ lĩnh!';

  @override
  String get bvStSlow => 'Làm chậm';

  @override
  String get bvStStun => 'Choáng';

  @override
  String get bvStFreeze => 'Đóng băng';

  @override
  String get bvStArmorBreak => 'Phá giáp';

  @override
  String get bvStPoison => 'Trúng độc';

  @override
  String get bvStBurn => 'Thiêu đốt';

  @override
  String get bvStBleed => 'Chảy máu';

  @override
  String get bvStShield => 'Hộ thuẫn';

  @override
  String get bvStGuard => 'Hộ thể';

  @override
  String get bvStRoot => 'Định thân';

  @override
  String get bvStEnrage => 'Cuồng nộ';

  @override
  String get bvStRooted => 'Định thân';

  @override
  String get bvStFrozen => 'Đóng băng';

  @override
  String get bvStStunned => 'Choáng';

  @override
  String get bvSettingsTitle => 'Cài đặt chiến đấu';

  @override
  String bvSettingsSub(String map) {
    return '$map · áp dụng cho mọi bản đồ';
  }

  @override
  String get bvClose => 'Đóng';

  @override
  String get bvRetreatPoint => 'Ngưỡng rút lui';

  @override
  String get bvRetreatHint =>
      'Ngưỡng rút lui: % Khí huyết mà tu sĩ ngừng đánh để tránh tử vong.';

  @override
  String get bvResumePoint => 'Ngưỡng tiếp tục';

  @override
  String get bvResumeHint =>
      'Ngưỡng tiếp tục: với Lịch trình, tu sĩ Luyện thể hồi đến mức Khí huyết này rồi mới đánh tiếp.';

  @override
  String get bvQiFloor => 'Mức Linh khí sàn';

  @override
  String get bvQiFloorHint =>
      'Võ kỹ ngừng khi Linh khí dưới mức này. Đặt 100% để không bao giờ tiêu Linh khí khi chiến đấu.';

  @override
  String get bvHealPill => 'Tự dùng Liệu Thương Đan';

  @override
  String get bvLabyrinthPaths => 'Lối rẽ mê cung';

  @override
  String get bvPathsAuto => 'Tự động';

  @override
  String get bvPathsChoose => 'Tự mình chọn';

  @override
  String bvHealPillRestores(String pct) {
    return 'Hồi $pct% Khí huyết tối đa.';
  }

  @override
  String bvInPouch(String n) {
    return 'Có $n trong túi';
  }

  @override
  String get bvRefillAlchemy => 'bổ sung ở đan lô Luyện đan.';

  @override
  String bvPctHp(String pct) {
    return '$pct Khí huyết';
  }

  @override
  String bvPctQi(String pct) {
    return '$pct Linh khí';
  }

  @override
  String bvBelowHp(String pct) {
    return 'dưới $pct Khí huyết';
  }

  @override
  String get bvHealerNone => 'Linh sủng trị liệu: chưa có';

  @override
  String get bvHealerHint =>
      'Linh sủng mở ở Nguyên Anh 1. Linh sủng trị liệu hiện \"Linh sủng hồi ~X Khí huyết/phút\" ở đây và đẩy lùi ngưỡng rút lui.';

  @override
  String bvSettingsEstimate(String eta, String kpm) {
    return 'Rút lui sau $eta · $kpm lần hạ/phút với cài đặt này';
  }

  @override
  String get mpBack => 'Quay lại';

  @override
  String get mpPlane => 'Giới';

  @override
  String get mpMortalPlane => 'Phàm giới';

  @override
  String get mpImmortal => 'Tiên giới';

  @override
  String get mpImmortalLocked => 'Tiên giới, chưa mở';

  @override
  String mpMoreRegions(String n) {
    return 'Còn $n vùng nữa sau mây';
  }

  @override
  String mpYouAreHere(String band) {
    return '$band · ngươi ở đây';
  }

  @override
  String mpReach(String realm) {
    return 'Đạt $realm';
  }

  @override
  String mpRegionHere(String name, String realm) {
    return '$name, $realm, ngươi ở đây';
  }

  @override
  String mpRegionCleared(String name, String realm) {
    return '$name, $realm, đã quét sạch';
  }

  @override
  String mpRegionOpen(String name, String realm) {
    return '$name, $realm';
  }

  @override
  String mpRegionLocked(String name, String realm, String reach) {
    return '$name, $realm, chưa mở: $reach';
  }

  @override
  String get mpBackToPlane => 'Về Phàm giới';

  @override
  String get mpAbout => 'Về vùng này';

  @override
  String get mpShow => 'Hiện';

  @override
  String get mpFilterAll => 'Tất cả';

  @override
  String get mpFilterBattle => 'Chiến đấu';

  @override
  String get mpFilterMeditate => 'Đả tọa';

  @override
  String get mpFilterTrain => 'Luyện thể';

  @override
  String mpMapsCount(String n) {
    return '$n bản đồ';
  }

  @override
  String get mpCave => 'Động';

  @override
  String get mpTomb => 'Mộ';

  @override
  String get mpValley => 'Cốc';

  @override
  String get mpGarden => 'Viên';

  @override
  String get mpLabyrinth => 'Mê cung';

  @override
  String get mpTower => 'Tháp';

  @override
  String mpSitesHere(String n) {
    return 'Nơi tĩnh tu · $n ở đây';
  }

  @override
  String mpGroundsHere(String n) {
    return 'Diễn võ trường · $n ở đây';
  }

  @override
  String mpBest(String name, String mult, String region) {
    return 'Tốt nhất: $name $mult · $region';
  }

  @override
  String mpBestNoRegion(String name, String mult) {
    return 'Tốt nhất: $name $mult';
  }

  @override
  String mpBestSiteLabel(String name, String mult, String region) {
    return 'Nơi tĩnh tu tốt nhất: $name, $mult, ở $region';
  }

  @override
  String mpBestGroundLabel(String name, String mult, String region) {
    return 'Diễn võ trường tốt nhất: $name, $mult, ở $region';
  }

  @override
  String mpZoneProgress(String zone, String wins, String max) {
    return 'Khu $zone · $wins/$max';
  }

  @override
  String get mpBossDefeated => 'Đã hạ thủ lĩnh';

  @override
  String mpDungeonEntries(String n, String max) {
    return 'Bí cảnh · $n/$max lượt';
  }

  @override
  String mpTowerFloor(String n) {
    return 'Tầng $n';
  }

  @override
  String get mpComingSoon => 'Sắp có';

  @override
  String mpComingSoonLabel(String name) {
    return '$name, sắp có';
  }

  @override
  String mpIsland(String name, String elem, String range, String zone) {
    return '$name, $elem, $range, khu $zone';
  }

  @override
  String mpIslandLocked(String name, String elem, String range, String lock) {
    return '$name, $elem, $range, chưa mở: $lock';
  }

  @override
  String mpDungeonLabel(String name, String n, String max) {
    return '$name, bí cảnh, $n trên $max lượt hôm nay';
  }

  @override
  String get mpSite => 'Nơi tĩnh tu';

  @override
  String get mpGround => 'Diễn võ trường';

  @override
  String mpSiteKind(String elem) {
    return 'Nơi tĩnh tu · $elem';
  }

  @override
  String mpGroundPin(String name, String kind, String mult) {
    return '$name, $kind $mult';
  }

  @override
  String mpGroundPinSealed(String name, String kind, String mult, String lock) {
    return '$name, $kind $mult, bị phong ấn: $lock';
  }

  @override
  String mpRequires(String realm) {
    return 'Cần $realm';
  }

  @override
  String mpZoneLine(String zone, String name, String wins, String max) {
    return 'Khu $zone · $name · $wins/$max trận thắng';
  }

  @override
  String get mpBoss => 'Thủ lĩnh';

  @override
  String get mpDefeatUnlocks => 'Hạ để mở';

  @override
  String get mpAnd => 'và';

  @override
  String get mpUnlocked => 'Đã mở vùng đất và nơi tu luyện kế tiếp';

  @override
  String get mpEnter => 'Vào';

  @override
  String mpEnterLabel(String map) {
    return 'Vào $map';
  }

  @override
  String mpKpm(String kpm) {
    return '~$kpm lần hạ/phút';
  }

  @override
  String mpPreviewLabel(String map) {
    return 'Xem trước $map';
  }

  @override
  String mpSealedDefeat(String boss, String map) {
    return 'Phong ấn · hạ $boss ở $map';
  }

  @override
  String get mpUnlockedBy => 'Mở bởi';

  @override
  String get mpMinRealm => 'Cảnh giới tối thiểu';

  @override
  String get mpUpkeep => 'Phí duy trì';

  @override
  String mpYou(String realm) {
    return '· ngươi $realm';
  }

  @override
  String get mpFree => 'Miễn phí';

  @override
  String mpUpkeepPerHour(String stones) {
    return '$stones linh thạch/giờ';
  }

  @override
  String get mpBase => 'Cơ bản';

  @override
  String mpElemMatch(String elem) {
    return 'Hợp hệ $elem';
  }

  @override
  String get mpFocus => 'Trọng tâm';

  @override
  String get mpEffective => 'Thực tế';

  @override
  String mpOverBest(String name, String mult) {
    return 'hơn nơi tốt nhất, $name ($mult)';
  }

  @override
  String mpUnderBest(String name, String mult) {
    return 'kém nơi tốt nhất, $name ($mult)';
  }

  @override
  String get mpYourBestSite => 'Nơi tĩnh tu tốt nhất của ngươi';

  @override
  String get mpYourBestGround => 'Diễn võ trường tốt nhất của ngươi';

  @override
  String get mpMeditateHere => 'Đả tọa ở đây';

  @override
  String get mpTrainHere => 'Luyện thể ở đây';

  @override
  String get mpMeditatingHere => 'Đang đả tọa ở đây';

  @override
  String get mpTrainingHere => 'Đang luyện ở đây';

  @override
  String mpGoTo(String map) {
    return 'Đến $map';
  }

  @override
  String mpBackTo(String region) {
    return 'Về $region';
  }

  @override
  String mpLiesBeyond(String map) {
    return '$map ở phía trước';
  }

  @override
  String get mpCleared => 'đã quét sạch';

  @override
  String get mpLocked => 'chưa mở';

  @override
  String get mpSealed => 'phong ấn';

  @override
  String get mpClearZone3 => 'Quét sạch Khu 3 để khiêu chiến';

  @override
  String get mpChallenge => 'Sẵn sàng khiêu chiến';

  @override
  String get mpBossReady => 'Thủ lĩnh sẵn sàng';

  @override
  String mpRespawnsIn(String time) {
    return 'Hồi sinh sau $time';
  }

  @override
  String mpLairLocked(String boss) {
    return 'Hang thủ lĩnh: $boss, chưa mở, quét sạch Khu 3 để khiêu chiến';
  }

  @override
  String mpLairOpen(String boss, String state) {
    return 'Hang thủ lĩnh: $boss, $state';
  }

  @override
  String mpSealedUntil(String boss) {
    return 'phong ấn đến khi $boss gục ngã';
  }

  @override
  String mpMoreWins(String n) {
    return 'Thắng thêm $n trận để mở';
  }

  @override
  String mpZoneHere(String zone, String name, String wins, String max) {
    return 'Khu $zone, $name, ngươi ở đây, $wins trên $max trận thắng';
  }

  @override
  String mpZoneCleared(String zone, String name) {
    return 'Khu $zone, $name, đã quét sạch';
  }

  @override
  String mpZoneLocked(String zone, String name, String n, String prev) {
    return 'Khu $zone, $name, mở sau $n trận thắng nữa ở Khu $prev';
  }

  @override
  String mpZoneTitle(String zone, String name) {
    return 'Khu $zone · $name';
  }

  @override
  String mpZoneCardLabel(String zone, String name) {
    return 'Khu $zone $name';
  }

  @override
  String mpWins(String wins, String max) {
    return '$wins/$max thắng';
  }

  @override
  String mpGearTier(String tier) {
    return 'Trang bị T$tier';
  }

  @override
  String get mpKillsPerMin => 'hạ/phút';

  @override
  String get mpStonesPerHour => 'linh thạch/giờ';

  @override
  String get mpDropsPerHour => 'rơi/giờ';

  @override
  String get mpBattleHere => 'Chiến đấu ở đây';

  @override
  String mpBattleHereLabel(String zone) {
    return 'Chiến đấu ở đây, Khu $zone';
  }

  @override
  String get mpAddRoutine => '+ Lịch trình';

  @override
  String mpAddRoutineLabel(String zone) {
    return 'Thêm Khu $zone vào Lịch trình';
  }

  @override
  String mpBossDefeatedName(String boss) {
    return 'Đã hạ $boss';
  }

  @override
  String get mpGroundUnlocked => 'Đã mở nơi tu luyện';

  @override
  String mpMapComplete(String map) {
    return 'Hoàn thành $map';
  }

  @override
  String get mpUnlockedBang => 'Đã mở!';

  @override
  String get mpNewLand => 'Vùng đất mới hiện ra';

  @override
  String mpNewLandLabel(String name) {
    return 'Vùng đất mới hiện ra: $name';
  }

  @override
  String mpNewLandLine(String range, String elem, String boss) {
    return '$range · $elem · Thủ lĩnh: $boss';
  }

  @override
  String get mpFirstClearReward => 'Thưởng vượt lần đầu';

  @override
  String mpSignatureDrop(String pct) {
    return 'Vật phẩm đặc trưng · $pct%';
  }

  @override
  String get mpTravelThere => 'Đi đến đó';

  @override
  String get mpKeepFarming => 'Tiếp tục cày';

  @override
  String get dnTitle => 'Bí cảnh';

  @override
  String get dnBack => 'Quay lại';

  @override
  String dnRegionLine(String region, String n) {
    return '$region · Vùng $n';
  }

  @override
  String get dnThisWeek => 'tuần này';

  @override
  String dnSurgeMonsters(String elem) {
    return 'Yêu thú hệ $elem';
  }

  @override
  String dnPlusAtk(String pct) {
    return '+$pct% Công';
  }

  @override
  String get dnSweepsToo => '(cả càn quét)';

  @override
  String dnAds(String n, String max) {
    return 'QC $n/$max';
  }

  @override
  String dnJadeEntry(String jade, String n, String max) {
    return '+1 lượt $jade · $n/$max';
  }

  @override
  String dnBoss(String name) {
    return 'Thủ lĩnh · $name';
  }

  @override
  String dnD1Desc(String waves, String mins, String elite) {
    return '$waves đợt + thủ lĩnh · $mins phút · tinh nhuệ ở đợt $elite';
  }

  @override
  String get dnD2Desc =>
      'Kiếm ý còn vương · sao chép võ kỹ mạnh nhất của ngươi một lần';

  @override
  String get dnD3Loot => 'Trứng Linh Thú · Thú hạch';

  @override
  String dnSurgeChip(String pct) {
    return 'Kích đãng +$pct% Công';
  }

  @override
  String get dnComingSoon => 'Mở trong bản cập nhật tới';

  @override
  String get dnCondTomb => 'Đã vượt Mộ bậc II';

  @override
  String dnCondCave(String tier) {
    return 'Đã vượt Động bậc $tier';
  }

  @override
  String dnFlyingChance(String pct) {
    return 'Phi kiếm $pct%';
  }

  @override
  String get dnD3Desc => 'Gọi thú con mỗi 15 giây · thêm cuồng nộ mỗi con';

  @override
  String get dnTechniqueManual => 'Bí tịch công pháp';

  @override
  String dnCondReach(String realm) {
    return 'Đạt $realm';
  }

  @override
  String dnCondValley(String tier) {
    return 'Đã vượt Cốc bậc $tier';
  }

  @override
  String dnCondGarden(String tier) {
    return 'Đã vượt Viên bậc $tier';
  }

  @override
  String get dnD4Loot => 'Hồn Liên · Huyết Sâm · Hạt giống';

  @override
  String get dnD5Loot => 'Đạo văn thạch · Hư Không Thạch';

  @override
  String get dnD4Desc => 'Hồi máu khi hoa nở · bào tử ở giai đoạn 2';

  @override
  String get dnD5Desc => 'Rẽ lối sau đợt 3 và 6 · Chức Giả dịch chuyển';

  @override
  String get dnForkTitle => 'Ngã rẽ';

  @override
  String dnForkAuto(String secs) {
    return 'Tự động sau $secs giây';
  }

  @override
  String get dnPathTreasure => 'Kho báu';

  @override
  String dnPathTreasureSub(String pct) {
    return '+$pct% chiến lợi phẩm · đợt khó hơn';
  }

  @override
  String get dnPathRest => 'Nghỉ ngơi';

  @override
  String dnPathRestSub(String pct) {
    return '+$pct% Khí huyết và Linh khí';
  }

  @override
  String get dnPathShortcut => 'Đường tắt';

  @override
  String dnPathShortcutSub(String pct) {
    return 'Bỏ qua một đợt · −$pct% chiến lợi phẩm';
  }

  @override
  String dnEggChance(String pct) {
    return 'trứng $pct%';
  }

  @override
  String get dnLoot => 'Chiến lợi phẩm';

  @override
  String dnLootAt(String tier) {
    return 'Chiến lợi phẩm ở bậc $tier';
  }

  @override
  String dnLootMult(String mult) {
    return '×$mult chiến lợi phẩm';
  }

  @override
  String get dnFirstClear => 'vượt lần đầu';

  @override
  String dnTierFirst(String tier) {
    return 'Bậc $tier lần đầu';
  }

  @override
  String get dnTierGroup => 'Bậc độ khó';

  @override
  String dnTierDone(String tier, String stars) {
    return 'Bậc $tier, đã vượt, $stars sao';
  }

  @override
  String dnTierSelectedDone(String tier, String stars) {
    return 'Bậc $tier, đã chọn, đã vượt với $stars sao';
  }

  @override
  String dnTierSelected(String tier, String mult) {
    return 'Bậc $tier, đã chọn, chưa vượt, $mult';
  }

  @override
  String dnTierOpen(String tier) {
    return 'Bậc $tier';
  }

  @override
  String dnTierLocked(String tier, String req) {
    return 'Bậc $tier, mở ở $req';
  }

  @override
  String dnEntriesLeft(String n, String max) {
    return 'Còn $n trên $max lượt';
  }

  @override
  String get dnAdEntry => 'Xem quảng cáo để +1 lượt';

  @override
  String get dnSweep => 'Càn quét';

  @override
  String dnSweepOnce(String tier) {
    return 'Càn quét bậc $tier một lần, nhận ngay đủ thưởng';
  }

  @override
  String dnSweepHighest(String tier) {
    return 'Càn quét bậc $tier, bậc cao nhất đã vượt';
  }

  @override
  String get dnEnter => 'Vào';

  @override
  String dnTier(String tier) {
    return 'Bậc $tier';
  }

  @override
  String dnEnterTier(String tier) {
    return 'Vào bậc $tier';
  }

  @override
  String dnCardLabel(String name, String realm, String n, String max) {
    return '$name, $realm, $n trên $max lượt';
  }

  @override
  String dnLockedLabel(String name, String conditions) {
    return '$name, chưa mở, $conditions';
  }

  @override
  String get dnPoolsLabel => 'Lượt đi dùng bể hiện có của ngươi';

  @override
  String get dnHp => 'Khí huyết';

  @override
  String get dnQi => 'Linh khí';

  @override
  String get dnTrainFirst => 'Luyện thể trước';

  @override
  String get dnMeditateFirst => 'Đả tọa trước';

  @override
  String dnResetLine(String time) {
    return 'Lượt làm mới $time · Cuối tuần Bí Cảnh T7–CN: mỗi ngày +1 lượt miễn phí';
  }

  @override
  String get dnCleared => 'Vượt Bí Cảnh';

  @override
  String get dnRunEnded => 'Lượt Đã Kết Thúc';

  @override
  String get dnBackToDungeons => 'Về Bí cảnh';

  @override
  String dnRunTimeLabel(String time) {
    return 'Thời gian $time';
  }

  @override
  String dnStarsLabel(String n) {
    return '$n sao';
  }

  @override
  String get dnWaves => 'Đợt';

  @override
  String get dnUnder90 => 'Dưới 90 giây';

  @override
  String get dnOverHalf => 'Còn hơn 50%';

  @override
  String dnWavesBoss(String n) {
    return '$n + thủ lĩnh';
  }

  @override
  String dnWavesOf(String n, String max) {
    return '$n/$max';
  }

  @override
  String dnApplied(String bonus) {
    return 'Đã áp dụng $bonus';
  }

  @override
  String get dnSpiritStones => 'Linh thạch';

  @override
  String get dnJadeFirstClear => 'Tiên ngọc · vượt lần đầu';

  @override
  String dnFirstClearTier(String tier) {
    return 'Vượt lần đầu · Bậc $tier';
  }

  @override
  String dnFirstClearLabel(String tier) {
    return 'Thưởng vượt lần đầu bậc $tier';
  }

  @override
  String get dnGuaranteedRare => 'Chắc chắn có vật hiếm từ bảng độc quyền:';

  @override
  String get dnAfterRun => 'Sau lượt đi';

  @override
  String get dnPoolsAfter => 'Bể của ngươi sau lượt đi';

  @override
  String dnLeft(String n) {
    return 'còn $n';
  }

  @override
  String get dnSweepNote => 'Càn quét = đủ thưởng, không có thưởng thêm';

  @override
  String get dnAgain => 'Lần nữa';

  @override
  String get dnAgainLabel => 'Đi lần nữa, 1 lượt';

  @override
  String get dnOneEntry => '1 lượt';

  @override
  String get injuriesTitle => 'Thương thế';

  @override
  String injQiDeviation(String n) {
    return 'Tẩu hỏa nhập ma ×$n';
  }

  @override
  String injQiDeviationEffect(String mult, String pct) {
    return 'Tốc độ linh khí ×$mult · Công −$pct%';
  }

  @override
  String injInternal(String n) {
    return 'Nội thương ×$n';
  }

  @override
  String injInternalEffect(String mult, String pct) {
    return 'Tôi thể ×$mult · Thủ −$pct%';
  }

  @override
  String injUseMending(String n) {
    return 'Dùng Tục Mạch Đan ($n)';
  }

  @override
  String get goalOpenMeridians => 'Khai mở\nkinh mạch';

  @override
  String goalUnlockAt(String at, String name) {
    return 'Đạt $at\nđể mở $name';
  }

  @override
  String boostFull(String max) {
    return 'Đã cộng dồn đủ $max';
  }

  @override
  String get cosTitle => 'Ngoại hình';

  @override
  String get cosTabRobes => 'Pháp bào';

  @override
  String get cosTabAuras => 'Hào quang';

  @override
  String get cosTabPets => 'Linh sủng';

  @override
  String get cosMale => 'Nam';

  @override
  String get cosFemale => 'Nữ';

  @override
  String cosBodySelected(String body) {
    return '$body, đã chọn';
  }

  @override
  String get cosWearing => 'Đang mặc';

  @override
  String cosAuraOf(String realm) {
    return 'Hào quang $realm';
  }

  @override
  String get cosRealmNote =>
      'Pháp bào đổi theo mỗi cảnh giới; màu nhuộm giữ nguyên.';

  @override
  String get cosPlace => '云海峰 · Vân Hải Phong';

  @override
  String cosHeroLabel(String name, String dye) {
    return '$name trong pháp bào $dye';
  }

  @override
  String get cosDyes => 'Màu nhuộm';

  @override
  String cosDyesOwned(int n, int m) {
    return 'Có $n trên $m · màu mua bằng Tiên ngọc giữ qua mọi kiếp';
  }

  @override
  String get cosEquip => 'Trang bị';

  @override
  String get cosEquipped => 'Đang dùng';

  @override
  String get cosAuras => 'Hào quang';

  @override
  String get cosAurasNote => 'Hào quang cảnh giới luôn miễn phí';

  @override
  String get cosSeeAll => 'Xem hết';

  @override
  String cosAwakened(String elem) {
    return 'Thức Tỉnh $elem';
  }

  @override
  String get cosSets => 'Bộ pháp bào';

  @override
  String get cosSetsNote => 'Phủ lên pháp bào cảnh giới · không áp màu nhuộm';

  @override
  String get cosTrails => 'Kiếm ảnh';

  @override
  String get cosTrailsNote => 'Đường chém và Phi kiếm của ngươi';

  @override
  String get cosFrames => 'Khung';

  @override
  String get cosFramesNote => 'Khung chân dung + bảng tên';

  @override
  String get cosNeverReturns => 'KHÔNG TRỞ LẠI';

  @override
  String cosOwnedNow(String name) {
    return 'Ngươi đã có $name';
  }

  @override
  String get cosPetsLocked => 'Mở ở Nguyên Anh 1';

  @override
  String cosSemWorn(String name) {
    return '$name; đang dùng';
  }

  @override
  String cosSemOwned(String name) {
    return '$name; đã có';
  }

  @override
  String cosSemPrice(String name, int price) {
    return '$name; $price Tiên ngọc';
  }

  @override
  String get evShort => 'Khai Sơn';

  @override
  String evDayOf(int day, int days) {
    return 'Ngày $day trên $days';
  }

  @override
  String evEnds(String left) {
    return 'Còn $left';
  }

  @override
  String get evEndedShort => 'Đã hết';

  @override
  String get evEnded => 'Sự kiện đã kết thúc';

  @override
  String get evExSetName => 'Lễ Khai Sơn';

  @override
  String get evExSetDesc => 'Bộ pháp bào · Nam và Nữ';

  @override
  String get evExFrameName => 'Khung Nguyên Lão Khai Sơn';

  @override
  String get evExFrameDesc => 'Khung chân dung + bảng tên';

  @override
  String get evExAuraName => 'Bình Minh Tông Môn';

  @override
  String get evExAuraDesc => 'Hào quang · bình minh quanh ngươi';

  @override
  String get evExTrailName => 'Pháo Hoa Khai Sơn';

  @override
  String get evExTrailDesc => 'Kiếm ảnh · pháo hoa nổ';

  @override
  String evExLabel(String name, String desc) {
    return '$name, $desc, không trở lại';
  }

  @override
  String evShopCost(String n) {
    return '$n · cửa hàng sự kiện';
  }

  @override
  String evWheelSure(String n) {
    return 'Vòng quay · chắc chắn ở lượt $n';
  }

  @override
  String evWheelSure2(String a, String b) {
    return 'Vòng quay · lượt $a hoặc $b';
  }

  @override
  String get evOwned => 'Đã có';

  @override
  String get evEarnTitle => 'Kiếm Hoa đăng';

  @override
  String get evEarnNote => 'khoảng 300 mỗi ngày';

  @override
  String evToday(int n) {
    return 'Hôm nay +$n';
  }

  @override
  String get evBattle => 'Chiến đấu';

  @override
  String evBattleLine(int n, int wins) {
    return '+$n · $wins trận thắng';
  }

  @override
  String get evDailies => 'Hằng ngày';

  @override
  String evDailiesLine(int n, int done) {
    return '+$n · xong $done/5';
  }

  @override
  String get evOffline => 'Ngoại tuyến';

  @override
  String evOfflineLine(int n, int h) {
    return '+$n · $h giờ';
  }

  @override
  String evSetIn(String have, String cost, int days) {
    return '$have / $cost · bộ pháp bào trong khoảng $days ngày';
  }

  @override
  String evSetReady(String have, String cost) {
    return '$have / $cost · bộ pháp bào sẵn sàng';
  }

  @override
  String get evShopTitle => 'Cửa hàng sự kiện';

  @override
  String get evShopNote => 'trả bằng Hoa đăng · cũng ở Cửa hàng → Sự kiện';

  @override
  String get evTileSet => 'Bộ\npháp bào';

  @override
  String get evTileFrame => 'Khung\nKhai Sơn';

  @override
  String get evTileToken => 'Xu\nvòng quay';

  @override
  String get evTileMats => 'Nguyên liệu\nbậc của ngươi';

  @override
  String get evTileStones => 'Linh\nthạch';

  @override
  String evMore(String n) {
    return 'thêm $n';
  }

  @override
  String get evOnce => 'một lần';

  @override
  String evPerDay(int n, int m) {
    return '$n/$m hôm nay';
  }

  @override
  String evTileLabel(String name, String cost, String lim) {
    return '$name, $cost Hoa đăng, $lim';
  }

  @override
  String evWheelLabel(int tokens, int spins, int target) {
    return 'Vòng quay Phúc vận: $tokens xu miễn phí, lượt $spins trên $target';
  }

  @override
  String evWheelLine(int tokens, int spins, int target, String to) {
    return 'Xu $tokens · lượt $spins / $target $to';
  }

  @override
  String get evToTheAura => 'đến hào quang';

  @override
  String get evToTheOther => 'đến món còn lại';

  @override
  String evEndRules(String left) {
    return '<g>Kết thúc sau $left.</g> Hoa đăng chưa dùng đổi thành Linh thạch; mỗi xu vòng quay chưa dùng tính là 150 Hoa đăng.';
  }

  @override
  String evTopUpRule(String days, String jade, String lanterns, String n) {
    return 'Chỉ $days ngày cuối: $jade Tiên ngọc → $lanterns Hoa đăng, tối đa $n lần mỗi ngày.';
  }

  @override
  String evTopUpLabel(int jade, int lanterns) {
    return '$jade Tiên ngọc lấy $lanterns Hoa đăng';
  }

  @override
  String evTopUpLocked(String days) {
    return 'Nạp thêm: $days ngày cuối';
  }

  @override
  String get evFooter =>
      'Cả bốn món độc quyền đều là ngoại hình. Không bao giờ là sức mạnh, không bao giờ bán lại.';

  @override
  String get evShortLanterns => 'Không đủ Hoa đăng';

  @override
  String get evSoldOut => 'Hết hàng';

  @override
  String get evLanterns => 'Hoa đăng';

  @override
  String get evStones => 'Linh thạch';

  @override
  String get evJade => 'Tiên ngọc';

  @override
  String shBoostLive(String what, String left) {
    return '$what · còn $left';
  }

  @override
  String shPer30m(String min) {
    return ' / $min phút';
  }

  @override
  String get skNote =>
      'Trả Tiên ngọc thay vì xem quảng cáo. Giới hạn hằng ngày giống và dùng chung với quảng cáo.';

  @override
  String get skOffline => 'Nhận ngoại tuyến ×2';

  @override
  String get skBt => '+10% tỷ lệ đột phá';

  @override
  String get skDungeon => '+1 lượt bí cảnh';

  @override
  String get skQiSurge => 'Linh Khí Dâng Trào · ×2 Linh khí trong 2 giờ';

  @override
  String get skSpeedup => '−30 phút cho việc tạp dịch';

  @override
  String get skChest => 'Rương hằng ngày';

  @override
  String skLeft(int n, int m) {
    return 'Còn $n trên $m hôm nay';
  }

  @override
  String skWhere(String where) {
    return 'Có $where';
  }

  @override
  String get skWhereOffline => 'ở màn chào mừng trở lại';

  @override
  String get skWhereBt => 'khi đột phá';

  @override
  String get skWhereDungeon => 'ở màn Bí cảnh';

  @override
  String get whTitle => 'Vòng Quay Phúc Vận';

  @override
  String get whEventLine => 'Sự kiện Khai Sơn';

  @override
  String get whTokens => 'XU';

  @override
  String whWheelLabel(String list) {
    return 'Vòng quay Phúc vận, 8 giải thưởng với tỷ lệ: $list';
  }

  @override
  String get whAura => 'Hào quang';

  @override
  String get whTrail => 'Kiếm ảnh';

  @override
  String whLanternsX(int n) {
    return 'Hoa đăng ×$n';
  }

  @override
  String whStonesX(String n) {
    return 'Linh thạch ×$n';
  }

  @override
  String whMaterialsX(int n) {
    return 'Nguyên liệu ×$n';
  }

  @override
  String whJadeX(int n) {
    return 'Tiên ngọc ×$n';
  }

  @override
  String get whSpin1 => 'Quay ×1';

  @override
  String get whSpin10 => 'Quay ×10';

  @override
  String whNTokens(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n xu',
      one: '1 xu',
    );
    return '$_temp0';
  }

  @override
  String whJadeCost(int n) {
    return '$n Tiên ngọc';
  }

  @override
  String get whNoTokens => 'hết xu';

  @override
  String whJadeLine(int per, int used, int cap) {
    return 'Hết xu: $per Tiên ngọc mỗi lượt · lượt Tiên ngọc hôm nay $used / $cap';
  }

  @override
  String get whRegionLine => 'Khu vực của ngươi chỉ có xu miễn phí';

  @override
  String get whRegionNoJade =>
      'Khu vực của ngươi không quay bằng Tiên ngọc: chỉ xu miễn phí';

  @override
  String whCapped(String n) {
    return 'Đã quay $n lượt Tiên ngọc hôm nay: quay lại ngày mai';
  }

  @override
  String get whMilestones => 'Mốc thưởng';

  @override
  String get whMilestonesNote => 'mọi lượt đều tính, miễn phí hay Tiên ngọc';

  @override
  String whSpinOf(int n, int m) {
    return 'Lượt $n / $m';
  }

  @override
  String whM10(String n) {
    return '$n Hoa đăng';
  }

  @override
  String whM25(int n) {
    return '$n Tiên ngọc';
  }

  @override
  String whM25b(String n) {
    return '+ $n Linh thạch';
  }

  @override
  String get whM50 => 'Hào quang hoặc kiếm ảnh';

  @override
  String get whM50b => 'tùy ngươi chọn';

  @override
  String get whM100 => 'Món còn lại';

  @override
  String whM100b(String n) {
    return '≤ $n Tiên ngọc';
  }

  @override
  String get whClaimed => 'đã nhận';

  @override
  String whAtSpin(int n) {
    return 'ở lượt $n';
  }

  @override
  String whChoiceLabel(String spin, String name) {
    return 'Lượt $spin cho $name; chạm để đổi';
  }

  @override
  String whChoiceSet(String spin, String name) {
    return 'Lượt $spin sẽ cho $name';
  }

  @override
  String get whOdds => 'Tỷ lệ';

  @override
  String get whOddsTitle => 'Tỷ lệ · mọi giải';

  @override
  String whGuarantee(String n) {
    return 'Chắc chắn trước lượt $n';
  }

  @override
  String whGuaranteeLine(String n) {
    return 'tối đa $n Tiên ngọc khi không có xu';
  }

  @override
  String get whEveryPrize => 'Mọi giải, mọi tỷ lệ';

  @override
  String whSum(String pct) {
    return 'tổng cộng $pct';
  }

  @override
  String whFooter(String n) {
    return 'Không bao giờ có sức mạnh, Linh khí, cảnh giới hay Nhân quả. Món đã có sẽ đổi thành $n Hoa đăng.';
  }

  @override
  String whOddsRules(String m10, int m25, String dup, int per, int cap) {
    return 'Mọi lượt, miễn phí hay Tiên ngọc, đều tính vào mốc: 10 → $m10 Hoa đăng, 25 → $m25 Tiên ngọc + Linh thạch, 50 → món ngươi chọn, 100 → món còn lại. Món đã có sẽ đổi thành $dup Hoa đăng. Tiên ngọc chỉ dùng khi hết xu miễn phí: $per Tiên ngọc mỗi lượt, tối đa $cap lượt mỗi ngày, không áp dụng ở Bỉ và Hà Lan. Giải thưởng không bao giờ là trang bị sức mạnh, Linh khí, cảnh giới hay Nhân quả.';
  }

  @override
  String get kmTitle => 'Đặc Ân Tiền Kiếp';

  @override
  String kmSub(String earned, String spent, String life) {
    return 'Nhân quả · nhận $earned · tiêu $spent · Kiếp $life';
  }

  @override
  String get kmKarma => 'Nhân quả';

  @override
  String kmKarmaLabel(String n) {
    return 'Có $n Nhân quả';
  }

  @override
  String get kmDao => 'Đạo';

  @override
  String get kmBody => 'Thân';

  @override
  String get kmFortune => 'Phúc';

  @override
  String get kmBranches => 'Nhánh đặc ân';

  @override
  String kmBranchLabel(String branch) {
    return 'Nhánh $branch';
  }

  @override
  String kmRanks(String n) {
    return '$n bậc';
  }

  @override
  String get kmRank1 => '1 bậc';

  @override
  String kmBranchTotal(String branch, String n, String k) {
    return '$branch · $n đặc ân\ntổng $k Nhân quả';
  }

  @override
  String kmRankOf(String r, String m) {
    return 'Bậc <w>$r</w> / $m';
  }

  @override
  String kmNeeds(String name, String r) {
    return 'cần $name $r';
  }

  @override
  String kmNeedsOne(String name) {
    return 'cần $name';
  }

  @override
  String kmLearn(String n) {
    return 'Học · $n';
  }

  @override
  String get kmLearned => 'Đã học';

  @override
  String get kmLocked => 'Chưa mở';

  @override
  String kmLearnLabel(String name, String n) {
    return 'Học $name với $n Nhân quả';
  }

  @override
  String kmNotEnough(String n) {
    return 'Cần thêm $n Nhân quả';
  }

  @override
  String kmLearnedToast(String name, String r) {
    return '$name · bậc $r';
  }

  @override
  String kmRespecFree(String jade) {
    return 'Tẩy điểm · <j>miễn phí</j> một lần, sau đó $jade Tiên ngọc';
  }

  @override
  String kmRespecJade(String jade) {
    return 'Tẩy điểm · $jade Tiên ngọc';
  }

  @override
  String get kmRespecToken => 'Tẩy điểm · Lệnh Luân Hồi';

  @override
  String get kmRespecConfirm => 'Chạm lần nữa để tẩy điểm';

  @override
  String kmRespecDone(String n) {
    return 'Đã hoàn đặc ân · +$n Nhân quả';
  }

  @override
  String get kmRespecNone => 'Không có đặc ân để hoàn';

  @override
  String get kmRespecShort => 'Không đủ Tiên ngọc';

  @override
  String kmNextRebirth(String n) {
    return 'Lần luân hồi tới +$n Nhân quả';
  }

  @override
  String kmFooter(String list) {
    return 'Nhân quả không bao giờ mất và không mua được bằng Tiên ngọc · Đặc ân đã có: $list';
  }

  @override
  String get kmFooterNone =>
      'Nhân quả không bao giờ mất và không mua được bằng Tiên ngọc';

  @override
  String kmOwnedGroup(String list, String branch) {
    return '$list ($branch)';
  }

  @override
  String kmOpens(String r, String name, String what) {
    return 'Bậc $r mở <l>$name</l>: $what';
  }

  @override
  String kmTotalNote(String m, String k) {
    return '$m bậc · tổng $k Nhân quả';
  }

  @override
  String kmTotalNote1(String k) {
    return 'Một bậc · $k Nhân quả';
  }

  @override
  String kmNodeLabel(String name, String r, String m, String cost) {
    return '$name, bậc $r trên $m, $cost Nhân quả mỗi bậc';
  }

  @override
  String kmNodeLocked(String name, String need, String cost) {
    return '$name, chưa mở, $need, $cost Nhân quả';
  }

  @override
  String kmSelected(String name) {
    return 'Đặc ân đã chọn: $name';
  }

  @override
  String get kmDLingeringQi =>
      '<j>+5% tốc độ linh khí</j> mỗi bậc, ở mọi hoạt động và mọi kiếp.';

  @override
  String get kmWLingeringQi => 'linh khí nhanh hơn';

  @override
  String get kmDSteadyPalm =>
      '<j>+25% thu được mỗi lần chạm</j> mỗi bậc: mỗi lần chạm tu sĩ cho 1.25 giây tốc độ, đến <g>2 giây ở bậc 4</g>. Áp dụng cho Linh khí và Tôi thể.';

  @override
  String get kmWSteadyPalm => 'chạm mạnh hơn';

  @override
  String get kmDStillWaters =>
      'Nạp lại nhanh hơn: <j>+15% tốc độ linh khí và Tôi thể</j> mỗi bậc khi bể <g>chưa đầy</g>. Không ảnh hưởng tăng trưởng.';

  @override
  String get kmWStillWaters => 'nạp lại nhanh hơn';

  @override
  String get kmDDaoHeart =>
      '<j>+5% tỷ lệ đột phá linh khí</j> mỗi bậc ở mọi lần tung quan ải cảnh giới.';

  @override
  String get kmWDaoHeart => '+5% tỷ lệ đột phá';

  @override
  String get kmDReincarnatedProdigy =>
      'Kiếp mới bắt đầu ở <j>Khí Hải 9</j>, bỏ qua các cảnh giới đầu, với <g>bể đầy</g>.';

  @override
  String get kmWReincarnatedProdigy => 'bắt đầu ở Khí Hải 9';

  @override
  String get kmDTribulationScar => '<j>−10% sát thương thiên kiếp</j> mỗi bậc.';

  @override
  String get kmWTribulationScar => 'thiên kiếp nhẹ hơn';

  @override
  String get kmDBornAtFoundation =>
      'Kiếp mới bắt đầu ở <j>Trúc Cơ 1</j> (thay Thiên Kiêu Chuyển Thế), với <g>bể đầy</g>.';

  @override
  String get kmWBornAtFoundation => 'bắt đầu ở Trúc Cơ';

  @override
  String get kmDHeavensFavor =>
      '<j>+10% thu hoạch luân hồi về sau</j> mỗi bậc: hệ số Linh khí và Thân thể của mọi lần luân hồi sau.';

  @override
  String get kmWHeavensFavor => 'luân hồi được nhiều hơn';

  @override
  String get kmDMuscleMemory =>
      '<j>+5% EXP thuần thục</j> mỗi bậc ở mọi bài luyện.';

  @override
  String get kmWMuscleMemory => 'thuần thục nhanh hơn';

  @override
  String get kmDIronWill => '<j>+5% Tôi thể</j> mỗi bậc.';

  @override
  String get kmWIronWill => 'tôi thể nhanh hơn';

  @override
  String get kmDBattleInstinct =>
      '<j>+5% Công và Thủ</j> khi chiến đấu mỗi bậc.';

  @override
  String get kmWBattleInstinct => 'mạnh hơn khi chiến đấu';

  @override
  String get kmDQuickRecovery =>
      'Mỗi tầng thương thế <j>ngắn hơn 1 phút</j> mỗi bậc (5 → 4 → 3 phút).';

  @override
  String get kmWQuickRecovery => 'thương thế ngắn hơn';

  @override
  String get kmDBloodlineAwakening => 'Thú Huyết bộc phát <j>+50%</j>.';

  @override
  String get kmWBloodlineAwakening => 'Thú Huyết mạnh hơn';

  @override
  String get kmDSecondTrainingSlot =>
      'Chạy <j>2 bài luyện cùng lúc</j> khi Luyện thể.';

  @override
  String get kmWSecondTrainingSlot => '2 bài luyện cùng lúc';

  @override
  String get kmDRebornBody =>
      'Kiếp mới bắt đầu với <j>Đồng Bì đã thành</j>: Thiết Cốt trọng 1, <g>bể Khí huyết đầy</g>.';

  @override
  String get kmWRebornBody => 'bắt đầu ở Thiết Cốt';

  @override
  String get kmDMerchantsMemory =>
      'Giữ thêm <j>+5% Linh thạch</j> mỗi bậc khi luân hồi (10% → tối đa <g>35%</g>).';

  @override
  String get kmWMerchantsMemory => 'giữ nhiều linh thạch hơn';

  @override
  String get kmDDisciplinedRoutine =>
      '<j>+1 bước Lịch trình</j> (3 → 4, rồi 5) và mở <g>điều kiện thời gian / Khí huyết / Linh khí</g> cho mọi bước, để vòng lặp có thể là \"Luyện thể đến khi Khí huyết đầy, Đả tọa 1 giờ\".';

  @override
  String get kmWDisciplinedRoutine => 'thêm bước Lịch trình';

  @override
  String get kmDLuckyStar =>
      '<j>+3% tỷ lệ rơi đồ hiếm</j> mỗi bậc từ yêu thú bản đồ.';

  @override
  String get kmWLuckyStar => 'rơi đồ hiếm nhiều hơn';

  @override
  String get kmDMapMemory =>
      'Bản đồ đã mở cùng <j>Nơi tĩnh tu và Diễn võ trường</j> được giữ qua luân hồi. Mỗi nơi vẫn cần <g>cảnh giới tối thiểu</g>; vẫn tính phí duy trì.';

  @override
  String get kmWMapMemory => 'bản đồ vẫn mở';

  @override
  String get kmDLongMeditation =>
      '<j>+2 giờ giới hạn ngoại tuyến</j>: bế quan được trả công lâu hơn.';

  @override
  String get kmWLongMeditation => '+2 giờ ngoại tuyến';

  @override
  String get kmDDungeonSweeper =>
      'Bậc bí cảnh đã vượt ở tiền kiếp có thể <j>càn quét ngay</j>.';

  @override
  String get kmWDungeonSweeper => 'càn quét bậc cũ';

  @override
  String get kmDBondedWeapon =>
      'Vũ khí đang trang bị <j>bỏ qua yêu cầu cảnh giới</j>.';

  @override
  String get kmWBondedWeapon => 'vũ khí bỏ qua cảnh giới';

  @override
  String get kmDExtraHands => '<j>+1 ô tạp dịch</j> cho kỹ năng sống.';

  @override
  String get kmWExtraHands => '+1 ô tạp dịch';

  @override
  String get kmDBiggerQueue => 'Hàng đợi việc kỹ năng sống tăng lên <j>5</j>.';

  @override
  String get kmWBiggerQueue => 'hàng đợi 5 việc';

  @override
  String get kmDPreparedMind =>
      '<j>Bộ trang bị tự đổi</j> khi hoạt động thay đổi (Chiến đấu / Đả tọa / Luyện thể).';

  @override
  String get kmWPreparedMind => 'tự đổi bộ theo hoạt động';

  @override
  String get twTitle => 'Tháp Thử Luyện';

  @override
  String twYouFloor(String floor) {
    return 'Ngươi, tầng $floor';
  }

  @override
  String get twReset => 'Làm mới';

  @override
  String twResetLabel(String t) {
    return 'Làm mới hằng tuần sau $t';
  }

  @override
  String get twFloor => 'TẦNG';

  @override
  String get twBestWeek => 'Cao nhất tuần này';

  @override
  String get twCheckpoint => 'Điểm lưu';

  @override
  String twFloorPower(String m) {
    return 'Mỗi tầng sức mạnh $m';
  }

  @override
  String get twNext => 'Kế · ';

  @override
  String twFloorN(String n) {
    return 'Tầng $n';
  }

  @override
  String twFoes(String type, String elem, String n) {
    return '$type · $elem · $n địch';
  }

  @override
  String twFoe1(String type, String elem) {
    return '$type · $elem · 1 địch';
  }

  @override
  String twBossFoe(String elem) {
    return 'Thủ lĩnh · $elem · 1 địch';
  }

  @override
  String twPreviewLabel(String n, String name, String k) {
    return 'Xem trước tầng kế: Tầng $n, $name nhân $k';
  }

  @override
  String twRecommended(String n) {
    return 'Đề xuất <g>$n</g> lực chiến';
  }

  @override
  String twYoursLow(String n) {
    return 'Của ngươi <r>$n</r>';
  }

  @override
  String twYoursOk(String n) {
    return 'Của ngươi <j>$n</j>';
  }

  @override
  String get twSafe => 'An toàn';

  @override
  String get twRisky => 'Mạo hiểm';

  @override
  String twBossChip(String f, String name) {
    return '$f · $name';
  }

  @override
  String get twChest => 'Rương tuần';

  @override
  String get twChestSub => 'theo tầng cao nhất · nhận khi làm mới';

  @override
  String get twChestLabel => 'Rương tuần theo tầng cao nhất tuần này';

  @override
  String twJade(String n) {
    return '$n Tiên ngọc';
  }

  @override
  String twFrag(String n) {
    return '$n Mảnh';
  }

  @override
  String get twEgg => 'Trứng';

  @override
  String get twClaimed => 'Đã nhận';

  @override
  String twBoard(String realm) {
    return 'Bảng xếp hạng · nhóm $realm';
  }

  @override
  String get twBoardSub =>
      'Top 10 trên 100 nhận Khung Tháp Chủ · hòa thì xét người vượt nhanh nhất';

  @override
  String twBoardLabel(String realm) {
    return 'Bảng xếp hạng: nhóm $realm';
  }

  @override
  String get twLeaderboards => 'Bảng xếp hạng';

  @override
  String get twPoolsLabel => 'Ngươi leo tháp bằng bể hiện có';

  @override
  String get twMeditateFirst => 'Đả tọa trước';

  @override
  String get twTrainFirst => 'Luyện thể trước';

  @override
  String get twChallenge => 'Khiêu chiến';

  @override
  String twChallengeSub(String n) {
    return 'Tầng $n · một trận';
  }

  @override
  String get twClimb => 'Leo';

  @override
  String get twClimbSub => 'đến khi thua';

  @override
  String get twClimbLabel => 'Leo: tự đánh từng tầng đến khi thua lần đầu';

  @override
  String twFooter(
    String every,
    String pct,
    String min,
    String f,
    String jade,
    String n,
  ) {
    return 'Mỗi $every tầng hồi $pct% Khí huyết và Linh khí · thua bị Nội thương ($min phút) · lần đầu vượt tầng $f: $jade Tiên ngọc + Tinh luyện thạch ×$n';
  }

  @override
  String twCleared(String n) {
    return 'Đã vượt tầng $n';
  }

  @override
  String twClimbed(String a, String b) {
    return 'Đã vượt tầng $a–$b';
  }

  @override
  String twLost(String n) {
    return 'Tầng $n đánh bại ngươi · Nội thương';
  }

  @override
  String twStones(String n) {
    return '+$n Linh thạch';
  }

  @override
  String get mfTitle => 'Mảnh Ký Ức';

  @override
  String get mfSub => 'Nhật ký Tiền kiếp · mỗi cảnh giới một ký ức';

  @override
  String mfCount(String n, String m) {
    return '$n / $m';
  }

  @override
  String get mfRemembered => 'Đã nhớ lại';

  @override
  String mfNext(String realm) {
    return 'Kế: đạt <w>$realm</w>';
  }

  @override
  String get mfAll => 'Đã nhớ lại mọi ký ức';

  @override
  String mfFragment(String n) {
    return 'Mảnh $n';
  }

  @override
  String mfNewest(String n, String realm) {
    return 'Mảnh $n · $realm · mới nhất';
  }

  @override
  String mfOpenLabel(String n, String realm) {
    return 'Mảnh $n · $realm';
  }

  @override
  String mfRememberedAt(String realm) {
    return 'Nhớ lại khi đột phá $realm';
  }

  @override
  String get mfReplay => 'Xem lại ký ức';

  @override
  String mfPath(String n) {
    return 'Nhiệm vụ Tu Tiên Lộ <b>Chương $n</b> nối tiếp ký ức này.';
  }

  @override
  String mfLocked(String realm) {
    return 'Đạt $realm để nhớ lại';
  }

  @override
  String mfLockedLabel(String n, String realm) {
    return 'Mảnh $n, chưa mở: đạt $realm';
  }

  @override
  String get mfLast => 'Ký ức cuối cùng chờ ở bên kia Phi Thăng';

  @override
  String get mfUnwritten => 'Ký ức này vẫn còn mờ.';

  @override
  String get inSkip => 'Bỏ qua';

  @override
  String get inLine1 =>
      '\"Đã từng có lúc, ta đứng trên tất cả dưới gầm trời…\"';

  @override
  String get inLine2 => '\"…cho đến khi kẻ ta tin nhất đâm sau lưng ta.\"';

  @override
  String get inLine3a => '\"Thân xác này… yếu đuối quá.\"';

  @override
  String get inLine3b => '\"Nhưng ta nhớ hết mọi chuyện.\"';

  @override
  String get inTapContinue => 'Chạm để tiếp tục';

  @override
  String get inPlace => 'Buổi sáng · túp lều trong làng · Khai Mạch 1';

  @override
  String get inPastTitle => '[DANH HIỆU TIỀN KIẾP]';

  @override
  String get inGame => 'Nhàn Tu Tiên';

  @override
  String get inTagline => 'TRỞ LẠI ĐỈNH CAO';

  @override
  String get inTapMeridians => 'Chạm để khai mở kinh mạch';

  @override
  String get ptTitle => 'Linh sủng';

  @override
  String get ptActiveChip => 'Xuất chiến · chiến đấu cạnh ngươi';

  @override
  String get ptPassiveSlots => 'Ô bị động';

  @override
  String ptSlotN(String n) {
    return 'Ô $n';
  }

  @override
  String ptReach(String at) {
    return 'Đạt $at';
  }

  @override
  String get ptEmpty => 'Trống';

  @override
  String get ptRoster => 'Danh sách';

  @override
  String ptOfTotal(String total) {
    return 'trên $total';
  }

  @override
  String get ptIncubator => 'Lò ấp';

  @override
  String get ptIncubatorPlace => 'Đặt trứng';

  @override
  String ptLv(String n) {
    return 'Lv $n';
  }

  @override
  String ptStageEl(String stage, String element) {
    return 'Giai đoạn $stage · $element';
  }

  @override
  String ptBond(String n) {
    return 'Gắn kết $n';
  }

  @override
  String get ptHealer => 'Trị liệu';

  @override
  String ptAssistStage(String mult, String stage) {
    return 'Hỗ trợ $mult · Giai đoạn $stage';
  }

  @override
  String ptEvery(String s) {
    return 'mỗi $s giây';
  }

  @override
  String ptHeals(String pct, String perMin) {
    return 'Hồi <j>$pct Khí huyết tối đa</j> ≈ <j>$perMin Khí huyết/phút</j> khi chiến đấu.';
  }

  @override
  String ptHealsYou(String pct, String perMin) {
    return 'Hồi cho ngươi <j>$pct Khí huyết tối đa</j> ≈ <j>$perMin Khí huyết/phút</j> khi chiến đấu';
  }

  @override
  String get ptPushesBack => ' Đẩy lùi ngưỡng rút lui.';

  @override
  String ptShieldLine(String pct) {
    return 'Khiêu khích và che chắn ngươi <j>$pct Khí huyết tối đa</j> (8 giây).';
  }

  @override
  String get ptRootLine => 'Định thân địch 3 giây.';

  @override
  String ptRoarLine(String pct) {
    return 'Công của ngươi <j>+$pct</j> trong 5 giây.';
  }

  @override
  String get ptPoisonLine =>
      'Gây độc địch: mỗi giây 2% Khí huyết tối đa của nó trong 6 giây.';

  @override
  String ptDefDownLine(String pct) {
    return 'Địch <j>−$pct Thủ</j> trong 6 giây.';
  }

  @override
  String ptDmgLine(String pct, String power, String status) {
    return 'Gây <j>$pct</j> sức mạnh hỗ trợ (<j>$power</j>)$status.';
  }

  @override
  String get ptPlusBurn => ' + Thiêu đốt';

  @override
  String get ptPlusSlow => ' + Làm chậm';

  @override
  String get ptPlusFreeze => ' + cơ hội Đóng băng';

  @override
  String ptPity(String boss) {
    return 'Bảo hiểm bắt · $boss';
  }

  @override
  String ptDoubleAt(String n) {
    return '×2 ở $n';
  }

  @override
  String get ptTagActive => 'Xuất chiến';

  @override
  String get ptTagPassive => 'Bị động';

  @override
  String get ptTagEvolve => 'Tiến hóa!';

  @override
  String get ptNoPets =>
      'Chưa có linh sủng. Ấp trứng trong Lò ấp hoặc bắt từ thủ lĩnh.';

  @override
  String get ptNoActive =>
      'Chưa có linh sủng xuất chiến. Mở một linh sủng và chọn Xuất chiến.';

  @override
  String get ptNoRestingPets => 'Mọi linh sủng đã có ô.';

  @override
  String get ptNoEggs => 'Trứng rơi ở Vạn Thú Cốc';

  @override
  String get ptLockedToast => 'Linh sủng mở ở Nguyên Anh 1';

  @override
  String ptIncubatorBody(String tier, String time) {
    return 'Trứng T$tier nở sau <b>$time</b>.';
  }

  @override
  String ptIncubatorLabel(String tier, String time) {
    return 'Lò ấp: Trứng Linh Thú bậc $tier nở sau $time';
  }

  @override
  String get ptSpeedAd => 'Xem quảng cáo · −30 phút';

  @override
  String ptSpeedJade(String n) {
    return '$n Tiên ngọc · −30 phút';
  }

  @override
  String ptAdsLeft(String n) {
    return 'còn $n hôm nay';
  }

  @override
  String ptActiveLabel(String name, String level) {
    return 'Linh sủng xuất chiến: $name, cấp $level. Mở chi tiết';
  }

  @override
  String ptSlotLockedLabel(String n, String at) {
    return 'Ô bị động $n: chưa mở, mở ở $at';
  }

  @override
  String ptSlotEmptyLabel(String n) {
    return 'Ô bị động $n: trống, chọn linh sủng';
  }

  @override
  String ptPassiveLabel(String slot, String name, String level, String line) {
    return 'Ô bị động $slot: $name, cấp $level, $line';
  }

  @override
  String ptTileLabel(String name, String level, String rarity) {
    return '$name, cấp $level, $rarity';
  }

  @override
  String ptUndiscoveredLabel(String name, String source) {
    return '$name, chưa phát hiện: $source';
  }

  @override
  String get ptStatQi => 'Linh khí';

  @override
  String get ptStatHp => 'Khí huyết';

  @override
  String get ptStatAtk => 'Công';

  @override
  String get ptStatDef => 'Thủ';

  @override
  String get ptStatSpd => 'Tốc độ';

  @override
  String get ptStatDodge => 'Né tránh';

  @override
  String get ptStatCrit => 'Bạo kích';

  @override
  String get ptStatCritDmg => 'ST bạo kích';

  @override
  String get ptStatTemper => 'Tôi thể';

  @override
  String get ptStatFarming => 'Tốc độ trồng trọt';

  @override
  String get ptStatMining => 'Tốc độ khai khoáng';

  @override
  String get ptStatFishing => 'Tốc độ câu cá';

  @override
  String get ptStatAlchemy => 'Tốc độ luyện đan';

  @override
  String get ptStatMaxQi => 'Linh khí tối đa';

  @override
  String get ptStatOffline => 'hiệu quả chiến đấu ngoại tuyến';

  @override
  String get ptStatStones => 'Linh thạch nhận được';

  @override
  String get ptStatAll => 'mọi thuộc tính';

  @override
  String get ptStatLightning => 'Kháng Lôi';

  @override
  String get ptBackToPets => 'Về Linh sủng';

  @override
  String get ptNotOwned => 'Ngươi chưa có linh sủng này.';

  @override
  String get ptLine => 'Dòng';

  @override
  String ptStageOf(String n) {
    return 'Giai đoạn $n trên 3';
  }

  @override
  String ptLineOf(String name) {
    return 'Dòng $name';
  }

  @override
  String ptFrom(String tier, String source) {
    return 'T$tier · $source';
  }

  @override
  String get ptSrcEgg => 'từ trứng Vạn Thú Cốc';

  @override
  String ptSrcCapture(String boss) {
    return 'bắt từ $boss';
  }

  @override
  String get ptSrcD6 => 'từ Long Cung';

  @override
  String ptBondOf(String n, String max) {
    return 'Gắn kết $n / $max';
  }

  @override
  String ptBondPassive(String pct) {
    return '+$pct% bị động';
  }

  @override
  String ptStageLabel(String stage, String name, String state) {
    return 'Giai đoạn $stage: $name, $state';
  }

  @override
  String get ptCurrent => 'hiện tại';

  @override
  String get ptDone => 'xong';

  @override
  String get ptLocked => 'chưa mở';

  @override
  String get ptRoleActive => 'Xuất chiến';

  @override
  String get ptRolePassive => 'Bị động';

  @override
  String get ptRoleRest => 'Nghỉ';

  @override
  String get ptNoSlot => 'Không còn ô bị động trống';

  @override
  String ptXpOf(String a, String b) {
    return '$a / $b EXP';
  }

  @override
  String ptXpToLv(String xp, String level) {
    return '$xp EXP đến Lv $level';
  }

  @override
  String ptStageCap(String level) {
    return 'Giới hạn giai đoạn Lv $level';
  }

  @override
  String get ptAtCap => 'Giới hạn giai đoạn';

  @override
  String get ptEvolveToGrow => 'Tiến hóa để tiếp tục lớn';

  @override
  String ptAssistRole(String role) {
    return 'Hỗ trợ · $role';
  }

  @override
  String get ptPassive => 'Bị động';

  @override
  String ptPassiveFrom(String mult, String levels) {
    return 'Giai đoạn $mult · +$levels% từ cấp';
  }

  @override
  String get ptAnySlot => 'hiệu lực ở mọi ô';

  @override
  String get ptRestNote => 'đặt vào ô để dùng';

  @override
  String get ptFeed => 'Cho ăn';

  @override
  String ptFeedLine(String food, String n, String xp, String level) {
    return '$food ×$n → <j>+$xp EXP</j> · đạt <b>Lv $level</b>';
  }

  @override
  String get ptCapMark => ' (tối đa)';

  @override
  String get ptFoodRule =>
      'Thức ăn bậc cao hơn linh sủng: +50% EXP · thú hạch cho 25% so với thức ăn cùng bậc';

  @override
  String ptFoodRuleBonus(String food, String pet) {
    return 'Thức ăn T$food cho linh sủng T$pet: +50% EXP · thú hạch cho 25% so với thức ăn cùng bậc';
  }

  @override
  String ptFoodLabel(String food, String n, String xp) {
    return '$food, có $n, +$xp EXP';
  }

  @override
  String get ptFewer => 'Bớt';

  @override
  String get ptMore => 'Thêm';

  @override
  String ptEvolveTo(String name) {
    return 'Tiến hóa → $name';
  }

  @override
  String ptStageN(String n) {
    return 'Giai đoạn $n';
  }

  @override
  String ptReqLevel(String n) {
    return 'Cấp linh sủng $n';
  }

  @override
  String ptReqStones(String n) {
    return 'Linh thạch $n';
  }

  @override
  String ptStage3Later(String name, String n) {
    return 'Giai đoạn 3 sau: $name ×$n';
  }

  @override
  String get ptEvolveBtn => 'Tiến hóa';

  @override
  String ptEvolveLocked(String level) {
    return 'Tiến hóa · Lv $level';
  }

  @override
  String get ptEvolveNeeds => 'Chưa đủ điều kiện';

  @override
  String get ptMaxStage => 'Giai đoạn cuối';

  @override
  String ptFeedLabel(String n, String food) {
    return 'Cho ăn $n $food';
  }

  @override
  String get ptMax => 'Tối đa';

  @override
  String get ptMaxLabel => 'Cho ăn đủ để lên cấp kế tiếp';

  @override
  String get ptAtCapToast => 'Giới hạn giai đoạn · tiến hóa';

  @override
  String ptNoFood(String food) {
    return 'Hết $food';
  }

  @override
  String get fdTitle => 'Linh điền';

  @override
  String get fdResidue => 'Bã thuốc';

  @override
  String get fdSeeds => 'hạt giống';

  @override
  String fdFarming(String n) {
    return 'Trồng trọt $n';
  }

  @override
  String get fdHarvestTag => 'Thu hoạch!';

  @override
  String get fdPlant => 'Trồng';

  @override
  String get fdEmpty => 'Trống';

  @override
  String get fdLocked => 'Chưa mở';

  @override
  String fdCross(
    String plot,
    String beside,
    String chance,
    String target,
    String soil,
  ) {
    return 'Thu hoạch ô $plot cạnh $beside: <b>$chance</b> ra <b>hạt $target</b> (đất $soil).';
  }

  @override
  String fdCrossNext(String soil, String level, String chance) {
    return ' Đất $soil ở Trồng trọt $level nâng lên $chance.';
  }

  @override
  String get fdCrossIdle =>
      'Trồng các loại thảo dược khác nhau cạnh nhau: thu hoạch có thể rơi hạt của loại cao hơn.';

  @override
  String get fdStore => 'Kho';

  @override
  String get fdNeverWither => 'cây không bao giờ héo';

  @override
  String get fdPouch => 'Túi hạt · chạm một hạt, rồi chạm một ô';

  @override
  String get fdSeedTag => 'hạt';

  @override
  String get fdSeedReturn => 'Mỗi lần thu hoạch trả lại một hạt, 20% được hai.';

  @override
  String get fdPlantAll => 'Trồng hết';

  @override
  String get fdTendAll => 'Chăm hết';

  @override
  String get fdHarvest => 'Thu hoạch';

  @override
  String get fdFertilize => 'Bón phân';

  @override
  String get fdPlantAllLabel => 'Trồng hạt đã chọn vào mọi ô trống';

  @override
  String get fdTendAllLabel =>
      'Chăm mọi ô đang lớn: giảm 10% thời gian sinh trưởng';

  @override
  String fdHarvestLabel(String n) {
    return 'Thu hoạch $n ô đã chín';
  }

  @override
  String get fdFertilizeLabel =>
      'Bón phân: vùi Bã Thuốc vào một ô, thêm 15% sản lượng';

  @override
  String get fdNoSeeds => 'Túi không có hạt';

  @override
  String get fdNoEmpty => 'Không có ô trống';

  @override
  String get fdNothingRipe => 'Chưa có gì chín';

  @override
  String get fdNothingToTend => 'Đã chăm mọi ô';

  @override
  String get fdNoResidue => 'Không có Bã Thuốc';

  @override
  String get fdNothingToFertilize => 'Không có ô để bón';

  @override
  String fdPlotN(String n) {
    return 'Ô $n';
  }

  @override
  String fdPlotBuyBody(String level, String price) {
    return 'Cần Trồng trọt $level · <b>$price</b> Linh thạch';
  }

  @override
  String fdBuyPlot(String price) {
    return 'Mua · $price';
  }

  @override
  String fdPlotBody(String time, String soil) {
    return 'Chín sau <b>$time</b> · đất $soil';
  }

  @override
  String get fdTend => 'Chăm (tưới)';

  @override
  String get fdTendNote => '−10% thời gian còn lại, mỗi vụ một lần';

  @override
  String get fdBuryCore => 'Vùi một Thú hạch';

  @override
  String fdCoreNote(String core) {
    return '$core: +25% sản lượng';
  }

  @override
  String fdCoreNeed(String tier) {
    return 'Cần Thú hạch T$tier trở lên';
  }

  @override
  String get fdBuryResidue => 'Vùi Bã Thuốc';

  @override
  String get fdResidueNote => '+15% sản lượng, −10% thời gian sinh trưởng';

  @override
  String get fdSpeedAd => 'Xem quảng cáo · −30 phút';

  @override
  String fdSoilUp(String soil) {
    return 'Đất $soil';
  }

  @override
  String fdSoilCost(String stones) {
    return '$stones Linh thạch + nguyên liệu';
  }

  @override
  String fdSeedLocked(String level) {
    return 'Cần Trồng trọt $level';
  }

  @override
  String fdSeedLabel(String herb, String n) {
    return 'Hạt $herb, $n';
  }

  @override
  String fdSeedLockedLabel(String herb, String level) {
    return 'Hạt $herb, cần Trồng trọt $level';
  }

  @override
  String fdPlotReadyLabel(String n, String herb) {
    return 'Ô $n: $herb, sẵn sàng thu hoạch';
  }

  @override
  String fdPlotGrowingLabel(String n, String herb, String time) {
    return 'Ô $n: $herb, còn $time';
  }

  @override
  String fdPlotEmptyLabel(String n) {
    return 'Ô $n: trống, hãy gieo hạt';
  }

  @override
  String fdPlotLockedLabel(String n, String level, String price) {
    return 'Ô $n: chưa mở, cần Trồng trọt $level và $price Linh thạch';
  }

  @override
  String lfSourceFields(String level) {
    return 'Linh điền · Trồng trọt $level';
  }

  @override
  String lfKarmaSplit(String qi, String body) {
    return '$qi Linh khí · $body Thân thể';
  }

  @override
  String bvHealerPet(String name) {
    return 'Linh sủng trị liệu: $name';
  }

  @override
  String bvHealerHeals(String perMin) {
    return 'Linh sủng hồi ~$perMin Khí huyết/phút khi chiến đấu và đẩy lùi ngưỡng rút lui.';
  }

  @override
  String get bvHealerNoneYet =>
      'Đặt linh sủng trị liệu (Ngọc Thố, Tinh Kình Non) vào ô xuất chiến: nó hồi máu khi chiến đấu và đẩy lùi ngưỡng rút lui.';

  @override
  String get bvRetreatToast => 'Ít máu · rút lui';

  @override
  String get bvRetreatToastLabel => 'Khí huyết thấp, rút lui để hồi phục';

  @override
  String get pvRecovering => 'Đang hồi phục';

  @override
  String get pvResting => 'Đang nghỉ';

  @override
  String get pvToBattle => 'Ra trận!';

  @override
  String rcBackAt(String pct) {
    return 'Ra trận lại ở $pct%';
  }

  @override
  String get rcReady => 'Ra trận lại!';

  @override
  String rcLabel(String now, String pct) {
    return 'Đang hồi phục, Khí huyết $now%, ra trận lại ở $pct%';
  }

  @override
  String rcResume(String pct) {
    return 'Tiếp tục $pct%';
  }

  @override
  String biBossOf(String place) {
    return 'Thủ lĩnh $place';
  }

  @override
  String biGuardianOf(String place) {
    return 'Thủ hộ $place';
  }

  @override
  String get biTapSkip => 'Chạm để bỏ qua';

  @override
  String biLabel(String boss, String title) {
    return '$boss xuất hiện. $title';
  }

  @override
  String get seCloudGuest => 'Khách · liên kết để giữ tiến độ';

  @override
  String get seCloudOffline => 'ngoại tuyến';

  @override
  String seCloudLinked(String ago) {
    return 'Đã liên kết · Google · $ago';
  }

  @override
  String get seCloudNow => 'vừa xong';

  @override
  String seCloudMin(int n) {
    return '$n phút trước';
  }

  @override
  String get seCloudWaiting => 'sắp lưu';

  @override
  String get seLinked => 'Đã liên kết';

  @override
  String get seLinkDone => 'Đã liên kết Google';

  @override
  String get seLinkFailed => 'Đăng nhập Google thất bại';

  @override
  String get seCloudFoundTitle => 'Tìm thấy bản lưu đám mây';

  @override
  String seCloudFoundBody(String realm, String hours) {
    return 'Tài khoản Google này đã có một tu sĩ: $realm · đã chơi $hours giờ. Tải về? Nó sẽ thay tiến độ trên thiết bị này.';
  }

  @override
  String get seLoadCloud => 'Tải bản lưu đám mây';

  @override
  String get seKeepDevice => 'Giữ thiết bị này';

  @override
  String get seKeepDeviceNote =>
      'Giữ tiến độ thiết bị này sẽ ghi đè bản lưu đám mây.';

  @override
  String get seDelete => 'Xóa tài khoản';

  @override
  String get seDeleteSub => 'vĩnh viễn';

  @override
  String get seDeleteTitle => 'Xóa tài khoản?';

  @override
  String get seDeleteBody =>
      'Tu sĩ, bản lưu đám mây và tài khoản của ngươi sẽ bị xóa vĩnh viễn. Giao dịch vẫn gắn với tài khoản Google Play và có thể khôi phục. Không thể hoàn tác.';

  @override
  String get seDeleteConfirm => 'Xóa vĩnh viễn';

  @override
  String get seDeleteFailed =>
      'Không kết nối được máy chủ. Hãy thử lại khi có mạng.';

  @override
  String get seCancel => 'Hủy';

  @override
  String get shAdNone => 'Hiện chưa có quảng cáo. Hãy thử lại sau.';

  @override
  String get sePrivacyBody =>
      'Đọc cách chúng tôi xử lý dữ liệu, hoặc đổi các mục đích quảng cáo ngươi cho phép.';

  @override
  String get seAdChoices => 'Lựa chọn quyền riêng tư quảng cáo';

  @override
  String get seReadPolicy => 'Đọc chính sách';

  @override
  String get seOpenFailed => 'Không mở được trang';

  @override
  String get btBreaking => 'Đang đột phá';

  @override
  String get btHalfway => 'Nửa chặng!';

  @override
  String get btFlavor1 => 'Linh khí tụ về đan điền…';

  @override
  String get btFlavor2 => 'Kinh mạch căng cứng…';

  @override
  String get btFlavor3 => 'Bình chướng mỏng dần…';

  @override
  String get btFlavor4 => 'Bình chướng rung chuyển!';

  @override
  String get btFlavor5 => 'NGAY BÂY GIỜ!';

  @override
  String get btFlavorB1 => 'Huyết khí cuộn trào khắp thân…';

  @override
  String get btFlavorB2 => 'Gân cốt căng cứng…';

  @override
  String get btYourQi => 'Linh khí';

  @override
  String get btYourHp => 'Khí huyết';

  @override
  String get btHoldStop => 'giữ để dừng';

  @override
  String get btRunSuccess => 'Đột phá!';

  @override
  String get btContinue => 'Tiếp tục';

  @override
  String get btAgain => 'Lần nữa';

  @override
  String get btRecover => 'Hồi phục';

  @override
  String get btGainAtk => 'Công';

  @override
  String get btGainQi => 'Tốc độ linh khí';

  @override
  String get btGainHp => 'Khí huyết';

  @override
  String get btGainDef => 'Thủ';

  @override
  String get btGainTemper => 'Tôi thể';

  @override
  String get btFailQiLbl => 'Linh khí cạn kiệt';

  @override
  String get btFailQiTitle => 'Tẩu hỏa nhập ma';

  @override
  String get btFailQiLine =>
      'Bình chướng vẫn đứng vững. Linh khí đã cạn và kinh mạch đau nhức.';

  @override
  String get btFailHpLbl => 'Thân thể kiệt sức';

  @override
  String get btFailHpTitle => 'Nội thương';

  @override
  String get btFailHpLine => 'Thân thể gục ngã trước bình chướng.';

  @override
  String get btRollLbl => 'Bình chướng đã vỡ';

  @override
  String get btRollTitle => 'Thiên đạo phán xét…';

  @override
  String get btRollFailLbl => 'Thiên đạo phán xét';

  @override
  String get btRollFailTitle => 'Thiên đạo từ chối';

  @override
  String get btRollFailLine =>
      'Mất một nửa Linh khí. Cảm ngộ giúp lần tung sau dễ thành hơn.';

  @override
  String get btRollFailChip => '+1 Cảm ngộ · đã dùng đan tỷ lệ';

  @override
  String get btPillSwift => 'Tấn Tức\n×2 tốc độ';

  @override
  String get btPillSurge => 'Dũng Khí\n+1 huyệt';

  @override
  String get btPillDragon => 'Long Mạch\n×3 tốc độ';

  @override
  String get btPillMinorQi => 'Tiểu Hồi Khí\n+25% LK';

  @override
  String get btPillQi => 'Hồi Khí\n+50% LK';

  @override
  String get btPillHeal => 'Liệu Thương\n+30% KH';

  @override
  String get btPillGreaterHeal => 'Đại Liệu Thương\n+60% KH';

  @override
  String btFailChip(String name, String n, String min) {
    return '$name ×$n · kéo dài $min phút';
  }

  @override
  String get ntChannelOffline => 'Thu hoạch ngoại tuyến';

  @override
  String get ntChannelOfflineDesc =>
      'Khi thời gian vắng mặt chạm giới hạn ngoại tuyến';

  @override
  String get ntChannelRoutine => 'Lịch trình';

  @override
  String get ntChannelRoutineDesc => 'Khi Lịch trình dừng lúc ngươi vắng mặt';

  @override
  String get ntChannelDungeon => 'Bí cảnh';

  @override
  String get ntChannelDungeonDesc => 'Khi lượt bí cảnh hằng ngày được hồi lại';

  @override
  String get ntCapTitle => 'Thu hoạch đã đầy';

  @override
  String ntCapBody(String hours) {
    return 'Đã tích $hours giờ tu luyện. Hãy quay lại nhận.';
  }

  @override
  String get ntRoutineTitle => 'Lịch trình đã dừng';

  @override
  String ntRoutineBody(String name) {
    return '$name đã chạy xong. Tu sĩ của ngươi chờ lệnh mới.';
  }

  @override
  String get ntDungeonTitle => 'Lượt bí cảnh đã làm mới';

  @override
  String ntDungeonBody(String name) {
    return 'Lượt mới đang chờ ở $name.';
  }

  @override
  String get seNotifyDungeon => 'Lượt bí cảnh đã làm mới';

  @override
  String get tuTipNotify => 'Lịch trình chạy cả khi ngươi vắng mặt';

  @override
  String get tuNotifyMe => 'Báo cho ta';

  @override
  String mpAboutLine(String band, String n) {
    return '$band · $n bản đồ';
  }

  @override
  String mpAboutBoss(String boss, String state) {
    return 'Thủ lĩnh $boss · $state';
  }

  @override
  String mpAboutGround(String kind, String name, String mult, String sealed) {
    return '$kind: $name $mult$sealed';
  }

  @override
  String get mpAboutRule =>
      'Lần đầu hạ thủ lĩnh sẽ mở vùng đất kế tiếp và một nơi tu luyện. Mỗi nơi dùng được từ cảnh giới tối thiểu của nó.';

  @override
  String get mpAddedRoutine => 'Đã thêm vào Lịch trình';

  @override
  String get mpRoutineFull => 'Không còn bước Lịch trình trống';

  @override
  String get hpGrowQ => 'Làm sao để mạnh hơn?';

  @override
  String get hpGrowA =>
      'Tu luyện để tụ Linh khí, Luyện thể để rèn thân, và Chiến đấu để lấy Linh thạch và trang bị. Lịch trình có thể tự chuyển giữa chúng cho ngươi.';

  @override
  String get hpTapQ => 'Chạm có ích không?';

  @override
  String get hpTapA =>
      'Có. Mỗi lần chạm tu sĩ cho một giây tốc độ hiện tại, tối đa 10 lần chạm mỗi giây.';

  @override
  String get hpBreakQ => 'Đột phá hoạt động thế nào?';

  @override
  String get hpBreakA =>
      'Chạm tấm biển dưới tên ngươi để xem chi phí kế tiếp, trả bằng Linh khí (hoặc Khí huyết với luyện thể). Ngươi có thể đột phá liên tiếp nhiều lần.';

  @override
  String get hpBattleQ => 'Ngưỡng rút lui là gì?';

  @override
  String get hpBattleA =>
      '% Khí huyết mà tu sĩ ngừng đánh và luyện thể hồi lại. Chỉnh trong Cài đặt chiến đấu. Rút lui giữ tiến độ khu; thua trận đặt lại về 0/20.';

  @override
  String get hpAwayQ => 'Khi ta vắng mặt thì sao?';

  @override
  String hpAwayA(String hours) {
    return 'Hoạt động hoặc Lịch trình tiếp tục chạy tối đa $hours giờ. Quay lại để nhận những gì đã thu được.';
  }

  @override
  String get hpInjuryQ => 'Vì sao ta bị thương?';

  @override
  String get hpInjuryA =>
      'Đột phá thất bại hoặc thua trận có thể gây Tẩu hỏa nhập ma hoặc Nội thương. Mỗi tầng làm chậm Linh khí hoặc Tôi thể 20% cho đến khi lành. Tục Mạch Đan chữa được.';

  @override
  String get hpRebirthQ => 'Khi nào nên luân hồi?';

  @override
  String get hpRebirthA =>
      'Từ Kim Đan ngươi có thể bắt đầu kiếp mới với hệ số Linh khí và thân thể vĩnh viễn. Luân hồi khi tiến độ chậm như rùa.';

  @override
  String get hpSaveQ => 'Làm sao giữ tiến độ?';

  @override
  String get hpSaveA =>
      'Liên kết Google ở Cài đặt › Tài khoản. Bản lưu sẽ theo ngươi sang điện thoại mới.';

  @override
  String get spBody =>
      'Bị kẹt, gặp lỗi hay mất tiến độ? Hãy viết cho chúng tôi và ghi kèm ID người chơi.';

  @override
  String spPlayerId(String id) {
    return 'ID người chơi $id';
  }

  @override
  String get spEmail => 'Gửi email';

  @override
  String get spCopyId => 'Sao chép ID';

  @override
  String spNoMail(String email) {
    return 'Không tìm thấy ứng dụng email. Hãy viết tới $email.';
  }

  @override
  String get crGame => 'Nhàn Tu Tiên';

  @override
  String get crBy => 'Một trò chơi của Aimtera Labs';

  @override
  String get crEngine => 'Làm bằng Flutter và Flame.';

  @override
  String get crAudio => 'Nhạc và âm thanh tự tổng hợp.';

  @override
  String get crFonts =>
      'Phông chữ: Baloo 2, Nunito, Ma Shan Zheng, Noto Sans SC và ZCOOL KuaiLe, theo giấy phép SIL Open Font License.';

  @override
  String get crLicences => 'Giấy phép';

  @override
  String get seLanguageDevice => 'Ngôn ngữ thiết bị';

  @override
  String get seLanguageNote => 'Sẽ có thêm ngôn ngữ.';

  @override
  String get lfFiltersBody =>
      'Chọn hết sẽ chọn các phẩm chất này. Đồ đã khóa và đang trang bị không bao giờ bị chọn.';

  @override
  String lfFilterRarityLabel(String rarity, String n, String state) {
    return '$rarity, $n món, $state';
  }

  @override
  String get btSealed => 'phong ấn';

  @override
  String btSealedLine(String realm, String peak) {
    return '<b>$realm đang bị phong ấn.</b> $peak là đỉnh cao của phiên bản này.';
  }

  @override
  String btIfSucceedsMirror(String trib, String pct) {
    return '<r>Nếu thành công: Thiên kiếp $trib</r> sẽ đến: một bản sao của ngươi với $pct chỉ số, không có sét. Nó sao chép <b>Khí huyết hiện có</b>.';
  }

  @override
  String btParalysisFrom(String n, String p) {
    return ' (từ đạo $n, Tê liệt giảm hồi phục $p)';
  }

  @override
  String btGateItem(String name, String n, String source) {
    return '<b>$name ×$n</b> <s>$source</s>';
  }

  @override
  String bsSealedChanges(String stage) {
    return '$stage là đỉnh của thân thể trong phiên bản này.';
  }

  @override
  String get bsVisualJade => 'Da ánh lên sắc trắng xanh.';

  @override
  String get bsVisualGolden => 'Da phát ánh vàng khi luyện thể.';

  @override
  String bsSourceMiningOnly(String lvl) {
    return 'Khai khoáng $lvl';
  }

  @override
  String get ruResist => 'Kháng';

  @override
  String get tribDemonEye => 'tâm ma';

  @override
  String get tribDemonEyeLabel =>
      'Tâm Ma Kiếp: bản sao của chính ngươi, không có sét';

  @override
  String get tribDemonGlyph => '心魔';

  @override
  String tribParalysisA(String range) {
    return 'Đạo $range · Tê liệt';
  }

  @override
  String tribParalysisB(String p) {
    return '−$p hồi phục đến cuối';
  }

  @override
  String tribParalysisLine(String range, String p) {
    return 'Đạo $range gây Tê liệt: −$p hồi phục đến hết trận';
  }

  @override
  String get tribDemonLabel => 'Chỉ số của ngươi so với tâm ma';

  @override
  String get tribDemonAsks => 'Tâm ma của ngươi';

  @override
  String get tribDemonYou => 'Ngươi';

  @override
  String get tribDemonIt => 'Nó';

  @override
  String tribDemonWardOn(String p) {
    return 'Hộ Tâm Đan: Khí huyết nó −$p';
  }

  @override
  String tribDemonWardNone(String p) {
    return 'không có Hộ Tâm Đan (−$p Khí huyết nó)';
  }

  @override
  String tribDemonTimes(String win, String fall) {
    return 'ngươi phá nó trong $win, nó phá ngươi trong $fall';
  }

  @override
  String get tribNever => 'không bao giờ';

  @override
  String get f22Paralysis => 'Tê liệt';

  @override
  String f22ParalysisSub(String p) {
    return '−$p hồi phục';
  }

  @override
  String f22ParalysisLabel(String p) {
    return 'Tê liệt: hồi phục −$p đến hết trận';
  }

  @override
  String get f22Demon => 'Tâm Ma';

  @override
  String get f22DemonLabel => 'Tâm ma của ngươi, tấm gương tối của ngươi';

  @override
  String f22HeroDuelLabel(String name) {
    return '$name đối mặt tâm ma';
  }

  @override
  String f22DemonBarLabel(String hp, String max, String phase, String of) {
    return 'Khí huyết tâm ma $hp trên $max, thanh $phase trên $of';
  }

  @override
  String get f22Phase => 'Thanh';

  @override
  String get f22PhaseSeal => '破';

  @override
  String f22PhaseBeat(String n, String of) {
    return 'Thanh $n trên $of';
  }

  @override
  String get f22BarBroken => 'đã phá';

  @override
  String get f22BarNow => 'hiện tại';

  @override
  String get f22BarAhead => 'phía trước';

  @override
  String get f22WardShort => 'Hộ Tâm Đan';

  @override
  String f22WardSub(String p) {
    return 'Khí huyết nó −$p';
  }

  @override
  String f22DemonTimes(String win, String fall) {
    return 'nó vỡ trong <v>$win</v> · ngươi trong $fall';
  }

  @override
  String f22WonDemon(String realm) {
    return 'Đạo tâm bất động · $realm mở ra';
  }

  @override
  String f22FooterDemon(String realm) {
    return 'Phá tâm ma là $realm mở ra · trời chỉ phán xét mình ngươi, linh sủng chờ bên dưới';
  }

  @override
  String get f22Dodge => 'Né';

  @override
  String exerciseAtChip(String stage) {
    return '$stage';
  }

  @override
  String get exercisePrev => 'Bài luyện trước';

  @override
  String get exerciseNext => 'Thêm bài luyện';

  @override
  String chMethod2Locked(String realm, String share) {
    return 'Ô tâm pháp thứ hai ($share hiệu quả), khóa đến $realm 1';
  }

  @override
  String chMethod2Empty(String share) {
    return 'Ô tâm pháp thứ hai, $share hiệu quả, trống: chọn tâm pháp';
  }

  @override
  String chMethod2Label(String name, String share) {
    return 'Ô tâm pháp thứ hai: $name với $share hiệu quả';
  }

  @override
  String get chMethod2NoneKnown => 'Học tâm pháp thứ hai để điền ô này';

  @override
  String chMethod2Put(String share) {
    return 'Ô 2 · $share';
  }

  @override
  String get chMethod2In => 'Ở ô 2';

  @override
  String get chMethod2Remove => 'Bỏ ra khỏi ô 2';

  @override
  String tribResistStages(String n, String p) {
    return 'Giai đoạn thân thể ×$n $p';
  }

  @override
  String get tribSurvivalNow =>
      'Khả năng sống sót từ Khí huyết <r>hiện có</r>. Đầy Khí huyết cũng không tăng thêm.';

  @override
  String get lgDialog => 'Quà đăng nhập';

  @override
  String get lgReady => 'Quà đăng nhập, quà hôm nay đã sẵn sàng';

  @override
  String get lgNewcomerTitle => 'Quà Tân Thủ';

  @override
  String get lgMonthlyTitle => 'Điểm Danh Tháng';

  @override
  String lgNewcomerSub(String d) {
    return 'BẢY NGÀY QUÀ · NGÀY $d / 7';
  }

  @override
  String lgMonthlySub(String c, String d) {
    return 'VÒNG $c · NGÀY $d / 28';
  }

  @override
  String get lgNewcomerLine =>
      'Mỗi ngày đăng nhập nhận một món quà. Ngày lỡ vẫn chờ bạn.';

  @override
  String get lgMonthlyLine =>
      'Mỗi lần đăng nhập tiến một ngày. Lỡ ngày không bị đặt lại.';

  @override
  String lgChoiceLine(String n) {
    return 'Ngày cuối tháng: chọn một, kèm Tiên ngọc ×$n.';
  }

  @override
  String lgDay(String d) {
    return 'Ngày $d';
  }

  @override
  String get lgToday => 'Hôm nay';

  @override
  String get lgClaimed => 'Đã nhận';

  @override
  String get lgGrandGift => 'QUÀ LỚN';

  @override
  String lgDay7Line(String n) {
    return 'Kiếm Địa phẩm theo bậc của bạn và $n Tiên ngọc';
  }

  @override
  String lgClaimDay(String d) {
    return 'Nhận ngày $d';
  }

  @override
  String lgNextIn(String t) {
    return 'Quà tiếp sau $t';
  }

  @override
  String get lgNewcomerFoot =>
      'Sau ngày 7 bắt đầu lịch Điểm Danh 28 ngày.\nCũng mở được từ nút lịch trong Nhiệm vụ.';

  @override
  String get lgMonthlyFoot =>
      'Ngày 7, 14, 21 và 28 là ngày quà lớn. Ngày 28: chọn\nTrứng Linh Thú hoặc một pháp bào bạn chưa có.';

  @override
  String get lgChoiceFoot =>
      'Pháp bào: màu nhuộm hoặc bộ Tiên ngọc đầu tiên bạn chưa có.\nNgày mai vòng mới bắt đầu từ ngày 1.';

  @override
  String lgTodayDay(String d) {
    return 'HÔM NAY · NGÀY $d';
  }

  @override
  String lgTomorrowDay(String d) {
    return 'NGÀY MAI · NGÀY $d';
  }

  @override
  String lgNextBig(String d, String r) {
    return 'Ngày quà lớn tới: ngày $d · $r';
  }

  @override
  String get lgBigToday => 'Ngày quà lớn: ngày 7, 14, 21 và 28 cho nhiều nhất.';

  @override
  String get lgPick => 'Chọn';

  @override
  String get lgOr => 'hoặc';

  @override
  String get lgChoiceGroup => 'Lựa chọn ngày 28';

  @override
  String lgDyeName(String name) {
    return 'Màu nhuộm $name';
  }

  @override
  String get lgStonesPills => 'Linh thạch, Đan';

  @override
  String get lgSpiritBoots => 'Giày Linh phẩm';

  @override
  String get lgEarthJian => 'Kiếm Địa phẩm';

  @override
  String get lgInsight => 'Cảm ngộ';

  @override
  String get lgJade => 'Tiên ngọc';

  @override
  String get bfTitle => 'Hiệu ứng đang có';

  @override
  String bfChipLabel(int n, String time) {
    return '$n hiệu ứng đang có, cái gần nhất hết sau $time. Xem tất cả';
  }

  @override
  String bfEffect(String v, String stat) {
    String _temp0 = intl.Intl.selectLogic(stat, {
      'qi': 'tốc độ linh khí',
      'atk': 'Công',
      'def': 'Thủ',
      'spd': 'Tốc độ',
      'hp': 'Khí huyết tối đa',
      'all': 'mọi chỉ số',
      'critDmg': 'ST bạo kích',
      'gather': 'thu thập',
      'fire': 'ST Hỏa',
      'temper': 'Tôi thể',
      'stones': 'Linh thạch chiến đấu',
      'life': 'tốc độ kỹ năng sống',
      'other': 'thưởng',
    });
    return '$v $_temp0';
  }

  @override
  String bfSource(String src) {
    String _temp0 = intl.Intl.selectLogic(src, {
      'pill': 'Đan dược',
      'meal': 'Món ăn',
      'boost': 'Tăng tốc',
      'bath': 'Tắm thuốc',
      'card': 'Thẻ tháng',
      'other': 'Hiệu ứng',
    });
    return '$_temp0';
  }

  @override
  String get bfNone => 'Không có hiệu ứng nào.';

  @override
  String bfRowLabel(String name, String effect, String time) {
    return '$name: $effect, còn $time';
  }

  @override
  String get bfHeals => 'đến khi lành';

  @override
  String get bfLeftShort => 'còn lại';

  @override
  String get nameTalisman => 'Phù Đổi Tên';

  @override
  String get rnFree => 'Lần đổi tên đầu tiên miễn phí';

  @override
  String rnUses(String n) {
    return 'Dùng 1 Phù Đổi Tên · bạn có $n';
  }

  @override
  String get rnNeed => 'Cần 1 Phù Đổi Tên · bạn chưa có';

  @override
  String get rnBuy => 'Mua';

  @override
  String rnBuyLabel(String price) {
    return 'Mua một Phù Đổi Tên với $price Tiên ngọc';
  }

  @override
  String get shNameDesc => 'Đổi tên một lần · lần đầu miễn phí';

  @override
  String shNameLim(String n) {
    return 'Bạn có $n · không giới hạn';
  }

  @override
  String get shSecOther => 'Khác';

  @override
  String get shHintOther => 'giữ qua mọi kiếp luân hồi';

  @override
  String tuD(String n) {
    return '${n}ng';
  }

  @override
  String tuH(String n) {
    return '${n}g';
  }

  @override
  String tuM(String n) {
    return '${n}p';
  }

  @override
  String tuS(String n) {
    return '${n}s';
  }

  @override
  String tuSec(String n) {
    return '$n s';
  }

  @override
  String tuDH(String d, String h) {
    return '${d}ng ${h}g';
  }

  @override
  String tuHM(String h, String m) {
    return '${h}g ${m}p';
  }

  @override
  String tuMS(String m, String s) {
    return '${m}p ${s}s';
  }

  @override
  String ucLoadouts(String n) {
    return 'Bộ trang bị ×$n';
  }

  @override
  String ucArtSlot(String n) {
    return 'Ô võ kỹ $n';
  }

  @override
  String get ucWorker2 => 'Tạp dịch thứ 2';

  @override
  String get ucWorker3 => 'Ô tạp dịch thứ 3';

  @override
  String get ucPavilion => 'Hàng Kiếm Các';

  @override
  String ucPetSlot(String n) {
    return 'Ô linh sủng $n';
  }

  @override
  String ucMethodSlot(String n) {
    return 'Ô tâm pháp $n';
  }

  @override
  String get ucReforge2 => 'Đúc lại II';

  @override
  String mpRealmRange(String a, String b) {
    return '$a đến $b';
  }

  @override
  String lfLifeBeginsDetail(String qi, String body) {
    return 'Tốc độ linh khí $qi · Thân thể $body';
  }

  @override
  String dnSurgeOf(String elem) {
    return '$elem Dâng Trào';
  }

  @override
  String dnHpPct(String pct) {
    return '$pct% Khí huyết';
  }

  @override
  String gnInsight(String n) {
    return '+$n Cảm ngộ';
  }

  @override
  String gnKarma(String n) {
    return '+$n Nhân quả';
  }

  @override
  String gnItem(String n, String name) {
    return '+$n $name';
  }
}
