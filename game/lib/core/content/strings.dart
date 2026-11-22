// Every player-visible English line of the game data, by its ContentText key (game/L10N.md).
// tool/l10n.py writes these, plus the core's ct() lines, to assets/l10n/content_en.json; the l10n test
// fails when a def's line is missing from that file. Add a def type here when it gets display text.
part of '../data.dart';

/// key -> English for every content def (not the ct() lines, which tool/l10n.py reads from the source).
Map<String, String> contentStringsEn() {
  final out = <String, String>{};
  void add(String key, String? en) {
    if (en == null || en.isEmpty) return;
    out[key] = en;
  }

  // name tables
  for (final t in [rarityNames, pillGradeNames, realmNames, realmAbbrs]) {
    out.addAll(t.entries);
  }
  for (final t in [elemNames, gearKindNames, swordTypeNames, archetypeNames, mainStatLabels]) {
    out.addAll(t.entries);
  }
  for (final d in items.values) {
    add('item.${d.id}.name', d.nameEn);
    add('item.${d.id}.desc', d.descEn);
  }
  for (final a in gearAffixes) {
    add('affix.${a.id}', a.labelEn);
  }
  for (final pool in accessoryPools.values) {
    for (final s in pool) {
      add('accStat.${s.id}', s.labelEn);
    }
  }
  for (final d in arts.values) {
    add('art.${d.id}.name', d.nameEn);
    add('art.${d.id}.source', d.sourceEn);
    add('art.${d.id}.desc', d.descEn);
  }
  for (final d in cultivationMethods.values) {
    add('method.${d.id}.name', d.nameEn);
    add('method.${d.id}.bias', d.biasEn);
    add('method.${d.id}.source', d.sourceEn);
  }
  for (final d in [...bodyStages, bodyStageBeyond]) {
    add('body.${d.id}.name', d.nameEn);
  }
  for (final d in exercises.values) {
    add('exercise.${d.id}.name', d.nameEn);
  }
  for (final d in baths.values) {
    if (!items.containsKey(d.id)) add('item.${d.id}.name', d.nameEn);
  }
  for (final d in cosmetics) {
    add('cosmetic.${d.id}.name', d.nameEn);
    add('cosmetic.${d.id}.how', d.howEn);
  }
  add('event.${mountainGate.id}.name', mountainGate.nameEn);
  for (final d in dungeons) {
    add('dungeon.${d.id}.name', d.nameEn);
  }
  for (final d in dungeonModifiers) {
    add('dmod.${d.id}.name', d.nameEn);
    add('dmod.${d.id}.effect', d.effectEn);
    add('dmod.${d.id}.bonus', d.bonusEn);
  }
  for (final d in soils) {
    add('soil.${d.id}.name', d.nameEn);
  }
  for (final d in grounds) {
    add('ground.${d.id}.name', d.nameEn);
    add('ground.${d.id}.mapName', d.mapNameEn);
    add('ground.${d.id}.bossName', d.bossNameEn);
  }
  for (final d in perks) {
    add('perk.${d.id}.name', d.nameEn);
  }
  for (final d in [...woodTrees, ...fishSpots]) {
    add('gather.${d.id}.name', d.nameEn);
  }
  for (final d in miningNodes) {
    add('mine.${d.id}.name', d.nameEn);
  }
  for (final d in [...pickaxes, ...axes, ...rods]) {
    add('tool.${d.id}.name', d.nameEn);
  }
  for (final m in maps) {
    add('map.${m.id}.name', m.nameEn);
    for (final z in m.zones) {
      add('zone.${z.nameEn}', z.nameEn);
    }
  }
  for (final r in regions) {
    add('region.${r.n}.name', r.nameEn);
    add('region.${r.n}.band', r.bandEn);
  }
  for (final d in [...monsters.values, heartDemon]) {
    add('monster.${d.id}.name', d.nameEn);
    add('mech.${d.mech?.specialNameEn}', d.mech?.specialNameEn);
  }
  for (final n in fixedBossSkills) {
    add('mech.$n', n);
  }
  for (final p in pets) {
    for (var i = 0; i < p.names.length; i++) {
      add('pet.${p.id}.name${i + 1}', p.names[i]);
    }
    add('pet.${p.id}.sig', p.sigNameEn);
    add('assist.${p.assist.nameEn}', p.assist.nameEn);
  }
  for (final f in furnaces) {
    add('furnace.${f.id}.name', f.nameEn);
  }
  for (final d in tribulations.values) {
    add('trib.${d.id}.name', d.nameEn);
    add('title.${d.title}', d.title);
  }
  for (final d in unlocks) {
    add('unlock.${d.id}.name', d.nameEn);
  }
  for (final d in lifeSkills) {
    add('skill.${d.id}.name', d.nameEn);
    add('title.${d.title}', d.title);
  }
  for (final c in pathChapters) {
    add('chapter.${c.n}.name', c.nameEn);
    add('chapter.${c.n}.realms', c.realmsEn);
    add('chapter.${c.n}.intro', c.introEn);
    add('chapter.${c.n}.outro', c.outroEn);
  }
  for (final a in achievements) {
    add('ach.${a.id}.name', a.nameEn);
    add('ach.${a.id}.goal', a.goalEn);
    add('ach.${a.id}.bonus', a.bonusEn);
    add('ach.${a.id}.needs', a.needsEn);
  }
  for (final t in titles) {
    add('title.${t.name}', t.name);
    add('titleBonus.${t.id}', t.bonusEn);
  }
  for (final m in mailTemplates.values) {
    add('mail.${m.id}.title', m.titleEn);
    add('mail.${m.id}.from', m.fromEn);
    add('mail.${m.id}.sender', m.senderEn);
    add('mail.${m.id}.body', m.bodyEn);
  }
  for (final r in rankSamples) {
    add('rankName.${r.nameEn}', r.nameEn);
  }
  for (final m in memories) {
    add('memory.${m.n}.title', m.titleEn);
    add('memory.${m.n}.line', m.lineEn);
  }
  return out;
}
