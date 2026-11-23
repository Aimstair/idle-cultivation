# M1 Alpha: Technical Plan

> **Status:** draft for the user's review, 2026-10-21. M1 starts only after the user signs off the final-look boards and says go (CLAUDE.md standing rule).
> **Inputs:** [07-Roadmap](07-Roadmap.md) (M1), [02-Systems](02-Systems.md), [03-Economy](03-Economy.md), [05-Monetization](05-Monetization.md), [06-Tech](06-Tech.md), [content/00-Registry](content/00-Registry.md) (names and unlocks), [content/14-UI-Tutorial](content/14-UI-Tutorial.md) (boards F01–F71), [design/screens/VESSEL-V2.md](design/screens/VESSEL-V2.md), [Balancing.xlsx](Balancing.xlsx) + `tools/balancing/`.
> **Starting point:** the M0 prototype in `game/`: a pure-Dart core (`lib/core/data.dart`, `model.dart`, `sim.dart`, 9 tests), the Flutter app in `lib/app/`, a Flame battle stage, and shared_preferences saves.

---

## 1. Scope

**Goal (07-Roadmap):** a complete core loop, playable end to end by the user and a small tester group through **Google Play internal testing**. It is not public.
**Content ceiling:** Golden Core 9. The GC → NS gate shows "The path beyond opens in v1.0". So M1 covers **life 1 to the GC peak, rebirth, then life 2 to the GC peak**. That is about 4 typical days, which fits the exit criterion of "the first week of play (accelerated)".

### 1.1 In M1
| Area | What ships | Boards |
|---|---|---|
| **Vessel Model v2** | No cap. Max grows at 25% once the pool is full. Fixed costs per level (`0.8 × cap(R,L)`) and per gate (`cap(R,9)`), paid from current. Chained breakthroughs. Not enough = failure plus an injury. **Tap = 1 s of rate**, at most 10/s. *Hold to auto-tap* at 5/s. **No affordability indicator anywhere** | F01, F02, F03–F08 (as amended by VESSEL-V2) |
| Qi realms | MO → QC → QS → FE → GC (realms 1–5): pill gates, success roll + Insight pity, chance pills spent on a failed roll | F03–F08 |
| Tribulation I | Three-Strike Lightning (FE → GC) | F21, F22 |
| Body track | Copper Skin → Iron Bone → Silver Marrow, 3 exercises + mastery, Medicinal Bath, Purple Cloud Bath, Internal Injury | F02, F05 |
| Activities | Battle / Meditate / Train, the default routine, **Routines** (FE 1, up to 3 steps, "Grind & Grow" preset) | F10, F60, F69 |
| Combat | Maps 1–8 (24 zones, 8 bosses, 10-min respawn), 20 wins per zone, combat settings (retreat/resume, Qi floor, Healing Pill auto-use 40%), D1 Spirit Vein Cave + its ad/Jade entries | F10–F18 |
| World | World map, Region maps 1–3, Stage maps 1–8, Meditate/Train filters | F12–F15 |
| Cultivation Grounds | Humble Hut, Village Courtyard + the 8 from maps 1–8 (multipliers, element match, min realm) | F14, F70 |
| Gear | Sword (Jian, Saber, Greatsword, Twin Swords) + Robe/Bracers/Boots + Talisman/Ring/Pendant (Pendant at QS 1), rarities, affixes, enhance +1…+15, salvage + auto-salvage, bag 100 (+Jade slots) | F30–F34 |
| Sword Pavilion | MO 5 base stock, QS 1 rotating stock, Jade refresh | F53 |
| Techniques | The 1 method + 2 combat arts tagged M1 in content/06-Techniques; cooldown medallions; VFX from `art/vfx/recipes/` | F33, F10 |
| Life skills | Workers (1 slot, 2nd at FE 1, +1 Immortal Cave), **Mining**, **Alchemy** (gate pills, healing/mending pills, baths), **Forge** (enhance, salvage; crafting per 08-Life-Skills) | F40–F43, F45–F47 |
| Rebirth | Qi + Body stacking multipliers, preview, hold-2-s confirm, ~6 s jackpot animation, **life/eternal save split** | F23 |
| Onboarding | Character creation (M/F, 7 dyes, name), Tutorial 1–6 (tap), unlock cards, ground cards, contextual tips | F63, F64, F69, F70, F71 |
| Shell | Hub rails (M2 entries hidden), Menu, Settings, toasts, offline return | F01, F66, F67, F71, F61 |
| Monetization | All 6 rewarded placements, all IAPs (Remove Ads, Starter Pack, Monthly Card, Immortal Cave, 5 Jade packs + first-buy ×2), the Jade shop (Auto-Breakthrough 300 Jade, dungeon entry, Pavilion refresh, speed-ups, bag slots) | F50–F52, F57 |
| **Auto-Breakthrough** | A permanent toggle bought with Jade. Attempts levels 1–8 (Qi + body) online and offline, **only when current ≥ cost**. Never gates or tribulations | F57, F67 |
| Services | Firebase Analytics + Crashlytics + Remote Config; local notifications; **Supabase anonymous auth + Google link + cloud save (pulled forward from M2, see §4)**; account deletion | F67 (Account) |
| Game feel | Breakthrough flashes, loot bursts by rarity, number tick-ups, offline chest reveal, rebirth jackpot | — |
| Audio | The M1 subset of the 104 synthesised files, converted to OGG | — |
| Localization | **English only**, but every string goes through ARB from day one (`flutter gen-l10n`) | — |

