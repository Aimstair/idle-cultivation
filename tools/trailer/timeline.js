// The animated trailer's timeline (store/trailer/SCRIPT.md, the approved storyboard): for each cut, the shots
// (storyboard panels) with their global times and local event times, the transitions between them, the
// full-frame flashes and fades, and the sound cues. Shared by the frame renderer (video.html + anim.js) and the
// audio build (tools/trailer/video.js writes the cues to JSON for tools/audio/build_trailer.py), so picture and
// sound read the same numbers.
//
// Times are seconds. A shot draws at local time lt = T - (base ?? t0); ev holds its beats in local seconds, so
// the 15 s cutdown reuses the same shot code with tighter beats. Cues: [time, sound id, gain dB, pan, options]
// (options: rate = playback speed, from = start offset into the file, len = max length, fin / fout = fades;
// up = upbeat mix only, orch = orchestral mix only, amb = an ambience bed on its own bus that does not duck the music).
// The 'livelier' pass (2026-10-27) added the U() / AMB() cues: a whoosh or swish on every cut, wipe, whip pan and
// text slam, a plate hit with a sub drop on each headline plate, sparkles on number pops, ticks while numbers count,
// and an ambience bed per scene.
/* eslint-disable no-unused-vars */
const FPS = 30;
const U = (o = {}) => Object.assign({ up: 1 }, o);
const AMB = (o = {}) => Object.assign({ up: 1, amb: 1 }, o);

const BOSS30 = { dim: [0, .35], band: [.15, .6], glow: [.5, .9], sil: [.6, .6], rise: [.6, 1.2], col: [1.5, .6], plate: [1.9, .35], seal: 2.3, head: 1.95 };
const BOSS15 = { dim: [0, .2], band: [0, .45], glow: [.15, .6], sil: [.2, .4], rise: [.2, .9], col: [.85, .45], plate: [1.15, .3], seal: 1.5, head: 1.2 };

