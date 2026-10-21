# Vessel Model v2 — decided by the user 2026-10-21

Replaces the "each level has a cap" rule. Applies to Qi (Meditate) and HP (Train) the same way.

1. **No cap.** The pool still refills first (current → max). Once the pool is full, the rate keeps **raising Max** (at 25% efficiency, as before) with **no ceiling**. Max Qi / Max HP never stop growing at a level.
2. **Breakthroughs spend current Qi/HP.** Each level/layer has a fixed **cost** (level 1→8: `cost = 0.8 × cap(R,L)` from 03-Economy, kept as the cost table; realm/stage gate: `cost = cap(R,9)`, i.e. what used to be "100% of the peak cap"). You may break through when **current ≥ cost**. Gates still need their pill / materials and (from QS → FE) the success roll.
3. **Chain breakthroughs.** Because the pool can hold more than one cost, a player can break through several times in a row: e.g. Qi 30K, next cost 10K → spend 10K (20K left), next cost 20K → spend 20K → empty. Then they refill the pool to Max before Max grows again.
4. **Spending lowers current only.** Max stays. After spending, the rate refills current first; Max grows only while the pool is full.
5. **Not enough = failure** (unchanged): trying with current < cost drains the pool and gives Qi Deviation / Internal Injury; the UI warns first.
6. **Tap to cultivate (replaces Focus / Push holds).** While Meditating (Hub) or Training (Train screen), each **tap on the character** adds an instant bonus of **one interval of gain: exactly what the player gains per second at the current rate** (the Hub shows "+96 Qi/s", so one tap gives +96 Qi; on Train, one second of Tempering). At most **one tap per 0.1 s** (10 taps/s), so tapping flat out gives about ×11 the rate while tapping. *Updated 2026-10-21 (was 0.5 s of the rate).* Tap gain can be raised with Karma: the perk **Steady Palm** gives +25% tap gain per rank (4 ranks, content/12-Rebirth). The *Hold to auto-tap* accessibility setting stays (5 taps/s). Tap gains follow the same rules: they fill the pool, then raise Max at 25% when full. A small "+N" floats from the character. No cooldown, no hold.
7. **Screens:**
   - **No affordability indicator anywhere (user change, 2026-10-21):** the player is not told whether the pool covers the next cost; they guess. The cost is revealed only after tapping the plaque (Breakthrough / Not-enough modals).
   - **Hub (Meditate):** shows only the **Qi gauge** (no HP pillar), labelled with **current / max** ("296K / 462K"), with **no cost tick**. The Break Through plaque shows only the destination: "→ Golden Core 5" (no "×N ready", no affordability glow). Tap hint on first use: "Tap your cultivator to gather Qi faster".
   - **Train:** shows the **HP gauge** with current / max only, **no cost tick and no cap line**; tap hint "Tap to train faster".
   - Breakthrough modals read "Qi 296K · cost 185K" instead of "% of cap"; "pool full" is no longer a requirement.
   - Tutorial: "**Tap** to open your meridians" (not hold).
8. Pacing: total Qi to produce per level is about the same (cost + the Max growth needed to hold it). Re-checked and retuned in Balancing.xlsx on 2026-10-21 (typical player reaches Void Breaking around day 40, fastest around day 22; 03-Economy).