### 1.2 Deferred
| Deferred | To | Note |
|---|---|---|
| Realms 6–8, Tribulations II–IV, maps 9–17, D2–D5, Trial Tower (F19) | M2 | |
| Karma perk tree (F24), Steady Palm | M2 | Rebirth in M1 gives the multipliers only |
| Pets (F37/F38), Spirit Fields + Farming (F44), Woodcutting, Fishing, Cooking | M2 | Hub rail icons hidden until their unlock |
| Daily quests, weekly chest, achievements (F54/F55) | M2 | The daily chest ad lives in the Shop, so it stays in M1 |
| Leaderboards (F56), Mail (F68), Memory Fragments journal (F65), opening cutscene (F62) | M2 | Tutorial "Memory Fragment I" becomes a toast only |
| Robe sets, auras, sword trails, frames; opening event (Opening of the Mountain Gate) + Fortune Wheel | M2 (launch) | Wheel needs the BE/NL region check and the Play/IARC random-item disclosure ([05-Monetization](05-Monetization.md)) |
| Cosmetics shop (F35), Loadouts | M2 | **Registry says Loadouts are M1 at FE 1, but 07-Roadmap puts them in M2.** Recommended: M2. See §10 |
| 4 more languages, text size XL, colour-blind palettes | M2 | |
| iOS, Sign in with Apple, StoreKit | M3 | |
| BigNum | M2 (before NS) | `double` holds the Mortal Plane through GC easily (max ~1e8). Introduce `BigNum` behind a typedef before realm 6 |

---

## 2. Architecture

### 2.1 Principles kept from M0 / 06-Tech
- **`lib/core` stays pure Dart** (no Flutter imports, enforced by a test that scans the imports). Fixed **100 ms** step, deterministic, with the seeded RNG stored in the save.
- The **simulation is separate from presentation**: the UI sends actions; the core emits `SimEvent`s; the app routes them to overlays, audio, analytics and notifications.
- **Split state** (06-Tech principle 6): `life` (reset by Rebirth) and `eternal` (purchases, Jade-shop owns, rebirth multipliers, first-buy flags, settings-like flags). Add `plane` in M3.

### 2.2 Target layout
```
game/
  lib/
    core/                          # pure Dart
      content/                     # const tables, one file per content doc (§3)
      balance/balance.g.dart       # GENERATED from Balancing.xlsx Inputs (§3.2)
      balance/tunables.dart        # Remote-Config-overridable subset, defaults from balance.g.dart
      state/life.dart  eternal.dart  game_state.dart
      state/save_codec.dart        # JSON <-> state, checksum
      state/migrations.dart        # v1 (M0) -> v2 -> ...
      sim/sim.dart                 # facade: advance(dt), actions, events
      sim/vessel.dart breakthrough.dart body.dart tap.dart injuries.dart
      sim/combat.dart loot.dart zones.dart dungeon.dart tribulation.dart
      sim/gear.dart forge.dart alchemy.dart workers.dart mining.dart
      sim/routines.dart grounds.dart rebirth.dart unlocks.dart tutorial.dart
      sim/economy.dart             # Jade spends, ad/IAP reward grants, daily caps (pure)
      offline/offline.dart         # analytic + sampled offline (§2.5)
      util/rng.dart num_format.dart day_clock.dart
    app/
      bootstrap.dart env.dart      # flavors, --dart-define-from-file
      providers.dart               # Riverpod providers (services + controller)
      game/game_controller.dart    # Ticker -> sim.advance, autosave, event dispatch
      game/watch.dart              # GameWatch<T>: rebuild only when a selected value changes
      router/routes.dart           # go_router: one route per board
      router/overlay_host.dart     # queued modals/cards/toasts driven by SimEvents
      services/ save_store.dart cloud_save.dart auth.dart server_clock.dart
                purchases.dart ads.dart consent.dart analytics.dart crash.dart
                remote_config.dart notifications.dart audio.dart
      ui/kit/                      # rosewood/gold/lacquer/jade/parchment widgets from _base.css
      ui/screens/f01_hub.dart f02_train.dart f10_battle.dart ...   # file name = board id
      ui/modals/f03_realm_scroll.dart f04_not_enough.dart ... f69_unlock.dart f70_ground.dart
      flame/battle_game.dart tribulation_game.dart vfx/recipe_player.dart
    l10n/app_en.arb
    main_dev.dart  main_prod.dart
  test/ core/ content/ save/ offline/ golden/ fixtures/
  integration_test/smoke_test.dart
  tool/ build_assets.py assets_m1.txt release.ps1
supabase/ migrations/*.sql  functions/delete-account/
```

### 2.3 Evolving the M0 code (first week)
1. **Vessel v2 in the core:** remove the cap clamp in `_vesselQi`/`_vesselHp`. Keep `qiCap`/`hpCap` only as the **cost table** (`levelCost = 0.8 × cap(R,L)`, `gateCost = cap(R,9)`). `attemptQi/attemptBody` spend **current only** and allow chaining. Replace `focus()` / `focusTime` / `focusCd` with `tap()` (gain = 1 s of the effective rate, 100 ms min interval, online only, a `tapGained` event for the "+N" float).
2. **Rewrite the M0 tests** that assert the old rule ("stops at the cap"). Retarget the pacing test to the registry figures (MO→QC ~4 min, QC→QS ~12 min, QS→FE ~32 min of meditation, ±10%), taken from `tools/balancing/tune.py`.
3. **Split `sim.dart` (713 lines)** into the `sim/*` modules above behind the same `Sim` facade, so the app code changes little.
4. **Split `data.dart`** into `core/content/*` and `balance/*`.
5. **Save v2** with `life`/`eternal` plus a migration from M0's v1 (§2.4).
6. Move `GameController` out of `main.dart`'s `ListenableBuilder` tree into Riverpod and go_router (§2.6). Keep the `?demo=` states, renamed to `?board=F10` (§8).

