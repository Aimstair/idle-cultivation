# 11 — Quests, Achievements, Titles & Login Rewards

Names follow [00-Registry](00-Registry.md). Rewards use registry currencies and materials only.

---

## 1. Daily Quests (unlock: FE 1 · Milestone: M2)
- Each day at the **fixed server reset time for your region**, **5 quests** are drawn from the pool below. Only quests whose system is unlocked can be drawn.
- **Reward scaling:** Spirit Stone rewards scale with the player's realm (`× realm tier`). Material rewards use the player's current tier (T#).
- Completing all 5 also gives **+20 Jade** and **1 Weekly Chest point**.
- **Daily Merit track** (board F54, top of the Daily tab): a progress track of the 5 quests with a **jade chest at 3/5** and a **gold chest at 5/5** (the +20 Jade and the Weekly point). A ready chest says "Open!". The 3/5 chest is a normal reward: Spirit Stones equal to one daily quest's stone reward, plus 1 Qi Gathering Pill.
- **Quests screen** (board F54): tabs **Daily · Weekly · Path · Honours** (achievements), the reset timer in the header, one row per quest with its progress bar, reward slots and a round **›** (go there) or **✓** (claim), the Weekly Chest row, the current Path step on parchment, and **Claim all**. Spec: [14-UI-Tutorial §2.5](14-UI-Tutorial.md).
- **Reroll:** 1 free reroll per day. A rewarded ad gives +1 more (counts toward the ad caps in [05-Monetization](../05-Monetization.md)).

| # | Quest | Requires | Reward |
|---|---|---|---|
| 1 | Break through 3 Qi levels | — | Spirit Stones ×S, Qi Gathering Pill ×1 |
| 2 | **Tap your cultivator 500 times** (while Meditating or Training) | — | Spirit Stones ×S |
| 3 | Defeat 200 monsters | Combat | Spirit Stones ×S, Beast Core (T#) ×5 |
| 4 | Defeat any map boss 3 times | Combat | Refining Stone ×3 |
| 5 | Collect offline gains once | — | Jade ×5 |
| 6 | Mine 50 ore | Mining | Ore (T#) ×10 |
| 7 | Craft 3 pills | Alchemy | Spirit Grass ×10 |
| 8 | Break through 1 body layer **or** gain 2 exercise mastery levels | Body | Medicinal Bath ×1 |
| 9 | Use 1 Medicinal Bath | Body | Tempering burst (10 min of training) |
| 10 | Enhance gear 3 times | Forging | Refining Stone ×3 |
| 11 | Salvage 10 items | Forging | Spirit Stones ×S |
| 12 | Cut 50 wood | Woodcutting | Wood (T#) ×10 |
| 13 | Run 2 dungeon entries | Dungeon 1 | Refining Stone ×5 |
| 14 | Catch 30 fish | Fishing | Fish (T#) ×5 |
| 15 | Cook 3 meals | Cooking | Spirit Rice ×10 |
| 16 | Climb 3 Trial Tower floors (or attempt 3 times) | Trial Tower | Spirit Stones ×2S |
| 17 | Feed your pet 3 times | Pets | Beast Core (T#) ×5 |
| 18 | Harvest 3 Spirit Field plots | Spirit Fields | 1 random herb seed (≤ your Farming level) |
| 19 | Attempt a Qi breakthrough **or** Tribulation | Level 9 reached | Insight ×1 |
| 20 | Contribute to your Sect once | Sect | Sect Merit ×50 |
| 21 | Use 2 restoration pills (Healing / Qi Recovery) | Alchemy | Meridian Mending Pill ×1 |

`S` = 500 × realm tier Spirit Stones (tune in balancing sheet).

## 2. Weekly Chest & weekly quests (Milestone: M2)
- Earn **1 point per day** when all 5 dailies are done (max 7).

| Points | Reward |
|---|---|
| 2 | Spirit Stones ×10S, Refining Stone ×10 |
| 4 | Manual Fragment ×3, Jade ×30 |
| 6 | Spirit Beast Egg (T#) ×1 **or** Dao Pattern Stone ×1 (from VB) |
| 7 | Jade ×50, a random gear piece of **Earth** rarity or better at the current tier |

**Weekly quests** (decided 2026-10-21): listed on the **Weekly** tab above the chest, they reset with it.

| Quest | Requires | Reward |
|---|---|---|
| **Tap your cultivator 10,000 times** (while Meditating or Training; ~17 min of flat-out tapping over the week) | — | Spirit Stones ×5S, Qi Gathering Pill ×2, Jade ×10 |

*At 1 s of rate per tap, the daily 500 taps add ~8 min of cultivation and the weekly 10,000 taps ~2.8 h, before the quest rewards. Tapping is online only; Hold to auto-tap counts.*

## 3. Main Quest Line: "Path of Cultivation" (Milestone: M1 for MO–GC steps, M2+ for later realms)
A permanent guided chain, always shown on the Hub as **one** next objective (the **Next Goal** bubble with progress, reward and **Go!**, board F01) and on the Quests screen's **Path** tab. It doubles as the tutorial after the first 10 minutes. Rewards are generous early to smooth onboarding.

| Chapter | Steps (examples) | Chapter reward |
|---|---|---|
| **1. The Lowly Disciple** (MO–QS) | Reach MO 5 · Defeat 10 monsters in Misty Bamboo Grove · Buy or equip a sword · Reach QC 1 · Start Stone Lifting · Mine 20 Copper Ore · Defeat Bamboo Viper King · Reach QS 9 (**gift: 1 Foundation Pill**, a safety net) · Craft your first Foundation Pill | Spirit gear Weapon, Jade ×50 |
| **2. Laying the Foundation** (FE) | Break through to FE · Clear Bandit Pass · Forge an item · Clear Spirit Vein Cave once · Complete Copper Skin · Defeat Flame Ape · Craft a Golden Core Pill | Earth Talisman, Medicinal Bath ×3 |
| **3. Forming the Core** (GC) | Survive Tribulation I · Reach Mining 40 · Complete Iron Bone · Defeat Thunder Hawk · Clear Trial Tower floor 10 · **View the Rebirth screen** (no need to rebirth) · Craft a Nascent Pill | Jade ×100, Insight ×3 |
| **4. Birth of the Nascent Soul** (NS) | Survive Tribulation II · Hatch your first pet · Plant a Spirit Field · Defeat Corpse King · Complete Silver Marrow | Spirit Beast Egg (T4), Jade ×100 |
| **5. Forging the Soul** (SF) | Survive Tribulation III · Join a Sect · Defeat Golden Roc · Equip 3 combat arts | Heaven-rarity item (random slot) |
| **6–9.** Void Breaking → Great Ascension (VB, MA, GA early, GA late) | Same pattern: survive tribulation, clear the realm's 3 maps and dungeon, a body milestone, craft the next gate pill | Jade, gear, Karma ×1 per chapter |
| **10. Ascension** (M3+) | Survive Heavenly Dao Judgement | Title "Immortal", ascension cosmetic |

- **v1.0 (built 2026-11-23):** chapters 4–6 are in the game. Chapter 4 as above ("Hatch your first pet" counts any pet you own, a capture too). Chapter 5 skips "Join a Sect" (M3). Chapter 6 "Breaking the Void": survive Tribulation IV, defeat the bosses of maps 15–17, clear D5 once, complete Jade Flesh; reward Jade ×150, a Heaven-rarity item, Karma ×1 (its "craft the next gate pill" step waits for the Mahayana Pill, M3). Boss and dungeon steps whose map or dungeon isn't in a build are skipped.
- **Story beats (written 2026-11-23, for review):** each chapter shows a short opening line on the Path tab's chapter parchment while it runs, and a closing line once its steps are done (board F54 Path tab; data in `game/lib/core/content/quests.dart`). They follow [01-GDD § Story](../01-GDD.md) and the Memory Fragments of the same realms.

| Chapter | Opening | Closing |
|---|---|---|
| 1 | A weak body and a broom in the outer court. Fine. I have opened these meridians before. | The outer disciples whisper about the new one who breathes like an elder. Let them. |
| 2 | The old smith stares at how I hold a sword. "Only one sect held a blade like that. It burned long ago." | My foundation holds. And someone out there still remembers the sect that burned. |
| 3 | A wandering elder hears me breathe and goes pale. "I heard that breath once, a hundred years ago." | My core is gold. And the old soul stirs: I have walked this road more than once. |
| 4 | The Nascent Soul opens my inner eye. A spirit beast follows me home as if it knew me once. | The Corpse King spoke my old name as it fell. The dead remember what the living were told to forget. |
| 5 | The dreams come sharper now: a sect hall, two cups of wine, a hand on my left shoulder. | The Golden Roc's feathers bear my old sect's mark. Whoever struck me down did not act alone. |
| 6 | The void is thin here. Through it I glimpse the sky over my old sect, still the colour of blood. | The void parts, and a voice I trusted for a hundred years says: "So. You came back." |

- When every chapter in the build is done, the Path card reads "The path goes on beyond the Void" (Mahayana, M3).
- **Rebirth behavior:** the main quest **does not reset** on rebirth. Completed chapters stay completed, and each new life instead shows the "Reincarnation Journey" side line: reach your previous highest realm → +Karma ×1 (M2). *Built 2026-11-23 in the core:* the target is the realm and level of the life you just left; regaining it pays +1 Karma once and shows a "Journey · +1 Karma" toast. It has no row on the Path tab yet (no board).

## 4. Achievements (unlock: GC 1 · Milestone: M2)
Permanent goals with small **permanent bonuses** that persist through rebirth (they're stored in "eternal" data). Bonuses are additive and add up to **+300% Qi in total** (×4 Qi with every achievement), a long-term chase. Individual Qi bonuses range from +3% to +33%. The balancing spreadsheet counts the expected achievement bonus at each realm inside `EXT`.

**UI (board F55):** achievements live in the **Honours** tab of the Quests screen, with the total in the header ("+31% Qi from achievements"), category chips (All · Cultivation · Body · Rebirth · Combat · Gear · Skills · Collection · Social) and a **✓ Claim** per finished row; the bonus applies once claimed. Each icon sits in a **ring whose tier shows the bonus size: bronze ≤3%, silver 4–9%, gold 10–19%, jade ≥20%**.

### Cultivation (Qi)
| Achievement | Goal | Bonus |
|---|---|---|
| First Breath | Reach QC | +3% Qi |
| Boundless Sea | Reach QS | +3% Qi |
| Foundation Laid | Reach FE | +6% Qi |
| Golden Core | Reach GC | +13% Qi |
| Nascent Soul | Reach NS | +13% Qi |
| Soul Forged | Reach SF | +20% Qi |
| Beyond the Void | Reach VB | +20% Qi |
| Mahayana | Reach MA | +20% Qi |
| On the Brink | Reach GA | +25% Qi |
| Stubborn Heart | Fail 10 breakthroughs | +2% breakthrough chance |
| Heaven-Defying | Succeed at a breakthrough under 30% chance | +1% breakthrough chance |
| Endless Meditation | Use Meditation 1,000 times | +5% Meditation strength |
| Bitter Lesson | Survive your first injury (Qi Deviation or Internal Injury) | +10% injury recovery speed |
| Razor's Edge | Break through with **exactly enough** (≤1% of the cost to spare) | +6% Qi |
| Brimming Vessel | Break through 50 times with a completely full pool | +2% Max Qi |
| Closed-Door Hermit | Spend 24 h total Meditating | +13% Qi rate |
| Iron Discipline | Spend 24 h total Training | +2% Tempering |

### Body
| Achievement | Goal | Bonus |
|---|---|---|
| Copper Skin | Complete Copper Skin | +1% HP |
| Iron Bone | Complete Iron Bone | +1% DEF |
| Silver Marrow | Complete Silver Marrow | +2% HP |
| Jade Flesh | Complete Jade Flesh | +2% DEF |
| Golden Body | Complete Golden Body | +3% HP |
| Diamond Vajra | Complete Diamond Vajra Body | +3% DEF |
| Well-Rounded | All exercises to mastery 25 | +3% Tempering |
| Grandmaster of the Body | Any exercise to mastery 99 | +5% that exercise's stat |
| Bath Lover | Use 100 Medicinal Baths | +10% bath duration |
| Unbroken Body | Farm 1 h straight without an auto-retreat | +2% Max HP |
| Perfect Routine | Run a 3-step Routine for 8 h straight without an injury | +5% base regen |

### Rebirth
| Achievement | Goal | Bonus |
|---|---|---|
| A New Life | Rebirth once | +1% Tempering |
| Old Soul | Rebirth 5 times | +13% Qi |
| Eternal Wanderer | Rebirth 20 times | +20% Qi |
| Prodigy Reborn | Reach your previous highest realm within 50% of your previous life's time | +13% Qi |
| Deep Root | Rebirth from VB or later | Karma ×2 (one-time) |

### Combat
| Achievement | Goal | Bonus |
|---|---|---|
| First Blood | Defeat 100 monsters | +1% ATK |
| Slayer | Defeat 10,000 monsters | +2% ATK |
| Calamity | Defeat 1,000,000 monsters | +3% ATK |
| Boss Hunter | Defeat every boss on maps 1–8 | +2% boss damage |
| Bane of Beasts | Defeat every boss on maps 9–17 | +3% boss damage |
| Heaven's Executioner | Defeat every boss on maps 18–26 | +5% boss damage |
| Viper's Bane | Defeat Bamboo Viper King 100 times | +1% Wood resist |
| Five Phases | Clear one map of each element | +2% element damage |
| Untouchable | Win a boss fight without taking damage | +1% Dodge |
| Thunder Walker | Win 3 tribulations on the first try | +3% lightning resist |
| Tower Climber | Trial Tower floor 50 | +2% all stats |
| Tower Master | Trial Tower floor 200 | +3% all stats |

### Equipment & Dungeons
| Achievement | Goal | Bonus |
|---|---|---|
| Lucky Find | Obtain a Heaven item | +1% drop rarity |
| Immortal's Favor | Obtain an Immortal item | +2% drop rarity |
| Master Smith | Enhance an item to +15 | +5% enhance success (failures are non-destructive, see [05-Equipment](05-Equipment.md)) |
| Hoarder's Regret | Salvage 200 items manually | Unlocks auto-salvage filters (see [05-Equipment](05-Equipment.md)) |
| Recycler | Salvage 1,000 items | +5% salvage yield |
| Dungeon Diver | Clear 100 dungeon runs | +1 dungeon entry stored (cap) |
| Secret Realm Conqueror | Clear D1–D5 at max tier | +2% all stats |

### Life Skills (one per skill per threshold: 25 / 50 / 75 / 99)
| Achievement | Goal | Bonus |
|---|---|---|
| Miner I–IV | Mining 25 / 50 / 75 / 99 | +2/3/4/5% Mining speed |
| Woodcutter I–IV | Woodcutting 25 / 50 / 75 / 99 | +2/3/4/5% Woodcutting speed |
| Angler I–IV | Fishing 25 / 50 / 75 / 99 | +2/3/4/5% Fishing speed, +rare-catch chance at IV |
| Farmer I–IV | Farming 25 / 50 / 75 / 99 | +2/3/4/5% growth speed |
| Alchemist I–IV | Alchemy 25 / 50 / 75 / 99 | +2/3/4/5% pill success |
| Chef I–IV | Cooking 25 / 50 / 75 / 99 | +5/10/15/20% meal duration |
| Smith I–IV | Forging 25 / 50 / 75 / 99 | +2/3/4/5% forge quality |
| Jack of All Trades | All 7 life skills to 50 | +1 worker slot |

### Collection
| Achievement | Goal | Bonus |
|---|---|---|
| Beast Tamer | Own 5 pets | +2% pet stats |
| Menagerie | Own every pet | +5% pet stats |
| Scholar | Learn 10 techniques | +2% Comprehension gain |
| Library of the Dao | Learn every technique | +33% Qi |
| Pill Encyclopedia | Craft every pill once | +3% pill effect |
| Gourmet | Cook every meal once | +5% meal effect |
| Sword Collector | Own one sword of each type (Jian, Saber, Greatsword, Twin, Flying) | +2% Damage |
| Hundred Blades | Own 30 different named swords (any tier) | +3% Damage |
| Legend Bearer | Own a legendary sword | +3% Crit Dmg |
| Sword Saint's Armory | Own every legendary sword | +5% Damage, title "Sword Saint" |
| Wanderer of Grounds | Unlock 5 Cultivation Grounds | +13% Qi and Tempering |
| Master of Grounds | Unlock 13 Cultivation Grounds | +20% Qi and Tempering |
| Heaven and Earth Are My Home | Unlock every Cultivation Ground | +33% Qi and Tempering |
| In Harmony | Meditate 1 h at a Meditation Site matching your cultivation method's element | +13% Qi |

### Social & Misc
| Achievement | Goal | Bonus |
|---|---|---|
| Sect Disciple | Join a Sect | +1% Sect Merit |
| Pillar of the Sect | Contribute 10,000 Sect Merit | +3% Sect Merit |
| Faithful | 30 login days (not consecutive) | Jade ×200 |
| Patient Cultivator | Collect 8 h of offline gains in one return | +1% offline efficiency (combat) |

Count: 9 + 3 + 9 + 5 + 12 + 6 + 29 (7 skills × 4 + Jack) + 6 + 4 ≈ **83 achievements** (≈60 with bonuses besides the tiered life-skill ones).

## 5. Titles (Milestone: M2)
- One title equipped at a time. It shows above the character and on leaderboards.
- Each title gives a **small stat bonus** (≤ +3%). Cosmetic-only titles are sold for Jade or come from events.

| Title | Source | Bonus |
|---|---|---|
| Outer Disciple | Start | — |
| Inner Disciple | Reach FE | +1% Qi |
| Core Disciple | Reach GC | +1% Qi, +1% HP |
| Elder | Reach NS | +2% Qi |
| Grand Elder | Reach SF | +2% Qi, +2% HP |
| Sect Master | Reach VB (or lead a Sect for 30 days) | +3% Qi |
| Thunder-Tempered | Win 7 tribulations | +3% lightning resist |
| Diamond Body | Complete Diamond Vajra Body | +3% DEF |
| Thousand-Life Wanderer | Rebirth 20 times | +3% Tempering |
| Tower Lord | Top 100 Trial Tower (season) | +2% all stats (season only) |
| Master Alchemist | Alchemy 99 | +3% pill success |
| Immortal | Ascension | +3% all stats |
| Lantern Bearer, Moon Gazer… | Events (see [13-Sect-Events](13-Sect-Events.md)) | Cosmetic |

## 6. Login Rewards (Milestone: M1 for 7-day, M2 for 28-day)

### Newcomer 7-day calendar (one-time, for new players)
| Day | Reward |
|---|---|
| 1 | Spirit Stones ×1,000, Qi Gathering Pill ×3 |
| 2 | Medicinal Bath ×2 |
| 3 | Jade ×50 |
| 4 | Refining Stone ×10 |
| 5 | Spirit gear set piece (Boots) |
| 6 | Insight ×3 |
| 7 | **Earth-rarity Jian** + Jade ×100 |

### Monthly 28-day calendar (repeating)
- Missing a day doesn't reset progress. The calendar just advances by login count (respectful idling).
- Days 7, 14, 21, and 28 are bigger rewards. Day 28 is a choice of Spirit Beast Egg (current tier) or a cosmetic robe for that month.
- Rewards: Spirit Stones, Jade (≈300 total per cycle), pills, Refining Stones, Manual Fragments.

### As built (2026-11-23, boards F72A–F72C)
Code: rewards `game/lib/core/content/login.dart`, rules `game/lib/core/sim/login.dart`, modal `game/lib/app/ui/modals/f72_login_calendar.dart`, tests `game/test/core/login_test.dart`.
- **Boards:** F72A Newcomer (day 4 of 7), F72B Monthly (cycle 2, day 12), F72C Monthly day 28 (the choice). A card over the dimmed screen (签到 seal, gold chest, ribbon title), the same family as F52/F61.
- **One claim per login day**, at the daily quests' reset (00:00 UTC, `dayIndex`). Both calendars advance by claims, so a missed day never resets them. The Newcomer calendar runs first, for every save (an older save that predates it starts at Newcomer day 1); the day after Newcomer day 7 is Monthly day 1. After Monthly day 28 the next login day is day 1 of the next cycle ("Cycle 2").
- **Opens by itself** the first time the game is on the activity screens each day while a claim is open: after the offline return and any queued card (realm, unlock, ground), once the tutorial is done or skipped, before the Starter Pack offer. Closing it without claiming keeps the claim; it does not open by itself again that day.
- **Also reachable** from a round calendar button (the kit's daily card) in the Quests header (F54), left of the reset chip, with a "!" badge while today's claim is open. The Menu (F66) was full (3 × 3), so it was not used.
- **Claiming** stamps today's cell (the kit's claimed stamp), plays the claim sound, flies the rewards to their counters (F71A) and closes the card after 0.9 s. After the claim the button reads "Next gift in 6h 12m" (disabled) and the Monthly "today" card shows tomorrow's reward. Under Reduce Motion nothing loops or pops; the layout is the same.
- **Clock guard:** a claim needs today's day index to be later than the last claimed one. Turning the clock back never opens a claim; a claim made on a clock set into the future holds the calendar until the real date passes that day. (There is no trusted time in v1.0; the daily quests only compare days, so the calendar is the stricter of the two.)
- **Save:** optional keys inside `qst` (`lgn` Newcomer days claimed, `lgm` Monthly days claimed this cycle, `lgc` cycles finished, `lgd` day of the last claim, `lgs` day it last opened by itself, `lgl` last claim was Newcomer). A save without them starts fresh. Kept through Rebirth (the quest state is eternal).

**Newcomer 7-day, as built** (exactly the table above, with these readings):
| Day | Reward |
|---|---|
| 1 | Spirit Stones ×1,000, Qi Gathering Pill ×3 |
| 2 | Medicinal Bath ×2 |
| 3 | Jade ×50 |
| 4 | Refining Stone ×10 |
| 5 | **Spirit-rarity Boots of your tier**: v1.0 has no gear sets (05-Equipment "Gear Sets" are not built), so "set piece" is dropped |
| 6 | Insight ×3 |
| 7 | **Earth-rarity Jian of your tier** + Jade ×100 |

**Monthly 28-day, as built** (`S` = 500 × realm tier Spirit Stones, as the daily quests; 2S = 5,000 at Golden Core):
| Day | Reward | Day | Reward |
|---|---|---|---|
| 1, 8, 15, 22 | Spirit Stones ×2S | 5, 12, 19 | Manual Fragment ×2 (day 26: ×3) |
| 2, 9, 16, 23 | Qi Gathering Pill ×2 | 6, 13, 20, 27 | Medicinal Bath ×1 |
| 3, 10, 17, 24 | Refining Stone ×5 | **7** | **Jade ×60, Spirit Stones ×5S** |
| 4, 11, 18, 25 | Jade ×15 | **14** | **Jade ×60, Refining Stone ×15** |
| | | **21** | **Jade ×60, Manual Fragment ×5** |
| | | **28** | **Jade ×60 + the choice** |

- **Jade per cycle:** 4 × 15 + 3 × 60 + 60 = **300** (05-Monetization's ~1,300 free Jade a month holds; `quests_test` checks it).
- **Day 28 choice:** a **Spirit Beast Egg of the current tier** (the Weekly Chest's egg line: from Void Breaking, where v1.0 has no egg tier, a Dao Pattern Stone) **or a robe**. v1.0 has no "robe of the month", so the robe is the **first Jade robe the player doesn't own** in this order: Plum Blossom dye, Ink Black dye, Sunset Gold dye, Scholar of the Azure Sect, Crimson Phoenix Dancer (robe sets). It is owned at once (F35). When all five are owned the robe choice pays **Jade ×100** instead. The egg is preselected; there is no claim without a pick.
- Manual Fragments, Refining Stones, Qi Gathering Pills, Medicinal Baths, Insight and the eggs are all real v1.0 items (`content/items.dart`, `pets.dart`); nothing in the tables waits for a later build.

## Decisions
- Daily quests reset at a **fixed server time per region** (works for Sects and events).
- The "watch an ad" daily quest is **removed**, keeping the "ads are always your choice" promise.
- Achievement Qi bonuses total **+300%** (rescaled above).
- Master Smith: enhancement can fail (non-destructively) per [05-Equipment](05-Equipment.md), so +5% success is meaningful.
- **Grounds ladder in v1.0 (balance pass 2026-11-23):** "every Cultivation Ground" means all **19** grounds of v1.0 (the 2 starting grounds + one per map 1–17), so *Heaven and Earth Are My Home* (+33% Qi and Tempering) comes with the Demon Border first clear in Void Breaking, *Master of Grounds* (13) around map 11 (Nascent Soul) and *Wanderer of Grounds* (5) in Foundation Establishment. Kept as the end-of-v1.0 chase on purpose: without it the playthrough bot's Qi EXT already meets or beats the workbook budget in every realm (GC ×3.6–4.4 vs 2.9, NS ×6.5–9.6 vs 4.3, SF ×13–14 vs 7.8, VB ×15 vs 13.8), and the M1 pacing test is measured without it. When Mahayana adds grounds the goal grows with the build; a player who already completed it keeps it (achievements are never lost).
- **Life-skill speed achievements (2026-11-23):** Miner I–IV now speed up Mining jobs (recorded but not applied before), like Woodcutter and Angler for their skills.
- **Remaining achievement bonuses applied (2026-11-23),** each where its system reads it (`honourBonus(key)`, test `game/test/core/achievement_bonus_test.dart`):
  - Farmer I–IV: grow time ÷ (1 + 2–5%), with the Jade Rabbit's +Farming speed.
  - Alchemist I–IV: +2–5 points of pill success (still under the 95% cap); the Master Alchemist title's +3% adds the same way.
  - Smith I–IV: +2–5% forge quality weighs the Spirit, Earth and Heaven bands of the crafted-rarity odds up by that share.
  - Recycler: +5% Spirit Stones from every salvage (manual, pile and auto-salvage).
  - Dungeon Diver: at the daily reset one unused entry per dungeon is stored and adds to the next day's 3 (cap 1). Without it unused entries still don't stack.
  - "+X% all stats" (Secret Realm Conqueror, and with it Tower Climber/Master and the Tower Lord/Immortal titles): ATK, DEF, Max HP and SPD.
  - Beast Tamer / Menagerie: +2% / +5% to pet passives and assists, like the Ten-Thousand Beast Scripture.
  - Scholar: +2% Comprehension from duplicates. Comprehension is whole points, so the 0.2 point is a 20% chance of +1.
  - Pill Encyclopedia: +3% to buff pills (Qi Gathering and the combat pills) and to the HP/Qi restoration pills.
  - Legend Bearer: +3% Crit Dmg (150% → 153%).
  - Patient Cultivator: offline combat efficiency 80% × (1 + 1%), added to the Void Moth's bonus.
  - **Not applied:** Sect Disciple and Pillar of the Sect (+Sect Merit). There is no Sect in v1.0, so they wait for it.
- **Last achievement and title bonuses applied (2026-11-23, second pass).** Every bonus key of an achievement or title is now read except Sect Merit (`honourAppliedKeys`; a test checks the list against the content):
  - Stubborn Heart / Heaven-Defying: +2 / +1 points of breakthrough chance on gate rolls, each shown by name as a line of the F03 breakdown; the 100% cap holds.
  - Bitter Lesson: +10% injury recovery speed, applied as a shorter injury (length ÷ 1.1) for every new injury: combat, dungeon, Tower, Qi Deviation, body and tribulation.
  - Grandmaster of the Body: an exercise at mastery 99 gives 5% more of its mastery bonus (both stats for Shadow Footwork and Golden Bell Cover). The Dodge 60% and damage-reduction 30% caps still hold.
  - Bath Lover: a new Medicinal (or any) Bath lasts 10% longer.
  - Perfect Routine: base regen (the 10% refill of Qi and HP outside their own activity, in battle, Tower and tribulations too) ×1.05.
  - Boss Hunter / Bane of Beasts / Heaven's Executioner: +2 / +3 / +5% damage to every boss-rank enemy (map, dungeon and Tower bosses; not minibosses).
  - Viper's Bane: hits from Wood monsters −1%.
  - Five Phases: +2% damage on every blow that has an element (the method's element or an art's), added to the element factor like the gear affix.
  - Untouchable: +1% Dodge, under the 60% cap.
  - Thunder Walker and the Thunder-Tempered title: +3% lightning resist each in tribulations I–III, listed by name in the F21 resist breakdown; the 90% cap holds.
  - Lucky Find / Immortal's Favor: +1 / +2% chance that a monster gear drop rolls one rarity up, added to the Pendant's "+Drop rarity" affix. Dungeon chests keep their own table, as with the affix.
  - Master Smith: +5 points of enhance success (capped at 100%).
  - Jack of All Trades: +1 worker slot, like the Extra Hands perk (the F40 list shows up to 4 slots; the skill screens list every open slot).
