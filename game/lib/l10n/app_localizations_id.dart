// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class L10nId extends L10n {
  L10nId([String locale = 'id']) : super(locale);

  @override
  String get lcTitle => 'Idle Cultivation';

  @override
  String get lcTagline => 'KEMBALI MENJADI YANG TERKUAT';

  @override
  String get lcBanner => '聚气 · Menghimpun qi';

  @override
  String get lcStatusSave => 'Mengingat jalanmu…';

  @override
  String get lcStatusScene => 'Membuka meridian…';

  @override
  String get lcStatusScreen => 'Mengalirkan qi…';

  @override
  String get lcStatusSound => 'Menyetel guqin…';

  @override
  String get lcStatusDone => 'Qi terhimpun';

  @override
  String get lcStatusSlow => 'Masih menghimpun… koneksi lambat';

  @override
  String get lcStatusFailed => 'Sekte tak terjangkau';

  @override
  String get lcRetry => 'Coba lagi';

  @override
  String lcLoadingLabel(String pct) {
    return 'Memuat, $pct persen';
  }

  @override
  String get lcTipSeal => '诀';

  @override
  String get lcTip1 =>
      'Tiap ketukan = satu detik meditasi. Sering ketuk, makin cepat berkultivasi.';

  @override
  String get lcTip2 =>
      'Menangi 20 duel untuk menuntaskan zona. Tuntaskan Zona 3 untuk memanggil bos.';

  @override
  String get lcTip3 => 'Kalah mereset zona ke 0/20. Mundur menjaga progresmu.';

  @override
  String lcTip4(String h, String cave) {
    return 'Saat jauh dari game, kau tetap berkultivasi hingga $h jam ($cave jam dengan Gua Abadi).';
  }

  @override
  String get lcTip5 =>
      'Terobosan yang gagal memberi Pencerahan, dan percobaan berikutnya lebih mungkin berhasil.';

  @override
  String get lcTip6 =>
      'Tanah Kultivasi yang lebih baik melipatgandakan Qi-mu. Pilih di peta.';

  @override
  String get lcTip7 => 'Latihan menempa tubuh: tiap lapis baru menambah HP-mu.';

  @override
  String get lcTip8 =>
      'Atur Rutinitas dan kultivatormu bertarung, berlatih, dan beristirahat tanpamu.';

  @override
  String get lcEnterGlyph => '入定';

  @override
  String get lcEnter => 'Ketuk untuk masuk';

  @override
  String get lcEnterLabel => 'Ketuk untuk masuk ke game';

  @override
  String lcVersion(String version) {
    return 'v$version';
  }

  @override
  String get lfBack => 'Kembali';

  @override
  String get lfAdviceCeiling => 'Hebat · kau di puncak versi ini';

  @override
  String get lfBackWorkers => 'Kembali ke Pekerja';

  @override
  String lfMinutes(String n) {
    return '$n mnt';
  }

  @override
  String lfHoursMinutes(String h, String m) {
    return '${h}j ${m}m';
  }

  @override
  String lfHours(String n) {
    return '$n jam';
  }

  @override
  String lfLv(String n) {
    return 'Lv $n';
  }

  @override
  String get lfWorkersTitle => 'Pekerja';

  @override
  String lfBusyCount(String busy, String total) {
    return '$busy / $total';
  }

  @override
  String get lfBusy => 'sibuk';

  @override
  String get lfOffline => 'Offline';

  @override
  String get lfCap => 'batas';

  @override
  String get lfLifeSkills => 'Keahlian hidup';

  @override
  String get lfWorkersFooter =>
      'Pekerja terus bekerja apa pun yang kau lakukan. Ketuk keahlian untuk memilih simpul atau resep.';

  @override
  String get lfImmortalCave => 'Gua Abadi';

  @override
  String lfReachRealm(String realm) {
    return 'Capai $realm';
  }

  @override
  String lfWorkerLockedLabel(String n, String realm) {
    return 'Pekerja $n: terkunci, terbuka di $realm';
  }

  @override
  String lfWorkerLockedCaveLabel(String n, String realm) {
    return 'Pekerja $n: terkunci, terbuka di $realm, atau lebih cepat dengan Gua Abadi';
  }

  @override
  String lfWorkerN(String n) {
    return 'Pekerja $n';
  }

  @override
  String get lfWorker2Desc => 'Sepasang tangan kedua untuk simpul atau resep';

  @override
  String get lfWorker3Desc => 'Sepasang tangan ketiga untuk simpul atau resep';

  @override
  String get lfWorker4Desc => 'Gua Abadi menambah pekerja di ranah apa pun';

  @override
  String get lfOrImmortalCave => 'atau Gua Abadi ›';

  @override
  String get lfWorkerIdleDesc => 'Menganggur · pilih simpul atau resep';

  @override
  String get lfWorkerIdleOut => 'Ketuk untuk mempekerjakan';

  @override
  String lfQueueOf(String n, String max) {
    return 'antrean $n/$max';
  }

  @override
  String get lfRareYield => 'hasil langka';

  @override
  String get lfMainYield => 'hasil utama';

  @override
  String lfPerHourOut(String n, String item, String xp) {
    return '≈$n $item/j · $xp XP/j';
  }

  @override
  String lfFurnaceTime(String mult) {
    return 'Tungku $mult';
  }

  @override
  String lfNextJob(String name) {
    return 'lalu $name';
  }

  @override
  String lfPillsOut(String n, String xp, String pct) {
    return '≈$n pil/j · $xp XP/j · $pct% sukses';
  }

  @override
  String lfCraftsOut(String n, String xp) {
    return '≈$n/j · $xp XP/j';
  }

  @override
  String lfWorkerBusyLabel(String n, String job, String out) {
    return 'Pekerja $n: $job, $out. Ketuk untuk mengganti tugas';
  }

  @override
  String lfWorkerIdleLabel(String n) {
    return 'Pekerja $n: menganggur. Ketuk untuk memberi tugas';
  }

  @override
  String get lfFarming => 'Bertani';

  @override
  String lfFieldsReady(String n) {
    return 'Ladang · $n siap';
  }

  @override
  String get lfIdle => 'Menganggur';

  @override
  String lfOpensLater(String name) {
    return '$name dibuka di v1.0';
  }

  @override
  String lfSkillRowLabel(String name, String level, String status) {
    return '$name, level $level, $status';
  }

  @override
  String get lfMiningTitle => 'Menambang';

  @override
  String lfXpOf(String into, String next) {
    return '$into / $next XP';
  }

  @override
  String lfXpPerSwing(String xp) {
    return '+$xp / ayunan';
  }

  @override
  String get lfMastery => 'Penguasaan';

  @override
  String lfPerksAt(String a, String b, String c, String d) {
    return 'perk di $a · $b · $c · $d';
  }

  @override
  String get lfFocus => 'Fokus';

  @override
  String get lfFocusMainLabel => 'Ganti fokus ke hasil utama';

  @override
  String get lfFocusRareLabel => 'Ganti fokus ke hasil langka';

  @override
  String get lfFocusNeedsJob => 'Tugaskan pekerja dulu';

  @override
  String get lfMiningNow => 'Menambang…';

  @override
  String get lfMine => 'Tambang';

  @override
  String lfMiningBigLabel(String node, String n) {
    return 'Menambang $node dengan Pekerja $n. Ketuk untuk berhenti';
  }

  @override
  String lfMineBigLabel(String node) {
    return 'Mulai menambang $node';
  }

  @override
  String get lfQueue => 'Antrean';

  @override
  String lfQueueLabel(String n, String max) {
    return 'Antrean tugas, $n dari $max';
  }

  @override
  String get lfQueueEmpty => 'Antrean kosong';

  @override
  String lfQueueList(String n, String max, String jobs) {
    return 'Antrean $n/$max: $jobs';
  }

  @override
  String lfStonesN(String n) {
    return '$n Batu Roh';
  }

  @override
  String lfActiveNodeLabel(String node, String n) {
    return 'Simpul aktif: $node, Pekerja $n';
  }

  @override
  String lfActiveNodeIdleLabel(String node) {
    return 'Simpul terbaik: $node, tanpa pekerja';
  }

  @override
  String lfNodeLevel(String n) {
    return 'Simpul Lv $n';
  }

  @override
  String lfSwingLine(String base, String now, String tool) {
    return 'Ayunan $base → <b>$now</b> dengan $tool';
  }

  @override
  String lfOrePerHour(String n, String ore) {
    return '≈$n $ore / j';
  }

  @override
  String lfRareChance(String item, String pct) {
    return '$item $pct';
  }

  @override
  String lfXpPerHour(String n) {
    return '$n XP / j';
  }

  @override
  String get lfRareSwitchLabel => 'Hasil langka: drop langka ×2, −40% bijih';

  @override
  String get lfRareYieldCap => 'Hasil langka';

  @override
  String get lfMainYieldCap => 'Hasil utama';

  @override
  String lfFocusRule(String mult, String cut) {
    return 'langka ×$mult · bijih −$cut%';
  }

  @override
  String lfNextTool(String n) {
    return 'Berikut: Menempa $n';
  }

  @override
  String get lfMiningNowChip => 'Sedang menambang';

  @override
  String get lfQueuedChip => 'Antre';

  @override
  String lfQueuedN(String n) {
    return 'Antre ×$n';
  }

  @override
  String lfNodeMetaOpen(
    String lv,
    String secs,
    String xp,
    String rare,
    String pct,
  ) {
    return 'Lv $lv · $secs · $xp XP · langka: $rare $pct';
  }

  @override
  String lfNodeMetaLocked(String ore, String secs, String xp) {
    return '$ore · $secs · $xp XP';
  }

  @override
  String lfPerHourShort(String n) {
    return '≈$n / j';
  }

  @override
  String lfMiningLevel(String n) {
    return 'Menambang $n';
  }

  @override
  String lfNodeLabel(
    String node,
    String lv,
    String secs,
    String n,
    String ore,
  ) {
    return '$node, level $lv, $secs, sekitar $n $ore per jam';
  }

  @override
  String lfNodeLockedLabel(String node, String lv) {
    return '$node, terkunci, perlu Menambang $lv';
  }

  @override
  String lfQueuedToast(String node) {
    return '$node ×200 diantrekan';
  }

  @override
  String lfQueueFull(String max) {
    return 'Antrean penuh ($max)';
  }

  @override
  String lfPerkDouble(String pct) {
    return 'Bijih ganda $pct%';
  }

  @override
  String lfPerkBonus(String pct) {
    return 'Batu bonus $pct%';
  }

  @override
  String lfPerkFast(String pct) {
    return '−$pct% waktu ayun';
  }

  @override
  String lfPerkReached(String lv, String perk) {
    return '$lv · $perk';
  }

  @override
  String get lfMealChip => 'Hidangan';

  @override
  String get lfWoodcuttingTitle => 'Menebang';

  @override
  String get lfFishingTitle => 'Memancing';

  @override
  String get lfCookingTitle => 'Memasak';

  @override
  String lfXpPerChop(String xp) {
    return '+$xp / tebas';
  }

  @override
  String lfXpPerCast(String xp) {
    return '+$xp / lempar';
  }

  @override
  String lfXpPerDish(String xp) {
    return '+$xp / masakan';
  }

  @override
  String get lfChop => 'Tebang';

  @override
  String get lfChopping => 'Menebang…';

  @override
  String get lfFish => 'Pancing';

  @override
  String get lfFishingNow => 'Memancing…';

  @override
  String lfGatherOnLabel(String node, String n) {
    return '$node dengan Pekerja $n. Ketuk untuk berhenti';
  }

  @override
  String lfGatherStartLabel(String node) {
    return 'Mulai di $node';
  }

  @override
  String lfTreeLevel(String n) {
    return 'Pohon Lv $n';
  }

  @override
  String lfSpotLevel(String n) {
    return 'Lokasi Lv $n';
  }

  @override
  String lfChopLine(String base, String now, String tool) {
    return 'Tebas $base → <b>$now</b> dengan $tool';
  }

  @override
  String lfCastLine(String base, String now, String tool) {
    return 'Lempar $base → <b>$now</b> dengan $tool';
  }

  @override
  String get lfRareSwitchLabelAny =>
      'Hasil langka: drop langka ×2, −40% hasil utama';

  @override
  String lfFocusRuleWood(String mult, String cut) {
    return 'langka ×$mult · kayu −$cut%';
  }

  @override
  String lfFocusRuleFish(String mult, String cut) {
    return 'langka ×$mult · ikan −$cut%';
  }

  @override
  String get lfChoppingNowChip => 'Sedang menebang';

  @override
  String get lfFishingNowChip => 'Sedang memancing';

  @override
  String lfWoodcuttingLevel(String n) {
    return 'Menebang $n';
  }

  @override
  String lfFishingLevel(String n) {
    return 'Memancing $n';
  }

  @override
  String lfCookingLevel(String n) {
    return 'Memasak $n';
  }

  @override
  String lfNodeLockedSkillLabel(String node, String skill, String lv) {
    return '$node, terkunci, perlu $skill $lv';
  }

  @override
  String lfPerkDoubleLogs(String pct) {
    return 'Kayu ganda $pct%';
  }

  @override
  String lfPerkSeasoned(String pct) {
    return 'Kayu Kering +$pct% bahan bakar';
  }

  @override
  String lfPerkFastAction(String pct) {
    return '−$pct% waktu aksi';
  }

  @override
  String lfPerkPearls(String pct) {
    return '+$pct% mutiara';
  }

  @override
  String lfPerkDoubleCatch(String pct) {
    return 'Tangkapan ganda $pct%';
  }

  @override
  String lfPerkCookTwo(String pct) {
    return 'Masak 2 · $pct%';
  }

  @override
  String lfPerkMealTime(String pct) {
    return 'Hidangan +$pct% waktu';
  }

  @override
  String lfPerkCookFast(String pct) {
    return '−$pct% waktu masak';
  }

  @override
  String get lfAxe => 'Kapak';

  @override
  String get lfRod => 'Joran';

  @override
  String lfToolTraitChop(String pct) {
    return '−$pct% waktu tebas';
  }

  @override
  String lfToolTraitCast(String pct) {
    return '−$pct% waktu lempar';
  }

  @override
  String lfBurnShort(String pct) {
    return 'gosong $pct';
  }

  @override
  String lfSkillOpensAt(String name, String when) {
    return '$name · $when';
  }

  @override
  String get lfMeals => 'Hidangan';

  @override
  String get lfPetFood => 'Pakan pet';

  @override
  String get lfNoMeal => 'Tanpa hidangan';

  @override
  String get lfNoMealLabel => 'Tak ada hidangan aktif';

  @override
  String lfMealNowLabel(String name, String left) {
    return 'Hidangan aktif: $name, sisa $left';
  }

  @override
  String get lfEat => 'Makan';

  @override
  String lfEatLabel(String name) {
    return 'Makan $name';
  }

  @override
  String get lfNoMealToEat => 'Tak ada hidangan di tas · masak dulu';

  @override
  String get lfCook => 'Masak';

  @override
  String get lfCookingNow => 'Memasak…';

  @override
  String lfCookOnLabel(String name, String n) {
    return 'Memasak $name dengan Pekerja $n. Ketuk untuk berhenti';
  }

  @override
  String lfCookStartLabel(String name) {
    return 'Masak $name hingga bahan habis';
  }

  @override
  String lfCookMissing(String n, String item) {
    return 'Kurang $n $item';
  }

  @override
  String lfPetXp(String n) {
    return '+$n XP pet';
  }

  @override
  String lfRecipeLevel(String n) {
    return 'Resep Lv $n';
  }

  @override
  String lfCookLine(String base, String now, String burn) {
    return 'Masak $base → <b>$now</b> · gosong $burn';
  }

  @override
  String lfCookMeta(String lv, String secs, String gives) {
    return 'Lv $lv · $secs · $gives';
  }

  @override
  String get lfOpensLaterShort => 'Dibuka nanti';

  @override
  String lfOwnedN(String n) {
    return '×$n';
  }

  @override
  String get lfCookingNowChip => 'Sedang dimasak';

  @override
  String lfCookRowLabel(String name, String lv, String gives, String n) {
    return '$name, level $lv, $gives, dimiliki $n';
  }

  @override
  String lfCookRowLockedLabel(String name, String lv) {
    return '$name, terkunci, perlu Memasak $lv';
  }

  @override
  String get lfAlchemyTitle => 'Alkimia';

  @override
  String lfFurnaceLabel(
    String name,
    String success,
    String shift,
    String time,
  ) {
    return '$name: +$success% sukses, +$shift% mutu, waktu $time';
  }

  @override
  String lfFurnaceUpgradeLabel(String name, String stones) {
    return 'Tingkatkan ke $name seharga $stones Batu Roh';
  }

  @override
  String get lfFurnaceIdle => 'Tungku menganggur';

  @override
  String lfBrewingLabel(String name, String done, String target, String left) {
    return 'Sedang meracik: $name, $done dari $target, sisa $left';
  }

  @override
  String get lfFuel => 'Bahan bakar';

  @override
  String lfFuelBonus(String success, String shift) {
    return '+$success% / +$shift%';
  }

  @override
  String lfFuelLabel(String state, String wood, String n) {
    return 'Bahan bakar otomatis $state: $wood ×$n per racikan';
  }

  @override
  String get lfOn => 'aktif';

  @override
  String get lfOff => 'mati';

  @override
  String get lfNoFuel => 'Tak ada kayu bakar di tas';

  @override
  String lfFuelLine(String wood, String n, String left) {
    return '$wood ×$n per racikan · sisa $left';
  }

  @override
  String lfRecipeLabel(String name, String n) {
    return '$name, dimiliki $n';
  }

  @override
  String lfRecipeLockedLabel(String name, String level) {
    return '$name, perlu Alkimia $level';
  }

  @override
  String get lfBrewingTag => 'Diracik';

  @override
  String lfSelectedRecipeLabel(String name) {
    return 'Resep terpilih: $name';
  }

  @override
  String lfGateTag(String from, String to) {
    return 'Gerbang · $from 9 → $to';
  }

  @override
  String lfXpPlus(String n) {
    return '+$n XP';
  }

  @override
  String get lfSuccess => 'sukses';

  @override
  String lfSrcBase(String n) {
    return '$n dasar';
  }

  @override
  String lfSrcLevel(String n) {
    return '$n lvl';
  }

  @override
  String lfSrcFurnace(String n) {
    return '+$n tungku';
  }

  @override
  String lfSrcFuel(String n) {
    return '+$n bakar';
  }

  @override
  String get lfQuality => 'Mutu';

  @override
  String lfQualityLabel(String low, String mid, String high, String perfect) {
    return 'Peluang mutu: Rendah $low%, Sedang $mid%, Tinggi $high%, Sempurna $perfect%';
  }

  @override
  String lfLow(String n) {
    return 'Rendah $n';
  }

  @override
  String lfMid(String n) {
    return 'Sedang $n';
  }

  @override
  String lfHigh(String n) {
    return 'Tinggi $n';
  }

  @override
  String lfPerfect(String n) {
    return 'Sempurna $n';
  }

  @override
  String get lfKindGate => 'Pil gerbang';

  @override
  String get lfKindChance => 'Pil terobosan';

  @override
  String get lfKindBuff => 'Pil Qi';

  @override
  String get lfKindCombat => 'Pil tempur';

  @override
  String get lfKindRestore => 'Pil pemulih';

  @override
  String get lfKindBody => 'Pil tubuh';

  @override
  String lfSourceBoss(String boss, String map, String region) {
    return '<b>$boss</b>, $map W$region';
  }

  @override
  String lfSourceMap(String map, String region) {
    return '$map W$region';
  }

  @override
  String lfSourceNode(String node, String level) {
    return '$node · Menambang $level';
  }

  @override
  String lfSourceRecipe(String level) {
    return 'Alkimia $level';
  }

  @override
  String lfNeedLine(String n, String item, String where) {
    return 'Perlu <r>$n $item</r> · $where';
  }

  @override
  String lfMissingLabel(String n, String item, String where) {
    return 'Perlu $n $item: $where. Ketuk untuk ke sana';
  }

  @override
  String lfQueueStripLabel(String n, String max) {
    return 'Antrean, $n dari $max tugas';
  }

  @override
  String lfQueueOfMax(String n, String max) {
    return 'Antrean $n/$max';
  }

  @override
  String lfEndsIn(String time) {
    return 'selesai $time';
  }

  @override
  String get lfFewer => 'Kurangi';

  @override
  String get lfMore => 'Tambah';

  @override
  String lfBatchOf(String n, String max) {
    return 'batch $n dari $max';
  }

  @override
  String lfBatchMax(String furnace, String n) {
    return '$furnace: $n per racikan';
  }

  @override
  String get lfBrew => 'Racik';

  @override
  String lfBrewLabel(String name) {
    return 'Racik $name';
  }

  @override
  String lfBrewLockedLabel(String level) {
    return 'Racik: perlu Alkimia $level';
  }

  @override
  String lfBrewMissingLabel(String n) {
    return 'Racik: tak bisa, kurang $n bahan';
  }

  @override
  String lfNeedsAlchemy(String level) {
    return 'perlu Alkimia $level';
  }

  @override
  String get lfMissingOne => 'kurang 1 bahan';

  @override
  String lfMissingMany(String n) {
    return 'kurang $n bahan';
  }

  @override
  String get lfRepeat => 'Ulangi';

  @override
  String get lfRepeatLabel => 'Ulangi hingga bahan habis';

  @override
  String get lfAllBusy => 'Semua pekerja sibuk';

  @override
  String lfAlreadyBrewing(String name) {
    return 'Sudah meracik $name';
  }

  @override
  String lfQueuedToastShort(String name) {
    return '$name diantrekan';
  }

  @override
  String get lfForgeTitle => 'Tempaan';

  @override
  String lfForgingLv(String n) {
    return 'Menempa $n';
  }

  @override
  String get lfTabCraft => 'Buat';

  @override
  String get lfTabEnhance => 'Tingkatkan';

  @override
  String get lfTabReforge => 'Tempa Ulang';

  @override
  String get lfTabSalvage => 'Urai';

  @override
  String lfGearPickLabel(String name, String enh) {
    return '$name +$enh';
  }

  @override
  String lfXpAStrike(String xp) {
    return '+$xp XP per pukulan';
  }

  @override
  String get lfNothingEquipped => 'Pakai perlengkapan untuk meningkatkannya.';

  @override
  String get lfDamage => 'Damage';

  @override
  String lfEnhanceFromTo(String from, String to) {
    return 'Tingkatkan dari +$from ke +$to';
  }

  @override
  String lfPipsLabel(String lvl, String next, String cap) {
    return 'Peningkatan +$lvl dari 15, berikut +$next, batas +$cap';
  }

  @override
  String lfCapAtPrev(String n, String realm) {
    return 'batas +$n di $realm';
  }

  @override
  String lfCapAt(String n, String realm) {
    return 'batas +$n di $realm';
  }

  @override
  String lfSelectedLabel(String name) {
    return 'Terpilih: $name';
  }

  @override
  String lfRarityTier(String rarity, String tier) {
    return '$rarity · T$tier';
  }

  @override
  String lfEnhanceInfo(String pct, String share) {
    return 'Tiap + menambah $pct% ke bonus × Damage pedang. Pukulan gagal menjaga levelmu: Batu Pemurni terpakai dan separuh Batu Roh kembali. Pindah memindahkan + ke perlengkapan baru seharga $share% biayanya.';
  }

  @override
  String get lfEnhanceInfoLabel => 'Cara peningkatan';

  @override
  String lfPerMiss(String pct) {
    return '+$pct% per gagal';
  }

  @override
  String lfFailKeeps(String n) {
    return 'Gagal tetap +$n · ½ batu kembali';
  }

  @override
  String get lfEquippedEnhance => 'Terpakai · ketuk untuk tingkatkan';

  @override
  String get lfNext => 'Berikut';

  @override
  String lfMilestoneCap(String n, String value) {
    return '+$n $value · batas';
  }

  @override
  String lfMilestoneGlow(String n, String value) {
    return '+$n $value · kilau';
  }

  @override
  String lfEnhanceRule(String pct, String n) {
    return 'Tiap + menambah <b>$pct%</b> ke Damage ×. Gagal tetap +$n, memakai Batu Pemurni dan mengembalikan separuh Batu Roh.';
  }

  @override
  String lfToPlus(String n) {
    return 'Ke +$n';
  }

  @override
  String lfToPlusLabel(String n) {
    return 'Pukul terus hingga +$n atau Batu Pemurni habis';
  }

  @override
  String get lfStrike => 'Pukul';

  @override
  String lfStrikeLabel(
    String name,
    String to,
    String stones,
    String ref,
    String pct,
  ) {
    return 'Pukul: tingkatkan $name ke +$to seharga $stones Batu Roh dan $ref Batu Pemurni, sukses $pct%';
  }

  @override
  String get lfTransfer => 'Pindah';

  @override
  String lfTransferLabel(String n, String pct) {
    return 'Pindahkan +$n ini ke perlengkapan lain seharga $pct% biayanya';
  }

  @override
  String get lfStrikeShort => 'Batu tak cukup';

  @override
  String lfStrikeOk(String name) {
    return 'Sukses! $name';
  }

  @override
  String lfStrikeFail(String n) {
    return 'Pukulan gagal · +$n';
  }

  @override
  String lfStrikesMade(String n, String lvl) {
    return '$n pukulan · kini +$lvl';
  }

  @override
  String get lfTransferTitle => 'Pindah peningkatan';

  @override
  String lfTransferBody(String n, String pct) {
    return 'Pindahkan +$n ini ke perlengkapan lain di slot yang sama seharga $pct% biayanya. Yang lama turun ke +0.';
  }

  @override
  String lfTransferNone(String slot) {
    return 'Tak ada $slot lain di Tas di bawah level ini.';
  }

  @override
  String lfTransferTo(String name, String stones) {
    return 'Pindah ke $name seharga $stones Batu Roh';
  }

  @override
  String lfTransferDone(String name, String n) {
    return '$name kini +$n';
  }

  @override
  String get lfCatSwords => 'Pedang';

  @override
  String get lfCatArmor => 'Zirah';

  @override
  String get lfCatAccessories => 'Aksesori';

  @override
  String get lfCatTools => 'Alat';

  @override
  String get lfPickaxe => 'Beliung';

  @override
  String lfToolTrait(String pct) {
    return '−$pct% waktu ayun';
  }

  @override
  String get lfArmorTrait => 'Mengacak stat utama dan afiksnya';

  @override
  String lfRecipeHeadLabel(
    String name,
    String tier,
    String type,
    String time,
    String xp,
  ) {
    return 'Resep terpilih: $name, tier $tier $type, ditempa dalam $time untuk $xp XP Menempa';
  }

  @override
  String lfTierType(String tier, String type) {
    return 'T$tier · $type';
  }

  @override
  String lfCraftLockedLabel(String name, String tier, String level) {
    return '$name, tier $tier, terkunci hingga Menempa $level';
  }

  @override
  String lfCraftRecipeLabel(String name, String tier) {
    return '$name, tier $tier';
  }

  @override
  String get lfOwned => 'Dimiliki';

  @override
  String lfCraftCardLabel(String name) {
    return 'Resep: $name';
  }

  @override
  String lfTierForging(String tier, String level) {
    return 'T$tier · Menempa $level';
  }

  @override
  String get lfNeeds => 'Perlu';

  @override
  String lfNeedsLabel(String list) {
    return 'Bahan, perlu / punya: $list';
  }

  @override
  String get lfRarityOdds => 'Peluang kelangkaan';

  @override
  String lfRarityOddsLabel(String lvl, String m, String s, String e, String h) {
    return 'Peluang kelangkaan di Menempa $lvl: Fana $m%, Roh $s%, Bumi $e%, Langit $h%';
  }

  @override
  String get lfForgeIdle => 'Tak ada tempaan berjalan';

  @override
  String lfTierLocked(String tier, String level) {
    return 'T$tier · Menempa $level';
  }

  @override
  String get lfCraftRule =>
      'Damage × diacak dalam rentang kelangkaan; level Menempa tinggi menggeser peluang. Abadi tak bisa ditempa.';

  @override
  String lfCraftQueueLabel(String n, String max) {
    return 'Antrean tempa: $n dari $max slot terisi. Tambahkan ke antrean';
  }

  @override
  String get lfForge => 'Tempa';

  @override
  String lfForgeLabel(String name, String stones) {
    return 'Tempa satu $name seharga $stones Batu Roh';
  }

  @override
  String get lfForgeRepeatLabel => 'Ulangi: tempa resep ini hingga bahan habis';

  @override
  String lfForgeMissing(String n, String item) {
    return 'Kurang $n $item';
  }

  @override
  String get lfSpiritStones => 'Batu Roh';

  @override
  String lfForgingStarted(String name) {
    return 'Menempa $name…';
  }

  @override
  String get lfNoAffixes => 'Tak ada afiks untuk ditempa ulang';

  @override
  String lfRerollHeadLabel(String stat, String value, String range) {
    return 'Acak ulang $stat: kini $value, rentang $range';
  }

  @override
  String get lfNewAffix => 'afiks baru';

  @override
  String get lfRerollValue => 'Acak nilai';

  @override
  String get lfRerollType => 'Acak jenis';

  @override
  String get lfReforgeInfo =>
      'Pilih satu afiks. Acak nilai menjaga jenisnya dan mengacak nilai baru dalam rentang tier; Acak jenis menarik afiks baru dari daftar slot. Kelangkaan, set, stat utama, level peningkatan dan jumlah stat tak pernah berubah.';

  @override
  String get lfReforgeInfoLabel => 'Cara tempa ulang';

  @override
  String lfReforgeCardLabel(String name, String n) {
    return 'Terpilih: $name, $n afiks';
  }

  @override
  String lfStatsN(String n) {
    return '$n stat';
  }

  @override
  String lfEnhAffixes(String enh, String n) {
    return '+$enh · $n afiks';
  }

  @override
  String get lfEquippedReforge => 'Terpakai · ketuk untuk tempa ulang';

  @override
  String lfReforge2At(String realm) {
    return 'Tempa Ulang II · $realm 1';
  }

  @override
  String get lfLastRolls => 'Acakan terakhir';

  @override
  String get lfNoRolls => 'Belum ada acakan';

  @override
  String lfRollNow(String value) {
    return '$value · kini';
  }

  @override
  String get lfReforgeRule =>
      'Tak mengubah kelangkaan, set, stat utama atau jumlah afiks. Acak jenis menarik afiks baru.';

  @override
  String get lfHistory => 'Riwayat';

  @override
  String get lfHistoryLabel => 'Riwayat tempa ulang perlengkapan ini';

  @override
  String lfHistoryToast(String rolls) {
    return 'Acakan terakhir: $rolls';
  }

  @override
  String get lfReforge => 'Tempa Ulang';

  @override
  String lfReforgeLabel(String stat, String dao, String stones) {
    return 'Tempa ulang: acak $stat seharga $dao Batu Pola Dao dan $stones Batu Roh';
  }

  @override
  String get lfLock => 'Kunci';

  @override
  String lfLockLabel(String realm) {
    return 'Kunci afiks: bagian Tempa Ulang II, capai $realm 1';
  }

  @override
  String lfAffixLabel(String stat, String value, String range) {
    return '$stat, $value, rentang $range';
  }

  @override
  String lfReforged(String stat, String value) {
    return '$stat → $value';
  }

  @override
  String lfHeapLabel(String n, String stones, String ref) {
    return '$n item dipilih: kembali $stones Batu Roh dan $ref Batu Pemurni';
  }

  @override
  String get lfPickToSalvage => 'Ketuk perlengkapan untuk memilih';

  @override
  String get lfBagPick => 'Tas · perlengkapan · ketuk pilih';

  @override
  String lfBagSlots(String n, String used, String cap) {
    return '$n dari $used / $cap slot';
  }

  @override
  String lfReturnsLabel(String n) {
    return 'Hasil untuk $n item terpilih';
  }

  @override
  String get lfYouGetBack => 'Kau dapat kembali';

  @override
  String lfItemsN(String n) {
    return '$n item';
  }

  @override
  String get lfSalvageInfo =>
      'Urai mengembalikan Batu Roh sesuai kelangkaan dan tier; Bumi menambah 1 bijih sesuai tier; perlengkapan yang ditingkatkan mengembalikan separuh Batu Pemurni; Langit 10% peluang Batu Pola Dao, Abadi selalu memberi 1. Yang terkunci dan terpakai tak bisa dipilih.';

  @override
  String get lfSalvageInfoLabel => 'Hasil urai';

  @override
  String lfTierOre(String n) {
    return 'Bijih T$n';
  }

  @override
  String get lfConfirmEarth => 'Konfirmasi Bumi+';

  @override
  String lfConfirmEarthLabel(String state) {
    return 'Konfirmasi sebelum mengurai kelangkaan Bumi ke atas: $state';
  }

  @override
  String get lfAutoSalvage => 'Urai otomatis';

  @override
  String lfAutoSalvageLabel(String state) {
    return 'Urai otomatis: $state';
  }

  @override
  String lfAutoSalvageCount(String n, String max) {
    return 'Urai otomatis $n/$max';
  }

  @override
  String lfAutoSalvageLockedLabel(String max, String n) {
    return 'Urai otomatis, terkunci: urai $max item manual untuk Sesal Penimbun ($n dari $max)';
  }

  @override
  String get lfPerItem => 'Per item';

  @override
  String lfSalvageRule(String pct) {
    return 'Perlengkapan yang ditingkatkan mengembalikan separuh Batu Pemurni. Langit: $pct% Batu Pola Dao, Abadi: 1.';
  }

  @override
  String get lfSelectAll => 'Pilih semua';

  @override
  String get lfSelectAllLabel =>
      'Pilih semua item Roh ke bawah yang tak terkunci';

  @override
  String lfSalvageN(String n) {
    return 'Urai ×$n';
  }

  @override
  String lfSalvageLabel(String n, String stones, String ref) {
    return 'Urai $n item terpilih untuk $stones Batu Roh dan $ref Batu Pemurni';
  }

  @override
  String get lfFilters => 'Filter';

  @override
  String get lfFiltersLabel => 'Filter: kelangkaan yang dipilih Pilih semua';

  @override
  String lfSalvageLockedLabel(String name) {
    return '$name, terkunci: tak pernah diurai';
  }

  @override
  String lfSalvagePickLabel(String name, String rarity, String tier) {
    return '$name, $rarity, tier $tier';
  }

  @override
  String get lfConfirmEarthToast => 'Perlengkapan Bumi · ketuk lagi';

  @override
  String lfSalvaged(String n) {
    return 'Diurai $n';
  }

  @override
  String get lfRebirthTitle => 'Lahir Ulang';

  @override
  String get lfMortalBody => 'Tubuh Fana';

  @override
  String lfReincarnateQ(String realm, String body) {
    return 'Bereinkarnasi? · $realm · $body';
  }

  @override
  String lfLifeLabel(String n, String days) {
    return 'Kehidupan $n, $days hari';
  }

  @override
  String lfLifeN(String n) {
    return 'Hidup $n';
  }

  @override
  String lfDaysShort(String n) {
    return '$n h';
  }

  @override
  String lfDays(String n) {
    return '$n hari';
  }

  @override
  String lfAdviceGreat(String time) {
    return 'Waktu hebat · level berikut butuh $time';
  }

  @override
  String lfAdviceGood(String time) {
    return 'Waktu baik · level berikut butuh $time';
  }

  @override
  String lfAdviceEarly(String pct) {
    return 'Terlalu dini · hanya +$pct% laju Qi';
  }

  @override
  String get lfYouWillGain => 'Kau akan dapat';

  @override
  String get lfQiRateX => 'Laju Qi ×';

  @override
  String get lfBodyX => 'Tubuh ×';

  @override
  String get lfKarma => 'Karma';

  @override
  String lfKarmaBalance(String n) {
    return 'saldo → $n';
  }

  @override
  String lfProjectionLabel(String realm, String next, String now) {
    return 'Kembali ke $realm dalam sekitar $next; hidup ini butuh $now';
  }

  @override
  String get lfThisLife => 'Hidup ini';

  @override
  String get lfNextLife => 'Hidup berikut';

  @override
  String lfBackIn(String realm, String time) {
    return 'Kembali ke <g>$realm</g> dalam ~$time';
  }

  @override
  String lfBackInTease(String realm, String time, String next, String gain) {
    return 'Kembali ke <g>$realm</g> dalam ~$time · <l>$next</l> memberi +$gain×';
  }

  @override
  String get lfSoulKeeps => 'Jiwamu menyimpan';

  @override
  String get lfKeep1 => 'Perlengkapan, pedang, inventaris';

  @override
  String get lfKeep2 => 'Teknik, pet, ladang';

  @override
  String get lfKeep3 => 'Keahlian hidup, penguasaan';

  @override
  String get lfKeep4 => 'Giok, pencapaian, gelar';

  @override
  String get lfKeep5 => 'Rutinitas, titik mundur';

  @override
  String lfKeepStones(String pct) {
    return '<g>$pct%</g> Batu Roh';
  }

  @override
  String get lfLeftBehind => 'Ditinggalkan';

  @override
  String get lfLose1 => 'Ranah, level, kedua wadah';

  @override
  String get lfLose2 => 'Tahap tubuh, lapis';

  @override
  String lfLoseStones(String pct) {
    return '$pct% Batu Roh';
  }

  @override
  String get lfLose4 => 'Peta, tanah, dungeon';

  @override
  String get lfLose5 => 'Buff, lantai menara';

  @override
  String get lfInjuriesCleared => 'Luka dihapus';

  @override
  String get lfNotYet => 'Belum';

  @override
  String get lfClaim => 'Klaim ›';

  @override
  String get lfHoldFooter =>
      'Tahan 2 dtk · isian menunjukkan progres · hidup baru mulai dengan wadah awal penuh';

  @override
  String get lfHoldLabel =>
      'Tahan 2 detik untuk bereinkarnasi dan memulai hidup berikutnya';

  @override
  String get lfHoldToReincarnate => 'Tahan untuk Reinkarnasi';

  @override
  String lfBeginNextLife(String n) {
    return 'Mulai hidup berikut · Hidup $n';
  }

  @override
  String lfLifeBegins(String n) {
    return 'Hidup $n dimulai.';
  }

  @override
  String lfLifeBeginsToast(String n) {
    return 'Hidup $n dimulai';
  }

  @override
  String get lfSkip => 'Ketuk untuk lewati';

  @override
  String lfQuestWarning(String n) {
    return '$n hadiah misi belum diklaim';
  }

  @override
  String get lfRoutineTitle => 'Rutinitas';

  @override
  String get lfRoutineName => 'Nama rutinitas';

  @override
  String lfRenameLabel(String name) {
    return 'Nama rutinitas: $name, ketuk untuk ganti nama';
  }

  @override
  String get lfSteps => 'Langkah';

  @override
  String lfOfUnlocked(String n) {
    return 'dari $n terbuka';
  }

  @override
  String get lfStartFromPreset => 'Mulai dari preset';

  @override
  String lfStepN(String n) {
    return 'Langkah $n';
  }

  @override
  String get lfStep4Label =>
      'Langkah 4 terkunci: buka dengan perk Karma Rutinitas Disiplin';

  @override
  String get lfKarmaPerk => 'Perk Karma';

  @override
  String get lfDisciplinedRoutine => 'Rutinitas Disiplin';

  @override
  String lfLoopLabel(String state) {
    return 'Ulangi dari langkah 1: $state';
  }

  @override
  String get lfRepeatFrom1 => 'Ulangi dari langkah 1';

  @override
  String get lfLoopOn => 'Loop · aktif';

  @override
  String get lfLoopOff => 'Loop · mati';

  @override
  String get lfUpkeepPerLoop => 'Biaya rawat per loop';

  @override
  String get lfFree => 'Gratis';

  @override
  String lfStonesPerHour(String n) {
    return '$n batu / j';
  }

  @override
  String get lfReadsAs => 'Terbaca';

  @override
  String get lfSafety1 =>
      'Rutinitas tak pernah menerobos dan tak pernah memulai tribulasi.';

  @override
  String lfSafety2(String pct) {
    return 'Usai terobosan, Bertarung menunggu hingga HP mencapai titik lanjut ($pct%).';
  }

  @override
  String get lfNoLoopYet => 'Belum ada loop selesai';

  @override
  String lfLastLoop(String time) {
    return 'Loop terakhir · $time';
  }

  @override
  String lfMaxQiPlus(String n) {
    return '+$n Qi Maks';
  }

  @override
  String lfMaxHpPlus(String n) {
    return '+$n HP Maks';
  }

  @override
  String lfKillsN(String n) {
    return '$n kill';
  }

  @override
  String get lfPause => 'Jeda';

  @override
  String get lfStartRoutine => 'Mulai Rutinitas';

  @override
  String lfRoutinesLocked(String realm) {
    return 'Rutinitas terbuka di $realm';
  }

  @override
  String lfRunningLoop(String n) {
    return 'Berjalan · loop $n';
  }

  @override
  String get lfNotSaved => 'Belum dimulai';

  @override
  String get lfPaused => 'Dijeda';

  @override
  String get lfPresetGrind => 'Grind & Tumbuh';

  @override
  String get lfPresetBody => 'Fokus Tubuh';

  @override
  String get lfPresetPure => 'Kultivasi Murni';

  @override
  String lfPresetLabel(String name) {
    return 'Mulai dari preset $name';
  }

  @override
  String get lfActBattle => 'Bertarung';

  @override
  String get lfActTrain => 'Latihan';

  @override
  String get lfActMeditate => 'Meditasi';

  @override
  String lfStepActLabel(String n, String act) {
    return 'Langkah $n: $act. Ketuk untuk ganti aktivitas';
  }

  @override
  String get lfFor => 'selama';

  @override
  String get lfUntil => 'hingga';

  @override
  String lfReorderLabel(String n) {
    return 'Urutkan langkah $n (tekan lama untuk hapus)';
  }

  @override
  String get lfOneStepMin => 'Minimal satu langkah';

  @override
  String get lfAddStep => 'Tambah langkah';

  @override
  String lfLocationLabel(String place) {
    return 'Lokasi: $place. Ketuk untuk ganti';
  }

  @override
  String lfHpBelow(String pct) {
    return 'HP di bawah $pct%';
  }

  @override
  String get lfHpFull => 'HP penuh';

  @override
  String get lfQiFull => 'Qi penuh';

  @override
  String get lfOneHour => '1 jam';

  @override
  String get lfRetreatPoint => '= titik mundur';

  @override
  String get lfResumePoint => '= titik lanjut';

  @override
  String get lfOrQiMax => 'atau: hingga Qi = Maks';

  @override
  String lfUntilLabel(String cond) {
    return 'Hingga: $cond. Ketuk untuk ganti';
  }

  @override
  String lfReadsHpBelow(String pct) {
    return 'hingga HP < $pct%';
  }

  @override
  String get lfReadsHpFull => 'hingga HP penuh';

  @override
  String get lfReadsQiFull => 'hingga Qi penuh';

  @override
  String lfReadsFor(String time) {
    return 'selama $time';
  }

  @override
  String lfReadsFight(String place, String until) {
    return 'bertarung di <b>$place</b> $until';
  }

  @override
  String lfReadsTrain(String place, String until) {
    return 'berlatih di <b>$place</b> $until';
  }

  @override
  String lfReadsMeditate(String place, String until) {
    return 'meditasi di <b>$place</b> $until';
  }

  @override
  String get lfReadsThen => ', lalu ';

  @override
  String get lfReadsRepeat => 'Ulangi.';

  @override
  String get lfWelcomeBack => 'Selamat kembali dari pertapaan';

  @override
  String lfAwayFor(String time) {
    return 'Kau pergi <g>$time</g>';
  }

  @override
  String lfAwayRoutine(String time, String routine) {
    return 'Kau pergi <g>$time</g> · Rutinitas: <j>$routine</j>';
  }

  @override
  String get lfHowTimeBurned => 'Ke mana waktu berlalu';

  @override
  String get lfMaxQiGrew => 'Qi Maks naik';

  @override
  String get lfMaxHpGrew => 'HP Maks naik';

  @override
  String lfSpoilsKills(String n, String map) {
    return 'JARAHAN · <b>$n KILL</b> DI $map';
  }

  @override
  String get lfSpoils => 'JARAHAN';

  @override
  String get lfNoSpoils => 'Tak ada drop kali ini.';

  @override
  String get lfQiPoolFull => 'Wadah Qi-mu penuh';

  @override
  String get lfQiPool => 'Wadah Qi-mu';

  @override
  String get lfInternalInjury => 'Luka Dalam';

  @override
  String get lfQiDeviation => 'Penyimpangan Qi';

  @override
  String lfInjuriesHealed(String n, String type, String ago) {
    return '<j>$n luka sembuh</j> ($type, berakhir $ago lalu)';
  }

  @override
  String lfCapReached(String cap, String away) {
    return 'Berhenti di batas offline <b>$cap</b> · pergi $away';
  }

  @override
  String lfCapWithin(String cap, String unused) {
    return 'Dalam batas offline <b>$cap</b> · $unused tak terpakai · tanpa biaya rawat';
  }

  @override
  String get lfCollect => 'Ambil';

  @override
  String get lfCollect2 => 'Ambil ×2';

  @override
  String get lfCollect2Label =>
      'Tonton iklan untuk mengambil jarahan dua kali lipat';

  @override
  String get lfAd => 'iklan';

  @override
  String get lfAdCapped => 'Tak ada ×2 lagi hari ini';

  @override
  String get lfAdLocked => '×2 belum tersedia saat ini';

  @override
  String get lfOfflineFooter =>
      'Jarahan masuk ke Tas · level tak pernah dibeli saat kau pergi';

  @override
  String lfRetreatedLine(String n, String pct) {
    return 'mundur ×$n di HP $pct% · lanjut setelah Latihan';
  }

  @override
  String get shTitle => 'Toko';

  @override
  String get shTabFeatured => 'Unggulan';

  @override
  String get shTabJade => 'Giok';

  @override
  String get shTabNoAds => 'Tanpa Iklan';

  @override
  String get shTabCosmetics => 'Kosmetik';

  @override
  String get shTabJadeShop => 'Toko Giok';

  @override
  String get shTabEvents => 'Event';

  @override
  String get shPromise =>
      'Giok hanya membeli kosmetik dan kemudahan. Uang tak pernah membeli ranah atau kekuatan permanen.';

  @override
  String get shRestore => 'Pulihkan Pembelian';

  @override
  String shBilled(String currency, String store) {
    return 'Harga dalam $currency · ditagih lewat $store';
  }

  @override
  String get shPerDay => ' / hari';

  @override
  String get shForDays => 'per bulan';

  @override
  String get shMostPopular => 'PALING LARIS';

  @override
  String get shMonthlyTitle => 'Kartu Giok Bulanan';

  @override
  String shMonthlyDesc(String n, String total, String pct) {
    return '$n Giok tiap hari login, diperbarui bulanan.\n$total Giok sebulan · <c>+$pct% Qi</c> selama aktif.';
  }

  @override
  String shJadeTotal(String n) {
    return 'Total $n Giok';
  }

  @override
  String get shPerMonth => ' / bulan';

  @override
  String shDaysLeft(int n) {
    return 'Aktif · sisa $n h';
  }

  @override
  String get shActive => 'Aktif';

  @override
  String get shOneTime => 'SEKALI';

  @override
  String get shPermanent => 'PERMANEN';

  @override
  String get shFreeToday => 'GRATIS HARI INI';

  @override
  String get shStarterName => 'Paket Pemula';

  @override
  String shStarterDesc(String pills, String jade) {
    return 'Set perlengkapan Roh · $pills pil Qi · $jade Giok';
  }

  @override
  String get shCaveName => 'Gua Abadi';

  @override
  String shCaveDesc(String base, String h) {
    return 'Offline $base → <j>$h</j> · +1 pekerja · selamanya';
  }

  @override
  String shHours(int n) {
    return '$n jam';
  }

  @override
  String get shNoAdsName => 'Hapus Iklan';

  @override
  String get shNoAdsDesc =>
      'Semua hadiah iklan langsung. Tanpa iklan, selamanya.';

  @override
  String get shChestName => 'Peti Harian';

  @override
  String get shChestDesc => 'Batu dan bahan bonus, sekali sehari.';

  @override
  String get shFreeAd => 'Gratis · iklan';

  @override
  String get shChestLabel => 'Buka Peti Harian, tonton iklan';

  @override
  String get shChestTomorrow => 'Besok';

  @override
  String get shChestSoon => 'Mulai hari ke-2';

  @override
  String get shOwnedBtn => 'Dimiliki';

  @override
  String get shNoAdsLine => 'Semua hadiah iklan, langsung dan selamanya.';

  @override
  String get shFirstBuyRibbon => 'Pembelian pertama tiap paket ×2';

  @override
  String get shFirstBuyTag => '×2 BELI PERTAMA';

  @override
  String get shJadeWord => 'Giok';

  @override
  String shBonus(String n) {
    return '+$n bonus';
  }

  @override
  String shPackLabel(String n, String price) {
    return '$n Giok seharga $price';
  }

  @override
  String get shAdRewards => 'Hadiah iklan';

  @override
  String get shAdRewardsHint => 'yang dipercepat Hapus Iklan';

  @override
  String get shPerAttempt => '1 per percobaan';

  @override
  String shPerDay2(int n) {
    return '$n sehari';
  }

  @override
  String get shAdsNote =>
      'Dengan Hapus Iklan semua hadiah di atas datang seketika, tanpa video. Batas harian tetap sama.';

  @override
  String get shAdsOwnedNote =>
      'Hapus Iklan milikmu: semua hadiah di atas datang seketika, tanpa video. Batas harian tetap sama.';

  @override
  String get shAutoBtTitle => 'Terobosan Otomatis';

  @override
  String get shAutoBtDesc =>
      'Menerobos level 1–8 untukmu saat wadahmu sudah menutupi biayanya. Tak pernah gerbang, tak pernah lebih murah atau lebih mungkin.';

  @override
  String get shAutoBtDesc2 =>
      'Menerobos level 1–8 untukmu saat wadahmu sudah menutupi biayanya. Tak pernah gerbang. Tak pernah lebih murah atau lebih mungkin.';

  @override
  String shAutoBtLabel(int n) {
    return 'Terobosan Otomatis, permanen, $n Giok';
  }

  @override
  String get shOnOffSettings => 'Aktif / mati di Pengaturan';

  @override
  String shJadePrice(int n) {
    return '$n Giok';
  }

  @override
  String get shSecPermanent => 'Permanen';

  @override
  String get shHintPermanent => 'beli sekali · tetap di tiap lahir ulang';

  @override
  String shBagTitle(int n) {
    return 'Tas +$n slot';
  }

  @override
  String shBagDesc(String a, String b) {
    return '$a → <j>$b</j> slot · tiap kehidupan';
  }

  @override
  String shBagStep(int k, int n) {
    return 'Tahap $k dari $n';
  }

  @override
  String shThen(String price) {
    return 'lalu $price';
  }

  @override
  String get shLastStep => 'terakhir';

  @override
  String shBagDone(int n) {
    return 'Semua $n dibeli';
  }

  @override
  String get shMaxed => 'Maks';

  @override
  String get shKarmaTitle => 'Atur ulang Karma';

  @override
  String get shKarmaDesc => 'Reset semua perk Karma';

  @override
  String shKarmaLim(String n) {
    return 'Pertama gratis · lalu $n Giok';
  }

  @override
  String get shComing => 'Segera';

  @override
  String get shSecDaily => 'Harian';

  @override
  String shHintDaily(String time) {
    return 'reset pukul $time · batas dibagi dengan iklan';
  }

  @override
  String get shEntryTitle => 'Masuk dungeon ekstra';

  @override
  String get shEntryDesc => 'Satu lagi dungeon hari ini';

  @override
  String shToday(int a, int b) {
    return '$a / $b hari ini';
  }

  @override
  String shByAd(int n) {
    return '+$n via iklan';
  }

  @override
  String get shPavTitle => 'Segarkan Paviliun Pedang';

  @override
  String get shPavDesc => 'Tiga pedang baru, sekarang juga';

  @override
  String get shAdSkipTitle => 'Giok ganti iklan';

  @override
  String shAdSkipDesc(String n) {
    return 'Lewati iklan berhadiah apa pun (percepat: $n)';
  }

  @override
  String get shSameCap => 'batas sama dengan iklan';

  @override
  String get shSecBoosts => 'Boost';

  @override
  String shHintBoosts(String h, String max, String n) {
    return 'masing-masing $h, tumpuk hingga $max · $n sehari, dibagi dengan iklan';
  }

  @override
  String get shQiSurge => 'Lonjakan Qi';

  @override
  String get shQiSurgeDesc => '×2 Qi';

  @override
  String get shTemperSurge => 'Lonjakan Tempaan';

  @override
  String get shTemperSurgeDesc => '×2 Tempaan';

  @override
  String get shFortune => 'Jimat Rezeki';

  @override
  String get shFortuneDesc => '×2 Batu tempur';

  @override
  String get shArtisan => 'Fokus Perajin';

  @override
  String get shArtisanDesc => '×2 kecepatan keahlian hidup';

  @override
  String get shSecInstant => 'Instan';

  @override
  String get shHintInstant => 'tanpa batas · pilih timer setelahnya';

  @override
  String shSpeedTitle(String min) {
    return 'Percepat −$min mnt';
  }

  @override
  String get shSpeedDesc => 'tugas pekerja';

  @override
  String get shNoJob => 'Tak ada tugas';

  @override
  String get shFinishTitle => 'Selesaikan kini';

  @override
  String shFinishDesc(String n, String min) {
    return '$n per sisa $min mnt';
  }

  @override
  String get shCureTitle => 'Obati luka';

  @override
  String shCureDesc(String min) {
    return 'atau tunggu $min mnt';
  }

  @override
  String get shJadeFooter =>
      'Dibayar dengan Giok · pemain gratis dapat sekitar 1.300 Giok sebulan';

  @override
  String shJadeGained(String n) {
    return '+$n Giok';
  }

  @override
  String shStonesGained(String n) {
    return '+$n Batu Roh';
  }

  @override
  String get shThanks => 'Pembelian selesai';

  @override
  String get shPending => 'Pembelian tertunda…';

  @override
  String get shFailed => 'Pembelian gagal';

  @override
  String get shOwned => 'Sudah dimiliki';

  @override
  String get shRestored => 'Pembelian dipulihkan';

  @override
  String get shAdCapped => 'Habis untuk hari ini';

  @override
  String get shAdLater => 'Belum tersedia';

  @override
  String get shShortJade => 'Giok tak cukup';

  @override
  String get shCantBuy => 'Tak bisa dibeli saat ini';

  @override
  String get soDialog => 'Tawaran Paket Pemula';

  @override
  String get soOneTime => 'TAWARAN SEKALI';

  @override
  String get soLine =>
      'Segala yang dibutuhkan kultivator muda untuk meninggalkan lembah.';

  @override
  String get soRobe => 'Jubah Roh';

  @override
  String get soBracers => 'Gelang Zirah';

  @override
  String get soBoots => 'Sepatu';

  @override
  String get soPills => 'Pil Qi';

  @override
  String soDetail(String tier, String n) {
    return 'Perlengkapan Roh di tier-mu (T$tier) · $n Pil Penghimpun Qi';
  }

  @override
  String get soIncludes => 'BERISI';

  @override
  String soIncludesLine(String jade, String n) {
    return '$jade Giok · $n item';
  }

  @override
  String get soNotNow => 'Nanti saja';

  @override
  String get soFoot =>
      'Muncul maksimal sekali sehari. Beli sekali, tetap di tiap lahir ulang.';

  @override
  String get muSub => 'Pengaturan, bantuan, dan lainnya';

  @override
  String get muAccount => 'Akun';

  @override
  String get muLocalSave => 'Tersimpan di perangkat ini';

  @override
  String get muSettings => 'Pengaturan';

  @override
  String get muSettingsSub => 'Suara · notifikasi · akun';

  @override
  String get muHelp => 'Bantuan';

  @override
  String get muHelpSub => 'FAQ · panduan';

  @override
  String get muSupport => 'Dukungan';

  @override
  String get muSupportSub => 'Surati para Tetua';

  @override
  String get muJournal => 'Jurnal';

  @override
  String get muJournalSub => 'Jurnal ingatan';

  @override
  String get muCosmetics => 'Kosmetik';

  @override
  String get muCosmeticsSub => 'Jubah & pewarna';

  @override
  String get muPavilion => 'Paviliun Pedang';

  @override
  String muPavilionSub(String t) {
    return 'Segar dalam $t';
  }

  @override
  String muOpensAt(String at) {
    return 'Terbuka di $at';
  }

  @override
  String get muSect => 'Sekte';

  @override
  String get muSectSub => 'Terkunci · segera hadir';

  @override
  String get muEvents => 'Event';

  @override
  String get muEventsSub => 'Tak ada event saat ini';

  @override
  String get muId => 'ID';

  @override
  String get muIdCopied => 'ID pemain disalin';

  @override
  String muIdLabel(String id) {
    return 'ID pemain $id, ketuk untuk salin';
  }

  @override
  String muVersion(String v, String b) {
    return 'v$v ($b)';
  }

  @override
  String get muDebug => 'Debug';

  @override
  String get muLegal => 'Privasi · Ketentuan · Kredit';

  @override
  String get muFooter =>
      'Privasi · Ketentuan · Kredit · Idle Cultivation © 2026';

  @override
  String get seTitle => 'Pengaturan';

  @override
  String get seSound => 'Suara';

  @override
  String get seMusic => 'Musik';

  @override
  String get seEffects => 'Efek';

  @override
  String get seAmbience => 'Suasana';

  @override
  String get seNotifications => 'Notifikasi';

  @override
  String get seMax2 => 'maks 2 sehari';

  @override
  String seNotifyCap(int h) {
    return 'Hasil offline mentok ($h jam)';
  }

  @override
  String get seNotifyCapLabel => 'Batas offline tercapai';

  @override
  String get seNotifyRoutine => 'Rutinitas berhenti';

  @override
  String get seQuiet => 'Jam tenang';

  @override
  String get seOff => 'Mati';

  @override
  String get seCultivation => 'Kultivasi';

  @override
  String get seAutoBt => 'Terobosan Otomatis';

  @override
  String get seOwned => 'Dimiliki';

  @override
  String seAutoBtGet(int n) {
    return '$n Giok';
  }

  @override
  String get seDisplay => 'Tampilan & kenyamanan';

  @override
  String get seLanguage => 'Bahasa';

  @override
  String get seEnglish => 'English';

  @override
  String get seReduceMotion => 'Kurangi gerak';

  @override
  String get seHoldTap => 'Tahan untuk ketuk otomatis · 5/dtk';

  @override
  String get seAccount => 'Akun';

  @override
  String get seCloud => 'Simpan awan';

  @override
  String get seCloudSoon => 'segera hadir';

  @override
  String get seLink => 'Tautkan';

  @override
  String get seExport => 'Ekspor kode simpanan';

  @override
  String get seExportBody =>
      'Seluruh simpananmu sebagai satu kode. Simpan di tempat aman atau kirim ke dukungan.';

  @override
  String seExportSize(String size) {
    return '$size · base64 dari simpanan gzip';
  }

  @override
  String get seCopy => 'Salin kode';

  @override
  String get seCopied => 'Kode simpanan disalin';

  @override
  String get seRestore => 'Pulihkan pembelian';

  @override
  String get seCheck => 'Periksa';

  @override
  String get sePrivacy => 'Kebijakan privasi';

  @override
  String get seTerms => 'Ketentuan';

  @override
  String get seCredits => 'Kredit';

  @override
  String get crTitle => 'Tubuh barumu';

  @override
  String get crSub =>
      'Terlahir kembali sebagai manusia fana · kau ingat segalanya';

  @override
  String get crChoose => 'Pilih tubuhmu';

  @override
  String get crMale => 'Pria';

  @override
  String get crFemale => 'Wanita';

  @override
  String crSelected(String name) {
    return '$name, terpilih';
  }

  @override
  String get crRobeDye => 'Pewarna jubah';

  @override
  String get crRobeHint => 'Jubah ranah berubah seiring kau naik';

  @override
  String get crDyeHint => 'Mewarnai ulang jubah · pewarna lain di Kosmetik';

  @override
  String get crDyeMoon => 'Putih Bulan & Biru';

  @override
  String get crDyeVermilion => 'Merah Kirmizi';

  @override
  String get crDyeJade => 'Giok';

  @override
  String get crDyeInk => 'Hitam Tinta';

  @override
  String get crDyeGold => 'Emas Senja';

  @override
  String get crDyeViolet => 'Ungu';

  @override
  String get crDyePlum => 'Plum';

  @override
  String get crName => 'Nama';

  @override
  String get crBrushName => 'Nama kuas';

  @override
  String get crNameLabel => 'Nama, ketuk untuk ubah';

  @override
  String get crRandom => 'Nama acak';

  @override
  String get crBegin => 'Mulai';

  @override
  String crFoot(String place, String realm) {
    return 'Perjalananmu dimulai di $place, $realm';
  }

  @override
  String get tuSkip => 'Lewati tutorial';

  @override
  String tuCounter(int n, int total) {
    return 'Tutorial · $n dari $total';
  }

  @override
  String get tuGotIt => 'Mengerti';

  @override
  String get tu1Label => 'Napas pertama';

  @override
  String get tu1Title => 'Ketuk untuk membuka meridian';

  @override
  String get tu1Body =>
      'Ketuk kultivatormu untuk menghimpun Qi lebih cepat. Dantianmu hanya meluas saat <b>penuh</b>, dan hanya saat kau <b>Meditasi</b>.';

  @override
  String get tu1Foot =>
      '1 dtk Qi per ketukan · naik level pertama dalam hitungan detik';

  @override
  String get tu2Label => 'Terobosan';

  @override
  String get tu2Title => 'Habiskan Qi untuk naik';

  @override
  String get tu2Body =>
      'Wadahmu menutupi biaya pertama. Ketuk <b>Terobosan</b>: Qi saat ini terpakai, Qi Maks tetap.';

  @override
  String get tu2Foot => 'Terobosan memakai Qi. Isi lagi, lalu tumbuh lagi.';

  @override
  String get tu3Label => 'Tanpa batas';

  @override
  String get tu3Title => 'Qi Maks tak pernah berhenti tumbuh';

  @override
  String get tu3Body =>
      'Wadah besar bisa membayar beberapa terobosan beruntun, tapi biayanya baru terlihat saat kau mencoba.';

  @override
  String get tu4Label => 'Bertarung';

  @override
  String get tu4Title => 'Bertarung terbuka';

  @override
  String tu4Body(String place) {
    return 'Ketuk <b>Bertarung</b>. Kultivatormu bertarung sendiri di $place.';
  }

  @override
  String tu4Foot(String at) {
    return 'Terbuka di $at';
  }

  @override
  String get tu5Label => 'Bertarung';

  @override
  String get tu5Title => 'Awasi wadahmu';

  @override
  String tu5Body(String pct) {
    return 'Saat bertarung, HP dan Qi terkuras jauh lebih cepat daripada regen lambatnya, dan tak ada yang tumbuh. Di <b>titik mundur</b> ($pct% HP) kultivatormu berhenti bertarung agar tak mati.';
  }

  @override
  String get tu5Foot => 'Atur di pengaturan Tempur';

  @override
  String get tu6Label => 'Tubuh';

  @override
  String get tu6Title => 'Latihan terbuka';

  @override
  String get tu6Body =>
      'Latihan mengisi HP 10× lebih cepat dari regen dasar. Hanya tubuh penuh yang tumbuh lebih kuat, dan hanya saat kau <b>Latihan</b>.';

  @override
  String tu6Foot(String at) {
    return 'Terbuka di $at · ketuk untuk berlatih lebih cepat';
  }

  @override
  String get tuMemory1 => 'Serpihan Memori I';

  @override
  String tuMonthlyLogin(int n) {
    return 'Kartu Giok Bulanan · +$n Giok';
  }

  @override
  String get tuOk => 'OK';

  @override
  String get tuVisit => 'Kunjungi';

  @override
  String get tuBag => 'Tas';

  @override
  String get tuTipWorkers => 'Pekerja tak pernah berhenti';

  @override
  String get tuTipPavilion => 'Pedang seharga Batu Roh';

  @override
  String get tuTipBag => 'Tas hampir penuh';

  @override
  String get tuTipLosses => 'Coba zona lebih mudah';

  @override
  String get tuTipTribHp => 'Isi HP dulu';

  @override
  String get tuTipAccessory => 'Cek aksesori barumu';

  @override
  String get mClose => 'Tutup';

  @override
  String get mBack => 'Kembali';

  @override
  String get mLater => 'Nanti';

  @override
  String get mHp => 'HP';

  @override
  String get mQi => 'Qi';

  @override
  String mAlchemyN(String lvl) {
    return 'Alkimia $lvl';
  }

  @override
  String mDungeonN(String n) {
    return 'Dungeon $n';
  }

  @override
  String mRegionN(String n) {
    return 'Wilayah $n';
  }

  @override
  String get mWardPill => 'Pil Penangkal';

  @override
  String mWaitMin(String m) {
    return '~$m mnt';
  }

  @override
  String mWaitMinShort(String m) {
    return '~${m}m';
  }

  @override
  String mWaitHm(String h, String m) {
    return '~${h}j ${m}m';
  }

  @override
  String get mWaitNever => '—';

  @override
  String get mRatingLow => 'Rendah';

  @override
  String get mRatingFair => 'Cukup';

  @override
  String get mRatingGood => 'Baik';

  @override
  String get mRatingCertain => 'Pasti';

  @override
  String mOrdinal(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'pertama',
      '2': 'kedua',
      '3': 'ketiga',
      '4': 'keempat',
      '5': 'kelima',
      '6': 'keenam',
      '7': 'ketujuh',
      '8': 'kedelapan',
      '9': 'kesembilan',
      'other': 'terakhir',
    });
    return '$_temp0';
  }

  @override
  String get btRealmBreakthrough => 'Terobosan Ranah';

  @override
  String btFromTo(String from, String to) {
    return '$from → $to';
  }

  @override
  String get btStep1Vessel => 'Langkah 1 · Pil gerbang';

  @override
  String btQiCovers(String cost) {
    return '<b>Qi menutupi biaya</b> <s>· biaya $cost</s>';
  }

  @override
  String btQiShort(String cost) {
    return '<b>Qi kurang</b> <s>· biaya $cost</s>';
  }

  @override
  String btQiHaveOk(String qi) {
    return 'Qi $qi ✓';
  }

  @override
  String btQiHave(String qi) {
    return 'Qi $qi';
  }

  @override
  String btGatePill(String name, String grade) {
    return '<b>Pil gerbang · $name</b> <s>$grade</s>';
  }

  @override
  String btGrade(String grade) {
    return 'Mutu $grade';
  }

  @override
  String get btPillMissing => 'tak dimiliki';

  @override
  String btOwned(String n) {
    return '×$n dimiliki';
  }

  @override
  String get btStep2Roll => 'Langkah 2 · Undian Langit';

  @override
  String get btSuccess => 'sukses';

  @override
  String get btNoRoll =>
      'Tanpa undian di gerbang ini: jika biaya Qi tertutup, selalu terbuka.';

  @override
  String get btAdWatched => 'Iklan ditonton';

  @override
  String get btWatchAd => 'Tonton iklan';

  @override
  String get btIfFails =>
      '<b>Jika gagal:</b> separuh Qi yang kau curahkan hilang, <j>+1 Pencerahan</j> untuk lain kali. Pil tetap disimpan. Tanpa luka.';

  @override
  String btIfSucceedsRealm(String target) {
    return '<b>Jika berhasil:</b> kau memasuki $target.';
  }

  @override
  String btIfSucceedsTrib(String trib, String last) {
    return '<r>Jika berhasil: Tribulasi $trib</r> menyusul$last. Dihadapi dengan <b>HP saat ini</b>.';
  }

  @override
  String btLastStrike(String n, String mult) {
    return ' (sambaran $n menghantam $mult)';
  }

  @override
  String btHpLine(String hp, String max, String pct) {
    return 'HP $hp / $max · $pct';
  }

  @override
  String get btMayPostpone => 'Kau boleh menundanya dan Latihan dulu.';

  @override
  String get btAttempt => 'Coba Terobosan';

  @override
  String get btAdLabel => 'Tonton iklan untuk +10% peluang sukses';

  @override
  String get btAdDone => '✓ +10%';

  @override
  String get btChanceFooter =>
      '2 pil peluang per percobaan · pil gerbang tak dihitung';

  @override
  String get btBaseChance => 'Peluang dasar';

  @override
  String btInsightN(String n) {
    return 'Pencerahan ×$n';
  }

  @override
  String btBodyPart(String stage) {
    return 'Tubuh · $stage';
  }

  @override
  String get btAffix => 'Afiks aksesori';

  @override
  String btPillInUseLabel(String name, String bonus, String n) {
    return '$name dipakai, $bonus, dimiliki $n. Ketuk untuk ganti pil';
  }

  @override
  String get btInUse => 'Dipakai';

  @override
  String get btPillAddLabel =>
      'Slot pil peluang kosong. Ketuk untuk menambah pil';

  @override
  String get btAddPill => 'Tambah pil';

  @override
  String btPillLockedLabel(String name, String bonus, String lvl) {
    return '$name, $bonus, tak dimiliki. Alkimia level $lvl';
  }

  @override
  String get neTitleQi => 'Qi tak cukup';

  @override
  String get neTitleHp => 'HP tak cukup';

  @override
  String get neSeal => '危险';

  @override
  String get neWillFail => 'Percobaan ini akan gagal.';

  @override
  String neCostsQi(String action, String dest, String cost, String have) {
    return '$action → $dest butuh <b>$cost Qi</b>. Kau punya $have.';
  }

  @override
  String neCostsHp(String action, String dest, String cost, String have) {
    return '$action → $dest butuh <b>$cost HP</b>. Kau punya $have.';
  }

  @override
  String get neCurrentVsRequired => 'Saat ini vs dibutuhkan';

  @override
  String neMax(String max) {
    return 'Maks $max';
  }

  @override
  String neHave(String v) {
    return 'punya $v';
  }

  @override
  String neCost(String v) {
    return 'biaya $v';
  }

  @override
  String get neWhatYouLose => 'Yang akan hilang';

  @override
  String neDrainedQi(String have) {
    return '<b>Qi terkuras ke 0.</b> <m>$have milikmu hilang; Qi Maks dan levelmu tetap.</m>';
  }

  @override
  String neDrainedHp(String have) {
    return '<b>HP turun ke 1.</b> <m>$have milikmu hilang; HP Maks dan lapismu tetap.</m>';
  }

  @override
  String neStackQi(String rate, String atk, String time) {
    return '<c>+1 tumpukan Penyimpangan Qi</c> <m>·</m> <b>Laju Qi $rate · ATK $atk</b> <m>· $time</m>';
  }

  @override
  String neStackHp(String rate, String def, String time) {
    return '<r>+1 tumpukan Luka Dalam</r> <m>·</m> <b>Tempaan $rate · DEF $def</b> <m>· $time</m>';
  }

  @override
  String neCarryQi(
    String n,
    String left,
    String total,
    String rate,
    String atk,
  ) {
    return 'Kau sudah membawa <b>×$n</b> (sisa $left) → total <r>×$total: Laju Qi $rate · ATK $atk</r>';
  }

  @override
  String neCarryHp(
    String n,
    String left,
    String total,
    String rate,
    String def,
  ) {
    return 'Kau sudah membawa <b>×$n</b> (sisa $left) → total <r>×$total: Tempaan $rate · DEF $def</r>';
  }

  @override
  String get neRefillFirst => 'Isi dulu';

  @override
  String neMeditateLabel(String wait) {
    return 'Meditasi untuk mengisi, sekitar $wait';
  }

  @override
  String neTrainLabel(String wait) {
    return 'Latihan untuk mengisi, sekitar $wait';
  }

  @override
  String get neMeditateRefill => 'Meditasi untuk mengisi';

  @override
  String get neTrainRefill => 'Latihan untuk mengisi';

  @override
  String neQiPillLabel(String gain, String n) {
    return 'Pakai Pil Pemulih Qi, pulihkan 50% Qi Maks ($gain), dimiliki $n';
  }

  @override
  String neHealPillLabel(String gain, String n) {
    return 'Pakai Pil Penyembuh, pulihkan 30% HP Maks ($gain), dimiliki $n';
  }

  @override
  String get neUseQiPill => 'Pakai Pil Pemulih Qi';

  @override
  String get neUseHealPill => 'Pakai Pil Penyembuh';

  @override
  String nePlusQi(String v) {
    return '+$v Qi';
  }

  @override
  String nePlusHp(String v) {
    return '+$v HP';
  }

  @override
  String get neTryLabelQi =>
      'Coba saja: percobaan gagal dan kau dapat tumpukan Penyimpangan Qi';

  @override
  String get neTryLabelHp =>
      'Coba saja: percobaan gagal dan kau dapat tumpukan Luka Dalam';

  @override
  String get neTryAnyway => 'Coba saja';

  @override
  String get neTryNoteQi =>
      'Gagal, Qi terkuras, tumpukan bertambah.\nTak disarankan.';

  @override
  String get neTryNoteHp =>
      'Gagal, HP turun ke 1, tumpukan bertambah.\nTak disarankan.';

  @override
  String get bsTitle => 'Terobosan tahap tubuh';

  @override
  String bsStep1(String cost) {
    return 'Langkah 1 · Cek HP · biaya $cost';
  }

  @override
  String bsHpCovers(String cost) {
    return '<b>HP menutupi biaya</b> <s>· biaya $cost</s>';
  }

  @override
  String bsHpShort(String cost) {
    return '<b>HP kurang</b> <s>· biaya $cost</s>';
  }

  @override
  String bsHave(String v) {
    return 'punya $v';
  }

  @override
  String bsHpPct(String p) {
    return 'HP $p';
  }

  @override
  String get bsBlood => 'Darah';

  @override
  String get bsPill => 'Pil';

  @override
  String get bsStep2 => 'Langkah 1 · Bahan terobosan';

  @override
  String get bsStep3 => 'Langkah 2 · Yang berubah';

  @override
  String bsDefMult(String m) {
    return 'DEF ×$m';
  }

  @override
  String get bsMaxHp => 'HP Maks';

  @override
  String get bsVisualSilver => 'Urat perak berpendar saat berlatih.';

  @override
  String get bsLeftStays => 'Sisa HP setelah biaya tetap di wadah.';

  @override
  String bsNoRoll(String rate, String def, String min) {
    return '<b>Tanpa undian.</b> Dengan bahannya selalu berhasil, asal HP-mu bertahan sepanjang terobosan. Jika habis: <r>HP turun ke 1 dan +1 Luka Dalam</r> ($rate Tempaan, $def DEF, $min mnt). Bahan tetap disimpan.';
  }

  @override
  String get bsTemper => 'Terobosan';

  @override
  String bsTemperNotReady(String reasons) {
    return 'Terobosan: belum siap. $reasons';
  }

  @override
  String bsHealLabel(String n) {
    return 'Pakai Pil Penyembuh: pulihkan 30% HP Maks, dimiliki $n';
  }

  @override
  String bsHealTag(String p) {
    return '+$p HP Maks';
  }

  @override
  String bsTrainLabel(String wait) {
    return 'Latihan untuk mengisi, sekitar $wait';
  }

  @override
  String bsTrainTag(String wait) {
    return 'Latihan $wait';
  }

  @override
  String bsGoBossLabel(String map, String boss) {
    return 'Pergi ke $map dan kalahkan $boss';
  }

  @override
  String get bsAllReady => 'Semua siap · tempa sampai tuntas';

  @override
  String bsFixFooter(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Perbaiki item-item merah dan plakat menyala',
      two: 'Perbaiki kedua item merah dan plakat menyala',
      one: 'Perbaiki item merah dan plakat menyala',
    );
    return '$_temp0';
  }

  @override
  String bsSourceMining(String lvl, String map) {
    return 'Menambang $lvl · $map';
  }

  @override
  String bsSourceBoss(String boss, String map) {
    return '$boss, bos $map';
  }

  @override
  String bsSourceMarrow(String lvl) {
    return 'Alkimia $lvl · satu-satunya pil tubuh';
  }

  @override
  String bsNeedMore(String n, String source) {
    return 'Perlu $n lagi: $source';
  }

  @override
  String bsGoLabel(String map) {
    return 'Pergi ke $map';
  }

  @override
  String get ruRealmReached => 'Ranah tercapai';

  @override
  String get ruBodyReached => 'Tahap tubuh tercapai';

  @override
  String ruFromToTrib(String from, String to, String n) {
    return '$from → $to · Tribulasi $n lolos';
  }

  @override
  String get ruQiRate => 'Laju Qi';

  @override
  String get ruMaxQi => 'Qi Maks';

  @override
  String get ruMaxHp => 'HP Maks';

  @override
  String get ruTempering => 'Tempaan';

  @override
  String get ruExercise => 'Latihan';

  @override
  String get ruBath => 'Rendaman';

  @override
  String get ruTribRewards => 'Hadiah tribulasi:';

  @override
  String ruEssence(String n) {
    return 'Esensi Petir ×$n';
  }

  @override
  String ruJade(String n) {
    return 'Giok ×$n';
  }

  @override
  String get ruNewPaths => 'Jalan baru terbuka';

  @override
  String ruMemory(String n) {
    return 'Serpihan Memori $n';
  }

  @override
  String ruMemoryLabel(String n) {
    return 'Serpihan Memori $n, buka jurnal Kehidupan Lalu';
  }

  @override
  String get ruConsolidating => 'Memantapkan…';

  @override
  String ruNewPoolQi(String a, String b) {
    return 'Wadah baru $a / $b · Qi terisi dulu sebelum tumbuh lagi';
  }

  @override
  String ruNewPoolHp(String a, String b) {
    return 'Wadah baru $a / $b · HP terisi dulu sebelum tumbuh lagi';
  }

  @override
  String get ruContinue => 'Lanjut';

  @override
  String get qdSeal => '走火';

  @override
  String get iiSeal => '内伤';

  @override
  String get qdTitle => 'Penyimpangan Qi';

  @override
  String get iiTitle => 'Luka Dalam';

  @override
  String get qdSub => 'Qi-mu liar sebelum sempat menerobos.';

  @override
  String get iiSub => 'Tubuhmu runtuh sebelum sempat menerobos.';

  @override
  String get qdHadVsNeeded => 'Punya vs butuh';

  @override
  String qdHad(String v) {
    return 'punya $v';
  }

  @override
  String qdNow(String v) {
    return '· kini $v';
  }

  @override
  String qdNeeded(String v) {
    return 'butuh $v';
  }

  @override
  String qdStack(String n) {
    return 'Penyimpangan Qi · tumpukan $n';
  }

  @override
  String iiStack(String n) {
    return 'Luka Dalam · tumpukan $n';
  }

  @override
  String qdRate(String r) {
    return 'Laju Qi $r';
  }

  @override
  String qdAtk(String a) {
    return ' · ATK $a';
  }

  @override
  String iiRate(String r) {
    return 'Tempaan $r';
  }

  @override
  String iiDef(String d) {
    return ' · DEF $d';
  }

  @override
  String qdHeals(String time) {
    return 'Sembuh sendiri dalam $time · tumpukan tak terbatas';
  }

  @override
  String qdLeftLabel(String time) {
    return 'sisa $time';
  }

  @override
  String qdSafe(String max) {
    return '<j>Level dan Qi Maks-mu aman.</j> <m>Hanya Qi yang kau punya yang hilang. Qi Maks $max tetap tumbuh.</m>';
  }

  @override
  String iiSafe(String max) {
    return '<j>Lapis dan HP Maks-mu aman.</j> <m>Hanya HP yang kau punya yang hilang. HP Maks $max tetap tumbuh.</m>';
  }

  @override
  String qdNextTime(String pct, String action) {
    return 'Lain kali: isi hingga <b>penanda $pct</b> sebelum mengetuk $action. Peringatan akan memberitahumu.';
  }

  @override
  String get qdWaysOut => 'Tiga jalan keluar';

  @override
  String qdCureLabel(String n) {
    return 'Sembuhkan dengan Pil Pemulih Meridian, hapus semua tumpukan, dimiliki $n';
  }

  @override
  String get qdCure => 'Sembuhkan';

  @override
  String qdMeditateLabel(String wait) {
    return 'Meditasi untuk mengisi, sekitar $wait dengan laju berkurang';
  }

  @override
  String iiTrainLabel(String wait) {
    return 'Latihan untuk mengisi, sekitar $wait dengan laju berkurang';
  }

  @override
  String qdMeditateTag(String wait) {
    return 'Meditasi $wait';
  }

  @override
  String iiTrainTag(String wait) {
    return 'Latihan $wait';
  }

  @override
  String qdQiPillTag(String p) {
    return '+$p Qi';
  }

  @override
  String get rfSeal => '未成';

  @override
  String get rfTitle => 'Langit Menolak';

  @override
  String get rfSub => 'Belum kali ini. Fondasimu tak terluka.';

  @override
  String get rfHalfLost => 'Separuh biaya hilang';

  @override
  String rfLostQi(String v) {
    return '−$v Qi';
  }

  @override
  String rfQiCost(String qi, String cost) {
    return 'Qi $qi · biaya $cost';
  }

  @override
  String rfNeeds(String v) {
    return 'butuh $v untuk mencoba lagi';
  }

  @override
  String rfInsight(String n) {
    return '+1 Pencerahan → ×$n';
  }

  @override
  String rfInsightNext(String p) {
    return '<b>$p</b> di undian berikut · terpakai saat sukses';
  }

  @override
  String rfKept(String pill) {
    return 'Tanpa luka · $pill disimpan';
  }

  @override
  String get rfKeptNote => 'Pil gerbang disimpan.';

  @override
  String get rfKeptSpentNote =>
      'Pil gerbang disimpan; pil peluang terpakai oleh undian.';

  @override
  String rfNextRoll(String a, String b) {
    return 'Undian berikut <j>$a</j> <m>· $b dengan pil peluang baru</m>';
  }

  @override
  String get rfTryAgain => 'Coba lagi';

  @override
  String rfTryLabel(String need) {
    return 'Coba lagi: belum, butuh $need Qi';
  }

  @override
  String rfQiChip(String qi) {
    return 'Qi $qi';
  }

  @override
  String rfQiPillTag(String p) {
    return '+$p Qi Maks';
  }

  @override
  String get tribSeal => '天劫';

  @override
  String get tribTitle => 'Tribulasi Langit';

  @override
  String tribSub(String num, String name, String from, String into) {
    return '$num · $name · $from → $into';
  }

  @override
  String tribStrikesLabel(String n) {
    return '$n sambaran';
  }

  @override
  String get tribStrikes => 'sambaran';

  @override
  String tribHeroLabel(String name) {
    return '$name menanti di puncak';
  }

  @override
  String tribRealmBody(String realm, String body) {
    return '$realm · $body';
  }

  @override
  String get tribPending => 'Terobosan tertunda';

  @override
  String get tribAsksLabel => 'Rekomendasi dibanding stat-mu';

  @override
  String get tribAsks => 'Langit meminta';

  @override
  String get tribNeeded => 'Butuh';

  @override
  String get tribYours => 'Milikmu';

  @override
  String get tribMaxHp => 'HP Maks';

  @override
  String get tribResist => 'Tahan petir';

  @override
  String tribDamageOnly(String dmg) {
    return 'perkiraan total $dmg damage';
  }

  @override
  String tribResistLine(String parts, String dmg) {
    return 'Tahan: $parts · perkiraan total $dmg damage';
  }

  @override
  String get tribPoolsLabel => 'Pertarungan memakai wadahmu saat ini';

  @override
  String get tribNotFull => 'belum penuh';

  @override
  String get tribSpentGate => 'terpakai di gerbang';

  @override
  String tribSurvival(String rating, String pct) {
    return 'Peluang selamat dari HP <r>saat ini</r>. Latihan hingga penuh dan jadi <j>$rating · $pct</j>.';
  }

  @override
  String get tribSurvivalFull => 'Peluang selamat dari HP <j>penuh</j>.';

  @override
  String get tribReward => 'Hadiah';

  @override
  String tribRewardLine(String e, String j) {
    return 'Esensi ×$e · $j Giok';
  }

  @override
  String get tribFace => 'Hadapi Langit';

  @override
  String tribFaceSub(String hp, String rating) {
    return 'dengan $hp HP · $rating';
  }

  @override
  String tribRetryIn(String time) {
    return 'Coba lagi dalam $time · atau tonton iklan';
  }

  @override
  String get tribFaceLabel => 'Hadapi Langit: mulai tribulasi sekarang';

  @override
  String get tribPostponeLabel =>
      'Tunda dan isi: Rutinitas sekali ketuk, Latihan hingga penuh lalu Meditasi hingga penuh';

  @override
  String get tribPostpone => 'Tunda & isi';

  @override
  String get tribPostponeSub => 'Rutinitas: Latihan penuh → Meditasi penuh';

  @override
  String tribHealLabel(String n) {
    return 'Pakai Pil Penyembuh sekarang, dimiliki $n';
  }

  @override
  String tribLossRule(String min, String retry) {
    return 'Kalah: hanya Luka Dalam ($min mnt) · ranah tetap tertunda · coba lagi dalam $retry mnt / iklan';
  }

  @override
  String f22HeroLabel(String name, String n) {
    return '$name bertahan di sambaran $n';
  }

  @override
  String f22StrikeOf(String a, String n) {
    return 'Sambaran $a dari $n';
  }

  @override
  String get f22Strike => 'Sambaran';

  @override
  String f22Of(String n) {
    return 'dari $n';
  }

  @override
  String f22HudLabel(String name, String hp, String max, String qi) {
    return '$name, HP $hp dari $max, Qi $qi';
  }

  @override
  String f22Qi(String p) {
    return 'Qi $p';
  }

  @override
  String f22HealAuto(String p) {
    return 'Pil Penyembuh otomatis di $p';
  }

  @override
  String f22Won(String realm) {
    return 'Langit mengalah · $realm terbuka';
  }

  @override
  String get f22Survival => 'Peluang selamat';

  @override
  String get f22AtRisk => 'Berisiko';

  @override
  String get f22OnTrack => 'Aman';

  @override
  String f22Rest(String range, String dmg, String last) {
    return 'sambaran $range perk. <v>$dmg</v>$last';
  }

  @override
  String f22LastX(String m) {
    return ' (terakhir $m)';
  }

  @override
  String get f22Falls => 'HP jatuh ke 0 · sembuhkan sekarang';

  @override
  String f22Ends(String hp) {
    return 'Berakhir di ~$hp HP';
  }

  @override
  String f22HealFires(String p, String v) {
    return 'di bawah $p Pil Penyembuh aktif (+$v)';
  }

  @override
  String f22HealLabel(String n, String p) {
    return 'Pakai Pil Penyembuh sekarang, dimiliki $n, otomatis di $p HP';
  }

  @override
  String f22Footer(String ord, String realm) {
    return 'Bertahanlah dari sambaran $ord dan $realm terbuka · Langit mengadilimu seorang, pet menunggu di bawah';
  }

  @override
  String get f22Lost => 'Tumbang';

  @override
  String f22LostSub(String time) {
    return 'Luka Dalam · ranah tetap tertunda · coba lagi dalam $time';
  }

  @override
  String unDialogLabel(String name) {
    return '$name terbuka';
  }

  @override
  String get unSeal => '解锁';

  @override
  String unNew(String name) {
    return 'Baru: $name';
  }

  @override
  String unAt(String realm, String level) {
    return 'TERBUKA DI $realm $level';
  }

  @override
  String get unGoThere => 'Ke sana';

  @override
  String unAlso(String at) {
    return 'Juga terbuka di $at';
  }

  @override
  String get unDescRoutines =>
      'Rangkai Bertarung, Latihan, dan Meditasi menjadi loop yang terus berjalan saat kau pergi.';

  @override
  String get unDescCombat =>
      'Lawan monster di peta untuk Batu Roh, perlengkapan, dan bahan. Dua puluh kemenangan menuntaskan zona.';

  @override
  String get unDescPavilion =>
      'Toko pedang yang stoknya berganti tiap 6 jam. Belanjakan Batu Roh untuk pedang dan kitab.';

  @override
  String get unDescBody =>
      'Latih tubuhmu: HP tumbuh saat berlatih, dan tiap tahap mengeraskan DEF-mu.';

  @override
  String get unDescAlchemy =>
      'Racik pil dari herba: penyembuh, pemulih Qi, dan pil yang membantu terobosan.';

  @override
  String get unDescForging =>
      'Tingkatkan, buat, dan urai perlengkapan di tempaan.';

  @override
  String get unDescDungeon =>
      'Tuntaskan gelombang dan bos Gua Urat Roh untuk bijih, kristal, dan perlengkapan.';

  @override
  String get unDescRebirth =>
      'Belum. Lahir Ulang saat kemajuan melambat: mulai lagi dengan Karma untuk perk permanen.';

  @override
  String get unDescTribulations =>
      'Mulai Inti Emas, Langit menguji tiap terobosan dengan petir. HP, DEF, dan ketahanan menentukannya.';

  @override
  String get unFindRoutines =>
      'Temukan nanti di ubin ⟳ di samping Bertarung · Kultivasi · Latihan.';

  @override
  String get unFindCombat => 'Temukan nanti di ubin Bertarung dan Peta.';

  @override
  String get unFindShop => 'Temukan nanti di Toko.';

  @override
  String get unFindBody =>
      'Temukan nanti di ubin Latihan di samping Kultivasi.';

  @override
  String get unFindAlchemy => 'Temukan nanti di ikon Alkimia di kiri.';

  @override
  String get unFindForge => 'Temukan nanti di layar Perlengkapan.';

  @override
  String get unFindMap => 'Temukan nanti di Peta.';

  @override
  String get unFindRebirth => 'Temukan nanti di ikon Lahir Ulang di kanan.';

  @override
  String get unFindTribulations =>
      'Datang setelah undian sukses di gerbang ranah.';

  @override
  String get unDescWoodcutting =>
      'Tebang pohon roh untuk kayu: bahan bakar alkimia, resep Tempaan, dan herba langka.';

  @override
  String get unDescFishing =>
      'Pancing di perairan roh untuk ikan masakan dan mutiara langka untuk aksesori.';

  @override
  String get unDescCooking =>
      'Masak ikan dan biji-bijian menjadi hidangan penguat, dan pakan untuk pet-mu.';

  @override
  String get unFindWorkers => 'Temukan nanti di ikon Alkimia → Pekerja.';

  @override
  String get unPreset => 'Preset · Grind & Tumbuh';

  @override
  String unUntilHp(String p) {
    return 'hingga HP < $p';
  }

  @override
  String get unUntilFull => 'hingga HP penuh';

  @override
  String get unFor1h => 'selama 1 jam';

  @override
  String get unMeditate => 'Meditasi';

  @override
  String get unRepeats =>
      'Berulang · tak pernah menerobos atau memulai tribulasi';

  @override
  String get grToast => 'Tanah terbuka';

  @override
  String grToastSub(String name, String verb, String mult) {
    return '$name · $verb $mult';
  }

  @override
  String get grMeditate => 'Meditasi';

  @override
  String get grTrain => 'Latihan';

  @override
  String grDialogLabel(String name) {
    return '$name terbuka';
  }

  @override
  String get grMeditationSite => 'Tempat Meditasi';

  @override
  String get grTrainingGround => 'Lapangan Latihan';

  @override
  String grKindElement(String kind, String el) {
    return '$kind · $el';
  }

  @override
  String grKindFocus(String kind, String ex) {
    return '$kind · $ex';
  }

  @override
  String get grMinRealm => 'Ranah min';

  @override
  String get grUpkeep => 'Biaya rawat';

  @override
  String get grFree => 'Gratis';

  @override
  String grPerHour(String v) {
    return '$v/j';
  }

  @override
  String get grAffinity => 'Afinitas';

  @override
  String grAffinityValue(String el, String p) {
    return '$el $p';
  }

  @override
  String get grFocus => 'Fokus';

  @override
  String grFocusValue(String p) {
    return '$p XP';
  }

  @override
  String get grCompared => 'Dibanding tempatmu';

  @override
  String grRate(String v) {
    return '$v/dtk';
  }

  @override
  String grQiWhile(String a, String b) {
    return 'Qi saat meditasi · $a → $b';
  }

  @override
  String grHpWhile(String a, String b) {
    return 'Tempaan saat latihan · $a → $b';
  }

  @override
  String grHintNone(String method, String el, String p) {
    return 'Metodemu, <b>$method</b>, tak berelemen. Pelajari metode $el untuk $p lebih di sini.';
  }

  @override
  String grHintMatch(String method, String p) {
    return 'Metodemu, <b>$method</b>, cocok dengan tempat ini: $p termasuk.';
  }

  @override
  String grHintOther(String method, String mel, String el, String p) {
    return 'Metodemu, <b>$method</b> ($mel), tak cocok. Metode $el menambah $p di sini.';
  }

  @override
  String grHintFocus(String ex, String p) {
    return 'Latih <b>$ex</b> di sini untuk $p XP penguasaan.';
  }

  @override
  String get grUseNow => 'Pakai kini';

  @override
  String get grUseNowNote =>
      'Pakai kini membuka peta dengan filter Meditasi aktif.';

  @override
  String get grUseNowNoteTrain =>
      'Pakai kini membuka peta dengan filter Latihan aktif.';

  @override
  String toastBtDetail(String m) {
    return 'Terobosan · ATK $m';
  }

  @override
  String toastTemperDetail(String m) {
    return 'Terobosan · DEF $m';
  }

  @override
  String get toastAuto => 'Auto';

  @override
  String get tipBetterSite => 'Tempat lebih baik terbuka';

  @override
  String get tipBetterGround => 'Tanah lebih baik terbuka';

  @override
  String get tipSwitch => 'Ganti';

  @override
  String get tipBodyWeak => 'Tubuh tertinggal · latihan dulu';

  @override
  String get toastQuestDone => 'Misi selesai';

  @override
  String get toastClaim => 'Klaim';

  @override
  String toastUnlocked(String name) {
    return '$name terbuka';
  }

  @override
  String get toastHonourDone => 'Kehormatan diraih';

  @override
  String toastQuestLabel(String quest) {
    return '$quest selesai, ketuk untuk klaim';
  }

  @override
  String lfFurnaceToast(String name, String success) {
    return '$name · +$success% sukses';
  }

  @override
  String lfLockToast(String realm) {
    return 'Terbuka di $realm 1';
  }

  @override
  String lfAutoSalvageToast(String n, String max) {
    return 'Urai $n/$max manual';
  }

  @override
  String get lfLockedToast => 'Terkunci · tak diurai';

  @override
  String get lfStep4Toast => 'Perlu Rutinitas Disiplin';

  @override
  String get qsTitle => 'Misi';

  @override
  String qsResetsIn(String t) {
    return 'Reset dalam $t';
  }

  @override
  String get qsTabDaily => 'Harian';

  @override
  String get qsTabWeekly => 'Mingguan';

  @override
  String get qsTabPath => 'Jalan';

  @override
  String get qsTabHonours => 'Kehormatan';

  @override
  String get qsDailyMerit => 'Jasa Harian';

  @override
  String qsMeritDone(String n, String of) {
    return '$n / $of selesai';
  }

  @override
  String qsRerollFree(String n) {
    return 'Acak · $n gratis';
  }

  @override
  String get qsRerollAd => 'Acak · iklan';

  @override
  String get qsRerollNone => 'Tak ada acak';

  @override
  String get qsRerollPick => 'Ketuk › untuk acak';

  @override
  String get qsRerollCancel => 'Acak dimatikan';

  @override
  String get qsOpen => 'Buka!';

  @override
  String qsMerit5(String jade) {
    return '5/5 · +$jade Giok · +1 poin';
  }

  @override
  String get qsMerit3 => '3/5';

  @override
  String get qsOpenChest3 => 'Buka peti 3 misi';

  @override
  String get qsOpenChest5 => 'Buka peti 5 misi';

  @override
  String get qsWeeklyChest => 'Peti Mingguan';

  @override
  String qsWeeklyNext(String pts, String reward) {
    return 'Berikut di $pts poin: $reward · 1 poin per hari penuh';
  }

  @override
  String get qsWeeklyAll => 'Semua peti tercapai · 1 poin per hari penuh';

  @override
  String qsWeeklyReady(String pts) {
    return 'Peti $pts poin siap · ketuk untuk buka';
  }

  @override
  String qsChestTier(String pts) {
    return '$pts poin';
  }

  @override
  String qsPathLabel(String c, String i, String n) {
    return 'Jalan · Bab $c · $i/$n';
  }

  @override
  String get qsPathDone => 'Jalan · semua bab selesai';

  @override
  String get qsPathDoneLine => 'Jalan berlanjut melampaui Kehampaan';

  @override
  String qsChapter(String n, String name) {
    return 'Bab $n · $name';
  }

  @override
  String get qsChapterReward => 'Hadiah bab';

  @override
  String qsStepReward(String n) {
    return 'Tiap langkah: Giok ×$n';
  }

  @override
  String get qsClaimAll => 'Klaim semua';

  @override
  String get qsClaim => 'Klaim hadiah';

  @override
  String qsGoTo(String where) {
    return 'Pergi ke $where';
  }

  @override
  String qsLockedDaily(String at) {
    return 'Misi Harian terbuka di $at';
  }

  @override
  String qsLockedHonours(String at) {
    return 'Kehormatan terbuka di $at';
  }

  @override
  String get qsLockedNote => 'Yang kau raih sebelum itu tetap disimpan.';

  @override
  String get qsClaimed => 'Diklaim';

  @override
  String qsGot(String what) {
    return 'Diklaim: $what';
  }

  @override
  String qsDqQi3(String n) {
    return 'Terobos $n level Qi';
  }

  @override
  String qsDqTap(String n) {
    return 'Ketuk kultivatormu $n kali';
  }

  @override
  String qsDqKill(String n) {
    return 'Kalahkan $n monster';
  }

  @override
  String qsDqBoss(String n) {
    return 'Kalahkan bos peta mana pun $n kali';
  }

  @override
  String get qsDqOffline => 'Ambil hasil offline sekali';

  @override
  String qsDqMine(String n) {
    return 'Tambang $n bijih';
  }

  @override
  String qsDqPills(String n) {
    return 'Racik $n pil';
  }

  @override
  String qsDqBody(String n) {
    return 'Raih satu lapis tubuh atau $n penguasaan';
  }

  @override
  String get qsDqBath => 'Pakai Rendaman Obat';

  @override
  String qsDqEnhance(String n) {
    return 'Tingkatkan perlengkapan $n kali';
  }

  @override
  String qsDqSalvage(String n) {
    return 'Urai $n item';
  }

  @override
  String qsDqWood(String n) {
    return 'Tebang $n kayu';
  }

  @override
  String qsDqDungeon(String n) {
    return 'Masuk dungeon $n kali';
  }

  @override
  String qsDqFish(String n) {
    return 'Tangkap $n ikan';
  }

  @override
  String qsDqCook(String n) {
    return 'Masak $n hidangan';
  }

  @override
  String qsDqTower(String n) {
    return 'Daki $n lantai Menara Ujian';
  }

  @override
  String qsDqPet(String n) {
    return 'Beri makan pet-mu $n kali';
  }

  @override
  String qsDqField(String n) {
    return 'Panen $n petak Ladang Roh';
  }

  @override
  String get qsDqAttempt => 'Coba gerbang atau Tribulasi';

  @override
  String get qsDqSect => 'Sumbang ke Sekte sekali';

  @override
  String qsDqRestore(String n) {
    return 'Pakai $n pil pemulih';
  }

  @override
  String qpReach(String realm) {
    return 'Capai $realm';
  }

  @override
  String qpKillsOn(String n, String map) {
    return 'Kalahkan $n monster di $map';
  }

  @override
  String get qpEquipSword => 'Beli atau pakai pedang';

  @override
  String qpExercise(String exercise) {
    return 'Mulai $exercise';
  }

  @override
  String qpMine(String n, String ore) {
    return 'Tambang $n $ore';
  }

  @override
  String qpBoss(String boss) {
    return 'Kalahkan $boss';
  }

  @override
  String qpCraftFirst(String pill) {
    return 'Racik $pill pertamamu';
  }

  @override
  String qpCraft(String pill) {
    return 'Racik $pill';
  }

  @override
  String get qpForge => 'Tempa satu item';

  @override
  String qpDungeon(String dungeon) {
    return 'Tuntaskan $dungeon sekali';
  }

  @override
  String qpBody(String stage) {
    return 'Tuntaskan $stage';
  }

  @override
  String qpTrib(String n) {
    return 'Bertahan dari Tribulasi $n';
  }

  @override
  String qpSkill(String skill, String n) {
    return 'Capai $skill $n';
  }

  @override
  String qpTower(String n) {
    return 'Tuntaskan lantai $n Menara Ujian';
  }

  @override
  String get qpViewRebirth => 'Lihat layar Lahir Ulang';

  @override
  String get hnFromAch => 'DARI PENCAPAIAN';

  @override
  String hnQiTotal(String pct) {
    return '+$pct% Qi';
  }

  @override
  String hnAll(String n, String of) {
    return 'Semua · $n/$of';
  }

  @override
  String hnCatCount(String name, String n, String of) {
    return '$name $n/$of';
  }

  @override
  String get hnCatCultivation => 'Kultivasi';

  @override
  String get hnCatBody => 'Tubuh';

  @override
  String get hnCatRebirth => 'Lahir Ulang';

  @override
  String get hnCatCombat => 'Tempur';

  @override
  String get hnCatGear => 'Perlengkapan';

  @override
  String get hnCatSkills => 'Keahlian';

  @override
  String get hnCatCollection => 'Koleksi';

  @override
  String get hnCatSocial => 'Sosial';

  @override
  String get hnDone => 'Selesai!';

  @override
  String hnActive(String bonus) {
    return '$bonus aktif';
  }

  @override
  String get hnFooter =>
      'Bonus pencapaian permanen dan bertahan melewati Lahir Ulang. Semuanya bersama mencapai +300% Qi.';

  @override
  String hnClaimLabel(String bonus) {
    return 'Klaim: $bonus';
  }

  @override
  String get hnKindPermanent => 'PERMANEN';

  @override
  String get hnKindBreakthrough => 'TEROBOSAN';

  @override
  String get hnKindOnce => 'SEKALI';

  @override
  String get hnKindUnlock => 'BUKA';

  @override
  String get hnTitles => 'Gelar';

  @override
  String get hnTitleNone => 'Tanpa gelar';

  @override
  String get hnTitleOn => 'Dipakai';

  @override
  String hnTitleEarned(String title) {
    return 'Gelar baru: $title';
  }

  @override
  String hnAchDone(String name) {
    return 'Pencapaian: $name';
  }

  @override
  String get rkTitle => 'Peringkat';

  @override
  String get rkGlobal => 'Global';

  @override
  String get rkTabRealm => 'Ranah';

  @override
  String get rkTabPower => 'Kekuatan';

  @override
  String get rkTabTower => 'Menara Ujian';

  @override
  String rkSeason(String n) {
    return 'Musim $n';
  }

  @override
  String rkEndsIn(String time) {
    return '· berakhir $time';
  }

  @override
  String get rkThisWeek => 'Minggu ini';

  @override
  String rkResetsIn(String time) {
    return '· reset dalam $time';
  }

  @override
  String get rkAllTime => 'Sepanjang masa';

  @override
  String get rkAllTimeSub => '· ranah tertinggi';

  @override
  String get rkOfflineTag => '· offline';

  @override
  String rkRewards(String a, String b) {
    return '100 besar: bingkai gelar + <j>Giok ×$a</j> · 1.000 besar: <j>Giok ×$b</j>';
  }

  @override
  String get rkRewardsRealm => '100 besar: bingkai gelar';

  @override
  String get rkRewardsTower =>
      '10 besar: <j>Bingkai Tuan Menara</j> · 100 besar: gelar Tuan Menara';

  @override
  String get rkYou => 'KAU';

  @override
  String rkToday(String n) {
    return '▲$n hari ini';
  }

  @override
  String get rkNoTitle => 'Tanpa gelar';

  @override
  String get rkFooter =>
      'Peringkat hanya dari simpanan tervalidasi awan. Filter teman hadir bersama Sekte.';

  @override
  String get rkLoading => 'Membaca Peringkat Langit…';

  @override
  String get rkLoadingSub => 'Skormu ada di bawah.';

  @override
  String get rkOffline => 'Peringkat butuh koneksi';

  @override
  String get rkOfflineSub =>
      'Skormu ada di bawah. Papan dimuat saat kau online.';

  @override
  String get rkEmpty => 'Belum ada yang berperingkat';

  @override
  String get rkEmptySub => 'Simpanan awan berikutmu menaruhmu di papan ini.';

  @override
  String get rkEmptyTowerSub =>
      'Tuntaskan satu lantai minggu ini; simpanan awan berikutmu memberimu peringkat.';

  @override
  String get rkPending => 'Memeriksa progres terbarumu';

  @override
  String get rkNameHidden => 'Nama disembunyikan · ketuk ubah';

  @override
  String rkYouLabel(String rank, String score) {
    return 'Peringkatmu: $rank, $score. Ketuk untuk ubah namamu di peringkat.';
  }

  @override
  String get rkNameTitle => 'Namamu di peringkat';

  @override
  String get rkNameSub =>
      'Nama kultivatormu, tampil di tiap papan: 2 hingga 16 huruf (spasi, \' dan - boleh).';

  @override
  String get rkNameField => 'Nama';

  @override
  String get rkNameSave => 'Simpan';

  @override
  String get rkNameCancel => 'Batal';

  @override
  String get rkNameErrLength => 'Harap 2 hingga 16 huruf';

  @override
  String get rkNameErrChars => 'Hanya huruf, spasi, \' dan -';

  @override
  String get rkNameErrBlocked => 'Nama itu tak bisa ditampilkan di peringkat';

  @override
  String get rkNameErrOffline => 'Langit tak terjangkau. Coba lagi nanti.';

  @override
  String rkFloor(String n) {
    return 'L$n';
  }

  @override
  String rkRowLabel(String rank, String name, String score) {
    return 'Peringkat $rank: $name, $score';
  }

  @override
  String get mlTitle => 'Surat';

  @override
  String mlStatus(String u, String c) {
    return '$u belum dibaca · $c untuk diklaim';
  }

  @override
  String mlFrom(String who, String when) {
    return 'Dari $who · $when';
  }

  @override
  String mlAttachments(String n) {
    return 'Lampiran · $n';
  }

  @override
  String mlExpiresIn(String t) {
    return 'Kedaluwarsa $t';
  }

  @override
  String get mlVanish => 'Surat yang tak diklaim lenyap beserta hadiahnya.';

  @override
  String get mlClaim => 'Klaim';

  @override
  String mlClaimedAgo(String t) {
    return 'diklaim $t';
  }

  @override
  String mlPage(String i, String n) {
    return '— $i dari $n —';
  }

  @override
  String get mlEmpty => 'Tak ada surat';

  @override
  String get mlEmptySub =>
      'Hadiah dari para Tetua, sisa misi, dan hadiah event datang ke sini.';

  @override
  String mlDaysAgo(String n) {
    return '$n hari lalu';
  }

  @override
  String get mlDayAgo => '1 hari lalu';

  @override
  String mlHoursAgo(String n) {
    return '$n jam lalu';
  }

  @override
  String get mlJustNow => 'baru saja';

  @override
  String get mlUnread => 'Belum dibaca';

  @override
  String mlOpenLetter(String title) {
    return 'Buka surat: $title';
  }

  @override
  String get mlStones => 'Batu Roh';

  @override
  String mlJade(String n) {
    return 'Giok ×$n';
  }

  @override
  String mlInsight(String n) {
    return 'Pencerahan ×$n';
  }

  @override
  String get mlTemper => 'Ledakan Tempaan';

  @override
  String get mlEarthGear => 'Perlengkapan Bumi';

  @override
  String get mlHeavenGear => 'Perlengkapan Langit';

  @override
  String get mlSpiritSword => 'Pedang Roh';

  @override
  String get mlEarthTalisman => 'Jimat Bumi';

  @override
  String mlKarma(String n) {
    return 'Karma ×$n';
  }

  @override
  String qsRebirthUnclaimed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hadiah misi belum diklaim',
      one: '1 hadiah misi belum diklaim',
    );
    return '$_temp0';
  }

  @override
  String get tapToGatherQi => 'Ketuk untuk menghimpun Qi';

  @override
  String get tapToTrainFaster => 'Ketuk untuk berlatih lebih cepat';

  @override
  String get breakthrough => 'Terobosan';

  @override
  String get temperThrough => 'Terobosan';

  @override
  String toDestination(String target) {
    return '→ $target';
  }

  @override
  String zoneReset(String zone, int wins) {
    return 'Kalah · $zone kembali ke 0/$wins';
  }

  @override
  String get menu => 'Menu';

  @override
  String get buyJade => 'Beli Giok';

  @override
  String profileOpen(String name, String realm) {
    return '$name, $realm. Buka ikhtisar karakter';
  }

  @override
  String get railMap => 'Peta';

  @override
  String get railAlchemy => 'Alkimia';

  @override
  String get railGear => 'Perlengkapan';

  @override
  String get railPets => 'Pet';

  @override
  String get railMail => 'Surat';

  @override
  String get railStarter => 'Pemula';

  @override
  String get railQuests => 'Misi';

  @override
  String get railShop => 'Toko';

  @override
  String get railEvent => 'Event';

  @override
  String get railRebirth => 'Lahir Ulang';

  @override
  String get railRanks => 'Peringkat';

  @override
  String get tagBestValue => 'Paling Hemat!';

  @override
  String get tagFree => 'GRATIS';

  @override
  String realmShort(String realm, String level) {
    return '$realm $level';
  }

  @override
  String lockedUntil(String system, String when) {
    return '$system, terkunci hingga $when';
  }

  @override
  String get comingSoonBody => 'Ini dibuka di pembaruan mendatang.';

  @override
  String get nextGoal => 'Tujuan Berikut';

  @override
  String get goalGo => 'Ayo!';

  @override
  String goalDefeatBoss(String boss) {
    return 'Kalahkan\n$boss';
  }

  @override
  String goalClearZone(String zone, String map) {
    return 'Tuntaskan $zone\ndi $map';
  }

  @override
  String goalReachBattle(String target) {
    return 'Capai $target\nuntuk mulai bertarung';
  }

  @override
  String goalReachRealm(String realm) {
    return 'Capai\n$realm';
  }

  @override
  String goalReward(String n) {
    return '×$n';
  }

  @override
  String goalLabel(String goal, String progress) {
    return 'Tujuan berikut: $goal, $progress. Ayo';
  }

  @override
  String qiPerSecond(String rate) {
    return '+$rate Qi/dtk';
  }

  @override
  String poolOfMax(String max) {
    return '/ $max';
  }

  @override
  String qiGaugeLabel(String current, String max) {
    return 'Qi $current dari maks $max';
  }

  @override
  String hpGaugeLabel(String current, String max) {
    return 'HP $current dari maks $max';
  }

  @override
  String meditateGroundLabel(String ground, String rate, String mult) {
    return 'Tempat Meditasi: $ground, $rate Qi per detik, $mult. Buka peta dengan filter Meditasi';
  }

  @override
  String get breakthroughGlyph => '突破';

  @override
  String breakthroughLabel(String target) {
    return 'Terobosan ke $target';
  }

  @override
  String get auto => 'Auto';

  @override
  String get autoOff => 'Auto mati';

  @override
  String autoLabel(String state) {
    return 'Rutinitas: $state';
  }

  @override
  String get routineOn => 'berjalan';

  @override
  String get routineOff => 'mati';

  @override
  String get heroTapLabel => 'Kultivatormu. Ketuk untuk menghimpun Qi';

  @override
  String get tileBattle => 'Bertarung';

  @override
  String get tileCultivate => 'Kultivasi';

  @override
  String get tileTrain => 'Latihan';

  @override
  String zoneChip(String map, String zone) {
    return '$map Z$zone';
  }

  @override
  String bossChip(String map) {
    return 'Bos $map';
  }

  @override
  String tileBattleLabel(String where) {
    return 'Bertarung: $where';
  }

  @override
  String tileCultivateLabel(String ground, String mult) {
    return 'Kultivasi: $ground $mult';
  }

  @override
  String tileTrainLabel(String ground, String mult) {
    return 'Latihan: $ground $mult';
  }

  @override
  String get temperGlyph => '炼体';

  @override
  String temperLabel(String target) {
    return 'Terobosan ke $target';
  }

  @override
  String layerOfNine(String n) {
    return 'Lapis $n / 9';
  }

  @override
  String layerOfNineLabel(String n) {
    return 'Lapis $n dari 9';
  }

  @override
  String temperRate(String rate) {
    return '+$rate/dtk';
  }

  @override
  String temperRateLabel(String rate) {
    return 'Tempaan per detik, $rate. Ketuk untuk rincian sumber';
  }

  @override
  String stageTempered(String stage) {
    return '$stage, tertempa';
  }

  @override
  String stageCurrent(String stage) {
    return '$stage, tahap saat ini';
  }

  @override
  String stageNextLocked(String stage) {
    return '$stage, tahap berikut, terkunci';
  }

  @override
  String get mortalBody => 'Tubuh Fana';

  @override
  String masteryChip(String level) {
    return 'P$level';
  }

  @override
  String exerciseLabel(String name, String level) {
    return '$name, penguasaan $level';
  }

  @override
  String exerciseActiveLabel(String name, String level) {
    return '$name, aktif, penguasaan $level';
  }

  @override
  String get exerciseFocusSuffix => 'latihan fokus di sini: +50% XP penguasaan';

  @override
  String exerciseLocked(String name, String stage) {
    return '$name, terbuka di $stage';
  }

  @override
  String bathActiveChip(String mult, String min) {
    return '×$mult · ${min}m';
  }

  @override
  String bathActiveLabel(String name, String mult, String min) {
    return '$name aktif: ×$mult Tempaan, sisa $min menit';
  }

  @override
  String ownedChip(String n) {
    return '×$n';
  }

  @override
  String ownedLabel(String name, String n) {
    return '$name, dimiliki $n';
  }

  @override
  String bloodGateWarning(String name) {
    return '$name dibutuhkan untuk terobosan tahap berikutmu. Simpan untuk gerbang.';
  }

  @override
  String trainGroundLabel(String ground, String mult) {
    return 'Lapangan Latihan: $ground, $mult Tempaan. Buka peta dengan filter Latihan';
  }

  @override
  String get trainHeroTapLabel =>
      'Kultivatormu. Ketuk untuk berlatih lebih cepat';

  @override
  String injuriesLabel(String n) {
    return 'Luka ×$n. Ketuk untuk tiap tumpukan dan timernya';
  }

  @override
  String get chBack => 'Kembali';

  @override
  String get chClose => 'Tutup';

  @override
  String get chNavOverview => 'Ikhtisar';

  @override
  String get chNavEquipment => 'Perlengkapan';

  @override
  String get chNavTechniques => 'Teknik';

  @override
  String get chNavBag => 'Tas';

  @override
  String get chNavPets => 'Pet';

  @override
  String get chNavCosmetics => 'Kosmetik';

  @override
  String chComingLater(String system) {
    return '$system: segera hadir';
  }

  @override
  String get chEquipmentTitle => 'Perlengkapan';

  @override
  String get chCharacterTitle => 'Karakter';

  @override
  String get chTechniquesTitle => 'Teknik';

  @override
  String get chBagTitle => 'Tas';

  @override
  String get chPavilionTitle => 'Paviliun Pedang';

  @override
  String get chPowerWord => 'kekuatan';

  @override
  String chPowerLabel(String power) {
    return 'Kekuatan tempur $power';
  }

  @override
  String get chLoadoutMeditate => 'Meditasi';

  @override
  String get chLoadoutBattle => 'Bertarung';

  @override
  String get chLoadoutTribulation => 'Tribulasi';

  @override
  String chLoadoutActive(String name) {
    return 'Loadout $name, aktif';
  }

  @override
  String chLoadoutLocked(String name, String at) {
    return 'Loadout $name, terkunci hingga $at';
  }

  @override
  String chLoadoutLabel(String name) {
    return 'Loadout $name, ketuk untuk pakai, tekan lama untuk ganti nama atau timpa';
  }

  @override
  String chLoadoutWorn(String name) {
    return 'Loadout $name';
  }

  @override
  String chLoadoutNew(String name) {
    return 'Set $name · Auto-pakai mengisinya';
  }

  @override
  String chLoadoutSheetTitle(String name) {
    return 'Loadout $name';
  }

  @override
  String get chLoadoutName => 'Nama';

  @override
  String chLoadoutNameHint(String name) {
    return '$name';
  }

  @override
  String get chLoadoutWornNote =>
      'Dipakai kini: berisi apa pun yang kau pakai.';

  @override
  String chLoadoutHolds(String n, String prio) {
    return 'Berisi $n dari 7 · Prioritas $prio';
  }

  @override
  String get chLoadoutEmpty =>
      'Belum dipakai: ketukan pertama menyalin yang kau pakai.';

  @override
  String get chLoadoutOverwrite => 'Simpan yang kupakai di sini';

  @override
  String get chLoadoutSaved => 'Loadout disimpan';

  @override
  String get chLoadoutWear => 'Pakai set ini';

  @override
  String get chLoadoutAuto => 'Pikiran Siaga · pakai saat';

  @override
  String get chLoadoutAutoOff =>
      'Perk Karma Pikiran Siaga menukar set sesuai aktivitas.';

  @override
  String get chLoadoutDone => 'Selesai';

  @override
  String chLoadoutsLater(String at) {
    return 'Loadout terbuka di $at';
  }

  @override
  String get chDamageCaps => 'DAMAGE';

  @override
  String get chSlotEmpty => 'Kosong';

  @override
  String chSlotEmptyLabel(String slot) {
    return '$slot: kosong';
  }

  @override
  String chSwordSlotLabel(String name, String rarity, String enh, String mult) {
    return 'Pedang: $name, kelangkaan $rarity $enh, Damage $mult';
  }

  @override
  String chArmorSlotLabel(String slot, String name, String enh, String stats) {
    return '$slot: $name $enh, $stats';
  }

  @override
  String chArmorRobeLine(String hp, String def) {
    return '+$hp HP · +$def DEF';
  }

  @override
  String chArmorBracersLine(String atk, String crit) {
    return '+$atk ATK · +$crit Krit';
  }

  @override
  String chArmorBootsLine(String spd, String dodge) {
    return '+$spd SPD · +$dodge Elak';
  }

  @override
  String get chAccessories => 'Aksesori';

  @override
  String chAccessoryLabel(String slot, String meta, String stats) {
    return '$slot: $meta, $stats';
  }

  @override
  String get chAccessoryEmpty => 'Kosong · aksesori jatuh saat bertarung';

  @override
  String chPendantSlotOpens(String realm) {
    return 'Slot liontin: $realm 1';
  }

  @override
  String chStatsOf(String n, String max) {
    return '$n dari $max stat';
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
    return '$n stat';
  }

  @override
  String get chPrioritise => 'Prioritas';

  @override
  String get chPrioQi => 'Qi';

  @override
  String get chPrioBody => 'Tubuh';

  @override
  String get chPrioDamage => 'Damage';

  @override
  String get chPrioStones => 'Batu';

  @override
  String chPrioritiseLabel(String name) {
    return 'Prioritaskan $name saat auto-pakai';
  }

  @override
  String get chAutoEquipBest => 'Auto-pakai terbaik';

  @override
  String chAutoEquipLabel(String name) {
    return 'Auto-pakai perlengkapan terbaik untuk $name';
  }

  @override
  String chCompareLabel(String name) {
    return '$name: kartu item dan perbandingan';
  }

  @override
  String get chNewTag => 'BARU';

  @override
  String chDroppedJustNow(String src) {
    return '$src · baru saja';
  }

  @override
  String chReqOk(String realm) {
    return 'Butuh $realm · bisa dipakai';
  }

  @override
  String chReqBlocked(String realm) {
    return 'Butuh $realm · belum';
  }

  @override
  String chRolledStats(String rarity) {
    return 'Stat acak · posisi tiap stat dalam rentang $rarity';
  }

  @override
  String get chNoRolledStats => 'Hanya stat tetap';

  @override
  String get chComparedWithEquipped => 'Dibanding yang dipakai';

  @override
  String get chThisIsEquipped => 'Item ini sedang dipakai';

  @override
  String get chNothingEquipped => 'Tak ada yang dipakai';

  @override
  String chDeltaNew(String v) {
    return '$v baru';
  }

  @override
  String chDeltaLost(String v) {
    return '$v hilang';
  }

  @override
  String chVerdictLoadout(String group) {
    return 'Loadout $group:';
  }

  @override
  String chVerdictHp(String hp) {
    return '$hp HP Maks';
  }

  @override
  String chVerdictQiUp(String pct) {
    return 'Qi lebih cepat $pct';
  }

  @override
  String chVerdictQiDown(String pct) {
    return 'Qi lebih lambat $pct';
  }

  @override
  String chVerdictTemperUp(String pct) {
    return 'Tempaan lebih cepat $pct';
  }

  @override
  String chVerdictTemperDown(String pct) {
    return 'Tempaan lebih lambat $pct';
  }

  @override
  String chVerdictPower(String power) {
    return '$power kekuatan tempur';
  }

  @override
  String get chVerdictSame => 'tanpa perubahan';

  @override
  String chVerdictBetterFor(String acts) {
    return 'Lebih baik untuk $acts.';
  }

  @override
  String chVerdictWorseFor(String acts) {
    return 'Lebih buruk untuk $acts.';
  }

  @override
  String chVerdictMixed(String better, String worse) {
    return 'Lebih baik untuk $better, tidak untuk $worse.';
  }

  @override
  String get chActBattle => 'Bertarung';

  @override
  String get chActTrain => 'Latihan';

  @override
  String get chActMeditate => 'Meditasi';

  @override
  String get chListAnd => ' dan ';

  @override
  String get chListOr => ' atau ';

  @override
  String get chEquip => 'Pakai';

  @override
  String get chUnequip => 'Lepas';

  @override
  String get chEnhanceOne => 'Tingkatkan +1';

  @override
  String chEnhanceLabel(String stones) {
    return 'Tingkatkan +1 seharga $stones Batu Roh';
  }

  @override
  String chEnhanceSuccess(String level) {
    return 'Naik ke +$level';
  }

  @override
  String chEnhanceFail(String level) {
    return 'Pukulan gagal · +$level';
  }

  @override
  String get chEnhanceShort => 'Batu tak cukup';

  @override
  String get chSalvage => 'Urai';

  @override
  String chSalvageLabel(String stones) {
    return 'Urai untuk $stones Batu Roh';
  }

  @override
  String chSalvageRefining(String n) {
    return '· $n Pemurni';
  }

  @override
  String get chSalvageEquipped => 'Lepas dulu';

  @override
  String get chSalvageLocked => 'Item terkunci tak pernah diurai';

  @override
  String get chLockItemLabel =>
      'Kunci item ini (item terkunci tak pernah diurai)';

  @override
  String get chReforgeLabel => 'Tempa ulang satu stat (Tempa Ulang I)';

  @override
  String get chReforgeAtForge => 'Tempa ulang di Tempaan';

  @override
  String get chCombatPower => 'Kekuatan Tempur';

  @override
  String get chTitleCaps => 'Gelar';

  @override
  String get chNoTitle => 'Belum ada gelar';

  @override
  String chTitleRowLabel(String title) {
    return 'Gelar: $title. Ganti gelar';
  }

  @override
  String get chTitlesLater => 'Gelar didapat dari tribulasi dan pencapaian';

  @override
  String get chStatsTitle => 'Stat';

  @override
  String get chMultipliersTitle => 'Pengali';

  @override
  String get chStatHp => 'HP';

  @override
  String get chStatQi => 'Qi';

  @override
  String get chStatAtk => 'ATK';

  @override
  String get chStatDef => 'DEF';

  @override
  String get chStatSpd => 'SPD';

  @override
  String get chStatCrit => 'Krit';

  @override
  String get chStatDodge => 'Elak';

  @override
  String get chStatCritDmg => 'Dmg Krit';

  @override
  String get chElementWord => 'Elemen';

  @override
  String chBeatsElement(String element) {
    return 'Unggul atas $element';
  }

  @override
  String get chMultQi => 'Laju Qi';

  @override
  String get chMultTemper => 'Tempaan';

  @override
  String get chMultDamage => 'Damage';

  @override
  String get chMultStones => 'Batu Roh';

  @override
  String get chMultLife => 'Keahlian hidup';

  @override
  String chSrcMethod(String pct) {
    return 'Metode +$pct';
  }

  @override
  String chSrcSchool(String pct) {
    return 'Aliran +$pct';
  }

  @override
  String chSrcSchoolPartial(String n, String of, String element) {
    return 'Aliran: $n dari $of $element';
  }

  @override
  String chSrcTitle(String pct) {
    return 'Gelar +$pct';
  }

  @override
  String chSrcInjury(String mult) {
    return 'Luka $mult';
  }

  @override
  String chSrcRebirth(String mult) {
    return 'Lahir Ulang $mult';
  }

  @override
  String get chSrcNone => 'Tanpa bonus';

  @override
  String get chSrcNoPendantStones => 'Tak ada stat Batu Roh Liontin';

  @override
  String get chSrcNoPendantLife => 'Tak ada stat keahlian hidup Liontin';

  @override
  String get chNoInjuries => 'Tanpa luka · semua pengali penuh';

  @override
  String chInjuriesLine(String n) {
    return 'Luka ×$n · baris yang melemah tampil merah';
  }

  @override
  String chComprehensionLabel(String n) {
    return 'Pemahaman $n';
  }

  @override
  String chFragmentsLabel(String n, String per) {
    return 'Serpihan Kitab $n dari $per: $per menjadi satu kitab';
  }

  @override
  String chFragmentsNeed(String per) {
    return 'Perlu $per Serpihan Kitab';
  }

  @override
  String chManualCombined(String name) {
    return 'Kitab baru: $name';
  }

  @override
  String get chMethodCaps => 'Metode kultivasi';

  @override
  String chMethodCardLabel(
    String name,
    String element,
    String tier,
    String level,
  ) {
    return 'Metode kultivasi: $name, $element, tier $tier, level Pemahaman $level. Ganti metode';
  }

  @override
  String chQiBonusChip(String pct) {
    return '+$pct Qi';
  }

  @override
  String chLevelShort(String level) {
    return 'Lv $level';
  }

  @override
  String chToNextLevel(String have, String need, String next) {
    return '$have/$need ke Lv $next';
  }

  @override
  String get chMaxLevel => 'Level maks';

  @override
  String chMethodSlot2(String at) {
    return 'Slot 2 · $at';
  }

  @override
  String get chArtSlotsLabel => 'Slot seni tempur, dirapal sesuai urutan';

  @override
  String chArtSlotLabel(
    String n,
    String name,
    String element,
    String level,
    String cost,
    String cd,
  ) {
    return 'Slot $n: $name, $element, level $level, $cost Qi, cooldown $cd detik. Tekan lama untuk ganti mode';
  }

  @override
  String chArtSlotEmpty(String n) {
    return 'Slot $n: kosong. Pilih seni, lalu ketuk di sini';
  }

  @override
  String chArtSlotLocked(String n, String at) {
    return 'Slot $n terbuka di $at';
  }

  @override
  String chSlotN(String n) {
    return 'Slot $n';
  }

  @override
  String get chSlotEmptyHint => 'Ketuk isi';

  @override
  String chReachAt(String at) {
    return '$at';
  }

  @override
  String chSecondsShort(String s) {
    return '$s dtk';
  }

  @override
  String get chModeBoss => 'Simpan untuk Bos';

  @override
  String get chModeOff => 'Mati';

  @override
  String chSchoolOf(String element) {
    return 'Aliran $element';
  }

  @override
  String chNOfM(String n, String m) {
    return '$n dari $m';
  }

  @override
  String chSchoolEquipOnly(String element) {
    return ': pakai hanya seni $element untuk ';
  }

  @override
  String chSchoolBonusText(String pct) {
    return '+$pct damage dan Qi';
  }

  @override
  String get chSchoolNone => 'Pakai metode berelemen untuk memulai aliran';

  @override
  String chShowElement(String element) {
    return 'Tampilkan $element';
  }

  @override
  String get chShowAll => 'Tampilkan semua';

  @override
  String get chTabArts => 'Seni';

  @override
  String get chTabMethods => 'Metode';

  @override
  String chLearnedOf(String n, String total) {
    return '$n dari $total dipelajari';
  }

  @override
  String get chLibraryLabel => 'Pustaka kitab';

  @override
  String get chEquippedShort => 'P';

  @override
  String chTileLabel(String name, String level) {
    return '$name, Lv $level';
  }

  @override
  String chTileLocked(String name, String source) {
    return '$name, terkunci: $source';
  }

  @override
  String chSelectedLabel(String name) {
    return 'Terpilih: $name';
  }

  @override
  String chLevelCd(String level, String pct) {
    return 'Lv $level · −$pct CD';
  }

  @override
  String chQiCostChip(String pct, String qi) {
    return '$pct · $qi Qi';
  }

  @override
  String chCooldownChip(String s) {
    return 'CD $s dtk';
  }

  @override
  String chLevelCost(String level, String comp) {
    return 'Lv $level · $comp';
  }

  @override
  String chLevelUpLabel(String level, String comp, String stones) {
    return 'Naik ke level $level seharga $comp Pemahaman dan $stones Batu Roh';
  }

  @override
  String chNeedComprehension(String n) {
    return 'Perlu $n Pemahaman lagi';
  }

  @override
  String chNeedStones(String n) {
    return 'Perlu $n Batu Roh lagi';
  }

  @override
  String chNeedJade(String n) {
    return 'Perlu $n Giok lagi';
  }

  @override
  String get chMethodEquipped => 'Dipakai';

  @override
  String get chEquipMethod => 'Pakai';

  @override
  String chBagSlotsLabel(String used, String cap) {
    return 'Tas $used dari $cap slot. Ketuk untuk beli slot';
  }

  @override
  String chSlotsOf(String cap) {
    return '$cap slot';
  }

  @override
  String chSortLabel(String by) {
    return 'Urut: $by';
  }

  @override
  String chSortedBy(String by) {
    return 'Diurutkan menurut $by';
  }

  @override
  String get chSortNewest => 'terbaru';

  @override
  String get chSortRarity => 'kelangkaan';

  @override
  String get chSortSlot => 'slot';

  @override
  String get chTabGear => 'Perlengkapan';

  @override
  String get chTabMaterials => 'Bahan';

  @override
  String get chTabPills => 'Pil';

  @override
  String get chTabEggs => 'Telur';

  @override
  String chGridLabel(String n) {
    return '$n item';
  }

  @override
  String chEggsEmpty(String at) {
    return 'Belum ada telur. Telur binatang roh menetas dengan Pet mulai $at.';
  }

  @override
  String get chBagEmpty =>
      'Kosong. Perlengkapan dan bahan jatuh saat Bertarung.';

  @override
  String get chEmptySlot => 'Slot kosong';

  @override
  String chCellLabel(String name, String enh, String equipped, String locked) {
    return '$name$enh$equipped$locked';
  }

  @override
  String get chEquippedWord => ', dipakai';

  @override
  String get chLockedWord => 'Terkunci';

  @override
  String get chAutoSalvage => 'Urai otomatis';

  @override
  String chAutoSalvageLabel(String state) {
    return 'Aturan urai otomatis, $state. Ketuk untuk ganti';
  }

  @override
  String chAutoSalvageRule(String rarity, String tiers) {
    return '$rarity ke bawah · $tiers · simpan item set dan terkunci';
  }

  @override
  String chAutoSalvageLockedLine(String left, String done, String need) {
    return 'Urai $left lagi secara manual untuk membuka ($done/$need)';
  }

  @override
  String get chTiersAll => 'semua tier';

  @override
  String get chTiersNone => 'di bawah tier-mu';

  @override
  String get chOn => 'Aktif';

  @override
  String get chOff => 'Mati';

  @override
  String get chVsEquipped => 'vs dipakai';

  @override
  String get chEquippedNote => 'dipakai';

  @override
  String get chDetails => 'Detail';

  @override
  String get chMaterialHint =>
      'Dipakai untuk membuat, meningkatkan, dan terobosan.';

  @override
  String get chUseItem => 'Pakai';

  @override
  String get chCannotUseNow => 'Tak ada yang perlu dipulihkan';

  @override
  String get chBagExpandTitle => 'Perluas tas';

  @override
  String chBagExpandBody(String n, String cap) {
    return '+$n slot perlengkapan (total $cap).';
  }

  @override
  String get chBagFullyExpanded =>
      'Tasmu sudah maksimal. Tas bertambah 10 tiap ranah besar.';

  @override
  String chBagExpandAction(String n) {
    return '+$n slot';
  }

  @override
  String chBagExpandBuy(String price) {
    return 'Beli 10 slot tas seharga $price Giok';
  }

  @override
  String chPavilionLocked(String at) {
    return 'Paviliun Pedang terbuka di $at.';
  }

  @override
  String get chPavilionInfo =>
      'Pedang Kembar, Pedang Terbang, dan bilah legendaris tak bisa dibeli: kalahkan bos dan tuntaskan dungeon untuk menemukannya. Stok berganti tiap 6 jam.';

  @override
  String get chNoSwordEquipped => 'Tak ada pedang dipakai';

  @override
  String get chPricesOnly => 'Selisih dibanding tangan kosong';

  @override
  String chEquippedSword(String name) {
    return 'Dipakai · $name';
  }

  @override
  String chBaselineLine(String rarity, String mult) {
    return '$rarity · $mult Damage · selisih di bawah dibanding ini';
  }

  @override
  String get chAlwaysInStock => 'Selalu tersedia';

  @override
  String get chRotatingStock => 'Stok bergilir';

  @override
  String chRotatingLocked(String at) {
    return 'Stok bergilir terbuka di $at.';
  }

  @override
  String get chNewStockIn => 'Stok baru dalam';

  @override
  String chHoursMinutes(String h, String m) {
    return '${h}j ${m}m';
  }

  @override
  String chRefreshPrice(String jade) {
    return 'Segarkan · $jade';
  }

  @override
  String chRefreshesLeft(String left, String per) {
    return '$left/$per hari ini';
  }

  @override
  String chRefreshLabel(String jade, String left, String per) {
    return 'Segarkan kini seharga $jade Giok, sisa $left dari $per hari ini';
  }

  @override
  String get chRefreshNoneLeft => 'Tak ada sisa segarkan hari ini';

  @override
  String chDamageMult(String mult) {
    return '$mult Damage';
  }

  @override
  String chTraitLine(String type, String trait) {
    return '$type: $trait';
  }

  @override
  String chShortLine(String short, String where) {
    return 'kurang $short · $where ›';
  }

  @override
  String chFarmAt(String where) {
    return 'Farming di $where';
  }

  @override
  String get chBossWord => 'Bos';

  @override
  String get chCompare => 'Banding';

  @override
  String chCompareWith(String name) {
    return 'Bandingkan $name dengan pedangmu';
  }

  @override
  String get chSoldOut => 'Terjual';

  @override
  String chBuyFor(String price) {
    return 'Beli seharga $price Batu Roh';
  }

  @override
  String chStonesShort(String short) {
    return 'Kurang $short Batu Roh';
  }

  @override
  String get chBagFullBuy => 'Tasmu penuh';

  @override
  String chBoughtItem(String name) {
    return 'Membeli $name';
  }

  @override
  String get chSwitchSwordType => 'Ganti jenis pedang';

  @override
  String chStatShort(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'hp': 'HP',
      'hpPct': 'HP',
      'temperMult': 'Tempa',
      'temperPct': 'Tempa',
      'qiMult': 'Qi',
      'maxQiPct': 'Qi Maks',
      'def': 'DEF',
      'defPct': 'DEF',
      'atk': 'ATK',
      'atkPct': 'ATK',
      'spd': 'SPD',
      'crit': 'Krit',
      'critPct': 'Krit',
      'critDmg': 'Dmg Krit',
      'critDmgPct': 'Dmg Krit',
      'dodge': 'Elak',
      'dodgePct': 'Elak',
      'dmg': 'Dmg',
      'dmgMult': 'Dmg',
      'stonesMult': 'Batu',
      'healPct': 'Pulih',
      'btChance': 'Trbs',
      'lifeMult': 'Hidup',
      'dropRarity': 'Drop',
      'artCostPct': 'Qi Seni',
      'injuryPct': 'Luka',
      'piercePct': 'Tembus',
      'elemPct': 'Elemen',
      'other': 'Stat',
    });
    return '$_temp0';
  }

  @override
  String get chLockedSuffix => ', terkunci';

  @override
  String get bvLoot => 'Jarahan';

  @override
  String bvKills(String n, String zone) {
    return '$n kill · Zona $zone';
  }

  @override
  String bvKillsDungeon(String n) {
    return '$n kill';
  }

  @override
  String get bvPerMin => '/mnt';

  @override
  String get bvPerHour => '/j';

  @override
  String get bvRetreat => 'Mundur';

  @override
  String bvKpmLabel(String v) {
    return '$v kill per menit di zona ini';
  }

  @override
  String bvSphLabel(String v) {
    return '$v Batu Roh per jam';
  }

  @override
  String bvDphLabel(String v) {
    return '$v drop per jam';
  }

  @override
  String bvRetreatLabel(String eta) {
    return 'Mundur dalam $eta: perkiraan waktu hingga titik mundurmu';
  }

  @override
  String bvTimeLeftLabel(String t) {
    return 'sisa $t di penjelajahan ini';
  }

  @override
  String get bvSettingsLabel =>
      'Pengaturan tempur: titik mundur, titik lanjut, batas Qi';

  @override
  String bvMapPillLabel(String map) {
    return '$map: buka peta tahap';
  }

  @override
  String bvRailZone(String zone, String name, String wins, String max) {
    return 'Zona $zone $name, $wins dari $max kemenangan';
  }

  @override
  String bvRailCleared(String list) {
    return 'Zona $list tuntas';
  }

  @override
  String get bvBossLocked => 'bos terkunci';

  @override
  String get bvBossOpen => 'bos terbuka';

  @override
  String get bvBossBeaten => 'bos dikalahkan';

  @override
  String get bvBossAwaits => 'Bos menanti';

  @override
  String bvMapCleared(String map) {
    return '$map tuntas';
  }

  @override
  String bvWaveOf(String wave, String max) {
    return 'Gelombang $wave/$max';
  }

  @override
  String get bvWaveBoss => 'Gelombang bos';

  @override
  String get bvBossTag => 'BOS';

  @override
  String get bvChallenge => 'Tantang';

  @override
  String get bvFighting => 'Bertarung';

  @override
  String bvBossBtnLocked(String boss) {
    return '$boss: tuntaskan Zona 3 dulu';
  }

  @override
  String bvBossBtnReady(String boss) {
    return 'Tantang $boss';
  }

  @override
  String bvBossBtnFighting(String boss) {
    return 'Melawan $boss';
  }

  @override
  String bvBossBtnCooling(String boss, String time) {
    return '$boss kembali dalam $time';
  }

  @override
  String bvArtReady(String name, String cost) {
    return '$name, siap, biaya $cost Qi Maks';
  }

  @override
  String bvArtCooling(String name, String secs, String cost) {
    return '$name, cooldown, $secs dtk, biaya $cost Qi Maks';
  }

  @override
  String bvArtNoQi(String name, String cost) {
    return '$name, Qi tak cukup, biaya $cost Qi Maks';
  }

  @override
  String bvArtSlotLocked(String slot, String realm) {
    return 'Slot seni tempur $slot, terbuka di $realm';
  }

  @override
  String get bvArtEmpty => 'Kosong';

  @override
  String bvArtEmptyLabel(String slot) {
    return 'Slot seni tempur $slot, kosong';
  }

  @override
  String get bvMiss => 'Luput';

  @override
  String get bvDodge => 'Elak';

  @override
  String get bvSubmerges => 'Menyelam…';

  @override
  String get bvEmerges => 'Muncul · Beku!';

  @override
  String get bvPhase2 => 'Fase 2';

  @override
  String get bvShieldBroken => 'Perisai pecah!';

  @override
  String get bvInterrupted => 'Terhenti!';

  @override
  String get bvEnraged => 'Mengamuk!';

  @override
  String bvBossSkill(String skill, String status) {
    return '$skill · $status';
  }

  @override
  String bvChannel(String skill) {
    return '$skill…';
  }

  @override
  String get bvAbsoluteZero => 'Nol Mutlak';

  @override
  String bvChannelLeft(String skill, String secs) {
    return '$skill ${secs}dtk';
  }

  @override
  String get bvAdds => 'Bantuan';

  @override
  String bvWave(String wave) {
    return 'Gelombang $wave';
  }

  @override
  String get bvElite => 'Elit!';

  @override
  String get bvMiniBoss => 'Elit!';

  @override
  String get bvDungeonBoss => 'Bos!';

  @override
  String get bvStSlow => 'Lambat';

  @override
  String get bvStStun => 'Pingsan';

  @override
  String get bvStFreeze => 'Beku';

  @override
  String get bvStArmorBreak => 'Zirah Pecah';

  @override
  String get bvStPoison => 'Racun';

  @override
  String get bvStBurn => 'Bakar';

  @override
  String get bvStBleed => 'Pendarahan';

  @override
  String get bvStShield => 'Perisai';

  @override
  String get bvStGuard => 'Jaga';

  @override
  String get bvStRoot => 'Terjerat';

  @override
  String get bvStEnrage => 'Mengamuk';

  @override
  String get bvStRooted => 'Terjerat';

  @override
  String get bvStFrozen => 'Membeku';

  @override
  String get bvStStunned => 'Pingsan';

  @override
  String get bvSettingsTitle => 'Pengaturan tempur';

  @override
  String bvSettingsSub(String map) {
    return '$map · berlaku di semua peta';
  }

  @override
  String get bvClose => 'Tutup';

  @override
  String get bvRetreatPoint => 'Titik mundur';

  @override
  String get bvRetreatHint =>
      'Titik mundur: % HP saat kultivatormu berhenti bertarung agar tak mati.';

  @override
  String get bvResumePoint => 'Titik lanjut';

  @override
  String get bvResumeHint =>
      'Titik lanjut: dengan Rutinitas, kultivatormu Latihan hingga HP ini sebelum bertarung lagi.';

  @override
  String get bvQiFloor => 'Batas Qi';

  @override
  String get bvQiFloorHint =>
      'Seni tempur berhenti di bawah Qi ini. Atur 100% agar tak pernah memakai Qi saat bertarung.';

  @override
  String get bvHealPill => 'Pil Penyembuh otomatis';

  @override
  String get bvLabyrinthPaths => 'Jalur labirin';

  @override
  String get bvPathsAuto => 'Pilih otomatis';

  @override
  String get bvPathsChoose => 'Pilih sendiri';

  @override
  String bvHealPillRestores(String pct) {
    return 'Pulihkan $pct% HP Maks.';
  }

  @override
  String bvInPouch(String n) {
    return '$n di kantungmu';
  }

  @override
  String get bvRefillAlchemy => 'isi ulang di tungku Alkimia.';

  @override
  String bvPctHp(String pct) {
    return '$pct HP';
  }

  @override
  String bvPctQi(String pct) {
    return '$pct Qi';
  }

  @override
  String bvBelowHp(String pct) {
    return 'di bawah $pct HP';
  }

  @override
  String get bvHealerNone => 'Pet penyembuh: belum ada';

  @override
  String get bvHealerHint =>
      'Pet terbuka di Jiwa Baru Lahir 1. Pet penyembuh menampilkan \"Pet memulihkan ~X HP/mnt\" di sini dan menunda mundurmu.';

  @override
  String bvSettingsEstimate(String eta, String kpm) {
    return 'Mundur dalam $eta · $kpm kill/mnt dengan pengaturan ini';
  }

  @override
  String get mpBack => 'Kembali';

  @override
  String get mpPlane => 'Alam';

  @override
  String get mpMortalPlane => 'Alam Fana';

  @override
  String get mpImmortal => 'Abadi';

  @override
  String get mpImmortalLocked => 'Alam Abadi, terkunci';

  @override
  String mpMoreRegions(String n) {
    return '$n wilayah lagi di balik awan';
  }

  @override
  String mpYouAreHere(String band) {
    return '$band · kau di sini';
  }

  @override
  String mpReach(String realm) {
    return 'Capai $realm';
  }

  @override
  String mpRegionHere(String name, String realm) {
    return '$name, $realm, kau di sini';
  }

  @override
  String mpRegionCleared(String name, String realm) {
    return '$name, $realm, tuntas';
  }

  @override
  String mpRegionOpen(String name, String realm) {
    return '$name, $realm';
  }

  @override
  String mpRegionLocked(String name, String realm, String reach) {
    return '$name, $realm, terkunci: $reach';
  }

  @override
  String get mpBackToPlane => 'Kembali ke Alam Fana';

  @override
  String get mpAbout => 'Tentang wilayah ini';

  @override
  String get mpShow => 'Tampilkan';

  @override
  String get mpFilterAll => 'Semua';

  @override
  String get mpFilterBattle => 'Bertarung';

  @override
  String get mpFilterMeditate => 'Meditasi';

  @override
  String get mpFilterTrain => 'Latihan';

  @override
  String mpMapsCount(String n) {
    return '$n peta';
  }

  @override
  String get mpCave => 'Gua';

  @override
  String get mpTomb => 'Makam';

  @override
  String get mpValley => 'Lembah';

  @override
  String get mpGarden => 'Taman';

  @override
  String get mpLabyrinth => 'Labirin';

  @override
  String get mpTower => 'Menara';

  @override
  String mpSitesHere(String n) {
    return 'Tempat meditasi · $n di sini';
  }

  @override
  String mpGroundsHere(String n) {
    return 'Lapangan latihan · $n di sini';
  }

  @override
  String mpBest(String name, String mult, String region) {
    return 'Terbaikmu: $name $mult · $region';
  }

  @override
  String mpBestNoRegion(String name, String mult) {
    return 'Terbaikmu: $name $mult';
  }

  @override
  String mpBestSiteLabel(String name, String mult, String region) {
    return 'Tempat Meditasi terbaikmu: $name, $mult, di $region';
  }

  @override
  String mpBestGroundLabel(String name, String mult, String region) {
    return 'Lapangan Latihan terbaikmu: $name, $mult, di $region';
  }

  @override
  String mpZoneProgress(String zone, String wins, String max) {
    return 'Zona $zone · $wins/$max';
  }

  @override
  String get mpBossDefeated => 'Bos dikalahkan';

  @override
  String mpDungeonEntries(String n, String max) {
    return 'Dungeon · $n/$max masuk';
  }

  @override
  String mpTowerFloor(String n) {
    return 'Lantai $n';
  }

  @override
  String get mpComingSoon => 'Segera hadir';

  @override
  String mpComingSoonLabel(String name) {
    return '$name, segera hadir';
  }

  @override
  String mpIsland(String name, String elem, String range, String zone) {
    return '$name, $elem, $range, zona $zone';
  }

  @override
  String mpIslandLocked(String name, String elem, String range, String lock) {
    return '$name, $elem, $range, terkunci: $lock';
  }

  @override
  String mpDungeonLabel(String name, String n, String max) {
    return '$name, dungeon, $n dari $max masuk hari ini';
  }

  @override
  String get mpSite => 'Tempat Meditasi';

  @override
  String get mpGround => 'Lapangan Latihan';

  @override
  String mpSiteKind(String elem) {
    return 'Tempat Meditasi · $elem';
  }

  @override
  String mpGroundPin(String name, String kind, String mult) {
    return '$name, $kind $mult';
  }

  @override
  String mpGroundPinSealed(String name, String kind, String mult, String lock) {
    return '$name, $kind $mult, tersegel: $lock';
  }

  @override
  String mpRequires(String realm) {
    return 'Butuh $realm';
  }

  @override
  String mpZoneLine(String zone, String name, String wins, String max) {
    return 'Zona $zone · $name · $wins/$max menang';
  }

  @override
  String get mpBoss => 'Bos';

  @override
  String get mpDefeatUnlocks => 'Kalahkan untuk buka';

  @override
  String get mpAnd => 'dan';

  @override
  String get mpUnlocked => 'Negeri dan tanah berikut terbuka';

  @override
  String get mpEnter => 'Masuk';

  @override
  String mpEnterLabel(String map) {
    return 'Masuk $map';
  }

  @override
  String mpKpm(String kpm) {
    return '~$kpm kill/mnt';
  }

  @override
  String mpPreviewLabel(String map) {
    return 'Pratinjau $map';
  }

  @override
  String mpSealedDefeat(String boss, String map) {
    return 'Tersegel · kalahkan $boss di $map';
  }

  @override
  String get mpUnlockedBy => 'Dibuka oleh';

  @override
  String get mpMinRealm => 'Ranah min';

  @override
  String get mpUpkeep => 'Biaya rawat';

  @override
  String mpYou(String realm) {
    return '· kau $realm';
  }

  @override
  String get mpFree => 'Gratis';

  @override
  String mpUpkeepPerHour(String stones) {
    return '$stones batu/j';
  }

  @override
  String get mpBase => 'Dasar';

  @override
  String mpElemMatch(String elem) {
    return 'Cocok $elem';
  }

  @override
  String get mpFocus => 'Fokus';

  @override
  String get mpEffective => 'Efektif';

  @override
  String mpOverBest(String name, String mult) {
    return 'di atas terbaikmu, $name ($mult)';
  }

  @override
  String mpUnderBest(String name, String mult) {
    return 'di bawah terbaikmu, $name ($mult)';
  }

  @override
  String get mpYourBestSite => 'Tempat Meditasi terbaikmu';

  @override
  String get mpYourBestGround => 'Lapangan Latihan terbaikmu';

  @override
  String get mpMeditateHere => 'Meditasi di sini';

  @override
  String get mpTrainHere => 'Latihan di sini';

  @override
  String get mpMeditatingHere => 'Bermeditasi di sini';

  @override
  String get mpTrainingHere => 'Berlatih di sini';

  @override
  String mpGoTo(String map) {
    return 'Pergi ke $map';
  }

  @override
  String mpBackTo(String region) {
    return 'Kembali ke $region';
  }

  @override
  String mpLiesBeyond(String map) {
    return '$map menanti di depan';
  }

  @override
  String get mpCleared => 'tuntas';

  @override
  String get mpLocked => 'terkunci';

  @override
  String get mpSealed => 'tersegel';

  @override
  String get mpClearZone3 => 'Tuntaskan Zona 3 untuk menantang';

  @override
  String get mpChallenge => 'Siap menantang';

  @override
  String get mpBossReady => 'Bos siap';

  @override
  String mpRespawnsIn(String time) {
    return 'Muncul lagi dalam $time';
  }

  @override
  String mpLairLocked(String boss) {
    return 'Sarang bos: $boss, terkunci, tuntaskan Zona 3 untuk menantang';
  }

  @override
  String mpLairOpen(String boss, String state) {
    return 'Sarang bos: $boss, $state';
  }

  @override
  String mpSealedUntil(String boss) {
    return 'tersegel hingga $boss tumbang';
  }

  @override
  String mpMoreWins(String n) {
    return '$n kemenangan lagi untuk buka';
  }

  @override
  String mpZoneHere(String zone, String name, String wins, String max) {
    return 'Zona $zone, $name, kau di sini, $wins dari $max kemenangan';
  }

  @override
  String mpZoneCleared(String zone, String name) {
    return 'Zona $zone, $name, tuntas';
  }

  @override
  String mpZoneLocked(String zone, String name, String n, String prev) {
    return 'Zona $zone, $name, terbuka setelah $n kemenangan lagi di Zona $prev';
  }

  @override
  String mpZoneTitle(String zone, String name) {
    return 'Zona $zone · $name';
  }

  @override
  String mpZoneCardLabel(String zone, String name) {
    return 'Zona $zone $name';
  }

  @override
  String mpWins(String wins, String max) {
    return '$wins/$max menang';
  }

  @override
  String mpGearTier(String tier) {
    return 'Perlengkapan T$tier';
  }

  @override
  String get mpKillsPerMin => 'kill/mnt';

  @override
  String get mpStonesPerHour => 'batu/j';

  @override
  String get mpDropsPerHour => 'drop/j';

  @override
  String get mpBattleHere => 'Bertarung di sini';

  @override
  String mpBattleHereLabel(String zone) {
    return 'Bertarung di sini, Zona $zone';
  }

  @override
  String get mpAddRoutine => '+ Rutinitas';

  @override
  String mpAddRoutineLabel(String zone) {
    return 'Tambah Zona $zone ke Rutinitas';
  }

  @override
  String mpBossDefeatedName(String boss) {
    return '$boss dikalahkan';
  }

  @override
  String get mpGroundUnlocked => 'Tanah terbuka';

  @override
  String mpMapComplete(String map) {
    return '$map tuntas';
  }

  @override
  String get mpUnlockedBang => 'Terbuka!';

  @override
  String get mpNewLand => 'Negeri baru terungkap';

  @override
  String mpNewLandLabel(String name) {
    return 'Negeri baru terungkap: $name';
  }

  @override
  String mpNewLandLine(String range, String elem, String boss) {
    return '$range · $elem · Bos: $boss';
  }

  @override
  String get mpFirstClearReward => 'Hadiah tuntas pertama';

  @override
  String mpSignatureDrop(String pct) {
    return 'Drop khas · $pct%';
  }

  @override
  String get mpTravelThere => 'Pergi ke sana';

  @override
  String get mpKeepFarming => 'Lanjut farming';

  @override
  String get dnTitle => 'Dungeon';

  @override
  String get dnBack => 'Kembali';

  @override
  String dnRegionLine(String region, String n) {
    return '$region · Wilayah $n';
  }

  @override
  String get dnThisWeek => 'minggu ini';

  @override
  String dnSurgeMonsters(String elem) {
    return 'Monster $elem';
  }

  @override
  String dnPlusAtk(String pct) {
    return '+$pct% ATK';
  }

  @override
  String get dnSweepsToo => '(sapu juga)';

  @override
  String dnAds(String n, String max) {
    return 'iklan $n/$max';
  }

  @override
  String dnJadeEntry(String jade, String n, String max) {
    return '+1 masuk $jade · $n/$max';
  }

  @override
  String dnBoss(String name) {
    return 'Bos · $name';
  }

  @override
  String dnD1Desc(String waves, String mins, String elite) {
    return '$waves gelombang + bos · $mins mnt · elit di gelombang $elite';
  }

  @override
  String get dnD2Desc => 'Niat pedang membekas · meniru seni terbaikmu sekali';

  @override
  String get dnD3Loot => 'Telur Binatang Roh · Inti Buas';

  @override
  String dnSurgeChip(String pct) {
    return 'Lonjakan +$pct% ATK';
  }

  @override
  String get dnComingSoon => 'Dibuka di pembaruan mendatang';

  @override
  String get dnCondTomb => 'Makam Tier II tuntas';

  @override
  String dnCondCave(String tier) {
    return 'Gua Tier $tier tuntas';
  }

  @override
  String dnFlyingChance(String pct) {
    return 'Pedang Terbang $pct%';
  }

  @override
  String get dnD3Desc => 'Memanggil anak tiap 15 dtk · amukan per anak';

  @override
  String get dnTechniqueManual => 'Kitab teknik';

  @override
  String dnCondReach(String realm) {
    return 'Capai $realm';
  }

  @override
  String dnCondValley(String tier) {
    return 'Lembah Tier $tier tuntas';
  }

  @override
  String dnCondGarden(String tier) {
    return 'Taman Tier $tier tuntas';
  }

  @override
  String get dnD4Loot => 'Teratai Jiwa · Ginseng Darah · Benih';

  @override
  String get dnD5Loot => 'Batu Pola Dao · Batu Kehampaan';

  @override
  String get dnD4Desc => 'Pulih selama bunga mekar · spora di fase 2';

  @override
  String get dnD5Desc => 'Bercabang usai gelombang 3 dan 6 · Penenun berpindah';

  @override
  String get dnForkTitle => 'Jalan bercabang';

  @override
  String dnForkAuto(String secs) {
    return 'Otomatis $secs dtk';
  }

  @override
  String get dnPathTreasure => 'Harta';

  @override
  String dnPathTreasureSub(String pct) {
    return '+$pct% jarahan · gelombang lebih berat';
  }

  @override
  String get dnPathRest => 'Istirahat';

  @override
  String dnPathRestSub(String pct) {
    return '+$pct% HP dan Qi';
  }

  @override
  String get dnPathShortcut => 'Jalan pintas';

  @override
  String dnPathShortcutSub(String pct) {
    return 'Lewati gelombang · −$pct% jarahan';
  }

  @override
  String dnEggChance(String pct) {
    return 'telur $pct%';
  }

  @override
  String get dnLoot => 'Jarahan';

  @override
  String dnLootAt(String tier) {
    return 'Jarahan di Tier $tier';
  }

  @override
  String dnLootMult(String mult) {
    return '×$mult jarahan';
  }

  @override
  String get dnFirstClear => 'tuntas pertama';

  @override
  String dnTierFirst(String tier) {
    return 'Tier $tier pertama';
  }

  @override
  String get dnTierGroup => 'Tingkat kesulitan';

  @override
  String dnTierDone(String tier, String stars) {
    return 'Tier $tier, tuntas, $stars bintang';
  }

  @override
  String dnTierSelectedDone(String tier, String stars) {
    return 'Tier $tier, terpilih, tuntas dengan $stars bintang';
  }

  @override
  String dnTierSelected(String tier, String mult) {
    return 'Tier $tier, terpilih, belum tuntas, $mult';
  }

  @override
  String dnTierOpen(String tier) {
    return 'Tier $tier';
  }

  @override
  String dnTierLocked(String tier, String req) {
    return 'Tier $tier, terbuka di $req';
  }

  @override
  String dnEntriesLeft(String n, String max) {
    return 'Sisa $n dari $max masuk';
  }

  @override
  String get dnAdEntry => 'Tonton iklan untuk +1 masuk';

  @override
  String get dnSweep => 'Sapu';

  @override
  String dnSweepOnce(String tier) {
    return 'Sapu Tier $tier sekali, hadiah penuh instan';
  }

  @override
  String dnSweepHighest(String tier) {
    return 'Sapu Tier $tier, tier tertinggi yang kau tuntaskan';
  }

  @override
  String get dnEnter => 'Masuk';

  @override
  String dnTier(String tier) {
    return 'Tier $tier';
  }

  @override
  String dnEnterTier(String tier) {
    return 'Masuk Tier $tier';
  }

  @override
  String dnCardLabel(String name, String realm, String n, String max) {
    return '$name, $realm, $n dari $max masuk';
  }

  @override
  String dnLockedLabel(String name, String conditions) {
    return '$name, terkunci, $conditions';
  }

  @override
  String get dnPoolsLabel => 'Penjelajahan memakai wadahmu saat ini';

  @override
  String get dnHp => 'HP';

  @override
  String get dnQi => 'Qi';

  @override
  String get dnTrainFirst => 'Latihan dulu';

  @override
  String get dnMeditateFirst => 'Meditasi dulu';

  @override
  String dnResetLine(String time) {
    return 'Masuk direset $time · Akhir Pekan Alam Rahasia Sab–Min: +1 masuk gratis tiap hari';
  }

  @override
  String get dnCleared => 'Dungeon Tuntas';

  @override
  String get dnRunEnded => 'Penjelajahan Usai';

  @override
  String get dnBackToDungeons => 'Kembali ke Dungeon';

  @override
  String dnRunTimeLabel(String time) {
    return 'Waktu $time';
  }

  @override
  String dnStarsLabel(String n) {
    return '$n bintang';
  }

  @override
  String get dnWaves => 'Gelombang';

  @override
  String get dnUnder90 => 'Di bawah 90 dtk';

  @override
  String get dnOverHalf => 'Sisa di atas 50%';

  @override
  String dnWavesBoss(String n) {
    return '$n + bos';
  }

  @override
  String dnWavesOf(String n, String max) {
    return '$n/$max';
  }

  @override
  String dnApplied(String bonus) {
    return '$bonus diterapkan';
  }

  @override
  String get dnSpiritStones => 'Batu Roh';

  @override
  String get dnJadeFirstClear => 'Giok · tuntas pertama';

  @override
  String dnFirstClearTier(String tier) {
    return 'Tuntas pertama · Tier $tier';
  }

  @override
  String dnFirstClearLabel(String tier) {
    return 'Bonus tuntas pertama Tier $tier';
  }

  @override
  String get dnGuaranteedRare => 'Pasti langka dari tabel eksklusif:';

  @override
  String get dnAfterRun => 'Setelah penjelajahan';

  @override
  String get dnPoolsAfter => 'Wadahmu setelah penjelajahan';

  @override
  String dnLeft(String n) {
    return 'sisa $n';
  }

  @override
  String get dnSweepNote => 'Sapu = hadiah penuh, tanpa bonus';

  @override
  String get dnAgain => 'Lagi';

  @override
  String get dnAgainLabel => 'Jelajah lagi, 1 masuk';

  @override
  String get dnOneEntry => '1 masuk';

  @override
  String get injuriesTitle => 'Luka';

  @override
  String injQiDeviation(String n) {
    return 'Penyimpangan Qi ×$n';
  }

  @override
  String injQiDeviationEffect(String mult, String pct) {
    return 'Laju Qi ×$mult · ATK −$pct%';
  }

  @override
  String injInternal(String n) {
    return 'Luka Dalam ×$n';
  }

  @override
  String injInternalEffect(String mult, String pct) {
    return 'Tempaan ×$mult · DEF −$pct%';
  }

  @override
  String injUseMending(String n) {
    return 'Pakai Pil Pemulih Meridian ($n)';
  }

  @override
  String get goalOpenMeridians => 'Buka\nmeridianmu';

  @override
  String goalUnlockAt(String at, String name) {
    return 'Capai $at\nuntuk membuka $name';
  }

  @override
  String boostFull(String max) {
    return 'Sudah tertumpuk $max';
  }

  @override
  String get cosTitle => 'Kosmetik';

  @override
  String get cosTabRobes => 'Jubah';

  @override
  String get cosTabAuras => 'Aura';

  @override
  String get cosTabPets => 'Skin pet';

  @override
  String get cosMale => 'Pria';

  @override
  String get cosFemale => 'Wanita';

  @override
  String cosBodySelected(String body) {
    return '$body, terpilih';
  }

  @override
  String get cosWearing => 'Dipakai';

  @override
  String cosAuraOf(String realm) {
    return 'Aura $realm';
  }

  @override
  String get cosRealmNote => 'Jubah berubah tiap ranah; pewarnanya tetap.';

  @override
  String get cosPlace => '云海峰 · Puncak Lautan Awan';

  @override
  String cosHeroLabel(String name, String dye) {
    return '$name berjubah $dye';
  }

  @override
  String get cosDyes => 'Pewarna jubah';

  @override
  String cosDyesOwned(int n, int m) {
    return '$n dari $m dimiliki · pewarna Giok milikmu di tiap kehidupan';
  }

  @override
  String get cosEquip => 'Pakai';

  @override
  String get cosEquipped => 'Dipakai';

  @override
  String get cosAuras => 'Aura';

  @override
  String get cosAurasNote => 'Aura ranahmu selalu gratis';

  @override
  String get cosSeeAll => 'Lihat semua';

  @override
  String cosAwakened(String elem) {
    return '$elem Terjaga';
  }

  @override
  String get cosSets => 'Set jubah';

  @override
  String get cosSetsNote => 'Di atas jubah ranah · pewarna tak berlaku';

  @override
  String get cosTrails => 'Jejak pedang';

  @override
  String get cosTrailsNote => 'Tebasanmu dan Pedang Terbang';

  @override
  String get cosFrames => 'Bingkai';

  @override
  String get cosFramesNote => 'Bingkai potret + papan nama';

  @override
  String get cosNeverReturns => 'TAK AKAN KEMBALI';

  @override
  String cosOwnedNow(String name) {
    return '$name milikmu';
  }

  @override
  String get cosPetsLocked => 'Terbuka di Jiwa Baru Lahir 1';

  @override
  String cosSemWorn(String name) {
    return '$name; dipakai';
  }

  @override
  String cosSemOwned(String name) {
    return '$name; dimiliki';
  }

  @override
  String cosSemPrice(String name, int price) {
    return '$name; $price Giok';
  }

  @override
  String get evShort => 'Gerbang Gunung';

  @override
  String evDayOf(int day, int days) {
    return 'Hari $day dari $days';
  }

  @override
  String evEnds(String left) {
    return 'Sisa $left';
  }

  @override
  String get evEndedShort => 'Usai';

  @override
  String get evEnded => 'Event berakhir';

  @override
  String get evExSetName => 'Upacara Pembukaan';

  @override
  String get evExSetDesc => 'Set jubah · P dan W';

  @override
  String get evExFrameName => 'Bingkai Pendiri';

  @override
  String get evExFrameDesc => 'Bingkai potret + papan nama';

  @override
  String get evExAuraName => 'Fajar Sekte';

  @override
  String get evExAuraDesc => 'Aura · mentari terbit di sekelilingmu';

  @override
  String get evExTrailName => 'Kembang Api Pembukaan';

  @override
  String get evExTrailDesc => 'Jejak pedang · letusan kembang api';

  @override
  String evExLabel(String name, String desc) {
    return '$name, $desc, tak akan kembali';
  }

  @override
  String evShopCost(String n) {
    return '$n · toko event';
  }

  @override
  String evWheelSure(String n) {
    return 'Roda · pasti di putaran $n';
  }

  @override
  String evWheelSure2(String a, String b) {
    return 'Roda · putaran $a atau $b';
  }

  @override
  String get evOwned => 'Dimiliki';

  @override
  String get evEarnTitle => 'Kumpulkan Lentera';

  @override
  String get evEarnNote => 'sekitar 300 sehari';

  @override
  String evToday(int n) {
    return 'Hari ini +$n';
  }

  @override
  String get evBattle => 'Bertarung';

  @override
  String evBattleLine(int n, int wins) {
    return '+$n · $wins menang';
  }

  @override
  String get evDailies => 'Harian';

  @override
  String evDailiesLine(int n, int done) {
    return '+$n · $done/5 selesai';
  }

  @override
  String get evOffline => 'Offline';

  @override
  String evOfflineLine(int n, int h) {
    return '+$n · $h jam';
  }

  @override
  String evSetIn(String have, String cost, int days) {
    return '$have / $cost · set jubah dalam sekitar $days hari';
  }

  @override
  String evSetReady(String have, String cost) {
    return '$have / $cost · set jubah siap';
  }

  @override
  String get evShopTitle => 'Toko event';

  @override
  String get evShopNote => 'dibayar dengan Lentera · juga Toko → Event';

  @override
  String get evTileSet => 'Set\njubah';

  @override
  String get evTileFrame => 'Bingkai\nPendiri';

  @override
  String get evTileToken => 'Token\nroda';

  @override
  String get evTileMats => 'Bahan\ntier-mu';

  @override
  String get evTileStones => 'Batu\nRoh';

  @override
  String evMore(String n) {
    return '$n lagi';
  }

  @override
  String get evOnce => 'sekali';

  @override
  String evPerDay(int n, int m) {
    return '$n/$m hari ini';
  }

  @override
  String evTileLabel(String name, String cost, String lim) {
    return '$name, $cost Lentera, $lim';
  }

  @override
  String evWheelLabel(int tokens, int spins, int target) {
    return 'Roda Keberuntungan: $tokens token gratis, putaran $spins dari $target';
  }

  @override
  String evWheelLine(int tokens, int spins, int target, String to) {
    return 'Token $tokens · putaran $spins / $target $to';
  }

  @override
  String get evToTheAura => 'menuju aura';

  @override
  String get evToTheOther => 'menuju yang lain';

  @override
  String evEndRules(String left) {
    return '<g>Berakhir dalam $left.</g> Lentera sisa menjadi Batu Roh; token roda sisa dihitung 150 Lentera tiap token.';
  }

  @override
  String evTopUpRule(String days, String jade, String lanterns, String n) {
    return 'Hanya $days hari terakhir: $jade Giok → $lanterns Lentera, maks $n sehari.';
  }

  @override
  String evTopUpLabel(int jade, int lanterns) {
    return '$jade Giok untuk $lanterns Lentera';
  }

  @override
  String evTopUpLocked(String days) {
    return 'Isi ulang: $days hari terakhir';
  }

  @override
  String get evFooter =>
      'Keempat eksklusif hanya kosmetik. Bukan kekuatan, tak dijual lagi.';

  @override
  String get evShortLanterns => 'Lentera tak cukup';

  @override
  String get evSoldOut => 'Habis';

  @override
  String get evLanterns => 'Lentera';

  @override
  String get evStones => 'Batu Roh';

  @override
  String get evJade => 'Giok';

  @override
  String shBoostLive(String what, String left) {
    return '$what · sisa $left';
  }

  @override
  String shPer30m(String min) {
    return ' / $min m';
  }

  @override
  String get skNote =>
      'Bayar Giok ganti menonton. Batas harian sama dengan iklan, dibagi bersama.';

  @override
  String get skOffline => '2× ambil offline';

  @override
  String get skBt => '+10% peluang terobosan';

  @override
  String get skDungeon => '+1 masuk dungeon';

  @override
  String get skQiSurge => 'Lonjakan Qi · 2× Qi selama 2 jam';

  @override
  String get skSpeedup => '−30 mnt untuk tugas pekerja';

  @override
  String get skChest => 'Peti harian';

  @override
  String skLeft(int n, int m) {
    return 'Sisa $n dari $m hari ini';
  }

  @override
  String skWhere(String where) {
    return 'Ditawarkan $where';
  }

  @override
  String get skWhereOffline => 'di layar selamat datang kembali';

  @override
  String get skWhereBt => 'saat terobosan';

  @override
  String get skWhereDungeon => 'di layar Dungeon';

  @override
  String get whTitle => 'Roda Keberuntungan';

  @override
  String get whEventLine => 'Event Gerbang Gunung';

  @override
  String get whTokens => 'TOKEN';

  @override
  String whWheelLabel(String list) {
    return 'Roda Keberuntungan, 8 hadiah dengan peluangnya: $list';
  }

  @override
  String get whAura => 'Aura';

  @override
  String get whTrail => 'Jejak';

  @override
  String whLanternsX(int n) {
    return 'Lentera ×$n';
  }

  @override
  String whStonesX(String n) {
    return 'Batu ×$n';
  }

  @override
  String whMaterialsX(int n) {
    return 'Bahan ×$n';
  }

  @override
  String whJadeX(int n) {
    return 'Giok ×$n';
  }

  @override
  String get whSpin1 => 'Putar ×1';

  @override
  String get whSpin10 => 'Putar ×10';

  @override
  String whNTokens(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n token',
      one: '1 token',
    );
    return '$_temp0';
  }

  @override
  String whJadeCost(int n) {
    return '$n Giok';
  }

  @override
  String get whNoTokens => 'tanpa token';

  @override
  String whJadeLine(int per, int used, int cap) {
    return 'Token habis: $per Giok per putaran · putaran Giok hari ini $used / $cap';
  }

  @override
  String get whRegionLine => 'Hanya token gratis di wilayahmu';

  @override
  String get whRegionNoJade =>
      'Tak ada putaran Giok di wilayahmu: hanya token gratis';

  @override
  String whCapped(String n) {
    return '$n putaran Giok hari ini: kembali besok';
  }

  @override
  String get whMilestones => 'Tonggak';

  @override
  String get whMilestonesNote => 'tiap putaran dihitung, gratis atau Giok';

  @override
  String whSpinOf(int n, int m) {
    return 'Putaran $n / $m';
  }

  @override
  String whM10(String n) {
    return '$n Lentera';
  }

  @override
  String whM25(int n) {
    return '$n Giok';
  }

  @override
  String whM25b(String n) {
    return '+ $n Batu';
  }

  @override
  String get whM50 => 'Aura atau jejak';

  @override
  String get whM50b => 'pilihanmu';

  @override
  String get whM100 => 'Yang satunya';

  @override
  String whM100b(String n) {
    return '≤ $n Giok';
  }

  @override
  String get whClaimed => 'diklaim';

  @override
  String whAtSpin(int n) {
    return 'di putaran $n';
  }

  @override
  String whChoiceLabel(String spin, String name) {
    return 'Putaran $spin memberi $name; ketuk untuk ganti';
  }

  @override
  String whChoiceSet(String spin, String name) {
    return 'Putaran $spin akan memberi $name';
  }

  @override
  String get whOdds => 'Peluang';

  @override
  String get whOddsTitle => 'Peluang · tiap hadiah';

  @override
  String whGuarantee(String n) {
    return 'Pasti di putaran $n';
  }

  @override
  String whGuaranteeLine(String n) {
    return 'maks $n Giok dari nol token';
  }

  @override
  String get whEveryPrize => 'Tiap hadiah, tiap peluang';

  @override
  String whSum(String pct) {
    return 'berjumlah $pct';
  }

  @override
  String whFooter(String n) {
    return 'Tak pernah kekuatan, Qi, ranah atau Karma. Item buruan yang sudah dimiliki menjadi $n Lentera.';
  }

  @override
  String whOddsRules(String m10, int m25, String dup, int per, int cap) {
    return 'Tiap putaran, gratis atau Giok, dihitung untuk tonggak: 10 → $m10 Lentera, 25 → $m25 Giok + Batu Roh, 50 → item buruan pilihanmu, 100 → yang satunya. Item buruan yang sudah dimiliki menjadi $dup Lentera. Giok hanya dipakai setelah token gratis habis: $per Giok per putaran, maks $cap sehari, tidak ada di Belgia atau Belanda. Hadiah tak pernah perlengkapan kekuatan, Qi, ranah atau Karma.';
  }

  @override
  String get kmTitle => 'Perk Kehidupan Lalu';

  @override
  String kmSub(String earned, String spent, String life) {
    return 'Karma · didapat $earned · dipakai $spent · Hidup $life';
  }

  @override
  String get kmKarma => 'Karma';

  @override
  String kmKarmaLabel(String n) {
    return '$n Karma tersedia';
  }

  @override
  String get kmDao => 'Dao';

  @override
  String get kmBody => 'Tubuh';

  @override
  String get kmFortune => 'Rezeki';

  @override
  String get kmBranches => 'Cabang perk';

  @override
  String kmBranchLabel(String branch) {
    return 'Cabang $branch';
  }

  @override
  String kmRanks(String n) {
    return '$n rank';
  }

  @override
  String get kmRank1 => '1 rank';

  @override
  String kmBranchTotal(String branch, String n, String k) {
    return '$branch · $n perk\ntotal $k Karma';
  }

  @override
  String kmRankOf(String r, String m) {
    return 'Rank <w>$r</w> / $m';
  }

  @override
  String kmNeeds(String name, String r) {
    return 'perlu $name $r';
  }

  @override
  String kmNeedsOne(String name) {
    return 'perlu $name';
  }

  @override
  String kmLearn(String n) {
    return 'Pelajari · $n';
  }

  @override
  String get kmLearned => 'Dipelajari';

  @override
  String get kmLocked => 'Terkunci';

  @override
  String kmLearnLabel(String name, String n) {
    return 'Pelajari $name seharga $n Karma';
  }

  @override
  String kmNotEnough(String n) {
    return 'Perlu $n Karma lagi';
  }

  @override
  String kmLearnedToast(String name, String r) {
    return '$name · rank $r';
  }

  @override
  String kmRespecFree(String jade) {
    return 'Atur ulang · <j>gratis</j> sekali, lalu $jade Giok';
  }

  @override
  String kmRespecJade(String jade) {
    return 'Atur ulang · $jade Giok';
  }

  @override
  String get kmRespecToken => 'Atur ulang · Token Lahir Ulang';

  @override
  String get kmRespecConfirm => 'Ketuk lagi untuk atur ulang';

  @override
  String kmRespecDone(String n) {
    return 'Perk dikembalikan · +$n Karma';
  }

  @override
  String get kmRespecNone => 'Tak ada perk untuk dikembalikan';

  @override
  String get kmRespecShort => 'Giok tak cukup';

  @override
  String kmNextRebirth(String n) {
    return 'Lahir ulang berikut +$n Karma';
  }

  @override
  String kmFooter(String list) {
    return 'Karma tak pernah direset dan tak bisa dibeli Giok · Perk dimiliki: $list';
  }

  @override
  String get kmFooterNone =>
      'Karma tak pernah direset dan tak bisa dibeli Giok';

  @override
  String kmOwnedGroup(String list, String branch) {
    return '$list ($branch)';
  }

  @override
  String kmOpens(String r, String name, String what) {
    return 'Rank $r membuka <l>$name</l>: $what';
  }

  @override
  String kmTotalNote(String m, String k) {
    return '$m rank · total $k Karma';
  }

  @override
  String kmTotalNote1(String k) {
    return 'Satu rank · $k Karma';
  }

  @override
  String kmNodeLabel(String name, String r, String m, String cost) {
    return '$name, rank $r dari $m, $cost Karma per rank';
  }

  @override
  String kmNodeLocked(String name, String need, String cost) {
    return '$name, terkunci, $need, $cost Karma';
  }

  @override
  String kmSelected(String name) {
    return 'Perk terpilih: $name';
  }

  @override
  String get kmDLingeringQi =>
      '<j>+5% laju Qi</j> per rank, di tiap aktivitas dan tiap kehidupan.';

  @override
  String get kmWLingeringQi => 'Qi lebih cepat';

  @override
  String get kmDSteadyPalm =>
      '<j>+25% hasil ketukan</j> per rank: tiap ketukan memberi laju 1,25 dtk, hingga <g>2 dtk di rank 4</g>. Berlaku untuk Qi dan Tempaan.';

  @override
  String get kmWSteadyPalm => 'ketukan lebih kuat';

  @override
  String get kmDStillWaters =>
      'Pengisian lebih cepat: <j>+15% laju Qi dan Tempaan</j> per rank saat wadah <g>belum penuh</g>. Pertumbuhan tak terpengaruh.';

  @override
  String get kmWStillWaters => 'isi ulang lebih cepat';

  @override
  String get kmDDaoHeart =>
      '<j>+5% peluang terobosan Qi</j> per rank di tiap undian gerbang ranah.';

  @override
  String get kmWDaoHeart => '+5% peluang terobosan';

  @override
  String get kmDReincarnatedProdigy =>
      'Mulai hidup baru di <j>Lautan Qi 9</j>, melewati ranah awal, dengan <g>wadah penuh</g>.';

  @override
  String get kmWReincarnatedProdigy => 'mulai di Lautan Qi 9';

  @override
  String get kmDTribulationScar => '<j>−10% damage tribulasi</j> per rank.';

  @override
  String get kmWTribulationScar => 'tribulasi lebih ringan';

  @override
  String get kmDBornAtFoundation =>
      'Mulai hidup baru di <j>Pembentukan Fondasi 1</j> (menggantikan Jenius Reinkarnasi), dengan <g>wadah penuh</g>.';

  @override
  String get kmWBornAtFoundation => 'mulai di Fondasi';

  @override
  String get kmDHeavensFavor =>
      '<j>+10% hasil lahir ulang berikutnya</j> per rank: pengali Qi dan Tubuh tiap lahir ulang selanjutnya.';

  @override
  String get kmWHeavensFavor => 'hasil lahir ulang lebih besar';

  @override
  String get kmDMuscleMemory =>
      '<j>+5% XP penguasaan</j> per rank di tiap latihan.';

  @override
  String get kmWMuscleMemory => 'penguasaan lebih cepat';

  @override
  String get kmDIronWill => '<j>+5% Tempaan</j> per rank.';

  @override
  String get kmWIronWill => 'Tempaan lebih cepat';

  @override
  String get kmDBattleInstinct =>
      '<j>+5% ATK dan DEF</j> saat bertarung per rank.';

  @override
  String get kmWBattleInstinct => 'lebih kuat bertarung';

  @override
  String get kmDQuickRecovery =>
      'Tiap tumpukan luka <j>1 mnt lebih singkat</j> per rank (5 → 4 → 3 mnt).';

  @override
  String get kmWQuickRecovery => 'luka lebih singkat';

  @override
  String get kmDBloodlineAwakening => 'Ledakan Darah Binatang <j>+50%</j>.';

  @override
  String get kmWBloodlineAwakening => 'Darah Binatang lebih kuat';

  @override
  String get kmDSecondTrainingSlot =>
      'Jalankan <j>2 latihan sekaligus</j> saat Latihan.';

  @override
  String get kmWSecondTrainingSlot => '2 latihan sekaligus';

  @override
  String get kmDRebornBody =>
      'Mulai hidup baru dengan <j>Kulit Tembaga tuntas</j>: Tulang Besi lapis 1, dengan <g>wadah HP penuh</g>.';

  @override
  String get kmWRebornBody => 'mulai di Tulang Besi';

  @override
  String get kmDMerchantsMemory =>
      'Simpan <j>+5% Batu Roh lebih</j> per rank saat lahir ulang (10% → hingga <g>35%</g>).';

  @override
  String get kmWMerchantsMemory => 'simpan lebih banyak batu';

  @override
  String get kmDDisciplinedRoutine =>
      '<j>+1 langkah Rutinitas</j> (3 → 4, lalu 5) dan membuka <g>syarat timer / HP / Qi</g> di tiap langkah, jadi loop-mu bisa berbunyi \"Latihan hingga HP penuh, Meditasi selama 1 jam\".';

  @override
  String get kmWDisciplinedRoutine => 'lebih banyak langkah Rutinitas';

  @override
  String get kmDLuckyStar =>
      '<j>+3% peluang drop langka</j> per rank dari monster peta.';

  @override
  String get kmWLuckyStar => 'lebih banyak drop langka';

  @override
  String get kmDMapMemory =>
      'Peta yang terbuka beserta <j>Tempat Meditasi dan Lapangan Latihan</j>-nya tetap setelah lahir ulang. Tiap tanah tetap perlu <g>ranah minimum</g>; biaya rawat tetap berlaku.';

  @override
  String get kmWMapMemory => 'peta tetap terbuka';

  @override
  String get kmDLongMeditation =>
      '<j>+2 jam batas offline</j>: pertapaan memberi hasil lebih lama.';

  @override
  String get kmWLongMeditation => '+2 jam offline';

  @override
  String get kmDDungeonSweeper =>
      'Tier dungeon yang dituntaskan di kehidupan lalu bisa <j>langsung disapu</j>.';

  @override
  String get kmWDungeonSweeper => 'sapu tier lalu';

  @override
  String get kmDBondedWeapon =>
      'Senjata yang kau pakai <j>mengabaikan syarat ranah</j>.';

  @override
  String get kmWBondedWeapon => 'senjata abaikan ranah';

  @override
  String get kmDExtraHands => '<j>+1 slot pekerja</j> untuk keahlian hidupmu.';

  @override
  String get kmWExtraHands => '+1 slot pekerja';

  @override
  String get kmDBiggerQueue =>
      'Antrean tugas keahlian hidup bertambah jadi <j>5</j>.';

  @override
  String get kmWBiggerQueue => 'antrean 5 tugas';

  @override
  String get kmDPreparedMind =>
      '<j>Loadout berganti otomatis</j> saat aktivitas berubah (Bertarung / Meditasi / Latihan).';

  @override
  String get kmWPreparedMind => 'loadout ganti per aktivitas';

  @override
  String get twTitle => 'Menara Ujian';

  @override
  String twYouFloor(String floor) {
    return 'Kau, lantai $floor';
  }

  @override
  String get twReset => 'Reset';

  @override
  String twResetLabel(String t) {
    return 'Reset mingguan dalam $t';
  }

  @override
  String get twFloor => 'LANTAI';

  @override
  String get twBestWeek => 'Terbaik minggu ini';

  @override
  String get twCheckpoint => 'Titik simpan';

  @override
  String twFloorPower(String m) {
    return 'Kekuatan lantai $m tiap';
  }

  @override
  String get twNext => 'Berikut · ';

  @override
  String twFloorN(String n) {
    return 'Lantai $n';
  }

  @override
  String twFoes(String type, String elem, String n) {
    return '$type · $elem · $n musuh';
  }

  @override
  String twFoe1(String type, String elem) {
    return '$type · $elem · 1 musuh';
  }

  @override
  String twBossFoe(String elem) {
    return 'Bos · $elem · 1 musuh';
  }

  @override
  String twPreviewLabel(String n, String name, String k) {
    return 'Pratinjau lantai berikut: Lantai $n, $name kali $k';
  }

  @override
  String twRecommended(String n) {
    return 'Disarankan <g>$n</g> kekuatan';
  }

  @override
  String twYoursLow(String n) {
    return 'Milikmu <r>$n</r>';
  }

  @override
  String twYoursOk(String n) {
    return 'Milikmu <j>$n</j>';
  }

  @override
  String get twSafe => 'Aman';

  @override
  String get twRisky => 'Berisiko';

  @override
  String twBossChip(String f, String name) {
    return '$f · $name';
  }

  @override
  String get twChest => 'Peti mingguan';

  @override
  String get twChestSub => 'menurut lantai tertinggi · klaim saat reset';

  @override
  String get twChestLabel =>
      'Peti mingguan menurut lantai tertinggi minggu ini';

  @override
  String twJade(String n) {
    return '$n Giok';
  }

  @override
  String twFrag(String n) {
    return '$n Serp.';
  }

  @override
  String get twEgg => 'Telur';

  @override
  String get twClaimed => 'Diklaim';

  @override
  String twBoard(String realm) {
    return 'Papan peringkat · kelompok $realm';
  }

  @override
  String get twBoardSub =>
      '10 besar dari 100 dapat bingkai Tuan Menara · seri: tuntas tercepat';

  @override
  String twBoardLabel(String realm) {
    return 'Papan peringkat: kelompok $realm';
  }

  @override
  String get twLeaderboards => 'Papan Peringkat';

  @override
  String get twPoolsLabel => 'Kau mendaki dengan wadahmu saat ini';

  @override
  String get twMeditateFirst => 'Meditasi dulu';

  @override
  String get twTrainFirst => 'Latihan dulu';

  @override
  String get twChallenge => 'Tantang';

  @override
  String twChallengeSub(String n) {
    return 'Lantai $n · satu duel';
  }

  @override
  String get twClimb => 'Daki';

  @override
  String get twClimbSub => 'hingga kalah';

  @override
  String get twClimbLabel =>
      'Daki: bertarung otomatis lantai demi lantai hingga kalah pertama';

  @override
  String twFooter(
    String every,
    String pct,
    String min,
    String f,
    String jade,
    String n,
  ) {
    return 'Tiap lantai ke-$every memulihkan $pct% HP dan Qi · kalah memberi Luka Dalam ($min mnt) · tuntas pertama lantai $f: $jade Giok + Batu Pemurni ×$n';
  }

  @override
  String twCleared(String n) {
    return 'Lantai $n tuntas';
  }

  @override
  String twClimbed(String a, String b) {
    return 'Lantai $a–$b tuntas';
  }

  @override
  String twLost(String n) {
    return 'Lantai $n mengalahkanmu · Luka Dalam';
  }

  @override
  String twStones(String n) {
    return '+$n Batu Roh';
  }

  @override
  String get mfTitle => 'Serpihan Memori';

  @override
  String get mfSub => 'Jurnal Kehidupan Lalu · satu memori per ranah';

  @override
  String mfCount(String n, String m) {
    return '$n / $m';
  }

  @override
  String get mfRemembered => 'Teringat';

  @override
  String mfNext(String realm) {
    return 'Berikut: capai <w>$realm</w>';
  }

  @override
  String get mfAll => 'Semua memori teringat';

  @override
  String mfFragment(String n) {
    return 'Serpihan $n';
  }

  @override
  String mfNewest(String n, String realm) {
    return 'Serpihan $n · $realm · terbaru';
  }

  @override
  String mfOpenLabel(String n, String realm) {
    return 'Serpihan $n · $realm';
  }

  @override
  String mfRememberedAt(String realm) {
    return 'Teringat saat terobosan $realm';
  }

  @override
  String get mfReplay => 'Putar ulang memori';

  @override
  String mfPath(String n) {
    return 'Misi Jalan <b>Bab $n</b> mengikuti memori ini.';
  }

  @override
  String mfLocked(String realm) {
    return 'Capai $realm untuk mengingat';
  }

  @override
  String mfLockedLabel(String n, String realm) {
    return 'Serpihan $n, terkunci: capai $realm';
  }

  @override
  String get mfLast => 'Memori terakhir menanti di balik Kenaikan';

  @override
  String get mfUnwritten => 'Memori ini masih samar.';

  @override
  String get inSkip => 'Lewati';

  @override
  String get inLine1 =>
      '\"Dulu, aku berdiri di atas segalanya di kolong langit…\"';

  @override
  String get inLine2 =>
      '\"…hingga orang yang paling kupercaya menikam dari belakang.\"';

  @override
  String get inLine3a => '\"Tubuh ini… begitu lemah.\"';

  @override
  String get inLine3b => '\"Tapi aku ingat segalanya.\"';

  @override
  String get inTapContinue => 'Ketuk untuk lanjut';

  @override
  String get inPlace => 'Pagi · gubuk desa · Pembukaan Meridian 1';

  @override
  String get inPastTitle => '[GELAR KEHIDUPAN LALU]';

  @override
  String get inGame => 'Idle Cultivation';

  @override
  String get inTagline => 'KEMBALI MENJADI YANG TERKUAT';

  @override
  String get inTapMeridians => 'Ketuk untuk membuka meridianmu';

  @override
  String get ptTitle => 'Pet';

  @override
  String get ptActiveChip => 'Aktif · bertarung di sisimu';

  @override
  String get ptPassiveSlots => 'Slot pasif';

  @override
  String ptSlotN(String n) {
    return 'Slot $n';
  }

  @override
  String ptReach(String at) {
    return 'Capai $at';
  }

  @override
  String get ptEmpty => 'Kosong';

  @override
  String get ptRoster => 'Daftar';

  @override
  String ptOfTotal(String total) {
    return 'dari $total';
  }

  @override
  String get ptIncubator => 'Inkubator';

  @override
  String get ptIncubatorPlace => 'Taruh telur';

  @override
  String ptLv(String n) {
    return 'Lv $n';
  }

  @override
  String ptStageEl(String stage, String element) {
    return 'Tahap $stage · $element';
  }

  @override
  String ptBond(String n) {
    return 'Ikatan $n';
  }

  @override
  String get ptHealer => 'Penyembuh';

  @override
  String ptAssistStage(String mult, String stage) {
    return 'Bantuan $mult · Tahap $stage';
  }

  @override
  String ptEvery(String s) {
    return 'tiap $s dtk';
  }

  @override
  String ptHeals(String pct, String perMin) {
    return 'Memulihkan <j>$pct HP Maks</j> ≈ <j>$perMin HP/mnt</j> saat bertarung.';
  }

  @override
  String ptHealsYou(String pct, String perMin) {
    return 'Memulihkanmu <j>$pct HP Maks</j> ≈ <j>$perMin HP/mnt</j> saat bertarung';
  }

  @override
  String get ptPushesBack => ' Menunda titik mundurmu.';

  @override
  String ptShieldLine(String pct) {
    return 'Memprovokasi dan melindungimu sebesar <j>$pct HP Maks</j> (8 dtk).';
  }

  @override
  String get ptRootLine => 'Menjerat musuh selama 3 dtk.';

  @override
  String ptRoarLine(String pct) {
    return 'ATK-mu <j>+$pct</j> selama 5 dtk.';
  }

  @override
  String get ptPoisonLine =>
      'Meracuni musuh: 2% HP Maks-nya per detik selama 6 dtk.';

  @override
  String ptDefDownLine(String pct) {
    return 'Musuh <j>−$pct DEF</j> selama 6 dtk.';
  }

  @override
  String ptDmgLine(String pct, String power, String status) {
    return 'Memberi <j>$pct</j> dari kekuatan bantuannya (<j>$power</j>)$status.';
  }

  @override
  String get ptPlusBurn => ' + Bakar';

  @override
  String get ptPlusSlow => ' + Lambat';

  @override
  String get ptPlusFreeze => ' + peluang Beku';

  @override
  String ptPity(String boss) {
    return 'Jaminan tangkap · $boss';
  }

  @override
  String ptDoubleAt(String n) {
    return '×2 di $n';
  }

  @override
  String get ptTagActive => 'Aktif';

  @override
  String get ptTagPassive => 'Pasif';

  @override
  String get ptTagEvolve => 'Evolusi!';

  @override
  String get ptNoPets =>
      'Belum ada pet. Tetaskan telur di Inkubator atau tangkap dari bos.';

  @override
  String get ptNoActive => 'Tak ada pet aktif. Buka pet dan pilih Aktif.';

  @override
  String get ptNoRestingPets => 'Semua pet sudah punya slot.';

  @override
  String get ptNoEggs => 'Telur jatuh di Lembah Binatang';

  @override
  String get ptLockedToast => 'Pet terbuka di Jiwa Baru Lahir 1';

  @override
  String ptIncubatorBody(String tier, String time) {
    return 'Telur T$tier menetas dalam <b>$time</b>.';
  }

  @override
  String ptIncubatorLabel(String tier, String time) {
    return 'Inkubator: Telur Binatang Roh tier $tier menetas dalam $time';
  }

  @override
  String get ptSpeedAd => 'Tonton iklan · −30 mnt';

  @override
  String ptSpeedJade(String n) {
    return '$n Giok · −30 mnt';
  }

  @override
  String ptAdsLeft(String n) {
    return 'sisa $n hari ini';
  }

  @override
  String ptActiveLabel(String name, String level) {
    return 'Pet aktif: $name, level $level. Buka detail';
  }

  @override
  String ptSlotLockedLabel(String n, String at) {
    return 'Slot pasif $n: terkunci, terbuka di $at';
  }

  @override
  String ptSlotEmptyLabel(String n) {
    return 'Slot pasif $n: kosong, pilih pet';
  }

  @override
  String ptPassiveLabel(String slot, String name, String level, String line) {
    return 'Slot pasif $slot: $name, level $level, $line';
  }

  @override
  String ptTileLabel(String name, String level, String rarity) {
    return '$name, level $level, $rarity';
  }

  @override
  String ptUndiscoveredLabel(String name, String source) {
    return '$name, belum ditemukan: $source';
  }

  @override
  String get ptStatQi => 'Qi';

  @override
  String get ptStatHp => 'HP';

  @override
  String get ptStatAtk => 'ATK';

  @override
  String get ptStatDef => 'DEF';

  @override
  String get ptStatSpd => 'SPD';

  @override
  String get ptStatDodge => 'Elak';

  @override
  String get ptStatCrit => 'Krit';

  @override
  String get ptStatCritDmg => 'Dmg Krit';

  @override
  String get ptStatTemper => 'Tempaan';

  @override
  String get ptStatFarming => 'kecepatan Bertani';

  @override
  String get ptStatMining => 'kecepatan Menambang';

  @override
  String get ptStatFishing => 'kecepatan Memancing';

  @override
  String get ptStatAlchemy => 'kecepatan Alkimia';

  @override
  String get ptStatMaxQi => 'Qi Maks';

  @override
  String get ptStatOffline => 'efisiensi tempur offline';

  @override
  String get ptStatStones => 'perolehan Batu Roh';

  @override
  String get ptStatAll => 'semua stat';

  @override
  String get ptStatLightning => 'Tahan Petir';

  @override
  String get ptBackToPets => 'Kembali ke Pet';

  @override
  String get ptNotOwned => 'Kau belum punya pet ini.';

  @override
  String get ptLine => 'Garis';

  @override
  String ptStageOf(String n) {
    return 'Tahap $n dari 3';
  }

  @override
  String ptLineOf(String name) {
    return 'Garis $name';
  }

  @override
  String ptFrom(String tier, String source) {
    return 'T$tier · $source';
  }

  @override
  String get ptSrcEgg => 'dari telur Lembah Binatang';

  @override
  String ptSrcCapture(String boss) {
    return 'ditangkap dari $boss';
  }

  @override
  String get ptSrcD6 => 'dari Istana Naga';

  @override
  String ptBondOf(String n, String max) {
    return 'Ikatan $n / $max';
  }

  @override
  String ptBondPassive(String pct) {
    return '+$pct% pasif';
  }

  @override
  String ptStageLabel(String stage, String name, String state) {
    return 'Tahap $stage: $name, $state';
  }

  @override
  String get ptCurrent => 'saat ini';

  @override
  String get ptDone => 'selesai';

  @override
  String get ptLocked => 'terkunci';

  @override
  String get ptRoleActive => 'Aktif';

  @override
  String get ptRolePassive => 'Pasif';

  @override
  String get ptRoleRest => 'Istirahat';

  @override
  String get ptNoSlot => 'Tak ada slot pasif kosong';

  @override
  String ptXpOf(String a, String b) {
    return '$a / $b XP';
  }

  @override
  String ptXpToLv(String xp, String level) {
    return '$xp XP ke Lv $level';
  }

  @override
  String ptStageCap(String level) {
    return 'Batas tahap Lv $level';
  }

  @override
  String get ptAtCap => 'Batas tahap';

  @override
  String get ptEvolveToGrow => 'Evolusi agar terus tumbuh';

  @override
  String ptAssistRole(String role) {
    return 'Bantuan · $role';
  }

  @override
  String get ptPassive => 'Pasif';

  @override
  String ptPassiveFrom(String mult, String levels) {
    return 'Tahap $mult · +$levels% dari level';
  }

  @override
  String get ptAnySlot => 'berlaku dari slot mana pun';

  @override
  String get ptRestNote => 'pasang di slot untuk memakainya';

  @override
  String get ptFeed => 'Beri makan';

  @override
  String ptFeedLine(String food, String n, String xp, String level) {
    return '$food ×$n → <j>+$xp XP</j> · mencapai <b>Lv $level</b>';
  }

  @override
  String get ptCapMark => ' (batas)';

  @override
  String get ptFoodRule =>
      'Pakan di atas tier pet: +50% XP · inti memberi 25% pakan setier';

  @override
  String ptFoodRuleBonus(String food, String pet) {
    return 'Pakan T$food untuk pet T$pet: +50% XP · inti memberi 25% pakan setier';
  }

  @override
  String ptFoodLabel(String food, String n, String xp) {
    return '$food, dimiliki $n, +$xp XP';
  }

  @override
  String get ptFewer => 'Kurangi';

  @override
  String get ptMore => 'Tambah';

  @override
  String ptEvolveTo(String name) {
    return 'Evolusi → $name';
  }

  @override
  String ptStageN(String n) {
    return 'Tahap $n';
  }

  @override
  String ptReqLevel(String n) {
    return 'Level pet $n';
  }

  @override
  String ptReqStones(String n) {
    return 'Batu Roh $n';
  }

  @override
  String ptStage3Later(String name, String n) {
    return 'Tahap 3 nanti: $name ×$n';
  }

  @override
  String get ptEvolveBtn => 'Evolusi';

  @override
  String ptEvolveLocked(String level) {
    return 'Evolusi · Lv $level';
  }

  @override
  String get ptEvolveNeeds => 'Syarat belum terpenuhi';

  @override
  String get ptMaxStage => 'Tahap akhir';

  @override
  String ptFeedLabel(String n, String food) {
    return 'Beri $n $food';
  }

  @override
  String get ptMax => 'Maks';

  @override
  String get ptMaxLabel => 'Beri makan secukupnya hingga level berikut';

  @override
  String get ptAtCapToast => 'Batas tahap · evolusi';

  @override
  String ptNoFood(String food) {
    return '$food habis';
  }

  @override
  String get fdTitle => 'Ladang Roh';

  @override
  String get fdResidue => 'Ampas';

  @override
  String get fdSeeds => 'benih';

  @override
  String fdFarming(String n) {
    return 'Bertani $n';
  }

  @override
  String get fdHarvestTag => 'Panen!';

  @override
  String get fdPlant => 'Tanam';

  @override
  String get fdEmpty => 'Kosong';

  @override
  String get fdLocked => 'Terkunci';

  @override
  String fdCross(
    String plot,
    String beside,
    String chance,
    String target,
    String soil,
  ) {
    return 'Memanen petak $plot di samping $beside: <b>$chance</b> peluang <b>benih $target</b> (tanah $soil).';
  }

  @override
  String fdCrossNext(String soil, String level, String chance) {
    return ' Tanah $soil di Bertani $level menjadikannya $chance.';
  }

  @override
  String get fdCrossIdle =>
      'Tanam herba berbeda berdampingan: panen bisa menjatuhkan benih herba berikutnya.';

  @override
  String get fdStore => 'Simpan';

  @override
  String get fdNeverWither => 'tanaman tak pernah layu';

  @override
  String get fdPouch => 'Kantung benih · ketuk benih, lalu petak';

  @override
  String get fdSeedTag => 'benih';

  @override
  String get fdSeedReturn =>
      'Tiap panen mengembalikan satu benih, 20% peluang dua.';

  @override
  String get fdPlantAll => 'Tanam semua';

  @override
  String get fdTendAll => 'Rawat semua';

  @override
  String get fdHarvest => 'Panen';

  @override
  String get fdFertilize => 'Pupuk';

  @override
  String get fdPlantAllLabel =>
      'Tanam semua petak kosong dengan benih terpilih';

  @override
  String get fdTendAllLabel =>
      'Rawat semua petak yang tumbuh: waktu tumbuh minus 10%';

  @override
  String fdHarvestLabel(String n) {
    return 'Panen $n petak siap';
  }

  @override
  String get fdFertilizeLabel =>
      'Pupuk: kubur Ampas Pil di petak, hasil plus 15%';

  @override
  String get fdNoSeeds => 'Tak ada benih di kantung';

  @override
  String get fdNoEmpty => 'Tak ada petak kosong';

  @override
  String get fdNothingRipe => 'Belum ada yang matang';

  @override
  String get fdNothingToTend => 'Semua petak sudah dirawat';

  @override
  String get fdNoResidue => 'Tak ada Ampas Pil';

  @override
  String get fdNothingToFertilize => 'Tak ada petak untuk dipupuk';

  @override
  String fdPlotN(String n) {
    return 'Petak $n';
  }

  @override
  String fdPlotBuyBody(String level, String price) {
    return 'Perlu Bertani $level · <b>$price</b> Batu Roh';
  }

  @override
  String fdBuyPlot(String price) {
    return 'Beli · $price';
  }

  @override
  String fdPlotBody(String time, String soil) {
    return 'Matang dalam <b>$time</b> · tanah $soil';
  }

  @override
  String get fdTend => 'Rawat (siram)';

  @override
  String get fdTendNote => '−10% sisa waktu tumbuh, sekali per siklus';

  @override
  String get fdBuryCore => 'Kubur Inti Buas';

  @override
  String fdCoreNote(String core) {
    return '$core: +25% hasil';
  }

  @override
  String fdCoreNeed(String tier) {
    return 'Perlu Inti Buas T$tier atau lebih';
  }

  @override
  String get fdBuryResidue => 'Kubur Ampas Pil';

  @override
  String get fdResidueNote => '+15% hasil, −10% waktu tumbuh';

  @override
  String get fdSpeedAd => 'Tonton iklan · −30 mnt';

  @override
  String fdSoilUp(String soil) {
    return 'Tanah $soil';
  }

  @override
  String fdSoilCost(String stones) {
    return '$stones Batu Roh + bahan';
  }

  @override
  String fdSeedLocked(String level) {
    return 'Perlu Bertani $level';
  }

  @override
  String fdSeedLabel(String herb, String n) {
    return 'Benih $herb, $n';
  }

  @override
  String fdSeedLockedLabel(String herb, String level) {
    return 'Benih $herb, perlu Bertani $level';
  }

  @override
  String fdPlotReadyLabel(String n, String herb) {
    return 'Petak $n: $herb, siap panen';
  }

  @override
  String fdPlotGrowingLabel(String n, String herb, String time) {
    return 'Petak $n: $herb, sisa $time';
  }

  @override
  String fdPlotEmptyLabel(String n) {
    return 'Petak $n: kosong, tanam benih';
  }

  @override
  String fdPlotLockedLabel(String n, String level, String price) {
    return 'Petak $n: terkunci, perlu Bertani $level dan $price Batu Roh';
  }

  @override
  String lfSourceFields(String level) {
    return 'Ladang Roh · Bertani $level';
  }

  @override
  String lfKarmaSplit(String qi, String body) {
    return '$qi Qi · $body Tubuh';
  }

  @override
  String bvHealerPet(String name) {
    return 'Pet penyembuh: $name';
  }

  @override
  String bvHealerHeals(String perMin) {
    return 'Pet memulihkan ~$perMin HP/mnt saat bertarung dan menunda mundurmu.';
  }

  @override
  String get bvHealerNoneYet =>
      'Pasang penyembuh (Kelinci Giok, Anak Paus Bintang) di slot aktif: ia memulihkan saat bertarung dan menunda mundurmu.';

  @override
  String get bvRetreatToast => 'HP rendah · mundur';

  @override
  String get bvRetreatToastLabel => 'HP rendah, mundur untuk memulihkan';

  @override
  String get pvRecovering => 'Memulihkan';

  @override
  String get pvResting => 'Beristirahat';

  @override
  String get pvToBattle => 'Bertarung!';

  @override
  String rcBackAt(String pct) {
    return 'Bertarung lagi di $pct%';
  }

  @override
  String get rcReady => 'Kembali bertarung!';

  @override
  String rcLabel(String now, String pct) {
    return 'Memulihkan, HP $now%, bertarung lagi di $pct%';
  }

  @override
  String rcResume(String pct) {
    return 'Lanjut $pct%';
  }

  @override
  String biBossOf(String place) {
    return 'Bos $place';
  }

  @override
  String biGuardianOf(String place) {
    return 'Penjaga $place';
  }

  @override
  String get biTapSkip => 'Ketuk untuk lewati';

  @override
  String biLabel(String boss, String title) {
    return '$boss muncul. $title';
  }

  @override
  String get seCloudGuest => 'Tamu · tautkan untuk menjaga progres';

  @override
  String get seCloudOffline => 'offline';

  @override
  String seCloudLinked(String ago) {
    return 'Tertaut · Google · $ago';
  }

  @override
  String get seCloudNow => 'baru saja';

  @override
  String seCloudMin(int n) {
    return '$n mnt lalu';
  }

  @override
  String get seCloudWaiting => 'segera disimpan';

  @override
  String get seLinked => 'Tertaut';

  @override
  String get seLinkDone => 'Tertaut ke Google';

  @override
  String get seLinkFailed => 'Masuk Google gagal';

  @override
  String get seCloudFoundTitle => 'Simpanan awan ditemukan';

  @override
  String seCloudFoundBody(String realm, String hours) {
    return 'Akun Google ini sudah punya kultivator: $realm · $hours jam bermain. Muat? Ini menggantikan progres di perangkat ini.';
  }

  @override
  String get seLoadCloud => 'Muat simpanan awan';

  @override
  String get seKeepDevice => 'Pakai perangkat ini';

  @override
  String get seKeepDeviceNote =>
      'Memakai progres perangkat ini menimpa simpanan awan.';

  @override
  String get seDelete => 'Hapus akun';

  @override
  String get seDeleteSub => 'permanen';

  @override
  String get seDeleteTitle => 'Hapus akun?';

  @override
  String get seDeleteBody =>
      'Kultivatormu, simpanan awanmu, dan akunmu dihapus selamanya. Pembelian tetap di akun Google Play-mu dan bisa dipulihkan. Ini tak bisa dibatalkan.';

  @override
  String get seDeleteConfirm => 'Hapus selamanya';

  @override
  String get seDeleteFailed => 'Server tak terjangkau. Coba lagi saat online.';

  @override
  String get seCancel => 'Batal';

  @override
  String get shAdNone => 'Iklan belum tersedia. Coba lagi sebentar lagi.';

  @override
  String get sePrivacyBody =>
      'Baca cara kami mengelola datamu, atau ubah tujuan iklan yang kau izinkan.';

  @override
  String get seAdChoices => 'Pilihan privasi iklan';

  @override
  String get seReadPolicy => 'Baca kebijakan';

  @override
  String get seOpenFailed => 'Halaman tak bisa dibuka';

  @override
  String get btBreaking => 'Menerobos';

  @override
  String get btHalfway => 'Separuh jalan!';

  @override
  String get btFlavor1 => 'Qi terhimpun di dantian…';

  @override
  String get btFlavor2 => 'Meridian menegang…';

  @override
  String get btFlavor3 => 'Sekat menipis…';

  @override
  String get btFlavor4 => 'Sekat bergetar!';

  @override
  String get btFlavor5 => 'SEKARANG!';

  @override
  String get btFlavorB1 => 'Darah bergolak di tubuh…';

  @override
  String get btFlavorB2 => 'Tulang dan otot menegang…';

  @override
  String get btYourQi => 'Qi-mu';

  @override
  String get btYourHp => 'HP-mu';

  @override
  String get btHoldStop => 'tahan untuk berhenti';

  @override
  String get btRunSuccess => 'Terobosan!';

  @override
  String get btContinue => 'Lanjut';

  @override
  String get btAgain => 'Lagi';

  @override
  String get btRecover => 'Pulihkan';

  @override
  String get btGainAtk => 'ATK';

  @override
  String get btGainQi => 'Laju Qi';

  @override
  String get btGainHp => 'HP';

  @override
  String get btGainDef => 'DEF';

  @override
  String get btGainTemper => 'Tempaan';

  @override
  String get btFailQiLbl => 'Qi terkuras habis';

  @override
  String get btFailQiTitle => 'Penyimpangan Qi';

  @override
  String get btFailQiLine =>
      'Sekat bertahan. Qi-mu habis dan meridianmu nyeri.';

  @override
  String get btFailHpLbl => 'Tubuh menyerah';

  @override
  String get btFailHpTitle => 'Luka Dalam';

  @override
  String get btFailHpLine => 'Tubuh menyerah sebelum sekatnya.';

  @override
  String get btRollLbl => 'Sekat telah pecah';

  @override
  String get btRollTitle => 'Pengadilan Langit…';

  @override
  String get btRollFailLbl => 'Pengadilan Langit';

  @override
  String get btRollFailTitle => 'Langit menolak';

  @override
  String get btRollFailLine =>
      'Separuh Qi hilang. Pencerahan membuat undian berikut lebih mungkin.';

  @override
  String get btRollFailChip => '+1 Pencerahan · pil peluang terpakai';

  @override
  String get btPillSwift => 'Napas Cepat\nkecepatan ×2';

  @override
  String get btPillSurge => 'Qi Bergelora\n+1 simpul';

  @override
  String get btPillDragon => 'Nadi Naga\nkecepatan ×3';

  @override
  String get btPillMinorQi => 'Qi Kecil\n+25% Qi';

  @override
  String get btPillQi => 'Pemulih Qi\n+50% Qi';

  @override
  String get btPillHeal => 'Penyembuh\n+30% HP';

  @override
  String get btPillGreaterHeal => 'Penyembuh Agung\n+60% HP';

  @override
  String btFailChip(String name, String n, String min) {
    return '$name ×$n · bertahan $min mnt';
  }

  @override
  String get ntChannelOffline => 'Hasil offline';

  @override
  String get ntChannelOfflineDesc =>
      'Saat waktu pergimu mencapai batas offline';

  @override
  String get ntChannelRoutine => 'Rutinitas';

  @override
  String get ntChannelRoutineDesc => 'Saat Rutinitas berhenti ketika kau pergi';

  @override
  String get ntChannelDungeon => 'Dungeon';

  @override
  String get ntChannelDungeonDesc => 'Saat jatah masuk dungeon harian kembali';

  @override
  String get ntCapTitle => 'Hasilmu sudah penuh';

  @override
  String ntCapBody(String hours) {
    return '$hours jam kultivasi terhimpun. Kembali dan ambillah.';
  }

  @override
  String get ntRoutineTitle => 'Rutinitas berhenti';

  @override
  String ntRoutineBody(String name) {
    return '$name telah selesai. Kultivatormu menanti perintah baru.';
  }

  @override
  String get ntDungeonTitle => 'Jatah dungeon terisi';

  @override
  String ntDungeonBody(String name) {
    return 'Jatah baru menanti di $name.';
  }

  @override
  String get seNotifyDungeon => 'Jatah dungeon terisi';

  @override
  String get tuTipNotify => 'Rutinitas berjalan saat kau pergi';

  @override
  String get tuNotifyMe => 'Beri tahu aku';

  @override
  String mpAboutLine(String band, String n) {
    return '$band · $n peta';
  }

  @override
  String mpAboutBoss(String boss, String state) {
    return 'Bos $boss · $state';
  }

  @override
  String mpAboutGround(String kind, String name, String mult, String sealed) {
    return '$kind: $name $mult$sealed';
  }

  @override
  String get mpAboutRule =>
      'Kekalahan pertama bos membuka negeri berikut dan satu tanah kultivasi. Tiap tanah berlaku mulai ranah minimumnya.';

  @override
  String get mpAddedRoutine => 'Ditambahkan ke Rutinitas';

  @override
  String get mpRoutineFull => 'Tak ada langkah Rutinitas kosong';

  @override
  String get hpGrowQ => 'Bagaimana aku jadi lebih kuat?';

  @override
  String get hpGrowA =>
      'Kultivasi untuk menghimpun Qi, Latihan untuk menempa tubuh, dan Bertarung untuk Batu Roh dan perlengkapan. Rutinitas bisa berganti di antaranya untukmu.';

  @override
  String get hpTapQ => 'Apakah mengetuk membantu?';

  @override
  String get hpTapA =>
      'Ya. Tiap ketukan pada kultivatormu memberi satu detik laju saat ini, hingga 10 ketukan per detik.';

  @override
  String get hpBreakQ => 'Bagaimana terobosan bekerja?';

  @override
  String get hpBreakA =>
      'Ketuk plakat di bawah namamu untuk melihat biaya berikut, dibayar dari Qi-mu (atau HP untuk tubuh). Kau bisa merangkai beberapa beruntun.';

  @override
  String get hpBattleQ => 'Apa itu titik mundur?';

  @override
  String get hpBattleA =>
      '% HP saat kultivatormu berhenti bertarung dan berlatih memulihkan diri. Atur di pengaturan Tempur. Mundur menjaga progres zona; kalah mereset ke 0/20.';

  @override
  String get hpAwayQ => 'Apa yang terjadi saat aku pergi?';

  @override
  String hpAwayA(String hours) {
    return 'Aktivitas atau Rutinitasmu terus berjalan hingga $hours jam. Kembali untuk mengambil hasilnya.';
  }

  @override
  String get hpInjuryQ => 'Mengapa aku terluka?';

  @override
  String get hpInjuryA =>
      'Terobosan gagal atau kalah bertarung bisa meninggalkan Penyimpangan Qi atau Luka Dalam. Tiap tumpukan memperlambat Qi atau Tempaan 20% hingga sembuh. Pil Pemulih Meridian menyembuhkannya.';

  @override
  String get hpRebirthQ => 'Kapan sebaiknya Lahir Ulang?';

  @override
  String get hpRebirthA =>
      'Mulai Inti Emas kau bisa memulai hidup baru dengan pengali Qi dan tubuh yang menetap. Lahir Ulang saat kemajuan merayap.';

  @override
  String get hpSaveQ => 'Bagaimana menjaga progresku?';

  @override
  String get hpSaveA =>
      'Tautkan Google di Pengaturan › Akun. Simpananmu lalu ikut ke ponsel baru.';

  @override
  String get spBody =>
      'Tersangkut, menemukan bug, atau kehilangan progres? Surati kami dan sertakan ID pemainmu.';

  @override
  String spPlayerId(String id) {
    return 'ID pemain $id';
  }

  @override
  String get spEmail => 'Kirim email';

  @override
  String get spCopyId => 'Salin ID pemain';

  @override
  String spNoMail(String email) {
    return 'Aplikasi email tak ditemukan. Tulis ke $email.';
  }

  @override
  String get crGame => 'Idle Cultivation';

  @override
  String get crBy => 'Game oleh Aimtera Labs';

  @override
  String get crEngine => 'Dibuat dengan Flutter dan Flame.';

  @override
  String get crAudio => 'Musik dan suara disintesis sendiri.';

  @override
  String get crFonts =>
      'Font: Baloo 2, Nunito, Ma Shan Zheng, Noto Sans SC dan ZCOOL KuaiLe, di bawah SIL Open Font License.';

  @override
  String get crLicences => 'Lisensi';

  @override
  String get seLanguageDevice => 'Bahasa perangkat';

  @override
  String get seLanguageNote => 'Bahasa lain segera hadir.';

  @override
  String get lfFiltersBody =>
      'Pilih semua memilih kelangkaan ini. Item terkunci dan terpakai tak pernah dipilih.';

  @override
  String lfFilterRarityLabel(String rarity, String n, String state) {
    return '$rarity, $n item, $state';
  }

  @override
  String get btSealed => 'tersegel';

  @override
  String btSealedLine(String realm, String peak) {
    return '<b>$realm tersegel.</b> $peak adalah puncak versi ini.';
  }

  @override
  String btIfSucceedsMirror(String trib, String pct) {
    return '<r>Jika berhasil: Tribulasi $trib</r> menyusul: bayangan cermin dirimu dengan $pct stat-mu, tanpa petir. Ia meniru <b>HP saat ini</b>.';
  }

  @override
  String btParalysisFrom(String n, String p) {
    return ' (sejak sambaran $n, Lumpuh memotong penyembuhan $p)';
  }

  @override
  String btGateItem(String name, String n, String source) {
    return '<b>$name ×$n</b> <s>$source</s>';
  }

  @override
  String bsSealedChanges(String stage) {
    return '$stage adalah puncak tubuh di versi ini.';
  }

  @override
  String get bsVisualJade => 'Kilau hijau-putih tampak di kulit.';

  @override
  String get bsVisualGolden => 'Kulit berpendar emas saat berlatih.';

  @override
  String bsSourceMiningOnly(String lvl) {
    return 'Menambang $lvl';
  }

  @override
  String get ruResist => 'Tahan';

  @override
  String get tribDemonEye => 'iblis hati';

  @override
  String get tribDemonEyeLabel =>
      'Ujian Iblis Hati: bayangan cermin dirimu, tanpa petir';

  @override
  String get tribDemonGlyph => '心魔';

  @override
  String tribParalysisA(String range) {
    return 'Sambaran $range · Lumpuh';
  }

  @override
  String tribParalysisB(String p) {
    return '−$p penyembuhan hingga akhir';
  }

  @override
  String tribParalysisLine(String range, String p) {
    return 'Sambaran $range meninggalkan Lumpuh: −$p penyembuhan hingga akhir pertarungan';
  }

  @override
  String get tribDemonLabel => 'Stat-mu melawan iblis hatimu';

  @override
  String get tribDemonAsks => 'Iblis hatimu';

  @override
  String get tribDemonYou => 'Kau';

  @override
  String get tribDemonIt => 'Ia';

  @override
  String tribDemonWardOn(String p) {
    return 'Penangkal Iblis Hati: HP-nya −$p';
  }

  @override
  String tribDemonWardNone(String p) {
    return 'tanpa Pil Penangkal (−$p HP-nya)';
  }

  @override
  String tribDemonTimes(String win, String fall) {
    return 'kau mematahkannya dalam $win, ia mematahkanmu dalam $fall';
  }

  @override
  String get tribNever => 'tak pernah';

  @override
  String get f22Paralysis => 'Lumpuh';

  @override
  String f22ParalysisSub(String p) {
    return '−$p penyembuhan';
  }

  @override
  String f22ParalysisLabel(String p) {
    return 'Lumpuh: penyembuhan −$p hingga akhir pertarungan';
  }

  @override
  String get f22Demon => 'Iblis Hati';

  @override
  String get f22DemonLabel => 'Iblis hatimu, cermin gelap dirimu';

  @override
  String f22HeroDuelLabel(String name) {
    return '$name menghadapi iblis hati';
  }

  @override
  String f22DemonBarLabel(String hp, String max, String phase, String of) {
    return 'HP iblis hati $hp dari $max, bar $phase dari $of';
  }

  @override
  String get f22Phase => 'Bar';

  @override
  String get f22PhaseSeal => '破';

  @override
  String f22PhaseBeat(String n, String of) {
    return 'Bar $n dari $of';
  }

  @override
  String get f22BarBroken => 'pecah';

  @override
  String get f22BarNow => 'kini';

  @override
  String get f22BarAhead => 'berikut';

  @override
  String get f22WardShort => 'Pil Penangkal';

  @override
  String f22WardSub(String p) {
    return 'HP-nya −$p';
  }

  @override
  String f22DemonTimes(String win, String fall) {
    return 'ia pecah dalam <v>$win</v> · kau dalam $fall';
  }

  @override
  String f22WonDemon(String realm) {
    return 'Hatimu tak goyah · $realm terbuka';
  }

  @override
  String f22FooterDemon(String realm) {
    return 'Patahkan iblis hatimu dan $realm terbuka · Langit mengadilimu seorang, pet menunggu di bawah';
  }

  @override
  String get f22Dodge => 'Elak';

  @override
  String exerciseAtChip(String stage) {
    return '$stage';
  }

  @override
  String get exercisePrev => 'Latihan sebelumnya';

  @override
  String get exerciseNext => 'Latihan lainnya';

  @override
  String chMethod2Locked(String realm, String share) {
    return 'Slot metode kedua (efek $share), terkunci hingga $realm 1';
  }

  @override
  String chMethod2Empty(String share) {
    return 'Slot metode kedua, efek $share, kosong: pilih metode';
  }

  @override
  String chMethod2Label(String name, String share) {
    return 'Slot metode kedua: $name dengan efek $share';
  }

  @override
  String get chMethod2NoneKnown =>
      'Pelajari metode kedua untuk mengisi slot ini';

  @override
  String chMethod2Put(String share) {
    return 'Slot 2 · $share';
  }

  @override
  String get chMethod2In => 'Di slot 2';

  @override
  String get chMethod2Remove => 'Keluarkan dari slot 2';

  @override
  String tribResistStages(String n, String p) {
    return 'Tahap tubuh ×$n $p';
  }

  @override
  String get tribSurvivalNow =>
      'Peluang selamat dari HP <r>saat ini</r>. HP penuh tak akan menaikkannya.';

  @override
  String get lgDialog => 'Hadiah login';

  @override
  String get lgReady => 'Hadiah login, hadiah hari ini siap';

  @override
  String get lgNewcomerTitle => 'Sambutan Pendatang';

  @override
  String get lgMonthlyTitle => 'Absen Bulanan';

  @override
  String lgNewcomerSub(String d) {
    return 'TUJUH HARI HADIAH · HARI $d / 7';
  }

  @override
  String lgMonthlySub(String c, String d) {
    return 'PUTARAN $c · HARI $d / 28';
  }

  @override
  String get lgNewcomerLine =>
      'Satu hadiah untuk tiap hari kamu login. Hari yang terlewat tetap menunggu.';

  @override
  String get lgMonthlyLine =>
      'Satu hari per login. Hari terlewat tak pernah mengulang.';

  @override
  String lgChoiceLine(String n) {
    return 'Hari terakhir bulan ini: pilih satu, plus Giok ×$n.';
  }

  @override
  String lgDay(String d) {
    return 'Hari $d';
  }

  @override
  String get lgToday => 'Hari ini';

  @override
  String get lgClaimed => 'Diklaim';

  @override
  String get lgGrandGift => 'HADIAH BESAR';

  @override
  String lgDay7Line(String n) {
    return 'Jian Bumi tingkatmu dan $n Giok';
  }

  @override
  String lgClaimDay(String d) {
    return 'Klaim Hari $d';
  }

  @override
  String lgNextIn(String t) {
    return 'Hadiah berikut $t';
  }

  @override
  String get lgNewcomerFoot =>
      'Setelah hari 7 dimulai kalender Bulanan 28 hari.\nJuga bisa dibuka dari tombol kalender di Misi.';

  @override
  String get lgMonthlyFoot =>
      'Hari 7, 14, 21 dan 28 adalah hari besar. Hari 28: pilih\nTelur Binatang Roh atau jubah yang belum kamu punya.';

  @override
  String get lgChoiceFoot =>
      'Jubahnya pewarna Giok atau set jubah pertama yang belum kamu punya.\nBesok putaran baru mulai dari hari 1.';

  @override
  String lgTodayDay(String d) {
    return 'HARI INI · HARI $d';
  }

  @override
  String lgTomorrowDay(String d) {
    return 'BESOK · HARI $d';
  }

  @override
  String lgNextBig(String d, String r) {
    return 'Hari besar berikut: hari $d · $r';
  }

  @override
  String get lgBigToday =>
      'Hari besar: hari 7, 14, 21 dan 28 memberi paling banyak.';

  @override
  String get lgPick => 'Pilih';

  @override
  String get lgOr => 'atau';

  @override
  String get lgChoiceGroup => 'Pilihan hari 28';

  @override
  String lgDyeName(String name) {
    return 'Pewarna $name';
  }

  @override
  String get lgStonesPills => 'Batu, Pil Qi';

  @override
  String get lgSpiritBoots => 'Sepatu Roh';

  @override
  String get lgEarthJian => 'Jian Bumi';

  @override
  String get lgInsight => 'Pencerahan';

  @override
  String get lgJade => 'Giok';

  @override
  String get bfTitle => 'Buff aktif';

  @override
  String bfChipLabel(int n, String time) {
    return '$n buff aktif, yang terdekat habis dalam $time. Lihat semua';
  }

  @override
  String bfEffect(String v, String stat) {
    String _temp0 = intl.Intl.selectLogic(stat, {
      'qi': 'laju Qi',
      'atk': 'ATK',
      'def': 'DEF',
      'spd': 'SPD',
      'hp': 'HP Maks',
      'all': 'semua stat',
      'critDmg': 'Dmg Krit',
      'gather': 'mengumpul',
      'fire': 'Dmg Api',
      'temper': 'Tempaan',
      'stones': 'Batu tempur',
      'life': 'kecepatan keahlian hidup',
      'other': 'bonus',
    });
    return '$v $_temp0';
  }

  @override
  String bfSource(String src) {
    String _temp0 = intl.Intl.selectLogic(src, {
      'pill': 'Pil',
      'meal': 'Hidangan',
      'boost': 'Dorongan',
      'bath': 'Rendaman',
      'card': 'Kartu',
      'other': 'Buff',
    });
    return '$_temp0';
  }

  @override
  String get bfNone => 'Tak ada buff aktif.';

  @override
  String bfRowLabel(String name, String effect, String time) {
    return '$name: $effect, sisa $time';
  }

  @override
  String get bfHeals => 'hingga pulih';

  @override
  String get bfLeftShort => 'tersisa';

  @override
  String get nameTalisman => 'Jimat Ganti Nama';

  @override
  String get rnFree => 'Ganti nama pertama gratis';

  @override
  String rnUses(String n) {
    return 'Pakai 1 Jimat Ganti Nama · kamu punya $n';
  }

  @override
  String get rnNeed => 'Perlu 1 Jimat Ganti Nama · kamu tak punya';

  @override
  String get rnBuy => 'Beli';

  @override
  String rnBuyLabel(String price) {
    return 'Beli Jimat Ganti Nama seharga $price Giok';
  }

  @override
  String get shNameDesc => 'Ganti nama sekali · pertama gratis';

  @override
  String shNameLim(String n) {
    return 'Punya $n · tanpa batas';
  }

  @override
  String get shSecOther => 'Lainnya';

  @override
  String get shHintOther => 'tetap di tiap lahir ulang';

  @override
  String tuD(String n) {
    return '${n}h';
  }

  @override
  String tuH(String n) {
    return '${n}j';
  }

  @override
  String tuM(String n) {
    return '${n}m';
  }

  @override
  String tuS(String n) {
    return '${n}d';
  }

  @override
  String tuSec(String n) {
    return '$n dtk';
  }

  @override
  String tuDH(String d, String h) {
    return '${d}h ${h}j';
  }

  @override
  String tuHM(String h, String m) {
    return '${h}j ${m}m';
  }

  @override
  String tuMS(String m, String s) {
    return '${m}m ${s}d';
  }

  @override
  String ucLoadouts(String n) {
    return 'Loadout ×$n';
  }

  @override
  String ucArtSlot(String n) {
    return 'Slot seni $n';
  }

  @override
  String get ucWorker2 => 'Pekerja ke-2';

  @override
  String get ucWorker3 => 'Slot pekerja ke-3';

  @override
  String get ucPavilion => 'Stok Paviliun';

  @override
  String ucPetSlot(String n) {
    return 'Slot pet $n';
  }

  @override
  String ucMethodSlot(String n) {
    return 'Slot metode $n';
  }

  @override
  String get ucReforge2 => 'Tempa Ulang II';

  @override
  String mpRealmRange(String a, String b) {
    return '$a hingga $b';
  }

  @override
  String lfLifeBeginsDetail(String qi, String body) {
    return 'Laju Qi $qi · Tubuh $body';
  }

  @override
  String dnSurgeOf(String elem) {
    return 'Lonjakan $elem';
  }

  @override
  String dnHpPct(String pct) {
    return '$pct% HP';
  }

  @override
  String gnInsight(String n) {
    return '+$n Pencerahan';
  }

  @override
  String gnKarma(String n) {
    return '+$n Karma';
  }

  @override
  String gnItem(String n, String name) {
    return '+$n $name';
  }
}
