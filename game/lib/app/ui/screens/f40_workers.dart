// F40 Workers: a 1:1 port of design/screens/F40_Workers.dc.html (390 x 844). The village workshop
// courtyard, dimmed; header chips "2 / 2 busy" and "Offline 8 h cap"; the four worker cards (job,
// tool or furnace and queue, output and XP per hour, the action ring, › to reassign; locked slots
// say how to open them); the Life skills banner and one row per skill (level, XP bar, who runs it,
// › to its screen); the footer line.

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import 'life_common.dart';
import 'play_common.dart';

class F40Workers extends StatelessWidget {
  final GameController g;
  const F40Workers(this.g, {super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: g,
        builder: (context, _) {
          if (!g.ready) return const ColoredBox(color: K.rose3);
          final t = L10n.of(context);
          final sim = g.sim;
          final views = sim.workerViews;
          final open = sim.workerSlots;
          final busy = [for (final v in views) if (v.open && v.job != null) v].length;
          return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
            ...lifeBackdrop('grounds/ground00b_village_courtyard', dim: const Color(0x9E1E1016), bband: 120),
            ...lifeHeader(context, g, seal: '工匠', title: t.lfWorkersTitle, backLabel: t.lfBack),
            Positioned(right: 14, top: 14, child: pill([
              Glyph(CraftGlyphs.workers, size: 16),
              Text.rich(TextSpan(children: [
                TextSpan(text: t.lfBusyCount('$busy', '$open'), style: const TextStyle(color: K.goldEdge)),
                TextSpan(text: ' ${t.lfBusy}'),
              ]), style: baloo(12, color: K.cream, height: 1.2)),
            ], height: 22)),
            Positioned(right: 14, top: 40, child: pill([
              Glyph(CraftGlyphs.timer, size: 14),
              Text.rich(TextSpan(children: [
                TextSpan(text: '${t.lfOffline} '),
                TextSpan(text: t.lfHours('${(sim.offlineCapNow / 3600).round()}'), style: const TextStyle(color: K.goldEdge)),
                TextSpan(text: ' ${t.lfCap}'),
              ]), style: baloo(12, color: K.cream, height: 1.2)),
            ], height: 22)),
            for (var i = 0; i < views.length && i < 4; i++)
              Positioned(left: 10, right: 10, top: 70 + 76.0 * i, height: 70, child: _workerCard(context, t, views[i])),
            Positioned(left: 40, right: 40, top: 378, child: KitBanner(t.lfLifeSkills, fontSize: 15)),
            for (final (i, id) in const ['mining', 'alchemy', 'forging', 'woodcutting', 'fishing', 'cooking', 'farming'].indexed)
              Positioned(left: 10, right: 10, top: 428 + 52.0 * i, height: 48, child: _skillRow(context, t, id)),
            Positioned(left: 16, right: 16, top: 802, child: Text(t.lfWorkersFooter, textAlign: TextAlign.center,
                style: nunito(10, color: K.tanDim2, height: 1.25))),
            toastLane(g, top: 120),
          ]));
        },
      );

  // ------------------------------------------------------------------ worker cards
  Widget _workerCard(BuildContext context, L10n t, WorkerView v) {
    final sim = g.sim;
    final n = v.slot + 1;
    if (!v.open) {
      final last = v.slot == workerSlotDefs.length - 1;
      final d = workerSlotDefs[v.slot];
      final realmName = '${realmNameOf(d.realm)} ${d.level}';
      final realm = t.lfReachRealm(realmName);
      return Pressable(
        // the last row also opens with the Immortal Cave (a Shop · Featured offer, F50)
        onTap: () => last ? openShop(g, 'featured') : g.audio.sfx('ui_error'),
        sink: 0,
        semantics: last ? t.lfWorkerLockedCaveLabel('$n', realmName) : t.lfWorkerLockedLabel('$n', realmName),
        child: Opacity(opacity: .78, child: KitCard(padding: const EdgeInsets.symmetric(horizontal: 2), child: Row(children: [
          _ico(null, n, locked: true),
          const SizedBox(width: 6),
          Expanded(child: Transform.translate(offset: const Offset(0, -2), child: Column(mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start, children: [
            St(t.lfWorkerN('$n'), size: 13, color: K.tanDim2),
            const SizedBox(height: 1),
            Text(last ? t.lfWorker4Desc : v.slot == 1 ? t.lfWorker2Desc : t.lfWorker3Desc, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: nunito(9, color: K.dim, height: 1.25)),
            const SizedBox(height: 2),
            FitRow(children: [
              mini(realm, color: K.goldEdge),
              if (last) ...[const SizedBox(width: 4), mini(t.lfOrImmortalCave, kind: MiniKind.gold)],
            ]),
          ]))),
          const SizedBox(width: 6),
          const GoChevron(size: 36, dim: true),
        ]))),
      );
    }
    final j = v.job;
    final busy = j != null;
    String title, desc, out;
    String? icon;
    var ringColor = K.gold2;
    if (j == null) {
      title = t.lfWorkerN('$n');
      desc = t.lfWorkerIdleDesc;
      out = t.lfWorkerIdleOut;
    } else {
      final r = sim.jobRates(j);
      final q = t.lfQueueOf('${v.queue.length}', '$workerQueueMax');
      switch (j.skill) {
        case 'mining':
          final node = miningNode(j.id);
          title = '${lifeSkill('mining').name} · ${node.name}';
          desc = [sim.pickaxeDef.name + (sim.s.pickaxe > 0 ? ' −${(toolTimeStep * sim.s.pickaxe * 100).round()}%' : ''),
            j.rare ? t.lfRareYield : t.lfMainYield, if (v.queue.length > 1) q].join(' · ');
          out = t.lfPerHourOut(fmtK(r.perHour), itemName(node.ore), fmtK(r.xpPerHour));
          icon = pickaxeIcon(sim.s.pickaxe);
        case 'alchemy':
          final rc = alchemyRecipes[j.id]!;
          ringColor = K.lac1;
          title = '${lifeSkill('alchemy').name} · ${rc.name}';
          final next = v.queue.length > 1 ? v.queue[1] : null;
          desc = [t.lfFurnaceTime(fmtMultShort(sim.furnaceDef.timeMult)), if (j.target != null) '${j.done}/${j.target}',
            if (next != null) t.lfNextJob(_jobName(next))].join(' · ');
          out = t.lfPillsOut(fmtK(r.perHour), fmtK(r.xpPerHour), '${((r.success ?? 1) * 100).round()}');
          icon = 'items/drops/furnace_${sim.furnaceDef.id}';
        case 'woodcutting' || 'fishing': // v1.0 (sim/gathering.dart): tool, focus and queue, like Mining
          final node = gatherNode(j.id)!;
          final tool = sim.toolDefOf(j.skill);
          title = '${lifeSkill(j.skill).name} · ${node.name}';
          desc = [tool.name + (tool.tier > 0 ? ' −${(toolTimeStep * tool.tier * 100).round()}%' : ''),
            j.rare ? t.lfRareYield : t.lfMainYield, if (v.queue.length > 1) q].join(' · ');
          out = t.lfPerHourOut(fmtK(r.perHour), itemName(node.out), fmtK(r.xpPerHour));
          icon = toolIconOf(j.skill, tool.tier);
        case 'cooking': // v1.0 (sim/cooking.dart): count and the next job, like Alchemy
          final rc = cookRecipes[j.id]!;
          ringColor = K.lac1;
          title = '${lifeSkill('cooking').name} · ${rc.name}';
          final next = v.queue.length > 1 ? v.queue[1] : null;
          desc = [if (j.target != null) '${j.done}/${j.target}', t.lfBurnShort(fmtPctWhole(sim.cookBurnChance(rc))),
            if (next != null) t.lfNextJob(_jobName(next))].join(' · ');
          out = t.lfPerHourOut(fmtK(r.perHour), rc.name, fmtK(r.xpPerHour));
          icon = items[rc.id]?.icon;
        default:
          final rc = forgeRecipe(j.id)!;
          title = '${lifeSkill('forging').name} · ${itemName(rc.id)}';
          desc = [if (j.target != null) '${j.done}/${j.target}', if (v.queue.length > 1) q].join(' · ');
          out = t.lfCraftsOut(fmtK(r.perHour), fmtK(r.xpPerHour));
          icon = 'screens/skill_forging';
      }
    }
    final secs = v.actionSeconds ?? 0, left = v.actionLeft ?? 0;
    final route = switch (j?.skill) { 'forging' => LifeRoutes.forgeTab('craft'), final k? => LifeRoutes.of(k) ?? LifeRoutes.mining, _ => LifeRoutes.mining };
    final card = Row(children: [
      _ico(icon, n),
      const SizedBox(width: 6),
      Expanded(child: Transform.translate(offset: const Offset(0, -2), child: Column(mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start, children: [
        FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: St(title, size: 13)), // "Alquimia · Píldora de ..." ran under the timer
        const SizedBox(height: 2),
        Text(desc, maxLines: 1, overflow: TextOverflow.ellipsis, style: nunito(9, color: K.muted, height: 1.25)),
        const SizedBox(height: 2),
        Text(out, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: baloo(10.5, color: K.jadeBar1).copyWith(shadows: KOutline.thin)),
      ]))),
      if (busy) ...[
        const SizedBox(width: 6),
        ProgressRing(size: 46, disc: 19, r: 17, w: 4, value: secs <= 0 ? 0 : 1 - left / secs, color: ringColor,
            child: St.thin(fmtClock(t, left), size: left >= 60 ? 10 : 11, color: j.skill == 'alchemy' || j.skill == 'cooking' ? K.hpText : K.goldEdge)),
      ],
      const SizedBox(width: 6),
      const GoChevron(size: 36),
    ]);
    return Pressable(
      onTap: () => lifeOpen(context, g, route),
      sink: 0,
      semantics: busy ? t.lfWorkerBusyLabel('$n', title, out) : t.lfWorkerIdleLabel('$n'),
      child: KitCard(selected: v.slot == 0 && busy, padding: const EdgeInsets.symmetric(horizontal: 2), child: card),
    );
  }

  String _jobName(Job j) => switch (j.skill) {
        'mining' => miningNode(j.id).name,
        'alchemy' => alchemyRecipes[j.id]!.name,
        'woodcutting' || 'fishing' => gatherNode(j.id)?.name ?? j.id,
        'cooking' => cookRecipes[j.id]?.name ?? j.id,
        _ => itemName(j.id),
      };

  /// `.ws .ico`: rarity frame 50 px, icon 34 px at 8,8, the slot number disc at -5,-5.
  Widget _ico(String? icon, int n, {bool locked = false}) => SizedBox(width: 50, height: 50, child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: KitImage(Art.ui(icon == null ? 'kit/rarity/slot_empty' : 'kit/rarity/rarity_spirit'))),
        if (icon != null) Positioned(left: 8, top: 8, width: 34, height: 34, child: KitImage(Art.ui(icon))),
        if (locked) Positioned(left: 14, top: 14, child: KitImage(Art.ui('kit/map/lock_badge'), width: 24, height: 24)),
        Positioned(left: -5, top: -5, child: Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: K.rose, width: 1.5),
            gradient: RadialGradient(center: const Alignment(-.3, -.4), radius: .9, stops: const [0, .6, 1],
                colors: locked ? const [K.tanDim2, Color(0xFF8A6A50), Color(0xFF4A2A16)] : const [K.gold1, K.goldRim, K.roseRim]),
          ),
          child: Text('$n', style: baloo(10.5, color: locked ? K.cream : K.rose, height: 1)),
        )),
      ]));

  // ------------------------------------------------------------------ skill rows
  Widget _skillRow(BuildContext context, L10n t, String id) {
    final sim = g.sim;
    final core = lifeSkills.where((k) => k.id == id).firstOrNull;
    final name = core?.name ?? t.lfFarming;
    final lvl = sim.skillLevel(id);
    final into = sim.skillXpInto(id), next = sim.skillXpToNext(id);
    final slots = sim.slotsOf(id);
    final farming = id == 'farming';
    final fields = farming && sim.fieldsUnlocked ? sim.fieldsReadyCount : null; // Spirit Fields (sim/fields.dart): no worker slot
    final whoText = slots.isNotEmpty ? t.lfWorkerN('${slots.first + 1}') : fields != null ? t.lfFieldsReady('$fields') : t.lfIdle;
    final who = slots.isNotEmpty
        ? mini(whoText, kind: MiniKind.gold)
        : fields != null
            ? mini(whoText, kind: MiniKind.jade, size: 9.5, padding: const EdgeInsets.fromLTRB(5, 0.5, 5, 0.5))
            : mini(whoText, color: K.dim);
    // every skill has its screen (v1.0); Farming opens with the Spirit Fields, the others say when they open
    final route = id == 'farming' ? (sim.fieldsUnlocked ? LifeRoutes.fields : null) : LifeRoutes.of(id);
    final lock = id == 'farming' ? null : sim.skillLockReason(id);
    return Pressable(
      sink: 0,
      onTap: () {
        if (lock != null) return lifeToast(g, t.lfSkillOpensAt(name, lock));
        if (route != null) return lifeOpen(context, g, route);
        lifeToast(g, t.lfSkillOpensAt(name, t.lfReachRealm(realms[4].name)));
      },
      semantics: t.lfSkillRowLabel(name, '$lvl', whoText),
      child: KitCard(padding: const EdgeInsets.symmetric(horizontal: 2), child: Row(children: [
        Padding(padding: EdgeInsets.only(top: id == 'forging' ? 4 : 0),
            child: KitImage(Art.ui(skillIcon(sim, id)), width: 30, height: 30, dropShadow: const Offset(0, 2), dropColor: K.shadow)),
        const SizedBox(width: 5),
        SizedBox(width: 80, child: St(name, size: 13)),
        const SizedBox(width: 5),
        SizedBox(width: 36, child: St.thin(t.lfLv('$lvl'), size: 12, color: K.goldEdge, align: TextAlign.center)),
        const SizedBox(width: 5),
        SizedBox(width: 52, child: thinBar(next <= 0 ? 1 : into / next, height: 9,
            fill: farming ? const [K.jadeBar1, K.jadeBar2, K.jade3] : null)),
        const SizedBox(width: 5),
        Expanded(child: Align(alignment: Alignment.centerRight, child: who)),
        const SizedBox(width: 5),
        Stack(clipBehavior: Clip.none, children: [
          const GoChevron(size: 28),
          if (fields != null && fields > 0)
            Positioned(right: -3, top: -9, child: Container(
              constraints: const BoxConstraints(minWidth: 18),
              height: 18,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              alignment: Alignment.center,
              decoration: BoxDecoration(gradient: KGrad.badge, borderRadius: BorderRadius.circular(9), border: Border.all(color: K.white, width: 2),
                  boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5)]),
              child: Text('$fields', style: baloo(11, height: 1)),
            )),
        ]),
      ])),
    );
  }
}