### 2.4 Save format and migration
- **Storage:** a file in the app documents dir (`path_provider`), replacing shared_preferences. The M0 key is read once and then deleted. **Atomic write:** `save.tmp` → rename to `save.json`, rotating `save.bak1/2`. Autosave every 30 s, on pause/inactive and after key actions (breakthrough, purchase, rebirth).
- **Shape:**
  ```json
  { "v": 2,
    "meta": { "savedAt": 0, "serverAnchor": 0, "deviceId": "", "sha": "" },
    "eternal": { "rebirths": 0, "qiMult": 1, "bodyMult": 1, "jade": 0,
                 "ent": { "removeAds": false, "immortalCave": false, "monthlyUntil": 0 },
                 "autoBt": { "owned": false, "on": true }, "firstBuy": {}, "grantedTx": [],
                 "dyes": [], "tutorial": {}, "adCaps": {} },
    "life": { "...": "realm, level, qi, qiMax, body, gear, bag, maps, grounds, workers, routine, rng" } }
  ```
- **Checksum:** `sha256` (package `crypto`) of the body. A mismatch or parse failure falls back to `bak1`, then `bak2`, and logs a Crashlytics non-fatal.
- **Migrations:** `migrations.dart` holds `Map<int, Map<String,dynamic> Function(Map)>`, applied in order. **v1 → v2:** drop the focus fields, move `jade` and purchases to `eternal`, and keep `qiMax`/`hpMax` (no cap now). Every version keeps a fixture save in `test/fixtures/saves/` and a test that loads it.
- **Export save code** (Settings): `base64(gzip(json))`.

### 2.5 Offline simulation
M0 replays 100 ms ticks (288,000 steps for 8 h). That gets slow with routines, workers and 12 h. M1 replaces it with:
- A **phase machine** over the current activity or Routine step. **Meditate/Train phases are closed-form:** refill time = (max − cur)/rate, then Max grows at 0.25 × rate. Auto-Breakthrough is solved per segment: the next time current ≥ cost.
- **Battle phases are sampled:** run the real combat sim for ~60–120 simulated seconds with the saved RNG, measure kills/s plus HP and Qi drain/s, extrapolate to the retreat point at 80% efficiency, then roll loot per kill (cheap). This covers zone advance and the boss respawn.
- **Workers:** `floor(t / jobDuration)`. Injuries tick down; the cap is 8 h (12 h with Immortal Cave).
- It runs in `Isolate.run`, so the offline return (F61) never janks.
- **Parity test:** analytic vs the fine replay over 1 h and 8 h fixtures, within ±2% on Max Qi, Max HP, stones and kills.
- **Trusted time:** `away = now − meta.savedAt`, clamped to [0, cap]. When online, `ServerClock` reads Supabase `server_now()`. If the device clock is off by more than 120 s, the server-anchored time is used and an analytics `clock_skew` event is sent. When offline, the device time is used (the cap limits the damage).

### 2.6 State management: Riverpod 3 for services, a selective watcher for the sim
- **Riverpod (`flutter_riverpod`)** holds the services (auth, cloud save, purchases, ads, remote config, analytics, notifications, audio) and the `GameController`. This gives dependency injection, easy overrides in tests and goldens (fake purchases/ads), and async init.
- **Hot game state is not in Riverpod.** The sim mutates one `GameState` every 100 ms. Turning that into immutable Riverpod state would allocate on every tick and fight the pure-core design. Instead, `GameController` (a `ChangeNotifier`) notifies at ~10 Hz. A small `GameWatch<T>(select: (s) => s.qi, builder: …)` widget rebuilds only when its selected value changes, which is the Riverpod `select` idea without copying state.
- **Why not Bloc:** it is heavier boilerplate for a single mutable simulation, and 06-Tech already leans to Riverpod.

### 2.7 Screens, router and overlays (mirroring the boards)
- **Activity screens** (F01 Hub, F02 Train, F10 Battle) are not routes. A `GameShell` picks them from `state.activity`, as M0 does.
- **Secondary screens** are go_router routes. Each route file is named after its board: `/map` F12, `/map/region/:r` F13/F14, `/map/stage/:m` F15, `/dungeons` F17, `/character/{overview F31, equipment F30, techniques F33, bag F34}`, `/life/{workers F40, mining F41, alchemy F42, forge F43/F45–F47}`, `/shop/{featured F50, jade F51, jadeshop F57}`, `/pavilion` F53, `/routine` F60, `/rebirth` F23, `/settings` F67, `/combat-settings` F11.
- **Modals** go through `OverlayHost`, a **priority queue** fed by SimEvents (realm reached F06 → unlock card F69 → ground card F70 → tips), so cards never stack. F21/F22, F52 and F61 are modals too. Toasts (F71) use a separate lane.
- **A `boardId` on every route/modal** lets `?board=F30` (debug and goldens) open any screen with the fixture save.

### 2.8 Flame: only where it pays
- **Flame `GameWidget`** is used for the Battle stage (existing `battle_stage.dart` → `flame/battle_game.dart`, kept alive across visits), the Tribulation fight (F22 lightning) and the art VFX recipe player (`art/vfx/recipes/*.json`). The recipe gaps from CLAUDE.md (multi-hit times, motion arcs, status hooks, hero tint) get formalised here.
- **Everything else is Flutter widgets:** hub hero bob, tap "+N" floats, breakthrough flashes, loot bursts, tick-ups and the rebirth wheel, using implicit/explicit animations and `CustomPainter` particles. Reduce Motion turns all of them off.

---

## 3. Content data

### 3.1 Format: hand-written Dart `const` tables, guarded by sync tests
- One file per content doc in `lib/core/content/`: `realms.dart`, `tribulations.dart`, `body.dart` (stages, exercises, baths), `maps.dart` (maps 1–8, zones, rosters, bosses, drop tables), `monsters.dart`, `dungeons.dart` (D1), `items.dart` (gear bases T1–T3, materials, pills), `affixes.dart`, `recipes.dart` (alchemy, forge), `mining.dart`, `grounds.dart`, `techniques.dart`, `unlocks.dart` (Registry §1 schedule as data, driving rails, unlock cards and tips), `shop.dart` (IAP ids, Jade prices, Pavilion stock), `ids.dart`.
- **Why Dart rather than JSON:** typed and checked by the compiler, zero load time, readable diffs for AI-written changes, and usable directly in the pure-Dart tests and the offline isolate.
- **JSON is used only for** the VFX recipes (already JSON) and Remote Config overrides.
- **Each table carries a `doc:` comment** pointing to its source section, e.g. `// content/03-Combat-Maps.md §Map 4`.