const CUTS = {
  30: {
    dur: 30,
    shots: [
      { id: 'P01', t0: 0.0, t1: 1.5, ev: { sub: .2, brush: [[.35, .75], [.75, 1.15]], punch: 1.28 } },
      { id: 'P02', t0: 1.5, t1: 3.0, ev: { sub: -9, brush: [[-9, -8], [-9, -8], [.12, .45], [.5, .75]], pop: .75 } },
      { id: 'P03', t0: 3.0, t1: 4.0, ev: { sub: .1, eyes: .13, glint: .55 } },
      { id: 'P04', t0: 4.0, t1: 5.0, ev: { sub: -9 } },
      { id: 'P05', t0: 5.0, t1: 6.0, ev: { sub: .28, punch: .87 } },
      { id: 'P06', t0: 6.0, t1: 7.0, ev: { words: [.03, .1, .17, .36] } },
      { id: 'P07', t0: 7.0, t1: 8.5, ev: { plate: .1, seal: .28, taps: [[.38, '+3'], [.62, '+3'], [.86, '+31'], [1.06, '+3'], [1.26, '+31']] } },
      { id: 'P08', t0: 8.5, t1: 10.0, ev: { plate: -9, seal: -9, taps: [[.05, '+31'], [.25, '+128'], [.42, '+128'], [.57, '+128'], [.7, '+128'], [.82, '+1.2K'], [.92, '+128'], [1.0, '+1.2K'], [1.08, '+1.2K'], [1.16, '+1.2K!']] } },
      { id: 'P09', t0: 10.0, t1: 11.5, ev: { plate: .03, seal: .14, stamps: [.25, .75, 1.25] } },
      { id: 'P10', t0: 11.5, t1: 13.0, ev: { stamps: [.25, .75] } },
      { id: 'P11', t0: 13.0, t1: 15.0, ev: { plate: .08, seal: .24, fire: [.25, .4, .55], death: 1.35, charge: 1.5 } },
      { id: 'P12', t0: 15.0, t1: 17.0, ev: { vine: .15, root: .38, heron: .55, loot: .72, arrive: [1.3, 1.4, 1.5, 1.58], strip: 1.62, dim: 1.82 } },
      { id: 'P13', t0: 17.0, t1: 18.5, base: 17.0, ev: BOSS30 },
      { id: 'P14', t0: 18.5, t1: 20.5, base: 17.0, ev: BOSS30 },
      { id: 'P15', t0: 20.5, t1: 22.0, ev: { hit: .6, head: .4 } },
      { id: 'P16', t0: 22.0, t1: 23.5, ev: { plate: .08, seal: .24, hits: [.22, .82], iron: .55 } },
      { id: 'P17', t0: 23.5, t1: 25.0, ev: { plate: .08, seal: .24, gains: [.3, .42, .54, .66, .78, .9, 1.0] } },
      { id: 'P18', t0: 25.0, t1: 30.0, ev: { icon: .2, seal: .6, title: .8, tag: 1.4, cta: 2.0, badge: 2.3 } },
    ],
    // transitions into a shot (at = its t0): pre = seconds drawn before the cut, post = after
    trans: [
      { to: 'P07', type: 'ink', dir: -1, pre: .45, post: .35, rest: true },
      { to: 'P11', type: 'whip', pre: .15, post: .15 },
      { to: 'P12', type: 'whip', pre: .12, post: .12 },
      { to: 'P13', type: 'dissolve', pre: .15, post: .15 },
      { to: 'P16', type: 'diag', pre: .2, post: .12 },
      { to: 'P17', type: 'dissolve', pre: .15, post: .22, seam: true },
      { to: 'P18', type: 'ink', dir: 1, pre: .3, post: .35 },
    ],
    // full-frame flashes and fades: [t0, t1, colour, kind] (kind 'env' = in .1 / hold / out given)
    fx: [
      { t0: 0, t1: .2, col: '#000', a: 1, shape: 'out' },
      { t0: 3.0, t1: 3.067, col: '#000', a: 1, shape: 'hold' },
      { t0: 3.067, t1: 3.4, col: '#C21E10', a: .55, shape: 'out', blend: 'screen' },
      { t0: 4.0, t1: 4.067, col: '#FFF', a: 1, shape: 'hold' },
      { t0: 4.78, t1: 5.45, col: '#FFF', a: 1, shape: 'env', in: .1, out: .32 },
      { t0: 9.967, t1: 10.1, col: '#E8FFF6', a: .95, shape: 'env', in: .033, out: .066 },
      { t0: 11.467, t1: 11.567, col: '#FFFFFF', a: 1, shape: 'env', in: .033, out: .033 },
      { t0: 29.8, t1: 30.0, col: '#000', a: 1, shape: 'in' },
    ],
    cues: [
      // hook: the score carries the guqin and choir (trl_score_30s)
      [2.25, 'prg_qi_full', -10, .2],
      // betrayal: the music cuts out at 3.0
      [3.05, 'cast_metal', -5, .25, { rate: .75 }],
      [3.0, 'trl_wind', -9, 0],
      [4.0, 'prg_fail_crack', -1, 0],
      [4.0, 'shield_break', -2, .1],
      [4.02, 'hit_crit', -8, 0, { rate: .7 }],
      // waking
      [5.0, 'amb_village', -15, 0, { len: 1.25, fin: .5, fout: .3, orch: 1 }],
      [5.3, 'trl_breath', -12, 0],
      [6.55, 'trl_whoosh', -9, -.4],
      // cultivate
      [7.12, 'prg_meditate_start', -6, 0],
      [7.28, 'ui_stamp', -6, -.3],
      ...[.38, .62, .86, 1.06, 1.26].map((t) => [7 + t, 'tap_qi', -5, .1]),
      ...[.05, .25, .42, .57, .7, .82, .92, 1.0, 1.08, 1.16].map((t, i) => [8.5 + t, 'tap_qi', -6 + i * .3, i % 2 ? .15 : -.1, { rate: 1 + i * .035 }]),
      [8.6, 'prg_bt_charge', -6, 0],
      [9.62, 'prg_qi_full', -4, 0],
      // breakthrough: a thunder crack and a stamp on each seal
      [10.14, 'ui_stamp', -8, -.3],
      ...[10.25, 10.75, 11.25].map((t, i) => [t, 'trib_thunder_small', -6 + i, (i - 1) * .3]),
      ...[10.25, 10.75, 11.25].map((t) => [t + .06, 'ui_stamp', -3, 0]),
      [11.47, 'trib_thunder_small', -5, 0],
      [11.81, 'ui_stamp', -3, 0],
      [12.25, 'trib_thunder_big', -4, 0],
      [12.25, 'prg_bt_flash', -4, 0],
      [12.27, 'prg_bt_release', -6, 0],
      [12.31, 'ui_stamp', -1, 0],
      [12.85, 'trl_whoosh', -6, .4],
      // battle
      [13.22, 'ui_stamp', -8, -.3],
      ...[.25, .4, .55].map((t, i) => [13 + t, 'cast_metal', -6 - i, -.3]),
      ...[.5, .65].map((t) => [13 + t, 'hit_metal', -6, .4]),
      [13.8, 'hit_crit', -3, .4],
      [13.8, 'hit_metal', -6, .4],
      [14.35, 'enemy_death', -8, .5],
      [14.5, 'atk_heavy', -6, .5],
      [14.88, 'trl_whoosh', -8, .4],
      [15.15, 'cast_wood', -5, .1],
      [15.38, 'hit_wood', -6, .2],
      [15.55, 'hit_metal', -9, .6],
      [15.7, 'enemy_death', -6, .6],
      [15.74, 'loot_earth', -7, .5],
      ...[1.3, 1.4, 1.5, 1.58].map((t, i) => [15 + t, 'gain_arrive', -2 - i, .6]),
      [16.62, 'ui_stamp', -5, -.2],
      // boss: the stinger's gong lands at 19.3 with the 首領 seal; the score ducks under it
      [17.05, 'stg_boss_intro', -1, 0],
      [18.5, 'boss_roar_beast', -5, 0],
      [20.5, 'atk_heavy', -6, -.3],
      [20.6, 'trl_whoosh', -6, -.2, { rate: .8 }],
      [21.1, 'hit_crit', -2, 0],
      [21.1, 'hit_metal', -4, .1],
      [21.1, 'trib_thunder_big', -4, 0],
      [21.86, 'trl_whoosh', -10, .3],
      // grow
      [22.0, 'amb_fire', -16, .4, { len: 1.6, fin: .2, fout: .4, orch: 1 }],
      [22.24, 'ui_stamp', -8, -.3],
      ...[.22, .82].map((t) => [22 + t, 'forge_hammer', 5, -.35]),
      [22.32, 'loot_immortal', -5, -.3],
      [22.4, 'stg_rare_drop', -9, -.2],
      [22.9, 'forge_success', -4, -.3],
      [22.55, 'ui_stamp', -7, .4],
      [23.55, 'stg_offline', -5, 0],
      ...[.3, .42, .54, .66, .78, .9, 1.0].map((t, i) => [23.5 + t + .3, i % 3 === 2 ? 'ui_coin' : 'gain_arrive', -4, (i % 2 ? .4 : -.4)]),
      [24.72, 'trl_whoosh', -9, -.3],
      // end card
      [25.25, 'map_gong', 0, 0],
      [25.6, 'ui_stamp', -4, -.2],
      [27.15, 'ui_stamp', -8, 0],
      // ---- livelier (upbeat mix): the hook's calligraphy, punch-ins, the cut to the close-up, 天下第一 lands
      [0.35, 'trl_brush', -8, -.2, U()], [0.75, 'trl_brush', -9, .2, U()], [1.25, 'trl_swish', -9, .1, U()],
      [1.62, 'trl_brush', -9, -.2, U()], [2.0, 'trl_brush', -9, .2, U()], [2.25, 'trl_sparkle', -10, .3, U()],
      // betrayal: a reversed whoosh into the stab, the blade's glint, a reversed whoosh into the waking
      [2.3, 'trl_whoosh_in', -10, 0, U()], [3.55, 'trl_swish', -12, .3, U()], [4.3, 'trl_whoosh_in', -12, 0, U()],
      // waking: birds at the hut, the punch-in, the cut, "But I remember everything" slams in word by word
      [5.0, 'amb_village', -17, 0, AMB({ len: 5.0, fin: .4, fout: .6 })], [5.85, 'trl_swish', -10, -.2, U()],
      [5.95, 'trl_whoosh', -11, .3, U()], [6.03, 'trl_swish', -11, .2, U()], [6.17, 'trl_swish', -13, -.2, U()], [6.36, 'trl_plate_hit', -13, 0, U()],
      // CULTIVATE: the plate, the qi hum, a sparkle on each Qi number, ticks while the time-lapse counts up
      [7.1, 'trl_plate_hit', -5, 0, U()], [7.0, 'trl_qi_hum', -12, 0, AMB({ fin: .3, fout: .5 })],
      ...[[7.86, -12], [8.26, -12], [8.75, -11], [9.32, -9], [9.66, -6]].map(([t, db], i) => [t, 'trl_sparkle', db, i % 2 ? -.3 : .3, U()]),
      [8.55, 'trl_ticks', -12, -.2, U()], [9.1, 'trl_ticks', -11, .2, U()],
      // BREAK THROUGH: the ink wipe, the plate, a thunder rumble bed, a reversed whoosh into the white-out
      [9.55, 'trl_whoosh', -11, -.3, U()], [10.03, 'trl_plate_hit', -5, 0, U()], [10.0, 'trl_rumble', -8, 0, AMB({ len: 3.0, fout: .6 })],
      [10.77, 'trl_whoosh_in', -12, 0, U()], [11.47, 'trl_sparkle', -9, 0, U()],
      // MASTER COMBAT ARTS: the plate, bamboo then the moonlit lake, sparkles on the damage numbers, ticks on the counter
      [13.08, 'trl_plate_hit', -5, 0, U()], [13.0, 'amb_bamboo', -16, 0, AMB({ len: 2.1, fin: .2, fout: .3 })], [15.0, 'amb_lake_night', -15, 0, AMB({ len: 2.0, fin: .2, fout: .3 })],
      [13.53, 'trl_sparkle', -11, .5, U()], [13.68, 'trl_sparkle', -11, .2, U()], [13.83, 'trl_sparkle', -7, .4, U()],
      [15.44, 'trl_sparkle', -9, .3, U()], [15.55, 'trl_sparkle', -11, .6, U()], [16.3, 'trl_ticks', -11, .5, U()],
      // the boss: a reversed whoosh into the dissolve, wind and thunder at Thunder Peak, the hawk's screech as it
      // bursts into colour, the DEFEAT LEGENDARY BOSSES plate, a sparkle on 42.7K
      [16.3, 'trl_whoosh_in', -11, 0, U()], [17.0, 'amb_storm', -13, 0, AMB({ len: 4.2, fin: .3, fout: .5 })],
      [18.5, 'trl_hawk_screech', -5, .1, U()], [18.95, 'trl_plate_hit', -5, 0, U()], [21.2, 'trl_sparkle', -7, .3, U()],
      // GROW STRONGER / EVEN WHILE YOU SLEEP: the plates, forge fire, the dissolve, night crickets into a dawn chime, ticks
      [22.08, 'trl_plate_hit', -6, 0, U()], [22.0, 'amb_fire', -15, .4, AMB({ len: 1.6, fin: .2, fout: .4 })],
      [23.35, 'trl_whoosh', -11, .2, U()], [23.58, 'trl_plate_hit', -6, 0, U()], [23.5, 'trl_crickets', -14, 0, AMB()],
      [23.8, 'trl_ticks', -12, -.2, U()], [24.3, 'trl_ticks', -13, .2, U()], [24.45, 'trl_dawn_chime', -10, 0, U()],
      // end card: the title lands, the tagline, the call to action, the badge
      [25.75, 'trl_swish', -10, 0, U()], [25.8, 'trl_plate_hit', -9, 0, U()], [26.4, 'trl_swish', -13, .2, U()],
      [26.95, 'trl_swish', -11, -.1, U()], [27.3, 'trl_sparkle', -9, 0, U()],
    ],
    score: 'trl_score_30s',
  },
  15: {
    dur: 15,
    shots: [
      { id: 'P02', t0: 0.0, t1: 1.6, ev: { sub: .06, brush: [[.1, .38], [.32, .6], [.62, .92], [.96, 1.18]], pop: 1.18 } },
      { id: 'P03', t0: 1.6, t1: 2.3, ev: { sub: .03, eyes: .1, glint: .4 } },
      { id: 'P04', t0: 2.3, t1: 3.0, ev: { sub: -9 } },
      { id: 'P05', t0: 3.0, t1: 3.5, ev: { sub: null, punch: .37 } },
      { id: 'P06', t0: 3.5, t1: 5.0, ev: { words: [.03, .1, .17, .36] } },
      { id: 'P09', t0: 5.0, t1: 6.4, ev: { plate: .02, seal: .12, stamps: [.22, .56, .9] } },
      { id: 'P10', t0: 6.4, t1: 8.0, ev: { stamps: [.2, .6] } },
      { id: 'P13', t0: 8.0, t1: 9.0, base: 8.0, ev: BOSS15 },
      { id: 'P14', t0: 9.0, t1: 10.5, base: 8.0, ev: BOSS15 },
      { id: 'P15', t0: 10.5, t1: 12.0, ev: { hit: .5, head: .3 } },
      { id: 'P18', t0: 12.0, t1: 15.0, ev: { icon: .1, seal: .3, title: .4, tag: .7, cta: 1.0, badge: 1.2 } },
    ],
    trans: [
      { to: 'P09', type: 'ink', dir: -1, pre: .4, post: .3, rest: true },
      { to: 'P13', type: 'whip', pre: .14, post: .14 },
      { to: 'P18', type: 'ink', dir: 1, pre: .3, post: .3 },
    ],
    fx: [
      { t0: 0, t1: .15, col: '#000', a: 1, shape: 'out' },
      { t0: 1.6, t1: 1.667, col: '#000', a: 1, shape: 'hold' },
      { t0: 1.667, t1: 1.95, col: '#C21E10', a: .55, shape: 'out', blend: 'screen' },
      { t0: 2.3, t1: 2.367, col: '#FFF', a: 1, shape: 'hold' },
      { t0: 2.82, t1: 3.3, col: '#FFF', a: 1, shape: 'env', in: .08, out: .22 },
      { t0: 6.367, t1: 6.467, col: '#FFFFFF', a: 1, shape: 'env', in: .033, out: .033 },
      { t0: 14.8, t1: 15.0, col: '#000', a: 1, shape: 'in' },
    ],
    cues: [
      [1.12, 'prg_qi_full', -10, .2],
      [1.62, 'cast_metal', -5, .25, { rate: .75 }],
      [1.6, 'trl_wind', -10, 0],
      [2.3, 'prg_fail_crack', -1, 0],
      [2.3, 'shield_break', -2, .1],
      [2.32, 'hit_crit', -8, 0, { rate: .7 }],
      [3.0, 'trl_breath', -13, 0],
      [4.5, 'trl_whoosh', -9, -.4],
      [5.12, 'ui_stamp', -8, -.3],
      ...[5.22, 5.56, 5.9].map((t, i) => [t, 'trib_thunder_small', -6 + i, (i - 1) * .3]),
      ...[5.22, 5.56, 5.9].map((t) => [t + .06, 'ui_stamp', -3, 0]),
      [6.37, 'trib_thunder_small', -5, 0],
      [6.66, 'ui_stamp', -3, 0],
      [7.0, 'trib_thunder_big', -4, 0],
      [7.0, 'prg_bt_flash', -4, 0],
      [7.02, 'prg_bt_release', -6, 0],
      [7.06, 'ui_stamp', -1, 0],
      [7.86, 'trl_whoosh', -6, .4],
      [8.05, 'stg_boss_intro', -1, 0, { from: .8 }],
      [8.85, 'boss_roar_beast', -5, 0],
      [10.5, 'atk_heavy', -6, -.3],
      [10.55, 'trl_whoosh', -6, -.2, { rate: .8 }],
      [11.0, 'hit_crit', -2, 0],
      [11.0, 'hit_metal', -4, .1],
      [11.0, 'trib_thunder_big', -4, 0],
      [11.72, 'trl_whoosh', -9, -.3],
      [12.15, 'map_gong', 0, 0],
      [12.3, 'ui_stamp', -4, -.2],
      [13.15, 'ui_stamp', -8, 0],
      // ---- livelier (upbeat mix)
      ...[.1, .32, .62, .96].map((t, i) => [t, 'trl_brush', -8 - (i % 2), i % 2 ? .2 : -.2, U()]), [1.18, 'trl_sparkle', -10, .3, U()],
      [0.9, 'trl_whoosh_in', -10, 0, U()], [2.0, 'trl_swish', -12, .3, U()], [2.3, 'trl_whoosh_in', -12, 0, U()],
      [3.0, 'amb_village', -17, 0, AMB({ len: 2.0, fin: .3, fout: .5 })], [3.35, 'trl_swish', -10, -.2, U()], [3.45, 'trl_whoosh', -11, .3, U()],
      [3.53, 'trl_swish', -11, .2, U()], [3.67, 'trl_swish', -13, -.2, U()], [3.86, 'trl_plate_hit', -13, 0, U()],
      [5.02, 'trl_plate_hit', -5, 0, U()], [5.0, 'trl_rumble', -8, 0, AMB({ len: 3.0, fout: .6 })], [5.67, 'trl_whoosh_in', -12, 0, U()], [6.37, 'trl_sparkle', -9, 0, U()],
      [8.0, 'amb_storm', -13, 0, AMB({ len: 3.2, fin: .2, fout: .5 })], [8.85, 'trl_hawk_screech', -5, .1, U()], [9.2, 'trl_plate_hit', -5, 0, U()],
      [11.1, 'trl_sparkle', -7, .3, U()],
      [12.35, 'trl_swish', -10, 0, U()], [12.4, 'trl_plate_hit', -9, 0, U()], [12.7, 'trl_swish', -13, .2, U()], [12.95, 'trl_swish', -11, -.1, U()], [13.2, 'trl_sparkle', -9, 0, U()],
    ],
    score: 'trl_score_15s',
  },
};

if (typeof module !== 'undefined') module.exports = { FPS, CUTS };
