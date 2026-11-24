// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class L10nEs extends L10n {
  L10nEs([String locale = 'es']) : super(locale);

  @override
  String get lcTitle => 'Idle Cultivation';

  @override
  String get lcTagline => 'VUELVE A SER EL MÁS FUERTE';

  @override
  String get lcBanner => '聚气 · Reuniendo qi';

  @override
  String get lcStatusSave => 'Recordando tu sendero…';

  @override
  String get lcStatusScene => 'Abriendo los meridianos…';

  @override
  String get lcStatusScreen => 'Haciendo circular el qi…';

  @override
  String get lcStatusSound => 'Afinando el guqin…';

  @override
  String get lcStatusDone => 'Qi reunido';

  @override
  String get lcStatusSlow => 'Aún reuniendo… conexión lenta';

  @override
  String get lcStatusFailed => 'No se puede llegar a la secta';

  @override
  String get lcRetry => 'Reintentar';

  @override
  String lcLoadingLabel(String pct) {
    return 'Cargando, $pct por ciento';
  }

  @override
  String get lcTipSeal => '诀';

  @override
  String get lcTip1 =>
      'Cada toque es un segundo de meditación. Toca a menudo y cultiva más rápido.';

  @override
  String get lcTip2 =>
      'Gana 20 combates para superar una zona. Superar la Zona 3 hace salir al jefe.';

  @override
  String get lcTip3 =>
      'Perder un combate reinicia la zona a 0/20. Retirarte conserva tu progreso.';

  @override
  String lcTip4(String h, String cave) {
    return 'Lejos del juego, sigues cultivando hasta $h horas ($cave con la Cueva Inmortal).';
  }

  @override
  String get lcTip5 =>
      'Un avance fallido te da Iluminación, y el siguiente intento tiene más probabilidad de éxito.';

  @override
  String get lcTip6 =>
      'Un mejor Lugar de Cultivo multiplica tu Qi. Elige uno en el mapa.';

  @override
  String get lcTip7 =>
      'Entrenar templa el cuerpo: cada nueva capa aumenta tus PV.';

  @override
  String get lcTip8 =>
      'Fija una Rutina y tu cultivador lucha, entrena y descansa sin ti.';

  @override
  String get lcEnterGlyph => '入定';

  @override
  String get lcEnter => 'Toca para entrar';

  @override
  String get lcEnterLabel => 'Toca para entrar al juego';

  @override
  String lcVersion(String version) {
    return 'v$version';
  }

  @override
  String get lfBack => 'Atrás';

  @override
  String get lfAdviceCeiling => 'Excelente · estás en la cima de esta versión';

  @override
  String get lfBackWorkers => 'Volver a Ayudantes';

  @override
  String lfMinutes(String n) {
    return '$n min';
  }

  @override
  String lfHoursMinutes(String h, String m) {
    return '${h}h ${m}m';
  }

  @override
  String lfHours(String n) {
    return '$n h';
  }

  @override
  String lfLv(String n) {
    return 'Nv. $n';
  }

  @override
  String get lfWorkersTitle => 'Ayudantes';

  @override
  String lfBusyCount(String busy, String total) {
    return '$busy / $total';
  }

  @override
  String get lfBusy => 'ocupados';

  @override
  String get lfOffline => 'Sin conexión';

  @override
  String get lfCap => 'tope';

  @override
  String get lfLifeSkills => 'Oficios';

  @override
  String get lfWorkersFooter =>
      'Los ayudantes siguen trabajando hagas lo que hagas. Toca un oficio para elegir su nodo o receta.';

  @override
  String get lfImmortalCave => 'Cueva Inmortal';

  @override
  String lfReachRealm(String realm) {
    return 'Alcanza $realm';
  }

  @override
  String lfWorkerLockedLabel(String n, String realm) {
    return 'Ayudante $n: bloqueado, se desbloquea en $realm';
  }

  @override
  String lfWorkerLockedCaveLabel(String n, String realm) {
    return 'Ayudante $n: bloqueado, se desbloquea en $realm, o antes con la Cueva Inmortal';
  }

  @override
  String lfWorkerN(String n) {
    return 'Ayudante $n';
  }

  @override
  String get lfWorker2Desc =>
      'Un segundo par de manos para un nodo o una receta';

  @override
  String get lfWorker3Desc =>
      'Un tercer par de manos para un nodo o una receta';

  @override
  String get lfWorker4Desc =>
      'La Cueva Inmortal añade un ayudante en cualquier reino';

  @override
  String get lfOrImmortalCave => 'o Cueva Inmortal ›';

  @override
  String get lfWorkerIdleDesc => 'Inactivo · elige un nodo o una receta';

  @override
  String get lfWorkerIdleOut => 'Toca para poner a trabajar a este ayudante';

  @override
  String lfQueueOf(String n, String max) {
    return 'cola $n/$max';
  }

  @override
  String get lfRareYield => 'botín raro';

  @override
  String get lfMainYield => 'botín principal';

  @override
  String lfPerHourOut(String n, String item, String xp) {
    return '≈$n $item/h · $xp EXP/h';
  }

  @override
  String lfFurnaceTime(String mult) {
    return 'Horno $mult';
  }

  @override
  String lfNextJob(String name) {
    return 'sig. $name';
  }

  @override
  String lfPillsOut(String n, String xp, String pct) {
    return '≈$n píldoras/h · $xp EXP/h · $pct% éxito';
  }

  @override
  String lfCraftsOut(String n, String xp) {
    return '≈$n/h · $xp EXP/h';
  }

  @override
  String lfWorkerBusyLabel(String n, String job, String out) {
    return 'Ayudante $n: $job, $out. Toca para reasignar';
  }

  @override
  String lfWorkerIdleLabel(String n) {
    return 'Ayudante $n: inactivo. Toca para darle una tarea';
  }

  @override
  String get lfFarming => 'Labranza';

  @override
  String lfFieldsReady(String n) {
    return 'Campos · $n listos';
  }

  @override
  String get lfIdle => 'Inactivo';

  @override
  String lfOpensLater(String name) {
    return '$name se abre en la v1.0';
  }

  @override
  String lfSkillRowLabel(String name, String level, String status) {
    return '$name, nivel $level, $status';
  }

  @override
  String get lfMiningTitle => 'Minería';

  @override
  String lfXpOf(String into, String next) {
    return '$into / $next EXP';
  }

  @override
  String lfXpPerSwing(String xp) {
    return '+$xp / golpe';
  }

  @override
  String get lfMastery => 'Maestría';

  @override
  String lfPerksAt(String a, String b, String c, String d) {
    return 'ventajas en $a · $b · $c · $d';
  }

  @override
  String get lfFocus => 'Enfoque';

  @override
  String get lfFocusMainLabel => 'Enfocar en el botín principal';

  @override
  String get lfFocusRareLabel => 'Enfocar en el botín raro';

  @override
  String get lfFocusNeedsJob => 'Asigna primero un ayudante';

  @override
  String get lfMiningNow => 'Minando…';

  @override
  String get lfMine => 'Minar';

  @override
  String lfMiningBigLabel(String node, String n) {
    return 'Minando $node con el Ayudante $n. Toca para parar';
  }

  @override
  String lfMineBigLabel(String node) {
    return 'Empezar a minar $node';
  }

  @override
  String get lfQueue => 'Cola';

  @override
  String lfQueueLabel(String n, String max) {
    return 'Cola de tareas, $n de $max';
  }

  @override
  String get lfQueueEmpty => 'La cola está vacía';

  @override
  String lfQueueList(String n, String max, String jobs) {
    return 'Cola $n/$max: $jobs';
  }

  @override
  String lfStonesN(String n) {
    return '$n Piedras Espirituales';
  }

  @override
  String lfActiveNodeLabel(String node, String n) {
    return 'Nodo activo: $node, Ayudante $n';
  }

  @override
  String lfActiveNodeIdleLabel(String node) {
    return 'Mejor nodo: $node, sin ayudante';
  }

  @override
  String lfNodeLevel(String n) {
    return 'Nodo Nv. $n';
  }

  @override
  String lfSwingLine(String base, String now, String tool) {
    return 'Golpe $base → <b>$now</b> con $tool';
  }

  @override
  String lfOrePerHour(String n, String ore) {
    return '≈$n $ore / h';
  }

  @override
  String lfRareChance(String item, String pct) {
    return '$item $pct';
  }

  @override
  String lfXpPerHour(String n) {
    return '$n EXP / h';
  }

  @override
  String get lfRareSwitchLabel => 'Botín raro: ×2 botín raro, −40% mineral';

  @override
  String get lfRareYieldCap => 'Botín raro';

  @override
  String get lfMainYieldCap => 'Botín principal';

  @override
  String lfFocusRule(String mult, String cut) {
    return 'raro ×$mult · mineral −$cut%';
  }

  @override
  String lfNextTool(String n) {
    return 'Sig.: Forja $n';
  }

  @override
  String get lfMiningNowChip => 'Minando';

  @override
  String get lfQueuedChip => 'En cola';

  @override
  String lfQueuedN(String n) {
    return 'En cola ×$n';
  }

  @override
  String lfNodeMetaOpen(
    String lv,
    String secs,
    String xp,
    String rare,
    String pct,
  ) {
    return 'Nv. $lv · $secs · $xp EXP · raro: $rare $pct';
  }

  @override
  String lfNodeMetaLocked(String ore, String secs, String xp) {
    return '$ore · $secs · $xp EXP';
  }

  @override
  String lfPerHourShort(String n) {
    return '≈$n / h';
  }

  @override
  String lfMiningLevel(String n) {
    return 'Minería $n';
  }

  @override
  String lfNodeLabel(
    String node,
    String lv,
    String secs,
    String n,
    String ore,
  ) {
    return '$node, nivel $lv, $secs, unos $n $ore por hora';
  }

  @override
  String lfNodeLockedLabel(String node, String lv) {
    return '$node, bloqueado, requiere Minería $lv';
  }

  @override
  String lfQueuedToast(String node) {
    return '$node ×200 en cola';
  }

  @override
  String lfQueueFull(String max) {
    return 'Cola llena ($max)';
  }

  @override
  String lfPerkDouble(String pct) {
    return 'Mineral doble $pct%';
  }

  @override
  String lfPerkBonus(String pct) {
    return 'Piedras extra $pct%';
  }

  @override
  String lfPerkFast(String pct) {
    return '−$pct% tiempo de golpe';
  }

  @override
  String lfPerkReached(String lv, String perk) {
    return '$lv · $perk';
  }

  @override
  String get lfMealChip => 'Comida';

  @override
  String get lfWoodcuttingTitle => 'Tala';

  @override
  String get lfFishingTitle => 'Pesca';

  @override
  String get lfCookingTitle => 'Cocina';

  @override
  String lfXpPerChop(String xp) {
    return '+$xp / hachazo';
  }

  @override
  String lfXpPerCast(String xp) {
    return '+$xp / lance';
  }

  @override
  String lfXpPerDish(String xp) {
    return '+$xp / plato';
  }

  @override
  String get lfChop => 'Talar';

  @override
  String get lfChopping => 'Talando…';

  @override
  String get lfFish => 'Pescar';

  @override
  String get lfFishingNow => 'Pescando…';

  @override
  String lfGatherOnLabel(String node, String n) {
    return '$node con el Ayudante $n. Toca para parar';
  }

  @override
  String lfGatherStartLabel(String node) {
    return 'Empezar en $node';
  }

  @override
  String lfTreeLevel(String n) {
    return 'Árbol Nv. $n';
  }

  @override
  String lfSpotLevel(String n) {
    return 'Lugar Nv. $n';
  }

  @override
  String lfChopLine(String base, String now, String tool) {
    return 'Hachazo $base → <b>$now</b> con $tool';
  }

  @override
  String lfCastLine(String base, String now, String tool) {
    return 'Lance $base → <b>$now</b> con $tool';
  }

  @override
  String get lfRareSwitchLabelAny =>
      'Botín raro: ×2 botín raro, −40% botín principal';

  @override
  String lfFocusRuleWood(String mult, String cut) {
    return 'raro ×$mult · troncos −$cut%';
  }

  @override
  String lfFocusRuleFish(String mult, String cut) {
    return 'raro ×$mult · peces −$cut%';
  }

  @override
  String get lfChoppingNowChip => 'Talando';

  @override
  String get lfFishingNowChip => 'Pescando';

  @override
  String lfWoodcuttingLevel(String n) {
    return 'Tala $n';
  }

  @override
  String lfFishingLevel(String n) {
    return 'Pesca $n';
  }

  @override
  String lfCookingLevel(String n) {
    return 'Cocina $n';
  }

  @override
  String lfNodeLockedSkillLabel(String node, String skill, String lv) {
    return '$node, bloqueado, requiere $skill $lv';
  }

  @override
  String lfPerkDoubleLogs(String pct) {
    return 'Troncos dobles $pct%';
  }

  @override
  String lfPerkSeasoned(String pct) {
    return 'Madera curada +$pct% combustible';
  }

  @override
  String lfPerkFastAction(String pct) {
    return '−$pct% tiempo de acción';
  }

  @override
  String lfPerkPearls(String pct) {
    return '+$pct% perlas';
  }

  @override
  String lfPerkDoubleCatch(String pct) {
    return 'Captura doble $pct%';
  }

  @override
  String lfPerkCookTwo(String pct) {
    return 'Cocina 2 · $pct%';
  }

  @override
  String lfPerkMealTime(String pct) {
    return 'Comidas +$pct% tiempo';
  }

  @override
  String lfPerkCookFast(String pct) {
    return '−$pct% tiempo de cocción';
  }

  @override
  String get lfAxe => 'Hacha';

  @override
  String get lfRod => 'Caña';

  @override
  String lfToolTraitChop(String pct) {
    return '−$pct% tiempo de hachazo';
  }

  @override
  String lfToolTraitCast(String pct) {
    return '−$pct% tiempo de lance';
  }

  @override
  String lfBurnShort(String pct) {
    return 'quema $pct';
  }

  @override
  String lfSkillOpensAt(String name, String when) {
    return '$name · $when';
  }

  @override
  String get lfMeals => 'Comidas';

  @override
  String get lfPetFood => 'Comida de mascota';

  @override
  String get lfNoMeal => 'Sin comida';

  @override
  String get lfNoMealLabel => 'Ninguna comida activa';

  @override
  String lfMealNowLabel(String name, String left) {
    return 'Comida activa: $name, quedan $left';
  }

  @override
  String get lfEat => 'Comer';

  @override
  String lfEatLabel(String name) {
    return 'Comer $name';
  }

  @override
  String get lfNoMealToEat => 'No hay comida en la bolsa · cocina una';

  @override
  String get lfCook => 'Cocinar';

  @override
  String get lfCookingNow => 'Cocinando…';

  @override
  String lfCookOnLabel(String name, String n) {
    return 'Cocinando $name con el Ayudante $n. Toca para parar';
  }

  @override
  String lfCookStartLabel(String name) {
    return 'Cocinar $name hasta agotar los ingredientes';
  }

  @override
  String lfCookMissing(String n, String item) {
    return 'Faltan $n $item';
  }

  @override
  String lfPetXp(String n) {
    return '+$n EXP de mascota';
  }

  @override
  String lfRecipeLevel(String n) {
    return 'Receta Nv. $n';
  }

  @override
  String lfCookLine(String base, String now, String burn) {
    return 'Cocción $base → <b>$now</b> · quema $burn';
  }

  @override
  String lfCookMeta(String lv, String secs, String gives) {
    return 'Nv. $lv · $secs · $gives';
  }

  @override
  String get lfOpensLaterShort => 'Se abre más tarde';

  @override
  String lfOwnedN(String n) {
    return '×$n';
  }

  @override
  String get lfCookingNowChip => 'Cocinando';

  @override
  String lfCookRowLabel(String name, String lv, String gives, String n) {
    return '$name, nivel $lv, $gives, tienes $n';
  }

  @override
  String lfCookRowLockedLabel(String name, String lv) {
    return '$name, bloqueado, requiere Cocina $lv';
  }

  @override
  String get lfAlchemyTitle => 'Alquimia';

  @override
  String lfFurnaceLabel(
    String name,
    String success,
    String shift,
    String time,
  ) {
    return '$name: +$success% éxito, +$shift% calidad, tiempo $time';
  }

  @override
  String lfFurnaceUpgradeLabel(String name, String stones) {
    return 'Mejorar al $name por $stones Piedras Espirituales';
  }

  @override
  String get lfFurnaceIdle => 'El horno está inactivo';

  @override
  String lfBrewingLabel(String name, String done, String target, String left) {
    return 'Elaborando: $name, $done de $target, quedan $left';
  }

  @override
  String get lfFuel => 'Combustible';

  @override
  String lfFuelBonus(String success, String shift) {
    return '+$success% / +$shift%';
  }

  @override
  String lfFuelLabel(String state, String wood, String n) {
    return 'Combustible auto. $state: $wood ×$n por tanda';
  }

  @override
  String get lfOn => 'activado';

  @override
  String get lfOff => 'desactivado';

  @override
  String get lfNoFuel => 'No hay leña en la bolsa';

  @override
  String lfFuelLine(String wood, String n, String left) {
    return '$wood ×$n por tanda · quedan $left';
  }

  @override
  String lfRecipeLabel(String name, String n) {
    return '$name, tienes $n';
  }

  @override
  String lfRecipeLockedLabel(String name, String level) {
    return '$name, requiere Alquimia $level';
  }

  @override
  String get lfBrewingTag => 'Elaborando';

  @override
  String lfSelectedRecipeLabel(String name) {
    return 'Receta elegida: $name';
  }

  @override
  String lfGateTag(String from, String to) {
    return 'Umbral · $from 9 → $to';
  }

  @override
  String lfXpPlus(String n) {
    return '+$n EXP';
  }

  @override
  String get lfSuccess => 'éxito';

  @override
  String lfSrcBase(String n) {
    return '$n base';
  }

  @override
  String lfSrcLevel(String n) {
    return '$n nivel';
  }

  @override
  String lfSrcFurnace(String n) {
    return '+$n horno';
  }

  @override
  String lfSrcFuel(String n) {
    return '+$n comb.';
  }

  @override
  String get lfQuality => 'Calidad';

  @override
  String lfQualityLabel(String low, String mid, String high, String perfect) {
    return 'Prob. de calidad: Baja $low%, Media $mid%, Alta $high%, Perfecta $perfect%';
  }

  @override
  String lfLow(String n) {
    return 'Baja $n';
  }

  @override
  String lfMid(String n) {
    return 'Media $n';
  }

  @override
  String lfHigh(String n) {
    return 'Alta $n';
  }

  @override
  String lfPerfect(String n) {
    return 'Perfecta $n';
  }

  @override
  String get lfKindGate => 'Píldora de umbral';

  @override
  String get lfKindChance => 'Píldora de avance';

  @override
  String get lfKindBuff => 'Píldora de Qi';

  @override
  String get lfKindCombat => 'Píldora de combate';

  @override
  String get lfKindRestore => 'Píldora restauradora';

  @override
  String get lfKindBody => 'Píldora corporal';

  @override
  String lfSourceBoss(String boss, String map, String region) {
    return '<b>$boss</b>, $map R$region';
  }

  @override
  String lfSourceMap(String map, String region) {
    return '$map R$region';
  }

  @override
  String lfSourceNode(String node, String level) {
    return '$node · Minería $level';
  }

  @override
  String lfSourceRecipe(String level) {
    return 'Alquimia $level';
  }

  @override
  String lfNeedLine(String n, String item, String where) {
    return 'Faltan <r>$n $item</r> · $where';
  }

  @override
  String lfMissingLabel(String n, String item, String where) {
    return 'Faltan $n $item: $where. Toca para ir allí';
  }

  @override
  String lfQueueStripLabel(String n, String max) {
    return 'Cola, $n de $max tareas';
  }

  @override
  String lfQueueOfMax(String n, String max) {
    return 'Cola $n/$max';
  }

  @override
  String lfEndsIn(String time) {
    return 'termina en $time';
  }

  @override
  String get lfFewer => 'Menos';

  @override
  String get lfMore => 'Más';

  @override
  String lfBatchOf(String n, String max) {
    return 'tanda $n de $max';
  }

  @override
  String lfBatchMax(String furnace, String n) {
    return '$furnace: $n por tanda';
  }

  @override
  String get lfBrew => 'Elaborar';

  @override
  String lfBrewLabel(String name) {
    return 'Elaborar $name';
  }

  @override
  String lfBrewLockedLabel(String level) {
    return 'Elaborar: requiere Alquimia $level';
  }

  @override
  String lfBrewMissingLabel(String n) {
    return 'Elaborar: imposible, faltan $n ingredientes';
  }

  @override
  String lfNeedsAlchemy(String level) {
    return 'requiere Alquimia $level';
  }

  @override
  String get lfMissingOne => 'falta 1 ingrediente';

  @override
  String lfMissingMany(String n) {
    return 'faltan $n ingredientes';
  }

  @override
  String get lfRepeat => 'Repetir';

  @override
  String get lfRepeatLabel => 'Repetir hasta agotar los ingredientes';

  @override
  String get lfAllBusy => 'Todos los ayudantes ocupados';

  @override
  String lfAlreadyBrewing(String name) {
    return 'Ya elaborando $name';
  }

  @override
  String lfQueuedToastShort(String name) {
    return '$name en cola';
  }

  @override
  String get lfForgeTitle => 'Forja';

  @override
  String lfForgingLv(String n) {
    return 'Forja $n';
  }

  @override
  String get lfTabCraft => 'Crear';

  @override
  String get lfTabEnhance => 'Mejorar';

  @override
  String get lfTabReforge => 'Reforjar';

  @override
  String get lfTabSalvage => 'Desguazar';

  @override
  String lfGearPickLabel(String name, String enh) {
    return '$name +$enh';
  }

  @override
  String lfXpAStrike(String xp) {
    return '+$xp EXP por golpe';
  }

  @override
  String get lfNothingEquipped => 'Equipa una pieza de equipo para mejorarla.';

  @override
  String get lfDamage => 'Daño';

  @override
  String lfEnhanceFromTo(String from, String to) {
    return 'Mejorar de +$from a +$to';
  }

  @override
  String lfPipsLabel(String lvl, String next, String cap) {
    return 'Mejora +$lvl de 15, siguiente +$next, tope +$cap';
  }

  @override
  String lfCapAtPrev(String n, String realm) {
    return 'tope +$n en $realm';
  }

  @override
  String lfCapAt(String n, String realm) {
    return 'tope +$n en $realm';
  }

  @override
  String lfSelectedLabel(String name) {
    return 'Elegido: $name';
  }

  @override
  String lfRarityTier(String rarity, String tier) {
    return '$rarity · T$tier';
  }

  @override
  String lfEnhanceInfo(String pct, String share) {
    return 'Cada + añade un $pct% al bono de × Daño de la espada. Un golpe fallido conserva tu nivel: se gastan las Piedras de Refinado y vuelve la mitad de las Piedras Espirituales. Transferir mueve el + a otra pieza por el $share% de su coste.';
  }

  @override
  String get lfEnhanceInfoLabel => 'Cómo funciona la mejora';

  @override
  String lfPerMiss(String pct) {
    return '+$pct% por fallo';
  }

  @override
  String lfFailKeeps(String n) {
    return 'Fallo conserva +$n · ½ piedras de vuelta';
  }

  @override
  String get lfEquippedEnhance => 'Equipado · toca para mejorar';

  @override
  String get lfNext => 'Siguiente';

  @override
  String lfMilestoneCap(String n, String value) {
    return '+$n $value · tope';
  }

  @override
  String lfMilestoneGlow(String n, String value) {
    return '+$n $value · brillo';
  }

  @override
  String lfEnhanceRule(String pct, String n) {
    return 'Cada + añade <b>$pct%</b> al Daño ×. Un fallo conserva +$n, gasta las Piedras de Refinado y devuelve la mitad de las Piedras Espirituales.';
  }

  @override
  String lfToPlus(String n) {
    return 'A +$n';
  }

  @override
  String lfToPlusLabel(String n) {
    return 'Golpear sin parar hasta +$n o hasta agotar las Piedras de Refinado';
  }

  @override
  String get lfStrike => 'Golpear';

  @override
  String lfStrikeLabel(
    String name,
    String to,
    String stones,
    String ref,
    String pct,
  ) {
    return 'Golpear: mejorar $name a +$to por $stones Piedras Espirituales y $ref Piedras de Refinado, $pct% de éxito';
  }

  @override
  String get lfTransfer => 'Transferir';

  @override
  String lfTransferLabel(String n, String pct) {
    return 'Transferir este +$n a otra pieza por el $pct% de su coste';
  }

  @override
  String get lfStrikeShort => 'Piedras insuficientes';

  @override
  String lfStrikeOk(String name) {
    return '¡Éxito! $name';
  }

  @override
  String lfStrikeFail(String n) {
    return 'Golpe fallido · +$n';
  }

  @override
  String lfStrikesMade(String n, String lvl) {
    return '$n golpes · ahora +$lvl';
  }

  @override
  String get lfTransferTitle => 'Transferir mejora';

  @override
  String lfTransferBody(String n, String pct) {
    return 'Mueve este +$n a otra pieza de la misma ranura por el $pct% de su coste. La pieza vieja baja a +0.';
  }

  @override
  String lfTransferNone(String slot) {
    return 'No hay otro $slot en tu Bolsa por debajo de este nivel.';
  }

  @override
  String lfTransferTo(String name, String stones) {
    return 'Mover a $name por $stones Piedras Espirituales';
  }

  @override
  String lfTransferDone(String name, String n) {
    return '$name ahora es +$n';
  }

  @override
  String get lfCatSwords => 'Espadas';

  @override
  String get lfCatArmor => 'Armadura';

  @override
  String get lfCatAccessories => 'Accesorios';

  @override
  String get lfCatTools => 'Herramientas';

  @override
  String get lfPickaxe => 'Pico';

  @override
  String lfToolTrait(String pct) {
    return '−$pct% tiempo de golpe';
  }

  @override
  String get lfArmorTrait => 'Sortea su atributo principal y afijos';

  @override
  String lfRecipeHeadLabel(
    String name,
    String tier,
    String type,
    String time,
    String xp,
  ) {
    return 'Receta elegida: $name, T$tier $type, se forja en $time por $xp EXP de Forja';
  }

  @override
  String lfTierType(String tier, String type) {
    return 'T$tier · $type';
  }

  @override
  String lfCraftLockedLabel(String name, String tier, String level) {
    return '$name, T$tier, bloqueada hasta Forja $level';
  }

  @override
  String lfCraftRecipeLabel(String name, String tier) {
    return '$name, T$tier';
  }

  @override
  String get lfOwned => 'En posesión';

  @override
  String lfCraftCardLabel(String name) {
    return 'Receta: $name';
  }

  @override
  String lfTierForging(String tier, String level) {
    return 'T$tier · Forja $level';
  }

  @override
  String get lfNeeds => 'Requiere';

  @override
  String lfNeedsLabel(String list) {
    return 'Ingredientes, necesarios / tienes: $list';
  }

  @override
  String get lfRarityOdds => 'Prob. de rareza';

  @override
  String lfRarityOddsLabel(String lvl, String m, String s, String e, String h) {
    return 'Prob. de rareza con Forja $lvl: Mortal $m%, Espiritual $s%, Terrenal $e%, Celestial $h%';
  }

  @override
  String get lfForgeIdle => 'Nada forjándose';

  @override
  String lfTierLocked(String tier, String level) {
    return 'T$tier · Forja $level';
  }

  @override
  String get lfCraftRule =>
      'El Daño × sale dentro del rango de la rareza; más nivel de Forja mejora las probabilidades. Lo Inmortal nunca se forja.';

  @override
  String lfCraftQueueLabel(String n, String max) {
    return 'Cola de forja: $n de $max huecos ocupados. Añadir esta forja a la cola';
  }

  @override
  String get lfForge => 'Forjar';

  @override
  String lfForgeLabel(String name, String stones) {
    return 'Forjar un $name por $stones Piedras Espirituales';
  }

  @override
  String get lfForgeRepeatLabel =>
      'Repetir: forjar esta receta hasta agotar los ingredientes';

  @override
  String lfForgeMissing(String n, String item) {
    return 'Faltan $n $item';
  }

  @override
  String get lfSpiritStones => 'Piedras Espirituales';

  @override
  String lfForgingStarted(String name) {
    return 'Forjando $name…';
  }

  @override
  String get lfNoAffixes => 'No hay afijo que reforjar';

  @override
  String lfRerollHeadLabel(String stat, String value, String range) {
    return 'Relanzar $stat: ahora $value, el rango es $range';
  }

  @override
  String get lfNewAffix => 'nuevo afijo';

  @override
  String get lfRerollValue => 'Relanzar valor';

  @override
  String get lfRerollType => 'Relanzar tipo';

  @override
  String get lfReforgeInfo =>
      'Elige un afijo. Relanzar valor conserva su tipo y sortea un nuevo valor en el rango del nivel; Relanzar tipo saca un afijo nuevo del repertorio de la ranura. La rareza, el set, el atributo principal, el nivel de mejora y el número de atributos nunca cambian.';

  @override
  String get lfReforgeInfoLabel => 'Cómo funciona la reforja';

  @override
  String lfReforgeCardLabel(String name, String n) {
    return 'Elegido: $name, $n afijos';
  }

  @override
  String lfStatsN(String n) {
    return '$n atributos';
  }

  @override
  String lfEnhAffixes(String enh, String n) {
    return '+$enh · $n afijos';
  }

  @override
  String get lfEquippedReforge => 'Equipado · toca para reforjar';

  @override
  String lfReforge2At(String realm) {
    return 'Reforja II · $realm 1';
  }

  @override
  String get lfLastRolls => 'Últimas tiradas';

  @override
  String get lfNoRolls => 'Aún sin tiradas';

  @override
  String lfRollNow(String value) {
    return '$value · ahora';
  }

  @override
  String get lfReforgeRule =>
      'Nunca cambia la rareza, el set, el atributo principal ni el número de afijos. Relanzar tipo saca un afijo nuevo.';

  @override
  String get lfHistory => 'Historial';

  @override
  String get lfHistoryLabel => 'Historial de reforja de esta pieza';

  @override
  String lfHistoryToast(String rolls) {
    return 'Últimas tiradas: $rolls';
  }

  @override
  String get lfReforge => 'Reforjar';

  @override
  String lfReforgeLabel(String stat, String dao, String stones) {
    return 'Reforjar: relanzar $stat por $dao Piedra de Patrón del Dao y $stones Piedras Espirituales';
  }

  @override
  String get lfLock => 'Fijar';

  @override
  String lfLockLabel(String realm) {
    return 'Fijar afijos: parte de Reforja II, alcanza $realm 1';
  }

  @override
  String lfAffixLabel(String stat, String value, String range) {
    return '$stat, $value, rango $range';
  }

  @override
  String lfReforged(String stat, String value) {
    return '$stat → $value';
  }

  @override
  String lfHeapLabel(String n, String stones, String ref) {
    return '$n objetos elegidos: recuperas $stones Piedras Espirituales y $ref Piedras de Refinado';
  }

  @override
  String get lfPickToSalvage => 'Toca equipo para elegirlo';

  @override
  String get lfBagPick => 'Bolsa · equipo · toca para elegir';

  @override
  String lfBagSlots(String n, String used, String cap) {
    return '$n de $used / $cap huecos';
  }

  @override
  String lfReturnsLabel(String n) {
    return 'Recuperas por los $n objetos elegidos';
  }

  @override
  String get lfYouGetBack => 'Recuperas';

  @override
  String lfItemsN(String n) {
    return '$n objetos';
  }

  @override
  String get lfSalvageInfo =>
      'Desguazar devuelve Piedras Espirituales según rareza y nivel; lo Terrenal añade 1 mineral de su nivel; las piezas mejoradas devuelven la mitad de sus Piedras de Refinado; lo Celestial tiene un 10% de dar una Piedra de Patrón del Dao, lo Inmortal siempre da 1. Las piezas fijadas o equipadas no se pueden elegir.';

  @override
  String get lfSalvageInfoLabel => 'Qué devuelve el desguace';

  @override
  String lfTierOre(String n) {
    return 'Mineral T$n';
  }

  @override
  String get lfConfirmEarth => 'Confirmar Terrenal+';

  @override
  String lfConfirmEarthLabel(String state) {
    return 'Confirmar antes de desguazar rareza Terrenal o superior: $state';
  }

  @override
  String get lfAutoSalvage => 'Desguace auto.';

  @override
  String lfAutoSalvageLabel(String state) {
    return 'Desguace automático: $state';
  }

  @override
  String lfAutoSalvageCount(String n, String max) {
    return 'Desguace auto. $n/$max';
  }

  @override
  String lfAutoSalvageLockedLabel(String max, String n) {
    return 'Desguace automático, bloqueado: desguaza $max objetos a mano para Remordimiento del acaparador ($n de $max)';
  }

  @override
  String get lfPerItem => 'Por objeto';

  @override
  String lfSalvageRule(String pct) {
    return 'El equipo mejorado devuelve la mitad de sus Piedras de Refinado. Celestial: $pct% Piedra de Patrón del Dao; Inmortal: 1.';
  }

  @override
  String get lfSelectAll => 'Elegir todo';

  @override
  String get lfSelectAllLabel =>
      'Elegir todos los objetos no fijados de rareza Espiritual o inferior';

  @override
  String lfSalvageN(String n) {
    return 'Desguazar ×$n';
  }

  @override
  String lfSalvageLabel(String n, String stones, String ref) {
    return 'Desguazar los $n objetos elegidos por $stones Piedras Espirituales y $ref Piedras de Refinado';
  }

  @override
  String get lfFilters => 'Filtros';

  @override
  String get lfFiltersLabel => 'Filtros: las rarezas que elige Elegir todo';

  @override
  String lfSalvageLockedLabel(String name) {
    return '$name, fijado: nunca se desguaza';
  }

  @override
  String lfSalvagePickLabel(String name, String rarity, String tier) {
    return '$name, $rarity, T$tier';
  }

  @override
  String get lfConfirmEarthToast => 'Equipo Terrenal · toca otra vez';

  @override
  String lfSalvaged(String n) {
    return 'Desguazados $n';
  }

  @override
  String get lfRebirthTitle => 'Renacimiento';

  @override
  String get lfMortalBody => 'Cuerpo Mortal';

  @override
  String lfReincarnateQ(String realm, String body) {
    return '¿Reencarnar? · $realm · $body';
  }

  @override
  String lfLifeLabel(String n, String days) {
    return 'Vida $n, $days días';
  }

  @override
  String lfLifeN(String n) {
    return 'Vida $n';
  }

  @override
  String lfDaysShort(String n) {
    return '$n d';
  }

  @override
  String lfDays(String n) {
    return '$n días';
  }

  @override
  String lfAdviceGreat(String time) {
    return 'Gran momento · el siguiente nivel tarda $time';
  }

  @override
  String lfAdviceGood(String time) {
    return 'Buen momento · el siguiente nivel tarda $time';
  }

  @override
  String lfAdviceEarly(String pct) {
    return 'Muy pronto · solo +$pct% más de ritmo de Qi';
  }

  @override
  String get lfYouWillGain => 'Ganarás';

  @override
  String get lfQiRateX => 'Ritmo de Qi ×';

  @override
  String get lfBodyX => 'Cuerpo ×';

  @override
  String get lfKarma => 'Karma';

  @override
  String lfKarmaBalance(String n) {
    return 'saldo → $n';
  }

  @override
  String lfProjectionLabel(String realm, String next, String now) {
    return 'De vuelta a $realm en unos $next; esta vida tardó $now';
  }

  @override
  String get lfThisLife => 'Esta vida';

  @override
  String get lfNextLife => 'Próxima vida';

  @override
  String lfBackIn(String realm, String time) {
    return 'De vuelta a <g>$realm</g> en ~$time';
  }

  @override
  String lfBackInTease(String realm, String time, String next, String gain) {
    return 'De vuelta a <g>$realm</g> en ~$time · <l>$next</l> daría +$gain×';
  }

  @override
  String get lfSoulKeeps => 'Tu alma conserva';

  @override
  String get lfKeep1 => 'Equipo, espadas, inventario';

  @override
  String get lfKeep2 => 'Técnicas, mascotas, campos';

  @override
  String get lfKeep3 => 'Oficios, maestría';

  @override
  String get lfKeep4 => 'Jade, logros, títulos';

  @override
  String get lfKeep5 => 'Rutinas, puntos de retirada';

  @override
  String lfKeepStones(String pct) {
    return '<g>$pct%</g> de las Piedras Espirituales';
  }

  @override
  String get lfLeftBehind => 'Se queda atrás';

  @override
  String get lfLose1 => 'Reino, nivel, ambas reservas';

  @override
  String get lfLose2 => 'Etapa corporal, capas';

  @override
  String lfLoseStones(String pct) {
    return '$pct% de las Piedras Espirituales';
  }

  @override
  String get lfLose4 => 'Mapas, lugares, mazmorras';

  @override
  String get lfLose5 => 'Potenciadores, piso de la torre';

  @override
  String get lfInjuriesCleared => 'Heridas eliminadas';

  @override
  String get lfNotYet => 'Aún no';

  @override
  String get lfClaim => 'Reclamar ›';

  @override
  String get lfHoldFooter =>
      'Mantén 2 s · el relleno muestra tu progreso · las nuevas vidas empiezan con las reservas iniciales llenas';

  @override
  String get lfHoldLabel =>
      'Mantén pulsado 2 segundos para reencarnar y empezar la próxima vida';

  @override
  String get lfHoldToReincarnate => 'Mantén para reencarnar';

  @override
  String lfBeginNextLife(String n) {
    return 'Empezar la próxima vida · Vida $n';
  }

  @override
  String lfLifeBegins(String n) {
    return 'Comienza la Vida $n.';
  }

  @override
  String lfLifeBeginsToast(String n) {
    return 'Comienza la Vida $n';
  }

  @override
  String get lfSkip => 'Toca para saltar';

  @override
  String lfQuestWarning(String n) {
    return '$n recompensas de misión sin reclamar';
  }

  @override
  String get lfRoutineTitle => 'Rutina';

  @override
  String get lfRoutineName => 'Nombre de la rutina';

  @override
  String lfRenameLabel(String name) {
    return 'Nombre de la rutina: $name, toca para renombrar';
  }

  @override
  String get lfSteps => 'Pasos';

  @override
  String lfOfUnlocked(String n) {
    return 'de $n desbloqueados';
  }

  @override
  String get lfStartFromPreset => 'Empezar con un preajuste';

  @override
  String lfStepN(String n) {
    return 'Paso $n';
  }

  @override
  String get lfStep4Label =>
      'El paso 4 está bloqueado: desbloquéalo con la ventaja de Karma Rutina Disciplinada';

  @override
  String get lfKarmaPerk => 'Ventaja de Karma';

  @override
  String get lfDisciplinedRoutine => 'Rutina Disciplinada';

  @override
  String lfLoopLabel(String state) {
    return 'Repetir desde el paso 1: $state';
  }

  @override
  String get lfRepeatFrom1 => 'Repetir desde el paso 1';

  @override
  String get lfLoopOn => 'Bucle · sí';

  @override
  String get lfLoopOff => 'Bucle · no';

  @override
  String get lfUpkeepPerLoop => 'Mantenimiento por bucle';

  @override
  String get lfFree => 'Gratis';

  @override
  String lfStonesPerHour(String n) {
    return '$n piedras / h';
  }

  @override
  String get lfReadsAs => 'Se lee así';

  @override
  String get lfSafety1 =>
      'Las rutinas nunca hacen avances ni inician tribulaciones.';

  @override
  String lfSafety2(String pct) {
    return 'Tras un avance, el Combate espera a que los PV lleguen a tu punto de reanudación ($pct%).';
  }

  @override
  String get lfNoLoopYet => 'Aún no termina ningún bucle';

  @override
  String lfLastLoop(String time) {
    return 'Último bucle · $time';
  }

  @override
  String lfMaxQiPlus(String n) {
    return '+$n Qi máx.';
  }

  @override
  String lfMaxHpPlus(String n) {
    return '+$n PV máx.';
  }

  @override
  String lfKillsN(String n) {
    return '$n bajas';
  }

  @override
  String get lfPause => 'Pausar';

  @override
  String get lfStartRoutine => 'Iniciar rutina';

  @override
  String lfRoutinesLocked(String realm) {
    return 'Las rutinas se abren en $realm';
  }

  @override
  String lfRunningLoop(String n) {
    return 'En marcha · bucle $n';
  }

  @override
  String get lfNotSaved => 'Sin iniciar';

  @override
  String get lfPaused => 'En pausa';

  @override
  String get lfPresetGrind => 'Combatir y crecer';

  @override
  String get lfPresetBody => 'Enfoque corporal';

  @override
  String get lfPresetPure => 'Cultivo puro';

  @override
  String lfPresetLabel(String name) {
    return 'Empezar con el preajuste $name';
  }

  @override
  String get lfActBattle => 'Combate';

  @override
  String get lfActTrain => 'Entrenar';

  @override
  String get lfActMeditate => 'Meditar';

  @override
  String lfStepActLabel(String n, String act) {
    return 'Paso $n: $act. Toca para cambiar la actividad';
  }

  @override
  String get lfFor => 'durante';

  @override
  String get lfUntil => 'hasta';

  @override
  String lfReorderLabel(String n) {
    return 'Reordenar el paso $n (mantén pulsado para quitarlo)';
  }

  @override
  String get lfOneStepMin => 'Mínimo un paso';

  @override
  String get lfAddStep => 'Añadir un paso';

  @override
  String lfLocationLabel(String place) {
    return 'Lugar: $place. Toca para cambiar';
  }

  @override
  String lfHpBelow(String pct) {
    return 'PV bajo $pct%';
  }

  @override
  String get lfHpFull => 'PV llenos';

  @override
  String get lfQiFull => 'Qi lleno';

  @override
  String get lfOneHour => '1 hora';

  @override
  String get lfRetreatPoint => '= punto de retirada';

  @override
  String get lfResumePoint => '= punto de reanudación';

  @override
  String get lfOrQiMax => 'o: hasta Qi = Máx.';

  @override
  String lfUntilLabel(String cond) {
    return 'Hasta: $cond. Toca para cambiar';
  }

  @override
  String lfReadsHpBelow(String pct) {
    return 'hasta PV < $pct%';
  }

  @override
  String get lfReadsHpFull => 'hasta llenar los PV';

  @override
  String get lfReadsQiFull => 'hasta llenar el Qi';

  @override
  String lfReadsFor(String time) {
    return 'durante $time';
  }

  @override
  String lfReadsFight(String place, String until) {
    return 'lucha en <b>$place</b> $until';
  }

  @override
  String lfReadsTrain(String place, String until) {
    return 'entrena en <b>$place</b> $until';
  }

  @override
  String lfReadsMeditate(String place, String until) {
    return 'medita en <b>$place</b> $until';
  }

  @override
  String get lfReadsThen => ', luego';

  @override
  String get lfReadsRepeat => 'Repetir.';

  @override
  String get lfWelcomeBack => 'Bienvenido de tu reclusión';

  @override
  String lfAwayFor(String time) {
    return 'Estuviste fuera <g>$time</g>';
  }

  @override
  String lfAwayRoutine(String time, String routine) {
    return 'Estuviste fuera <g>$time</g> · Rutina: <j>$routine</j>';
  }

  @override
  String get lfHowTimeBurned => 'Cómo se consumió el tiempo';

  @override
  String get lfMaxQiGrew => 'Más Qi máx.';

  @override
  String get lfMaxHpGrew => 'Más PV máx.';

  @override
  String lfSpoilsKills(String n, String map) {
    return 'BOTÍN · <b>$n BAJAS</b> EN $map';
  }

  @override
  String get lfSpoils => 'BOTÍN';

  @override
  String get lfNoSpoils => 'Esta vez no cayó nada.';

  @override
  String get lfQiPoolFull => 'Tu reserva de Qi está llena';

  @override
  String get lfQiPool => 'Tu reserva de Qi';

  @override
  String get lfInternalInjury => 'Herida Interna';

  @override
  String get lfQiDeviation => 'Desviación de Qi';

  @override
  String lfInjuriesHealed(String n, String type, String ago) {
    return '<j>$n herida curada</j> ($type, terminó hace $ago)';
  }

  @override
  String lfCapReached(String cap, String away) {
    return 'Detenido en el tope sin conexión de <b>$cap</b> · fuera $away';
  }

  @override
  String lfCapWithin(String cap, String unused) {
    return 'Dentro del tope sin conexión de <b>$cap</b> · $unused sin usar · sin mantenimiento';
  }

  @override
  String get lfCollect => 'Recoger';

  @override
  String get lfCollect2 => 'Recoger ×2';

  @override
  String get lfCollect2Label => 'Ver un anuncio para recoger el doble de botín';

  @override
  String get lfAd => 'anuncio';

  @override
  String get lfAdCapped => 'No hay más ×2 hoy';

  @override
  String get lfAdLocked => 'El ×2 no está disponible ahora';

  @override
  String get lfOfflineFooter =>
      'El botín va a tu Bolsa · los niveles nunca se compran mientras no estás';

  @override
  String lfRetreatedLine(String n, String pct) {
    return 'retirada ×$n con PV $pct% · reanudado tras Entrenar';
  }

  @override
  String get shTitle => 'Tienda';

  @override
  String get shTabFeatured => 'Destacado';

  @override
  String get shTabJade => 'Jade';

  @override
  String get shTabNoAds => 'Sin anuncios';

  @override
  String get shTabCosmetics => 'Cosméticos';

  @override
  String get shTabJadeShop => 'Tienda de Jade';

  @override
  String get shTabEvents => 'Eventos';

  @override
  String get shPromise =>
      'El Jade solo compra cosméticos y comodidad. El dinero nunca compra reinos ni poder permanente.';

  @override
  String get shRestore => 'Restaurar compras';

  @override
  String shBilled(String currency, String store) {
    return 'Precios en $currency · cobrado a través de $store';
  }

  @override
  String get shPerDay => ' / día';

  @override
  String get shForDays => 'al mes';

  @override
  String get shMostPopular => 'EL MÁS POPULAR';

  @override
  String get shMonthlyTitle => 'Tarjeta mensual de Jade';

  @override
  String shMonthlyDesc(String n, String total, String pct) {
    return '$n Jade cada día que entres, se renueva cada mes.\n$total Jade al mes · <c>+$pct% Qi</c> mientras esté activa.';
  }

  @override
  String shJadeTotal(String n) {
    return '$n Jade en total';
  }

  @override
  String get shPerMonth => ' / mes';

  @override
  String shDaysLeft(int n) {
    return 'Activa · quedan $n d';
  }

  @override
  String get shActive => 'Activa';

  @override
  String get shOneTime => 'ÚNICA VEZ';

  @override
  String get shPermanent => 'PERMANENTE';

  @override
  String get shFreeToday => 'GRATIS HOY';

  @override
  String get shStarterName => 'Pack de inicio';

  @override
  String shStarterDesc(String pills, String jade) {
    return 'Set de equipo Espiritual · $pills píldoras de Qi · $jade Jade';
  }

  @override
  String get shCaveName => 'Cueva Inmortal';

  @override
  String shCaveDesc(String base, String h) {
    return 'Sin conexión $base → <j>$h</j> · +1 ayudante · para siempre';
  }

  @override
  String shHours(int n) {
    return '$n h';
  }

  @override
  String get shNoAdsName => 'Quitar anuncios';

  @override
  String get shNoAdsDesc =>
      'Todas las recompensas de anuncios al instante. Sin anuncios, nunca.';

  @override
  String get shChestName => 'Cofre diario';

  @override
  String get shChestDesc => 'Piedras y materiales extra, una vez al día.';

  @override
  String get shFreeAd => 'Gratis · anuncio';

  @override
  String get shChestLabel => 'Abrir el Cofre diario, ver un anuncio';

  @override
  String get shChestTomorrow => 'Mañana';

  @override
  String get shChestSoon => 'Desde el día 2';

  @override
  String get shOwnedBtn => 'En posesión';

  @override
  String get shNoAdsLine =>
      'Todas las recompensas de anuncios, al instante y para siempre.';

  @override
  String get shFirstBuyRibbon => 'Primera compra de cada pack ×2';

  @override
  String get shFirstBuyTag => '×2 1.ª COMPRA';

  @override
  String get shJadeWord => 'Jade';

  @override
  String shBonus(String n) {
    return '+$n extra';
  }

  @override
  String shPackLabel(String n, String price) {
    return '$n Jade por $price';
  }

  @override
  String get shAdRewards => 'Recompensas de anuncios';

  @override
  String get shAdRewardsHint => 'lo que acelera Quitar anuncios';

  @override
  String get shPerAttempt => '1 por intento';

  @override
  String shPerDay2(int n) {
    return '$n al día';
  }

  @override
  String get shAdsNote =>
      'Con Quitar anuncios, cada recompensa de arriba llega al instante, sin video. Los límites diarios no cambian.';

  @override
  String get shAdsOwnedNote =>
      'Ya tienes Quitar anuncios: cada recompensa de arriba llega al instante, sin video. Los límites diarios no cambian.';

  @override
  String get shAutoBtTitle => 'Avance automático';

  @override
  String get shAutoBtDesc =>
      'Avanza los niveles 1–8 por ti cuando tu reserva ya cubre el coste. Nunca umbrales, nunca más barato ni más probable.';

  @override
  String get shAutoBtDesc2 =>
      'Avanza los niveles 1–8 por ti cuando tu reserva ya cubre el coste. Nunca umbrales. Nunca más barato ni más probable.';

  @override
  String shAutoBtLabel(int n) {
    return 'Avance automático, permanente, $n Jade';
  }

  @override
  String get shOnOffSettings => 'Activar / desactivar en Ajustes';

  @override
  String shJadePrice(int n) {
    return '$n Jade';
  }

  @override
  String get shSecPermanent => 'Permanente';

  @override
  String get shHintPermanent =>
      'se compra una vez · se conserva en cada renacimiento';

  @override
  String shBagTitle(int n) {
    return 'Bolsa +$n huecos';
  }

  @override
  String shBagDesc(String a, String b) {
    return '$a → <j>$b</j> huecos · en cada vida';
  }

  @override
  String shBagStep(int k, int n) {
    return 'Paso $k de $n';
  }

  @override
  String shThen(String price) {
    return 'luego $price';
  }

  @override
  String get shLastStep => 'el último';

  @override
  String shBagDone(int n) {
    return 'Los $n comprados';
  }

  @override
  String get shMaxed => 'Al máximo';

  @override
  String get shKarmaTitle => 'Reiniciar Karma';

  @override
  String get shKarmaDesc => 'Reinicia todas las ventajas de Karma';

  @override
  String shKarmaLim(String n) {
    return 'La primera gratis · luego $n Jade';
  }

  @override
  String get shComing => 'Próximamente';

  @override
  String get shSecDaily => 'Diario';

  @override
  String shHintDaily(String time) {
    return 'se reinicia a las $time · límites compartidos con el anuncio';
  }

  @override
  String get shEntryTitle => 'Entrada extra a mazmorra';

  @override
  String get shEntryDesc => 'Una incursión más hoy';

  @override
  String shToday(int a, int b) {
    return '$a / $b hoy';
  }

  @override
  String shByAd(int n) {
    return '+$n con anuncio';
  }

  @override
  String get shPavTitle => 'Renovar el Pabellón de Espadas';

  @override
  String get shPavDesc => 'Tres espadas nuevas, ahora mismo';

  @override
  String get shAdSkipTitle => 'Jade en vez de anuncio';

  @override
  String shAdSkipDesc(String n) {
    return 'Salta cualquier anuncio con recompensa (aceleración: $n)';
  }

  @override
  String get shSameCap => 'mismo límite que el anuncio';

  @override
  String get shSecBoosts => 'Potenciadores';

  @override
  String shHintBoosts(String h, String max, String n) {
    return '$h cada uno, se acumulan hasta $max · $n al día, compartidos con el anuncio';
  }

  @override
  String get shQiSurge => 'Oleada de Qi';

  @override
  String get shQiSurgeDesc => '×2 Qi';

  @override
  String get shTemperSurge => 'Oleada de Temple';

  @override
  String get shTemperSurgeDesc => '×2 Temple';

  @override
  String get shFortune => 'Amuleto de Fortuna';

  @override
  String get shFortuneDesc => '×2 Piedras de combate';

  @override
  String get shArtisan => 'Enfoque del Artesano';

  @override
  String get shArtisanDesc => '×2 vel. de oficios';

  @override
  String get shSecInstant => 'Instantáneo';

  @override
  String get shHintInstant => 'sin límite · luego elige el temporizador';

  @override
  String shSpeedTitle(String min) {
    return 'Acelerar −$min min';
  }

  @override
  String get shSpeedDesc => 'tareas de ayudantes';

  @override
  String get shNoJob => 'Sin tarea';

  @override
  String get shFinishTitle => 'Terminar ya';

  @override
  String shFinishDesc(String n, String min) {
    return '$n por cada $min min restantes';
  }

  @override
  String get shCureTitle => 'Curar herida';

  @override
  String shCureDesc(String min) {
    return 'o espera $min min';
  }

  @override
  String get shJadeFooter =>
      'Se paga en Jade · un jugador gratuito gana unos 1,300 Jade al mes';

  @override
  String shJadeGained(String n) {
    return '+$n Jade';
  }

  @override
  String shStonesGained(String n) {
    return '+$n Piedras Espirituales';
  }

  @override
  String get shThanks => 'Compra completada';

  @override
  String get shPending => 'Compra pendiente…';

  @override
  String get shFailed => 'La compra falló';

  @override
  String get shOwned => 'Ya lo tienes';

  @override
  String get shRestored => 'Compras restauradas';

  @override
  String get shAdCapped => 'No quedan más hoy';

  @override
  String get shAdLater => 'Aún no disponible';

  @override
  String get shShortJade => 'Jade insuficiente';

  @override
  String get shCantBuy => 'No se puede comprar ahora';

  @override
  String get soDialog => 'Oferta del Pack de inicio';

  @override
  String get soOneTime => 'OFERTA ÚNICA';

  @override
  String get soLine =>
      'Todo lo que un joven cultivador necesita para salir del valle.';

  @override
  String get soRobe => 'Túnica Espiritual';

  @override
  String get soBracers => 'Brazales';

  @override
  String get soBoots => 'Botas';

  @override
  String get soPills => 'Píldoras de Qi';

  @override
  String soDetail(String tier, String n) {
    return 'Equipo de rareza Espiritual de tu nivel (T$tier) · $n Píldoras Reunir Qi';
  }

  @override
  String get soIncludes => 'INCLUYE';

  @override
  String soIncludesLine(String jade, String n) {
    return '$jade Jade · $n objetos';
  }

  @override
  String get soNotNow => 'Ahora no';

  @override
  String get soFoot =>
      'Se muestra como mucho una vez al día. Cómpralo una vez y consérvalo en cada renacimiento.';

  @override
  String get muSub => 'Ajustes, ayuda y más';

  @override
  String get muAccount => 'Cuenta';

  @override
  String get muLocalSave => 'Guardado en este dispositivo';

  @override
  String get muSettings => 'Ajustes';

  @override
  String get muSettingsSub => 'Sonido · avisos · cuenta';

  @override
  String get muHelp => 'Ayuda';

  @override
  String get muHelpSub => 'Preguntas · guías';

  @override
  String get muSupport => 'Soporte';

  @override
  String get muSupportSub => 'Escribe a los Ancianos';

  @override
  String get muJournal => 'Diario';

  @override
  String get muJournalSub => 'Diario de recuerdos';

  @override
  String get muCosmetics => 'Cosméticos';

  @override
  String get muCosmeticsSub => 'Túnicas y tintes';

  @override
  String get muPavilion => 'Pabellón de Espadas';

  @override
  String muPavilionSub(String t) {
    return 'Se renueva en $t';
  }

  @override
  String muOpensAt(String at) {
    return 'Se abre en $at';
  }

  @override
  String get muSect => 'Secta';

  @override
  String get muSectSub => 'Bloqueado · próximamente';

  @override
  String get muEvents => 'Eventos';

  @override
  String get muEventsSub => 'Ningún evento ahora';

  @override
  String get muId => 'ID';

  @override
  String get muIdCopied => 'ID de jugador copiado';

  @override
  String muIdLabel(String id) {
    return 'ID de jugador $id, toca para copiar';
  }

  @override
  String muVersion(String v, String b) {
    return 'v$v ($b)';
  }

  @override
  String get muDebug => 'Depuración';

  @override
  String get muLegal => 'Privacidad · Términos · Créditos';

  @override
  String get muFooter =>
      'Privacidad · Términos · Créditos · Idle Cultivation © 2026';

  @override
  String get seTitle => 'Ajustes';

  @override
  String get seSound => 'Sonido';

  @override
  String get seMusic => 'Música';

  @override
  String get seEffects => 'Efectos';

  @override
  String get seAmbience => 'Ambiente';

  @override
  String get seNotifications => 'Notificaciones';

  @override
  String get seMax2 => 'máx. 2 al día';

  @override
  String seNotifyCap(int h) {
    return 'Ganancias sin conexión al tope ($h h)';
  }

  @override
  String get seNotifyCapLabel => 'Tope sin conexión alcanzado';

  @override
  String get seNotifyRoutine => 'Rutina detenida';

  @override
  String get seQuiet => 'Horas de silencio';

  @override
  String get seOff => 'No';

  @override
  String get seCultivation => 'Cultivo';

  @override
  String get seAutoBt => 'Avance automático';

  @override
  String get seOwned => 'En posesión';

  @override
  String seAutoBtGet(int n) {
    return '$n Jade';
  }

  @override
  String get seDisplay => 'Pantalla y comodidad';

  @override
  String get seLanguage => 'Idioma';

  @override
  String get seEnglish => 'English';

  @override
  String get seReduceMotion => 'Reducir movimiento';

  @override
  String get seHoldTap => 'Mantén para toque auto. · 5/s';

  @override
  String get seAccount => 'Cuenta';

  @override
  String get seCloud => 'Guardado en la nube';

  @override
  String get seCloudSoon => 'próximamente';

  @override
  String get seLink => 'Vincular';

  @override
  String get seExport => 'Exportar código de guardado';

  @override
  String get seExportBody =>
      'Toda tu partida en un solo código. Guárdalo en un lugar seguro o envíalo a soporte.';

  @override
  String seExportSize(String size) {
    return '$size · base64 del guardado comprimido';
  }

  @override
  String get seCopy => 'Copiar código';

  @override
  String get seCopied => 'Código de guardado copiado';

  @override
  String get seRestore => 'Restaurar compras';

  @override
  String get seCheck => 'Comprobar';

  @override
  String get sePrivacy => 'Política de privacidad';

  @override
  String get seTerms => 'Términos';

  @override
  String get seCredits => 'Créditos';

  @override
  String get crTitle => 'Tu nuevo cuerpo';

  @override
  String get crSub => 'Renaces como mortal · lo recuerdas todo';

  @override
  String get crChoose => 'Elige tu cuerpo';

  @override
  String get crMale => 'Hombre';

  @override
  String get crFemale => 'Mujer';

  @override
  String crSelected(String name) {
    return '$name, elegido';
  }

  @override
  String get crRobeDye => 'Tinte de túnica';

  @override
  String get crRobeHint => 'Las túnicas del reino cambian al ascender';

  @override
  String get crDyeHint =>
      'Cambia el color de la túnica · más tintes en Cosméticos';

  @override
  String get crDyeMoon => 'Blanco luna y azul';

  @override
  String get crDyeVermilion => 'Bermellón';

  @override
  String get crDyeJade => 'Jade';

  @override
  String get crDyeInk => 'Negro tinta';

  @override
  String get crDyeGold => 'Oro de ocaso';

  @override
  String get crDyeViolet => 'Violeta';

  @override
  String get crDyePlum => 'Ciruela';

  @override
  String get crName => 'Nombre';

  @override
  String get crBrushName => 'Nombre en pincel';

  @override
  String get crNameLabel => 'Nombre, toca para editar';

  @override
  String get crRandom => 'Nombre al azar';

  @override
  String get crBegin => 'Comenzar';

  @override
  String crFoot(String place, String realm) {
    return 'Tu viaje comienza en $place, $realm';
  }

  @override
  String get tuSkip => 'Saltar tutorial';

  @override
  String tuCounter(int n, int total) {
    return 'Tutorial · $n de $total';
  }

  @override
  String get tuGotIt => 'Entendido';

  @override
  String get tu1Label => 'Primer aliento';

  @override
  String get tu1Title => 'Toca para abrir tus meridianos';

  @override
  String get tu1Body =>
      'Toca a tu cultivador para reunir Qi más rápido. Tu dantian solo se expande cuando está <b>lleno</b>, y solo mientras <b>Meditas</b>.';

  @override
  String get tu1Foot => '1 s de Qi por toque · primer nivel en segundos';

  @override
  String get tu2Label => 'Avanza';

  @override
  String get tu2Title => 'Gasta tu Qi para ascender';

  @override
  String get tu2Body =>
      'Tu reserva cubre el primer coste. Toca <b>Avance</b>: gasta el Qi actual y el Qi máx. se mantiene.';

  @override
  String get tu2Foot => 'Avanzar gasta Qi. Rellénalo y vuelve a crecer.';

  @override
  String get tu3Label => 'Sin tope';

  @override
  String get tu3Title => 'El Qi máx. nunca deja de crecer';

  @override
  String get tu3Body =>
      'Una reserva grande puede pagar varios avances seguidos, pero solo verás el coste al intentarlo.';

  @override
  String get tu4Label => 'Combate';

  @override
  String get tu4Title => 'El Combate está abierto';

  @override
  String tu4Body(String place) {
    return 'Toca <b>Combate</b>. Tu cultivador lucha solo en $place.';
  }

  @override
  String tu4Foot(String at) {
    return 'Desbloqueado en $at';
  }

  @override
  String get tu5Label => 'Combate';

  @override
  String get tu5Title => 'Vigila tus reservas';

  @override
  String tu5Body(String pct) {
    return 'En combate, los PV y el Qi se agotan mucho más rápido de lo que se regeneran, y nada crece mientras luchas. En el <b>punto de retirada</b> ($pct% PV) tu cultivador deja de luchar para no morir.';
  }

  @override
  String get tu5Foot => 'Ajústalo en los ajustes de combate';

  @override
  String get tu6Label => 'Cuerpo';

  @override
  String get tu6Title => 'Entrenar está abierto';

  @override
  String get tu6Body =>
      'Entrenar rellena los PV 10× más rápido que la regen. base. Solo un cuerpo lleno se fortalece, y solo mientras <b>Entrenas</b>.';

  @override
  String tu6Foot(String at) {
    return 'Desbloqueado en $at · toca para entrenar más rápido';
  }

  @override
  String get tuMemory1 => 'Fragmento de Memoria I';

  @override
  String tuMonthlyLogin(int n) {
    return 'Tarjeta mensual de Jade · +$n Jade';
  }

  @override
  String get tuOk => 'OK';

  @override
  String get tuVisit => 'Visitar';

  @override
  String get tuBag => 'Bolsa';

  @override
  String get tuTipWorkers => 'Los ayudantes nunca paran';

  @override
  String get tuTipPavilion => 'Espadas por Piedras Espirituales';

  @override
  String get tuTipBag => 'Bolsa casi llena';

  @override
  String get tuTipLosses => 'Prueba una zona más fácil';

  @override
  String get tuTipTribHp => 'Rellena PV primero';

  @override
  String get tuTipAccessory => 'Revisa tu nuevo accesorio';

  @override
  String get mClose => 'Cerrar';

  @override
  String get mBack => 'Atrás';

  @override
  String get mLater => 'Más tarde';

  @override
  String get mHp => 'PV';

  @override
  String get mQi => 'Qi';

  @override
  String mAlchemyN(String lvl) {
    return 'Alquimia $lvl';
  }

  @override
  String mDungeonN(String n) {
    return 'Mazmorra $n';
  }

  @override
  String mRegionN(String n) {
    return 'Región $n';
  }

  @override
  String get mWardPill => 'Píldora Guarda';

  @override
  String mWaitMin(String m) {
    return '~$m min';
  }

  @override
  String mWaitMinShort(String m) {
    return '~${m}m';
  }

  @override
  String mWaitHm(String h, String m) {
    return '~${h}h ${m}m';
  }

  @override
  String get mWaitNever => '—';

  @override
  String get mRatingLow => 'Baja';

  @override
  String get mRatingFair => 'Media';

  @override
  String get mRatingGood => 'Buena';

  @override
  String get mRatingCertain => 'Segura';

  @override
  String mOrdinal(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'primer',
      '2': 'segundo',
      '3': 'tercer',
      '4': 'cuarto',
      '5': 'quinto',
      '6': 'sexto',
      '7': 'séptimo',
      '8': 'octavo',
      '9': 'noveno',
      'other': 'último',
    });
    return '$_temp0';
  }

  @override
  String get btRealmBreakthrough => 'Avance de reino';

  @override
  String btFromTo(String from, String to) {
    return '$from → $to';
  }

  @override
  String get btStep1Vessel => 'Paso 1 · Píldora de umbral';

  @override
  String btQiCovers(String cost) {
    return '<b>El Qi cubre el coste</b> <s>· coste $cost</s>';
  }

  @override
  String btQiShort(String cost) {
    return '<b>Falta Qi</b> <s>· coste $cost</s>';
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
    return '<b>Píldora de umbral · $name</b> <s>$grade</s>';
  }

  @override
  String btGrade(String grade) {
    return 'Grado $grade';
  }

  @override
  String get btPillMissing => 'no la tienes';

  @override
  String btOwned(String n) {
    return 'tienes ×$n';
  }

  @override
  String get btStep2Roll => 'Paso 2 · Tirada del Cielo';

  @override
  String get btSuccess => 'éxito';

  @override
  String get btNoRoll =>
      'Sin tirada en este umbral: con el coste de Qi cubierto, siempre se abre.';

  @override
  String get btAdWatched => 'Anuncio visto';

  @override
  String get btWatchAd => 'Ver un anuncio';

  @override
  String get btIfFails =>
      '<b>Si la tirada falla:</b> pierdes la mitad del Qi invertido, <j>+1 Iluminación</j> para la próxima. La píldora se conserva. Sin heridas.';

  @override
  String btIfSucceedsRealm(String target) {
    return '<b>Si tiene éxito:</b> entras en $target.';
  }

  @override
  String btIfSucceedsTrib(String trib, String last) {
    return '<r>Si tiene éxito: sigue la Tribulación $trib</r>$last. Se combate con tus <b>PV actuales</b>.';
  }

  @override
  String btLastStrike(String n, String mult) {
    return ' (el rayo $n golpea $mult)';
  }

  @override
  String btHpLine(String hp, String max, String pct) {
    return 'PV $hp / $max · $pct';
  }

  @override
  String get btMayPostpone => 'Puedes aplazarla y Entrenar antes.';

  @override
  String get btAttempt => 'Intentar avance';

  @override
  String get btAdLabel => 'Ver un anuncio para +10% de prob. de éxito';

  @override
  String get btAdDone => '✓ +10%';

  @override
  String get btChanceFooter =>
      '2 píldoras de probabilidad por intento · la píldora de umbral no cuenta';

  @override
  String get btBaseChance => 'Prob. base';

  @override
  String btInsightN(String n) {
    return 'Iluminación ×$n';
  }

  @override
  String btBodyPart(String stage) {
    return 'Cuerpo · $stage';
  }

  @override
  String get btAffix => 'Afijo de accesorio';

  @override
  String btPillInUseLabel(String name, String bonus, String n) {
    return '$name en uso, $bonus, tienes $n. Toca para cambiar de píldora';
  }

  @override
  String get btInUse => 'En uso';

  @override
  String get btPillAddLabel =>
      'Hueco de píldora vacío. Toca para añadir una píldora';

  @override
  String get btAddPill => 'Añadir píldora';

  @override
  String btPillLockedLabel(String name, String bonus, String lvl) {
    return '$name, $bonus, no tienes ninguna. Alquimia nivel $lvl';
  }

  @override
  String get neTitleQi => 'Qi insuficiente';

  @override
  String get neTitleHp => 'PV insuficientes';

  @override
  String get neSeal => '危险';

  @override
  String get neWillFail => 'Este intento fallará.';

  @override
  String neCostsQi(String action, String dest, String cost, String have) {
    return '$action → $dest cuesta <b>$cost Qi</b>. Tienes $have.';
  }

  @override
  String neCostsHp(String action, String dest, String cost, String have) {
    return '$action → $dest cuesta <b>$cost PV</b>. Tienes $have.';
  }

  @override
  String get neCurrentVsRequired => 'Actual vs. requerido';

  @override
  String neMax(String max) {
    return 'Máx. $max';
  }

  @override
  String neHave(String v) {
    return 'tienes $v';
  }

  @override
  String neCost(String v) {
    return 'coste $v';
  }

  @override
  String get neWhatYouLose => 'Lo que perderías';

  @override
  String neDrainedQi(String have) {
    return '<b>Qi agotado a 0.</b> <m>Pierdes los $have que tienes; el Qi máx. y tu nivel se mantienen.</m>';
  }

  @override
  String neDrainedHp(String have) {
    return '<b>Los PV bajan a 1.</b> <m>Pierdes los $have que tienes; los PV máx. y tu capa se mantienen.</m>';
  }

  @override
  String neStackQi(String rate, String atk, String time) {
    return '<c>+1 acumulación de Desviación de Qi</c> <m>·</m> <b>Ritmo de Qi $rate · ATQ $atk</b> <m>· $time</m>';
  }

  @override
  String neStackHp(String rate, String def, String time) {
    return '<r>+1 acumulación de Herida Interna</r> <m>·</m> <b>Temple $rate · DEF $def</b> <m>· $time</m>';
  }

  @override
  String neCarryQi(
    String n,
    String left,
    String total,
    String rate,
    String atk,
  ) {
    return 'Ya llevas <b>×$n</b> (quedan $left) → en total <r>×$total: Ritmo de Qi $rate · ATQ $atk</r>';
  }

  @override
  String neCarryHp(
    String n,
    String left,
    String total,
    String rate,
    String def,
  ) {
    return 'Ya llevas <b>×$n</b> (quedan $left) → en total <r>×$total: Temple $rate · DEF $def</r>';
  }

  @override
  String get neRefillFirst => 'Rellena primero';

  @override
  String neMeditateLabel(String wait) {
    return 'Medita para rellenar, unos $wait';
  }

  @override
  String neTrainLabel(String wait) {
    return 'Entrena para rellenar, unos $wait';
  }

  @override
  String get neMeditateRefill => 'Meditar para rellenar';

  @override
  String get neTrainRefill => 'Entrenar para rellenar';

  @override
  String neQiPillLabel(String gain, String n) {
    return 'Usar una Píldora de Recuperación de Qi, restaura el 50% del Qi máx. ($gain), tienes $n';
  }

  @override
  String neHealPillLabel(String gain, String n) {
    return 'Usar una Píldora Curativa, restaura el 30% de los PV máx. ($gain), tienes $n';
  }

  @override
  String get neUseQiPill => 'Usar Píldora de Recuperación de Qi';

  @override
  String get neUseHealPill => 'Usar Píldora Curativa';

  @override
  String nePlusQi(String v) {
    return '+$v Qi';
  }

  @override
  String nePlusHp(String v) {
    return '+$v PV';
  }

  @override
  String get neTryLabelQi =>
      'Intentar igualmente: el intento falla y recibes una acumulación de Desviación de Qi';

  @override
  String get neTryLabelHp =>
      'Intentar igualmente: el intento falla y recibes una acumulación de Herida Interna';

  @override
  String get neTryAnyway => 'Intentar igualmente';

  @override
  String get neTryNoteQi =>
      'Falla, agota el Qi, suma la acumulación.\nNo recomendado.';

  @override
  String get neTryNoteHp =>
      'Falla, los PV bajan a 1, suma la acumulación.\nNo recomendado.';

  @override
  String get bsTitle => 'Avance de etapa corporal';

  @override
  String bsStep1(String cost) {
    return 'Paso 1 · Control de PV · coste $cost';
  }

  @override
  String bsHpCovers(String cost) {
    return '<b>Los PV cubren el coste</b> <s>· coste $cost</s>';
  }

  @override
  String bsHpShort(String cost) {
    return '<b>Faltan PV</b> <s>· coste $cost</s>';
  }

  @override
  String bsHave(String v) {
    return 'tienes $v';
  }

  @override
  String bsHpPct(String p) {
    return 'PV $p';
  }

  @override
  String get bsBlood => 'Sangre';

  @override
  String get bsPill => 'Píldora';

  @override
  String get bsStep2 => 'Paso 1 · Materiales de avance';

  @override
  String get bsStep3 => 'Paso 2 · Qué cambia';

  @override
  String bsDefMult(String m) {
    return 'DEF ×$m';
  }

  @override
  String get bsMaxHp => 'PV máx.';

  @override
  String get bsVisualSilver => 'Venas de plata brillan al entrenar.';

  @override
  String get bsLeftStays =>
      'Los PV que queden tras el coste permanecen en la reserva.';

  @override
  String bsNoRoll(String rate, String def, String min) {
    return '<b>Sin tirada.</b> Con los materiales siempre tiene éxito, si tus PV aguantan todo el avance. Si se agotan: <r>los PV bajan a 1 y +1 Herida Interna</r> ($rate Temple, $def DEF, $min min). Los materiales se conservan.';
  }

  @override
  String get bsTemper => 'Avance';

  @override
  String bsTemperNotReady(String reasons) {
    return 'Avance: no está listo. $reasons';
  }

  @override
  String bsHealLabel(String n) {
    return 'Usar una Píldora Curativa: restaura el 30% de los PV máx., tienes $n';
  }

  @override
  String bsHealTag(String p) {
    return '+$p PV máx.';
  }

  @override
  String bsTrainLabel(String wait) {
    return 'Entrena para rellenar, unos $wait';
  }

  @override
  String bsTrainTag(String wait) {
    return 'Entrenar $wait';
  }

  @override
  String bsGoBossLabel(String map, String boss) {
    return 'Ve a $map y derrota a $boss';
  }

  @override
  String get bsAllReady => 'Todo listo · templa tu cuerpo';

  @override
  String bsFixFooter(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Resuelve los puntos en rojo y la placa se iluminará',
      two: 'Resuelve los dos puntos en rojo y la placa se iluminará',
      one: 'Resuelve el punto en rojo y la placa se iluminará',
    );
    return '$_temp0';
  }

  @override
  String bsSourceMining(String lvl, String map) {
    return 'Minería $lvl · $map';
  }

  @override
  String bsSourceBoss(String boss, String map) {
    return '$boss, jefe de $map';
  }

  @override
  String bsSourceMarrow(String lvl) {
    return 'Alquimia $lvl · la única píldora corporal';
  }

  @override
  String bsNeedMore(String n, String source) {
    return 'Faltan $n: $source';
  }

  @override
  String bsGoLabel(String map) {
    return 'Ir a $map';
  }

  @override
  String get ruRealmReached => 'Reino alcanzado';

  @override
  String get ruBodyReached => 'Etapa corporal alcanzada';

  @override
  String ruFromToTrib(String from, String to, String n) {
    return '$from → $to · Tribulación $n superada';
  }

  @override
  String get ruQiRate => 'Ritmo de Qi';

  @override
  String get ruMaxQi => 'Qi máx.';

  @override
  String get ruMaxHp => 'PV máx.';

  @override
  String get ruTempering => 'Temple';

  @override
  String get ruExercise => 'Ejercicio';

  @override
  String get ruBath => 'Baño';

  @override
  String get ruTribRewards => 'Recompensas de la tribulación:';

  @override
  String ruEssence(String n) {
    return 'Esencia del Trueno ×$n';
  }

  @override
  String ruJade(String n) {
    return 'Jade ×$n';
  }

  @override
  String get ruNewPaths => 'Se abren nuevos caminos';

  @override
  String ruMemory(String n) {
    return 'Fragmento de Memoria $n';
  }

  @override
  String ruMemoryLabel(String n) {
    return 'Fragmento de Memoria $n, abre el diario de la Vida Pasada';
  }

  @override
  String get ruConsolidating => 'Consolidando…';

  @override
  String ruNewPoolQi(String a, String b) {
    return 'Nueva reserva $a / $b · el Qi se rellena antes de volver a crecer';
  }

  @override
  String ruNewPoolHp(String a, String b) {
    return 'Nueva reserva $a / $b · los PV se rellenan antes de volver a crecer';
  }

  @override
  String get ruContinue => 'Continuar';

  @override
  String get qdSeal => '走火';

  @override
  String get iiSeal => '内伤';

  @override
  String get qdTitle => 'Desviación de Qi';

  @override
  String get iiTitle => 'Herida Interna';

  @override
  String get qdSub => 'Tu Qi se desbocó antes de poder avanzar.';

  @override
  String get iiSub => 'Tu cuerpo cedió antes de poder avanzar.';

  @override
  String get qdHadVsNeeded => 'Tenías vs. necesitabas';

  @override
  String qdHad(String v) {
    return 'tenías $v';
  }

  @override
  String qdNow(String v) {
    return '· ahora $v';
  }

  @override
  String qdNeeded(String v) {
    return 'necesitabas $v';
  }

  @override
  String qdStack(String n) {
    return 'Desviación de Qi · acumulación $n';
  }

  @override
  String iiStack(String n) {
    return 'Herida Interna · acumulación $n';
  }

  @override
  String qdRate(String r) {
    return 'Ritmo de Qi $r';
  }

  @override
  String qdAtk(String a) {
    return ' · ATQ $a';
  }

  @override
  String iiRate(String r) {
    return 'Temple $r';
  }

  @override
  String iiDef(String d) {
    return ' · DEF $d';
  }

  @override
  String qdHeals(String time) {
    return 'Se cura sola en $time · las acumulaciones no tienen límite';
  }

  @override
  String qdLeftLabel(String time) {
    return 'quedan $time';
  }

  @override
  String qdSafe(String max) {
    return '<j>Tu nivel y tu Qi máx. están a salvo.</j> <m>Solo se pierde el Qi que tenías. El Qi máx. $max conserva su crecimiento.</m>';
  }

  @override
  String iiSafe(String max) {
    return '<j>Tu capa y tus PV máx. están a salvo.</j> <m>Solo se pierden los PV que tenías. Los PV máx. $max conservan su crecimiento.</m>';
  }

  @override
  String qdNextTime(String pct, String action) {
    return 'La próxima vez: rellena hasta la <b>marca de $pct</b> antes de tocar $action. El aviso te lo indicará.';
  }

  @override
  String get qdWaysOut => 'Tres salidas';

  @override
  String qdCureLabel(String n) {
    return 'Curar con una Píldora Reparameridianos, elimina todas las acumulaciones, tienes $n';
  }

  @override
  String get qdCure => 'Curar ya';

  @override
  String qdMeditateLabel(String wait) {
    return 'Medita para rellenar, unos $wait al ritmo reducido';
  }

  @override
  String iiTrainLabel(String wait) {
    return 'Entrena para rellenar, unos $wait al ritmo reducido';
  }

  @override
  String qdMeditateTag(String wait) {
    return 'Meditar $wait';
  }

  @override
  String iiTrainTag(String wait) {
    return 'Entrenar $wait';
  }

  @override
  String qdQiPillTag(String p) {
    return '+$p Qi';
  }

  @override
  String get rfSeal => '未成';

  @override
  String get rfTitle => 'Los Cielos se negaron';

  @override
  String get rfSub => 'Esta vez no. Tu fundación sigue intacta.';

  @override
  String get rfHalfLost => 'Se pierde la mitad del coste';

  @override
  String rfLostQi(String v) {
    return '−$v Qi';
  }

  @override
  String rfQiCost(String qi, String cost) {
    return 'Qi $qi · coste $cost';
  }

  @override
  String rfNeeds(String v) {
    return 'necesitas $v para reintentar';
  }

  @override
  String rfInsight(String n) {
    return '+1 Iluminación → ×$n';
  }

  @override
  String rfInsightNext(String p) {
    return '<b>$p</b> en la próxima tirada · se gasta al tener éxito';
  }

  @override
  String rfKept(String pill) {
    return 'Sin heridas · $pill conservada';
  }

  @override
  String get rfKeptNote => 'Píldora de umbral conservada.';

  @override
  String get rfKeptSpentNote =>
      'Píldora de umbral conservada; la tirada gastó la píldora de probabilidad.';

  @override
  String rfNextRoll(String a, String b) {
    return 'Próxima tirada <j>$a</j> <m>· $b con otra píldora de probabilidad</m>';
  }

  @override
  String get rfTryAgain => 'Reintentar';

  @override
  String rfTryLabel(String need) {
    return 'Reintentar: aún no, necesitas $need Qi';
  }

  @override
  String rfQiChip(String qi) {
    return 'Qi $qi';
  }

  @override
  String rfQiPillTag(String p) {
    return '+$p Qi máx.';
  }

  @override
  String get tribSeal => '天劫';

  @override
  String get tribTitle => 'Tribulación Celestial';

  @override
  String tribSub(String num, String name, String from, String into) {
    return '$num · $name · $from → $into';
  }

  @override
  String tribStrikesLabel(String n) {
    return '$n rayos';
  }

  @override
  String get tribStrikes => 'rayos';

  @override
  String tribHeroLabel(String name) {
    return '$name espera en la cumbre';
  }

  @override
  String tribRealmBody(String realm, String body) {
    return '$realm · $body';
  }

  @override
  String get tribPending => 'Avance pendiente';

  @override
  String get tribAsksLabel => 'Recomendado frente a tus atributos';

  @override
  String get tribAsks => 'El Cielo pide';

  @override
  String get tribNeeded => 'Necesario';

  @override
  String get tribYours => 'Tuyo';

  @override
  String get tribMaxHp => 'PV máx.';

  @override
  String get tribResist => 'Res. al rayo';

  @override
  String tribDamageOnly(String dmg) {
    return '≈$dmg de daño en total';
  }

  @override
  String tribResistLine(String parts, String dmg) {
    return 'Res.: $parts · ≈$dmg de daño en total';
  }

  @override
  String get tribPoolsLabel => 'El combate usa tus reservas actuales';

  @override
  String get tribNotFull => 'no lleno';

  @override
  String get tribSpentGate => 'gastado en el umbral';

  @override
  String tribSurvival(String rating, String pct) {
    return 'Supervivencia con tus PV <r>actuales</r>. Entrena hasta llenarlos y pasa a <j>$rating · $pct</j>.';
  }

  @override
  String get tribSurvivalFull => 'Supervivencia con tus PV <j>llenos</j>.';

  @override
  String get tribReward => 'Recompensa';

  @override
  String tribRewardLine(String e, String j) {
    return 'Esencia ×$e · $j Jade';
  }

  @override
  String get tribFace => 'Enfrenta a los Cielos';

  @override
  String tribFaceSub(String hp, String rating) {
    return 'con $hp PV · $rating';
  }

  @override
  String tribRetryIn(String time) {
    return 'Reintenta en $time · o ve un anuncio';
  }

  @override
  String get tribFaceLabel =>
      'Enfrenta a los Cielos: inicia la tribulación ahora';

  @override
  String get tribPostponeLabel =>
      'Aplazar y rellenar: una Rutina de un toque, Entrenar hasta llenar y luego Meditar hasta llenar';

  @override
  String get tribPostpone => 'Aplazar y rellenar';

  @override
  String get tribPostponeSub => 'Rutina: Entrenar al máx. → Meditar al máx.';

  @override
  String tribHealLabel(String n) {
    return 'Usar ahora una Píldora Curativa, tienes $n';
  }

  @override
  String tribLossRule(String min, String retry) {
    return 'Derrota: solo Herida Interna ($min min) · el reino sigue pendiente · reintenta en $retry min / anuncio';
  }

  @override
  String f22HeroLabel(String name, String n) {
    return '$name resiste bajo el rayo $n';
  }

  @override
  String f22StrikeOf(String a, String n) {
    return 'Rayo $a de $n';
  }

  @override
  String get f22Strike => 'Rayo';

  @override
  String f22Of(String n) {
    return 'de $n';
  }

  @override
  String f22HudLabel(String name, String hp, String max, String qi) {
    return '$name, PV $hp de $max, Qi $qi';
  }

  @override
  String f22Qi(String p) {
    return 'Qi $p';
  }

  @override
  String f22HealAuto(String p) {
    return 'Píldora Curativa auto. al $p';
  }

  @override
  String f22Won(String realm) {
    return 'Los Cielos ceden · se abre $realm';
  }

  @override
  String get f22Survival => 'Supervivencia';

  @override
  String get f22AtRisk => 'En riesgo';

  @override
  String get f22OnTrack => 'Bien encaminado';

  @override
  String f22Rest(String range, String dmg, String last) {
    return 'rayos $range ≈<v>$dmg</v>$last';
  }

  @override
  String f22LastX(String m) {
    return ' (último $m)';
  }

  @override
  String get f22Falls => 'Los PV caen a 0 · cúrate ya';

  @override
  String f22Ends(String hp) {
    return 'Termina con ~$hp PV';
  }

  @override
  String f22HealFires(String p, String v) {
    return 'bajo $p se usa una Píldora Curativa (+$v)';
  }

  @override
  String f22HealLabel(String n, String p) {
    return 'Usar ahora una Píldora Curativa, tienes $n, auto. al $p de PV';
  }

  @override
  String f22Footer(String ord, String realm) {
    return 'Sobrevive al $ord rayo y se abre $realm · el cielo te juzga a solas, las mascotas esperan abajo';
  }

  @override
  String get f22Lost => 'Abatido';

  @override
  String f22LostSub(String time) {
    return 'Herida Interna · el reino sigue pendiente · reintenta en $time';
  }

  @override
  String unDialogLabel(String name) {
    return '$name desbloqueado';
  }

  @override
  String get unSeal => '解锁';

  @override
  String unNew(String name) {
    return 'Nuevo: $name';
  }

  @override
  String unAt(String realm, String level) {
    return 'DESBLOQUEADO EN $realm $level';
  }

  @override
  String get unGoThere => 'Ir allí';

  @override
  String unAlso(String at) {
    return 'También desbloqueado en $at';
  }

  @override
  String get unDescRoutines =>
      'Encadena Combate, Entrenar y Meditar en un bucle que sigue funcionando mientras no estás.';

  @override
  String get unDescCombat =>
      'Lucha contra monstruos en el mapa por Piedras Espirituales, equipo y materiales. Veinte victorias superan una zona.';

  @override
  String get unDescPavilion =>
      'Una tienda de espadas cuyo surtido cambia cada 6 horas. Gasta Piedras Espirituales en espadas y manuales.';

  @override
  String get unDescBody =>
      'Entrena tu cuerpo: los PV crecen mientras entrenas y cada etapa endurece tu DEF.';

  @override
  String get unDescAlchemy =>
      'Elabora píldoras con hierbas: curativas, de recuperación de Qi y las que te ayudan a avanzar.';

  @override
  String get unDescForging => 'Mejora, crea y desguaza equipo en la forja.';

  @override
  String get unDescDungeon =>
      'Supera las oleadas y al jefe de la Cueva de la Veta Espiritual por mineral, cristales y equipo.';

  @override
  String get unDescRebirth =>
      'Aún no. Renace cuando el progreso se frene: empieza de nuevo con Karma para ventajas permanentes.';

  @override
  String get unDescTribulations =>
      'Desde Núcleo Dorado, los Cielos ponen a prueba cada avance con rayos. Los PV, la DEF y la resistencia deciden.';

  @override
  String get unFindRoutines =>
      'Encuéntralo luego en la casilla ⟳ junto a Combate · Cultivar · Entrenar.';

  @override
  String get unFindCombat =>
      'Encuéntralo luego en la casilla Combate y en el Mapa.';

  @override
  String get unFindShop => 'Encuéntralo luego en la Tienda.';

  @override
  String get unFindBody =>
      'Encuéntralo luego en la casilla Entrenar junto a Cultivar.';

  @override
  String get unFindAlchemy =>
      'Encuéntralo luego en el icono de Alquimia a la izquierda.';

  @override
  String get unFindForge => 'Encuéntralo luego en la pantalla de Equipo.';

  @override
  String get unFindMap => 'Encuéntralo luego en el Mapa.';

  @override
  String get unFindRebirth =>
      'Encuéntralo luego en el icono de Renacimiento a la derecha.';

  @override
  String get unFindTribulations =>
      'Llega tras una tirada exitosa en un umbral de reino.';

  @override
  String get unDescWoodcutting =>
      'Tala árboles espirituales por madera: combustible de alquimia, recetas de Forja y hierbas raras.';

  @override
  String get unDescFishing =>
      'Pesca en aguas espirituales peces para cocinar y perlas raras para accesorios.';

  @override
  String get unDescCooking =>
      'Cocina pescado y grano en comidas que te fortalecen, y comida para tus mascotas.';

  @override
  String get unFindWorkers =>
      'Encuéntralo luego en el icono de Alquimia → Ayudantes.';

  @override
  String get unPreset => 'Preajuste · Combatir y crecer';

  @override
  String unUntilHp(String p) {
    return 'hasta PV < $p';
  }

  @override
  String get unUntilFull => 'hasta llenar los PV';

  @override
  String get unFor1h => 'durante 1 h';

  @override
  String get unMeditate => 'Meditar';

  @override
  String get unRepeats => 'Se repite · nunca avanza ni inicia tribulaciones';

  @override
  String get grToast => 'Lugar desbloqueado';

  @override
  String grToastSub(String name, String verb, String mult) {
    return '$name · $verb $mult';
  }

  @override
  String get grMeditate => 'Meditar';

  @override
  String get grTrain => 'Entrenar';

  @override
  String grDialogLabel(String name) {
    return '$name desbloqueado';
  }

  @override
  String get grMeditationSite => 'Lugar de Meditación';

  @override
  String get grTrainingGround => 'Campo de Entrenamiento';

  @override
  String grKindElement(String kind, String el) {
    return '$kind · $el';
  }

  @override
  String grKindFocus(String kind, String ex) {
    return '$kind · $ex';
  }

  @override
  String get grMinRealm => 'Reino mín.';

  @override
  String get grUpkeep => 'Mantenimiento';

  @override
  String get grFree => 'Gratis';

  @override
  String grPerHour(String v) {
    return '$v/h';
  }

  @override
  String get grAffinity => 'Afinidad';

  @override
  String grAffinityValue(String el, String p) {
    return '$el $p';
  }

  @override
  String get grFocus => 'Enfoque';

  @override
  String grFocusValue(String p) {
    return '$p EXP';
  }

  @override
  String get grCompared => 'Comparado con tu lugar';

  @override
  String grRate(String v) {
    return '$v/s';
  }

  @override
  String grQiWhile(String a, String b) {
    return 'Qi al meditar · $a → $b';
  }

  @override
  String grHpWhile(String a, String b) {
    return 'Temple al entrenar · $a → $b';
  }

  @override
  String grHintNone(String method, String el, String p) {
    return 'Tu método, <b>$method</b>, no tiene elemento. Aprende un método de $el para $p más aquí.';
  }

  @override
  String grHintMatch(String method, String p) {
    return 'Tu método, <b>$method</b>, coincide con este lugar: $p incluido.';
  }

  @override
  String grHintOther(String method, String mel, String el, String p) {
    return 'Tu método, <b>$method</b> ($mel), no coincide. Un método de $el añade $p aquí.';
  }

  @override
  String grHintFocus(String ex, String p) {
    return 'Entrena <b>$ex</b> aquí para $p EXP de maestría.';
  }

  @override
  String get grUseNow => 'Usar ya';

  @override
  String get grUseNowNote =>
      'Usar ya abre el mapa con el filtro Meditar activado.';

  @override
  String get grUseNowNoteTrain =>
      'Usar ya abre el mapa con el filtro Entrenar activado.';

  @override
  String toastBtDetail(String m) {
    return 'Avance · ATQ $m';
  }

  @override
  String toastTemperDetail(String m) {
    return 'Avance · DEF $m';
  }

  @override
  String get toastAuto => 'Auto';

  @override
  String get tipBetterSite => 'Mejor lugar desbloqueado';

  @override
  String get tipBetterGround => 'Mejor lugar desbloqueado';

  @override
  String get tipSwitch => 'Cambiar';

  @override
  String get tipBodyWeak => 'El cuerpo se rezaga · entrena';

  @override
  String get toastQuestDone => 'Misión completada';

  @override
  String get toastClaim => 'Reclamar';

  @override
  String toastUnlocked(String name) {
    return '$name desbloqueado';
  }

  @override
  String get toastHonourDone => 'Honor obtenido';

  @override
  String toastQuestLabel(String quest) {
    return '$quest completada, toca para reclamar';
  }

  @override
  String lfFurnaceToast(String name, String success) {
    return '$name · +$success% éxito';
  }

  @override
  String lfLockToast(String realm) {
    return 'Se abre en $realm 1';
  }

  @override
  String lfAutoSalvageToast(String n, String max) {
    return 'Desguaza $n/$max a mano';
  }

  @override
  String get lfLockedToast => 'Fijado · nunca se desguaza';

  @override
  String get lfStep4Toast => 'Requiere Rutina Disciplinada';

  @override
  String get qsTitle => 'Misiones';

  @override
  String qsResetsIn(String t) {
    return 'Se reinicia en $t';
  }

  @override
  String get qsTabDaily => 'Diarias';

  @override
  String get qsTabWeekly => 'Semanales';

  @override
  String get qsTabPath => 'Sendero';

  @override
  String get qsTabHonours => 'Honores';

  @override
  String get qsDailyMerit => 'Mérito diario';

  @override
  String qsMeritDone(String n, String of) {
    return '$n / $of hechas';
  }

  @override
  String qsRerollFree(String n) {
    return 'Cambiar · $n gratis';
  }

  @override
  String get qsRerollAd => 'Cambiar · anuncio';

  @override
  String get qsRerollNone => 'Sin cambios';

  @override
  String get qsRerollPick => 'Toca › para cambiar';

  @override
  String get qsRerollCancel => 'Cambio desactivado';

  @override
  String get qsOpen => '¡Abrir!';

  @override
  String qsMerit5(String jade) {
    return '5/5 · +$jade Jade · +1 pt';
  }

  @override
  String get qsMerit3 => '3/5';

  @override
  String get qsOpenChest3 => 'Abrir el cofre de 3 misiones';

  @override
  String get qsOpenChest5 => 'Abrir el cofre de 5 misiones';

  @override
  String get qsWeeklyChest => 'Cofre semanal';

  @override
  String qsWeeklyNext(String pts, String reward) {
    return 'Próximo a $pts pts: $reward · 1 pt por día completo';
  }

  @override
  String get qsWeeklyAll =>
      'Todos los cofres alcanzados · 1 pt por día completo';

  @override
  String qsWeeklyReady(String pts) {
    return 'Cofre de $pts pts listo · toca para abrir';
  }

  @override
  String qsChestTier(String pts) {
    return '$pts pts';
  }

  @override
  String qsPathLabel(String c, String i, String n) {
    return 'Sendero · Capítulo $c · $i/$n';
  }

  @override
  String get qsPathDone => 'Sendero · capítulos completos';

  @override
  String get qsPathDoneLine => 'El sendero continúa más allá del Vacío';

  @override
  String qsChapter(String n, String name) {
    return 'Capítulo $n · $name';
  }

  @override
  String get qsChapterReward => 'Recompensa del capítulo';

  @override
  String qsStepReward(String n) {
    return 'Cada paso: Jade ×$n';
  }

  @override
  String get qsClaimAll => 'Reclamar todo';

  @override
  String get qsClaim => 'Reclamar recompensa';

  @override
  String qsGoTo(String where) {
    return 'Ir a $where';
  }

  @override
  String qsLockedDaily(String at) {
    return 'Las misiones diarias se abren en $at';
  }

  @override
  String qsLockedHonours(String at) {
    return 'Los Honores se abren en $at';
  }

  @override
  String get qsLockedNote => 'Lo que logres antes se conserva.';

  @override
  String get qsClaimed => 'Reclamado';

  @override
  String qsGot(String what) {
    return 'Reclamado: $what';
  }

  @override
  String qsDqQi3(String n) {
    return 'Avanza $n niveles de Qi';
  }

  @override
  String qsDqTap(String n) {
    return 'Toca a tu cultivador $n veces';
  }

  @override
  String qsDqKill(String n) {
    return 'Derrota $n monstruos';
  }

  @override
  String qsDqBoss(String n) {
    return 'Derrota $n veces a un jefe de mapa';
  }

  @override
  String get qsDqOffline => 'Cobra las ganancias sin conexión una vez';

  @override
  String qsDqMine(String n) {
    return 'Extrae $n de mineral';
  }

  @override
  String qsDqPills(String n) {
    return 'Elabora $n píldoras';
  }

  @override
  String qsDqBody(String n) {
    return 'Gana una capa corporal o $n de maestría';
  }

  @override
  String get qsDqBath => 'Usa un Baño Medicinal';

  @override
  String qsDqEnhance(String n) {
    return 'Mejora equipo $n veces';
  }

  @override
  String qsDqSalvage(String n) {
    return 'Desguaza $n objetos';
  }

  @override
  String qsDqWood(String n) {
    return 'Tala $n de madera';
  }

  @override
  String qsDqDungeon(String n) {
    return 'Haz $n entradas a mazmorras';
  }

  @override
  String qsDqFish(String n) {
    return 'Pesca $n peces';
  }

  @override
  String qsDqCook(String n) {
    return 'Cocina $n comidas';
  }

  @override
  String qsDqTower(String n) {
    return 'Sube $n pisos de la Torre de Pruebas';
  }

  @override
  String qsDqPet(String n) {
    return 'Alimenta a tu mascota $n veces';
  }

  @override
  String qsDqField(String n) {
    return 'Cosecha $n parcelas de Campo Espiritual';
  }

  @override
  String get qsDqAttempt => 'Intenta un umbral o una Tribulación';

  @override
  String get qsDqSect => 'Contribuye a tu Secta una vez';

  @override
  String qsDqRestore(String n) {
    return 'Usa $n píldoras restauradoras';
  }

  @override
  String qpReach(String realm) {
    return 'Alcanza $realm';
  }

  @override
  String qpKillsOn(String n, String map) {
    return 'Derrota $n monstruos en $map';
  }

  @override
  String get qpEquipSword => 'Compra o equipa una espada';

  @override
  String qpExercise(String exercise) {
    return 'Empieza $exercise';
  }

  @override
  String qpMine(String n, String ore) {
    return 'Extrae $n $ore';
  }

  @override
  String qpBoss(String boss) {
    return 'Derrota a $boss';
  }

  @override
  String qpCraftFirst(String pill) {
    return 'Elabora tu primera $pill';
  }

  @override
  String qpCraft(String pill) {
    return 'Elabora una $pill';
  }

  @override
  String get qpForge => 'Forja un objeto';

  @override
  String qpDungeon(String dungeon) {
    return 'Supera $dungeon una vez';
  }

  @override
  String qpBody(String stage) {
    return 'Completa $stage';
  }

  @override
  String qpTrib(String n) {
    return 'Sobrevive a la Tribulación $n';
  }

  @override
  String qpSkill(String skill, String n) {
    return 'Alcanza $skill $n';
  }

  @override
  String qpTower(String n) {
    return 'Supera el piso $n de la Torre de Pruebas';
  }

  @override
  String get qpViewRebirth => 'Mira la pantalla de Renacimiento';

  @override
  String get hnFromAch => 'DE LOS LOGROS';

  @override
  String hnQiTotal(String pct) {
    return '+$pct% Qi';
  }

  @override
  String hnAll(String n, String of) {
    return 'Todo · $n/$of';
  }

  @override
  String hnCatCount(String name, String n, String of) {
    return '$name $n/$of';
  }

  @override
  String get hnCatCultivation => 'Cultivo';

  @override
  String get hnCatBody => 'Cuerpo';

  @override
  String get hnCatRebirth => 'Renacimiento';

  @override
  String get hnCatCombat => 'Combate';

  @override
  String get hnCatGear => 'Equipo';

  @override
  String get hnCatSkills => 'Oficios';

  @override
  String get hnCatCollection => 'Colección';

  @override
  String get hnCatSocial => 'Social';

  @override
  String get hnDone => '¡Hecho!';

  @override
  String hnActive(String bonus) {
    return '$bonus activo';
  }

  @override
  String get hnFooter =>
      'Los bonos de logros son permanentes y sobreviven al Renacimiento. Todos juntos alcanzan +300% Qi.';

  @override
  String hnClaimLabel(String bonus) {
    return 'Reclamar: $bonus';
  }

  @override
  String get hnKindPermanent => 'PERMANENTE';

  @override
  String get hnKindBreakthrough => 'AVANCE';

  @override
  String get hnKindOnce => 'ÚNICA VEZ';

  @override
  String get hnKindUnlock => 'DESBLOQUEO';

  @override
  String get hnTitles => 'Títulos';

  @override
  String get hnTitleNone => 'Sin título';

  @override
  String get hnTitleOn => 'En uso';

  @override
  String hnTitleEarned(String title) {
    return 'Nuevo título: $title';
  }

  @override
  String hnAchDone(String name) {
    return 'Logro: $name';
  }

  @override
  String get rkTitle => 'Clasificación';

  @override
  String get rkGlobal => 'Global';

  @override
  String get rkTabRealm => 'Reino';

  @override
  String get rkTabPower => 'Poder';

  @override
  String get rkTabTower => 'Torre de Pruebas';

  @override
  String rkSeason(String n) {
    return 'Temporada $n';
  }

  @override
  String rkEndsIn(String time) {
    return '· termina en $time';
  }

  @override
  String get rkThisWeek => 'Esta semana';

  @override
  String rkResetsIn(String time) {
    return '· se reinicia en $time';
  }

  @override
  String get rkAllTime => 'Histórico';

  @override
  String get rkAllTimeSub => '· reino más alto alcanzado';

  @override
  String get rkOfflineTag => '· sin conexión';

  @override
  String rkRewards(String a, String b) {
    return 'Top 100: marco de título + <j>Jade ×$a</j> · Top 1,000: <j>Jade ×$b</j>';
  }

  @override
  String get rkRewardsRealm => 'Top 100: marco de título';

  @override
  String get rkRewardsTower =>
      'Top 10: <j>Marco del Señor de la Torre</j> · Top 100: título Señor de la Torre';

  @override
  String get rkYou => 'TÚ';

  @override
  String rkToday(String n) {
    return '▲$n hoy';
  }

  @override
  String get rkNoTitle => 'Sin título';

  @override
  String get rkFooter =>
      'La clasificación solo usa partidas validadas en la nube. El filtro de amigos llegará con las Sectas.';

  @override
  String get rkLoading => 'Leyendo la Clasificación Celestial…';

  @override
  String get rkLoadingSub => 'Tu puntuación está abajo.';

  @override
  String get rkOffline => 'La clasificación necesita conexión';

  @override
  String get rkOfflineSub =>
      'Tu puntuación está abajo. Las tablas se cargan cuando tienes conexión.';

  @override
  String get rkEmpty => 'Aún no hay nadie clasificado';

  @override
  String get rkEmptySub =>
      'Tu próximo guardado en la nube te pondrá en esta tabla.';

  @override
  String get rkEmptyTowerSub =>
      'Supera un piso esta semana; tu próximo guardado en la nube te clasifica.';

  @override
  String get rkPending => 'Comprobando tu último progreso';

  @override
  String get rkNameHidden => 'Nombre oculto · toca para cambiar';

  @override
  String rkYouLabel(String rank, String score) {
    return 'Tu puesto: $rank, $score. Toca para cambiar tu nombre en la clasificación.';
  }

  @override
  String get rkNameTitle => 'Tu nombre en la clasificación';

  @override
  String get rkNameSub =>
      'El nombre de tu cultivador, visible en cada tabla: de 2 a 16 letras (se permiten espacios, \' y -).';

  @override
  String get rkNameField => 'Nombre';

  @override
  String get rkNameSave => 'Guardar';

  @override
  String get rkNameCancel => 'Cancelar';

  @override
  String get rkNameErrLength => 'De 2 a 16 letras, por favor';

  @override
  String get rkNameErrChars => 'Solo letras, espacios, \' y -';

  @override
  String get rkNameErrBlocked =>
      'Ese nombre no puede mostrarse en la clasificación';

  @override
  String get rkNameErrOffline =>
      'No se puede llegar a los Cielos. Inténtalo más tarde.';

  @override
  String rkFloor(String n) {
    return 'P$n';
  }

  @override
  String rkRowLabel(String rank, String name, String score) {
    return 'Puesto $rank: $name, $score';
  }

  @override
  String get mlTitle => 'Correo';

  @override
  String mlStatus(String u, String c) {
    return '$u sin leer · $c por reclamar';
  }

  @override
  String mlFrom(String who, String when) {
    return 'De $who · $when';
  }

  @override
  String mlAttachments(String n) {
    return 'Adjuntos · $n';
  }

  @override
  String mlExpiresIn(String t) {
    return 'Caduca en $t';
  }

  @override
  String get mlVanish => 'Las cartas sin reclamar desaparecen con sus regalos.';

  @override
  String get mlClaim => 'Reclamar';

  @override
  String mlClaimedAgo(String t) {
    return 'reclamado $t';
  }

  @override
  String mlPage(String i, String n) {
    return '— $i de $n —';
  }

  @override
  String get mlEmpty => 'No hay cartas';

  @override
  String get mlEmptySub =>
      'Aquí llegan los regalos de los Ancianos, las misiones pendientes y las recompensas de eventos.';

  @override
  String mlDaysAgo(String n) {
    return 'hace $n días';
  }

  @override
  String get mlDayAgo => 'hace 1 día';

  @override
  String mlHoursAgo(String n) {
    return 'hace $n h';
  }

  @override
  String get mlJustNow => 'ahora mismo';

  @override
  String get mlUnread => 'Sin leer';

  @override
  String mlOpenLetter(String title) {
    return 'Abrir carta: $title';
  }

  @override
  String get mlStones => 'Piedras Espirituales';

  @override
  String mlJade(String n) {
    return 'Jade ×$n';
  }

  @override
  String mlInsight(String n) {
    return 'Iluminación ×$n';
  }

  @override
  String get mlTemper => 'Impulso de Temple';

  @override
  String get mlEarthGear => 'Pieza de equipo Terrenal';

  @override
  String get mlHeavenGear => 'Pieza de equipo Celestial';

  @override
  String get mlSpiritSword => 'Espada Espiritual';

  @override
  String get mlEarthTalisman => 'Talismán Terrenal';

  @override
  String mlKarma(String n) {
    return 'Karma ×$n';
  }

  @override
  String qsRebirthUnclaimed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n recompensas de misión sin reclamar',
      one: '1 recompensa de misión sin reclamar',
    );
    return '$_temp0';
  }

  @override
  String get tapToGatherQi => 'Toca para reunir Qi';

  @override
  String get tapToTrainFaster => 'Toca para entrenar más rápido';

  @override
  String get breakthrough => 'Avance';

  @override
  String get temperThrough => 'Avance';

  @override
  String toDestination(String target) {
    return '→ $target';
  }

  @override
  String zoneReset(String zone, int wins) {
    return 'Derrota · $zone vuelve a 0/$wins';
  }

  @override
  String get menu => 'Menú';

  @override
  String get buyJade => 'Comprar Jade';

  @override
  String profileOpen(String name, String realm) {
    return '$name, $realm. Abrir el resumen del personaje';
  }

  @override
  String get railMap => 'Mapa';

  @override
  String get railAlchemy => 'Alquimia';

  @override
  String get railGear => 'Equipo';

  @override
  String get railPets => 'Mascotas';

  @override
  String get railMail => 'Correo';

  @override
  String get railStarter => 'Inicio';

  @override
  String get railQuests => 'Misiones';

  @override
  String get railShop => 'Tienda';

  @override
  String get railEvent => 'Evento';

  @override
  String get railRebirth => 'Renacer';

  @override
  String get railRanks => 'Clasif.';

  @override
  String get tagBestValue => '¡Mejor oferta!';

  @override
  String get tagFree => 'GRATIS';

  @override
  String realmShort(String realm, String level) {
    return '$realm $level';
  }

  @override
  String lockedUntil(String system, String when) {
    return '$system, bloqueado hasta $when';
  }

  @override
  String get comingSoonBody => 'Esto se abrirá en una próxima actualización.';

  @override
  String get nextGoal => 'Próxima meta';

  @override
  String get goalGo => '¡Vamos!';

  @override
  String goalDefeatBoss(String boss) {
    return 'Derrota a\n$boss';
  }

  @override
  String goalClearZone(String zone, String map) {
    return 'Supera $zone\nen $map';
  }

  @override
  String goalReachBattle(String target) {
    return 'Alcanza $target\npara combatir';
  }

  @override
  String goalReachRealm(String realm) {
    return 'Alcanza\n$realm';
  }

  @override
  String goalReward(String n) {
    return '×$n';
  }

  @override
  String goalLabel(String goal, String progress) {
    return 'Próxima meta: $goal, $progress. Vamos';
  }

  @override
  String qiPerSecond(String rate) {
    return '+$rate Qi/s';
  }

  @override
  String poolOfMax(String max) {
    return '/ $max';
  }

  @override
  String qiGaugeLabel(String current, String max) {
    return 'Qi $current de $max máx.';
  }

  @override
  String hpGaugeLabel(String current, String max) {
    return 'PV $current de $max máx.';
  }

  @override
  String meditateGroundLabel(String ground, String rate, String mult) {
    return 'Lugar de Meditación: $ground, $rate Qi por segundo, $mult. Abre el mapa con el filtro Meditar';
  }

  @override
  String get breakthroughGlyph => '突破';

  @override
  String breakthroughLabel(String target) {
    return 'Avance a $target';
  }

  @override
  String get auto => 'Auto';

  @override
  String get autoOff => 'Auto no';

  @override
  String autoLabel(String state) {
    return 'Rutina: $state';
  }

  @override
  String get routineOn => 'en marcha';

  @override
  String get routineOff => 'desactivada';

  @override
  String get heroTapLabel => 'Tu cultivador. Toca para reunir Qi';

  @override
  String get tileBattle => 'Combate';

  @override
  String get tileCultivate => 'Cultivar';

  @override
  String get tileTrain => 'Entrenar';

  @override
  String zoneChip(String map, String zone) {
    return '$map Z$zone';
  }

  @override
  String bossChip(String map) {
    return '$map Jefe';
  }

  @override
  String tileBattleLabel(String where) {
    return 'Combate: $where';
  }

  @override
  String tileCultivateLabel(String ground, String mult) {
    return 'Cultivar: $ground $mult';
  }

  @override
  String tileTrainLabel(String ground, String mult) {
    return 'Entrenar: $ground $mult';
  }

  @override
  String get temperGlyph => '炼体';

  @override
  String temperLabel(String target) {
    return 'Avance a $target';
  }

  @override
  String layerOfNine(String n) {
    return 'Capa $n / 9';
  }

  @override
  String layerOfNineLabel(String n) {
    return 'Capa $n de 9';
  }

  @override
  String temperRate(String rate) {
    return '+$rate/s';
  }

  @override
  String temperRateLabel(String rate) {
    return 'Temple por segundo, $rate. Toca para ver el desglose de fuentes';
  }

  @override
  String stageTempered(String stage) {
    return '$stage, templado';
  }

  @override
  String stageCurrent(String stage) {
    return '$stage, etapa actual';
  }

  @override
  String stageNextLocked(String stage) {
    return '$stage, siguiente etapa, bloqueada';
  }

  @override
  String get mortalBody => 'Cuerpo Mortal';

  @override
  String masteryChip(String level) {
    return 'M$level';
  }

  @override
  String exerciseLabel(String name, String level) {
    return '$name, maestría $level';
  }

  @override
  String exerciseActiveLabel(String name, String level) {
    return '$name, activo, maestría $level';
  }

  @override
  String get exerciseFocusSuffix =>
      'ejercicio enfocado aquí: +50% EXP de maestría';

  @override
  String exerciseLocked(String name, String stage) {
    return '$name, se desbloquea en $stage';
  }

  @override
  String bathActiveChip(String mult, String min) {
    return '×$mult · ${min}m';
  }

  @override
  String bathActiveLabel(String name, String mult, String min) {
    return '$name activo: ×$mult Temple, quedan $min minutos';
  }

  @override
  String ownedChip(String n) {
    return '×$n';
  }

  @override
  String ownedLabel(String name, String n) {
    return '$name, tienes $n';
  }

  @override
  String bloodGateWarning(String name) {
    return '$name es necesaria para tu próximo avance de etapa. Guárdala para el umbral.';
  }

  @override
  String trainGroundLabel(String ground, String mult) {
    return 'Campo de Entrenamiento: $ground, $mult Temple. Abre el mapa con el filtro Entrenar';
  }

  @override
  String get trainHeroTapLabel =>
      'Tu cultivador. Toca para entrenar más rápido';

  @override
  String injuriesLabel(String n) {
    return 'Heridas ×$n. Toca para ver cada acumulación y su temporizador';
  }

  @override
  String get chBack => 'Atrás';

  @override
  String get chClose => 'Cerrar';

  @override
  String get chNavOverview => 'Resumen';

  @override
  String get chNavEquipment => 'Equipo';

  @override
  String get chNavTechniques => 'Técnicas';

  @override
  String get chNavBag => 'Bolsa';

  @override
  String get chNavPets => 'Mascotas';

  @override
  String get chNavCosmetics => 'Cosméticos';

  @override
  String chComingLater(String system) {
    return '$system: próximamente';
  }

  @override
  String get chEquipmentTitle => 'Equipo';

  @override
  String get chCharacterTitle => 'Personaje';

  @override
  String get chTechniquesTitle => 'Técnicas';

  @override
  String get chBagTitle => 'Bolsa';

  @override
  String get chPavilionTitle => 'Pabellón de Espadas';

  @override
  String get chPowerWord => 'poder';

  @override
  String chPowerLabel(String power) {
    return 'Poder de combate $power';
  }

  @override
  String get chLoadoutMeditate => 'Meditar';

  @override
  String get chLoadoutBattle => 'Combate';

  @override
  String get chLoadoutTribulation => 'Tribulación';

  @override
  String chLoadoutActive(String name) {
    return 'Conjunto $name, activo';
  }

  @override
  String chLoadoutLocked(String name, String at) {
    return 'Conjunto $name, bloqueado hasta $at';
  }

  @override
  String chLoadoutLabel(String name) {
    return 'Conjunto $name, toca para usarlo, mantén pulsado para renombrar o sobrescribir';
  }

  @override
  String chLoadoutWorn(String name) {
    return 'Conjunto $name';
  }

  @override
  String chLoadoutNew(String name) {
    return 'Conjunto $name · Auto-equipar lo llena';
  }

  @override
  String chLoadoutSheetTitle(String name) {
    return 'Conjunto $name';
  }

  @override
  String get chLoadoutName => 'Nombre';

  @override
  String chLoadoutNameHint(String name) {
    return '$name';
  }

  @override
  String get chLoadoutWornNote => 'En uso: guarda lo que equipes.';

  @override
  String chLoadoutHolds(String n, String prio) {
    return 'Guarda $n de 7 piezas · Prioriza $prio';
  }

  @override
  String get chLoadoutEmpty => 'Sin usar: el primer toque copia lo que llevas.';

  @override
  String get chLoadoutOverwrite => 'Guardar aquí lo que llevo';

  @override
  String get chLoadoutSaved => 'Conjunto guardado';

  @override
  String get chLoadoutWear => 'Usar este conjunto';

  @override
  String get chLoadoutAuto => 'Mente Preparada · úsalo al';

  @override
  String get chLoadoutAutoOff =>
      'La ventaja de Karma Mente Preparada cambia de conjunto según la actividad.';

  @override
  String get chLoadoutDone => 'Hecho';

  @override
  String chLoadoutsLater(String at) {
    return 'Los conjuntos se abren en $at';
  }

  @override
  String get chDamageCaps => 'DAÑO';

  @override
  String get chSlotEmpty => 'Vacío';

  @override
  String chSlotEmptyLabel(String slot) {
    return '$slot: vacío';
  }

  @override
  String chSwordSlotLabel(String name, String rarity, String enh, String mult) {
    return 'Espada: $name, rareza $rarity $enh, Daño $mult';
  }

  @override
  String chArmorSlotLabel(String slot, String name, String enh, String stats) {
    return '$slot: $name $enh, $stats';
  }

  @override
  String chArmorRobeLine(String hp, String def) {
    return '+$hp PV · +$def DEF';
  }

  @override
  String chArmorBracersLine(String atk, String crit) {
    return '+$atk ATQ · +$crit Crít.';
  }

  @override
  String chArmorBootsLine(String spd, String dodge) {
    return '+$spd VEL · +$dodge Esq.';
  }

  @override
  String get chAccessories => 'Accesorios';

  @override
  String chAccessoryLabel(String slot, String meta, String stats) {
    return '$slot: $meta, $stats';
  }

  @override
  String get chAccessoryEmpty => 'Vacío · los accesorios caen en combate';

  @override
  String chPendantSlotOpens(String realm) {
    return 'Hueco de colgante: $realm 1';
  }

  @override
  String chStatsOf(String n, String max) {
    return '$n de $max atributos';
  }

  @override
  String chTierShort(String tier) {
    return 'T$tier';
  }

  @override
  String chItemLevel(String level) {
    return 'Nv. $level';
  }

  @override
  String chStatsCount(String n) {
    return '$n atrib.';
  }

  @override
  String get chPrioritise => 'Priorizar';

  @override
  String get chPrioQi => 'Qi';

  @override
  String get chPrioBody => 'Cuerpo';

  @override
  String get chPrioDamage => 'Daño';

  @override
  String get chPrioStones => 'Piedras';

  @override
  String chPrioritiseLabel(String name) {
    return 'Priorizar $name al auto-equipar';
  }

  @override
  String get chAutoEquipBest => 'Auto-equipar lo mejor';

  @override
  String chAutoEquipLabel(String name) {
    return 'Auto-equipar el mejor equipo para $name';
  }

  @override
  String chCompareLabel(String name) {
    return '$name: ficha y comparación';
  }

  @override
  String get chNewTag => 'NUEVO';

  @override
  String chDroppedJustNow(String src) {
    return '$src · ahora mismo';
  }

  @override
  String chReqOk(String realm) {
    return 'Requiere $realm · puedes usarlo';
  }

  @override
  String chReqBlocked(String realm) {
    return 'Requiere $realm · aún no';
  }

  @override
  String chRolledStats(String rarity) {
    return 'Atributos sorteados · dónde cayó cada uno en el rango $rarity';
  }

  @override
  String get chNoRolledStats => 'Solo atributos fijos';

  @override
  String get chComparedWithEquipped => 'Comparado con lo equipado';

  @override
  String get chThisIsEquipped => 'Esta pieza está equipada';

  @override
  String get chNothingEquipped => 'Nada equipado';

  @override
  String chDeltaNew(String v) {
    return '$v nuevo';
  }

  @override
  String chDeltaLost(String v) {
    return '$v perdido';
  }

  @override
  String chVerdictLoadout(String group) {
    return 'Conjunto $group:';
  }

  @override
  String chVerdictHp(String hp) {
    return '$hp PV máx.';
  }

  @override
  String chVerdictQiUp(String pct) {
    return 'Qi más rápido en $pct';
  }

  @override
  String chVerdictQiDown(String pct) {
    return 'Qi más lento en $pct';
  }

  @override
  String chVerdictTemperUp(String pct) {
    return 'Temple más rápido en $pct';
  }

  @override
  String chVerdictTemperDown(String pct) {
    return 'Temple más lento en $pct';
  }

  @override
  String chVerdictPower(String power) {
    return '$power de poder de combate';
  }

  @override
  String get chVerdictSame => 'sin cambios';

  @override
  String chVerdictBetterFor(String acts) {
    return 'Mejor para $acts.';
  }

  @override
  String chVerdictWorseFor(String acts) {
    return 'Peor para $acts.';
  }

  @override
  String chVerdictMixed(String better, String worse) {
    return 'Mejor para $better, no para $worse.';
  }

  @override
  String get chActBattle => 'Combate';

  @override
  String get chActTrain => 'Entrenar';

  @override
  String get chActMeditate => 'Meditar';

  @override
  String get chListAnd => ' y';

  @override
  String get chListOr => ' o';

  @override
  String get chEquip => 'Equipar';

  @override
  String get chUnequip => 'Quitar';

  @override
  String get chEnhanceOne => 'Mejorar +1';

  @override
  String chEnhanceLabel(String stones) {
    return 'Mejorar +1 por $stones Piedras Espirituales';
  }

  @override
  String chEnhanceSuccess(String level) {
    return 'Mejorado a +$level';
  }

  @override
  String chEnhanceFail(String level) {
    return 'Golpe fallido · +$level';
  }

  @override
  String get chEnhanceShort => 'Piedras insuficientes';

  @override
  String get chSalvage => 'Desguazar';

  @override
  String chSalvageLabel(String stones) {
    return 'Desguazar por $stones Piedras Espirituales';
  }

  @override
  String chSalvageRefining(String n) {
    return '· $n de Refinado';
  }

  @override
  String get chSalvageEquipped => 'Quítalo primero';

  @override
  String get chSalvageLocked => 'Los objetos fijados nunca se desguazan';

  @override
  String get chLockItemLabel =>
      'Fijar este objeto (los objetos fijados nunca se desguazan)';

  @override
  String get chReforgeLabel => 'Reforjar un atributo (Reforja I)';

  @override
  String get chReforgeAtForge => 'Reforja en la Forja';

  @override
  String get chCombatPower => 'Poder de combate';

  @override
  String get chTitleCaps => 'Título';

  @override
  String get chNoTitle => 'Aún sin título';

  @override
  String chTitleRowLabel(String title) {
    return 'Título: $title. Cambiar título';
  }

  @override
  String get chTitlesLater => 'Los títulos se ganan con tribulaciones y logros';

  @override
  String get chStatsTitle => 'Atributos';

  @override
  String get chMultipliersTitle => 'Multiplicadores';

  @override
  String get chStatHp => 'PV';

  @override
  String get chStatQi => 'Qi';

  @override
  String get chStatAtk => 'ATQ';

  @override
  String get chStatDef => 'DEF';

  @override
  String get chStatSpd => 'VEL';

  @override
  String get chStatCrit => 'Crít.';

  @override
  String get chStatDodge => 'Esquiva';

  @override
  String get chStatCritDmg => 'Daño crít.';

  @override
  String get chElementWord => 'Elemento';

  @override
  String chBeatsElement(String element) {
    return 'Vence a $element';
  }

  @override
  String get chMultQi => 'Ritmo de Qi';

  @override
  String get chMultTemper => 'Temple';

  @override
  String get chMultDamage => 'Daño';

  @override
  String get chMultStones => 'Piedras Espirituales';

  @override
  String get chMultLife => 'Oficios';

  @override
  String chSrcMethod(String pct) {
    return 'Método +$pct';
  }

  @override
  String chSrcSchool(String pct) {
    return 'Escuela +$pct';
  }

  @override
  String chSrcSchoolPartial(String n, String of, String element) {
    return 'Escuela: $n de $of $element';
  }

  @override
  String chSrcTitle(String pct) {
    return 'Título +$pct';
  }

  @override
  String chSrcInjury(String mult) {
    return 'Heridas $mult';
  }

  @override
  String chSrcRebirth(String mult) {
    return 'Renacimiento $mult';
  }

  @override
  String get chSrcNone => 'Sin bono';

  @override
  String get chSrcNoPendantStones => 'Colgante sin atributo de Piedras';

  @override
  String get chSrcNoPendantLife => 'Colgante sin atributo de oficios';

  @override
  String get chNoInjuries => 'Sin heridas · multiplicadores al máximo';

  @override
  String chInjuriesLine(String n) {
    return 'Heridas ×$n · las filas debilitadas se ven en rojo';
  }

  @override
  String chComprehensionLabel(String n) {
    return 'Comprensión $n';
  }

  @override
  String chFragmentsLabel(String n, String per) {
    return 'Fragmentos de Manual $n de $per: $per forman un manual';
  }

  @override
  String chFragmentsNeed(String per) {
    return 'Requiere $per Fragmentos de Manual';
  }

  @override
  String chManualCombined(String name) {
    return 'Nuevo manual: $name';
  }

  @override
  String get chMethodCaps => 'Método de cultivo';

  @override
  String chMethodCardLabel(
    String name,
    String element,
    String tier,
    String level,
  ) {
    return 'Método de cultivo: $name, $element, T$tier, nivel de Comprensión $level. Cambiar método';
  }

  @override
  String chQiBonusChip(String pct) {
    return '+$pct Qi';
  }

  @override
  String chLevelShort(String level) {
    return 'Nv. $level';
  }

  @override
  String chToNextLevel(String have, String need, String next) {
    return '$have/$need para Nv. $next';
  }

  @override
  String get chMaxLevel => 'Nivel máximo';

  @override
  String chMethodSlot2(String at) {
    return 'Hueco 2 · $at';
  }

  @override
  String get chArtSlotsLabel =>
      'Huecos de artes de combate, se lanzan en este orden';

  @override
  String chArtSlotLabel(
    String n,
    String name,
    String element,
    String level,
    String cost,
    String cd,
  ) {
    return 'Hueco $n: $name, $element, nivel $level, $cost Qi, $cd segundos de enfriamiento. Mantén pulsado para cambiar su modo';
  }

  @override
  String chArtSlotEmpty(String n) {
    return 'Hueco $n: vacío. Elige un arte y toca aquí';
  }

  @override
  String chArtSlotLocked(String n, String at) {
    return 'El hueco $n se abre en $at';
  }

  @override
  String chSlotN(String n) {
    return 'Hueco $n';
  }

  @override
  String get chSlotEmptyHint => 'Toca para llenar';

  @override
  String chReachAt(String at) {
    return 'Alcanza $at';
  }

  @override
  String chSecondsShort(String s) {
    return '$s s';
  }

  @override
  String get chModeBoss => 'Guardar para jefe';

  @override
  String get chModeOff => 'Desactivado';

  @override
  String chSchoolOf(String element) {
    return 'Escuela de $element';
  }

  @override
  String chNOfM(String n, String m) {
    return '$n de $m';
  }

  @override
  String chSchoolEquipOnly(String element) {
    return ': equipa solo artes de $element para';
  }

  @override
  String chSchoolBonusText(String pct) {
    return '+$pct de daño y Qi';
  }

  @override
  String get chSchoolNone =>
      'Equipa un método elemental para iniciar una escuela';

  @override
  String chShowElement(String element) {
    return 'Mostrar $element';
  }

  @override
  String get chShowAll => 'Mostrar todo';

  @override
  String get chTabArts => 'Artes';

  @override
  String get chTabMethods => 'Métodos';

  @override
  String chLearnedOf(String n, String total) {
    return '$n de $total aprendidas';
  }

  @override
  String get chLibraryLabel => 'Biblioteca de manuales';

  @override
  String get chEquippedShort => 'E';

  @override
  String chTileLabel(String name, String level) {
    return '$name, Nv. $level';
  }

  @override
  String chTileLocked(String name, String source) {
    return '$name, bloqueado: $source';
  }

  @override
  String chSelectedLabel(String name) {
    return 'Elegido: $name';
  }

  @override
  String chLevelCd(String level, String pct) {
    return 'Nv. $level · −$pct enfr.';
  }

  @override
  String chQiCostChip(String pct, String qi) {
    return '$pct · $qi Qi';
  }

  @override
  String chCooldownChip(String s) {
    return 'Enfr. $s s';
  }

  @override
  String chLevelCost(String level, String comp) {
    return 'Nv. $level · $comp';
  }

  @override
  String chLevelUpLabel(String level, String comp, String stones) {
    return 'Subir a nivel $level por $comp de Comprensión y $stones Piedras Espirituales';
  }

  @override
  String chNeedComprehension(String n) {
    return 'Faltan $n de Comprensión';
  }

  @override
  String chNeedStones(String n) {
    return 'Faltan $n Piedras Espirituales';
  }

  @override
  String chNeedJade(String n) {
    return 'Faltan $n Jade';
  }

  @override
  String get chMethodEquipped => 'Equipado';

  @override
  String get chEquipMethod => 'Equipar';

  @override
  String chBagSlotsLabel(String used, String cap) {
    return 'Bolsa $used de $cap huecos. Toca para comprar más huecos';
  }

  @override
  String chSlotsOf(String cap) {
    return '$cap huecos';
  }

  @override
  String chSortLabel(String by) {
    return 'Ordenar: $by';
  }

  @override
  String chSortedBy(String by) {
    return 'Ordenado por $by';
  }

  @override
  String get chSortNewest => 'más nuevo';

  @override
  String get chSortRarity => 'rareza';

  @override
  String get chSortSlot => 'ranura';

  @override
  String get chTabGear => 'Equipo';

  @override
  String get chTabMaterials => 'Materiales';

  @override
  String get chTabPills => 'Píldoras';

  @override
  String get chTabEggs => 'Huevos';

  @override
  String chGridLabel(String n) {
    return '$n objetos';
  }

  @override
  String chEggsEmpty(String at) {
    return 'Aún no hay huevos. Los huevos de bestia espiritual eclosionan con Mascotas desde $at.';
  }

  @override
  String get chBagEmpty => 'Vacía. El equipo y los materiales caen en Combate.';

  @override
  String get chEmptySlot => 'Hueco vacío';

  @override
  String chCellLabel(String name, String enh, String equipped, String locked) {
    return '$name$enh$equipped$locked';
  }

  @override
  String get chEquippedWord => ', equipado';

  @override
  String get chLockedWord => 'Fijado';

  @override
  String get chAutoSalvage => 'Desguace auto.';

  @override
  String chAutoSalvageLabel(String state) {
    return 'Reglas de desguace automático, $state. Toca para cambiar';
  }

  @override
  String chAutoSalvageRule(String rarity, String tiers) {
    return '$rarity o inferior · $tiers · conserva piezas de set y objetos fijados';
  }

  @override
  String chAutoSalvageLockedLine(String left, String done, String need) {
    return 'Desguaza $left más a mano para desbloquear ($done/$need)';
  }

  @override
  String get chTiersAll => 'todos los niveles';

  @override
  String get chTiersNone => 'bajo tu nivel';

  @override
  String get chOn => 'Sí';

  @override
  String get chOff => 'No';

  @override
  String get chVsEquipped => 'vs. equipado';

  @override
  String get chEquippedNote => 'equipado';

  @override
  String get chDetails => 'Detalles';

  @override
  String get chMaterialHint => 'Se usa para crear, mejorar y avanzar.';

  @override
  String get chUseItem => 'Usar';

  @override
  String get chCannotUseNow => 'Nada que restaurar';

  @override
  String get chBagExpandTitle => 'Ampliar la bolsa';

  @override
  String chBagExpandBody(String n, String cap) {
    return '+$n huecos de equipo ($cap en total).';
  }

  @override
  String get chBagFullyExpanded =>
      'Tu bolsa está ampliada al máximo. Crece 10 con cada reino mayor.';

  @override
  String chBagExpandAction(String n) {
    return '+$n huecos';
  }

  @override
  String chBagExpandBuy(String price) {
    return 'Comprar 10 huecos de bolsa por $price Jade';
  }

  @override
  String chPavilionLocked(String at) {
    return 'El Pabellón de Espadas se abre en $at.';
  }

  @override
  String get chPavilionInfo =>
      'Las Espadas Gemelas, las Espadas Voladoras y las hojas legendarias no se compran: derrota jefes y supera mazmorras para encontrarlas. El surtido cambia cada 6 h.';

  @override
  String get chNoSwordEquipped => 'Sin espada equipada';

  @override
  String get chPricesOnly => 'Las diferencias se comparan con la mano vacía';

  @override
  String chEquippedSword(String name) {
    return 'Equipada · $name';
  }

  @override
  String chBaselineLine(String rarity, String mult) {
    return '$rarity · $mult Daño · las diferencias se comparan con ella';
  }

  @override
  String get chAlwaysInStock => 'Siempre disponible';

  @override
  String get chRotatingStock => 'Surtido rotativo';

  @override
  String chRotatingLocked(String at) {
    return 'El surtido rotativo se abre en $at.';
  }

  @override
  String get chNewStockIn => 'Nuevo surtido en';

  @override
  String chHoursMinutes(String h, String m) {
    return '${h}h ${m}m';
  }

  @override
  String chRefreshPrice(String jade) {
    return 'Renovar · $jade';
  }

  @override
  String chRefreshesLeft(String left, String per) {
    return '$left/$per hoy';
  }

  @override
  String chRefreshLabel(String jade, String left, String per) {
    return 'Renovar ahora por $jade Jade, quedan $left de $per hoy';
  }

  @override
  String get chRefreshNoneLeft => 'No quedan renovaciones hoy';

  @override
  String chDamageMult(String mult) {
    return '$mult Daño';
  }

  @override
  String chTraitLine(String type, String trait) {
    return '$type: $trait';
  }

  @override
  String chShortLine(String short, String where) {
    return 'Faltan $short · $where ›';
  }

  @override
  String chFarmAt(String where) {
    return 'Consíguelas en $where';
  }

  @override
  String get chBossWord => 'Jefe';

  @override
  String get chCompare => 'Comparar';

  @override
  String chCompareWith(String name) {
    return 'Comparar $name con tu espada';
  }

  @override
  String get chSoldOut => 'Vendida';

  @override
  String chBuyFor(String price) {
    return 'Comprar por $price Piedras Espirituales';
  }

  @override
  String chStonesShort(String short) {
    return 'Faltan $short Piedras Espirituales';
  }

  @override
  String get chBagFullBuy => 'Tu bolsa está llena';

  @override
  String chBoughtItem(String name) {
    return 'Compraste $name';
  }

  @override
  String get chSwitchSwordType => 'Cambiar tipo de espada';

  @override
  String chStatShort(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'hp': 'PV',
      'hpPct': 'PV',
      'temperMult': 'Temp',
      'temperPct': 'Temp',
      'qiMult': 'Qi',
      'maxQiPct': 'Qi máx',
      'def': 'DEF',
      'defPct': 'DEF',
      'atk': 'ATQ',
      'atkPct': 'ATQ',
      'spd': 'VEL',
      'crit': 'Crít',
      'critPct': 'Crít',
      'critDmg': 'D. crít',
      'critDmgPct': 'D. crít',
      'dodge': 'Esq',
      'dodgePct': 'Esq',
      'dmg': 'Daño',
      'dmgMult': 'Daño',
      'stonesMult': 'Piedras',
      'healPct': 'Cura',
      'btChance': 'Av',
      'lifeMult': 'Oficio',
      'dropRarity': 'Botín',
      'artCostPct': 'Qi arte',
      'injuryPct': 'Herida',
      'piercePct': 'Perfor',
      'elemPct': 'Elem',
      'other': 'Atrib',
    });
    return '$_temp0';
  }

  @override
  String get chLockedSuffix => ', fijado';

  @override
  String get bvLoot => 'Botín';

  @override
  String bvKills(String n, String zone) {
    return '$n bajas · Zona $zone';
  }

  @override
  String bvKillsDungeon(String n) {
    return '$n bajas';
  }

  @override
  String get bvPerMin => '/min';

  @override
  String get bvPerHour => '/h';

  @override
  String get bvRetreat => 'Retirada';

  @override
  String bvKpmLabel(String v) {
    return '$v bajas por minuto en esta zona';
  }

  @override
  String bvSphLabel(String v) {
    return '$v Piedras Espirituales por hora';
  }

  @override
  String bvDphLabel(String v) {
    return '$v objetos por hora';
  }

  @override
  String bvRetreatLabel(String eta) {
    return 'Retirada en $eta: tiempo estimado hasta tu punto de retirada';
  }

  @override
  String bvTimeLeftLabel(String t) {
    return 'Quedan $t en esta incursión';
  }

  @override
  String get bvSettingsLabel =>
      'Ajustes de combate: punto de retirada, punto de reanudación, Qi mínimo';

  @override
  String bvMapPillLabel(String map) {
    return '$map: abrir el mapa de la etapa';
  }

  @override
  String bvRailZone(String zone, String name, String wins, String max) {
    return 'Zona $zone $name, $wins de $max victorias';
  }

  @override
  String bvRailCleared(String list) {
    return 'Zona $list superada';
  }

  @override
  String get bvBossLocked => 'jefe bloqueado';

  @override
  String get bvBossOpen => 'jefe disponible';

  @override
  String get bvBossBeaten => 'jefe derrotado';

  @override
  String get bvBossAwaits => 'El jefe aguarda';

  @override
  String bvMapCleared(String map) {
    return '$map superado';
  }

  @override
  String bvWaveOf(String wave, String max) {
    return 'Oleada $wave/$max';
  }

  @override
  String get bvWaveBoss => 'Oleada del jefe';

  @override
  String get bvBossTag => 'JEFE';

  @override
  String get bvChallenge => 'Desafiar';

  @override
  String get bvFighting => 'Luchando';

  @override
  String bvBossBtnLocked(String boss) {
    return '$boss: supera antes la Zona 3';
  }

  @override
  String bvBossBtnReady(String boss) {
    return 'Desafiar a $boss';
  }

  @override
  String bvBossBtnFighting(String boss) {
    return 'Luchando contra $boss';
  }

  @override
  String bvBossBtnCooling(String boss, String time) {
    return '$boss vuelve en $time';
  }

  @override
  String bvArtReady(String name, String cost) {
    return '$name, listo, cuesta $cost del Qi máx.';
  }

  @override
  String bvArtCooling(String name, String secs, String cost) {
    return '$name, en enfriamiento, $secs s, cuesta $cost del Qi máx.';
  }

  @override
  String bvArtNoQi(String name, String cost) {
    return '$name, Qi insuficiente, cuesta $cost del Qi máx.';
  }

  @override
  String bvArtSlotLocked(String slot, String realm) {
    return 'Hueco de arte de combate $slot, se desbloquea en $realm';
  }

  @override
  String get bvArtEmpty => 'Vacío';

  @override
  String bvArtEmptyLabel(String slot) {
    return 'Hueco de arte de combate $slot, vacío';
  }

  @override
  String get bvMiss => 'Fallo';

  @override
  String get bvDodge => 'Esquiva';

  @override
  String get bvSubmerges => 'Se sumerge…';

  @override
  String get bvEmerges => 'Emerge · ¡Congelación!';

  @override
  String get bvPhase2 => 'Fase 2';

  @override
  String get bvShieldBroken => '¡Escudo roto!';

  @override
  String get bvInterrupted => '¡Interrumpido!';

  @override
  String get bvEnraged => '¡Enfurecido!';

  @override
  String bvBossSkill(String skill, String status) {
    return '$skill · $status';
  }

  @override
  String bvChannel(String skill) {
    return '$skill…';
  }

  @override
  String get bvAbsoluteZero => 'Cero Absoluto';

  @override
  String bvChannelLeft(String skill, String secs) {
    return '$skill ${secs}s';
  }

  @override
  String get bvAdds => 'Esbirros';

  @override
  String bvWave(String wave) {
    return 'Oleada $wave';
  }

  @override
  String get bvElite => '¡Élite!';

  @override
  String get bvMiniBoss => '¡Subjefe!';

  @override
  String get bvDungeonBoss => '¡Jefe!';

  @override
  String get bvStSlow => 'Lentitud';

  @override
  String get bvStStun => 'Aturdir';

  @override
  String get bvStFreeze => 'Congelar';

  @override
  String get bvStArmorBreak => 'Rotura de armadura';

  @override
  String get bvStPoison => 'Veneno';

  @override
  String get bvStBurn => 'Quemadura';

  @override
  String get bvStBleed => 'Sangrado';

  @override
  String get bvStShield => 'Escudo';

  @override
  String get bvStGuard => 'Guardia';

  @override
  String get bvStRoot => 'Raíz';

  @override
  String get bvStEnrage => 'Furia';

  @override
  String get bvStRooted => 'Enraizado';

  @override
  String get bvStFrozen => 'Congelado';

  @override
  String get bvStStunned => 'Aturdido';

  @override
  String get bvSettingsTitle => 'Ajustes de combate';

  @override
  String bvSettingsSub(String map) {
    return '$map · se aplica a todos los mapas';
  }

  @override
  String get bvClose => 'Cerrar';

  @override
  String get bvRetreatPoint => 'Punto de retirada';

  @override
  String get bvRetreatHint =>
      'Punto de retirada: el % de PV en el que tu cultivador deja de luchar para no morir.';

  @override
  String get bvResumePoint => 'Punto de reanudación';

  @override
  String get bvResumeHint =>
      'Punto de reanudación: con una Rutina, tu cultivador Entrena hasta estos PV antes de volver a luchar.';

  @override
  String get bvQiFloor => 'Qi mínimo';

  @override
  String get bvQiFloorHint =>
      'Las artes de combate se detienen por debajo de este Qi. Ponlo al 100% para no gastar nunca Qi en combate.';

  @override
  String get bvHealPill => 'Píldora Curativa automática';

  @override
  String get bvLabyrinthPaths => 'Caminos del laberinto';

  @override
  String get bvPathsAuto => 'Elección automática';

  @override
  String get bvPathsChoose => 'Elegir yo';

  @override
  String bvHealPillRestores(String pct) {
    return 'Restaura el $pct% de los PV máx.';
  }

  @override
  String bvInPouch(String n) {
    return '$n en tu bolsita';
  }

  @override
  String get bvRefillAlchemy => 'repón en el horno de Alquimia.';

  @override
  String bvPctHp(String pct) {
    return '$pct PV';
  }

  @override
  String bvPctQi(String pct) {
    return '$pct Qi';
  }

  @override
  String bvBelowHp(String pct) {
    return 'bajo $pct PV';
  }

  @override
  String get bvHealerNone => 'Mascota sanadora: ninguna aún';

  @override
  String get bvHealerHint =>
      'Las mascotas se desbloquean en Alma Naciente 1. Una mascota sanadora muestra aquí «La mascota cura ~X PV/min» y retrasa tu retirada.';

  @override
  String bvSettingsEstimate(String eta, String kpm) {
    return 'Retirada en $eta · $kpm bajas/min con estos ajustes';
  }

  @override
  String get mpBack => 'Atrás';

  @override
  String get mpPlane => 'Plano';

  @override
  String get mpMortalPlane => 'Plano Mortal';

  @override
  String get mpImmortal => 'Inmortal';

  @override
  String get mpImmortalLocked => 'Plano Inmortal, bloqueado';

  @override
  String mpMoreRegions(String n) {
    return '$n regiones más allá de las nubes';
  }

  @override
  String mpYouAreHere(String band) {
    return '$band · estás aquí';
  }

  @override
  String mpReach(String realm) {
    return 'Alcanza $realm';
  }

  @override
  String mpRegionHere(String name, String realm) {
    return '$name, $realm, estás aquí';
  }

  @override
  String mpRegionCleared(String name, String realm) {
    return '$name, $realm, superada';
  }

  @override
  String mpRegionOpen(String name, String realm) {
    return '$name, $realm';
  }

  @override
  String mpRegionLocked(String name, String realm, String reach) {
    return '$name, $realm, bloqueada: $reach';
  }

  @override
  String get mpBackToPlane => 'Volver al Plano Mortal';

  @override
  String get mpAbout => 'Sobre esta región';

  @override
  String get mpShow => 'Mostrar';

  @override
  String get mpFilterAll => 'Todo';

  @override
  String get mpFilterBattle => 'Combate';

  @override
  String get mpFilterMeditate => 'Meditar';

  @override
  String get mpFilterTrain => 'Entrenar';

  @override
  String mpMapsCount(String n) {
    return '$n mapas';
  }

  @override
  String get mpCave => 'Cueva';

  @override
  String get mpTomb => 'Tumba';

  @override
  String get mpValley => 'Valle';

  @override
  String get mpGarden => 'Jardín';

  @override
  String get mpLabyrinth => 'Laberinto';

  @override
  String get mpTower => 'Torre';

  @override
  String mpSitesHere(String n) {
    return 'Lugares de meditación · $n aquí';
  }

  @override
  String mpGroundsHere(String n) {
    return 'Campos de entrenamiento · $n aquí';
  }

  @override
  String mpBest(String name, String mult, String region) {
    return 'Tu mejor: $name $mult · $region';
  }

  @override
  String mpBestNoRegion(String name, String mult) {
    return 'Tu mejor: $name $mult';
  }

  @override
  String mpBestSiteLabel(String name, String mult, String region) {
    return 'Tu mejor Lugar de Meditación: $name, $mult, en $region';
  }

  @override
  String mpBestGroundLabel(String name, String mult, String region) {
    return 'Tu mejor Campo de Entrenamiento: $name, $mult, en $region';
  }

  @override
  String mpZoneProgress(String zone, String wins, String max) {
    return 'Zona $zone · $wins/$max';
  }

  @override
  String get mpBossDefeated => 'Jefe derrotado';

  @override
  String mpDungeonEntries(String n, String max) {
    return 'Mazmorra · $n/$max entradas';
  }

  @override
  String mpTowerFloor(String n) {
    return 'Piso $n';
  }

  @override
  String get mpComingSoon => 'Próximamente';

  @override
  String mpComingSoonLabel(String name) {
    return '$name, próximamente';
  }

  @override
  String mpIsland(String name, String elem, String range, String zone) {
    return '$name, $elem, $range, zona $zone';
  }

  @override
  String mpIslandLocked(String name, String elem, String range, String lock) {
    return '$name, $elem, $range, bloqueado: $lock';
  }

  @override
  String mpDungeonLabel(String name, String n, String max) {
    return '$name, mazmorra, $n de $max entradas hoy';
  }

  @override
  String get mpSite => 'Lugar de Meditación';

  @override
  String get mpGround => 'Campo de Entrenamiento';

  @override
  String mpSiteKind(String elem) {
    return 'Lugar de Meditación · $elem';
  }

  @override
  String mpGroundPin(String name, String kind, String mult) {
    return '$name, $kind $mult';
  }

  @override
  String mpGroundPinSealed(String name, String kind, String mult, String lock) {
    return '$name, $kind $mult, sellado: $lock';
  }

  @override
  String mpRequires(String realm) {
    return 'Requiere $realm';
  }

  @override
  String mpZoneLine(String zone, String name, String wins, String max) {
    return 'Zona $zone · $name · $wins/$max victorias';
  }

  @override
  String get mpBoss => 'Jefe';

  @override
  String get mpDefeatUnlocks => 'Derrotarlo desbloquea';

  @override
  String get mpAnd => 'y';

  @override
  String get mpUnlocked => 'Siguiente tierra y lugar desbloqueados';

  @override
  String get mpEnter => 'Entrar';

  @override
  String mpEnterLabel(String map) {
    return 'Entrar en $map';
  }

  @override
  String mpKpm(String kpm) {
    return '~$kpm bajas/min';
  }

  @override
  String mpPreviewLabel(String map) {
    return 'Vista previa de $map';
  }

  @override
  String mpSealedDefeat(String boss, String map) {
    return 'Sellado · derrota a $boss en $map';
  }

  @override
  String get mpUnlockedBy => 'Se desbloquea con';

  @override
  String get mpMinRealm => 'Reino mín.';

  @override
  String get mpUpkeep => 'Mantenimiento';

  @override
  String mpYou(String realm) {
    return '· tú $realm';
  }

  @override
  String get mpFree => 'Gratis';

  @override
  String mpUpkeepPerHour(String stones) {
    return '$stones piedras/h';
  }

  @override
  String get mpBase => 'Base';

  @override
  String mpElemMatch(String elem) {
    return 'Afinidad $elem';
  }

  @override
  String get mpFocus => 'Enfoque';

  @override
  String get mpEffective => 'Efectivo';

  @override
  String mpOverBest(String name, String mult) {
    return 'sobre tu mejor, $name ($mult)';
  }

  @override
  String mpUnderBest(String name, String mult) {
    return 'bajo tu mejor, $name ($mult)';
  }

  @override
  String get mpYourBestSite => 'Tu mejor Lugar de Meditación';

  @override
  String get mpYourBestGround => 'Tu mejor Campo de Entrenamiento';

  @override
  String get mpMeditateHere => 'Meditar aquí';

  @override
  String get mpTrainHere => 'Entrenar aquí';

  @override
  String get mpMeditatingHere => 'Meditando aquí';

  @override
  String get mpTrainingHere => 'Entrenando aquí';

  @override
  String mpGoTo(String map) {
    return 'Ir a $map';
  }

  @override
  String mpBackTo(String region) {
    return 'Volver a $region';
  }

  @override
  String mpLiesBeyond(String map) {
    return '$map está más allá';
  }

  @override
  String get mpCleared => 'superado';

  @override
  String get mpLocked => 'bloqueado';

  @override
  String get mpSealed => 'sellado';

  @override
  String get mpClearZone3 => 'Supera la Zona 3 para desafiar';

  @override
  String get mpChallenge => 'Listo para desafiar';

  @override
  String get mpBossReady => 'Jefe listo';

  @override
  String mpRespawnsIn(String time) {
    return 'Reaparece en $time';
  }

  @override
  String mpLairLocked(String boss) {
    return 'Guarida del jefe: $boss, bloqueada, supera la Zona 3 para desafiar';
  }

  @override
  String mpLairOpen(String boss, String state) {
    return 'Guarida del jefe: $boss, $state';
  }

  @override
  String mpSealedUntil(String boss) {
    return 'sellado hasta que caiga $boss';
  }

  @override
  String mpMoreWins(String n) {
    return '$n victorias más para abrir';
  }

  @override
  String mpZoneHere(String zone, String name, String wins, String max) {
    return 'Zona $zone, $name, estás aquí, $wins de $max victorias';
  }

  @override
  String mpZoneCleared(String zone, String name) {
    return 'Zona $zone, $name, superada';
  }

  @override
  String mpZoneLocked(String zone, String name, String n, String prev) {
    return 'Zona $zone, $name, se abre tras $n victorias más en la Zona $prev';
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
    return '$wins/$max victorias';
  }

  @override
  String mpGearTier(String tier) {
    return 'Equipo T$tier';
  }

  @override
  String get mpKillsPerMin => 'bajas/min';

  @override
  String get mpStonesPerHour => 'piedras/h';

  @override
  String get mpDropsPerHour => 'objetos/h';

  @override
  String get mpBattleHere => 'Combatir aquí';

  @override
  String mpBattleHereLabel(String zone) {
    return 'Combatir aquí, Zona $zone';
  }

  @override
  String get mpAddRoutine => '+ Rutina';

  @override
  String mpAddRoutineLabel(String zone) {
    return 'Añadir la Zona $zone a una Rutina';
  }

  @override
  String mpBossDefeatedName(String boss) {
    return '$boss derrotado';
  }

  @override
  String get mpGroundUnlocked => 'Lugar desbloqueado';

  @override
  String mpMapComplete(String map) {
    return '$map completado';
  }

  @override
  String get mpUnlockedBang => '¡Desbloqueado!';

  @override
  String get mpNewLand => 'Nueva tierra revelada';

  @override
  String mpNewLandLabel(String name) {
    return 'Nueva tierra revelada: $name';
  }

  @override
  String mpNewLandLine(String range, String elem, String boss) {
    return '$range · $elem · Jefe: $boss';
  }

  @override
  String get mpFirstClearReward => 'Recompensa de primera victoria';

  @override
  String mpSignatureDrop(String pct) {
    return 'Botín característico · $pct%';
  }

  @override
  String get mpTravelThere => 'Viajar allí';

  @override
  String get mpKeepFarming => 'Seguir combatiendo';

  @override
  String get dnTitle => 'Mazmorras';

  @override
  String get dnBack => 'Atrás';

  @override
  String dnRegionLine(String region, String n) {
    return '$region · Región $n';
  }

  @override
  String get dnThisWeek => 'esta semana';

  @override
  String dnSurgeMonsters(String elem) {
    return 'Monstruos de $elem';
  }

  @override
  String dnPlusAtk(String pct) {
    return '+$pct% ATQ';
  }

  @override
  String get dnSweepsToo => '(también barridos)';

  @override
  String dnAds(String n, String max) {
    return 'anuncios $n/$max';
  }

  @override
  String dnJadeEntry(String jade, String n, String max) {
    return '+1 entrada $jade · $n/$max';
  }

  @override
  String dnBoss(String name) {
    return 'Jefe · $name';
  }

  @override
  String dnD1Desc(String waves, String mins, String elite) {
    return '$waves oleadas + jefe · $mins min · élite en la oleada $elite';
  }

  @override
  String get dnD2Desc =>
      'La intención de espada perdura · copia tu mejor arte una vez';

  @override
  String get dnD3Loot => 'Huevos de Bestia Espiritual · Núcleos de Bestia';

  @override
  String dnSurgeChip(String pct) {
    return 'Oleada +$pct% ATQ';
  }

  @override
  String get dnComingSoon => 'Se abre en una próxima actualización';

  @override
  String get dnCondTomb => 'Tumba nivel II superada';

  @override
  String dnCondCave(String tier) {
    return 'Cueva nivel $tier superada';
  }

  @override
  String dnFlyingChance(String pct) {
    return 'Espada Voladora $pct%';
  }

  @override
  String get dnD3Desc => 'Llama crías cada 15 s · furia por cría';

  @override
  String get dnTechniqueManual => 'Manual de técnica';

  @override
  String dnCondReach(String realm) {
    return 'Alcanza $realm';
  }

  @override
  String dnCondValley(String tier) {
    return 'Valle nivel $tier superado';
  }

  @override
  String dnCondGarden(String tier) {
    return 'Jardín nivel $tier superado';
  }

  @override
  String get dnD4Loot => 'Loto del Alma · Ginseng de Sangre · Semillas';

  @override
  String get dnD5Loot => 'Piedras de Patrón del Dao · Piedra del Vacío';

  @override
  String get dnD4Desc => 'Se cura mientras hay flores · esporas en fase 2';

  @override
  String get dnD5Desc => 'Caminos tras las oleadas 3 y 6 · la Tejedora salta';

  @override
  String get dnForkTitle => 'El camino se bifurca';

  @override
  String dnForkAuto(String secs) {
    return 'Auto en $secs s';
  }

  @override
  String get dnPathTreasure => 'Tesoro';

  @override
  String dnPathTreasureSub(String pct) {
    return '+$pct% botín · oleada más dura';
  }

  @override
  String get dnPathRest => 'Descanso';

  @override
  String dnPathRestSub(String pct) {
    return '+$pct% PV y Qi';
  }

  @override
  String get dnPathShortcut => 'Atajo';

  @override
  String dnPathShortcutSub(String pct) {
    return 'Salta una oleada · −$pct% botín';
  }

  @override
  String dnEggChance(String pct) {
    return 'huevo $pct%';
  }

  @override
  String get dnLoot => 'Botín';

  @override
  String dnLootAt(String tier) {
    return 'Botín en el nivel $tier';
  }

  @override
  String dnLootMult(String mult) {
    return '×$mult botín';
  }

  @override
  String get dnFirstClear => 'primera victoria';

  @override
  String dnTierFirst(String tier) {
    return 'Nivel $tier primera vez';
  }

  @override
  String get dnTierGroup => 'Nivel de dificultad';

  @override
  String dnTierDone(String tier, String stars) {
    return 'Nivel $tier, superado, $stars estrellas';
  }

  @override
  String dnTierSelectedDone(String tier, String stars) {
    return 'Nivel $tier, elegido, superado con $stars estrellas';
  }

  @override
  String dnTierSelected(String tier, String mult) {
    return 'Nivel $tier, elegido, aún sin superar, $mult';
  }

  @override
  String dnTierOpen(String tier) {
    return 'Nivel $tier';
  }

  @override
  String dnTierLocked(String tier, String req) {
    return 'Nivel $tier, se desbloquea en $req';
  }

  @override
  String dnEntriesLeft(String n, String max) {
    return 'Quedan $n de $max entradas';
  }

  @override
  String get dnAdEntry => 'Ver un anuncio para +1 entrada';

  @override
  String get dnSweep => 'Barrer';

  @override
  String dnSweepOnce(String tier) {
    return 'Barrer el nivel $tier una vez, recompensas completas al instante';
  }

  @override
  String dnSweepHighest(String tier) {
    return 'Barrer el nivel $tier, tu nivel superado más alto';
  }

  @override
  String get dnEnter => 'Entrar';

  @override
  String dnTier(String tier) {
    return 'Nivel $tier';
  }

  @override
  String dnEnterTier(String tier) {
    return 'Entrar al nivel $tier';
  }

  @override
  String dnCardLabel(String name, String realm, String n, String max) {
    return '$name, $realm, $n de $max entradas';
  }

  @override
  String dnLockedLabel(String name, String conditions) {
    return '$name, bloqueada, $conditions';
  }

  @override
  String get dnPoolsLabel => 'Las incursiones usan tus reservas actuales';

  @override
  String get dnHp => 'PV';

  @override
  String get dnQi => 'Qi';

  @override
  String get dnTrainFirst => 'Entrena primero';

  @override
  String get dnMeditateFirst => 'Medita primero';

  @override
  String dnResetLine(String time) {
    return 'Entradas se reinician $time · Fin de semana del Reino Secreto sáb–dom: +1 entrada gratis cada día';
  }

  @override
  String get dnCleared => 'Mazmorra superada';

  @override
  String get dnRunEnded => 'Incursión terminada';

  @override
  String get dnBackToDungeons => 'Volver a Mazmorras';

  @override
  String dnRunTimeLabel(String time) {
    return 'Tiempo de incursión $time';
  }

  @override
  String dnStarsLabel(String n) {
    return '$n estrellas';
  }

  @override
  String get dnWaves => 'Oleadas';

  @override
  String get dnUnder90 => 'Menos de 90 s';

  @override
  String get dnOverHalf => 'Más del 50% restante';

  @override
  String dnWavesBoss(String n) {
    return '$n + jefe';
  }

  @override
  String dnWavesOf(String n, String max) {
    return '$n/$max';
  }

  @override
  String dnApplied(String bonus) {
    return '$bonus aplicado';
  }

  @override
  String get dnSpiritStones => 'Piedras Espirituales';

  @override
  String get dnJadeFirstClear => 'Jade · primera victoria';

  @override
  String dnFirstClearTier(String tier) {
    return 'Primera victoria · nivel $tier';
  }

  @override
  String dnFirstClearLabel(String tier) {
    return 'Bono de primera victoria del nivel $tier';
  }

  @override
  String get dnGuaranteedRare =>
      'Objeto raro garantizado de la tabla exclusiva:';

  @override
  String get dnAfterRun => 'Tras la incursión';

  @override
  String get dnPoolsAfter => 'Tus reservas tras la incursión';

  @override
  String dnLeft(String n) {
    return 'quedan $n';
  }

  @override
  String get dnSweepNote => 'Barrer = recompensas completas, sin bono';

  @override
  String get dnAgain => 'Otra vez';

  @override
  String get dnAgainLabel => 'Repetir, 1 entrada';

  @override
  String get dnOneEntry => '1 entrada';

  @override
  String get injuriesTitle => 'Heridas';

  @override
  String injQiDeviation(String n) {
    return 'Desviación de Qi ×$n';
  }

  @override
  String injQiDeviationEffect(String mult, String pct) {
    return 'Ritmo de Qi ×$mult · ATQ −$pct%';
  }

  @override
  String injInternal(String n) {
    return 'Herida Interna ×$n';
  }

  @override
  String injInternalEffect(String mult, String pct) {
    return 'Temple ×$mult · DEF −$pct%';
  }

  @override
  String injUseMending(String n) {
    return 'Usar Píldora Reparameridianos ($n)';
  }

  @override
  String get goalOpenMeridians => 'Abre tus\nmeridianos';

  @override
  String goalUnlockAt(String at, String name) {
    return 'Alcanza $at\npara desbloquear $name';
  }

  @override
  String boostFull(String max) {
    return 'Ya acumulado hasta $max';
  }

  @override
  String get cosTitle => 'Cosméticos';

  @override
  String get cosTabRobes => 'Túnicas';

  @override
  String get cosTabAuras => 'Auras';

  @override
  String get cosTabPets => 'Aspectos de mascota';

  @override
  String get cosMale => 'Hombre';

  @override
  String get cosFemale => 'Mujer';

  @override
  String cosBodySelected(String body) {
    return '$body, elegido';
  }

  @override
  String get cosWearing => 'En uso';

  @override
  String cosAuraOf(String realm) {
    return 'Aura de $realm';
  }

  @override
  String get cosRealmNote =>
      'Las túnicas cambian con cada reino; el tinte se mantiene.';

  @override
  String get cosPlace => '云海峰 · Pico del Mar de Nubes';

  @override
  String cosHeroLabel(String name, String dye) {
    return '$name con la túnica $dye';
  }

  @override
  String get cosDyes => 'Tintes de túnica';

  @override
  String cosDyesOwned(int n, int m) {
    return 'Tienes $n de $m · los tintes de Jade son tuyos en cada vida';
  }

  @override
  String get cosEquip => 'Equipar';

  @override
  String get cosEquipped => 'Equipado';

  @override
  String get cosAuras => 'Auras';

  @override
  String get cosAurasNote => 'El aura de tu reino siempre es gratis';

  @override
  String get cosSeeAll => 'Ver todo';

  @override
  String cosAwakened(String elem) {
    return '$elem despertado';
  }

  @override
  String get cosSets => 'Sets de túnica';

  @override
  String get cosSetsNote =>
      'Sobre la túnica del reino · los tintes no se aplican';

  @override
  String get cosTrails => 'Estelas de espada';

  @override
  String get cosTrailsNote => 'Tu tajo y tu Espada Voladora';

  @override
  String get cosFrames => 'Marcos';

  @override
  String get cosFramesNote => 'Marco de retrato + placa de nombre';

  @override
  String get cosNeverReturns => 'NUNCA VUELVE';

  @override
  String cosOwnedNow(String name) {
    return '$name es tuyo';
  }

  @override
  String get cosPetsLocked => 'Se abre en Alma Naciente 1';

  @override
  String cosSemWorn(String name) {
    return '$name; en uso';
  }

  @override
  String cosSemOwned(String name) {
    return '$name; en posesión';
  }

  @override
  String cosSemPrice(String name, int price) {
    return '$name; $price Jade';
  }

  @override
  String get evShort => 'Puerta de la Montaña';

  @override
  String evDayOf(int day, int days) {
    return 'Día $day de $days';
  }

  @override
  String evEnds(String left) {
    return 'Acaba $left';
  }

  @override
  String get evEndedShort => 'Terminado';

  @override
  String get evEnded => 'Evento terminado';

  @override
  String get evExSetName => 'Ceremonia de apertura';

  @override
  String get evExSetDesc => 'Set de túnica · H y M';

  @override
  String get evExFrameName => 'Marco del Fundador';

  @override
  String get evExFrameDesc => 'Marco de retrato + placa de nombre';

  @override
  String get evExAuraName => 'Alba de la Secta';

  @override
  String get evExAuraDesc => 'Aura · un amanecer a tu alrededor';

  @override
  String get evExTrailName => 'Fuegos de apertura';

  @override
  String get evExTrailDesc =>
      'Estela de espada · estallidos de fuegos artificiales';

  @override
  String evExLabel(String name, String desc) {
    return '$name, $desc, nunca vuelve';
  }

  @override
  String evShopCost(String n) {
    return '$n · tienda del evento';
  }

  @override
  String evWheelSure(String n) {
    return 'Rueda · seguro en el giro $n';
  }

  @override
  String evWheelSure2(String a, String b) {
    return 'Rueda · giro $a o $b';
  }

  @override
  String get evOwned => 'En posesión';

  @override
  String get evEarnTitle => 'Gana Faroles';

  @override
  String get evEarnNote => 'unos 300 al día';

  @override
  String evToday(int n) {
    return 'Hoy +$n';
  }

  @override
  String get evBattle => 'Combate';

  @override
  String evBattleLine(int n, int wins) {
    return '+$n · $wins victorias';
  }

  @override
  String get evDailies => 'Diarias';

  @override
  String evDailiesLine(int n, int done) {
    return '+$n · $done/5 hechas';
  }

  @override
  String get evOffline => 'Sin conexión';

  @override
  String evOfflineLine(int n, int h) {
    return '+$n · $h h';
  }

  @override
  String evSetIn(String have, String cost, int days) {
    return '$have / $cost · set de túnica en unos $days días';
  }

  @override
  String evSetReady(String have, String cost) {
    return '$have / $cost · set de túnica listo';
  }

  @override
  String get evShopTitle => 'Tienda del evento';

  @override
  String get evShopNote => 'se paga en Faroles · también Tienda → Eventos';

  @override
  String get evTileSet => 'Set de\ntúnica';

  @override
  String get evTileFrame => 'Marco del\nFundador';

  @override
  String get evTileToken => 'Ficha de\nla Rueda';

  @override
  String get evTileMats => 'Materiales\nde tu nivel';

  @override
  String get evTileStones => 'Piedras\nEspirituales';

  @override
  String evMore(String n) {
    return '$n más';
  }

  @override
  String get evOnce => 'una vez';

  @override
  String evPerDay(int n, int m) {
    return '$n/$m hoy';
  }

  @override
  String evTileLabel(String name, String cost, String lim) {
    return '$name, $cost Faroles, $lim';
  }

  @override
  String evWheelLabel(int tokens, int spins, int target) {
    return 'Rueda de la Fortuna: $tokens fichas gratis, giro $spins de $target';
  }

  @override
  String evWheelLine(int tokens, int spins, int target, String to) {
    return 'Fichas $tokens · giro $spins / $target $to';
  }

  @override
  String get evToTheAura => 'hasta el aura';

  @override
  String get evToTheOther => 'hasta el otro';

  @override
  String evEndRules(String left) {
    return '<g>Termina en $left.</g> Los Faroles sin usar se convierten en Piedras Espirituales; cada ficha de la rueda sin usar cuenta como 150 Faroles.';
  }

  @override
  String evTopUpRule(String days, String jade, String lanterns, String n) {
    return 'Solo los $days últimos días: $jade Jade → $lanterns Faroles, máx. $n al día.';
  }

  @override
  String evTopUpLabel(int jade, int lanterns) {
    return '$jade Jade por $lanterns Faroles';
  }

  @override
  String evTopUpLocked(String days) {
    return 'Recargas: últimos $days días';
  }

  @override
  String get evFooter =>
      'Los cuatro exclusivos son cosméticos. Nunca poder, nunca se vuelven a vender.';

  @override
  String get evShortLanterns => 'Faroles insuficientes';

  @override
  String get evSoldOut => 'Agotado';

  @override
  String get evLanterns => 'Faroles';

  @override
  String get evStones => 'Piedras Espirituales';

  @override
  String get evJade => 'Jade';

  @override
  String shBoostLive(String what, String left) {
    return '$what · quedan $left';
  }

  @override
  String shPer30m(String min) {
    return ' / $min m';
  }

  @override
  String get skNote =>
      'Paga con Jade en vez de ver el anuncio. Mismos límites diarios que el anuncio, compartidos.';

  @override
  String get skOffline => 'Cobro sin conexión ×2';

  @override
  String get skBt => '+10% prob. de avance';

  @override
  String get skDungeon => '+1 entrada a mazmorra';

  @override
  String get skQiSurge => 'Oleada de Qi · Qi ×2 durante 2 h';

  @override
  String get skSpeedup => '−30 min en una tarea de ayudante';

  @override
  String get skChest => 'Cofre diario';

  @override
  String skLeft(int n, int m) {
    return 'Quedan $n de $m hoy';
  }

  @override
  String skWhere(String where) {
    return 'Se ofrece $where';
  }

  @override
  String get skWhereOffline => 'en la pantalla de bienvenida';

  @override
  String get skWhereBt => 'en un avance';

  @override
  String get skWhereDungeon => 'en la pantalla de Mazmorras';

  @override
  String get whTitle => 'Rueda de la Fortuna';

  @override
  String get whEventLine => 'Evento Puerta de la Montaña';

  @override
  String get whTokens => 'FICHAS';

  @override
  String whWheelLabel(String list) {
    return 'Rueda de la Fortuna, 8 premios con sus probabilidades: $list';
  }

  @override
  String get whAura => 'Aura';

  @override
  String get whTrail => 'Estela';

  @override
  String whLanternsX(int n) {
    return 'Faroles ×$n';
  }

  @override
  String whStonesX(String n) {
    return 'Piedras ×$n';
  }

  @override
  String whMaterialsX(int n) {
    return 'Materiales ×$n';
  }

  @override
  String whJadeX(int n) {
    return 'Jade ×$n';
  }

  @override
  String get whSpin1 => 'Girar ×1';

  @override
  String get whSpin10 => 'Girar ×10';

  @override
  String whNTokens(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n fichas',
      one: '1 ficha',
    );
    return '$_temp0';
  }

  @override
  String whJadeCost(int n) {
    return '$n Jade';
  }

  @override
  String get whNoTokens => 'sin fichas';

  @override
  String whJadeLine(int per, int used, int cap) {
    return 'Sin fichas: $per Jade por giro · giros con Jade hoy $used / $cap';
  }

  @override
  String get whRegionLine => 'Solo fichas gratis en tu región';

  @override
  String get whRegionNoJade =>
      'Sin giros con Jade en tu región: solo fichas gratis';

  @override
  String whCapped(String n) {
    return '$n giros con Jade hoy: vuelve mañana';
  }

  @override
  String get whMilestones => 'Hitos';

  @override
  String get whMilestonesNote => 'cada giro cuenta, gratis o con Jade';

  @override
  String whSpinOf(int n, int m) {
    return 'Giro $n / $m';
  }

  @override
  String whM10(String n) {
    return '$n Faroles';
  }

  @override
  String whM25(int n) {
    return '$n Jade';
  }

  @override
  String whM25b(String n) {
    return '+ $n Piedras';
  }

  @override
  String get whM50 => 'Aura o estela';

  @override
  String get whM50b => 'a tu elección';

  @override
  String get whM100 => 'El otro';

  @override
  String whM100b(String n) {
    return '≤ $n Jade';
  }

  @override
  String get whClaimed => 'reclamado';

  @override
  String whAtSpin(int n) {
    return 'en el giro $n';
  }

  @override
  String whChoiceLabel(String spin, String name) {
    return 'El giro $spin da $name; toca para cambiar';
  }

  @override
  String whChoiceSet(String spin, String name) {
    return 'El giro $spin dará $name';
  }

  @override
  String get whOdds => 'Prob.';

  @override
  String get whOddsTitle => 'Probabilidades · cada premio';

  @override
  String whGuarantee(String n) {
    return 'Garantizado en el giro $n';
  }

  @override
  String whGuaranteeLine(String n) {
    return 'máx. $n Jade partiendo de cero fichas';
  }

  @override
  String get whEveryPrize => 'Cada premio, cada probabilidad';

  @override
  String whSum(String pct) {
    return 'suma $pct';
  }

  @override
  String whFooter(String n) {
    return 'Nunca poder, Qi, reinos ni Karma. Un premio principal que ya tienes se convierte en $n Faroles.';
  }

  @override
  String whOddsRules(String m10, int m25, String dup, int per, int cap) {
    return 'Cada giro, gratis o con Jade, cuenta para los hitos: 10 → $m10 Faroles, 25 → $m25 Jade + Piedras Espirituales, 50 → el premio principal que elijas, 100 → el otro. Un premio principal que ya tienes se convierte en $dup Faroles. El Jade solo complementa cuando se acaban las fichas gratis: $per Jade por giro, como máximo $cap al día, ninguno en Bélgica ni en los Países Bajos. Los premios nunca son equipo de poder, Qi, reinos ni Karma.';
  }

  @override
  String get kmTitle => 'Ventajas de vidas pasadas';

  @override
  String kmSub(String earned, String spent, String life) {
    return 'Karma · ganado $earned · gastado $spent · Vida $life';
  }

  @override
  String get kmKarma => 'Karma';

  @override
  String kmKarmaLabel(String n) {
    return '$n Karma disponible';
  }

  @override
  String get kmDao => 'Dao';

  @override
  String get kmBody => 'Cuerpo';

  @override
  String get kmFortune => 'Fortuna';

  @override
  String get kmBranches => 'Ramas de ventajas';

  @override
  String kmBranchLabel(String branch) {
    return 'Rama de $branch';
  }

  @override
  String kmRanks(String n) {
    return '$n rangos';
  }

  @override
  String get kmRank1 => '1 rango';

  @override
  String kmBranchTotal(String branch, String n, String k) {
    return '$branch · $n ventajas\n$k Karma en total';
  }

  @override
  String kmRankOf(String r, String m) {
    return 'Rango <w>$r</w> / $m';
  }

  @override
  String kmNeeds(String name, String r) {
    return 'requiere $name $r';
  }

  @override
  String kmNeedsOne(String name) {
    return 'requiere $name';
  }

  @override
  String kmLearn(String n) {
    return 'Aprender · $n';
  }

  @override
  String get kmLearned => 'Aprendida';

  @override
  String get kmLocked => 'Bloqueada';

  @override
  String kmLearnLabel(String name, String n) {
    return 'Aprender $name por $n Karma';
  }

  @override
  String kmNotEnough(String n) {
    return 'Faltan $n de Karma';
  }

  @override
  String kmLearnedToast(String name, String r) {
    return '$name · rango $r';
  }

  @override
  String kmRespecFree(String jade) {
    return 'Reiniciar · <j>gratis</j> una vez, luego $jade Jade';
  }

  @override
  String kmRespecJade(String jade) {
    return 'Reiniciar · $jade Jade';
  }

  @override
  String get kmRespecToken => 'Reiniciar · Ficha de Renacimiento';

  @override
  String get kmRespecConfirm => 'Toca otra vez para reiniciar';

  @override
  String kmRespecDone(String n) {
    return 'Ventajas reembolsadas · +$n Karma';
  }

  @override
  String get kmRespecNone => 'No hay ventajas que reembolsar';

  @override
  String get kmRespecShort => 'Jade insuficiente';

  @override
  String kmNextRebirth(String n) {
    return 'Próximo renacimiento +$n Karma';
  }

  @override
  String kmFooter(String list) {
    return 'El Karma nunca se reinicia y el Jade nunca lo compra · Ventajas: $list';
  }

  @override
  String get kmFooterNone =>
      'El Karma nunca se reinicia y el Jade nunca lo compra';

  @override
  String kmOwnedGroup(String list, String branch) {
    return '$list ($branch)';
  }

  @override
  String kmOpens(String r, String name, String what) {
    return 'El rango $r abre <l>$name</l>: $what';
  }

  @override
  String kmTotalNote(String m, String k) {
    return '$m rangos · $k Karma en total';
  }

  @override
  String kmTotalNote1(String k) {
    return 'Un rango · $k Karma';
  }

  @override
  String kmNodeLabel(String name, String r, String m, String cost) {
    return '$name, rango $r de $m, $cost Karma por rango';
  }

  @override
  String kmNodeLocked(String name, String need, String cost) {
    return '$name, bloqueada, $need, $cost Karma';
  }

  @override
  String kmSelected(String name) {
    return 'Ventaja elegida: $name';
  }

  @override
  String get kmDLingeringQi =>
      '<j>+5% ritmo de Qi</j> por rango, en cada actividad y en cada vida.';

  @override
  String get kmWLingeringQi => 'Qi más rápido';

  @override
  String get kmDSteadyPalm =>
      '<j>+25% por toque</j> por rango: cada toque a tu cultivador da 1.25 s de ritmo, hasta <g>2 s en el rango 4</g>. Funciona con Qi y Temple.';

  @override
  String get kmWSteadyPalm => 'toques más fuertes';

  @override
  String get kmDStillWaters =>
      'El relleno es más rápido: <j>+15% ritmo de Qi y Temple</j> por rango mientras la reserva está <g>bajo el máximo</g>. El crecimiento no cambia.';

  @override
  String get kmWStillWaters => 'relleno más rápido';

  @override
  String get kmDDaoHeart =>
      '<j>+5% prob. de avance de Qi</j> por rango en cada tirada de umbral de reino.';

  @override
  String get kmWDaoHeart => '+5% prob. de avance';

  @override
  String get kmDReincarnatedProdigy =>
      'Empieza nuevas vidas en <j>Mar de Qi 9</j>, saltando los primeros reinos, con <g>reservas llenas</g>.';

  @override
  String get kmWReincarnatedProdigy => 'empezar en Mar de Qi 9';

  @override
  String get kmDTribulationScar =>
      '<j>−10% de daño de tribulación</j> por rango.';

  @override
  String get kmWTribulationScar => 'tribulaciones más suaves';

  @override
  String get kmDBornAtFoundation =>
      'Empieza nuevas vidas en <j>Establecimiento de la Fundación 1</j> (sustituye a Prodigio Reencarnado), con <g>reservas llenas</g>.';

  @override
  String get kmWBornAtFoundation => 'empezar en Fundación';

  @override
  String get kmDHeavensFavor =>
      '<j>+10% a futuras ganancias de renacimiento</j> por rango: los multiplicadores de Qi y Cuerpo de cada renacimiento posterior.';

  @override
  String get kmWHeavensFavor => 'más ganancia al renacer';

  @override
  String get kmDMuscleMemory =>
      '<j>+5% EXP de maestría</j> por rango en cada ejercicio.';

  @override
  String get kmWMuscleMemory => 'maestría más rápida';

  @override
  String get kmDIronWill => '<j>+5% Temple</j> por rango.';

  @override
  String get kmWIronWill => 'Temple más rápido';

  @override
  String get kmDBattleInstinct => '<j>+5% ATQ y DEF</j> en combate por rango.';

  @override
  String get kmWBattleInstinct => 'más fuerte en combate';

  @override
  String get kmDQuickRecovery =>
      'Cada acumulación de herida dura <j>1 min menos</j> por rango (5 → 4 → 3 min).';

  @override
  String get kmWQuickRecovery => 'heridas más cortas';

  @override
  String get kmDBloodlineAwakening =>
      'Los estallidos de Sangre Bestial <j>+50%</j>.';

  @override
  String get kmWBloodlineAwakening => 'Sangre Bestial más fuerte';

  @override
  String get kmDSecondTrainingSlot =>
      'Haz <j>2 ejercicios a la vez</j> mientras Entrenas.';

  @override
  String get kmWSecondTrainingSlot => '2 ejercicios a la vez';

  @override
  String get kmDRebornBody =>
      'Empieza nuevas vidas con <j>Piel de Cobre completa</j>: Hueso de Hierro capa 1, con la <g>reserva de PV llena</g>.';

  @override
  String get kmWRebornBody => 'empezar en Hueso de Hierro';

  @override
  String get kmDMerchantsMemory =>
      'Conserva <j>+5% más de Piedras Espirituales</j> por rango al renacer (10% → hasta <g>35%</g>).';

  @override
  String get kmWMerchantsMemory => 'conservar más piedras';

  @override
  String get kmDDisciplinedRoutine =>
      '<j>+1 paso de Rutina</j> (3 → 4, luego 5) y desbloquea <g>condiciones de tiempo / PV / Qi</g> en cada paso, para que tu bucle diga «Entrena hasta llenar los PV, medita durante 1 h».';

  @override
  String get kmWDisciplinedRoutine => 'más pasos de Rutina';

  @override
  String get kmDLuckyStar =>
      '<j>+3% prob. de botín raro</j> por rango con monstruos de mapa.';

  @override
  String get kmWLuckyStar => 'más botín raro';

  @override
  String get kmDMapMemory =>
      'Los mapas desbloqueados y sus <j>Lugares de Meditación y Campos de Entrenamiento</j> persisten tras renacer. Cada lugar sigue requiriendo su <g>reino mínimo</g>; el mantenimiento se sigue pagando.';

  @override
  String get kmWMapMemory => 'los mapas siguen abiertos';

  @override
  String get kmDLongMeditation =>
      '<j>+2 h de tope sin conexión</j>: la reclusión rinde durante más tiempo.';

  @override
  String get kmWLongMeditation => '+2 h sin conexión';

  @override
  String get kmDDungeonSweeper =>
      'Los niveles de mazmorra superados en vidas pasadas se pueden <j>barrer de inmediato</j>.';

  @override
  String get kmWDungeonSweeper => 'barrer niveles pasados';

  @override
  String get kmDBondedWeapon =>
      'Tu arma equipada <j>ignora su requisito de reino</j>.';

  @override
  String get kmWBondedWeapon => 'armas sin requisito de reino';

  @override
  String get kmDExtraHands => '<j>+1 hueco de ayudante</j> para tus oficios.';

  @override
  String get kmWExtraHands => '+1 hueco de ayudante';

  @override
  String get kmDBiggerQueue => 'La cola de tareas de oficios crece a <j>5</j>.';

  @override
  String get kmWBiggerQueue => 'cola de 5 tareas';

  @override
  String get kmDPreparedMind =>
      'Tu <j>conjunto cambia automáticamente</j> al cambiar de actividad (Combate / Meditar / Entrenar).';

  @override
  String get kmWPreparedMind => 'conjuntos según actividad';

  @override
  String get twTitle => 'Torre de Pruebas';

  @override
  String twYouFloor(String floor) {
    return 'Tú, piso $floor';
  }

  @override
  String get twReset => 'Reinicio';

  @override
  String twResetLabel(String t) {
    return 'Reinicio semanal en $t';
  }

  @override
  String get twFloor => 'PISO';

  @override
  String get twBestWeek => 'Mejor de la semana';

  @override
  String get twCheckpoint => 'Punto de control';

  @override
  String twFloorPower(String m) {
    return 'Poder del piso $m cada uno';
  }

  @override
  String get twNext => 'Sig. ·';

  @override
  String twFloorN(String n) {
    return 'Piso $n';
  }

  @override
  String twFoes(String type, String elem, String n) {
    return '$type · $elem · $n enemigos';
  }

  @override
  String twFoe1(String type, String elem) {
    return '$type · $elem · 1 enemigo';
  }

  @override
  String twBossFoe(String elem) {
    return 'Jefe · $elem · 1 enemigo';
  }

  @override
  String twPreviewLabel(String n, String name, String k) {
    return 'Vista previa del siguiente piso: Piso $n, $name por $k';
  }

  @override
  String twRecommended(String n) {
    return 'Recomendado <g>$n</g> de poder';
  }

  @override
  String twYoursLow(String n) {
    return 'Tuyo <r>$n</r>';
  }

  @override
  String twYoursOk(String n) {
    return 'Tuyo <j>$n</j>';
  }

  @override
  String get twSafe => 'Seguro';

  @override
  String get twRisky => 'Arriesgado';

  @override
  String twBossChip(String f, String name) {
    return '$f · $name';
  }

  @override
  String get twChest => 'Cofre semanal';

  @override
  String get twChestSub => 'según el piso más alto · se reclama al reiniciar';

  @override
  String get twChestLabel =>
      'Cofre semanal según el piso más alto de esta semana';

  @override
  String twJade(String n) {
    return '$n Jade';
  }

  @override
  String twFrag(String n) {
    return '$n Frag.';
  }

  @override
  String get twEgg => 'Huevo';

  @override
  String get twClaimed => 'Reclamado';

  @override
  String twBoard(String realm) {
    return 'Clasificación · categoría $realm';
  }

  @override
  String get twBoardSub =>
      'El top 10 de 100 gana el marco del Señor de la Torre · empates: gana el más rápido';

  @override
  String twBoardLabel(String realm) {
    return 'Clasificación: la categoría $realm';
  }

  @override
  String get twLeaderboards => 'Clasificaciones';

  @override
  String get twPoolsLabel => 'Subes con tus reservas actuales';

  @override
  String get twMeditateFirst => 'Medita primero';

  @override
  String get twTrainFirst => 'Entrena primero';

  @override
  String get twChallenge => 'Desafiar';

  @override
  String twChallengeSub(String n) {
    return 'Piso $n · un combate';
  }

  @override
  String get twClimb => 'Escalar';

  @override
  String get twClimbSub => 'hasta una derrota';

  @override
  String get twClimbLabel =>
      'Escalar: combate automático piso a piso hasta la primera derrota';

  @override
  String twFooter(
    String every,
    String pct,
    String min,
    String f,
    String jade,
    String n,
  ) {
    return 'Cada $every pisos restaura un $pct% de PV y Qi · una derrota da Herida Interna ($min min) · primera victoria del piso $f: $jade Jade + Piedra de Refinado ×$n';
  }

  @override
  String twCleared(String n) {
    return 'Piso $n superado';
  }

  @override
  String twClimbed(String a, String b) {
    return 'Pisos $a–$b superados';
  }

  @override
  String twLost(String n) {
    return 'El piso $n te venció · Herida Interna';
  }

  @override
  String twStones(String n) {
    return '+$n Piedras Espirituales';
  }

  @override
  String get mfTitle => 'Fragmentos de Memoria';

  @override
  String get mfSub => 'Diario de la Vida Pasada · un recuerdo por reino';

  @override
  String mfCount(String n, String m) {
    return '$n / $m';
  }

  @override
  String get mfRemembered => 'Recordados';

  @override
  String mfNext(String realm) {
    return 'Siguiente: alcanza <w>$realm</w>';
  }

  @override
  String get mfAll => 'Todos los recuerdos recordados';

  @override
  String mfFragment(String n) {
    return 'Fragmento $n';
  }

  @override
  String mfNewest(String n, String realm) {
    return 'Fragmento $n · $realm · el más reciente';
  }

  @override
  String mfOpenLabel(String n, String realm) {
    return 'Fragmento $n · $realm';
  }

  @override
  String mfRememberedAt(String realm) {
    return 'Recordado en el avance a $realm';
  }

  @override
  String get mfReplay => 'Revivir recuerdo';

  @override
  String mfPath(String n) {
    return 'La misión del Sendero <b>Capítulo $n</b> sigue a este recuerdo.';
  }

  @override
  String mfLocked(String realm) {
    return 'Alcanza $realm para recordar';
  }

  @override
  String mfLockedLabel(String n, String realm) {
    return 'Fragmento $n, bloqueado: alcanza $realm';
  }

  @override
  String get mfLast => 'El último recuerdo aguarda más allá de la Ascensión';

  @override
  String get mfUnwritten => 'El recuerdo aún está borroso.';

  @override
  String get inSkip => 'Saltar';

  @override
  String get inLine1 =>
      '«Hubo un tiempo en que estuve por encima de todo bajo el cielo…»';

  @override
  String get inLine2 =>
      '«…hasta que quien más confiaba me atacó por la espalda».';

  @override
  String get inLine3a => '«Este cuerpo… tan débil».';

  @override
  String get inLine3b => '«Pero lo recuerdo todo».';

  @override
  String get inTapContinue => 'Toca para continuar';

  @override
  String get inPlace =>
      'Mañana · una choza de aldea · Apertura de Meridianos 1';

  @override
  String get inPastTitle => '[TÍTULO DE LA VIDA PASADA]';

  @override
  String get inGame => 'Idle Cultivation';

  @override
  String get inTagline => 'VUELVE A SER EL MÁS FUERTE';

  @override
  String get inTapMeridians => 'Toca para abrir tus meridianos';

  @override
  String get ptTitle => 'Mascotas';

  @override
  String get ptActiveChip => 'Activa · lucha a tu lado';

  @override
  String get ptPassiveSlots => 'Huecos pasivos';

  @override
  String ptSlotN(String n) {
    return 'Hueco $n';
  }

  @override
  String ptReach(String at) {
    return 'Alcanza $at';
  }

  @override
  String get ptEmpty => 'Vacío';

  @override
  String get ptRoster => 'Colección';

  @override
  String ptOfTotal(String total) {
    return 'de $total';
  }

  @override
  String get ptIncubator => 'Incubadora';

  @override
  String get ptIncubatorPlace => 'Poner huevo';

  @override
  String ptLv(String n) {
    return 'Nv. $n';
  }

  @override
  String ptStageEl(String stage, String element) {
    return 'Etapa $stage · $element';
  }

  @override
  String ptBond(String n) {
    return 'Vínculo $n';
  }

  @override
  String get ptHealer => 'Sanadora';

  @override
  String ptAssistStage(String mult, String stage) {
    return 'Apoyo $mult · Etapa $stage';
  }

  @override
  String ptEvery(String s) {
    return 'cada $s s';
  }

  @override
  String ptHeals(String pct, String perMin) {
    return 'Cura <j>$pct de PV máx.</j> ≈ <j>$perMin PV/min</j> en combate.';
  }

  @override
  String ptHealsYou(String pct, String perMin) {
    return 'Te cura <j>$pct de PV máx.</j> ≈ <j>$perMin PV/min</j> en combate';
  }

  @override
  String get ptPushesBack => ' Retrasa tu punto de retirada.';

  @override
  String ptShieldLine(String pct) {
    return 'Provoca y te escuda por <j>$pct de PV máx.</j> (8 s).';
  }

  @override
  String get ptRootLine => 'Enraíza al enemigo 3 s.';

  @override
  String ptRoarLine(String pct) {
    return 'Tu ATQ <j>+$pct</j> durante 5 s.';
  }

  @override
  String get ptPoisonLine =>
      'Envenena al enemigo: 2% de sus PV máx. por segundo durante 6 s.';

  @override
  String ptDefDownLine(String pct) {
    return 'El enemigo <j>−$pct DEF</j> durante 6 s.';
  }

  @override
  String ptDmgLine(String pct, String power, String status) {
    return 'Inflige <j>$pct</j> de su poder de apoyo (<j>$power</j>)$status.';
  }

  @override
  String get ptPlusBurn => ' + Quemadura';

  @override
  String get ptPlusSlow => ' + Lentitud';

  @override
  String get ptPlusFreeze => ' + prob. de Congelar';

  @override
  String ptPity(String boss) {
    return 'Captura garantizada · $boss';
  }

  @override
  String ptDoubleAt(String n) {
    return '×2 en $n';
  }

  @override
  String get ptTagActive => 'Activa';

  @override
  String get ptTagPassive => 'Pasiva';

  @override
  String get ptTagEvolve => '¡Evoluciona!';

  @override
  String get ptNoPets =>
      'Aún no hay mascotas. Incuba un huevo en la Incubadora o captura una de un jefe.';

  @override
  String get ptNoActive =>
      'Sin mascota activa. Abre una mascota y elige Activa.';

  @override
  String get ptNoRestingPets => 'Todas las mascotas ya tienen hueco.';

  @override
  String get ptNoEggs => 'Los huevos caen en el Valle de las Bestias';

  @override
  String get ptLockedToast => 'Las mascotas se abren en Alma Naciente 1';

  @override
  String ptIncubatorBody(String tier, String time) {
    return 'Un huevo T$tier eclosiona en <b>$time</b>.';
  }

  @override
  String ptIncubatorLabel(String tier, String time) {
    return 'Incubadora: un Huevo de Bestia Espiritual T$tier eclosiona en $time';
  }

  @override
  String get ptSpeedAd => 'Ver un anuncio · −30 min';

  @override
  String ptSpeedJade(String n) {
    return '$n Jade · −30 min';
  }

  @override
  String ptAdsLeft(String n) {
    return 'quedan $n hoy';
  }

  @override
  String ptActiveLabel(String name, String level) {
    return 'Mascota activa: $name, nivel $level. Abrir detalles';
  }

  @override
  String ptSlotLockedLabel(String n, String at) {
    return 'Hueco pasivo $n: bloqueado, se desbloquea en $at';
  }

  @override
  String ptSlotEmptyLabel(String n) {
    return 'Hueco pasivo $n: vacío, elige una mascota';
  }

  @override
  String ptPassiveLabel(String slot, String name, String level, String line) {
    return 'Hueco pasivo $slot: $name, nivel $level, $line';
  }

  @override
  String ptTileLabel(String name, String level, String rarity) {
    return '$name, nivel $level, $rarity';
  }

  @override
  String ptUndiscoveredLabel(String name, String source) {
    return '$name, sin descubrir: $source';
  }

  @override
  String get ptStatQi => 'Qi';

  @override
  String get ptStatHp => 'PV';

  @override
  String get ptStatAtk => 'ATQ';

  @override
  String get ptStatDef => 'DEF';

  @override
  String get ptStatSpd => 'VEL';

  @override
  String get ptStatDodge => 'Esquiva';

  @override
  String get ptStatCrit => 'Crít.';

  @override
  String get ptStatCritDmg => 'Daño crít.';

  @override
  String get ptStatTemper => 'Temple';

  @override
  String get ptStatFarming => 'vel. de Labranza';

  @override
  String get ptStatMining => 'vel. de Minería';

  @override
  String get ptStatFishing => 'vel. de Pesca';

  @override
  String get ptStatAlchemy => 'vel. de Alquimia';

  @override
  String get ptStatMaxQi => 'Qi máx.';

  @override
  String get ptStatOffline => 'eficacia de combate sin conexión';

  @override
  String get ptStatStones => 'ganancia de Piedras Espirituales';

  @override
  String get ptStatAll => 'todos los atributos';

  @override
  String get ptStatLightning => 'Res. al rayo';

  @override
  String get ptBackToPets => 'Volver a Mascotas';

  @override
  String get ptNotOwned => 'Aún no tienes esta mascota.';

  @override
  String get ptLine => 'Linaje';

  @override
  String ptStageOf(String n) {
    return 'Etapa $n de 3';
  }

  @override
  String ptLineOf(String name) {
    return 'Linaje de $name';
  }

  @override
  String ptFrom(String tier, String source) {
    return 'T$tier · $source';
  }

  @override
  String get ptSrcEgg => 'de un huevo del Valle de las Bestias';

  @override
  String ptSrcCapture(String boss) {
    return 'capturada de $boss';
  }

  @override
  String get ptSrcD6 => 'del Palacio del Dragón';

  @override
  String ptBondOf(String n, String max) {
    return 'Vínculo $n / $max';
  }

  @override
  String ptBondPassive(String pct) {
    return '+$pct% pasiva';
  }

  @override
  String ptStageLabel(String stage, String name, String state) {
    return 'Etapa $stage: $name, $state';
  }

  @override
  String get ptCurrent => 'actual';

  @override
  String get ptDone => 'completada';

  @override
  String get ptLocked => 'bloqueada';

  @override
  String get ptRoleActive => 'Activa';

  @override
  String get ptRolePassive => 'Pasiva';

  @override
  String get ptRoleRest => 'Descanso';

  @override
  String get ptNoSlot => 'No hay hueco pasivo libre';

  @override
  String ptXpOf(String a, String b) {
    return '$a / $b EXP';
  }

  @override
  String ptXpToLv(String xp, String level) {
    return '$xp EXP para Nv. $level';
  }

  @override
  String ptStageCap(String level) {
    return 'Tope de etapa Nv. $level';
  }

  @override
  String get ptAtCap => 'Tope de etapa';

  @override
  String get ptEvolveToGrow => 'Evoluciona para seguir creciendo';

  @override
  String ptAssistRole(String role) {
    return 'Apoyo · $role';
  }

  @override
  String get ptPassive => 'Pasiva';

  @override
  String ptPassiveFrom(String mult, String levels) {
    return 'Etapa $mult · +$levels% por niveles';
  }

  @override
  String get ptAnySlot => 'funciona desde cualquier hueco';

  @override
  String get ptRestNote => 'ponla en un hueco para usarla';

  @override
  String get ptFeed => 'Alimentar';

  @override
  String ptFeedLine(String food, String n, String xp, String level) {
    return '$food ×$n → <j>+$xp EXP</j> · llega a <b>Nv. $level</b>';
  }

  @override
  String get ptCapMark => ' (tope)';

  @override
  String get ptFoodRule =>
      'Comida de nivel superior a la mascota: +50% EXP · los núcleos dan el 25% de la comida del mismo nivel';

  @override
  String ptFoodRuleBonus(String food, String pet) {
    return 'Comida T$food en mascota T$pet: +50% EXP · los núcleos dan el 25% de la comida del mismo nivel';
  }

  @override
  String ptFoodLabel(String food, String n, String xp) {
    return '$food, tienes $n, +$xp EXP';
  }

  @override
  String get ptFewer => 'Menos';

  @override
  String get ptMore => 'Más';

  @override
  String ptEvolveTo(String name) {
    return 'Evolucionar → $name';
  }

  @override
  String ptStageN(String n) {
    return 'Etapa $n';
  }

  @override
  String ptReqLevel(String n) {
    return 'Nivel de mascota $n';
  }

  @override
  String ptReqStones(String n) {
    return 'Piedras Espirituales $n';
  }

  @override
  String ptStage3Later(String name, String n) {
    return 'Etapa 3 más adelante: $name ×$n';
  }

  @override
  String get ptEvolveBtn => 'Evolucionar';

  @override
  String ptEvolveLocked(String level) {
    return 'Evolucionar · Nv. $level';
  }

  @override
  String get ptEvolveNeeds => 'Requisitos no cumplidos';

  @override
  String get ptMaxStage => 'Etapa final';

  @override
  String ptFeedLabel(String n, String food) {
    return 'Dar $n $food';
  }

  @override
  String get ptMax => 'Máx.';

  @override
  String get ptMaxLabel => 'Dar lo necesario para llegar al siguiente nivel';

  @override
  String get ptAtCapToast => 'Tope de etapa · evoluciona';

  @override
  String ptNoFood(String food) {
    return 'No queda $food';
  }

  @override
  String get fdTitle => 'Campos Espirituales';

  @override
  String get fdResidue => 'Residuo';

  @override
  String get fdSeeds => 'semillas';

  @override
  String fdFarming(String n) {
    return 'Labranza $n';
  }

  @override
  String get fdHarvestTag => '¡Cosecha!';

  @override
  String get fdPlant => 'Plantar';

  @override
  String get fdEmpty => 'Vacía';

  @override
  String get fdLocked => 'Bloqueada';

  @override
  String fdCross(
    String plot,
    String beside,
    String chance,
    String target,
    String soil,
  ) {
    return 'Al cosechar la parcela $plot junto a $beside: <b>$chance</b> de prob. de una <b>semilla de $target</b> (suelo $soil).';
  }

  @override
  String fdCrossNext(String soil, String level, String chance) {
    return ' Suelo $soil con Labranza $level lo deja en $chance.';
  }

  @override
  String get fdCrossIdle =>
      'Cultiva hierbas distintas una al lado de otra: una cosecha puede dar la semilla de la hierba siguiente.';

  @override
  String get fdStore => 'Almacén';

  @override
  String get fdNeverWither => 'los cultivos nunca se marchitan';

  @override
  String get fdPouch =>
      'Bolsa de semillas · toca una semilla y luego una parcela';

  @override
  String get fdSeedTag => 'semilla';

  @override
  String get fdSeedReturn =>
      'Cada cosecha devuelve una semilla, 20% de prob. de dos.';

  @override
  String get fdPlantAll => 'Plantar todo';

  @override
  String get fdTendAll => 'Cuidar todo';

  @override
  String get fdHarvest => 'Cosechar';

  @override
  String get fdFertilize => 'Abonar';

  @override
  String get fdPlantAllLabel =>
      'Plantar la semilla elegida en todas las parcelas vacías';

  @override
  String get fdTendAllLabel =>
      'Cuidar todas las parcelas en crecimiento: menos 10% de tiempo';

  @override
  String fdHarvestLabel(String n) {
    return 'Cosechar $n parcelas listas';
  }

  @override
  String get fdFertilizeLabel =>
      'Abonar: enterrar Residuo de Píldora en una parcela, más 15% de cosecha';

  @override
  String get fdNoSeeds => 'No hay semillas en la bolsa';

  @override
  String get fdNoEmpty => 'No hay parcelas vacías';

  @override
  String get fdNothingRipe => 'Nada está maduro aún';

  @override
  String get fdNothingToTend => 'Todas las parcelas cuidadas';

  @override
  String get fdNoResidue => 'Sin Residuo de Píldora';

  @override
  String get fdNothingToFertilize => 'No hay parcela que abonar';

  @override
  String fdPlotN(String n) {
    return 'Parcela $n';
  }

  @override
  String fdPlotBuyBody(String level, String price) {
    return 'Requiere Labranza $level · <b>$price</b> Piedras Espirituales';
  }

  @override
  String fdBuyPlot(String price) {
    return 'Comprar · $price';
  }

  @override
  String fdPlotBody(String time, String soil) {
    return 'Madura en <b>$time</b> · suelo $soil';
  }

  @override
  String get fdTend => 'Cuidar (regar)';

  @override
  String get fdTendNote => '−10% del tiempo restante, una vez por ciclo';

  @override
  String get fdBuryCore => 'Enterrar un Núcleo de Bestia';

  @override
  String fdCoreNote(String core) {
    return '$core: +25% de cosecha';
  }

  @override
  String fdCoreNeed(String tier) {
    return 'Requiere un Núcleo de Bestia T$tier o superior';
  }

  @override
  String get fdBuryResidue => 'Enterrar Residuo de Píldora';

  @override
  String get fdResidueNote => '+15% de cosecha, −10% de tiempo';

  @override
  String get fdSpeedAd => 'Ver un anuncio · −30 min';

  @override
  String fdSoilUp(String soil) {
    return 'Suelo $soil';
  }

  @override
  String fdSoilCost(String stones) {
    return '$stones Piedras Espirituales + materiales';
  }

  @override
  String fdSeedLocked(String level) {
    return 'Requiere Labranza $level';
  }

  @override
  String fdSeedLabel(String herb, String n) {
    return 'Semilla de $herb, $n';
  }

  @override
  String fdSeedLockedLabel(String herb, String level) {
    return 'Semilla de $herb, requiere Labranza $level';
  }

  @override
  String fdPlotReadyLabel(String n, String herb) {
    return 'Parcela $n: $herb, lista para cosechar';
  }

  @override
  String fdPlotGrowingLabel(String n, String herb, String time) {
    return 'Parcela $n: $herb, quedan $time';
  }

  @override
  String fdPlotEmptyLabel(String n) {
    return 'Parcela $n: vacía, planta una semilla';
  }

  @override
  String fdPlotLockedLabel(String n, String level, String price) {
    return 'Parcela $n: bloqueada, requiere Labranza $level y $price Piedras Espirituales';
  }

  @override
  String lfSourceFields(String level) {
    return 'Campos Espirituales · Labranza $level';
  }

  @override
  String lfKarmaSplit(String qi, String body) {
    return '$qi Qi · $body Cuerpo';
  }

  @override
  String bvHealerPet(String name) {
    return 'Mascota sanadora: $name';
  }

  @override
  String bvHealerHeals(String perMin) {
    return 'La mascota cura ~$perMin PV/min en combate y retrasa tu retirada.';
  }

  @override
  String get bvHealerNoneYet =>
      'Pon una sanadora (Conejo de Jade, Cría de Ballena Estelar) en el hueco activo: cura en combate y retrasa tu retirada.';

  @override
  String get bvRetreatToast => 'PV bajos · retirada';

  @override
  String get bvRetreatToastLabel => 'PV bajos, retirándote para recuperarte';

  @override
  String get pvRecovering => 'Recuperándote';

  @override
  String get pvResting => 'Descansando';

  @override
  String get pvToBattle => '¡Al combate!';

  @override
  String rcBackAt(String pct) {
    return 'Al combate al $pct%';
  }

  @override
  String get rcReady => '¡De vuelta al combate!';

  @override
  String rcLabel(String now, String pct) {
    return 'Recuperándote, PV $now%, de vuelta al combate al $pct%';
  }

  @override
  String rcResume(String pct) {
    return 'Reanudar $pct%';
  }

  @override
  String biBossOf(String place) {
    return 'Jefe de $place';
  }

  @override
  String biGuardianOf(String place) {
    return 'Guardián de $place';
  }

  @override
  String get biTapSkip => 'Toca para saltar';

  @override
  String biLabel(String boss, String title) {
    return 'Aparece $boss. $title';
  }

  @override
  String get seCloudGuest => 'Invitado · vincula para conservar tu progreso';

  @override
  String get seCloudOffline => 'sin conexión';

  @override
  String seCloudLinked(String ago) {
    return 'Vinculado · Google · $ago';
  }

  @override
  String get seCloudNow => 'ahora mismo';

  @override
  String seCloudMin(int n) {
    return 'hace $n min';
  }

  @override
  String get seCloudWaiting => 'guardando pronto';

  @override
  String get seLinked => 'Vinculado';

  @override
  String get seLinkDone => 'Vinculado con Google';

  @override
  String get seLinkFailed => 'Falló el inicio de sesión con Google';

  @override
  String get seCloudFoundTitle => 'Partida en la nube encontrada';

  @override
  String seCloudFoundBody(String realm, String hours) {
    return 'Esta cuenta de Google ya tiene un cultivador: $realm · $hours h jugadas. ¿Cargarlo? Reemplaza el progreso de este dispositivo.';
  }

  @override
  String get seLoadCloud => 'Cargar partida de la nube';

  @override
  String get seKeepDevice => 'Conservar este dispositivo';

  @override
  String get seKeepDeviceNote =>
      'Conservar el progreso de este dispositivo sobrescribe la partida de la nube.';

  @override
  String get seDelete => 'Eliminar cuenta';

  @override
  String get seDeleteSub => 'permanente';

  @override
  String get seDeleteTitle => '¿Eliminar la cuenta?';

  @override
  String get seDeleteBody =>
      'Tu cultivador, tu partida en la nube y tu cuenta se eliminan para siempre. Las compras quedan en tu cuenta de Google Play y se pueden restaurar. No se puede deshacer.';

  @override
  String get seDeleteConfirm => 'Eliminar para siempre';

  @override
  String get seDeleteFailed =>
      'No se pudo conectar con el servidor. Inténtalo cuando tengas conexión.';

  @override
  String get seCancel => 'Cancelar';

  @override
  String get shAdNone => 'No hay anuncios disponibles ahora. Inténtalo pronto.';

  @override
  String get sePrivacyBody =>
      'Lee cómo tratamos tus datos o cambia los fines publicitarios que permites.';

  @override
  String get seAdChoices => 'Opciones de privacidad de anuncios';

  @override
  String get seReadPolicy => 'Leer la política';

  @override
  String get seOpenFailed => 'No se pudo abrir la página';

  @override
  String get btBreaking => 'Avanzando';

  @override
  String get btHalfway => '¡A mitad de camino!';

  @override
  String get btFlavor1 => 'El Qi se reúne en el dantian…';

  @override
  String get btFlavor2 => 'Los meridianos se tensan…';

  @override
  String get btFlavor3 => 'La barrera se adelgaza…';

  @override
  String get btFlavor4 => '¡La barrera tiembla!';

  @override
  String get btFlavor5 => '¡AHORA!';

  @override
  String get btFlavorB1 => 'La sangre recorre el cuerpo…';

  @override
  String get btFlavorB2 => 'Huesos y tendones se tensan…';

  @override
  String get btYourQi => 'Tu Qi';

  @override
  String get btYourHp => 'Tus PV';

  @override
  String get btHoldStop => 'mantén para parar';

  @override
  String get btRunSuccess => '¡Avance!';

  @override
  String get btContinue => 'Continuar';

  @override
  String get btAgain => 'Otra vez';

  @override
  String get btRecover => 'Recuperar';

  @override
  String get btGainAtk => 'ATQ';

  @override
  String get btGainQi => 'Ritmo de Qi';

  @override
  String get btGainHp => 'PV';

  @override
  String get btGainDef => 'DEF';

  @override
  String get btGainTemper => 'Temple';

  @override
  String get btFailQiLbl => 'El Qi se agotó';

  @override
  String get btFailQiTitle => 'Desviación de Qi';

  @override
  String get btFailQiLine =>
      'La barrera resistió. Tu Qi está gastado y tus meridianos duelen.';

  @override
  String get btFailHpLbl => 'El cuerpo cedió';

  @override
  String get btFailHpTitle => 'Herida Interna';

  @override
  String get btFailHpLine => 'El cuerpo cedió antes que la barrera.';

  @override
  String get btRollLbl => 'La barrera se ha roto';

  @override
  String get btRollTitle => 'El juicio del Cielo…';

  @override
  String get btRollFailLbl => 'El juicio del Cielo';

  @override
  String get btRollFailTitle => 'Los Cielos se negaron';

  @override
  String get btRollFailLine =>
      'Se perdió la mitad del Qi. La Iluminación hace más probable la próxima tirada.';

  @override
  String get btRollFailChip => '+1 Iluminación · píldoras de prob. gastadas';

  @override
  String get btPillSwift => 'Aliento Veloz\nvelocidad ×2';

  @override
  String get btPillSurge => 'Oleada de Qi\n+1 nodo';

  @override
  String get btPillDragon => 'Pulso de Dragón\nvelocidad ×3';

  @override
  String get btPillMinorQi => 'Qi Menor\n+25% Qi';

  @override
  String get btPillQi => 'Recuperar Qi\n+50% Qi';

  @override
  String get btPillHeal => 'Curativa\n+30% PV';

  @override
  String get btPillGreaterHeal => 'Curativa Mayor\n+60% PV';

  @override
  String btFailChip(String name, String n, String min) {
    return '$name ×$n · dura $min min';
  }

  @override
  String get ntChannelOffline => 'Ganancias sin conexión';

  @override
  String get ntChannelOfflineDesc =>
      'Cuando tu tiempo fuera alcanza el tope sin conexión';

  @override
  String get ntChannelRoutine => 'Rutina';

  @override
  String get ntChannelRoutineDesc =>
      'Cuando tu Rutina se detiene mientras no estás';

  @override
  String get ntChannelDungeon => 'Mazmorras';

  @override
  String get ntChannelDungeonDesc =>
      'Cuando vuelven tus entradas diarias a mazmorras';

  @override
  String get ntCapTitle => 'Tus ganancias están llenas';

  @override
  String ntCapBody(String hours) {
    return '$hours h de cultivo reunidas. Vuelve a recogerlas.';
  }

  @override
  String get ntRoutineTitle => 'Rutina detenida';

  @override
  String ntRoutineBody(String name) {
    return '$name ha terminado. Tu cultivador espera nuevas órdenes.';
  }

  @override
  String get ntDungeonTitle => 'Entradas a mazmorras renovadas';

  @override
  String ntDungeonBody(String name) {
    return 'Te esperan nuevas entradas en $name.';
  }

  @override
  String get seNotifyDungeon => 'Entradas a mazmorras renovadas';

  @override
  String get tuTipNotify => 'Tu Rutina sigue mientras no estás';

  @override
  String get tuNotifyMe => 'Avísame';

  @override
  String mpAboutLine(String band, String n) {
    return '$band · $n mapas';
  }

  @override
  String mpAboutBoss(String boss, String state) {
    return 'Jefe $boss · $state';
  }

  @override
  String mpAboutGround(String kind, String name, String mult, String sealed) {
    return '$kind: $name $mult$sealed';
  }

  @override
  String get mpAboutRule =>
      'La primera derrota de un jefe abre la siguiente tierra y un lugar de cultivo. Cada lugar funciona desde su reino mínimo.';

  @override
  String get mpAddedRoutine => 'Añadido a tu Rutina';

  @override
  String get mpRoutineFull => 'No hay paso de Rutina libre';

  @override
  String get hpGrowQ => '¿Cómo me hago más fuerte?';

  @override
  String get hpGrowA =>
      'Cultiva para reunir Qi, Entrena para templar tu cuerpo y Combate por Piedras Espirituales y equipo. Tu Rutina puede alternar entre ellos por ti.';

  @override
  String get hpTapQ => '¿Sirve de algo tocar?';

  @override
  String get hpTapA =>
      'Sí. Cada toque a tu cultivador da un segundo de tu ritmo actual, hasta 10 toques por segundo.';

  @override
  String get hpBreakQ => '¿Cómo funcionan los avances?';

  @override
  String get hpBreakA =>
      'Toca la placa bajo tu nombre para ver el siguiente coste, pagado con tu Qi (o PV para el cuerpo). Puedes encadenar varios seguidos.';

  @override
  String get hpBattleQ => '¿Qué es el punto de retirada?';

  @override
  String get hpBattleA =>
      'El % de PV en el que tu cultivador deja de luchar y entrena para recuperarse. Ajústalo en los ajustes de combate. Retirarte conserva el progreso de la zona; perder un combate lo reinicia a 0/20.';

  @override
  String get hpAwayQ => '¿Qué pasa mientras no estoy?';

  @override
  String hpAwayA(String hours) {
    return 'Tu actividad o Rutina sigue hasta $hours horas. Vuelve para recoger lo reunido.';
  }

  @override
  String get hpInjuryQ => '¿Por qué estoy herido?';

  @override
  String get hpInjuryA =>
      'Un avance fallido o un combate perdido pueden dejar Desviación de Qi o Herida Interna. Cada acumulación reduce tu Qi o Temple un 20% hasta que se cura. Una Píldora Reparameridianos las cura.';

  @override
  String get hpRebirthQ => '¿Cuándo debo renacer?';

  @override
  String get hpRebirthA =>
      'Desde Núcleo Dorado puedes empezar una nueva vida con multiplicadores duraderos de Qi y cuerpo. Renace cuando el progreso se vuelva muy lento.';

  @override
  String get hpSaveQ => '¿Cómo conservo mi progreso?';

  @override
  String get hpSaveA =>
      'Vincula Google en Ajustes › Cuenta. Tu partida te seguirá a un teléfono nuevo.';

  @override
  String get spBody =>
      '¿Atascado, encontraste un error o perdiste progreso? Escríbenos e incluye tu ID de jugador en el mensaje.';

  @override
  String spPlayerId(String id) {
    return 'ID de jugador $id';
  }

  @override
  String get spEmail => 'Envíanos un correo';

  @override
  String get spCopyId => 'Copiar ID de jugador';

  @override
  String spNoMail(String email) {
    return 'No hay app de correo. Escribe a $email.';
  }

  @override
  String get crGame => 'Idle Cultivation';

  @override
  String get crBy => 'Un juego de Aimtera Labs';

  @override
  String get crEngine => 'Hecho con Flutter y Flame.';

  @override
  String get crAudio => 'Música y sonido sintetizados en casa.';

  @override
  String get crFonts =>
      'Fuentes: Baloo 2, Nunito, Ma Shan Zheng, Noto Sans SC y ZCOOL KuaiLe, bajo la SIL Open Font License.';

  @override
  String get crLicences => 'Licencias';

  @override
  String get seLanguageDevice => 'Idioma del dispositivo';

  @override
  String get seLanguageNote => 'Pronto habrá más idiomas.';

  @override
  String get lfFiltersBody =>
      'Elegir todo selecciona estas rarezas. Las piezas fijadas y equipadas nunca se eligen.';

  @override
  String lfFilterRarityLabel(String rarity, String n, String state) {
    return '$rarity, $n piezas, $state';
  }

  @override
  String get btSealed => 'sellado';

  @override
  String btSealedLine(String realm, String peak) {
    return '<b>$realm está sellado.</b> $peak es la cima de esta versión.';
  }

  @override
  String btIfSucceedsMirror(String trib, String pct) {
    return '<r>Si tiene éxito: sigue la Tribulación $trib</r>: un reflejo de ti con el $pct de tus atributos, sin rayos. Copia tus <b>PV actuales</b>.';
  }

  @override
  String btParalysisFrom(String n, String p) {
    return ' (desde el rayo $n, la Parálisis reduce la curación un $p)';
  }

  @override
  String btGateItem(String name, String n, String source) {
    return '<b>$name ×$n</b> <s>$source</s>';
  }

  @override
  String bsSealedChanges(String stage) {
    return '$stage es la cima del cuerpo en esta versión.';
  }

  @override
  String get bsVisualJade => 'Un brillo verde y blanco aparece en la piel.';

  @override
  String get bsVisualGolden => 'La piel brilla dorada al entrenar.';

  @override
  String bsSourceMiningOnly(String lvl) {
    return 'Minería $lvl';
  }

  @override
  String get ruResist => 'Res.';

  @override
  String get tribDemonEye => 'demonio interior';

  @override
  String get tribDemonEyeLabel =>
      'Prueba del Demonio Interior: un reflejo de ti mismo, sin rayos';

  @override
  String get tribDemonGlyph => '心魔';

  @override
  String tribParalysisA(String range) {
    return 'Rayos $range · Parálisis';
  }

  @override
  String tribParalysisB(String p) {
    return '−$p curación hasta el final';
  }

  @override
  String tribParalysisLine(String range, String p) {
    return 'Los rayos $range dejan Parálisis: −$p de curación hasta el final del combate';
  }

  @override
  String get tribDemonLabel => 'Tus atributos contra tu demonio interior';

  @override
  String get tribDemonAsks => 'Tu demonio interior';

  @override
  String get tribDemonYou => 'Tú';

  @override
  String get tribDemonIt => 'Él';

  @override
  String tribDemonWardOn(String p) {
    return 'Guarda del Demonio Interior: sus PV −$p';
  }

  @override
  String tribDemonWardNone(String p) {
    return 'sin Píldora Guarda (−$p sus PV)';
  }

  @override
  String tribDemonTimes(String win, String fall) {
    return 'tú lo rompes en $win, él a ti en $fall';
  }

  @override
  String get tribNever => 'nunca';

  @override
  String get f22Paralysis => 'Parálisis';

  @override
  String f22ParalysisSub(String p) {
    return '−$p curación';
  }

  @override
  String f22ParalysisLabel(String p) {
    return 'Parálisis: curación −$p hasta el final del combate';
  }

  @override
  String get f22Demon => 'Demonio Interior';

  @override
  String get f22DemonLabel => 'Tu demonio interior, un reflejo oscuro de ti';

  @override
  String f22HeroDuelLabel(String name) {
    return '$name se enfrenta al demonio interior';
  }

  @override
  String f22DemonBarLabel(String hp, String max, String phase, String of) {
    return 'PV del demonio interior $hp de $max, barra $phase de $of';
  }

  @override
  String get f22Phase => 'Barra';

  @override
  String get f22PhaseSeal => '破';

  @override
  String f22PhaseBeat(String n, String of) {
    return 'Barra $n de $of';
  }

  @override
  String get f22BarBroken => 'rota';

  @override
  String get f22BarNow => 'ahora';

  @override
  String get f22BarAhead => 'por venir';

  @override
  String get f22WardShort => 'Píldora Guarda';

  @override
  String f22WardSub(String p) {
    return 'sus PV −$p';
  }

  @override
  String f22DemonTimes(String win, String fall) {
    return 'él cae en <v>$win</v> · tú en $fall';
  }

  @override
  String f22WonDemon(String realm) {
    return 'Tu corazón no flaquea · se abre $realm';
  }

  @override
  String f22FooterDemon(String realm) {
    return 'Rompe a tu demonio interior y se abre $realm · el cielo te juzga a solas, las mascotas esperan abajo';
  }

  @override
  String get f22Dodge => 'Esquiva';

  @override
  String exerciseAtChip(String stage) {
    return '$stage';
  }

  @override
  String get exercisePrev => 'Ejercicios anteriores';

  @override
  String get exerciseNext => 'Más ejercicios';

  @override
  String chMethod2Locked(String realm, String share) {
    return 'Segundo hueco de método (efecto $share), bloqueado hasta $realm 1';
  }

  @override
  String chMethod2Empty(String share) {
    return 'Segundo hueco de método, efecto $share, vacío: elige un método';
  }

  @override
  String chMethod2Label(String name, String share) {
    return 'Segundo hueco de método: $name al $share de efecto';
  }

  @override
  String get chMethod2NoneKnown =>
      'Aprende un segundo método para llenar este hueco';

  @override
  String chMethod2Put(String share) {
    return 'Hueco 2 · $share';
  }

  @override
  String get chMethod2In => 'En el hueco 2';

  @override
  String get chMethod2Remove => 'Quitar del hueco 2';

  @override
  String tribResistStages(String n, String p) {
    return 'Etapas corporales ×$n $p';
  }

  @override
  String get tribSurvivalNow =>
      'Supervivencia con tus PV <r>actuales</r>. Con los PV llenos no subiría.';

  @override
  String get lgDialog => 'Recompensas de conexión';

  @override
  String get lgReady => 'Recompensas de conexión, el regalo de hoy está listo';

  @override
  String get lgNewcomerTitle => 'Bienvenida';

  @override
  String get lgMonthlyTitle => 'Firma Mensual';

  @override
  String lgNewcomerSub(String d) {
    return 'SIETE DÍAS DE REGALOS · DÍA $d DE 7';
  }

  @override
  String lgMonthlySub(String c, String d) {
    return 'CICLO $c · DÍA $d DE 28';
  }

  @override
  String get lgNewcomerLine =>
      'Un regalo por cada día que entres. Un día perdido te espera.';

  @override
  String get lgMonthlyLine =>
      'Un día por conexión. Perder un día nunca lo reinicia.';

  @override
  String lgChoiceLine(String n) {
    return 'Último día del mes: elige uno, con Jade ×$n.';
  }

  @override
  String lgDay(String d) {
    return 'Día $d';
  }

  @override
  String get lgToday => 'Hoy';

  @override
  String get lgClaimed => 'Reclamado';

  @override
  String get lgGrandGift => 'GRAN REGALO';

  @override
  String lgDay7Line(String n) {
    return 'Jian Terrenal de tu nivel y $n Jade';
  }

  @override
  String lgClaimDay(String d) {
    return 'Reclamar día $d';
  }

  @override
  String lgNextIn(String t) {
    return 'Siguiente en $t';
  }

  @override
  String get lgNewcomerFoot =>
      'Tras el día 7 empieza el calendario Mensual de 28 días.\nTambién en Misiones, con el botón del calendario.';

  @override
  String get lgMonthlyFoot =>
      'Los días 7, 14, 21 y 28 son días grandes. Día 28: elige\nun Huevo de Bestia o una túnica que aún no tengas.';

  @override
  String get lgChoiceFoot =>
      'La túnica es el primer tinte o set de Jade que no tengas.\nMañana empieza un ciclo nuevo en el día 1.';

  @override
  String lgTodayDay(String d) {
    return 'HOY · DÍA $d';
  }

  @override
  String lgTomorrowDay(String d) {
    return 'MAÑANA · DÍA $d';
  }

  @override
  String lgNextBig(String d, String r) {
    return 'Próximo día grande: día $d · $r';
  }

  @override
  String get lgBigToday => 'Día grande: los días 7, 14, 21 y 28 dan más.';

  @override
  String get lgPick => 'Elige';

  @override
  String get lgOr => 'o';

  @override
  String get lgChoiceGroup => 'Elección del día 28';

  @override
  String lgDyeName(String name) {
    return 'Tinte $name';
  }

  @override
  String get lgStonesPills => 'Piedras, píldoras';

  @override
  String get lgSpiritBoots => 'Botas Espirituales';

  @override
  String get lgEarthJian => 'Jian Terrenal';

  @override
  String get lgInsight => 'Iluminación';

  @override
  String get lgJade => 'Jade';

  @override
  String get bfTitle => 'Mejoras activas';

  @override
  String bfChipLabel(int n, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n mejoras activas',
      one: '1 mejora activa',
    );
    return '$_temp0; la próxima termina en $time. Verlas';
  }

  @override
  String bfEffect(String v, String stat) {
    String _temp0 = intl.Intl.selectLogic(stat, {
      'qi': 'ritmo de Qi',
      'atk': 'ATQ',
      'def': 'DEF',
      'spd': 'VEL',
      'hp': 'PV máx.',
      'all': 'todos los atributos',
      'critDmg': 'daño crít.',
      'gather': 'recolección',
      'fire': 'daño de fuego',
      'temper': 'Temple',
      'stones': 'piedras de combate',
      'life': 'vel. de oficios',
      'other': 'bono',
    });
    return '$v $_temp0';
  }

  @override
  String bfSource(String src) {
    String _temp0 = intl.Intl.selectLogic(src, {
      'pill': 'Píldora',
      'meal': 'Comida',
      'boost': 'Impulso',
      'bath': 'Baño',
      'card': 'Tarjeta',
      'other': 'Mejora',
    });
    return '$_temp0';
  }

  @override
  String get bfNone => 'Ninguna mejora activa.';

  @override
  String bfRowLabel(String name, String effect, String time) {
    return '$name: $effect, quedan $time';
  }

  @override
  String get bfHeals => 'para sanar';

  @override
  String get bfLeftShort => 'restante';

  @override
  String get nameTalisman => 'Talismán de nombre';

  @override
  String get rnFree => 'Tu primer cambio de nombre es gratis';

  @override
  String rnUses(String n) {
    return 'Usa 1 Talismán de nombre · tienes $n';
  }

  @override
  String get rnNeed => 'Necesitas 1 Talismán de nombre · no tienes';

  @override
  String get rnBuy => 'Comprar';

  @override
  String rnBuyLabel(String price) {
    return 'Comprar un Talismán de nombre por $price Jade';
  }

  @override
  String get shNameDesc => 'Un cambio de nombre · el primero es gratis';

  @override
  String shNameLim(String n) {
    return 'Tienes $n · sin límite';
  }

  @override
  String get shSecOther => 'Otros';

  @override
  String get shHintOther => 'se conserva en cada renacimiento';

  @override
  String tuD(String n) {
    return '${n}d';
  }

  @override
  String tuH(String n) {
    return '${n}h';
  }

  @override
  String tuM(String n) {
    return '${n}m';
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
    return '${d}d ${h}h';
  }

  @override
  String tuHM(String h, String m) {
    return '${h}h ${m}m';
  }

  @override
  String tuMS(String m, String s) {
    return '${m}m ${s}s';
  }

  @override
  String ucLoadouts(String n) {
    return 'Conjuntos ×$n';
  }

  @override
  String ucArtSlot(String n) {
    return 'Hueco de arte $n';
  }

  @override
  String get ucWorker2 => '2.º ayudante';

  @override
  String get ucWorker3 => '3.er hueco de ayudante';

  @override
  String get ucPavilion => 'Surtido del Pabellón';

  @override
  String ucPetSlot(String n) {
    return 'Hueco de mascota $n';
  }

  @override
  String ucMethodSlot(String n) {
    return 'Hueco de método $n';
  }

  @override
  String get ucReforge2 => 'Reforja II';

  @override
  String mpRealmRange(String a, String b) {
    return '$a a $b';
  }

  @override
  String lfLifeBeginsDetail(String qi, String body) {
    return 'Ritmo de Qi $qi · Cuerpo $body';
  }

  @override
  String dnSurgeOf(String elem) {
    return 'Oleada de $elem';
  }

  @override
  String dnHpPct(String pct) {
    return '$pct% PV';
  }

  @override
  String gnInsight(String n) {
    return '+$n Iluminación';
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