### 3.2 Balancing numbers: generated from the workbook
- `tools/balancing/export_dart.py` (new, uses openpyxl, which is already installed) reads the **Inputs** sheet constants (BASE[R], REALM_RATE, BODY_BASE, growth 0.25, levelSpend 0.8, REALM_GAIN/STAGE_GAIN, offline efficiency, drop rates) and writes `game/lib/core/balance/balance.g.dart`. It also writes `game/test/fixtures/pacing_targets.json` from `tune.py`, so the Dart pacing test checks the same targets as the workbook.
- **Never hand-edit `balance.g.dart`.** Change Balancing.xlsx (or `build.py`), re-run `verify.py` (pycel), then `export_dart.py`.
- **`tunables.dart`** is the only overridable subset: offline cap, ad daily caps, tap interval, combat offline efficiency, starter offer on/off, and a playtest pacing scale. Remote Config can change only these, within clamped ranges.

### 3.3 Staying in sync with the docs (tests)
| Test | Checks |
|---|---|
| `test/content/registry_sync_test.dart` | A small Markdown-table parser reads `../content/00-Registry.md` (§1 unlocks, §2 gates, §3 maps 1–8 + bosses + elements, §4 D1) and `15-Cultivation-Grounds.md` (names, ×mult, element/focus, min realm), then asserts that the Dart tables match exactly. Renaming something in a doc without updating the data fails CI |
| `content_integrity_test.dart` | Every referenced id exists. Every drop/recipe ingredient has a source reachable **before** the realm that needs it (e.g. the Golden Core Pill's inputs exist by FE). Gate pills are craftable at the stated Alchemy level. Nothing tagged M2 is reachable |
| `art_manifest_test.dart` | Every M1 monster sprite is `done` in `art/character_manifest.csv`. Every icon/bg/sprite path exists in `tool/assets_m1.txt` |
| `core_purity_test.dart` | No `package:flutter` imports under `lib/core` |
| `pacing_bot_test.dart` | A headless typical-profile bot (40/30/30, no taps) reaches FE, GC 1 and GC 9, then rebirths, and reaches GC 9 again, all within ±10% of `pacing_targets.json` |

---

## 4. Backend (Supabase)

**Scope call:** 07-Roadmap puts cloud save in M2. **This plan pulls a thin version into M1:** anonymous auth, Google link, one cloud save row, and account deletion. Reasons: testers reinstall builds; Jade/IAP grants need a backup; RevenueCat needs a stable user id; and the conflict prompt and timestamps get exercised before launch. Leaderboards stay in M2.

- **Package:** `supabase_flutter`. Keys come from `env/dev.json` / `env/prod.json` via `--dart-define-from-file` (git-ignored). Use one Supabase project per environment.
- **Auth:**
  - First launch: `signInAnonymously()`. The app is fully playable offline; auth is retried silently.
  - **Link Google** from the prompt after the first breakthrough past 10:00 (06-Tech), or from Settings → Account. Use native `google_sign_in` (v7 API, `serverClientId` = the Web OAuth client) → `idToken` → link to the anonymous user so the **uid stays the same**. Enable "manual linking" in Supabase Auth. If the SDK in use can't link an ID token to an anonymous user, use `linkIdentity(OAuthProvider.google)` (browser flow) instead. Test this in sprint S5 (risk R4).
  - Signing in with a Google account that already has a save on a fresh install → `signInWithIdToken` → the conflict prompt.
- **Schema** (`supabase/migrations/0001_cloud_save.sql`):
  ```sql
  create table public.cloud_saves (
    user_id uuid primary key references auth.users(id) on delete cascade,
    revision bigint not null default 0,
    save_version int not null,
    payload text not null check (octet_length(payload) < 1000000),  -- base64(gzip(json))
    summary jsonb not null default '{}',   -- name, realm, level, rebirths, play_seconds (conflict prompt)
    device_id text,
    client_saved_at timestamptz,
    server_saved_at timestamptz not null default now()
  );
  create table public.cloud_save_history (like public.cloud_saves);  -- last 5 per user, via trigger
  alter table public.cloud_saves enable row level security;
  alter table public.cloud_save_history enable row level security;
  create policy own_read on public.cloud_saves for select using (auth.uid() = user_id);
  -- no insert/update/delete policies: writes only through the RPC
  create function public.server_now() returns timestamptz language sql stable as $$ select now() $$;
  create function public.put_save(p_payload text, p_save_version int, p_summary jsonb,
                                  p_device text, p_client_at timestamptz, p_base_revision bigint)
    returns table (revision bigint, server_saved_at timestamptz, conflict boolean)
    language plpgsql security definer set search_path = public as $$ ... $$;
  ```
- **`put_save` rules:** `auth.uid()` must be present. On `p_base_revision ≠ revision` it returns `conflict = true` and writes nothing. It sets `server_saved_at = now()` (**the server-validated timestamp**), bumps `revision`, refuses writes less than 10 s after the last one, and copies the previous row to history (keeps 5).
- **Client sync:** upload every 5 min while active, on pause and after purchases/rebirth. Download on launch. On a conflict, show the "choose save" prompt (06-Tech) with both summaries (realm, level, play time, server time).
- **Edge functions (only where needed):** `delete-account` verifies the JWT, then deletes the auth user with the service role (saves cascade). This is a **Google Play requirement** for apps with accounts, alongside a public web deletion-request page. Nothing else in M1. The RevenueCat → Supabase webhook and the leaderboard validator are M2.
- **Housekeeping:** free-tier projects pause after a week of inactivity, so the prod project goes on Pro before the closed beta. Clean up stale anonymous users with a monthly SQL job (M2).

---

## 5. Monetization

### 5.1 Products (Google Play Console → RevenueCat)
| Product (Play id) | Play type | RevenueCat entitlement | Game effect (stored in `eternal`) |
|---|---|---|---|
| `remove_ads` $4.99 | One-time, non-consumable | `remove_ads` | Rewarded placements grant instantly; daily caps still apply (confirm, §10) |
| `immortal_cave` $9.99 | One-time, non-consumable | `immortal_cave` | Offline cap 8 → 12 h, +1 worker slot |
| `starter_pack` $0.99 | One-time, non-consumable | `starter_pack` | Spirit robe/bracers/boots at the current tier, 3 Qi Gathering Pills, 300 Jade; granted once (tx id kept) |
| `monthly_card` $4.99 | **Auto-renewing subscription**, base plan `p1m` | `monthly_card` | 100 Jade per login day (missed days lost), +10% Qi while active. **The F50 label "/ 30 d" must become "/ month":** Play bills by calendar month (see §10) |
| `jade_60` … `jade_4600` ($0.99 / 4.99 / 9.99 / 19.99 / 49.99) | Consumable | — (offering `jade`) | +60 / 360 / 800 / 1,800 / 4,600 Jade; **first buy per pack doubles the base** |

- **Package:** `purchases_flutter`. `Purchases.logIn(supabaseUid)` for anonymous users too, so purchases follow the account after the Google link.
- **Granting:**
  - **Entitlements** (non-consumables, card) are read from `CustomerInfo` on launch, resume and after purchase. They are mirrored into `eternal.ent` with an expiry, so the pure sim and offline math see them without a network.
  - **Consumables:** Jade is granted in the purchase-success handler and deduplicated by store transaction id (`eternal.grantedTx`), then saved and cloud-synced immediately.
  - First-buy flags can be rebuilt from `nonSubscriptionTransactions` after a reinstall.
- **Restore Purchases** appears in the Shop footer and in Settings.
- Shop prices always come from the store product (local currency); the USD table in 05 is only the reference.
- **Auto-Breakthrough is not an IAP.** It is `economy.buyAutoBreakthrough()`, which spends 300 Jade, and its toggle lives in Settings (default on once bought). The same goes for the other Jade spends.
- **Guardrails in code** (05-Monetization):
  - No offers or ads before 10:00 of play.
  - At most one offer pop-up a day, and none in the first 3 days except the Starter Pack.
  - No interstitials or banners exist in the codebase.

### 5.2 Rewarded ads (AdMob via `google_mobile_ads`)
| Placement id | Reward | Cap/day | Shown from |
|---|---|---|---|
| `offline_x2` | 2× offline collection | 3 | First offline return |
| `bt_bonus` | +10% success chance | 1 per attempt | First breakthrough with a roll |
| `dungeon_entry` | +1 entry | 2 | D1 |
| `qi_surge` | 2× Qi for 2 h (stacks to 6 h) | 3 | Day 1 (after 10:00) |
| `speedup` | −30 min on one worker job | 5 | Workers |
| `daily_chest` | Stones + materials | 1 | Day 2 (Shop) |

- **One AdMob rewarded ad unit per placement**, for reporting. An `AdsService` preloads one ad and reloads after each show; rewards are granted **only** in `onUserEarnedReward`. Caps and the daily reset live in the pure core (`economy.dart`, keyed by server day).
- **Consent:** the UMP flow (`ConsentInformation` in google_mobile_ads) runs **the first time an ad placement unlocks** (after 10:00), not at launch, so the opening stays clean. No ad request is made before consent is resolved.
- **Test modes:**
  - The **dev flavor** always uses Google's test units (app `ca-app-pub-3940256099942544~3347511713`, rewarded `ca-app-pub-3940256099942544/5224354917`) and registers the SM-A736B as a test device.
  - IAP testing uses **Play license testers** on the internal track (test cards, accelerated subscription renewals). The RevenueCat sandbox shows those transactions.
  - A debug-menu "fake store / fake ads" Riverpod override is used for goldens and desktop/web runs.
- **SSV** (server-side ad verification): M2, with the leaderboards.

---

## 6. Firebase, Remote Config, notifications

- **Packages:** `firebase_core`, `firebase_analytics`, `firebase_crashlytics`, `firebase_remote_config`, set up with `flutterfire configure`. There is one Firebase project with two Android apps (`<id>` and `<id>.dev`).
- **Crashlytics:** `FlutterError.onError` + `PlatformDispatcher.instance.onError`, plus non-fatals for save fallback, purchase grant errors and migration errors. Release builds use `--obfuscate --split-debug-info`, with symbols uploaded. **Exit gate: crash-free users ≥ 99%.**
- **Analytics:** the event list in 06-Tech (`level_up`, `breakthrough_attempt`, `tribulation_result`, `body_stage_up`, `activity_time`, `rebirth`, `map_boss_kill`, `life_skill_level`, `ad_watched`, `iap_purchase`, `tutorial_step`, session events) plus `tap_session`, `auto_bt_toggle` and `clock_skew`. They are mapped in one place (`analytics.dart`) from SimEvents. User properties: `realm`, `rebirths`, `payer`, `flavor`. Analytics is disabled in debug builds.
- **Remote Config:** only the keys in `tunables.dart`. Fetch on launch (minimum interval 12 h in prod, 0 in dev) and **activate on the next launch**, so numbers never change mid-session. A local default is always present.
- **Local notifications** (`flutter_local_notifications` + `timezone` + `flutter_timezone`):
  - **M1 types:** Offline gains capped (8/12 h), Dungeon entries refreshed, Routine stopped. Spirit Fields come in M2. The "ready" notifications are removed by Vessel v2.
  - **Planning:** on pause, `NotificationPlanner` asks the offline projection when each event will happen and schedules **at most 2 a day**, outside quiet hours 22:00–08:00. Everything is cancelled on resume.
  - **Scheduling:** `inexactAllowWhileIdle`, so no exact-alarm permission is needed.
  - **Permission:** `POST_NOTIFICATIONS` (Android 13+) is requested at minute 20 of the tutorial, not at launch.

---

## 7. Assets

### 7.1 M1 subset
`game/tool/assets_m1.txt` lists the globs. `build_assets.py --m1` exports from `art/` and `audio/` into `game/assets/m1/` (git-ignored, regenerable).

| Set | Content | Policy |
|---|---|---|
| UI kit, hub, screen parts | `art/ui/kit/**`, `art/ui/hub/**`, the screen parts the M1 boards use | WebP (lossy q90, alpha), **2.0x + 3.0x only**. The 1x main entry is left out on purpose: Flutter then falls back to the lowest variant |
| Item icons | Only ids present in `core/content/items.dart` (the M1 tiers) | Same as UI |
| VFX sprites | The M1 arts, tribulation lightning, breakthrough/loot effects | Same as UI |
| Battle backgrounds | map01–08 + dun01, 3 layers each (27 files; 780×560 viewBox) | **One file at 2× (1560×1120)**, WebP q80, drawn with `BoxFit.cover`. No density variants |
| Grounds | ground00a, 00b, 01–08 (10; 390×844) | One file at 2× (780×1688), WebP q80 |
| World, region, stage maps | world, regions 1–3, stage maps 1–8, the islands they use | One file at 2×, WebP q80 |
| Characters | The 74 M1 manifest rows (hero poses M/F, monsters maps 1–8, D1, tribulation) | Trimmed to alpha, scaled to 2× on-screen height (as `build_assets.py` does today), WebP q85 alpha |
| Fonts | Baloo 2, Nunito, **Ma Shan Zheng subset** (5.9 MB → ~0.2 MB, hanzi used in ARB strings + seals only) | `pyftsubset` from **fontTools** (`pip install fonttools`, needs approval as new tooling) |

- **WebP encoding:** Pillow already supports WebP. Convert after the existing headless-Chrome PNG export (blur filters stay baked), so `export.js` is unchanged.
- **The full 373 MB export stays a local working cache** and is never bundled.

### 7.2 Size budget (Play download size per device, AAB split by ABI)
| Part | Budget |
|---|---|
| Flutter engine + Dart code + plugins (arm64) | ~20 MB |
| UI + icons + VFX (2x/3x WebP) | ≤ 12.5 MB (raised from 12 on 2026-11-23 for the M2 UI; Backgrounds lowered to 14.5, total unchanged) |
| Backgrounds + grounds + maps (2x WebP) | ≤ 14.5 MB |
| Characters | ≤ 10 MB |
| Audio (OGG) | ≤ 25 MB |
| Fonts | ≤ 1.5 MB |
| **Total M1 target** | **≤ 85 MB (hard cap 100 MB)**. Play's base-module limit is 200 MB |

- CI prints the asset folder size and fails above budget.
- **Play Asset Delivery** (fast-follow/on-demand packs) or downloads from Supabase Storage are **M2 decisions**, for maps 9–17 and their characters/audio. Install-time content stays as small as M1.

### 7.3 Audio conversion (no ffmpeg on this PC)
- **Recommended for M1: OGG Vorbis via Python `soundfile`** (`pip install soundfile`; its Windows wheels bundle libsndfile with Vorbis). Add `tools/audio/encode.py` to convert `audio/**/*.wav` → `.ogg`: music/ambience/stingers ~q0.4 (~128 kbps stereo), SFX mono ~q0.3, plus loudness normalisation against the 11-Audio targets.
- **Why OGG first:** Android plays it natively and **loops it gaplessly**. AAC/m4a adds encoder padding that clicks at loop points, and the music is built as seamless loops.
- `build_assets.py` copies `.ogg` instead of `.wav`, and `audio.dart` switches extensions.
- **For iOS (M3):** install ffmpeg (`winget install Gyan.FFmpeg`) and add an m4a output to `encode.py`, or keep OGG and use `flutter_soloud`, which decodes OGG on iOS.
- **SFX latency:** measure on the SM-A736B in S4. If `audioplayers` lags on rapid hits, move SFX to `flutter_soloud` (low-latency, native mixer) and keep audioplayers for music.

---

## 8. Build order, testing and CI

**Estimate:** about 9 weeks for one developer with AI help. The roadmap says 6–8; the cut list is under the table.

| Sprint | Weeks | Builds | Playable after it (on the phone, internal track) |
|---|---|---|---|
| **S0 Foundations** | 1 | Package name decided; flavors dev/prod; release keystore + Play App Signing; core split; **Vessel v2 + tap**; save v2 + migrations + file store + backups; go_router + OverlayHost; ARB scaffolding; Crashlytics; `build_assets.py --m1` with WebP + OGG; **first AAB on internal testing** | M0 content on Vessel v2 with tapping, installed from Play on the SM-A736B |
| **S1 Progression spine** | 2 | Realms MO→GC + gate pills + roll/pity; F03–F08 per v2; body Copper→Silver Marrow + exercises + mastery + baths; F02; Tribulation I (F21/F22, Flame); grounds model + F14/F70; Auto-Breakthrough logic (debug-grantable); `balance.g.dart` generator + pacing bot | Full Qi/Body ladder to GC 9 using debug grants |
| **S2 World + gear** | 2 | Maps 1–8 data (24 zones, 8 bosses), monster sprites; F12/F13/F15/F16; F10 updates + F11; D1 (F17/F18); gear: 4 sword types, 3 accessories with 1–3 random stats, affixes, rarities; F30–F34; Sword Pavilion F53; content sync tests | Real play from MO to GC peak, with combat as the main loot source |
| **S3 Economy loop** | 1.5 | Workers F40, Mining F41, Alchemy F42, Forge F43/F45–F47; Routines F60 + F69; **offline rewrite** (analytic + isolate) + F61; **Rebirth F23** + life/eternal reset; notifications planner | The complete loop including rebirth and idle/offline play |
| **S4 Onboarding + shell + feel** | 1 | F63 creation, F64 tutorial 1–6, unlock tips; Hub rails/top bar final (F01), Menu F66, Settings F67 (M1 rows), toasts F71; full M1 audio; game-feel pass (flashes, loot bursts, tick-ups, chest reveal, rebirth jackpot); Reduce Motion | A fresh install plays like the product for the first 30 minutes |
| **S5 Services** | 1.5 | Supabase auth (anon + Google link) + cloud save + conflict prompt + delete-account; RevenueCat + Play products + Shop F50/F51/F52/F57 + Restore; AdMob 6 placements + UMP; Remote Config tunables; analytics events; privacy/data-safety work | Real (test) purchases and test ads; progress survives a reinstall |
| **S6 Hardening + playtests** | 1+ | Perf on the A73 (60 fps Battle, cold start < 3 s, memory < 400 MB); size budget; save fuzzing; accelerated playtests (×10/×100) and tuning against Balancing.xlsx; bug bash; testers on the internal track | **M1 exit:** testers enjoy the first week (accelerated), no progression blockers, crash-free ≥ 99% |

**Cut list if time is short** (in this order): the cloud save conflict UI (keep backup-only upload); the rebirth animation polish; Hold to auto-tap; the Pavilion rotating stock; and taking the forge crafting tab out of enhance/salvage.

### 8.1 Testing
- **Core unit tests** (`test/core/`): one file per sim module. The existing 9 tests are updated for v2. Key cases: chain breakthroughs, failure drain + injury stacking, tap gain/limit, gates/pity, tribulation, rebirth reset/keep, Auto-Breakthrough (never gates, never fails), daily caps and the reset, entitlements in the offline cap and workers.
- **Content tests** (§3.3). **Save tests:** a fixture per version, a corrupted-file fallback, round-trip. **Offline parity test** (§2.5). **Pacing bot** vs `pacing_targets.json`.
- **Widget tests** for the flows: plaque → F03/F04 → result → unlock card queue; purchase grant dedupe with a fake store.
- **Golden tests vs the boards:**
  - `test/golden/fXX_*_test.dart` renders each M1 screen at **390×844** with the real fonts loaded and the **board fixture save** (Lin Yue, GC 4, Iron Bone 6, Thunder Peak Zone 2, from `design/screens/SCREENS-BRIEF.md` §2).
  - Goldens catch regressions. A separate `tool/board_compare.py` builds a side-by-side HTML page (golden | board PNG | difference heat map) for **human review**, because boards and code will never match pixel for pixel.
  - Goldens are tagged `golden` and generated and run on the Windows PC only (font rasterisation differs between operating systems).
- **Device testing on the SM-A736B (Galaxy A73 5G, 1080×2400, 120 Hz, ~2.6 dpr):** USB or wireless adb. Use `flutter run --profile` + DevTools for frame times. `integration_test/smoke_test.dart` covers a fresh install → creation → tutorial → first battle → background/resume → offline return. **Play pre-launch reports** run automatically on every internal-track upload: read them.

### 8.2 CI (GitHub Actions; repo `Aimstair/idle-cultivation`)
- **`.github/workflows/ci.yml`** (push/PR, ubuntu): `subosito/flutter-action@v2` pinned to **3.47.6** → `flutter pub get` → `flutter analyze` → `flutter test --exclude-tags golden,assets` (core, content, save, offline, pacing). Fast and needs no generated assets.
- **Releases are built locally** with `game/tool/release.ps1`: `build_assets.py --m1` → bump the build number → `flutter build appbundle --flavor prod --release --dart-define-from-file=env/prod.json --obfuscate --split-debug-info=build/symbols` → Crashlytics symbol upload → manual upload to the internal track.
- **Why local:** assets are generated from `art/` with headless Chrome and are git-ignored. Automating uploads (Play Developer API service account + `fastlane supply`) is an M2 nicety.

---

## 9. Accounts and setup for the user, in order
| # | Step | Cost | Blocks | Notes |
|---|---|---|---|---|
| 1 | **Choose the application id** (e.g. `com.<studio>.idlecultivation`) | — | Everything below | Permanent once uploaded to Play. Today's `com.idlecultivation.idle_cultivation` is the Flutter default |
| 2 | **Google Play Console** developer account (personal or organization) | $25 once | S0 internal track upload, IAP products, license testers, Google sign-in SHA-1 | Identity verification can take days, so **start first**. **Personal accounts created after Nov 2023 must run a closed test with ≥ 12 opted-in testers for 14 days before production**, which affects the M2 launch plan. An organization account (needs a D-U-N-S number) avoids this |
| 3 | **Privacy policy + account-deletion page** (simple site, e.g. GitHub Pages) | free | Play App content forms, AdMob (app-ads.txt), data safety | One site holds the privacy policy, terms, the deletion request page and `app-ads.txt` |
| 4 | **Upload key** (keytool, backed up off-PC) + Play App Signing | — | First upload | Record both SHA-1s (upload and app signing) |
| 5 | **Firebase** project, Android apps for prod and `.dev` | free | Crashlytics (S0), Analytics, Remote Config | Its Google Cloud project also hosts the OAuth clients |
| 6 | **Play Console payments profile** (merchant) + tax info | — | Creating paid products | Products can only be created after an AAB with the BILLING permission is on a track, so step 4's upload comes first |
| 7 | **Supabase** projects (dev, prod) + Google Cloud OAuth clients (Web client for Supabase, Android client with both SHA-1s); enable Anonymous sign-ins and manual linking | free (Pro before beta) | S5 auth + cloud save | Pausing on the free tier: see §4 |
| 8 | **RevenueCat** project + Play service-account JSON (Play Console → API access) + products/entitlements/offerings | free < $2.5k MTR | S5 purchases | Service-account permissions can take up to ~24–36 h to propagate |
| 9 | **AdMob** account, app linked to the Play listing, 6 rewarded units, UMP consent message (GDPR + US states) | free | S5 live ad config | Test ads work without approval; real serving needs the app linked to its Play listing + app-ads.txt |
| 10 | **Play App content:** content rating (IARC), target audience **13+** (avoids the Families policy), ads declaration, data safety (Firebase, AdMob, RevenueCat, Supabase) | — | Closed testing; good hygiene for internal | |
| — | Apple Developer | $99/yr | M3 only | |

---

## 10. Risks and open questions

### Risks
| # | Risk | Mitigation |
|---|---|---|
| R1 | **Scope vs 6–8 weeks.** M1 is wide (8 maps, 3 skills, rebirth, all monetization, backend) | The sprint plan (~9 weeks) and cut list in §8. Freeze scope at the S0 review |
| R2 | **Play's personal-account testing rule** (12 testers × 14 days) delays the production launch | Decide personal vs organization now. If personal, recruit the closed-beta testers during M1 |
| R3 | **Offline math drift** between the analytic offline sim, the live sim and Balancing.xlsx | Parity test + pacing bot fixtures generated from `tune.py` |
| R4 | **Anonymous → Google linking** with native ID tokens depends on the Supabase SDK | Spike in S5 week 1. Fall back to `linkIdentity` (browser OAuth) |
| R5 | **Client-side Jade/IAP grants** can be tampered with on rooted devices | Accepted for the alpha. Tx-id dedupe + cloud backup. The RevenueCat webhook → Supabase ledger and leaderboard validation come in M2 |
| R6 | **Save loss/corruption** during heavy iteration | Atomic writes, 2 backups, checksum, migration fixtures, cloud history (5 revisions) |
| R7 | **APK size creep** from art | Budget check in CI, WebP, 2x-only backgrounds, font subset; M2 asset packs |
| R8 | **Performance on a mid-range phone at 120 Hz** (Flame + widget particles, battery) | Profile on the A73 every sprint; one Flame game instance; Low-power 30 fps setting; Reduce Motion |
| R9 | **Play policy drift:** target API level (35 now; expect 36 for 2026 updates), 16 KB page-size native libraries | Keep Flutter/plugins current; check the Play Console warnings on each upload |
| R10 | **Docs and boards change during M1** (the board wins) | Registry sync tests fail loudly. Update docs and data in the same commit |
| R11 | **Tap autoclickers** | The 10/s cap is part of the design; tap gains are online-only; no leaderboards in M1 |

### Answered by the user (2026-10-21)
- **Screens approved** (all v1.0 boards): M1 may start.
- **Application id:** `com.aimteralabs.idlecultivation` (dev flavour `com.aimteralabs.idlecultivation.dev`).
- **Play account:** the user's existing **personal** account, which already has published apps. The 12-tester × 14-day closed-test rule applies only to personal accounts created after 13 Nov 2023; if the Console asks for it on this app, recruit testers during M1 (R2).
- **Defaults OK** for Q3–Q7: Monthly Card is a subscription ("$4.99 / month"), reset at 00:00 UTC, Remove Ads respects the caps, Loadouts in M2, cloud save in M1.
- **Tooling approved:** `soundfile` and `fontTools`.
- **New battle rule:** dying or losing a fight resets the current zone to 0/20 (03-Combat-Maps A8). Retreating at the retreat point keeps progress.

### Open questions (with a recommended default)
1. **Application id / publisher name?** Needed before S0 ends.
2. **Play account type:** personal or organization (R2)?
3. **Monthly Card:** auto-renewing subscription (05-Monetization) or a 30-day consumable pass? *Recommended: subscription, label changed to "$4.99 / month".*
4. **Daily reset time** for ad caps, dungeon entries and the card claim ("fixed server time per region"). *Recommended for M1: 00:00 UTC; per-region in M2.*
5. **Remove Ads and daily caps:** do instant grants still respect the caps? *Recommended: yes.*
6. **Loadouts:** M1 (Registry FE 1) or M2 (Roadmap)? *Recommended: M2. Fix whichever doc loses.*
7. **Cloud save in M1** (this plan pulls it forward from M2): agree?
8. **Opening cutscene F62 and Memory Fragment I:** placeholder in M1 or wait for M2 story text? *Recommended: wait for M2; the tutorial starts at creation.*
9. **New tooling to approve:** `soundfile` (OGG), `fontTools` (font subset), later ffmpeg. All are `pip`/`winget` installs on this PC.
10. **Tester group size and who** (internal track allows up to 100), and whether to start counting toward the 12-tester rule now.
11. **Which 5 languages for v1.0?** If Chinese is one, the font plan changes (full CJK body font, not just a Ma Shan Zheng subset).

### Package list (add with `flutter pub add`; majors known as of mid-2025, so pin whatever resolves today)
`flame` ^1.38, `audioplayers` ^6.8 (optional `flutter_soloud` ^3), `flutter_riverpod` ^3, `go_router` ^16, `path_provider` ^2.1, `crypto` ^3, `intl` + `flutter_localizations`, `supabase_flutter` ^2, `google_sign_in` ^7, `purchases_flutter` ^9, `google_mobile_ads` ^6, `firebase_core` ^4, `firebase_analytics` ^12, `firebase_crashlytics` ^5, `firebase_remote_config` ^6, `flutter_local_notifications` ^19, `timezone` ^0.10, `flutter_timezone`, `package_info_plus`, `flutter_launcher_icons`, `flutter_native_splash`. Dev: `mocktail`, `integration_test`.
